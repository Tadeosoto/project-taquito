class_name Cinematica
extends CanvasLayer

# Texto sobre la escena 3D (el arranque de la partida nueva, JJ 2026-12-05; docs/diseno-progresion.md 3): una
# lista de tomas, cada una con su renglon escrito letra por letra (blips, como el DialogueBox) mientras una camara
# propia va de `desde` a `hacia` mirando a `mira`. Barras negras de cine arriba y abajo.
# Espacio/clic: acaba el renglon o pasa al siguiente. Esc o Enter: salta todo. Al acabar emite `termino` y regresa
# la camara que estaba antes; el jugador no se mueve mientras (se apaga su proceso).
#
# Cada toma es un Dictionary:
#   texto   el renglon (puede ser "")
#   desde, hacia, mira   Vector3 de mundo (sin `desde`: la camara del jugador, que se queda donde esta)
#   dura    s minimos de la toma (si el texto tarda mas, espera al texto mas LEER)
#   negro   true: pantalla negra (sin camara)
#   antes   Callable que corre al empezar la toma (cambiar la hora, prender algo)

signal termino

const TEMA := preload("res://resources/ui/tema_pixel.tres")
const LETRA_S := 0.035     # s por letra
const LEER := 1.6          # s que se queda el renglon completo antes de pasar solo
const BARRA := 0.12        # alto de cada barra negra (fraccion de la pantalla)
const FUNDIDO := 0.5

var tomas: Array = []
var jugador: Node = null

var _camara: Camera3D
var _antes: Camera3D
var _texto: Label
var _negro: ColorRect
var _voz: AudioStreamPlayer
var _saltar_todo := false
var _siguiente := false
var _activa := true


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.theme = TEMA
	add_child(raiz)
	_negro = ColorRect.new()
	_negro.color = Color.BLACK
	_negro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(_negro)
	for arriba in [true, false]:
		var barra := ColorRect.new()
		barra.color = Color.BLACK
		barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		barra.anchor_right = 1.0
		barra.anchor_top = 0.0 if arriba else 1.0 - BARRA
		barra.anchor_bottom = BARRA if arriba else 1.0
		raiz.add_child(barra)
	_texto = Label.new()
	_texto.anchor_left = 0.08
	_texto.anchor_right = 0.92
	_texto.anchor_top = 1.0 - BARRA - 0.2
	_texto.anchor_bottom = 1.0 - BARRA * 0.25
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.add_theme_font_size_override("font_size", 16)
	_texto.add_theme_color_override("font_color", Color.WHITE)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 6)
	raiz.add_child(_texto)
	var salta := Label.new()
	salta.text = "Esc: saltar"
	salta.anchor_left = 1.0
	salta.anchor_right = 1.0
	salta.anchor_top = 1.0
	salta.anchor_bottom = 1.0
	salta.offset_left = -90.0
	salta.offset_top = -18.0
	salta.add_theme_font_size_override("font_size", 9)
	salta.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
	raiz.add_child(salta)
	_voz = AudioStreamPlayer.new()
	_voz.stream = Sonidos.sonido("blip")
	_voz.volume_db = -16.0
	add_child(_voz)


# Corre todas las tomas; regresa cuando acaba (tambien emite `termino`)
func correr() -> void:
	if not is_inside_tree():
		await ready
	_antes = get_viewport().get_camera_3d()
	if jugador:
		jugador.process_mode = Node.PROCESS_MODE_DISABLED
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_camara = Camera3D.new()
	_camara.fov = 60.0
	_camara.far = 400.0
	get_tree().current_scene.add_child(_camara)
	for toma: Dictionary in tomas:
		if _saltar_todo:
			break
		await _toma(toma)
	_activa = false
	_negro.modulate.a = 1.0
	_texto.text = ""
	if is_instance_valid(_antes):
		_antes.make_current()
	_camara.queue_free()
	if jugador and is_instance_valid(jugador):
		jugador.process_mode = Node.PROCESS_MODE_INHERIT
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var tween := create_tween()
	tween.tween_property(_negro, "modulate:a", 0.0, FUNDIDO)
	await tween.finished
	termino.emit()
	queue_free()


func _toma(toma: Dictionary) -> void:
	var antes = toma.get("antes")
	if antes is Callable and (antes as Callable).is_valid():
		(antes as Callable).call()
	var dura := float(toma.get("dura", 4.0))
	var en_negro := bool(toma.get("negro", false))
	var con_camara := toma.has("desde") and not en_negro
	if con_camara:
		_camara.make_current()
		_poner_camara(toma, 0.0)
	elif not en_negro and is_instance_valid(_antes):
		_antes.make_current()
	_negro.modulate.a = 1.0 if en_negro else 0.0
	var texto := String(toma.get("texto", ""))
	_texto.text = texto
	_texto.visible_characters = 0
	_siguiente = false
	var t := 0.0
	var escrito := 0.0
	var lleno_en := -1.0
	while not _saltar_todo:
		var delta := get_process_delta_time()
		await get_tree().process_frame
		t += delta
		if con_camara:
			_poner_camara(toma, clampf(t / maxf(dura, 0.1), 0.0, 1.0))
		if _texto.visible_characters < texto.length():
			escrito += delta / LETRA_S
			var antes_n := _texto.visible_characters
			_texto.visible_characters = mini(int(escrito), texto.length())
			if _texto.visible_characters != antes_n and _texto.visible_characters % 2 == 0 \
					and texto[_texto.visible_characters - 1] != " ":
				_voz.pitch_scale = randf_range(0.9, 1.1)
				_voz.play()
			if _siguiente:
				_siguiente = false
				_texto.visible_characters = texto.length()
		else:
			if lleno_en < 0.0:
				lleno_en = t
			if _siguiente or (t >= dura and t - lleno_en >= LEER):
				break


func _poner_camara(toma: Dictionary, f: float) -> void:
	var desde: Vector3 = toma["desde"]
	var hacia: Vector3 = toma.get("hacia", desde)
	var mira: Vector3 = toma.get("mira", desde + Vector3.FORWARD)
	var suave := f * f * (3.0 - 2.0 * f)
	_camara.global_position = desde.lerp(hacia, suave)
	if not _camara.global_position.is_equal_approx(mira):
		_camara.look_at(mira, Vector3.UP)


func _input(event: InputEvent) -> void:
	if not _activa or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and (event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
		_saltar_todo = true
	elif event.is_action("jump") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventJoypadButton):
		_siguiente = true
	else:
		return
	get_viewport().set_input_as_handled()
