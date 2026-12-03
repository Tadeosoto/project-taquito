extends Node
# Video del menu (InventoryUI) recorriendo todas las pestañas con teclas de verdad (con sonido):
#   godot --path . --write-movie <dir>/menu.avi --fixed-fps 30 tools/menu/video_menu.tscn
# Necesita ventana. Mismas cosas de prueba que fotos_menu.gd.

const COSAS := ["res://resources/productos/botiquin.tres", "res://resources/productos/vaporub.tres",
	"res://resources/productos/gansito.tres", "res://resources/productos/molotov.tres",
	"res://resources/productos/sal.tres", "res://resources/productos/galon_agua.tres",
	"res://resources/productos/tablas.tres", "res://resources/productos/la_tinaquera.tres",
	"res://resources/productos/machete_reforzado.tres", "res://resources/equipo/botas_obra.tres",
	"res://resources/taller/medalla_virgen.tres"]



func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var inv := get_node("/root/Inventory")
	inv.set("infinito", true)
	inv.vaciar()
	for ruta in COSAS:
		inv.add_item(load(ruta))
	inv.add_item(load("res://resources/productos/gansito.tres"))
	inv.add_item(load("res://resources/productos/molotov.tres"))
	inv.mochila = load("res://resources/productos/mochila_verde.tres")
	inv.cangurera = load("res://resources/productos/cangurera.tres")
	var til := get_node_or_null("/root/Tiliches")
	if til:
		til.dar_varios({"lata": 6, "varilla": 3, "hilacha": 2, "liga": 9, "frijol_rojo": 1, "cuarzo": 1})
	var bonos := get_node("/root/Bonos")
	bonos.puestos = [load("res://resources/taller/escapulario.tres"), load("res://resources/taller/ojo_venado.tres")]
	bonos.ropa["armadura"] = load("res://resources/equipo/chaleco_llanta.tres")
	inv.bolsillos["curar"] = load("res://resources/productos/botiquin.tres")
	inv.bolsillos["lanzar"] = load("res://resources/productos/molotov.tres")
	var ui: CanvasLayer = load("res://scenes/InventoryUI.tscn").instantiate()
	add_child(ui)
	await _cuadros(20)
	await _tecla("inventory_toggle", 25)
	# Mochila: moverse por la cuadricula y los bolsillos
	for a in ["inspect_right", "inspect_right", "inspect_right", "inspect_down", "inspect_left", "inspect_down", "inspect_down", "inspect_up", "inspect_up", "inspect_up"]:
		await _tecla(a, 10)
	# Enter abre los comandos, flechas entre ellos, Esc regresa
	await _tecla("inventory_confirm", 15)
	await _tecla("inspect_right", 12)
	await _tecla("inspect_right", 12)
	await _tecla("inventory_back", 20)
	# Equipo
	await _tecla("inventory_tab_next", 30)
	for a in ["inspect_down", "inspect_down", "inspect_right", "inspect_right", "inspect_up", "inspect_left", "inspect_left"]:
		await _tecla(a, 12)
	await _tecla("inventory_confirm", 25)
	await _tecla("inventory_confirm", 25)
	# Mapa
	await _tecla("inventory_tab_next", 30)
	await _tecla("inspect_zoom_in", 20)
	await _tecla("inspect_zoom_out", 20)
	# Libreta: el Diario y luego el Bestiario (cambios de hoja)
	await _tecla("inventory_tab_next", 25)
	for a in ["inspect_down", "inspect_up"]:
		await _tecla(a, 12)
	await _tecla("inventory_journal", 25)
	for a in ["inspect_down", "inspect_down", "inspect_right", "inspect_left"]:
		await _tecla(a, 14)
	# Tazos: Habilidades y luego el Album
	await _tecla("inventory_tab_next", 25)
	for a in ["inspect_right", "inspect_right", "inspect_down"]:
		await _tecla(a, 10)
	await _tecla("inventory_skills", 25)
	for a in ["inspect_right", "inspect_right", "inspect_down"]:
		await _tecla(a, 10)
	# Tiliches
	await _tecla("inventory_tab_next", 25)
	for a in ["inspect_down", "inspect_down", "inspect_right"]:
		await _tecla(a, 10)
	# De regreso a la Mochila con Q y cerrar
	await _tecla("inventory_tab_next", 25)
	await _tecla("inventory_tab_prev", 20)
	await _tecla("inventory_tab_next", 20)
	await _tecla("inventory_toggle", 25)
	get_tree().paused = false
	get_tree().quit()


func _tecla(accion: String, espera: int) -> void:
	for pulsada in [true, false]:
		var ev := InputEventAction.new()
		ev.action = accion
		ev.pressed = pulsada
		Input.parse_input_event(ev)
		await _cuadros(2)
	await _cuadros(espera)


func _cuadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame
