extends Node

# Las misiones (docs/especificaciones.md 6, docs/misiones.md 5). Autoload `Misiones`: las que
# traes aceptadas (el diario), cual es la activa, en que paso va cada una y la paga. Lo que esta
# en el mundo (los que las dan, los lugares, la flecha) es de scripts/map/MisionesMundo.gd.
#
# - La gente las da de dia, sean de dia o de noche. Se pueden traer todas las que quieras, pero
#   solo avanza la activa: las demas esperan con su avance guardado.
# - Cada paso tiene su hora (PasoMision.cuando). Fuera de ella la mision espera: no falla y su
#   tiempo no corre. Una de dia que no acabaste sigue al dia siguiente.
# - Las de LUGAR (MisionData.inicio) no entran al diario: empiezan en el sitio y se juegan ahi.
# - Cada una se hace una vez al dia; si se acaba el tiempo, falla y se puede intentar mañana.
# - Sobrevive al cambio de escena (es autoload); `reiniciar()` solo al empezar partida.

signal cambio
signal termino(mision: MisionData, exito: bool, texto: String)
signal sobra(objeto: InventoryItemData)
# LLEVAR_CARGA: lo que pago una entrega
signal entrega(pesos: int)

const ARCHIVOS := [
	"res://resources/misiones/encargo.tres",
	"res://resources/misiones/garrafones.tres",
	"res://resources/misiones/perro.tres",
	"res://resources/misiones/perro_birrias.tres",
	"res://resources/misiones/cangurera.tres",
	"res://resources/misiones/pelota.tres",
	"res://resources/misiones/tortillas.tres",
	"res://resources/misiones/agua_fila.tres",
	"res://resources/misiones/chiles.tres",
	"res://resources/misiones/machete.tres",
	"res://resources/misiones/yonke.tres",
	"res://resources/misiones/medicina_noche.tres",
	"res://resources/misiones/escolta_noche.tres",
	"res://resources/misiones/reparto_noche.tres",
	"res://resources/misiones/antena_noche.tres",
	"res://resources/misiones/caceria_noche.tres",
	"res://resources/misiones/defender_tinaco.tres",
	"res://resources/misiones/cucarrata.tres",   # antes que la camioneta: Nacho la da primero (misma marca)
	"res://resources/misiones/camioneta_noche.tres",
	"res://resources/misiones/camioneta_gabriel.tres",
	"res://resources/misiones/guardia_reja.tres",
	"res://resources/misiones/antena_sofia.tres",
	"res://resources/misiones/al_medico.tres",
	"res://resources/misiones/al_medico_gotera.tres",
	"res://resources/misiones/decreto_47.tres",
	"res://resources/misiones/mafia_1.tres",
	"res://resources/misiones/mafia_2.tres",
	"res://resources/misiones/mafia_3.tres",
	"res://resources/misiones/mafia_4.tres",
	"res://resources/misiones/mafia_5.tres",
	"res://resources/misiones/mafia_6.tres",
	"res://resources/misiones/mafia_7.tres",
	"res://resources/misiones/mafia_8.tres",
	# La capilla del templo (F3): el padre Chuy, despues de la guardia de la reja
	"res://resources/misiones/filtro_capilla.tres",
]
# Las entregas de la mafia (M7): las `mafia_N` en cadena, de El Punto de Santa Mugre a los ocho puntos del
# mapa. Con estas ya cumplidas los guardias de las bocas de la favela de La Gotera te dejan pasar (las marcas
# "paso" con "requiere": "favela" de Colonia.gd); el tianguis de la avenida es de todos y sus rejas de la
# muralla estan abiertas (FortalezasMapa)
const MAFIA := "mafia_"
# Los jefes sueltos en el mapa (JEFE_CALLE): muertos se guardan en _hechas_siempre como JEFE + id, y una
# mision puede pedirlo con requiere (la cadena de la mafia pide "jefe_cucarrata": la cucarrata es el
# checkpoint de Santa Mugre a La Gotera, JJ 2026-11-17)
const JEFE := "jefe_"
const FAVELA_ENTREGAS := 5
const REVISAR_CADA := 0.25
# El evento de la reja (F1, JJ 2026-11-20; docs/misiones.md "El evento de la reja"): no se acepta, una noche al azar
# la reja de Santa Mugre falla y hay que defender el tinaco de la Virgen. No esta en ARCHIVOS: nadie la da
const EVENTO_REJA := "res://resources/misiones/evento_reja.tres"
const DESGASTE_NOCHE := 0.05    # cuanto se gasta la reja cada noche que cae (en cualquier escena, ya abierta la reja)
const DESGASTE_ENTRE := 3.0     # probabilidad de que falle = desgaste / esto...
const FALLA_MINIMA := 0.02      # ...pero nunca menos
const ENFRIAMIENTO := 3         # noches sin evento despues de uno (nunca dos seguidas)
const REINTENTOS := 3           # si cae el tinaco, cuantas veces se puede volver a intentar
# El tutorial del Dia 1 en Santa Mugre (docs/diseno-progresion.md 7): en cadena, solo se ofrece la que sigue. Acaba al
# aceptar la guardia de la reja (cae la noche). Las opcionales se ofrecen durante el tutorial sin ser parte de la cadena
const TUTORIAL := ["tortillas", "chiles", "encargo", "pelota", "machete", "cangurera", "yonke", "perro_birrias", "guardia_reja"]
const TUTORIAL_OPCIONALES := ["agua_fila"]
# Por que no se ofrece una mision (por_que_no): MisionesMundo pone la linea del dador para cada una
const NO_ACEPTADA := "aceptada"
const NO_HECHA := "hecha"
const NO_PREMIO := "premio"
const NO_HORA := "hora"
const NO_REQUIERE := "requiere"
const NO_TUTORIAL := "tutorial"
const NO_OCUPADO := "ocupado"

