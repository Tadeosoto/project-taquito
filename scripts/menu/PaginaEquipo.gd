extends Control

# La pestaña Equipo del menu (InventoryUI, estado EQUIPO; maqueta en docs/ux/equipo/). Una fila
# por tipo con sus cuatro niveles (docs/items.md 4.2) y dos lugares ★ para lo escondido en el mapa;
# a la derecha lo que traes puesto (arma, de fuego, dos amuletos, armadura y botas), tus numeros y
# lo que esta bajo el cursor. Espacio se pone o se quita lo elegido. Los modelos van en el mundo 3D
# del menu (InventoryUI.modelo_en); lo que no tienes sale en silueta.

const S := 33.0                  # lado de un lugar
const G := 5.0                   # hueco entre lugares
const X0 := 100.0
const Y0 := 82.0
const ESCONDIDOS := 2            # columnas ★ por fila
const CAJA := Rect2(352.0, 60.0, 258.0, 186.0)
const NUMEROS := Rect2(352.0, 252.0, 258.0, 34.0)
const INFO := Rect2(352.0, 292.0, 258.0, 136.0)
const FOTO := Rect2(408.0, 66.0, 146.0, 174.0)   # el personaje, en 3D
const PROTAGONISTA := "res://scenes/protagonista.tscn"
const COLORES_ESTADO := {"Bien": Color(0.75, 1.0, 0.6), "Herido": Color(1.0, 0.85, 0.1), "Grave": Color(1.0, 0.3, 0.25)}
# Lo que traes puesto: nombre, donde va, que dice abajo
const PUESTOS := [["arma", Vector2(363, 70), "Arma"], ["fuego", Vector2(363, 128), "De fuego"],
	["amuleto0", Vector2(363, 186), "Amuleto 1"], ["armadura", Vector2(564, 70), "Armadura"],
	["botas", Vector2(564, 128), "Botas"], ["amuleto1", Vector2(564, 186), "Amuleto 2"]]
const PISTOLA_MODELO := "res://models/armas/pistola_mk23/pistola_mk23.scn"
# Cada fila: nombre (vacio = sigue la de arriba) y sus cuatro niveles. Un lugar es un .tres, o un
# modelo con nombre cuando la pieza todavia no existe en el juego (sale en silueta, no se tiene)
const FILAS := [
	["Filo", [{"tres": "res://resources/productos/machete.tres"}, {"tres": "res://resources/productos/machete_reforzado.tres"},
		{"tres": "res://resources/taller/machete_canero.tres"}, {"tres": "res://resources/taller/macheton_84.tres"}]],
	["Pesadas", [{"tres": "res://resources/taller/tubo.tres"}, {"tres": "res://resources/taller/marro.tres"},
		{"tres": "res://resources/taller/bate_puas.tres"},
		{"modelo": "res://models/taller/femur_cobalto/femur_cobalto.scn", "nombre": "Fémur con púas de cobalto"}]],
	["De fuego", [{"fuego": "pistola", "nombre": "Pistola", "modelo": PISTOLA_MODELO},
		{"tres": "res://resources/productos/la_tinaquera.tres"}, {"tres": "res://resources/productos/la_chicharra.tres"},
		{"tres": "res://resources/productos/la_matraca.tres"}]],
	["Armadura", [{"tres": "res://resources/equipo/coderas_rodilleras.tres"}, {"tres": "res://resources/equipo/faja.tres"},
		{"tres": "res://resources/equipo/chaleco_llanta.tres"}, {"tres": "res://resources/equipo/chamarra_machetes.tres"}]],
	["Botas", [{"tres": "res://resources/equipo/tenis_tianguis.tres"}, {"tres": "res://resources/equipo/botas_obra.tres"},
		{"tres": "res://resources/equipo/botas_casquillo.tres"}, {"tres": "res://resources/equipo/botas_84.tres"}]],
	["Amuletos", [{"tres": "res://resources/taller/escapulario.tres"},
		{"modelo": "res://models/taller/collar_obsidiana/collar_obsidiana.scn", "nombre": "Collar de obsidiana"},
		{"tres": "res://resources/taller/medalla_san_judas.tres"}, {"tres": "res://resources/taller/liston_virgen.tres"}]],
	["", [{"tres": "res://resources/taller/ojo_venado.tres"}, {"tres": "res://resources/taller/medalla_virgen.tres"},
		{"tres": "res://resources/taller/pulsera_san_benito.tres"},
		{"modelo": "res://models/taller/collar_santa_muerte/collar_santa_muerte.scn", "nombre": "Collar de la Santa Muerte"}]],
]

