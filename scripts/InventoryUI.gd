extends CanvasLayer

# El menu de pausa (Tab/Start), cafe con dorado (MenuEstilo; maqueta en docs/ux/equipo/): pestañas
# Mochila, Equipo, Mapa, Libreta, Diario, Habilidades, Álbum y Tiliches arriba, que Q/E (LB/RB)
# recorren; M, L, J, H, T y B abren cada una directo (otra vez, cierran). Cerrar es Tab o Esc.
#   Mochila: la cuadricula de lo que traes, con el modelo grande del elegido, sus comandos, los
#     tres bolsillos (curar Q, buff N, lanzar 3), la vida y la lana.
#   Equipo: PaginaEquipo.gd. Las demas son sus propios scripts (MapaUI, LibretaUI, MisionesUI,
#     HabilidadesUI, AlbumTazos, TilichesUI), dentro del mismo marco.
# Los modelos 3D (cuadricula, bolsillos, Equipo) viven en un solo mundo de preview; modelo_en los
# acomoda en un rect de la pantalla.

enum InventoryState {
	NAVIGATING,    # la Mochila
	INSPECTING,    # examinando el modelo grande
	COMBINING,     # eligiendo el segundo objeto de una combinacion
	MAPA,
	HABILIDADES,   # la pagina de habilidades (HabilidadesUI.gd), con H / Y
	REVELANDO,     # abriendo una bolsa especial (TazoRevelacion.gd): sus teclas son de ella
	ALBUM,         # el album de tazos (AlbumTazos.gd), con T
	TILICHES,      # los materiales del taller (TilichesUI.gd), con B
	LIBRETA,       # la libreta del Nocturno (LibretaUI.gd), con L / R3
	DIARIO,        # las misiones aceptadas (MisionesUI.gd), con J / Share
	EQUIPO,        # lo que traes puesto (PaginaEquipo.gd)
}

enum Comando { UTILIZAR, EXAMINAR, COMBINAR, BOLSILLO }

const COMANDOS := ["Utilizar", "Examinar", "Combinar", "A bolsillo"]
const PESTANAS_MENU := ["Mochila", "Equipo", "Mapa", "Libreta", "Tazos", "Tiliches"]
# Libreta y Tazos tienen dos partes cada una (PARTES, _sub); su estado es el de la parte que se ve
const ESTADO_DE_PESTANA := [InventoryState.NAVIGATING, InventoryState.EQUIPO, InventoryState.MAPA,
	InventoryState.LIBRETA, InventoryState.HABILIDADES, InventoryState.TILICHES]
# La tecla de cada pestaña: abre esa directo (desde el juego solo el mapa). H y T van a Tazos:
# H (o Y) cambia entre sus dos partes, T va al Album
const ATAJOS := {"inventory_map": 2, "inventory_guide": 3, "inventory_journal": 3,
	"inventory_skills": 4, "inventory_album": 4, "inventory_tiliches": 5}
const LIBRETA := 3
const TAZOS := 4
const TILICHES := 5
# Las pestañas de dos partes: [estado, nombre] de cada parte. La primera tecla (J, H) abre la primera
# parte y adentro cambia de parte; la segunda (L, T) va directo a la segunda, y estando ahi cierra
const PARTES := {
	LIBRETA: [[InventoryState.DIARIO, "Diario"], [InventoryState.LIBRETA, "Bestiario"]],   # el Diario se consulta mas
	TAZOS: [[InventoryState.HABILIDADES, "Habilidades"], [InventoryState.ALBUM, "Álbum"]],
}
const TECLAS_PARTES := {"inventory_journal": [LIBRETA, 0], "inventory_guide": [LIBRETA, 1],
	"inventory_skills": [TAZOS, 0], "inventory_album": [TAZOS, 1]}
const SUBPESTANAS := Rect2(436.0, 42.0, 172.0, 18.0)   # las dos partes (PARTES), arriba a la derecha
const VOLUMEN_SONIDOS := -6.0 # dB de los sonidos del inventario
const SONIDOS := ["inv_abrir", "inv_cerrar", "inv_girar", "inv_examinar", "inv_usar", "inv_combinar",
	"mapa_abrir", "mapa_cerrar", "ui_mover", "ui_aceptar", "ui_cancelar", "ui_error",
	"menu_abrir", "menu_pestana", "menu_mover", "menu_elegir", "menu_hoja"]
# --- La Mochila (pantalla de 640 x 480) ---
const REJILLA := Vector2(40.0, 84.0)
const CELDA := 44.0
const HUECO := 6.0
const COLUMNAS := 4
const MAX_CELDAS := 16
const VISTA := Rect2(330.0, 58.0, 280.0, 128.0)     # el modelo grande del elegido
const INFO := Rect2(330.0, 192.0, 280.0, 160.0)
const CARTERA := Rect2(330.0, 358.0, 280.0, 70.0)   # la lana, las fichas y los tiliches
const CARTERA_TILICHES := 8                          # cuantos tiliches caben a la vista
const BOLSILLOS_Y := 300.0
const BOLSILLOS := [["curar", "Curar", "Q"], ["buff", "Buff", "X"], ["lanzar", "Lanzar", "3"]]
const DIST := 3.0              # m de la camara a los modelos de la pantalla
const GIRO_GRANDE := 0.6       # rad/s que gira el modelo grande
const SILUETA := Color8(84, 66, 54)
const ACOSTADO := 0.45          # mas bajo que esto (frente a lo ancho) es plano
const LEVANTAR := 65.0          # grados que se levanta lo plano hacia la camara
const LARGO := 3.0              # mas largo que esto veces su grueso: va en diagonal
const DIAGONAL := 35.0          # grados de la diagonal
# Tinte de la foto de Equipo segun la vida (como en Silent Hill 2): color y fuerza en Bien,
# Herido y Grave; entre uno y otro se mezcla. En Grave late
const TINTE_BIEN := Color(0.55, 1.0, 0.5)
const TINTE_HERIDO := Color(1.0, 0.68, 0.15)
const TINTE_GRAVE := Color(1.0, 0.15, 0.1)
const FUERZA_TINTE := [0.18, 0.4, 0.55]   # bien, herido, grave
const LATIDO := 0.15              # cuanto sube y baja la fuerza en Grave
const LATIDO_VEL := 3.0           # rad/s del latido
const SHADER_TINTE := """shader_type canvas_item;
uniform vec4 tinte : source_color = vec4(1.0);
uniform float fuerza = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float luz = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(mix(c.rgb, tinte.rgb * (0.3 + luz * 1.4), fuerza), c.a);
}
"""
const COLORES_ESTADO := {
	"Bien": Color(0.75, 1.0, 0.6),
	"Herido": Color(1.0, 0.85, 0.1),
	"Grave": Color(1.0, 0.3, 0.25)
}

@onready var item_name_label: Label = $MainPanel/ItemName
@onready var item_description_label: RichTextLabel = $MainPanel/ItemDescription
@onready var foto_estado: TextureRect = $MainPanel/FotoEstado
@onready var mensaje_label: Label = $MainPanel/Mensaje
@onready var preview_container: SubViewportContainer = $MainPanel/PreviewContainer
@onready var preview_viewport: SubViewport = $MainPanel/PreviewContainer/PreviewViewport
@onready var inspect_viewer: Node3D = $MainPanel/PreviewContainer/PreviewViewport/PreviewWorld
@onready var inventory = Inventory
@onready var item_pivot: Node3D = $MainPanel/PreviewContainer/PreviewViewport/PreviewWorld/ItemPivot
@onready var preview_camera: Camera3D = $MainPanel/PreviewContainer/PreviewViewport/PreviewWorld/PreviewCamera
@onready var equipo_pivot: Node3D = $MainPanel/PreviewContainer/PreviewViewport/PreviewWorld/EquipoPivot

var current_state: InventoryState = InventoryState.NAVIGATING
var current_item_index: int = 0
var comando_actual: int = Comando.UTILIZAR
var combinar_desde: int = -1
var _en_comandos := false         # el cursor esta en los botones de abajo, no en la cuadricula
var _mensaje_tween: Tween = null
var _solo: bool = false           # corriendo la escena sola: siempre abierto
# Sin mapa de papel: M (inventory_map) no lo abre y le queda libre a la escena (en la defensa
# del tinaco prende y apaga la musica)
@export var con_mapa := true

