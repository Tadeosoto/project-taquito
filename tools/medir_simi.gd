extends Node

# Mide el rendimiento de la pelea con el Simi (debug-simi). Necesita ventana (sin ella no hay GPU):
#
#   godot --path . --display-driver wayland tools/medir_simi.tscn
#   godot --path . tools/medir_simi.tscn -- --apagar=Gente,Arboles   quita nodos del mapa para ver cuanto pesan
#
# Mide, de noche y siempre en el mismo lugar: lejos (base), baila (lo ves, sin pelea), pelea sin
# zombis, pelea con la turba (tope de Zombis.MAX_TOTAL) y pelea con la turba bailando. Una linea MEDIR
# por fase, con la cuenta de zombis despiertos. Compara antes y despues de un cambio.

const CARGA := 8.0
const MEDICION := 8.0

var _jugador: Player
var _planicie: Node
var _zombis: Zombis
var _salud: Node
var _rid: RID


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var mapa: Node = load("res://scenes/map_test.tscn").instantiate()
	add_child(mapa)
	_jugador = mapa.get_node("Player")
	_planicie = mapa.get_node("SimiBailador")
	_zombis = mapa.get_node("Zombis")
	_salud = get_node("/root/Salud")
	_rid = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_rid, true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--apagar="):
			for nombre in arg.trim_prefix("--apagar=").split(","):
				var n := mapa.get_node_or_null(nombre)
				if n:
					n.queue_free()
					print("MEDIR sin %s" % nombre)
	var ciclo := get_tree().get_first_node_in_group("ciclo")
	if ciclo:
		ciclo.saltar(true)
		ciclo.retener_noche = true
	get_node("/root/Misiones").es_noche = true
	_poner(Vector3(300.0, 1.2, 650.0))
	await get_tree().create_timer(CARGA).timeout
	await _fases()
	get_tree().quit()


func _process(_delta: float) -> void:
	_salud.vida = _salud.vida_max
	get_node("/root/Misiones").es_noche = true


func _poner(donde: Vector3) -> void:
	_zombis.limpiar()
	_jugador.global_position = donde
	_jugador.velocity = Vector3.ZERO


func _fases() -> void:
	var c := SimiPlanicie.CENTRO
	# Lejos: el Simi ni existe todavia (APARECE 250 m)
	_poner(c + Vector3(-300.0, 1.2, 0.0))
	await get_tree().create_timer(CARGA).timeout
	await _medir("lejos")
	# Baila: a 100 m lo ves bailando, sin pelea
	_poner(c + Vector3(-100.0, 1.2, 0.0))
	await get_tree().create_timer(CARGA).timeout
	await _medir("baila")
	# Pelea sin zombis
	_poner(c + Vector3(-30.0, 1.2, 0.0))
	await get_tree().create_timer(3.0).timeout
	_zombis.limpiar()
	await _medir("pelea_sin_zombis")
	# Otra vez: la primera incluye compilar shaders y armar cosas; esta es la de regimen
	await _medir("pelea_sin_zombis_2")
	# Lo mismo sin dibujar al Simi: cuanto de lo de arriba es su malla (y sus sombras)
	_planicie.jefe.visible = false
	await _medir("pelea_simi_oculto")
	_planicie.jefe.visible = true
	# Pelea con la turba al maximo
	_zombis.aparecer_turba(Zombis.MAX_TOTAL)
	await get_tree().create_timer(6.0).timeout
	await _medir("pelea_turba")
	# La misma turba ya bailando en anillos
	await get_tree().create_timer(10.0).timeout
	await _medir("pelea_turba_baila")
	# Sin la fisica de los zombis: cuanto de lo de arriba es de ellos (script + move_and_slide)
	for z: Zombie in Zombie.activos:
		z.set_physics_process(false)
	await _medir("turba_sin_fisica")
	for z: Zombie in Zombie.activos:
		z.set_physics_process(true)
	# Sin su animacion: el costo de los 30 esqueletos
	for z: Zombie in Zombie.activos:
		z.set_process(false)
		for ap in z.find_children("*", "AnimationPlayer", true, false):
			ap.active = false
	await _medir("turba_sin_anim")


func _medir(nombre: String) -> void:
	var cuadros: Array[float] = []
	var proceso := 0.0
	var fisica := 0.0
	var gpu := 0.0
	var llamadas := 0.0
	var primitivas := 0.0
	var objetos := 0.0
	var antes := Time.get_ticks_usec()
	var fin := antes + int(MEDICION * 1000000.0)
	var zombis := 0
	var bailando := 0
	while antes < fin:
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		cuadros.append((ahora - antes) / 1000.0)
		antes = ahora
		proceso += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(_rid)
		llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		primitivas += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		objetos += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		zombis = maxi(zombis, Zombie.activos.size())
		bailando = 0
		for z: Zombie in Zombie.activos:
			bailando += 1 if z.bailando else 0
	var n := float(cuadros.size())
	var total := 0.0
	for c in cuadros:
		total += c
	cuadros.sort()
	var jefe = _planicie.jefe
	print("MEDIR %-18s fps=%4.0f peor1%%=%5.1fms max=%5.1fms cpu=%4.1fms fisica=%4.1fms gpu=%4.1fms llamadas=%5.0f prim=%4.0fk objetos=%5.0f zombis=%d bailando=%d simi_activo=%s" % [
		nombre, n / (total / 1000.0), cuadros[int(n * 0.99)], cuadros[-1], proceso / n, fisica / n, gpu / n,
		llamadas / n, primitivas / n / 1000.0, objetos / n, zombis, bailando, str(jefe != null and jefe.activa)])