var ui: Node                     # InventoryUI: el mundo 3D, los mensajes y la foto
var pivot: Node3D                # donde van los modelos de esta pagina
var fila := 0
var columna := 0
var _lugares := []               # [fila][columna] -> {item, escena, nombre, fuego}
var _y_filas: Array[float] = []
var _lienzo: Control
var _numeros: Array[Label] = []
var _info_nombre: Label
var _info_tipo: Label
var _info_texto: RichTextLabel
var _info_accion: Label
var _textos_puestos := {}        # nombre -> Label de abajo
var _info_modelo: Node3D
var _jugador_modelo: Node3D       # la copia del personaje en el cuadro de en medio
var _estado: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	for f in FILAS:
		var fila_lugares := []
		for lugar: Dictionary in f[1]:
			var dato := {"item": null, "escena": null, "nombre": lugar.get("nombre", ""), "fuego": lugar.get("fuego", "")}
			if lugar.has("tres") and ResourceLoader.exists(lugar["tres"]):
				dato["item"] = load(lugar["tres"])
				dato["nombre"] = dato["item"].item_name
				dato["escena"] = dato["item"].inspection_model
			if dato["escena"] == null and lugar.has("modelo") and ResourceLoader.exists(lugar["modelo"]):
				dato["escena"] = load(lugar["modelo"])
			fila_lugares.append(dato)
		_lugares.append(fila_lugares)
	_armar()


