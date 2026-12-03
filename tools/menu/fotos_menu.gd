extends Node
# Fotos de cada pestaña del menu (InventoryUI) con cosas de prueba, para revisar el diseño:
#   godot --path . tools/menu/fotos_menu.tscn -- --salida=<dir>
# Necesita ventana. Guarda <dir>/<pestana>.png a 640x480 y sale.

const COSAS := ["res://resources/productos/botiquin.tres", "res://resources/productos/vaporub.tres",
	"res://resources/productos/gansito.tres", "res://resources/productos/molotov.tres",
	"res://resources/productos/sal.tres", "res://resources/productos/galon_agua.tres",
	"res://resources/productos/tablas.tres", "res://resources/productos/la_tinaquera.tres",
	"res://resources/productos/machete_reforzado.tres", "res://resources/equipo/botas_obra.tres",
	"res://resources/taller/medalla_virgen.tres"]

var _salida := "user://fotos_menu"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--salida="):
			_salida = arg.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(_salida)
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
	await _cuadros(10)
	ui.abrir(false)
	var pestanas: Array = ui.PESTANAS_MENU if "PESTANAS_MENU" in ui else []
	if pestanas.is_empty():
		await _foto("mochila")
	for i in pestanas.size():
		ui.ir_a_pestana(i)
		await _cuadros(20)
		await _foto(String(pestanas[i]).to_lower().replace("á", "a"))
		# Libreta y Tazos tienen dos partes: tambien la segunda
		if ui.get("PARTES") and ui.PARTES.has(i):
			ui._tecla_partes("inventory_journal" if i == ui.LIBRETA else "inventory_skills")
			await _cuadros(20)
			await _foto(String(pestanas[i]).to_lower() + "_2")
	get_tree().paused = false
	get_tree().quit()


func _cuadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var imagen := get_viewport().get_texture().get_image()
	imagen.resize(640, 480, Image.INTERPOLATE_NEAREST)
	imagen.save_png(_salida.path_join(nombre + ".png"))
	print("foto ", nombre)