var todas: Array[MisionData] = []
# Las del diario, en el orden en que se aceptaron (la activa incluida si es de DADOR)
var aceptadas: Array[MisionData] = []
var activa: MisionData = null
var indice_paso := 0
# La gente ofrece de dia; al aviso de atardecer ya no
var ofreciendo := true
var es_noche := false
# S3: te amanecio con una carga `ilegal` en camino (el reparto de agua): el paso sigue de dia, hasta que
# lo acabes, te desmayes o se acabe su tiempo; los cuicos te disparan si te ven con ella (Cuico.gd)
var sigue_de_dia := false
# Traes algo levantado para la activa (el perro): MisionesMundo lo pone
var manos_ocupadas := false
var tiempo_queda := 0.0
# ESCOLTAR: la vida del que escoltas; -1 si todavia no sale (se queda al cambiar de escena)
var vida_acompanante := -1
# CAMIONETA con lugar "salida_colonia": afuera de que reja de la colonia sale la camioneta
# ("poniente", "oriente"); MisionesMundo la escoge al azar al aceptar y ahi te deja
var salida_camioneta := ""
# Lo que paga una mision distinta de su `pesos`, por id (Defender el tinaco: cada tinaco paga lo suyo,
# SitiosTinaco); se borra al cobrar
var pagos_especiales := {}
# CAMIONETA con lugar "salida_giver" (Gabriel, en el mapa grande): de donde sale la camioneta, que es donde
# lo encontraste; MisionesMundo lo pone al aceptar y la escena de noche lo lee (Vector3.INF: ninguno)
var arranque_camioneta := Vector3.INF
# La guardia de la reja (padre Chuy, una sola vez: el tutorial de la primera horda): en cual de las dos rejas de
# Santa Mugre toca ("poniente", "oriente"; la escoge MisionesMundo al aceptar). Con una guardia cumplida la
# colonia deja salir (`reja_abierta`: Colonia, las flechas de salida)
var reja_guardia := ""
var guardias_reja := 0
# Al medico: la enfermeria que toco ("<fortaleza>/<reja>" de FortalezasMapa.CLINICAS), una de las dos de la fortaleza
# donde se acepto, al azar; la escoge MisionesMundo al aceptar ("" = la mas cercana)
var clinica := ""
# La antena de Sofia ya esta puesta (mision `antena_sofia` cumplida): su radio llega mas lejos (A3, "La verdad")
var antena_instalada := false
# El Decreto 47 (Sofia): la cortina de la bodega de GelA ya se forzo (se queda abierta; BodegaGela) y ya le
# llevaste el expediente y la hoja de conteo (Buenrostro empieza a buscar al Guero)
var bodega_gela_abierta := false
# El Decreto 47 (JJ, 2026-11-20): los papeles estan en las oficinas del palacio; su puerta ya se forzo (PalacioOficinas)
var palacio_abierto := false
var decreto_47 := false
# El evento de la reja: desgaste de la reja (0-1), noches que faltan para que pueda volver a fallar, por cual reja se
# metieron ("poniente", "oriente"; "" sin evento), reintentos ya usados esta vez y si el tinaco de la Virgen se perdio
# (lo sustituyeron por uno sin mancha ni ofrenda: para siempre)
var evento_reja: MisionData = null
var reja_desgaste := 0.0
var reja_enfriamiento := 0
var reja_falla := ""
var evento_reintentos := 0
var tinaco_perdido := false
# La capilla del templo (F3, "trae la tuya", docs/lore.md "Cómo se usa en el juego"): el padre Chuy
# recibe de dia tus envases con agua sucia, hasta `capilla_cupo` por dia (lo que da el filtro), y al
# amanecer quedan `capilla_listas`: cada una es +1 de agua (Cartera.agua) al ir por ella (Templo.gd).
# El filtro nuevo (mision filtro_capilla) sube el cupo. Numeros first guess
const CAPILLA_CUPO := 2
const CAPILLA_FILTRO := 1    # lo que sube el cupo el filtro robado
var capilla_dejadas := 0
var capilla_listas := 0
var capilla_cupo := CAPILLA_CUPO
# Pruebas (safehouse): la siguiente noche que caiga en Santa Mugre, falla seguro
var reja_forzar := false
# El safehouse y las pruebas: sin la cadena del tutorial (todo se ofrece desde el principio)
var sin_tutorial := false
var visitados := 0
var meta_visitas := 1
# Lo pone MisionesMundo: a donde apuntan los mapas
var hay_objetivo := false
var objetivo := Vector2.ZERO
var objetivo_radio := 0.0
# El objetivo es un dador (la guia del tutorial): los mapas parpadean esta letra en vez del rombo; "" = el rombo
var objetivo_letra := ""
# Las pistas de controles que ya hiciste (Pistas.gd): no vuelven. Se guarda (Guardado.CAMPANA)
var pistas_hechas := {}
# Lo que soltaste de una mision (MisionesMundo._soltar_caja_al_piso): sigue donde lo dejaste aunque cambies de escena.
# {"mision": id, "escena": ruta, "colonia": PasoColonia.colonia, "pos": Vector3, "desde": ms, "cosa": bool (la cosa
# recogida, como la pelota; si no, la carga del paso), "que": texto}. Vacio = nada tirado
var carga_suelta := {}
# Lo pone MisionesMundo: los dadores con inicial (MisionData.inicial) que tienen trabajo ahorita,
# [[Vector2 xz, "C"], ...], para los mapas
var dadores: Array = []
# Lo pone MisionesMundo: los negocios "punto" de la mafia que ya conoces, [[Vector2 xz, nombre], ...]
var puntos_vistos: Array = []

