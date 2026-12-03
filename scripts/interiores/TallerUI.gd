class_name TallerUI
extends CanvasLayer

# La pantalla del taller de La Chava (Yonke.gd): a la derecha la lista de la linea elegida
# (Recetas.LINEAS: Filo, Pesadas, Armadura, Botas, Amuletos) de tier I a IV, y al final el
# Cambalache (3 de un nivel = 1 del siguiente, Taller.cambalache); abajo, lo elegido con lo que
# pide (tienes / necesitas, en rojo lo que falta), la pieza anterior y los pesos. Lo que dice La
# Chava sale a la izquierda, sobre la escena. Flechas: arriba/abajo eligen, izquierda/derecha
# cambian de linea; Enter o Espacio lo hacen (Taller.hacer). S / Esc salen (Interiores.gd).
# V abre la vitrina de La Chava (TilichesUI con vitrina = true): los trofeos, que se quedan
# entre partidas; V o Esc la cierran.

const AMARILLO := Color(1.0, 0.85, 0.1)
const BLANCO := Color(1.0, 1.0, 1.0)
const GRIS := Color(0.55, 0.55, 0.55)
const OSCURO := Color(0.32, 0.32, 0.34)
const ROJO := Color(1.0, 0.35, 0.3)
const VERDE := Color(0.5, 0.9, 0.45)
const PANEL_X := 300.0
const PANEL_ANCHO := 328.0
const ARRIBA := 44.0          # debajo del nombre del local, que Interiores pone arriba al centro
const LISTA_Y := ARRIBA + 66.0
const FILA_ALTO := 18.0
const DETALLE_Y := LISTA_Y + 8 * FILA_ALTO + 12.0
const DICE_DURA := 4.0

const PESTANAS := ["Filo", "Pesadas", "Armadura", "Botas", "Amuletos", "Cambalache"]
const CAMBALACHE := 5         # la ultima pestaña

var yonke: Yonke
var pestana := 0
var elegida := 0

var _rango: Label
var _vitrina: Control      # null = cerrada
var _pestanas: Label
var _filas: Array[Label] = []
var _marcas: Array[Label] = []
var _nombre: Label
var _efecto: Label
var _pide: VBoxContainer
var _pesos: Label
var _dice: Label
var _dice_hasta := 0


func _ready() -> void:
	layer = 5
	var panel := ColorRect.new()
	panel.color = Color(0.0, 0.0, 0.0, 0.82)
	panel.position = Vector2(PANEL_X - 10.0, ARRIBA - 4.0)
	panel.size = Vector2(PANEL_ANCHO + 20.0, 480.0 - ARRIBA)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var titulo := _label("TALLER DE LA CHAVA", 15, AMARILLO)
	titulo.position = Vector2(PANEL_X, ARRIBA)
	add_child(titulo)
	_rango = _label("", 11, GRIS)
	_rango.position = Vector2(PANEL_X, ARRIBA + 20.0)
	add_child(_rango)
	_pestanas = _label("", 13, GRIS)
	_pestanas.position = Vector2(PANEL_X, ARRIBA + 38.0)
	add_child(_pestanas)
	for i in 8:
		var fila := _label("", 13, BLANCO)
		fila.position = Vector2(PANEL_X + 4.0, LISTA_Y + i * FILA_ALTO)
		fila.size = Vector2(PANEL_ANCHO - 40.0, FILA_ALTO)
		fila.clip_text = true
		add_child(fila)
		_filas.append(fila)
		var marca := _label("", 11, VERDE)
		marca.position = Vector2(PANEL_X + PANEL_ANCHO - 30.0, LISTA_Y + i * FILA_ALTO + 2.0)
		add_child(marca)
		_marcas.append(marca)
	_nombre = _label("", 14, AMARILLO)
	_nombre.position = Vector2(PANEL_X, DETALLE_Y)
	add_child(_nombre)
	_efecto = _label("", 11, BLANCO)
	_efecto.position = Vector2(PANEL_X, DETALLE_Y + 20.0)
	_efecto.size = Vector2(PANEL_ANCHO, 30.0)
	_efecto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_efecto)
	_pide = VBoxContainer.new()
	_pide.position = Vector2(PANEL_X, DETALLE_Y + 48.0)
	_pide.add_theme_constant_override("separation", 0)
	add_child(_pide)
	_pesos = _label("", 12, BLANCO)
	_pesos.position = Vector2(PANEL_X, 430.0)
	add_child(_pesos)
	var ayuda := _label("↑↓ elegir · ←→ línea · Enter hacer · V vitrina · S/Esc salir", 11, GRIS)
	ayuda.position = Vector2(PANEL_X, 452.0)
	add_child(ayuda)
	_dice = _label("", 13, BLANCO)
	_dice.position = Vector2(14.0, 396.0)
	_dice.size = Vector2(PANEL_X - 34.0, 70.0)
	_dice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dice.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_dice.add_theme_color_override("font_outline_color", Color.BLACK)
	_dice.add_theme_constant_override("outline_size", 5)
	add_child(_dice)
	Taller.cambio.connect(_actualizar)
	Tiliches.cambio.connect(_actualizar)
	_actualizar()