func _armar() -> void:
	var y := Y0
	for i in FILAS.size():
		var nombre: String = FILAS[i][0]
		if nombre != "" and i > 0:
			y += 6.0
		_y_filas.append(y)
		if nombre != "":
			var l := MenuEstilo.label(self, nombre, 13, MenuEstilo.CREMA, Vector2(14.0, y + 8.0), X0 - 22.0)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		for c in 4 + ESCONDIDOS:
			var r := _rect(i, c)
			if c < 4:
				MenuEstilo.panel(self, r, MenuEstilo.CASILLA_VACIA, MenuEstilo.ORILLA_CASILLA, 1, 5).name = "L%d_%d" % [i, c]
		y += S + G
	for c in 4:
		var t: String = ["I", "II", "III", "IV"][c]
		var l := MenuEstilo.label(self, t, 12, MenuEstilo.GRIS, Vector2(X0 + c * (S + G), Y0 - 18.0), S)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MenuEstilo.label(self, "", 11, MenuEstilo.ORO_OSC, Vector2(X0 + 12.0, y - 2.0)).name = "Escondidos"
	# Derecha
	MenuEstilo.panel(self, CAJA, MenuEstilo.CAJA, MenuEstilo.ORO_OSC, 1, 8)
	for p in PUESTOS:
		var pos: Vector2 = p[1]
		MenuEstilo.panel(self, Rect2(pos, Vector2(S, S)), MenuEstilo.CASILLA, MenuEstilo.ORO, 2, 5).name = "P_" + p[0]
		var l := MenuEstilo.label(self, p[2], 10, MenuEstilo.GRIS, Vector2(pos.x + S / 2.0 - 35.0, pos.y + S + 1.0), 70.0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_textos_puestos[p[0]] = l
	_estado = MenuEstilo.label(self, "", 12, MenuEstilo.CREMA, Vector2(FOTO.position.x, FOTO.end.y - 16.0), FOTO.size.x)
	_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	MenuEstilo.panel(self, NUMEROS, MenuEstilo.CAJA, MenuEstilo.ORO_OSC, 1, 6)
	for k in 4:
		var x: float = NUMEROS.position.x + 10.0 + [0.0, 54.0, 130.0, 196.0][k]
		MenuEstilo.label(self, ["Vida", "Protección", "Aguante", "Golpe"][k], 10, MenuEstilo.GRIS, Vector2(x, NUMEROS.position.y + 1.0))
		_numeros.append(MenuEstilo.label(self, "", 13, MenuEstilo.CREMA, Vector2(x, NUMEROS.position.y + 13.0), 60.0))
	MenuEstilo.panel(self, INFO, MenuEstilo.CAJA, MenuEstilo.ORO, 2, 8)
	_info_nombre = MenuEstilo.label(self, "", 18, MenuEstilo.ORO, INFO.position + Vector2(72.0, 6.0), INFO.size.x - 80.0)
	_info_tipo = MenuEstilo.label(self, "", 11, MenuEstilo.GRIS, INFO.position + Vector2(72.0, 30.0), INFO.size.x - 80.0)
	_info_texto = RichTextLabel.new()
	_info_texto.bbcode_enabled = true
	_info_texto.scroll_active = false
	_info_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_texto.add_theme_font_override("normal_font", MenuEstilo.FUENTE)
	_info_texto.add_theme_font_size_override("normal_font_size", 12)
	_info_texto.add_theme_color_override("default_color", MenuEstilo.CREMA)
	_info_texto.position = INFO.position + Vector2(12.0, 64.0)
	_info_texto.size = Vector2(INFO.size.x - 24.0, 52.0)
	add_child(_info_texto)
	_info_accion = MenuEstilo.label(self, "", 12, MenuEstilo.ORO, INFO.position + Vector2(12.0, INFO.size.y - 20.0), INFO.size.x - 24.0)
	_lienzo = Control.new()
	_lienzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lienzo.draw.connect(_dibujar)
	add_child(_lienzo)


func _rect(i: int, c: int) -> Rect2:
	var x := X0 + c * (S + G) + (4.0 if c >= 4 else 0.0)
	return Rect2(x, _y_filas[i] if i < _y_filas.size() else Y0, S, S)


func mostrar() -> void:
	visible = true
	_poner_jugador()
	actualizar()


func cerrar() -> void:
	visible = false
	if pivot:
		for hijo in pivot.get_children():
			hijo.queue_free()
	if is_instance_valid(_jugador_modelo):
		_jugador_modelo.queue_free()
	_jugador_modelo = null


# El personaje como va vestido: una copia del modelo del jugador sin sus scripts (si no hay
# jugador, como en tools/menu/fotos_menu, el protagonista de la escena), de pie en el cuadro
func _poner_jugador() -> void:
	if is_instance_valid(_jugador_modelo):
		_jugador_modelo.queue_free()
	var jugador := get_tree().get_first_node_in_group("jugador")
	var origen: Node3D = jugador.get("figura") if jugador else null
	var copia: Node3D
	if origen:
		copia = origen.duplicate(Node.DUPLICATE_GROUPS) as Node3D
	else:
		var escena := load(PROTAGONISTA) as PackedScene
		if escena == null:
			return
		var original := escena.instantiate()
		copia = original.duplicate(Node.DUPLICATE_GROUPS) as Node3D
		original.free()
	if copia == null:
		return
	copia.transform = Transform3D.IDENTITY
	_quieto(copia)
	var caja := Mueble.medir(copia)
	var alto := maxf(caja.size.y, 0.1)
	var escala: float = (FOTO.size.y - 20.0) * ui._metros_por_pixel() / alto
	copia.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * escala), -caja.get_center() * escala)
	_jugador_modelo = Node3D.new()
	_jugador_modelo.position = ui.preview_camera.project_position(FOTO.get_center() - Vector2(0.0, 6.0), ui.DIST)
	_jugador_modelo.rotation.y = deg_to_rad(-20.0)
	_jugador_modelo.add_child(copia)
	pivot.get_parent().add_child(_jugador_modelo)