var _hechas := {}
# Las `una_vez` ya cumplidas: no se borran al amanecer
var _hechas_siempre := {}
var _espera := 0.0
# id -> {"paso", "visitados", "tiempo"} de las que no son la activa
var _guardado := {}
# La que estaba activa antes de empezar una de LUGAR: vuelve al acabar esta
var _previa: MisionData = null
# La hora del paso de ruta (ESCOLTAR, LLEVAR_CARGA) ya estaba en curso: si se acaba, falla
var _ruta_hora := false


func _ready() -> void:
	for ruta: String in ARCHIVOS:
		var mision := load(ruta) as MisionData
		if mision:
			todas.append(mision)
	evento_reja = load(EVENTO_REJA) as MisionData


func paso() -> PasoMision:
	return activa.pasos[indice_paso] if activa else null


func hecha_hoy(mision: MisionData) -> bool:
	return _hechas.has(mision.id) or _hechas_siempre.has(mision.id)


# Santa Mugre deja salir una vez que cumpliste la guardia de la reja
func reja_abierta() -> bool:
	return guardias_reja > 0


func aceptada(mision: MisionData) -> bool:
	return aceptadas.has(mision)


# Las de una sola vez (MisionData.una_vez) que ya cumpliste
func hecha_siempre(mision: MisionData) -> bool:
	return _hechas_siempre.has(mision.id)


# Ya cumpliste para siempre una mision que enseña ese ataque (MisionData.ensena)
func aprendio(ataque: String) -> bool:
	for mision: MisionData in todas:
		if mision.ensena == ataque and _hechas_siempre.has(mision.id):
			return true
	return false


# En la campana los especiales son los que ya aprendiste (JJ, 2026-11-18): la cucarrata, el final de
# las misiones iniciales, se pelea solo con el giro, que enseña la guardia de la reja. El bloqueo
# siempre esta. Lo llama MisionesMundo en el mapa de las fortalezas y al cumplir una que enseña
# Tambien con sus habilidades de tazo (la noche sin fin, 2026-11-23: los tazos son la progresion):
# Tajo cargado y Giro en el aire (que trae tambien la estocada, como la mejora del giro). Lo que
# abra cualquiera de los dos cuenta. Partida lo vuelve a llamar cuando cambian los tazos
func ataques_de_campana() -> void:
	var tazos := get_node_or_null("/root/Tazos")
	var tajo: bool = tazos != null and tazos.tiene("tajo_cargado")
	var giro: bool = tazos != null and tazos.tiene("giro_aereo")
	Player.golpe_cargado = aprendio("cargado") or tajo
	Player.giro_aereo = aprendio("giro") or giro
	Player.estocada_aerea = aprendio("estocada") or giro


# --- Se ofrece o no (la regla unica: el "!", lo que dice el dador, la guia y los mapas salen de aqui) ---

func disponible(mision: MisionData) -> bool:
	return por_que_no(mision) == ""


# "" si se ofrece ahorita; si no, por que (NO_*). MisionesMundo agrega lo que depende de la escena (la reja)
func por_que_no(mision: MisionData) -> String:
	if aceptada(mision):
		return NO_ACEPTADA
	if hecha_hoy(mision):
		return NO_HECHA
	if ya_tienes_el_premio(mision):
		return NO_PREMIO
	if not requisito_cumplido(mision):
		return NO_REQUIERE
	if en_tutorial() and mision.id not in TUTORIAL_OPCIONALES and mision != siguiente_tutorial():
		return NO_TUTORIAL
	if not a_su_hora_de_oferta(mision):
		return NO_HORA
	# Traes una que no se puede dejar a medias (escolta, camioneta, defender, algo en brazos): no se acepta otra
	if not se_puede_pausar():
		return NO_OCUPADO
	return ""


