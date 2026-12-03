extends Node
# Autoload `Bitacora`: lo que pasa mientras JJ juega una mision en el mapa, para corregirla despues
# (docs/playtest-y-balance.md, JJ 2026-12-02). Solo se prende con `-- --bitacora`:
#   godot --path . -- --bitacora
# Escribe en user://bitacora/<fecha_hora>/:
#   eventos.log      linea por linea, con la hora real y la del juego: misiones (aceptada, cada paso,
#                    terminada), pesos, golpes recibidos, curaciones, desmayos, zombis tumbados,
#                    noches, escenas, tirones y los errores y avisos del motor
#   rendimiento.csv  una fila por segundo: FPS, cuadro promedio y peor, proceso, fisica, llamadas,
#                    objetos, memoria, zombis despiertos, escena, posicion, mision y paso
#   misiones.csv     una fila por mision terminada: duracion, pesos, vida perdida, curaciones,
#                    desmayos, zombis, y FPS promedio, peor 1 % y tirones mientras duro
#   noches.csv       una fila por noche (al amanecer), con lo mismo
#   capturas/        F12 marca el momento en eventos.log y guarda una captura
# No cambia nada del juego: solo lee (Misiones, Cartera, Salud, Noches, Ciclo, Zombie.activos).

const CARPETA := "user://bitacora"
const CADA := 0.25             # s entre revisiones de estado
const FILA_CADA := 1.0         # s entre filas de rendimiento
const TIRON_MS := 50.0         # un cuadro mas largo que esto se anota
const TIRON_ESPERA := 500      # ms entre dos tirones anotados (si no, una carga llena el log)
const TECLA_MARCA := KEY_F12

var activa := false
var carpeta := ""