# La copia viene sin scripts: sin su AnimationTree saldria en pose T. Se le quita el arbol y su
# AnimationPlayer toca el Idle de la biblioteca de character_animation.gd
func _quieto(copia: Node3D) -> void:
	for arbol in copia.find_children("*", "AnimationTree", true, false):
		arbol.free()
	# La copia pierde los owner y los clips buscan %GeneralSkeleton (nombre unico en su owner)
	for nodo in copia.find_children("*", "", true, false):
		nodo.owner = copia
	var reproductor := copia.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if reproductor == null:
		reproductor = AnimationPlayer.new()
		copia.add_child(reproductor)
	var biblioteca := load("res://resources/personajes/animaciones_humanas.res") as AnimationLibrary
	if biblioteca and not reproductor.has_animation_library("h"):
		reproductor.add_animation_library("h", biblioteca)
	if reproductor.has_animation("h/Idle"):
		reproductor.get_animation("h/Idle").loop_mode = Animation.LOOP_LINEAR
		reproductor.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
		reproductor.play("h/Idle")


# --- Que tienes y que traes puesto ---

func _inventario() -> Node:
	return get_node("/root/Inventory")


func _bonos() -> Node:
	return get_node("/root/Bonos")


func _pistola() -> Node:
	var jugador := get_tree().get_first_node_in_group("jugador")
	return jugador.get_node_or_null("Pistola") if jugador else null


func _en_mochila(item: InventoryItemData) -> int:
	var inv := _inventario()
	for i in inv.items.size():
		var otro: InventoryItemData = inv.items[i]
		if otro == item or (item.resource_path != "" and otro.resource_path == item.resource_path):
			return i
	return -1


func _puesto(dato: Dictionary) -> bool:
	var item: InventoryItemData = dato["item"]
	var pistola := _pistola()
	if dato["fuego"] == "pistola":
		return pistola == null or pistola.arma == "pistola"
	if item == null:
		return false
	if item.arma_fuego != "":
		return pistola != null and pistola.arma == item.arma_fuego
	if item.es_ropa():
		return _bonos().ropa.get(item.ropa) == item
	if item.es_amuleto():
		return _bonos().puestos.has(item)
	if item.dano > 0:
		return _inventario().arma() == item
	return false


func _tiene(dato: Dictionary) -> bool:
	if dato["fuego"] == "pistola":
		return true
	var item: InventoryItemData = dato["item"]
	return item != null and (_en_mochila(item) >= 0 or _puesto(dato) or (item.es_ropa() and _bonos().tiene_ropa(item)))


func _escondido() -> bool:
	return columna >= 4


# --- Dibujo ---

func actualizar() -> void:
	if not visible or ui == null:
		return
	for hijo in pivot.get_children():
		hijo.queue_free()
	var encontrados := 0
	for i in _lugares.size():
		for c in 4:
			var dato: Dictionary = _lugares[i][c]
			var caja := get_node("L%d_%d" % [i, c]) as Panel
			var tiene := _tiene(dato)
			MenuEstilo.color_fondo(caja, MenuEstilo.CASILLA if tiene else MenuEstilo.CASILLA_VACIA)
			MenuEstilo.color_borde(caja, MenuEstilo.ORO if tiene and _puesto(dato) else MenuEstilo.ORILLA_CASILLA, 2 if tiene and _puesto(dato) else 1)
			if dato["escena"]:
				ui.modelo_en(pivot, _rect(i, c), dato["item"], dato["escena"], not tiene)
	(get_node("Escondidos") as Label).text = "escondidos en el mapa: %d de %d" % [encontrados, _lugares.size() * ESCONDIDOS]
	# Lo puesto
	var inv := _inventario()
	var bonos := _bonos()
	var arma: InventoryItemData = inv.arma()
	var pistola := _pistola()
	var de_fuego: InventoryItemData = pistola.item() if pistola else null
	var cosas := {"arma": arma, "fuego": de_fuego, "amuleto0": bonos.puestos[0], "amuleto1": bonos.puestos[1],
		"armadura": bonos.ropa["armadura"], "botas": bonos.ropa["botas"]}
	for p in PUESTOS:
		var cosa: InventoryItemData = cosas[p[0]]
		var rect := Rect2(p[1], Vector2(S, S))
		var caja := get_node("P_" + p[0]) as Panel
		MenuEstilo.color_borde(caja, MenuEstilo.ORO if cosa or p[0] == "fuego" else MenuEstilo.ORO_OSC)
		if cosa:
			ui.modelo_en(pivot, rect, cosa, null, false, 12.0)
		elif p[0] == "fuego":
			ui.modelo_en(pivot, rect, null, load(PISTOLA_MODELO), false)
	# Numeros
	var salud := get_node("/root/Salud")
	_estado.text = salud.estado()
	_estado.add_theme_color_override("font_color", COLORES_ESTADO.get(salud.estado(), MenuEstilo.CREMA))
	var extra: int = bonos.vida_extra()
	_numeros[0].text = "%d%s" % [salud.vida_max, (" +%d" % extra) if extra > 0 else ""]
	var recibido: float = bonos.factor_recibido(false, false, false)
	_numeros[1].text = "-%d %%" % roundi((1.0 - recibido) * 100.0) if recibido < 1.0 else "—"
	var aguante: float = bonos.factor_aguante()
	_numeros[2].text = "+%d %%" % roundi((aguante - 1.0) * 100.0) if aguante > 1.0 else "—"
	_numeros[3].text = str(roundi(arma.dano * bonos.factor_fuerza())) if arma else "puño"
	_actualizar_info()
	_lienzo.queue_redraw()