# DIA: de dia, hasta el aviso de atardecer; NOCHE: ya de noche; SIEMPRE (o abierto_de_noche, los puntos de la mafia)
func a_su_hora_de_oferta(mision: MisionData) -> bool:
	if mision.abierto_de_noche or mision.hora_oferta == MisionData.HoraOferta.SIEMPRE:
		return true
	if mision.hora_oferta == MisionData.HoraOferta.NOCHE:
		return es_noche
	return ofreciendo


# La siguiente de la cadena del tutorial que falta (null: ya se hizo toda)
func siguiente_tutorial() -> MisionData:
	for id: String in TUTORIAL:
		var mision := por_id(id)
		if mision and not _hechas_siempre.has(id):
			return mision
	return null


# En el tutorial y adentro de la colonia de Blender (Santa Mugre): ahi el tiempo no pasa y no traes pistola.
# En map_test, la defensa o la safehouse no aplica
func tutorial_aqui() -> bool:
	return en_tutorial() and is_inside_tree() and get_tree().get_first_node_in_group("colonia") != null


# El Dia 1: hasta aceptar la guardia de la reja. Una partida con la reja ya abierta (de antes de la cadena) no lo tiene
func en_tutorial() -> bool:
	if sin_tutorial or reja_abierta() or _hechas_siempre.has(TUTORIAL[-1]):
		return false
	var sigue := siguiente_tutorial()
	return sigue != null and not (sigue.id == TUTORIAL[-1] and aceptada(sigue))


func por_id(id: String) -> MisionData:
	for mision: MisionData in todas:
		if mision.id == id:
			return mision
	return null


# La que sigues se puede dejar en pausa para seguir otra (aceptar una nueva o escogerla en el diario o el mapa)
func se_puede_pausar() -> bool:
	return activa == null or not (en_lugar() or manos_ocupadas or ruta_en_curso())


# La de antes en la cadena (MisionData.requiere) ya se cumplio
func requisito_cumplido(mision: MisionData) -> bool:
	return mision.requiere == "" or _hechas_siempre.has(mision.requiere)


# Cuantas entregas de la mafia llevas (las de la cadena son de una sola vez)
func entregas_mafia() -> int:
	var n := 0
	for id: String in _hechas_siempre:
		if id.begins_with(MAFIA):
			n += 1
	return n


# Los guardias de las bocas de la favela de La Gotera ya te dejan pasar (el tianguis siempre fue de todos)
func favela_abierta() -> bool:
	return entregas_mafia() >= FAVELA_ENTREGAS


# La de la cangurera ya no se ofrece si traes una: solo se puede traer una
func ya_tienes_el_premio(mision: MisionData) -> bool:
	var inventario := get_node("/root/Inventory")
	for premio in mision.premios:
		if premio.cangurera and inventario.cangurera != null:
			return true
	return false


# --- El evento de la reja ---

# Cae la noche de verdad (no al cargar una escena ya de noche). La reja se gasta y, si `puede` (estas dentro de Santa
# Mugre y sin otra cosa en curso), se tira si falla esta noche. Verdadero si empieza el evento
func cae_la_noche(puede: bool) -> bool:
	if not reja_abierta():
		return false   # antes de la guardia (el tutorial) la reja ni se gasta
	reja_desgaste = minf(reja_desgaste + DESGASTE_NOCHE, 1.0)
	if reja_enfriamiento > 0:
		reja_enfriamiento -= 1
		if not reja_forzar:
			return false
	if not puede:
		return false
	if not reja_forzar and randf() >= maxf(reja_desgaste / DESGASTE_ENTRE, FALLA_MINIMA):
		return false
	reja_forzar = false
	reja_desgaste = 0.0
	reja_enfriamiento = ENFRIAMIENTO
	evento_reintentos = 0
	return true


func en_evento_reja() -> bool:
	return activa != null and activa == evento_reja


# Otra vez, tras perder el tinaco: con un poco menos de zombis (MisionesMundo lee evento_reintentos)
func reintentar_evento() -> bool:
	if evento_reintentos >= REINTENTOS:
		return false
	evento_reintentos += 1
	_hechas.erase(evento_reja.id)
	return empezar_en_lugar(evento_reja)


# Ya no se reintenta: lo sustituyen por uno nuevo, sin la Virgen
func perder_tinaco() -> void:
	tinaco_perdido = true
	reja_falla = ""
	evento_reintentos = 0
	cambio.emit()


# --- La hora ---

func a_su_hora(p: PasoMision) -> bool:
	if p == null:
		return false
	match p.cuando:
		PasoMision.Cuando.DIA:
			return not es_noche
		PasoMision.Cuando.NOCHE:
			return es_noche or (sigue_de_dia and p == paso())
	return true


# El paso actual de la activa se puede cumplir ahora
func en_hora() -> bool:
	return a_su_hora(paso())


# "de noche" / "de día" / "": para el diario y la linea de abajo
func hora_que_falta(p: PasoMision) -> String:
	if p == null or a_su_hora(p):
		return ""
	return "de noche" if p.cuando == PasoMision.Cuando.NOCHE else "de día"


# --- Aceptar y elegir ---

