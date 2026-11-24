extends Node

# Busca que nodo de map_test pesa mas: mide, quita un nodo, mide otra vez, y asi sigue (acumulado).
# El orden importa un poco (lo que quitas antes ya no cuenta despues), pero el salto de cada
# linea dice cuanto costaba ese nodo. Necesita ventana:
#
#   godot --path . --display-driver wayland tools/buscar_peso.tscn
#   godot --path . tools/buscar_peso.tscn -- --noche      de noche (Zombis, Gente, etc.)
#
# Cada linea PESO trae cuadros (ms, mediana, que aguanta mejor el ruido), cpu, fisica, gpu y draw calls.

const CARGA := 10.0
const MEDICION := 3.0
# No se quitan: sin ellos el juego se rompe o no hay nada que medir
const NO_QUITAR := ["Player", "WorldEnvironment", "DirectionalLight3D", "PS1_Postprocess", "Ciclo", "Inventory",
	"Cartera", "Salud", "Misiones", "Personaje", "Registro", "Pruebas", "Mejoras"]

var _mapa: Node
var _rid: RID


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_mapa = load("res://scenes/map_test.tscn").instantiate()
	add_child(_mapa)
	_rid = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_rid, true)
	var ciclo := _mapa.get_node("Ciclo")
	if "--noche" in OS.get_cmdline_user_args():
		ciclo.saltar(true)
		ciclo.retener_noche = true
	await get_tree().create_timer(CARGA).timeout
	await _medir("(todo)")
	await _medir("(todo, otra vez)")
	for hijo in _mapa.get_children():
		if hijo.name in NO_QUITAR or hijo is Camera3D:
			continue
		var nombre := String(hijo.name)
		hijo.queue_free()
		await get_tree().create_timer(1.0).timeout
		await _medir("sin " + nombre)
	get_tree().quit()


func _medir(nombre: String) -> void:
	var cuadros: Array[float] = []
	var proceso := 0.0
	var fisica := 0.0
	var gpu := 0.0
	var llamadas := 0.0
	var antes := Time.get_ticks_usec()
	var fin := antes + int(MEDICION * 1000000.0)
	while antes < fin:
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		cuadros.append((ahora - antes) / 1000.0)
		antes = ahora
		proceso += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(_rid)
		llamadas += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var n := float(cuadros.size())
	cuadros.sort()
	print("PESO %-22s mediana=%5.1fms (%3.0f fps) cpu=%4.1fms fisica=%4.1fms gpu=%4.1fms llamadas=%5.0f nodos=%d" % [
		nombre, cuadros[int(n / 2)], 1000.0 / cuadros[int(n / 2)], proceso / n, fisica / n, gpu / n, llamadas / n,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