func _actualizar_info() -> void:
	if is_instance_valid(_info_modelo):
		_info_modelo.queue_free()
	_info_modelo = null
	_info_accion.text = ""
	if _escondido():
		_info_nombre.text = "? ? ?"
		_info_tipo.text = "Escondido en el mapa"
		_info_texto.text = "Algo bueno anda tirado por ahí. Todavía no lo encuentras."
		return
	var dato: Dictionary = _lugares[fila][columna]
	var item: InventoryItemData = dato["item"]
	var tiene := _tiene(dato)
	_info_nombre.text = dato["nombre"]
	_info_tipo.text = "%s  ·  %s%s" % [_tipo(fila), ["I", "II", "III", "IV"][columna],
		"  ·  Puesto" if tiene and _puesto(dato) else ""]
	if dato["escena"]:
		_info_modelo = ui.modelo_en(pivot, Rect2(INFO.position + Vector2(8.0, 6.0), Vector2(56.0, 56.0)), item, dato["escena"], not tiene)
	var texto := ""
	if item:
		texto = item.description
		if item.efecto != "":
			texto += "\n[color=#aadc8c]%s[/color]" % item.efecto
		elif item.dano > 0:
			texto += "\n[color=#aadc8c]Daño %d[/color]" % item.dano
	elif dato["fuego"] == "pistola":
		texto = "La de siempre. No se acaba, nomás se recarga."
	else:
		texto = "Todavía no existe en el juego."
	if not tiene:
		texto += "\n[color=#968c7d]No la tienes. Se hace con La Chava.[/color]" if item else ""
		_info_texto.text = texto
		return
	_info_texto.text = texto
	_info_accion.text = "Espacio: quitártelo" if _puesto(dato) and (item == null or not (item.dano > 0 and item.arma_fuego == "")) else ("Espacio: ponértelo" if not _puesto(dato) else "Espacio: soltarla")


func _tipo(i: int) -> String:
	while i > 0 and FILAS[i][0] == "":
		i -= 1
	return FILAS[i][0]


func _dibujar() -> void:
	# Los lugares escondidos: orilla punteada y signo
	for i in _lugares.size():
		for e in ESCONDIDOS:
			var r := _rect(i, 4 + e)
			_lienzo.draw_rect(r, MenuEstilo.CASILLA_VACIA)
			var k := 0.0
			while k < S:
				var l := minf(3.0, S - k)
				_lienzo.draw_rect(Rect2(r.position.x + k, r.position.y, l, 1.0), MenuEstilo.ORO_OSC)
				_lienzo.draw_rect(Rect2(r.position.x + k, r.end.y - 1.0, l, 1.0), MenuEstilo.ORO_OSC)
				_lienzo.draw_rect(Rect2(r.position.x, r.position.y + k, 1.0, l), MenuEstilo.ORO_OSC)
				_lienzo.draw_rect(Rect2(r.end.x - 1.0, r.position.y + k, 1.0, l), MenuEstilo.ORO_OSC)
				k += 6.0
			_lienzo.draw_string(MenuEstilo.FUENTE, r.position + Vector2(12.0, 23.0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, MenuEstilo.ORO_OSC)
	for e in ESCONDIDOS:
		MenuEstilo.estrella(_lienzo, _rect(0, 4 + e).position + Vector2(S / 2.0 + 2.0, -9.0), 6.0, MenuEstilo.ORO)
	MenuEstilo.estrella(_lienzo, Vector2(X0 + 4.0, (get_node("Escondidos") as Label).position.y + 8.0), 5.0, MenuEstilo.ORO_OSC)
	# Esquinita de lo puesto
	for i in _lugares.size():
		for c in 4:
			var dato: Dictionary = _lugares[i][c]
			if _tiene(dato) and _puesto(dato):
				var r := _rect(i, c)
				_lienzo.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x - 10.0, r.position.y + 1.0),
					Vector2(r.end.x - 1.0, r.position.y + 1.0), Vector2(r.end.x - 1.0, r.position.y + 10.0)]), MenuEstilo.ORO)
	MenuEstilo.cursor(_lienzo, _rect(fila, columna))