func aceptar(mision: MisionData) -> void:
	if not disponible(mision):
		return
	aceptadas.append(mision)
	_guardado[mision.id] = _nuevo_avance(mision, 0)
	# Lo que te prestan al aceptarla (la resortera del tiro al blanco)
	var inventario := get_node("/root/Inventory")
	for cosa in mision.al_aceptar:
		if not inventario.add_item(cosa):
			sobra.emit(cosa)
	# La nueva pasa a ser la que sigues (como en GTA y RDR); la anterior queda en pausa con su avance
	_guardar_activa()
	_poner_activa(mision)


# La que avanza (el diario, MisionesUI). Lo de la anterior se queda guardado. Falso si no se
# puede: con una de LUGAR en juego o con algo de la activa en brazos
func elegir(mision: MisionData) -> bool:
	if mision == activa:
		return true
	if not aceptada(mision) or not se_puede_pausar():
		return false
	_guardar_activa()
	_poner_activa(mision)
	return true


# Las de LUGAR: falso si no es su hora o ya se hizo hoy (el sitio lo dice). La activa del
# diario se aparta mientras tanto y regresa al acabar
func empezar_en_lugar(mision: MisionData) -> bool:
	if hecha_hoy(mision) or en_lugar():
		return false
	if not a_su_hora(mision.pasos[0] if not mision.pasos.is_empty() else null):
		return false
	_guardar_activa()
	_previa = activa
	_guardado[mision.id] = _nuevo_avance(mision, 0)
	_poner_activa(mision)
	return true


# Para Guardado: la que sigues y el avance de todas las aceptadas (id -> {"paso", "visitados", "tiempo"})
func avances() -> Dictionary:
	var todo := _guardado.duplicate(true)
	if activa and aceptada(activa):
		todo[activa.id] = avance(activa)
	return todo


# Al cargar una partida: las aceptadas ya estan en `aceptadas`; vuelve su avance y la que seguias (si no, la primera)
func restaurar(seguida: String, guardados: Dictionary) -> void:
	_guardado.clear()
	for mision: MisionData in aceptadas:
		var a: Dictionary = guardados.get(mision.id, {})
		var i := clampi(int(a.get("paso", 0)), 0, mision.pasos.size() - 1)
		_guardado[mision.id] = {"paso": i, "visitados": int(a.get("visitados", 0)),
				"tiempo": float(a.get("tiempo", mision.pasos[i].segundos))}
	activa = null
	var sigue := por_id(seguida)
	if sigue == null or not aceptada(sigue):
		sigue = aceptadas[0] if not aceptadas.is_empty() else null
	_poner_activa(sigue)


# {"paso", "visitados", "tiempo"} de cualquiera de las aceptadas (el diario)
func avance(mision: MisionData) -> Dictionary:
	if mision == activa:
		return {"paso": indice_paso, "visitados": visitados, "tiempo": tiempo_queda}
	return _guardado.get(mision.id, _nuevo_avance(mision, 0))


# El paso de la activa es de ruta (ESCOLTAR, LLEVAR_CARGA, DEFENDER, CAMIONETA) y ya esta en su hora: lleva a alguien o
# algo, y no se puede dejar a medias ni cambiar de mision
func ruta_en_curso() -> bool:
	var p := paso()
	return p != null and en_hora() and (p.tipo == PasoMision.Tipo.ESCOLTAR \
			or p.tipo == PasoMision.Tipo.LLEVAR_CARGA or p.tipo == PasoMision.Tipo.DEFENDER \
			or p.tipo == PasoMision.Tipo.CAMIONETA)


# Se esta jugando una de LUGAR: el diario espera
func en_lugar() -> bool:
	return activa != null and activa.inicio == MisionData.Inicio.LUGAR


func _nuevo_avance(mision: MisionData, i: int) -> Dictionary:
	var p: PasoMision = mision.pasos[i]
	return {"paso": i, "visitados": 0, "tiempo": p.segundos}


func _guardar_activa() -> void:
	if activa:
		_guardado[activa.id] = {"paso": indice_paso, "visitados": visitados, "tiempo": tiempo_queda}


func _poner_activa(mision: MisionData) -> void:
	activa = mision
	sigue_de_dia = false
	if mision == null:
		indice_paso = 0
		visitados = 0
		tiempo_queda = 0.0
		cambio.emit()
		return
	var avance: Dictionary = _guardado.get(mision.id, _nuevo_avance(mision, 0))
	_guardado.erase(mision.id)
	indice_paso = avance["paso"]
	visitados = avance["visitados"]
	meta_visitas = paso().cuantos
	tiempo_queda = avance["tiempo"]
	vida_acompanante = -1
	salida_camioneta = ""
	_ruta_hora = ruta_en_curso()
	cambio.emit()


func _entrar_paso(i: int) -> void:
	indice_paso = i
	sigue_de_dia = false
	visitados = 0
	meta_visitas = paso().cuantos
	tiempo_queda = paso().segundos
	vida_acompanante = -1
	salida_camioneta = ""
	_ruta_hora = ruta_en_curso()
	cambio.emit()
	# El jefe ya cayo (lo mataste con la mision en el diario, sin ser la activa): sigue al siguiente
	if paso().tipo == PasoMision.Tipo.JEFE_CALLE and jefe_muerto(paso().lugar):
		_avanzar.call_deferred()