var modelos: Array[Node3D] = []   # uno por objeto, en su lugar de la cuadricula (null sin modelo)
var current_model: Node3D = null  # el grande, del elegido
var mapa_ui: Control
var _mapa_directo := false        # el mapa se abrio con M desde el juego
var habilidades_ui: Control
var album_ui: Control
var libreta_ui: Control
var diario_ui: Control
var tiliches_ui: Control
var equipo_ui: Control
var _sub := {LIBRETA: InventoryState.DIARIO, TAZOS: InventoryState.HABILIDADES}   # la parte que abre cada una
var _subpestanas: Control
var _marco: Control
var _barra: Control
var _mochila: Control             # todo lo 2D de la Mochila
var _celdas: Array[Panel] = []
var _cuentas: Array[Label] = []
var _bolsillo_cajas := {}         # cual -> Panel
var _bolsillo_cuentas := {}       # cual -> Label
var _comando_botones: Array[Panel] = []
var _raton_antes := -1             # el modo del raton al abrir (abierto se ve el cursor); -1 = cerrado
var _comando_textos: Array[Label] = []
var _titulo_mochila: Label
var _cupo_label: Label
var _tipo_label: Label
var _vida_barra: ColorRect
var _vida_label: Label
var _lana_label: Label
var _fichas_label: Label
var _tiliches_iconos: Array[TextureRect] = []
var _tiliches_cuentas: Array[Label] = []
var _tiliches_aviso: Label
var _lienzo: Control              # el cursor de la Mochila
var _pivot_bolsillos: Node3D
var _tinte_fuerza := 0.0
var _tinte_t := 0.0
var _silueta: ShaderMaterial


func _ready() -> void:
	add_to_group("inventario_ui")
	var tema: Theme = $MainPanel.theme
	tema.default_font = MenuEstilo.FUENTE
	_quitar_lo_viejo()
	_marco = load("res://scripts/menu/MarcoMenu.gd").new()
	$MainPanel.add_child(_marco)
	$MainPanel.move_child(_marco, 0)
	_armar_mochila()
	mapa_ui = load("res://scripts/MapaUI.gd").new()
	mapa_ui.visible = false
	$MainPanel.add_child(mapa_ui)
	habilidades_ui = load("res://scripts/HabilidadesUI.gd").new()
	habilidades_ui.en_menu = true
	habilidades_ui.visible = false
	$MainPanel.add_child(habilidades_ui)
	album_ui = load("res://scripts/AlbumTazos.gd").new()
	album_ui.en_menu = true
	album_ui.visible = false
	$MainPanel.add_child(album_ui)
	tiliches_ui = load("res://scripts/TilichesUI.gd").new()
	tiliches_ui.en_menu = true
	$MainPanel.add_child(tiliches_ui)
	libreta_ui = load("res://scripts/LibretaUI.gd").new()
	libreta_ui.en_menu = true
	libreta_ui.visible = false
	$MainPanel.add_child(libreta_ui)
	diario_ui = load("res://scripts/MisionesUI.gd").new()
	diario_ui.en_menu = true
	$MainPanel.add_child(diario_ui)
	equipo_ui = load("res://scripts/menu/PaginaEquipo.gd").new()
	equipo_ui.ui = self
	equipo_ui.pivot = equipo_pivot
	$MainPanel.add_child(equipo_ui)
	# Sus marcos y la foto van debajo del 3D, como los de la Mochila
	$MainPanel.move_child(equipo_ui, preview_container.get_index())
	$MainPanel.move_child(foto_estado, preview_container.get_index())
	_subpestanas = Control.new()
	_subpestanas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_subpestanas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subpestanas.visible = false
	_subpestanas.draw.connect(_dibujar_subpestanas)
	$MainPanel.add_child(_subpestanas)
	_barra = load("res://scripts/menu/BarraMenu.gd").new()
	_barra.nombres = PESTANAS_MENU
	$MainPanel.add_child(_barra)
	$MainPanel.move_child(mensaje_label, -1)
	var tinte := ShaderMaterial.new()
	tinte.shader = Shader.new()
	tinte.shader.code = SHADER_TINTE
	foto_estado.material = tinte
	# Elegir una mision en el diario abre el mapa con su puntero
	diario_ui.ver_en_mapa.connect(func() -> void:
		ir_a_pestana(2))
	var libreta := get_node_or_null("/root/Libreta")
	if libreta:
		libreta.nueva_nota.connect(func(_id: String, _n: int) -> void: update_hint())
	inventory.inventory_changed.connect(refresh_carousel)
	Tazos.cambio.connect(_al_cambiar_tazos)
	Salud.cambio.connect(_actualizar_estado)
	for nombre in ["Cartera", "Tiliches", "Fichas"]:
		var fuente := get_node_or_null("/root/" + nombre)
		if fuente and fuente.has_signal("cambio"):
			fuente.cambio.connect(func(_a = null, _b = null) -> void:
				if visible and _lana_label:
					_actualizar_cartera())
	Bonos.cambio.connect(func() -> void:
		if visible and current_state == InventoryState.EQUIPO:
			equipo_ui.actualizar())
	# Se arman al cargar (unos 200 ms) para que abrir la primera vez no se trabe
	for nombre in SONIDOS:
		Sonidos.sonido(nombre)
	_solo = get_parent() == get_tree().root
	visible = false
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	mensaje_label.modulate.a = 0.0
	_actualizar_estado()
	if _solo:
		abrir()


# Lo del inventario de antes (Silent Hill 2) que ya no se usa: se esconde; los nodos se quedan
# porque la escena los trae
func _quitar_lo_viejo() -> void:
	for nombre in ["DarkBackground", "TituloEstado", "TituloEquipo", "TituloComando", "Estado", "SinMochila",
			"Capacidad", "ComandoExaminar", "ComandoUtilizar", "ComandoCombinar", "InspecHint",
			"FlechaIzquierda", "FlechaDerecha", "HighlightBox"]:
		var nodo := get_node_or_null("MainPanel/" + nombre) as CanvasItem
		if nodo:
			nodo.visible = false
	equipo_pivot.transform = Transform3D.IDENTITY
	foto_estado.visible = false
	mensaje_label.position = Vector2(VISTA.position.x + 10.0, VISTA.end.y - 22.0)
	mensaje_label.size = Vector2(VISTA.size.x - 20.0, 18.0)
	mensaje_label.add_theme_font_size_override("font_size", 12)
	mensaje_label.add_theme_color_override("font_color", MenuEstilo.CREMA)
	mensaje_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	mensaje_label.clip_text = true
	# Con fondo, para que se lea encima del modelo 3D (en Equipo sale sobre el personaje)
	var fondo_mensaje := MenuEstilo.caja(MenuEstilo.CAJA, MenuEstilo.ORO_OSC, 1, 4)
	fondo_mensaje.content_margin_left = 6.0
	fondo_mensaje.content_margin_right = 6.0
	mensaje_label.add_theme_stylebox_override("normal", fondo_mensaje)
	mensaje_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _process(delta: float) -> void:
	if not visible:
		return
	if is_instance_valid(current_model) and current_state != InventoryState.INSPECTING:
		current_model.rotation.y += GIRO_GRANDE * delta
	if foto_estado.visible:
		var fuerza := _tinte_fuerza
		if Salud.estado() == "Grave":
			_tinte_t += delta
			fuerza += LATIDO * (0.5 + 0.5 * sin(_tinte_t * LATIDO_VEL))
		(foto_estado.material as ShaderMaterial).set_shader_parameter("fuerza", fuerza)


func _al_cambiar_tazos() -> void:
	if visible:
		update_hint()


# Abre el menu en la Mochila y pausa el juego. Esta escena sigue corriendo en pausa
# (process_mode = Always) y el jugador deja de leer las teclas que comparte con el menu.
func abrir(sonar := true) -> void:
	if visible or not _jugador_libre():
		return
	# (la foto del juego ya no se usa: Equipo pone al personaje en 3D)
	get_tree().paused = true
	visible = true
	# Con el menu abierto se ve el cursor para escoger con el raton (JJ, 2026-12-05)
	_raton_antes = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if sonar:
		_sonar("menu_abrir")
	_barra.control = not Input.get_connected_joypads().is_empty()
	ir_a_pestana(0, false)