var _eventos: FileAccess
var _rend: FileAccess
var _misiones: FileAccess
var _noches: FileAccess
var _registro: RegistroMotor
var _inicio := 0               # ticks msec al prender
var _espera := 0.0
var _fila := 0.0
var _ultimo_tiron := 0
var _escena := ""
var _ciclo: Node
# El estado de la ultima revision, para ver que cambio
var _pesos := -1
var _vida := -1
var _activa_id := ""
var _paso := -1
var _aceptadas := {}
# Contadores de toda la sesion (los tramos de mision y de noche guardan su punto de partida)
var _tumbados := 0
var _golpes := 0
var _vida_perdida := 0
var _curaciones := 0
var _vida_curada := 0
var _desmayos := 0
var _pesos_ganados := 0
var _pesos_gastados := 0
# Rendimiento del segundo en curso
var _cuadros := 0
var _suma_ms := 0.0
var _peor_ms := 0.0
var _mision := {}              # el tramo de la mision activa
var _noche := {}               # el tramo de la noche


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not "--bitacora" in OS.get_cmdline_user_args():
		set_process(false)
		return
	activa = true
	_inicio = Time.get_ticks_msec()
	carpeta = "%s/%s" % [CARPETA, Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")]
	DirAccess.make_dir_recursive_absolute(carpeta + "/capturas")
	_eventos = FileAccess.open(carpeta + "/eventos.log", FileAccess.WRITE)
	_rend = FileAccess.open(carpeta + "/rendimiento.csv", FileAccess.WRITE)
	_rend.store_line("seg,hora_juego,escena,fps,cuadro_ms,peor_ms,proceso_ms,fisica_ms,llamadas,objetos,primitivas_k,memoria_mb,nodos,zombis,x,z,mision,paso")
	_misiones = FileAccess.open(carpeta + "/misiones.csv", FileAccess.WRITE)
	_misiones.store_line("mision,nombre,exito,segundos,hora_inicio,hora_fin,pesos_ganados,pesos_gastados,vida_perdida,golpes,curaciones,desmayos,tumbados,fps_prom,peor1pct_ms,tirones,texto")
	_noches = FileAccess.open(carpeta + "/noches.csv", FileAccess.WRITE)
	_noches.store_line("noche,segundos,pesos_al_empezar,pesos_al_acabar,pesos_ganados,pesos_gastados,vida_perdida,golpes,curaciones,desmayos,tumbados,fps_prom,peor1pct_ms,tirones")
	_registro = RegistroMotor.new()
	OS.add_logger(_registro)
	_anotar("BITACORA prendida en %s" % ProjectSettings.globalize_path(carpeta))
	_anotar("MAQUINA %s | %s | %s | Godot %s | commit %s" % [OS.get_processor_name(), RenderingServer.get_video_adapter_name(),
		OS.get_name(), Engine.get_version_info().string, _commit()])
	_anotar("TECLA F12: marcar el momento y guardar una captura")
	var misiones := get_node_or_null("/root/Misiones")
	if misiones:
		misiones.termino.connect(_termino)


func _exit_tree() -> void:
	if not activa:
		return
	_anotar("BITACORA cerrada (%s de juego)" % _duracion((Time.get_ticks_msec() - _inicio) / 1000.0))
	for f in [_eventos, _rend, _misiones, _noches]:
		if f:
			f.flush()


func _unhandled_input(event: InputEvent) -> void:
	if activa and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == TECLA_MARCA:
		marcar()


# F12: "aqui paso algo". La captura lleva el segundo de la sesion en el nombre
func marcar(nota := "") -> void:
	var seg := _segundos()
	var archivo := "capturas/marca_%05d.png" % int(seg)
	var imagen := get_viewport().get_texture().get_image()
	if imagen:
		imagen.save_png(carpeta + "/" + archivo)
	_anotar("MARCA (F12) %s -> %s | %s" % [nota, archivo, _contexto()])


func _process(delta: float) -> void:
	_vaciar_motor()
	var ms := delta * 1000.0
	_cuadros += 1
	_suma_ms += ms
	_peor_ms = maxf(_peor_ms, ms)
	for tramo in [_mision, _noche]:
		if not tramo.is_empty():
			tramo["cuadros"].append(ms)
	if ms > TIRON_MS and Engine.get_process_frames() > 10:
		for tramo in [_mision, _noche]:
			if not tramo.is_empty():
				tramo["tirones"] += 1
		var ahora := Time.get_ticks_msec()
		if ahora - _ultimo_tiron > TIRON_ESPERA:
			_ultimo_tiron = ahora
			_anotar("TIRON %.0f ms | %s" % [ms, _contexto()])
	_espera -= delta
	if _espera <= 0.0:
		_espera = CADA
		_revisar()
	_fila += delta
	if _fila >= FILA_CADA:
		_escribir_fila()
		_fila = 0.0


# --- Lo que cambio desde la ultima revision ---

func _revisar() -> void:
	var escena := get_tree().current_scene
	var nombre := escena.scene_file_path.get_file() if escena else ""
	if nombre != _escena:
		_anotar("ESCENA %s -> %s" % [_escena if _escena != "" else "(inicio)", nombre])
		_escena = nombre
		_ciclo = null
	_conectar_ciclo()
	_revisar_pesos()
	_revisar_vida()
	_revisar_misiones()
	# Los zombis se reusan (Zombis los guarda y los saca otra vez): se conecta cada uno una vez
	for z: Zombie in Zombie.activos:
		if is_instance_valid(z) and not z.murio.is_connected(_tumbado):
			z.murio.connect(_tumbado)


func _conectar_ciclo() -> void:
	if _ciclo != null and is_instance_valid(_ciclo):
		return
	_ciclo = get_tree().get_first_node_in_group("ciclo")
	if _ciclo == null:
		return
	if not _ciclo.anochecio.is_connected(_anochecio):
		_ciclo.anochecio.connect(_anochecio)
		_ciclo.amanecio.connect(_amanecio)


func _revisar_pesos() -> void:
	var cartera := get_node_or_null("/root/Cartera")
	if cartera == null:
		return
	var pesos: int = cartera.pesos
	if _pesos >= 0 and pesos != _pesos:
		var cambio := pesos - _pesos
		if cambio > 0:
			_pesos_ganados += cambio
		else:
			_pesos_gastados -= cambio
		_anotar("PESOS %+d -> $%d" % [cambio, pesos])
	_pesos = pesos


func _revisar_vida() -> void:
	var salud := get_node_or_null("/root/Salud")
	if salud == null:
		return
	var vida: int = salud.vida
	if _vida >= 0 and vida != _vida:
		var cambio := vida - _vida
		if cambio < 0:
			_golpes += 1
			_vida_perdida -= cambio
			_anotar("GOLPE %d -> %d/%d | %s" % [cambio, vida, salud.vida_max, _contexto()])
			if vida <= 0:
				_desmayos += 1
				_anotar("DESMAYO | %s" % _contexto())
		else:
			_curaciones += 1
			_vida_curada += cambio
			_anotar("CURA +%d -> %d/%d" % [cambio, vida, salud.vida_max])
	_vida = vida


func _revisar_misiones() -> void:
	var misiones := get_node_or_null("/root/Misiones")
	if misiones == null:
		return
	for m: MisionData in misiones.aceptadas:
		if not _aceptadas.has(m.id):
			_aceptadas[m.id] = true
			_anotar("ACEPTADA %s (\"%s\", $%d) | %s" % [m.id, m.nombre, m.pesos, _contexto()])
	for id in _aceptadas.keys():
		if not misiones.aceptadas.any(func(m: MisionData) -> bool: return m.id == id):
			_aceptadas.erase(id)
	var activa_m: MisionData = misiones.activa
	var id := activa_m.id if activa_m else ""
	if id != _activa_id:
		if id != "":
			_anotar("ACTIVA %s" % id)
			_mision = _tramo()
			_mision["id"] = id
			_mision["nombre"] = activa_m.nombre
		_activa_id = id
		_paso = -1
	if activa_m and misiones.indice_paso != _paso:
		_paso = misiones.indice_paso
		var p: PasoMision = misiones.paso()
		if p:
			_anotar("PASO %d/%d de %s: %s (tipo %s, %s, lugar \"%s\") | %s" % [_paso + 1, activa_m.pasos.size(), id, p.texto,
				PasoMision.Tipo.keys()[p.tipo], PasoMision.Cuando.keys()[p.cuando], p.lugar, _contexto()])


func _termino(mision: MisionData, exito: bool, texto: String) -> void:
	# El pago llega en el mismo instante: que cuente en el resumen
	_revisar_pesos()
	_revisar_vida()
	var era_la_activa: bool = _mision.get("id", "") == mision.id
	var tramo := _mision if era_la_activa else _tramo_de_sesion()
	_anotar("TERMINO %s: %s \"%s\"" % [mision.id, "EXITO" if exito else "FALLO", texto.replace("\n", " ")])
	var r := _cerrar(tramo)
	_misiones.store_line(_csv([mision.id, mision.nombre, exito, "%.0f" % r.segundos, tramo.hora, _hora(),
		r.pesos_ganados, r.pesos_gastados, r.vida_perdida, r.golpes, r.curaciones, r.desmayos, r.tumbados,
		"%.0f" % r.fps, "%.1f" % r.peor1, r.tirones, texto.replace("\n", " ")]))
	_misiones.flush()
	_anotar("RESUMEN %s: %s, $+%d/-%d, vida -%d en %d golpes, %d curaciones, %d desmayos, %d zombis, %.0f FPS (peor 1 %%: %.1f ms), %d tirones" % [
		mision.id, _duracion(r.segundos), r.pesos_ganados, r.pesos_gastados, r.vida_perdida, r.golpes, r.curaciones,
		r.desmayos, r.tumbados, r.fps, r.peor1, r.tirones])
	if era_la_activa:
		_mision = {}


func _tumbado() -> void:
	_tumbados += 1


func _anochecio() -> void:
	var noches := get_node_or_null("/root/Noches")
	_noche = _tramo()
	_noche["noche"] = noches.noche if noches else 0
	_noche["pesos_inicio"] = _pesos
	_anotar("ANOCHECIO noche %d | %s" % [_noche.noche, _contexto()])


func _amanecio() -> void:
	_revisar_pesos()
	_revisar_vida()
	if _noche.is_empty():
		_anotar("AMANECIO")
		return
	var r := _cerrar(_noche)
	_noches.store_line(_csv([_noche.noche, "%.0f" % r.segundos, _noche.pesos_inicio, _pesos, r.pesos_ganados, r.pesos_gastados,
		r.vida_perdida, r.golpes, r.curaciones, r.desmayos, r.tumbados, "%.0f" % r.fps, "%.1f" % r.peor1, r.tirones]))
	_noches.flush()
	_anotar("AMANECIO tras la noche %d: %s, $+%d/-%d, vida -%d, %d desmayos, %d zombis, %.0f FPS (peor 1 %%: %.1f ms)" % [
		_noche.noche, _duracion(r.segundos), r.pesos_ganados, r.pesos_gastados, r.vida_perdida, r.desmayos, r.tumbados, r.fps, r.peor1])
	_noche = {}


# --- Tramos: lo que llevan los contadores al empezar, para restar al cerrar ---

func _tramo() -> Dictionary:
	return {"t": Time.get_ticks_msec(), "hora": _hora(), "tumbados": _tumbados, "golpes": _golpes,
		"vida_perdida": _vida_perdida, "curaciones": _curaciones, "desmayos": _desmayos,
		"pesos_ganados": _pesos_ganados, "pesos_gastados": _pesos_gastados, "cuadros": [], "tirones": 0}


# Una mision que termino sin haberse visto activa (las de LUGAR, o una que dura un instante)
func _tramo_de_sesion() -> Dictionary:
	var t := _tramo()
	t["t"] = Time.get_ticks_msec()
	return t


func _cerrar(t: Dictionary) -> Dictionary:
	var cuadros: Array = t.cuadros
	var fps := 0.0
	var peor1 := 0.0
	if cuadros.size() > 0:
		var suma := 0.0
		for c in cuadros:
			suma += c
		fps = 1000.0 / (suma / cuadros.size())
		var orden := cuadros.duplicate()
		orden.sort()
		peor1 = orden[int(orden.size() * 0.99)]
	return {"segundos": (Time.get_ticks_msec() - t.t) / 1000.0, "tumbados": _tumbados - t.tumbados,
		"golpes": _golpes - t.golpes, "vida_perdida": _vida_perdida - t.vida_perdida,
		"curaciones": _curaciones - t.curaciones, "desmayos": _desmayos - t.desmayos,
		"pesos_ganados": _pesos_ganados - t.pesos_ganados, "pesos_gastados": _pesos_gastados - t.pesos_gastados,
		"fps": fps, "peor1": peor1, "tirones": t.tirones}


# --- Rendimiento ---

func _escribir_fila() -> void:
	var p := Vector3.ZERO
	var jugador := get_tree().get_first_node_in_group("jugador") as Node3D
	if jugador:
		p = jugador.global_position
	var misiones := get_node_or_null("/root/Misiones")
	var activa_m: MisionData = misiones.activa if misiones else null
	_rend.store_line(_csv(["%.0f" % _segundos(), _hora(), _escena,
		"%.0f" % Engine.get_frames_per_second(),
		"%.1f" % (_suma_ms / maxf(_cuadros, 1)), "%.1f" % _peor_ms,
		"%.1f" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0),
		"%.1f" % (Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"%.0f" % (Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0),
		"%.0f" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		Zombie.activos.size(), "%.0f" % p.x, "%.0f" % p.z,
		activa_m.id if activa_m else "", (misiones.indice_paso + 1) if activa_m else ""]))
	_rend.flush()
	_cuadros = 0
	_suma_ms = 0.0
	_peor_ms = 0.0


# --- Ayudas ---

# Donde estas y que pasa: para que cada linea se entienda sola
func _contexto() -> String:
	var jugador := get_tree().get_first_node_in_group("jugador") as Node3D
	var donde := "(%.0f, %.0f)" % [jugador.global_position.x, jugador.global_position.z] if jugador else "(sin jugador)"
	return "en %s %s, %d zombis, %.0f FPS" % [_escena, donde, Zombie.activos.size(), Engine.get_frames_per_second()]


func _anotar(texto: String) -> void:
	if _eventos == null:
		return
	_eventos.store_line("[%s | %s] %s" % [_duracion(_segundos()), _hora(), texto])
	_eventos.flush()


func _segundos() -> float:
	return (Time.get_ticks_msec() - _inicio) / 1000.0


func _duracion(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]


# La hora del juego como la dice el HUD ("Dia 2 14:05"); vacia fuera del mapa
func _hora() -> String:
	if _ciclo == null or not is_instance_valid(_ciclo):
		return "--"
	var noches := get_node_or_null("/root/Noches")
	var n: int = noches.noche if noches else 0
	var h: float = _ciclo.hora()
	var cual := "Noche %d" % n if _ciclo.es_noche() else "Dia %d" % (n + 1)
	return "%s %02d:%02d" % [cual, int(h) % 24, int(fmod(h, 1.0) * 60.0)]


func _csv(valores: Array) -> String:
	var partes := PackedStringArray()
	for v in valores:
		var s := str(v)
		if s.contains(",") or s.contains("\""):
			s = "\"" + s.replace("\"", "\"\"") + "\""
		partes.append(s)
	return ",".join(partes)


# El commit de donde se corre (solo desde el proyecto, no exportado)
func _commit() -> String:
	var head := FileAccess.get_file_as_string("res://.git/HEAD").strip_edges()
	if head.begins_with("ref: "):
		var rama := head.trim_prefix("ref: ")
		var hash := FileAccess.get_file_as_string("res://.git/" + rama).strip_edges()
		return "%s (%s)" % [hash.left(8), rama.get_file()]
	return head.left(8)


# Los errores y avisos del motor llegan de cualquier hilo: se juntan aqui y se escriben en _process
func _vaciar_motor() -> void:
	if _registro == null:
		return
	for linea in _registro.tomar():
		_anotar(linea)


class RegistroMotor extends Logger:
	var _mutex := Mutex.new()
	var _pendientes := PackedStringArray()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var tipo: String = ["ERROR", "AVISO", "SCRIPT", "SHADER"][clampi(error_type, 0, 3)]
		var texto := rationale if rationale != "" else code
		_mutex.lock()
		_pendientes.append("MOTOR %s %s (%s:%d %s)" % [tipo, texto, file.get_file(), line, function])
		_mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func tomar() -> PackedStringArray:
		_mutex.lock()
		var todo := _pendientes
		_pendientes = PackedStringArray()
		_mutex.unlock()
		return todo