# --- Teclas ---

func manejar(event: InputEvent) -> void:
	var antes := Vector2i(columna, fila)
	if event.is_action_pressed("inspect_left") or event.is_action_pressed("inventory_previous"):
		columna = wrapi(columna - 1, 0, 4 + ESCONDIDOS)
	elif event.is_action_pressed("inspect_right") or event.is_action_pressed("inventory_next"):
		columna = wrapi(columna + 1, 0, 4 + ESCONDIDOS)
	elif event.is_action_pressed("inspect_up"):
		fila = wrapi(fila - 1, 0, _lugares.size())
	elif event.is_action_pressed("inspect_down"):
		fila = wrapi(fila + 1, 0, _lugares.size())
	elif event.is_action_pressed("inventory_confirm") or event.is_action_pressed("jump"):
		_ponerse()
		return
	if Vector2i(columna, fila) != antes:
		ui._sonar("menu_mover")
		_actualizar_info()
		_lienzo.queue_redraw()


func _ponerse() -> void:
	if _escondido():
		ui._sonar("ui_error")
		ui._mostrar_mensaje("Todavía no lo encuentras.")
		return
	var dato: Dictionary = _lugares[fila][columna]
	var item: InventoryItemData = dato["item"]
	if not _tiene(dato):
		ui._sonar("ui_error")
		ui._mostrar_mensaje("No lo tienes.")
		return
	var inv := _inventario()
	var puesto := _puesto(dato)
	var pistola := _pistola()
	if dato["fuego"] != "" or (item and item.arma_fuego != ""):
		if pistola == null:
			ui._sonar("ui_error")
			ui._mostrar_mensaje("Aquí no traes pistola.")
			return
		pistola.poner(dato["fuego"] if dato["fuego"] != "" else item.arma_fuego)
		ui._mostrar_mensaje("En la mano: %s." % dato["nombre"])
	elif item.es_ropa():
		if puesto:
			inv.quitar_puesto(item.ropa)
			ui._mostrar_mensaje("Te quitaste: %s." % item.item_name)
		else:
			_bonos().poner_ropa(item)
			ui._mostrar_mensaje("Te pusiste: %s." % item.item_name)
	elif item.es_amuleto():
		if puesto:
			if not inv.quitar_puesto(_bonos().puestos.find(item)):
				ui._sonar("ui_error")
				ui._mostrar_mensaje("No te cabe en la mochila.")
				return
			ui._mostrar_mensaje("Te quitaste: %s." % item.item_name)
		else:
			var antes: Array = _bonos().puestos.duplicate()
			inv.poner_amuleto(_en_mochila(item))
			var quitado: InventoryItemData = antes[0] if not antes.has(null) else null
			ui._mostrar_mensaje("Te pusiste: %s.%s" % [item.item_name, ("  Te quitaste: %s." % quitado.item_name) if quitado else ""])
	elif item.dano > 0:
		inv.equipar_arma(item)
		ui._mostrar_mensaje(("Peleas con: %s." % item.item_name) if inv.equipada == item else "Peleas con lo mejor que traes.")
	ui._sonar("menu_elegir")
	actualizar()