# Abre directo una pagina desde fuera del menu (los muebles de la casa del jugador,
# MueblesCasa.gd): "mapa" (como la M desde el juego: cerrarlo regresa al juego), "album",
# "libreta" o "diario"
func abrir_pagina(cual: String) -> void:
	abrir(false)
	if not visible:
		return
	match cual:
		"mapa":
			ir_a_pestana(2)
			_mapa_directo = true
		"album":
			_sub[TAZOS] = InventoryState.ALBUM
			ir_a_pestana(TAZOS)
		"libreta":
			_sub[LIBRETA] = InventoryState.LIBRETA
			ir_a_pestana(LIBRETA)
		"diario":
			_sub[LIBRETA] = InventoryState.DIARIO
			ir_a_pestana(LIBRETA)


func cerrar(sonido := "inv_cerrar") -> void:
	if visible:
		_sonar(sonido)
	_cerrar_paginas()
	_mapa_directo = false
	current_state = InventoryState.NAVIGATING
	visible = false
	get_tree().paused = false
	if _raton_antes >= 0:
		Input.mouse_mode = _raton_antes as Input.MouseMode
		_raton_antes = -1


# No se abre en una tienda, de cerca con un vendedor ni volando: ahi el jugador esta
# apagado (Interiores.gd, MapDron.gd)
func _jugador_libre() -> bool:
	var jugador := get_tree().get_first_node_in_group("jugador") as Player
	return jugador == null or (jugador.can_process() and jugador.is_physics_processing())


# La foto del juego pausado (lo que se veia al abrir) para el cuadro del personaje en Equipo
func _capturar_foto() -> void:
	if _solo:
		return
	var imagen := get_viewport().get_texture().get_image()
	if imagen == null or imagen.is_empty():
		return
	var ancho := imagen.get_width()
	var alto := imagen.get_height()
	var recorte := imagen.get_region(Rect2i(ancho * 3 / 10, int(alto * 0.22), ancho * 2 / 5, int(alto * 0.68)))
	foto_estado.texture = ImageTexture.create_from_image(recorte)


# --- Pestañas ---

# Las teclas de las pestañas de dos partes (TECLAS_PARTES). J / H: fuera de su pestaña la abren en la
# primera parte; dentro, cambian de parte. L / T: van a la segunda parte; estando en ella, cierran
func _tecla_partes(accion: String) -> void:
	var pestana: int = TECLAS_PARTES[accion][0]
	var parte: int = TECLAS_PARTES[accion][1]
	var estados: Array = PARTES[pestana].map(func(p): return p[0])
	if parte == 1:
		if current_state == estados[1]:
			cerrar()
			return
		_sub[pestana] = estados[1]
	elif pestana_actual() == pestana:
		_sub[pestana] = estados[1] if current_state == estados[0] else estados[0]
	else:
		_sub[pestana] = estados[0]
	_sonar("menu_pestana")
	ir_a_pestana(pestana, false)


func _dibujar_subpestanas() -> void:
	var partes: Array = PARTES.get(pestana_actual(), [])
	if partes.is_empty():
		return
	var r := SUBPESTANAS
	var ancho := r.size.x / 2.0
	for k in 2:
		var activa: bool = current_state == partes[k][0]
		var caja := Rect2(r.position.x + k * ancho, r.position.y, ancho - 3.0, r.size.y)
		_subpestanas.draw_style_box(MenuEstilo.caja(MenuEstilo.PESTANA_ACTIVA if activa else MenuEstilo.PESTANA,
			MenuEstilo.ORO if activa else MenuEstilo.ORO_OSC, 2 if activa else 1, 5), caja)
		_subpestanas.draw_string(MenuEstilo.FUENTE, caja.position + Vector2(0.0, 13.0), partes[k][1], HORIZONTAL_ALIGNMENT_CENTER,
			caja.size.x, 11, MenuEstilo.ORO if activa else MenuEstilo.GRIS)


func pestana_actual() -> int:
	match current_state:
		InventoryState.INSPECTING, InventoryState.COMBINING, InventoryState.REVELANDO:
			return 0
		InventoryState.ALBUM:
			return TAZOS
		InventoryState.DIARIO:
			return LIBRETA
	return maxi(ESTADO_DE_PESTANA.find(current_state), 0)


func _pestana_apagada(i: int) -> bool:
	return i == TILICHES and inventory.cangurera == null


func _cambiar_pestana(paso: int) -> void:
	var i := pestana_actual()
	for k in PESTANAS_MENU.size():
		i = wrapi(i + paso, 0, PESTANAS_MENU.size())
		if not _pestana_apagada(i):
			break
	_sonar("menu_pestana")
	ir_a_pestana(i, false)


func ir_a_pestana(i: int, sonar := true) -> void:
	i = wrapi(i, 0, PESTANAS_MENU.size())
	if _pestana_apagada(i):
		_sonar("ui_error")
		_mostrar_mensaje("Sin cangurera no traes tiliches. Te dan una por una misión.")
		return
	if sonar:
		_sonar("menu_pestana")
	_cerrar_paginas()
	_mapa_directo = false
	current_state = ESTADO_DE_PESTANA[i]
	if _sub.has(i):
		current_state = _sub[i]
	var con_3d := current_state == InventoryState.NAVIGATING or current_state == InventoryState.EQUIPO
	preview_container.visible = con_3d
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if con_3d else SubViewport.UPDATE_DISABLED
	match current_state:
		InventoryState.NAVIGATING:
			_mochila.visible = true
			_lienzo.visible = true
			item_pivot.visible = true
			_en_comandos = false
			refresh_carousel()
		InventoryState.EQUIPO:
			equipo_pivot.visible = true
			equipo_ui.mostrar()
		InventoryState.MAPA:
			mapa_ui.mostrar()
		InventoryState.LIBRETA:
			libreta_ui.mostrar()
		InventoryState.DIARIO:
			diario_ui.mostrar()
		InventoryState.HABILIDADES:
			habilidades_ui.mostrar("")
		InventoryState.ALBUM:
			album_ui.mostrar()
		InventoryState.TILICHES:
			tiliches_ui.mostrar()
	update_hint()


func _cerrar_paginas() -> void:
	mapa_ui.visible = false
	habilidades_ui.visible = false
	album_ui.cerrar()
	tiliches_ui.cerrar()
	libreta_ui.cerrar()
	diario_ui.cerrar()
	equipo_ui.cerrar()
	foto_estado.visible = false
	_mochila.visible = false
	_lienzo.visible = false
	inspect_viewer.set_inspection_active(false)
	combinar_desde = -1
	clear_all_models()


# Con `id`, la pagina abre con esa habilidad elegida (al venir del show de un tazo)
func _abrir_habilidades(id := "") -> void:
	_sub[TAZOS] = InventoryState.HABILIDADES
	ir_a_pestana(TAZOS)
	if id != "":
		habilidades_ui.mostrar(id)