func decir(texto: String, segundos := DICE_DURA) -> void:
	_dice.text = texto
	_dice.modulate.a = 1.0
	_dice_hasta = Time.get_ticks_msec() + int(segundos * 1000.0)


func _process(_delta: float) -> void:
	if _dice_hasta > 0:
		var falta := (_dice_hasta - Time.get_ticks_msec()) / 1000.0
		_dice.modulate.a = clampf(falta / 0.4, 0.0, 1.0)
		if falta <= 0.0:
			_dice_hasta = 0


func _input(event: InputEvent) -> void:
	if yonke == null or not yonke.activo:
		return
	var tecla_v: bool = event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V
	# Con la vitrina abierta todo es de ella: flechas para ver, V o Esc para cerrar
	if _vitrina:
		if tecla_v or event.is_action_pressed("ui_cancel") or event.is_action_pressed("move_backward"):
			_vitrina.queue_free()
			_vitrina = null
			_sonar("ui_cancelar")
		else:
			_vitrina.manejar(event)
		get_viewport().set_input_as_handled()
		return
	if tecla_v:
		_vitrina = load("res://scripts/TilichesUI.gd").new()
		_vitrina.vitrina = true
		add_child(_vitrina)
		_vitrina.mostrar()
		_sonar("ui_aceptar")
		get_viewport().set_input_as_handled()
		return
	var total := _filas_de(pestana).size()
	if event.is_action_pressed("inspect_up"):
		elegida = wrapi(elegida - 1, 0, total)
		_sonar("menu_mover")
	elif event.is_action_pressed("inspect_down"):
		elegida = wrapi(elegida + 1, 0, total)
		_sonar("menu_mover")
	elif event.is_action_pressed("inspect_left") or event.is_action_pressed("inspect_right"):
		pestana = wrapi(pestana + (-1 if event.is_action_pressed("inspect_left") else 1), 0, PESTANAS.size())
		elegida = 0
		_sonar("menu_pestana")
	elif event.is_action_pressed("inventory_confirm") or event.is_action_pressed("jump"):
		if pestana == CAMBALACHE:
			_cambalache(elegida)
		else:
			_hacer(_filas_de(pestana)[elegida])
	else:
		return
	get_viewport().set_input_as_handled()
	_actualizar()


# Lo que sale en la lista: ids de receta, o en el Cambalache [familia, nivel] de cada cambio
func _filas_de(cual: int) -> Array:
	if cual != CAMBALACHE:
		return Recetas.de_linea(cual)
	var cambios := []
	for f in Materiales.FAMILIAS.size():
		for n in Materiales.NIVELES.size() - 1:
			cambios.append([f, n])
	return cambios


func _hacer(id: String) -> void:
	var razon := Taller.hacer(id)
	if razon != "":
		_sonar("ui_error")
		decir(Yonke.LINEAS_NO.get(razon, "No se puede."), 2.5)
		return
	_sonar("golpe_seco")
	_sonar("brillo")
	if yonke:
		yonke.chispas()
	decir("%s  (%s)" % [Yonke.linea_hecho(), Recetas.nombre(id)])


func _cambalache(k: int) -> void:
	var cambio: Array = _filas_de(CAMBALACHE)[k]
	var salen := Taller.cambalache(cambio[0], cambio[1])
	if salen <= 0:
		_sonar("ui_error")
		decir(Yonke.LINEAS_NO["cambalache"], 2.5)
		return
	_sonar("menu_elegir")
	decir("%s  (+%d %s)" % [Yonke.LINEAS_CAMBALACHE.pick_random(), salen, Materiales.nombre(Materiales.comun(cambio[0], cambio[1] + 1))])