# Un jefe suelto del mapa (CucarrataCalle) ya esta muerto: para siempre
func jefe_muerto(id: String) -> bool:
	return _hechas_siempre.has(JEFE + id)


func matar_jefe(id: String) -> void:
	_hechas_siempre[JEFE + id] = true
	var p := paso()
	if p != null and p.tipo == PasoMision.Tipo.JEFE_CALLE and p.lugar == id:
		_avanzar()
	else:
		cambio.emit()


# La de JEFE_CALLE con el jefe ya muerto antes de aceptarla: se cumple y se paga de una vez. Lo que te pagan
func pagar_sin_aceptar(mision: MisionData) -> int:
	_hechas[mision.id] = true
	if mision.una_vez:
		_hechas_siempre[mision.id] = true
	var pago := _cobrar(mision)
	cambio.emit()
	termino.emit(mision, true, "%s: +$%d" % [mision.nombre, pago])
	return pago


func _avanzar() -> void:
	if indice_paso + 1 < activa.pasos.size():
		_entrar_paso(indice_paso + 1)
	else:
		_completar()


func _process(delta: float) -> void:
	if activa == null:
		return
	# Se acabo la hora con la ruta en camino: los cuicos (amanecer) o la oscuridad
	var en_ruta := ruta_en_curso()
	if _ruta_hora and not en_ruta:
		_ruta_hora = false
		fallar(_texto_ruta_perdida(paso()))
		return
	_ruta_hora = en_ruta
	if not en_hora():
		return
	# En DEFENDER el tiempo es lo que aguantas (defendiendo()), y al acabarse ganas
	if tiempo_queda > 0.0 and paso().tipo != PasoMision.Tipo.DEFENDER:
		tiempo_queda -= delta
		if tiempo_queda <= 0.0:
			fallar("Se te fue el tiempo. Mañana será.")
			return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = REVISAR_CADA
	if paso().tipo == PasoMision.Tipo.TENER_OBJETOS and tiene_objetos(paso()):
		_avanzar()


# Cuantos de `producto` te faltan para las misiones que traes (lo que pide el siguiente paso de tener o entregar de
# cada una, menos lo que ya traes). Las tiendas te fian eso si no te alcanza: gastarte el dinero en otra cosa no
# puede trabar una mision (JJ, 2026-12-04)
func falta_para_misiones(producto: InventoryItemData) -> int:
	return maxi(reservado(producto) - _unidades().count(producto), 0)


# Cuantos de `producto` piden tus misiones aceptadas (su siguiente paso de tener o entregar): esos no se los come la Q
# (Inventory.mejor_curacion) ni el fiado los cobra (JJ compro un Jarritos de dos y se quedo atorado, 2026-12-05)
func reservado(producto: InventoryItemData) -> int:
	var pide := 0
	for mision: MisionData in aceptadas:
		for k in range(int(avance(mision)["paso"]), mision.pasos.size()):
			var p: PasoMision = mision.pasos[k]
			if (p.tipo == PasoMision.Tipo.TENER_OBJETOS or p.tipo == PasoMision.Tipo.ENTREGAR) and not p.objetos.is_empty():
				pide += p.objetos.count(producto)
				break
	return pide


# Cuantos de lo que pide el paso ya traes, y cuantos pide: el "(1/2)" del texto de abajo
func avance_objetos(p: PasoMision) -> Vector2i:
	var hay: Array = _unidades()
	var tienes := 0
	for pedido in p.objetos:
		var i := hay.find(pedido)
		if i >= 0:
			hay.remove_at(i)
			tienes += 1
	return Vector2i(tienes, p.objetos.size())


# Lo que te falta para el paso, en palabras ("1 Jarritos"); "" si ya lo traes todo
func texto_falta(p: PasoMision) -> String:
	var hay: Array = _unidades()
	var faltan := {}
	for pedido in p.objetos:
		var i := hay.find(pedido)
		if i >= 0:
			hay.remove_at(i)
		else:
			faltan[pedido] = int(faltan.get(pedido, 0)) + 1
	var partes: PackedStringArray = []
	for pedido: InventoryItemData in faltan:
		partes.append("%d %s" % [faltan[pedido], pedido.item_name])
	return ", ".join(partes)


# Lo que traes, contando cada unidad: la mochila y la ropa de Equipo (los tenis del yonke se ponen solos)
func _unidades() -> Array:
	var hay: Array = get_node("/root/Inventory").unidades().duplicate()
	var bonos := get_node_or_null("/root/Bonos")
	if bonos:
		hay.append_array(bonos.ropa_tenida)
	return hay


# Cuenta repetidos: pedir dos galones son dos en el inventario
func tiene_objetos(p: PasoMision) -> bool:
	var hay: Array = _unidades()
	for pedido in p.objetos:
		var i := hay.find(pedido)
		if i < 0:
			return false
		hay.remove_at(i)
	return true