func _unhandled_input(event: InputEvent) -> void:
	# Abriendo una bolsa: ni Tab cierra; TazoRevelacion avisa al terminar
	if visible and current_state == InventoryState.REVELANDO:
		get_viewport().set_input_as_handled()
		return
	if not con_mapa and event.is_action("inventory_map"):
		return
	if event.is_action_pressed("inventory_toggle"):
		if not visible:
			abrir()
		elif not _solo:
			cerrar()
		get_viewport().set_input_as_handled()
		return
	if not visible:
		# M (o Select) desde el juego abre directo el mapa, aunque no tengas piezas
		if event.is_action_pressed("inventory_map") and _jugador_libre():
			abrir(false)
			if visible:
				ir_a_pestana(2)
				_mapa_directo = true
			get_viewport().set_input_as_handled()
		# El bolsillo de buff, sin abrir nada
		# exact_match: Shift/Ctrl+X son teclas de la safehouse
		elif event.is_action_pressed("inventory_buff", false, true) and _jugador_libre():
			var aviso: String = inventory.usar_buff()
			if aviso != "":
				Sonidos.tocar(self, "inv_usar", VOLUMEN_SONIDOS)
			get_viewport().set_input_as_handled()
		return
	# WASD navega como las flechas (JJ, 2026-12-05): el arbol esta en pausa, asi que el jugador no camina
	var flecha := _wasd(event)
	if flecha:
		event = flecha
	var suelta := current_state != InventoryState.INSPECTING and current_state != InventoryState.COMBINING
	if suelta and (event.is_action_pressed("inventory_tab_next") or event.is_action_pressed("inventory_tab_prev")):
		_cambiar_pestana(1 if event.is_action_pressed("inventory_tab_next") else -1)
		get_viewport().set_input_as_handled()
		return
	if suelta:
		for accion: String in ATAJOS:
			if event.is_action_pressed(accion):
				if TECLAS_PARTES.has(accion):
					_tecla_partes(accion)
				elif pestana_actual() == ATAJOS[accion]:
					cerrar("mapa_cerrar" if accion == "inventory_map" else "inv_cerrar")
				else:
					ir_a_pestana(ATAJOS[accion])
				get_viewport().set_input_as_handled()
				return
	match current_state:
		InventoryState.MAPA:
			if event.is_action_pressed("inventory_back"):
				cerrar("mapa_cerrar")
			elif event.is_action_pressed("inspect_zoom_in"):
				mapa_ui.acercar(1)
			elif event.is_action_pressed("inspect_zoom_out"):
				mapa_ui.acercar(-1)
			get_viewport().set_input_as_handled()
			return
		InventoryState.TILICHES, InventoryState.ALBUM, InventoryState.HABILIDADES, InventoryState.LIBRETA, InventoryState.DIARIO:
			if event.is_action_pressed("inventory_back"):
				cerrar()
			else:
				var pagina: Control = {InventoryState.TILICHES: tiliches_ui, InventoryState.ALBUM: album_ui,
					InventoryState.HABILIDADES: habilidades_ui, InventoryState.LIBRETA: libreta_ui,
					InventoryState.DIARIO: diario_ui}[current_state]
				pagina.manejar(event)
			get_viewport().set_input_as_handled()
			return
		InventoryState.EQUIPO:
			if event.is_action_pressed("inventory_back"):
				cerrar()
			else:
				equipo_ui.manejar(event)
			get_viewport().set_input_as_handled()
			return
	_manejar_mochila(event)


# --- La Mochila: cuadricula y comandos ---

# W A S D -> inspect_up/left/down/right (las flechas), para que sirvan en todas las pestañas
func _wasd(event: InputEvent) -> InputEventAction:
	if not event is InputEventKey or event.echo:
		return null
	var accion: String = {KEY_W: "inspect_up", KEY_A: "inspect_left", KEY_S: "inspect_down", KEY_D: "inspect_right"}.get((event as InputEventKey).physical_keycode, "")
	if accion == "":
		return null
	var nueva := InputEventAction.new()
	nueva.action = accion
	nueva.pressed = event.pressed
	return nueva


# El raton en la Mochila: clic en una casilla la escoge y otro clic abre sus botones; clic en un boton lo hace;
# clic derecho regresa. true si lo tomo
func _raton_mochila(event: InputEvent) -> bool:
	if not event is InputEventMouseButton or not event.pressed:
		return false
	var boton := event as InputEventMouseButton
	if boton.button_index == MOUSE_BUTTON_RIGHT:
		_regresar()
		return true
	if boton.button_index != MOUSE_BUTTON_LEFT or current_state == InventoryState.INSPECTING:
		return false
	var lista := _comandos_visibles()
	if _en_comandos:
		for k in mini(_comando_botones.size(), lista.size()):
			if _comando_botones[k].visible and _comando_botones[k].get_global_rect().has_point(boton.position):
				comando_actual = lista[k]
				_ejecutar_comando()
				return true
	var local := _lienzo.get_global_transform().affine_inverse() * boton.position
	for i in inventory.get_item_count():
		if not _rect_celda(i).has_point(local):
			continue
		if current_state == InventoryState.COMBINING:
			current_item_index = i
			_elegir_centro()
			_terminar_combinacion()
		elif i == current_item_index and not _en_comandos:
			_sonar("menu_elegir")
			_en_comandos = true
			comando_actual = lista[0] if not lista.is_empty() else Comando.UTILIZAR
			update_hint()
		else:
			_en_comandos = false
			_sonar("menu_mover")
			current_item_index = i
			_elegir_centro()
			update_hint()
		return true
	return false