func _actualizar() -> void:
	_rango.text = "Hechas %d de %d · el tier anterior es la llave del siguiente" % [Taller.hechos.size(), Recetas.LISTA.size()]
	var texto := ""
	for p in PESTANAS.size():
		texto += ("[%s] " % PESTANAS[p]) if p == pestana else ("%s " % PESTANAS[p].left(3))
	_pestanas.text = texto
	var filas := _filas_de(pestana)
	elegida = clampi(elegida, 0, filas.size() - 1)
	for i in _filas.size():
		var fila := _filas[i]
		var marca := _marcas[i]
		marca.text = ""
		if i >= filas.size():
			fila.text = ""
			continue
		var se_puede: bool
		if pestana == CAMBALACHE:
			var de := Materiales.comun(filas[i][0], filas[i][1])
			var a := Materiales.comun(filas[i][0], filas[i][1] + 1)
			se_puede = Tiliches.cuantos(de) >= Materiales.CAMBALACHE
			fila.text = ("> " if i == elegida else "  ") + "%d %s → 1 %s" % [Materiales.CAMBALACHE, Materiales.nombre(de), Materiales.nombre(a)]
			marca.text = str(Tiliches.cuantos(de))
		else:
			var id: String = filas[i]
			se_puede = Taller.por_que_no(id) == ""
			fila.text = ("> " if i == elegida else "  ") + "%s  %s" % [Recetas.tier_romano(id), Recetas.nombre(id)]
			marca.text = "hecho" if Taller.hechos.has(id) else ""
		var color := BLANCO if se_puede else GRIS
		if i == elegida:
			color = AMARILLO if se_puede else BLANCO
		fila.add_theme_color_override("font_color", color)
	if pestana == CAMBALACHE:
		_detalle_cambalache(filas[elegida])
	else:
		_detalle(filas[elegida] if not filas.is_empty() else "")


func _detalle(id: String) -> void:
	for hijo in _pide.get_children():
		hijo.queue_free()
	if id == "":
		return
	_nombre.text = "%s · tier %s" % [Recetas.nombre(id), Recetas.tier_romano(id)]
	var item := Recetas.objeto(id)
	_efecto.text = item.efecto if item else ""
	var materiales := Recetas.materiales(id)
	for m: String in materiales:
		_renglon(Materiales.icono(m), Materiales.nombre(m), Tiliches.cuantos(m), materiales[m])
	var antes := Recetas.anterior(id)
	if antes:
		var la_traes := Taller.tiene_pieza(antes)
		_pide.add_child(_label("%s: %s" % [antes.item_name, "la traes (se la queda)" if la_traes else "te falta"], 12, BLANCO if la_traes else ROJO))
	var costo := Taller.costo(id)
	var pesos: int = Cartera.pesos
	_pesos.text = "La Chava cobra $%d · traes $%d" % [costo, pesos]
	_pesos.add_theme_color_override("font_color", BLANCO if pesos >= costo else ROJO)
	if yonke:
		yonke.mostrar(id)


func _detalle_cambalache(cambio: Array) -> void:
	for hijo in _pide.get_children():
		hijo.queue_free()
	var de := Materiales.comun(cambio[0], cambio[1])
	var a := Materiales.comun(cambio[0], cambio[1] + 1)
	var tienes: int = Tiliches.cuantos(de)
	_nombre.text = "Cambalache: %s" % Materiales.FAMILIAS[cambio[0]]
	_efecto.text = "%d %s = 1 %s, todos los que alcancen." % [Materiales.CAMBALACHE, Materiales.nombre(de), Materiales.nombre(a)]
	_renglon(Materiales.icono(de), Materiales.nombre(de), tienes, Materiales.CAMBALACHE)
	_renglon(Materiales.icono(a), "Salen: %s" % Materiales.nombre(a), tienes / Materiales.CAMBALACHE, -1)
	_pesos.text = "Gratis · es de cuates"
	_pesos.add_theme_color_override("font_color", BLANCO)
	if yonke:
		yonke.mostrar("")


# Un renglon de lo que pide: icono, nombre y tienes / necesitas (pide < 0: solo cuantos)
func _renglon(icono_tex: Texture2D, texto_nombre: String, tiene: int, pide: int) -> void:
	var fila := HBoxContainer.new()
	var icono := TextureRect.new()
	icono.texture = icono_tex
	icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icono.custom_minimum_size = Vector2(16.0, 16.0)
	icono.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	fila.add_child(icono)
	var texto := "%s  %d" % [texto_nombre, tiene] if pide < 0 else "%s  %d / %d" % [texto_nombre, tiene, pide]
	fila.add_child(_label(texto, 12, BLANCO if pide < 0 or tiene >= pide else ROJO))
	_pide.add_child(fila)


func _label(texto: String, tamano: int, color: Color) -> Label:
	var label := Label.new()
	label.text = texto
	label.add_theme_font_size_override("font_size", tamano)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _sonar(nombre: String) -> void:
	Sonidos.tocar(self, nombre, -6.0)