func visitado() -> void:
	if activa == null or not en_hora():
		return
	var tipo := paso().tipo
	if tipo != PasoMision.Tipo.VISITAR and tipo != PasoMision.Tipo.LLEVAR_CARGA \
			and tipo != PasoMision.Tipo.ENTRAR_A and tipo != PasoMision.Tipo.CAMIONETA:
		return
	var pago := roundi(paso().pesos_por_entrega * get_node("/root/Personaje").factor_paga())
	if (tipo == PasoMision.Tipo.LLEVAR_CARGA or tipo == PasoMision.Tipo.CAMIONETA) and pago > 0:
		get_node("/root/Cartera").pesos += pago
		entrega.emit(pago)
	visitados += 1
	if visitados >= meta_visitas:
		_avanzar()
	else:
		cambio.emit()


# RECOGER con varias piezas (`cuantos`, las de la antena): cada una paga `pesos_por_entrega`
func pieza_recogida() -> void:
	if activa == null or paso().tipo != PasoMision.Tipo.RECOGER or not en_hora():
		return
	var pago := roundi(paso().pesos_por_entrega * get_node("/root/Personaje").factor_paga())
	if pago > 0:
		get_node("/root/Cartera").pesos += pago
		entrega.emit(pago)
	visitados += 1
	if visitados >= meta_visitas:
		_avanzar()
	else:
		cambio.emit()


func recogido() -> void:
	if activa and paso().tipo == PasoMision.Tipo.RECOGER and en_hora():
		_avanzar()


# CAZAR: bajaron al zombi marcado
func cazado() -> void:
	if activa and paso().tipo == PasoMision.Tipo.CAZAR and en_hora():
		_avanzar()


# ESCOLTAR: los dos llegaron
func escoltado() -> void:
	if activa and paso().tipo == PasoMision.Tipo.ESCOLTAR and en_hora():
		_avanzar()


# DEFENDER: otro segundo aguantado (MisionesMundo, solo si estas en el lugar); al acabar, ganas
func defendiendo(delta: float) -> void:
	if activa == null or paso().tipo != PasoMision.Tipo.DEFENDER or not en_hora():
		return
	tiempo_queda -= delta
	if tiempo_queda <= 0.0:
		_avanzar()


# ESCOLTAR, DEFENDER o CAMIONETA: lo mataron los zombis
func acompanante_cayo() -> void:
	if not ruta_en_curso() or paso().tipo == PasoMision.Tipo.LLEVAR_CARGA:
		return
	if paso().tipo == PasoMision.Tipo.CAMIONETA:
		fallar("La camioneta no aguantó. Se perdió el agua.")
	else:
		fallar("Lo perdiste. No debiste dejarlo solo.")


# Te desmayaste: lo que llevabas o a quien llevabas se pierde
func desmayo() -> void:
	if ruta_en_curso():
		fallar(_texto_ruta_perdida(paso()))


func _texto_ruta_perdida(p: PasoMision) -> String:
	if p.tipo == PasoMision.Tipo.ESCOLTAR:
		return "Se te acabó la noche y lo dejaste a su suerte." if p.cuando == PasoMision.Cuando.NOCHE \
				else "Se hizo de noche y lo dejaste a su suerte."
	if p.tipo == PasoMision.Tipo.DEFENDER:
		return "No aguantaste hasta el final y el lugar se perdió."
	if p.tipo == PasoMision.Tipo.CAMIONETA:
		return "Amaneció con la camioneta en la calle: los cerdos se la llevaron." if not es_noche \
				else "Te desmayaste y la camioneta siguió sin ti."
	if p.cuando == PasoMision.Cuando.CUALQUIERA or sigue_de_dia:
		return "Te desmayaste y la caja se perdió." if p.soltable else "Te desmayaste y la carga se perdió."
	return "Te amaneció con la carga: los cerdos se la llevaron." if p.cuando == PasoMision.Cuando.NOCHE \
			else "Se hizo de noche con la carga encima y la perdiste."


# Con el que dio la mision. Falso si todavia no le traes lo que pidio
func entregar() -> bool:
	if activa == null or paso().tipo != PasoMision.Tipo.ENTREGAR or not en_hora() \
			or not tiene_objetos(paso()):
		return false
	var inventario := get_node("/root/Inventory")
	for pedido in paso().objetos:
		inventario.remove_item(inventario.items.find(pedido))
	_avanzar()
	return true


func _completar() -> void:
	var mision := activa
	_quitar(mision)
	if mision.una_vez:
		_hechas_siempre[mision.id] = true
	var pago := _cobrar(mision)
	_siguiente()
	termino.emit(mision, true, "%s: +$%d" % [mision.nombre, pago])