func _manejar_mochila(event: InputEvent) -> void:
	if _raton_mochila(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("inventory_back"):
		_regresar()
		get_viewport().set_input_as_handled()
		return
	# Examinando, las flechas giran el modelo (InventoryInspectViewer)
	if current_state == InventoryState.INSPECTING:
		return
	var total: int = inventory.get_item_count()
	var izquierda := event.is_action_pressed("inspect_left") or event.is_action_pressed("inventory_previous")
	var derecha := event.is_action_pressed("inspect_right") or event.is_action_pressed("inventory_next")
	var arriba := event.is_action_pressed("inspect_up")
	var abajo := event.is_action_pressed("inspect_down")
	var confirma := event.is_action_pressed("inventory_confirm") or event.is_action_pressed("jump")
	if not (izquierda or derecha or arriba or abajo or confirma):
		return
	get_viewport().set_input_as_handled()
	if _en_comandos:
		if izquierda or derecha:
			_mover_comando(-1 if izquierda else 1)
		elif arriba:
			_sonar("ui_cancelar")
			_en_comandos = false
			update_hint()
		elif confirma:
			_ejecutar_comando()
		return
	if confirma:
		if current_state == InventoryState.COMBINING:
			_terminar_combinacion()
		elif total > 0:
			_sonar("menu_elegir")
			_en_comandos = true
			var lista := _comandos_visibles()
			comando_actual = lista[0] if not lista.is_empty() else Comando.UTILIZAR
			update_hint()
		return
	if total <= 1:
		return
	var i := current_item_index
	if izquierda:
		i = wrapi(i - 1, 0, total)
	elif derecha:
		i = wrapi(i + 1, 0, total)
	elif arriba:
		i = i - COLUMNAS if i - COLUMNAS >= 0 else i
	elif abajo:
		i = i + COLUMNAS if i + COLUMNAS < total else (total - 1 if i / COLUMNAS < (total - 1) / COLUMNAS else i)
	if i != current_item_index:
		_sonar("menu_mover")
		current_item_index = i
		_elegir_centro()


# Un paso atras: de examinar, combinar o los botones a la cuadricula; de la cuadricula, cierra
func _regresar() -> void:
	match current_state:
		InventoryState.INSPECTING:
			_sonar("ui_cancelar")
			set_inspection_mode(false)
		InventoryState.COMBINING:
			_sonar("ui_cancelar")
			current_state = InventoryState.NAVIGATING
			combinar_desde = -1
			update_hint()
		_:
			if _en_comandos:
				_sonar("ui_cancelar")
				_en_comandos = false
				update_hint()
			elif not _solo:
				cerrar()


# Los comandos que aplican al objeto elegido, en el orden en que se ven
func _comandos_visibles() -> Array[int]:
	var lista: Array[int] = []
	var item: InventoryItemData = inventory.get_item(current_item_index)
	if item == null:
		return lista
	# Utilizar tambien es Abrir (bolsa), Equipar (arma), Ponerse (amuleto, ropa), Usar (estampita) y
	# tomarse lo que deja botella
	if item.curacion > 0 or item.bolsa_tazo or item.dano > 0 or item.arma_fuego != "" or item.es_amuleto() \
			or item.es_ropa() or item.estampita != "" or item.deja:
		lista.append(Comando.UTILIZAR)
	if is_instance_valid(current_model):
		lista.append(Comando.EXAMINAR)
	if inventory.get_item_count() > 1:
		lista.append(Comando.COMBINAR)
	if Inventory.bolsillo_de(item) != "":
		lista.append(Comando.BOLSILLO)
	return lista


func _mover_comando(paso: int) -> void:
	var lista := _comandos_visibles()
	if lista.is_empty():
		return
	var antes := comando_actual
	comando_actual = lista[wrapi(lista.find(comando_actual) + paso, 0, lista.size())]
	if comando_actual != antes:
		_sonar("menu_mover")
	update_hint()


func _ejecutar_comando() -> void:
	if not comando_actual in _comandos_visibles():
		_sonar("ui_error")
		_mostrar_mensaje("No se puede.")
		return
	match comando_actual:
		Comando.EXAMINAR:
			_sonar("inv_examinar")
			set_inspection_mode(true)
		Comando.UTILIZAR:
			# Con algo en brazos (una mision) no se come ni se equipa nada (JJ, 2026-12-05)
			var jugador := get_tree().get_first_node_in_group("jugador")
			if jugador and jugador.has_method("trae_carga") and jugador.trae_carga():
				_sonar("ui_error")
				_mostrar_mensaje("Traes las manos ocupadas.")
				return
			_utilizar()
		Comando.COMBINAR:
			_sonar("menu_elegir")
			current_state = InventoryState.COMBINING
			combinar_desde = current_item_index
			_en_comandos = false
			update_hint()
		Comando.BOLSILLO:
			var item: InventoryItemData = inventory.get_item(current_item_index)
			var cual: String = inventory.al_bolsillo(item)
			_sonar("inv_usar")
			if inventory.bolsillos[cual] == item:
				_mostrar_mensaje("%s al bolsillo de %s." % [item.item_name, _nombre_bolsillo(cual)])
			else:
				_mostrar_mensaje("Sacaste %s del bolsillo." % item.item_name)


func _nombre_bolsillo(cual: String) -> String:
	for b in BOLSILLOS:
		if b[0] == cual:
			return String(b[1]).to_lower()
	return cual


# Como se llama "Utilizar" para cada cosa
func _nombre_utilizar(item: InventoryItemData) -> String:
	if item.bolsa_tazo:
		return "Abrir"
	if item.arma_fuego != "":
		return "A la mano"
	if item.dano > 0:
		return "Soltar" if item == inventory.equipada else "Equipar"
	if item.es_amuleto() or item.es_ropa():
		return "Ponerse"
	if item.estampita != "":
		return "Usar"
	return COMANDOS[Comando.UTILIZAR]


func _utilizar() -> void:
	var item: InventoryItemData = inventory.get_item(current_item_index)
	if item.bolsa_tazo:
		_abrir_bolsa()
		return
	if item.arma_fuego != "":
		var jugador := get_tree().get_first_node_in_group("jugador")
		var pistola: Node = jugador.get_node_or_null("Pistola") if jugador else null
		if pistola == null:
			_sonar("ui_error")
			_mostrar_mensaje("Aquí no traes pistola.")
			return
		_sonar("inv_usar")
		pistola.poner(item.arma_fuego)
		_mostrar_mensaje("En la mano: %s." % item.item_name)
		return
	if item.dano > 0:
		_sonar("inv_usar")
		inventory.equipar_arma(item)
		_mostrar_mensaje(("Peleas con: %s." % item.item_name) if inventory.equipada == item else "Peleas con lo mejor que traes.")
		return
	if item.es_ropa():
		_sonar("inv_usar")
		var antes: InventoryItemData = Bonos.ropa[item.ropa]
		inventory.poner_ropa(current_item_index)
		_mostrar_mensaje("Te pusiste: %s.%s" % [item.item_name, ("  Te quitaste: %s." % antes.item_name) if antes else ""])
		return
	if item.es_amuleto():
		_sonar("inv_usar")
		var antes: Array = Bonos.puestos.duplicate()
		inventory.poner_amuleto(current_item_index)
		var quitado: InventoryItemData = antes[0] if not antes.has(null) else null
		_mostrar_mensaje("Te pusiste: %s.%s" % [item.item_name, ("  Te quitaste: %s." % quitado.item_name) if quitado else ""])
		return
	if item.estampita != "":
		_sonar("inv_usar")
		Bonos.usar_estampita(item.estampita)
		inventory.remove_item(current_item_index)
		_mostrar_mensaje("%s: %s." % [item.item_name, item.efecto])
		return
	# El Milagro del tinaco tambien sirve con la vida llena si ya usaste Segundo aire
	var recarga := item.recarga_segundo_aire and Tazos.segundo_aire_usado
	# Lo que deja botella se puede tomar con la vida llena (para sacar la botella)
	if Salud.llena() and not recarga and item.deja == null:
		_sonar("ui_error")
		_mostrar_mensaje("No lo necesitas ahorita.")
		return
	var subio: int = inventory.usar_curacion(current_item_index)
	Sonidos.usar_item(self, item, subio)
	if item.recarga_segundo_aire:
		Tazos.segundo_aire_usado = false
	# La flor de curar a los pies y, al cerrar el menu, el personaje toma (animacion Drink):
	# el juego esta en pausa, se ve al cerrar (EfectosPixel)
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador and jugador.has_method("efecto"):
		jugador.efecto("curar", Vector3.ZERO)
	if jugador and jugador.has_method("beber"):
		jugador.beber()
	var mensaje := "%s: +%d de vida." % [item.item_name, subio] if item.curacion > 0 else "Te tomaste el %s." % item.item_name
	if item.deja:
		mensaje += " Te queda: %s." % item.deja.item_name.to_lower()
	_mostrar_mensaje(mensaje)


# Una bolsa especial de Takis: se gasta, sale un tazo (Tazos.abrir_bolsa) y su show encima
# del menu (TazoRevelacion). Al cerrarlo regresas a la Mochila
func _abrir_bolsa() -> void:
	inventory.remove_item(current_item_index)
	var tazo: TazoData = Tazos.abrir_bolsa()
	if tazo == null:
		return
	current_state = InventoryState.REVELANDO
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var show := TazoRevelacion.abrir(self, tazo, Tazos.es_repetido(tazo), Tazos.ultima_serie)
	await show.termino
	current_state = InventoryState.NAVIGATING
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_en_comandos = false
	refresh_carousel()
	# Cerrado con H: directo a la pagina, con lo que desbloqueo elegido
	if show.ir_a_habilidades:
		_abrir_habilidades(tazo.desbloquea if not Tazos.es_repetido(tazo) else "")
		return
	_mostrar_mensaje(TazoRevelacion.texto_puntos(tazo, Tazos.es_repetido(tazo)) + (": H para gastarlos." if Tazos.ultimos_puntos > 0 else "."))


func _terminar_combinacion() -> void:
	if current_item_index == combinar_desde:
		_sonar("ui_error")
		_mostrar_mensaje("Elige otro objeto.")
		return
	var desde := combinar_desde
	current_state = InventoryState.NAVIGATING
	combinar_desde = -1
	var resultado: InventoryItemData = inventory.combinar(desde, current_item_index)
	if resultado == null:
		_sonar("ui_error")
		update_hint()
		_mostrar_mensaje("Eso no se puede combinar.")
		return
	_sonar("inv_combinar")
	current_item_index = inventory.get_item_count() - 1
	refresh_carousel()
	_mostrar_mensaje("Hiciste: %s." % resultado.item_name)


# Sonidos del menu (Sonidos.gd): suenan con el juego en pausa
func _sonar(nombre: String) -> void:
	Sonidos.tocar(self, nombre, VOLUMEN_SONIDOS)


func _actualizar_estado() -> void:
	# El tinte de la foto: verde leve sano, ambar herido, rojo grave, mezclado por la vida
	# (los cortes son los de Salud.estado: 60 % y 25 %)
	var f := clampf(float(Salud.vida) / maxf(Salud.vida_max, 1.0), 0.0, 1.0)
	var color: Color
	if f >= 0.6:
		color = TINTE_BIEN
		_tinte_fuerza = FUERZA_TINTE[0]
	elif f >= 0.25:
		var k := (f - 0.25) / 0.35
		color = TINTE_HERIDO.lerp(TINTE_BIEN, k * k)
		_tinte_fuerza = lerpf(FUERZA_TINTE[1], FUERZA_TINTE[0], k * k)
	else:
		var k := f / 0.25
		color = TINTE_GRAVE.lerp(TINTE_HERIDO, k)
		_tinte_fuerza = lerpf(FUERZA_TINTE[2], FUERZA_TINTE[1], k)
	if foto_estado.material:
		(foto_estado.material as ShaderMaterial).set_shader_parameter("tinte", color)
		(foto_estado.material as ShaderMaterial).set_shader_parameter("fuerza", _tinte_fuerza)
	if visible and _vida_label:
		_actualizar_vida()


func _mostrar_mensaje(texto: String) -> void:
	if _mensaje_tween and _mensaje_tween.is_valid():
		_mensaje_tween.kill()
	mensaje_label.text = texto
	mensaje_label.modulate.a = 1.0
	# Abajo de la vista de la Mochila, o abajo del personaje en Equipo (tapa un rato su estado)
	var caja: Rect2 = equipo_ui.FOTO.grow_individual(6.0, 0.0, 6.0, 0.0) if current_state == InventoryState.EQUIPO else VISTA.grow(-10.0)
	mensaje_label.position = Vector2(caja.position.x, caja.end.y - 20.0)
	mensaje_label.size = Vector2(caja.size.x, 20.0)
	_mensaje_tween = create_tween()
	_mensaje_tween.tween_interval(2.5)
	_mensaje_tween.tween_property(mensaje_label, "modulate:a", 0.0, 0.5)


func set_inspection_mode(active: bool) -> void:
	current_state = InventoryState.INSPECTING if active else InventoryState.NAVIGATING
	if active:
		_en_comandos = false
	inspect_viewer.set_active_model(current_model)
	inspect_viewer.set_inspection_active(active)
	update_hint()


# --- Modelos en la pantalla ---

# Metros que mide un pixel a DIST de la camara
func _metros_por_pixel() -> float:
	return 2.0 * DIST * tan(deg_to_rad(preview_camera.fov) / 2.0) / float(preview_viewport.size.y)


# Pone el modelo de `item` (o de `escena`, si no hay item) centrado en `rect` de la pantalla, del
# tamaño del rect. Con `silueta`, plano y oscuro (lo que todavia no tienes). Regresa el nodo
func modelo_en(padre: Node3D, rect: Rect2, item: InventoryItemData, escena: PackedScene = null, silueta := false, margen := 8.0) -> Node3D:
	var dato := item
	if dato == null:
		if escena == null:
			return null
		dato = InventoryItemData.new()
		dato.inspection_model = escena
	var tamano := (minf(rect.size.x, rect.size.y) - margen) * _metros_por_pixel()
	var modelo := dato.crear_modelo(tamano)
	if modelo == null:
		return null
	if silueta:
		_pintar_silueta(modelo)
	var lugar := Node3D.new()
	lugar.position = preview_camera.project_position(rect.get_center(), DIST)
	lugar.rotation.y = deg_to_rad(25.0)
	# Lo plano (collares, medallas, placas) viene acostado y de frente se veia de canto, una raya:
	# se levanta hacia la camara para que se vea su cara
	var caja := Mueble.medir(modelo)
	if caja.size.x > LARGO * maxf(caja.size.y, caja.size.z):
		# Lo largo y delgado (machetes, tubos, armas): de lado y en diagonal, que ocupe el cuadro
		lugar.rotation = Vector3(0.0, 0.0, deg_to_rad(DIAGONAL))
		lugar.scale = Vector3.ONE * 1.3
	elif caja.size.y < ACOSTADO * maxf(caja.size.x, caja.size.z):
		lugar.rotation.x = deg_to_rad(LEVANTAR)
	lugar.add_child(modelo)
	padre.add_child(lugar)
	return lugar


func _pintar_silueta(nodo: Node) -> void:
	if _silueta == null:
		# Shader fijo y no StandardMaterial3D: ese arma su shader despues y la malla se dibujaba
		# un cuadro sin material (errores "material is null")
		_silueta = ShaderMaterial.new()
		_silueta.shader = Shader.new()
		_silueta.shader.code = "shader_type spatial;\nrender_mode unshaded;\nuniform vec4 color : source_color;\nvoid fragment() { ALBEDO = color.rgb; }\n"
		_silueta.set_shader_parameter("color", SILUETA)
	if nodo is MeshInstance3D and (nodo as MeshInstance3D).mesh:
		var malla := nodo as MeshInstance3D
		for i in malla.mesh.get_surface_count():
			malla.set_surface_override_material(i, _silueta)
	elif nodo is GeometryInstance3D:
		(nodo as GeometryInstance3D).visible = false
	for hijo in nodo.get_children():
		_pintar_silueta(hijo)


# --- Mochila: armar y rearmar ---

func _armar_mochila() -> void:
	_mochila = Control.new()
	_mochila.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mochila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$MainPanel.add_child(_mochila)
	# Debajo del 3D: los marcos van atras de sus modelos
	$MainPanel.move_child(_mochila, preview_container.get_index())
	_titulo_mochila = MenuEstilo.label(_mochila, "", 15, MenuEstilo.ORO, Vector2(REJILLA.x, 56.0))
	_cupo_label = MenuEstilo.label(_mochila, "", 12, MenuEstilo.GRIS, Vector2(REJILLA.x + 150.0, 59.0))
	for i in MAX_CELDAS:
		var r := _rect_celda(i)
		_celdas.append(MenuEstilo.panel(_mochila, r, MenuEstilo.CASILLA, MenuEstilo.ORILLA_CASILLA, 1, 6))
	MenuEstilo.label(_mochila, "Bolsillos", 13, MenuEstilo.CREMA, Vector2(REJILLA.x, BOLSILLOS_Y))
	MenuEstilo.label(_mochila, "(se usan sin abrir la mochila)", 10, MenuEstilo.GRIS, Vector2(REJILLA.x + 70.0, BOLSILLOS_Y + 3.0))
	for k in BOLSILLOS.size():
		var r := _rect_bolsillo(k)
		var cual: String = BOLSILLOS[k][0]
		_bolsillo_cajas[cual] = MenuEstilo.panel(_mochila, r, MenuEstilo.CASILLA, MenuEstilo.ORO, 2, 6)
		MenuEstilo.label(_mochila, BOLSILLOS[k][2], 12, MenuEstilo.ORO, r.position + Vector2(r.size.x - 15.0, 3.0))
		var l := MenuEstilo.label(_mochila, BOLSILLOS[k][1], 10, MenuEstilo.GRIS, Vector2(r.position.x, r.end.y + 1.0), r.size.x)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var y_vida := CARTERA.position.y + 30.0
	MenuEstilo.label(_mochila, "Vida", 12, MenuEstilo.GRIS, Vector2(REJILLA.x, y_vida - 2.0))
	MenuEstilo.panel(_mochila, Rect2(REJILLA.x + 40.0, y_vida, 150.0, 12.0), Color8(14, 10, 9), MenuEstilo.ORO_OSC, 1, 3)
	_vida_barra = ColorRect.new()
	_vida_barra.position = Vector2(REJILLA.x + 42.0, y_vida + 2.0)
	_vida_barra.size = Vector2(146.0, 8.0)
	_mochila.add_child(_vida_barra)
	_vida_label = MenuEstilo.label(_mochila, "", 12, MenuEstilo.CREMA, Vector2(REJILLA.x + 198.0, y_vida - 2.0))
	_armar_cartera()
	# Derecha: el modelo grande y lo que es
	MenuEstilo.panel(_mochila, VISTA, MenuEstilo.CAJA, MenuEstilo.ORO_OSC, 1, 8)
	MenuEstilo.panel(_mochila, INFO, MenuEstilo.CAJA, MenuEstilo.ORO, 2, 8)
	item_name_label.reparent(_mochila)
	item_name_label.position = INFO.position + Vector2(12.0, 6.0)
	item_name_label.size = Vector2(INFO.size.x - 24.0, 22.0)
	item_name_label.add_theme_font_size_override("font_size", 18)
	item_name_label.add_theme_color_override("font_color", MenuEstilo.ORO)
	item_name_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_tipo_label = MenuEstilo.label(_mochila, "", 11, MenuEstilo.GRIS, INFO.position + Vector2(12.0, 30.0), INFO.size.x - 24.0)
	item_description_label.reparent(_mochila)
	item_description_label.position = INFO.position + Vector2(12.0, 48.0)
	item_description_label.size = Vector2(INFO.size.x - 24.0, INFO.size.y - 82.0)
	item_description_label.add_theme_font_size_override("normal_font_size", 12)
	item_description_label.add_theme_color_override("default_color", MenuEstilo.CREMA)
	item_description_label.scroll_active = false
	item_description_label.bbcode_enabled = true
	var ancho := (INFO.size.x - 24.0 - 3.0 * 4.0) / 4.0
	for k in 4:
		var r := Rect2(INFO.position.x + 12.0 + k * (ancho + 4.0), INFO.end.y - 28.0, ancho, 20.0)
		_comando_botones.append(MenuEstilo.panel(_mochila, r, MenuEstilo.PESTANA, MenuEstilo.ORO_OSC, 1, 5))
		var l := MenuEstilo.label(_mochila, "", 11, MenuEstilo.GRIS, r.position + Vector2(0.0, 3.0), ancho)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_comando_textos.append(l)
	_lienzo = Control.new()
	_lienzo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lienzo.draw.connect(_dibujar_mochila)
	$MainPanel.add_child(_lienzo)
	$MainPanel.move_child(_lienzo, preview_container.get_index() + 1)
	_lienzo.set_meta("mochila", true)
	_pivot_bolsillos = Node3D.new()
	inspect_viewer.add_child(_pivot_bolsillos)
	for i in MAX_CELDAS:
		var l := MenuEstilo.label(_lienzo, "", 11, MenuEstilo.CREMA)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 3)
		_cuentas.append(l)
	for cual in _bolsillo_cajas:
		var l := MenuEstilo.label(_lienzo, "", 11, MenuEstilo.CREMA)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 3)
		_bolsillo_cuentas[cual] = l


