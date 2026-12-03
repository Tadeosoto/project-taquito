extends Node
# Fotos de la pantalla del taller de La Chava (TallerUI) con tiliches de prueba, una por pestaña:
#   godot --path . tools/taller/foto_taller.tscn -- --salida=<dir>
# Necesita ventana. Guarda <dir>/taller_<n>.png y sale.

var _salida := "user://fotos_taller"


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--salida="):
			_salida = arg.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(_salida)
	var inv := get_node("/root/Inventory")
	inv.vaciar()
	inv.cangurera = load("res://resources/productos/cangurera.tres")
	get_node("/root/Tiliches").dar_varios({"lata": 7, "liga": 3, "hilacha": 5, "tela": 2, "frijol_rojo": 4, "varilla": 1})
	get_node("/root/Cartera").pesos = 120
	inv.add_item(load("res://resources/taller/tubo.tres"))
	var fondo := ColorRect.new()
	fondo.color = Color(0.18, 0.15, 0.13)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var ui: TallerUI = TallerUI.new()
	add_child(ui)
	for p in ui.PESTANAS.size():
		ui.pestana = p
		ui.elegida = 1 if p == 1 else 0
		ui._actualizar()
		for i in 5:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var imagen := get_viewport().get_texture().get_image()
		imagen.resize(640, 480, Image.INTERPOLATE_NEAREST)
		imagen.save_png(_salida.path_join("taller_%d.png" % p))
	get_tree().quit()