# Lo que se gana al cumplirla (pesos, pieza de mapa, premios y sus banderas); lo que te pagaron
func _cobrar(mision: MisionData) -> int:
	var pago: int = pagos_especiales.get(mision.id, mision.pesos)
	pagos_especiales.erase(mision.id)
	if mision.id == "guardia_reja":
		guardias_reja += 1
	if mision.id == "antena_sofia":
		antena_instalada = true
	if mision.id == "decreto_47":
		decreto_47 = true
	# El filtro robado de la Puri-GelA: el padre limpia mas agua al dia (F3)
	if mision.id == "filtro_capilla":
		capilla_cupo += CAPILLA_FILTRO
	if mision.pieza_de_mapa:
		var piezas := get_node("/root/PiezasMapa")
		var falta: int = piezas.siguiente_faltante()
		if falta >= 0:
			piezas.recoger(falta)
		else:
			pago += mision.pesos_si_sobra
	# Lo que te pagan depende de quien cree que eres (Personaje.gd); los objetos no
	pago = roundi(pago * get_node("/root/Personaje").factor_paga())
	get_node("/root/Cartera").pesos += pago
	var inventario := get_node("/root/Inventory")
	for premio in mision.premios:
		if not inventario.add_item(premio):
			sobra.emit(premio)
	return pago


# Se te perdio lo que cargabas (lo soltaste y no lo levantaste a tiempo, MisionesMundo): la mision se reinicia, sin
# contarla como hecha hoy, para que el dador te la vuelva a dar desde cero (JJ, 2026-12-05)
func reiniciar_mision(mision: MisionData, texto: String) -> void:
	if mision == null or not aceptadas.has(mision):
		return
	carga_suelta = {}
	aceptadas.erase(mision)
	_guardado.erase(mision.id)
	if activa == mision:
		activa = null
		_siguiente()
	termino.emit(mision, false, texto)


func fallar(texto: String) -> void:
	if activa == null:
		return
	var mision := activa
	_quitar(mision)
	_siguiente()
	termino.emit(mision, false, texto)


func _quitar(mision: MisionData) -> void:
	_hechas[mision.id] = true
	aceptadas.erase(mision)
	_guardado.erase(mision.id)
	if mision.id == "camioneta_gabriel":
		arranque_camioneta = Vector3.INF
	activa = null


# Al acabar una: la que estaba antes de la de LUGAR, o la primera del diario que quede.
# Sin diario todavia (S1b), asi no se queda nada parado
func _siguiente() -> void:
	var sigue := _previa if _previa != null else (aceptadas[0] if not aceptadas.is_empty() else null)
	_previa = null
	_poner_activa(sigue)


# Al avisar que va a oscurecer: la gente ya no ofrece
func atardecer() -> void:
	ofreciendo = false
	cambio.emit()


# Ya no falla nada: lo que es de dia espera a mañana
func anochecer() -> void:
	ofreciendo = false
	es_noche = true
	sigue_de_dia = false
	cambio.emit()


func amanecer() -> void:
	ofreciendo = true
	# Con el agua en camino no se pierde: sigue de dia (S3)
	var p := paso()
	if es_noche and p != null and p.ilegal and p.tipo == PasoMision.Tipo.LLEVAR_CARGA and p.cuando == PasoMision.Cuando.NOCHE:
		sigue_de_dia = true
	es_noche = false
	_hechas.clear()
	# Lo que dejaste en la capilla ya esta limpio
	capilla_listas += capilla_dejadas
	capilla_dejadas = 0
	cambio.emit()


# Escena nueva: no se sabe la hora hasta que el Ciclo la diga (anochecio sale en su primer cuadro);
# una ruta en curso no debe fallar por ese cuadro de duda
func cambio_de_escena() -> void:
	es_noche = false
	_ruta_hora = false


# Partida nueva (Inicio, la safehouse): no al cambiar de escena
func reiniciar() -> void:
	PasoJefe.reiniciar()
	activa = null
	aceptadas.clear()
	_guardado.clear()
	_previa = null
	manos_ocupadas = false
	vida_acompanante = -1
	salida_camioneta = ""
	pagos_especiales.clear()
	arranque_camioneta = Vector3.INF
	reja_guardia = ""
	guardias_reja = 0
	clinica = ""
	antena_instalada = false
	bodega_gela_abierta = false
	palacio_abierto = false
	decreto_47 = false
	reja_desgaste = 0.0
	reja_enfriamiento = 0
	reja_falla = ""
	evento_reintentos = 0
	tinaco_perdido = false
	capilla_dejadas = 0
	capilla_listas = 0
	capilla_cupo = CAPILLA_CUPO
	reja_forzar = false
	sin_tutorial = false
	SitiosTinaco.elegido = -1
	_ruta_hora = false
	sigue_de_dia = false
	indice_paso = 0
	ofreciendo = true
	es_noche = false
	tiempo_queda = 0.0
	hay_objetivo = false
	objetivo_letra = ""
	pistas_hechas.clear()
	carga_suelta = {}
	dadores.clear()
	puntos_vistos.clear()
	_hechas.clear()
	_hechas_siempre.clear()
	# Fuera de la campana los especiales vuelven a los de prueba (la campana los vuelve a poner)
	Player.golpe_cargado = Player.ESPECIALES_DE_PRUEBA
	Player.giro_aereo = Player.ESPECIALES_DE_PRUEBA
	Player.estocada_aerea = Player.ESPECIALES_DE_PRUEBA
	cambio.emit()