func _rect_celda(i: int) -> Rect2:
	return Rect2(REJILLA + Vector2((i % COLUMNAS) * (CELDA + HUECO), (i / COLUMNAS) * (CELDA + HUECO)), Vector2(CELDA, CELDA))


func _rect_bolsillo(k: int) -> Rect2:
	return Rect2(REJILLA.x + k * 66.0, BOLSILLOS_Y + 20.0, 56.0, 46.0)


# Rearma la Mochila (al abrir o si cambia lo que traes)
func refresh_carousel() -> void:
	# Cerrado no se arma nada (recoger cosas no carga modelos); abrir() lo refresca
	if not visible:
		return
	if current_state == InventoryState.EQUIPO:
		equipo_ui.actualizar()
		return
	if current_state != InventoryState.NAVIGATING and current_state != InventoryState.INSPECTING and current_state != InventoryState.COMBINING:
		return
	clear_all_models()
	var total: int = inventory.get_item_count()
	var cupo: int = inventory.capacidad()
	_titulo_mochila.text = inventory.mochila.item_name if inventory.mochila else "Sin mochila"
	_cupo_label.position.x = REJILLA.x + MenuEstilo.FUENTE.get_string_size(_titulo_mochila.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 14.0
	_cupo_label.text = "%d de %d" % [total, cupo]
	_cupo_label.add_theme_color_override("font_color", MenuEstilo.ROJO if total >= cupo else MenuEstilo.GRIS)
	var lugares := mini(maxi(cupo, total), MAX_CELDAS)
	for i in MAX_CELDAS:
		_celdas[i].visible = i < lugares
		MenuEstilo.color_fondo(_celdas[i], MenuEstilo.CASILLA if i < total else MenuEstilo.CASILLA_VACIA)
		var n: int = inventory.cantidad(i) if i < total else 0
		var cuenta := _cuentas[i]
		cuenta.visible = n > 1
		if n > 1:
			cuenta.text = "x%d" % n
			var r := _rect_celda(i)
			cuenta.position = r.end - Vector2(4.0 + MenuEstilo.FUENTE.get_string_size(cuenta.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, 16.0)
	for i in mini(total, MAX_CELDAS):
		modelos.append(modelo_en(item_pivot, _rect_celda(i), inventory.get_item(i), null, false, 14.0))
	# Bolsillos
	for k in BOLSILLOS.size():
		var cual: String = BOLSILLOS[k][0]
		var item: InventoryItemData = inventory.bolsillo(cual)
		var caja: Panel = _bolsillo_cajas[cual]
		MenuEstilo.color_borde(caja, MenuEstilo.ORO if item else MenuEstilo.ORO_OSC)
		var cuenta: Label = _bolsillo_cuentas[cual]
		cuenta.visible = item != null
		if item:
			var r := _rect_bolsillo(k)
			modelo_en(_pivot_bolsillos, Rect2(r.position + Vector2(4.0, 6.0), Vector2(34.0, 34.0)), item)
			cuenta.text = "x%d" % inventory.cuantos(item)
			cuenta.position = r.end - Vector2(20.0, 17.0)
	_actualizar_vida()
	if total == 0:
		current_item_index = 0
		item_name_label.text = "Sin objetos"
		_tipo_label.text = ""
		item_description_label.text = "No traes nada en la mochila."
		inspect_viewer.set_active_model(null)
		update_hint()
		return
	if current_item_index >= total:
		current_item_index = total - 1
	_elegir_centro()


func _actualizar_vida() -> void:
	var f := clampf(float(Salud.vida) / maxf(Salud.vida_max, 1.0), 0.0, 1.0)
	_vida_barra.size.x = 146.0 * f
	_vida_barra.color = COLORES_ESTADO[Salud.estado()].darkened(0.15)
	_vida_label.text = "%d / %d" % [Salud.vida, Salud.vida_max]
	_actualizar_cartera()


# La caja de abajo a la derecha: lana, fichas del Sotano y los tiliches que traes (los que mas
# tienes primero; todos estan en la pestaña Tiliches)
func _armar_cartera() -> void:
	MenuEstilo.panel(_mochila, CARTERA, MenuEstilo.CAJA, MenuEstilo.ORO_OSC, 1, 8)
	var x := CARTERA.position.x + 12.0
	var y := CARTERA.position.y
	MenuEstilo.label(_mochila, "Lana", 12, MenuEstilo.GRIS, Vector2(x, y + 7.0))
	_lana_label = MenuEstilo.label(_mochila, "", 16, MenuEstilo.ORO, Vector2(x + 38.0, y + 4.0), 100.0)
	_fichas_label = MenuEstilo.label(_mochila, "", 12, MenuEstilo.CREMA, Vector2(x + 140.0, y + 7.0), 120.0)
	_fichas_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	MenuEstilo.label(_mochila, "Tiliches", 10, MenuEstilo.GRIS, Vector2(x, y + 30.0))
	for k in CARTERA_TILICHES:
		var en := Vector2(x + 48.0 + k * 27.0, y + 30.0)
		var icono := TextureRect.new()
		icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.position = en
		icono.size = Vector2(16.0, 16.0)
		_mochila.add_child(icono)
		_tiliches_iconos.append(icono)
		var cuenta := MenuEstilo.label(_mochila, "", 10, MenuEstilo.CREMA, en + Vector2(-4.0, 16.0), 24.0)
		cuenta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tiliches_cuentas.append(cuenta)
	_tiliches_aviso = MenuEstilo.label(_mochila, "", 11, MenuEstilo.GRIS, Vector2(x + 48.0, y + 32.0), 210.0)


func _actualizar_cartera() -> void:
	var cartera := get_node_or_null("/root/Cartera")
	_lana_label.text = ("$ %d" % cartera.pesos) if cartera else "—"
	var fichas := get_node_or_null("/root/Fichas")
	_fichas_label.text = ("Fichas  %d" % fichas.fichas) if fichas and fichas.fichas > 0 else ""
	var tiliches := get_node_or_null("/root/Tiliches")
	var ids: Array = []
	if tiliches:
		for id: String in tiliches.cantidades:
			if tiliches.cantidades[id] > 0:
				ids.append(id)
		ids.sort_custom(func(a: String, b: String) -> bool: return tiliches.cantidades[a] > tiliches.cantidades[b])
	for k in CARTERA_TILICHES:
		var hay := k < ids.size()
		_tiliches_iconos[k].visible = hay
		_tiliches_cuentas[k].visible = hay
		if hay:
			_tiliches_iconos[k].texture = Materiales.icono(ids[k])
			_tiliches_cuentas[k].text = str(tiliches.cantidades[ids[k]])
	if inventory.cangurera == null:
		_tiliches_aviso.text = "Sin cangurera no traes tiliches."
	elif ids.is_empty():
		_tiliches_aviso.text = "Nada todavía."
	elif ids.size() > CARTERA_TILICHES:
		_tiliches_aviso.text = ""
		_tiliches_cuentas[CARTERA_TILICHES - 1].text = "+%d" % (ids.size() - CARTERA_TILICHES + 1)
		_tiliches_iconos[CARTERA_TILICHES - 1].visible = false
	else:
		_tiliches_aviso.text = ""


# Lo del objeto elegido: textos, el modelo grande y los comandos
func _elegir_centro() -> void:
	var item: InventoryItemData = inventory.get_item(current_item_index)
	if item == null:
		return
	var n: int = inventory.cantidad(current_item_index)
	item_name_label.text = item.item_name
	_tipo_label.text = _tipo(item) + ("  ·  x%d" % n if n > 1 else "") + ("  ·  Equipada" if item == inventory.equipada else "")
	var texto := item.description
	if item.efecto != "":
		texto += "\n[color=#aadc8c]%s[/color]" % item.efecto
	elif item.curacion > 0:
		texto += "\n[color=#aadc8c]+%d de vida[/color]" % item.curacion
	elif item.dano > 0:
		texto += "\n[color=#aadc8c]Daño %d[/color]" % item.dano
	item_description_label.text = texto
	if is_instance_valid(current_model):
		current_model.queue_free()
	current_model = modelo_en(item_pivot, Rect2(VISTA.position + Vector2(40.0, 10.0), VISTA.size - Vector2(80.0, 34.0)), item, null, false, 0.0)
	inspect_viewer.set_active_model(current_model)
	if not comando_actual in _comandos_visibles():
		var lista := _comandos_visibles()
		comando_actual = lista[0] if not lista.is_empty() else Comando.UTILIZAR
	update_hint()


func _tipo(item: InventoryItemData) -> String:
	if item.arma_fuego != "":
		return "De fuego"
	if item.dano > 0:
		return "Arma"
	if item.es_ropa():
		return "Armadura" if item.ropa == "armadura" else "Botas"
	if item.es_amuleto():
		return "Amuleto"
	if item.arrojar > 0:
		return "Para aventar"
	if item.curacion > 0:
		return "Curación"
	if item.estampita != "" or item.recarga_segundo_aire:
		return "Buff"
	if item.bolsa_tazo:
		return "Bolsa de tazo"
	return "Cosa"


func _dibujar_mochila() -> void:
	if not _mochila.visible:
		return
	var total: int = inventory.get_item_count()
	# Lo que esta en un bolsillo lleva una rayita dorada abajo
	for i in mini(total, MAX_CELDAS):
		var item: InventoryItemData = inventory.get_item(i)
		if item and inventory.bolsillos.values().has(item):
			var r := _rect_celda(i)
			_lienzo.draw_rect(Rect2(r.position.x + 6.0, r.end.y - 4.0, r.size.x - 12.0, 2.0), MenuEstilo.ORO)
	if current_state == InventoryState.COMBINING and combinar_desde >= 0:
		MenuEstilo.cursor(_lienzo, _rect_celda(combinar_desde), MenuEstilo.ORO_OSC)
	if total > 0 and current_state != InventoryState.INSPECTING:
		MenuEstilo.cursor(_lienzo, _rect_celda(current_item_index), MenuEstilo.CURSOR if not _en_comandos else MenuEstilo.ORO_OSC)


func clear_all_models() -> void:
	for pivot: Node3D in [item_pivot, equipo_pivot, _pivot_bolsillos]:
		if pivot:
			for hijo in pivot.get_children():
				hijo.queue_free()
	modelos.clear()
	current_model = null


# Los botones de comandos, la barra de pestañas y las teclas de abajo
func update_hint() -> void:
	if _barra == null:
		return
	var avisos := {}
	if Tazos.libres() > 0:
		avisos[TAZOS] = true
	var libreta := get_node_or_null("/root/Libreta")
	if libreta and libreta.hay_sin_leer():
		avisos[LIBRETA] = true
	if _subpestanas:
		_subpestanas.visible = visible and PARTES.has(pestana_actual()) and current_state != InventoryState.NAVIGATING
		_subpestanas.queue_redraw()
	_barra.poner(pestana_actual(), avisos, {TILICHES: true} if inventory.cangurera == null else {})
	_actualizar_comandos()
	if _lienzo:
		_lienzo.queue_redraw()
	var teclas: Array = []
	match current_state:
		InventoryState.NAVIGATING:
			teclas = [["Flechas", "Elegir"], ["Enter", "Comandos" if not _en_comandos else "Hacer"], ["Q E", "Pestaña"], ["Tab", "Salir"]]
		InventoryState.INSPECTING:
			teclas = [["Flechas", "Girar"], ["Esc", "Regresar"]]
		InventoryState.COMBINING:
			var primero: InventoryItemData = inventory.get_item(combinar_desde)
			teclas = [["Flechas", "%s con..." % (primero.item_name if primero else "")], ["Enter", "Combinar"], ["Esc", "Cancelar"]]
		InventoryState.EQUIPO:
			teclas = [["Flechas", "Elegir"], ["Enter", "Ponerse / Quitarse"], ["Q E", "Pestaña"], ["Tab", "Salir"]]
		InventoryState.MAPA:
			teclas = [["Flechas", "Mover"], ["RePág AvPág", "Zoom"], ["Q E", "Pestaña"], ["M", "Cerrar"]]
		InventoryState.LIBRETA:
			teclas = [["Flechas", "Elegir"], ["Izq Der", "Hoja"], ["J", "Diario"], ["Q E", "Pestaña"]]
		InventoryState.DIARIO:
			teclas = [["Flechas", "Elegir"], ["Enter", "Seguir esta"], ["J", "Bestiario"], ["Q E", "Pestaña"]]
		InventoryState.HABILIDADES:
			teclas = [["Arr Ab", "Elegir"], ["Der Enter", "Subir"], ["Izq", "Bajar"], ["H", "Álbum"], ["Q E", "Pestaña"]]
		InventoryState.ALBUM:
			teclas = [["Flechas", "Elegir"], ["RePág AvPág", "Serie"], ["H", "Habilidades"], ["Q E", "Pestaña"]]
		InventoryState.TILICHES:
			teclas = [["Flechas", "Elegir"], ["Q E", "Pestaña"], ["B", "Cerrar"]]
		_:
			teclas = [["Q E", "Pestaña"], ["Tab", "Salir"]]
	_barra.ayuda(teclas)


func _actualizar_comandos() -> void:
	var lista := _comandos_visibles()
	var item: InventoryItemData = inventory.get_item(current_item_index)
	for k in _comando_botones.size():
		var boton := _comando_botones[k]
		var texto := _comando_textos[k]
		boton.visible = k < lista.size()
		texto.visible = boton.visible
		if not boton.visible:
			continue
		var cual := lista[k]
		texto.text = COMANDOS[cual]
		if cual == Comando.UTILIZAR and item:
			texto.text = _nombre_utilizar(item)
		elif cual == Comando.BOLSILLO and item and inventory.bolsillos.values().has(item):
			texto.text = "Sacar"
		var elegido: bool = _en_comandos and cual == comando_actual and current_state == InventoryState.NAVIGATING
		MenuEstilo.color_fondo(boton, MenuEstilo.PESTANA_ACTIVA if elegido else MenuEstilo.PESTANA)
		MenuEstilo.color_borde(boton, MenuEstilo.ORO if elegido else MenuEstilo.ORO_OSC, 2 if elegido else 1)
		texto.add_theme_color_override("font_color", MenuEstilo.ORO if elegido else MenuEstilo.GRIS)
