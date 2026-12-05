extends CanvasLayer

# Radar redondo estilo GTA en la esquina superior derecha. El mapa es un PNG que
# dibuja tools/map_import/make_minimapa.py (calles, casas, parques, agua) y el
# shader minimapa.gdshader lo gira para que lo que ve la camara quede arriba.
# Encima van la flecha del jugador, la N del norte y un cuadrito por tienda
# (resources/map/puntos_mapa.json). Volando en dron se aleja para ver mas.
# Con datos_path vacio no lee el mapa real: otra escena le da el suyo con usar_mapa
# (la defensa del tinaco dibuja su barricada).

const DATOS := "res://resources/map/minimapa.json"
const RUTA_COLOR := Color(1.0, 0.82, 0.25)
const PUNTOS := "res://resources/map/puntos_mapa.json"
const COLORES := {
	"oxxo": Color(0.9, 0.15, 0.1),
	"abarrotes": Color(1.0, 0.85, 0.2),
	"licoreria": Color(0.25, 0.4, 0.95),
	"taqueria": Color(1.0, 0.5, 0.1),
	"puesto_tacos": Color(1.0, 0.5, 0.1),
	"farmacia": Color(0.2, 0.85, 0.75),
	"gasolinera": Color(0.2, 0.75, 0.25),
	"puesto": Color(1.0, 0.55, 0.75),
	"ferreteria": Color(0.75, 0.45, 0.2),
	"purificadora": Color(0.35, 0.6, 1.0),
}
const NEGRO := Color(0.05, 0.05, 0.05)
const OBJETIVO_COLOR := Color(1.0, 0.85, 0.1)
const ZOMBI_COLOR := Color(0.95, 0.15, 0.1)
const OBJETIVO_PARPADEA_MS := 350
const CERDO_COLOR := Color(1.0, 0.62, 0.72)
const CERDO_OSCURO := Color(0.88, 0.4, 0.52)
const CONO_COLOR := Color(1.0, 0.95, 0.6, 0.28)
const CONO_ALERTA := Color(1.0, 0.2, 0.15, 0.38)
const CONO_PASOS := 8

@export var mapa: Texture2D
@export var player_path: NodePath
@export var dron_path: NodePath
@export var tamano := 104.0          # diametro en pixeles (la pantalla es de 640x480)
@export var margen := 8.0
@export var radio_metros := 90.0     # cuanto se ve a pie, del centro a la orilla
@export var radio_dron := 220.0
@export var datos_path := DATOS
@export var puntos_path := PUNTOS
# Los zombis como puntos rojos siempre, no solo con Ojo de halcon
@export var zombis_siempre := false
# Centrado en un punto fijo del mundo (x, z) en vez del jugador: sigue girando con
# la camara y la flecha va donde esta el jugador
@export var centro_fijo := false
@export var centro_mundo := Vector2.ZERO

var _player: Node3D
var _frijol: Node3D
var _dron: Node3D
var _radar: ColorRect
var _marcas: Control
var _material: ShaderMaterial
var _origen := Vector2.ZERO
var _tam_metros := Vector2.ONE
var _puntos: Array = []              # [[Vector2 xz, Color], ...]
var _iconos: Array = []              # [{tipo, x, z}, ...] del minimapa.json de la colonia

# Lo que se calcula cada cuadro y usa _dibujar_marcas
var _pos := Vector2.ZERO
# La ruta a pie al objetivo (RutaMinimapa), solo en las colonias de Blender: banquetas_path lo pone MapaColonia
@export_file("*.json") var banquetas_path := ""
var _ruta: RutaMinimapa
var _ruta_revisada := -100000
var _jugador_pos := Vector2.ZERO
var _adelante := Vector2(0.0, -1.0)
var _derecha := Vector2(1.0, 0.0)
var _rumbo := Vector2(0.0, -1.0)
var _radio := 90.0


func _ready() -> void:
	_player = get_node(player_path) as Node3D
	_frijol = _player.get_node_or_null("Frijol") as Node3D
	_dron = get_node_or_null(dron_path) as Node3D

	if datos_path != "":
		var datos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(datos_path))
		_origen = Vector2(datos["x0"], datos["z0"])
		_tam_metros = Vector2(datos["ancho"], datos["alto"]) * float(datos["metros_por_pixel"])
		if datos.has("radio"):
			radio_metros = float(datos["radio"])
		if datos.has("radio_dron"):
			radio_dron = float(datos["radio_dron"])
		for icono: Variant in datos.get("iconos", []):
			if icono is Dictionary:
				_iconos.append(icono)
	if puntos_path != "":
		var puntos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(puntos_path))
		for punto in puntos["puntos"]:
			# Solo los negocios interactivos (con marcador); el punto no tiene color: es clandestino
			if COLORES.has(punto["tipo"]) and punto.get("interactivo", true):
				_puntos.append([Vector2(punto["x"], punto["z"]), COLORES[punto["tipo"]]])

	_material = ShaderMaterial.new()
	_material.shader = preload("res://shaders/minimapa.gdshader")
	_material.set_shader_parameter("mapa", mapa)
	_radar = ColorRect.new()
	_radar.material = _material
	_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_radar.size = Vector2(tamano, tamano)
	_radar.position = Vector2(-tamano - margen, margen)
	add_child(_radar)
	_marcas = Control.new()
	_marcas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marcas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marcas.draw.connect(_dibujar_marcas)
	_radar.add_child(_marcas)


# Un mapa que no es el real: `origen` es la esquina (x, z) de menor valor de la
# textura y `tam_metros` lo que mide
func usar_mapa(textura: Texture2D, origen: Vector2, tam_metros: Vector2) -> void:
	mapa = textura
	_origen = origen
	_tam_metros = tam_metros
	if _material:
		_material.set_shader_parameter("mapa", mapa)


func _process(_delta: float) -> void:
	var volando: bool = _dron != null and _dron.volando()
	var objetivo: Node3D = _dron if volando else _player
	_pos = Vector2(objetivo.global_position.x, objetivo.global_position.z)
	_jugador_pos = _pos
	if centro_fijo:
		_pos = centro_mundo

	var camara := get_viewport().get_camera_3d()
	if camara:
		var f := -camara.global_basis.z
		if Vector2(f.x, f.z).length() > 0.01:
			_adelante = Vector2(f.x, f.z).normalized()
			_derecha = Vector2(-_adelante.y, _adelante.x)
	_rumbo = _adelante
	if not volando and _frijol:
		var h := -_frijol.global_basis.z
		if Vector2(h.x, h.z).length() > 0.01:
			_rumbo = Vector2(h.x, h.z).normalized()
	_radio = radio_dron if volando else radio_metros

	_material.set_shader_parameter("centro", (_pos - _origen) / _tam_metros)
	_material.set_shader_parameter("adelante", _adelante)
	_material.set_shader_parameter("derecha", _derecha)
	_material.set_shader_parameter("radio_uv", Vector2(_radio, _radio) / _tam_metros)
	_marcas.queue_redraw()


# Punto del mundo (XZ) -> pixel dentro del radar
func _a_pantalla(xz: Vector2) -> Vector2:
	var d := (xz - _pos) / _radio * (tamano / 2.0)
	return Vector2(d.dot(_derecha), -d.dot(_adelante))


# A donde va la mision: parpadea, y si esta lejos se queda en la orilla apuntando hacia alla.
# Por su ruta: los scripts de tools/ pueden cargar esta clase
func _dibujar_objetivo(centro: Vector2, limite: float) -> void:
	var misiones := get_node_or_null("/root/Misiones")
	if misiones == null or not misiones.hay_objetivo:
		return
	var p := _a_pantalla(misiones.objetivo)
	var radio: float = misiones.objetivo_radio / _radio * (tamano / 2.0)
	if radio > 0.0 and p.length() - radio < limite:
		_marcas.draw_arc(centro + p, radio, 0.0, TAU, 24, OBJETIVO_COLOR, 1.5)
	if p.length() > limite:
		p = p.normalized() * limite
	if int(Time.get_ticks_msec() / OBJETIVO_PARPADEA_MS) % 2 == 0 and misiones.objetivo_letra != "":
		# Un dador (la guia del tutorial): su letra, como en _dibujar_dadores pero roja
		_marcas.draw_circle(centro + p, 5.5, NEGRO)
		_marcas.draw_circle(centro + p, 4.5, OBJETIVO_COLOR)
		_marcas.draw_string(ThemeDB.fallback_font, centro + p + Vector2(-3.5, 3.5), misiones.objetivo_letra,
			HORIZONTAL_ALIGNMENT_CENTER, 7.0, 9, Color.WHITE)
	elif int(Time.get_ticks_msec() / OBJETIVO_PARPADEA_MS) % 2 == 0:
		var rombo := PackedVector2Array([centro + p + Vector2(0.0, -5.0), centro + p + Vector2(5.0, 0.0), centro + p + Vector2(0.0, 5.0), centro + p + Vector2(-5.0, 0.0)])
		_marcas.draw_colored_polygon(rombo, OBJETIVO_COLOR)
		rombo.append(rombo[0])
		_marcas.draw_polyline(rombo, NEGRO, 1.0)


# La ruta por las banquetas hasta el objetivo: se pide una vez por segundo como mucho, y solo se recalcula si cambio
# el objetivo o te saliste de ella (RutaMinimapa.hay_que_rehacer)
func _dibujar_ruta(centro: Vector2, limite: float) -> void:
	var misiones := get_node_or_null("/root/Misiones")
	if banquetas_path == "" or misiones == null or not misiones.hay_objetivo or _player == null:
		return
	if _ruta == null:
		_ruta = RutaMinimapa.de_archivo(banquetas_path)
		if _ruta == null:
			banquetas_path = ""
			return
	var yo := Vector2(_player.global_position.x, _player.global_position.z)
	var ahora := Time.get_ticks_msec()
	if ahora - _ruta_revisada > 1000:
		_ruta_revisada = ahora
		if _ruta.hay_que_rehacer(yo, misiones.objetivo):
			_ruta.rehacer(yo, misiones.objetivo)
	if _ruta.ruta.size() < 2:
		return
	var linea := PackedVector2Array()
	for punto in _ruta.ruta:
		var p := _a_pantalla(punto)
		if p.length() > limite:
			p = p.normalized() * limite
		linea.append(centro + p)
	_marcas.draw_polyline(linea, NEGRO, 3.5)
	_marcas.draw_polyline(linea, RUTA_COLOR, 2.0)


# Los negocios "punto" de la mafia que ya conoces (Misiones.puntos_vistos): una P en un cuadro negro
func _dibujar_puntos_mafia(centro: Vector2, limite: float) -> void:
	var misiones := get_node_or_null("/root/Misiones")
	if misiones == null:
		return
	for punto: Array in misiones.puntos_vistos:
		var p := _a_pantalla(punto[0])
		if p.length() < limite:
			_marcas.draw_rect(Rect2(centro + p - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), Color.WHITE)
			_marcas.draw_rect(Rect2(centro + p - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), NEGRO)
			_marcas.draw_string(ThemeDB.fallback_font, centro + p + Vector2(-3.5, 3.5), "P",
				HORIZONTAL_ALIGNMENT_CENTER, 7.0, 9, Color.WHITE)


# Los dadores importantes con trabajo (Misiones.dadores): su inicial, solo si cae adentro
func _dibujar_dadores(centro: Vector2, limite: float) -> void:
	var misiones := get_node_or_null("/root/Misiones")
	if misiones == null:
		return
	for dador: Array in misiones.dadores:
		var p := _a_pantalla(dador[0])
		if p.length() < limite:
			_marcas.draw_circle(centro + p, 5.5, NEGRO)
			_marcas.draw_circle(centro + p, 4.5, Color.WHITE)
			_marcas.draw_string(ThemeDB.fallback_font, centro + p + Vector2(-3.5, 3.5), dador[1],
				HORIZONTAL_ALIGNMENT_CENTER, 7.0, 9, NEGRO)


# Ojo de halcon (Tazos.gd): los zombis vivos como puntos rojos. Por ruta, como Misiones
func _dibujar_zombis(centro: Vector2, limite: float) -> void:
	var tazos := get_node_or_null("/root/Tazos")
	if not zombis_siempre and (tazos == null or not tazos.tiene("ojo_halcon")):
		return
	# Pintado una vez (como el cerdito): dos circulos por zombi eran 2 llamadas cada uno, y en la
	# defensa (zombis_siempre) con una horda de 30 pesaban
	if _punto_zombi == null:
		_punto_zombi = _pintar_punto(2.5, 1.6, ZOMBI_COLOR)
	for zombi: Node3D in get_tree().get_nodes_in_group("zombis"):
		if zombi.get("estado") == 3 or zombi.is_in_group("cuicos"):   # Zombie.Estado.MUERTO
			continue
		var p := _a_pantalla(Vector2(zombi.global_position.x, zombi.global_position.z))
		if p.length() < limite:
			_marcas.draw_texture_rect(_punto_zombi, Rect2(centro + p - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), false)


# Lo que se marca solo (grupo "marca_minimapa", con `marca_color`): la flecha a la arena de un
# tu bolsa del desmayo (GuardiaBolsa). Lejos, se queda en la orilla
func _dibujar_grupo(centro: Vector2, limite: float) -> void:
	for nodo in get_tree().get_nodes_in_group("marca_minimapa"):
		if not (nodo is Node3D) or not nodo.is_visible_in_tree():
			continue
		var p := _a_pantalla(Vector2(nodo.global_position.x, nodo.global_position.z))
		if p.length() > limite:
			p = p.normalized() * limite
		var color: Color = nodo.get("marca_color") if nodo.get("marca_color") != null else OBJETIVO_COLOR
		_marcas.draw_circle(centro + p, 4.0, NEGRO)
		_marcas.draw_circle(centro + p, 2.8, color)


# Los cuicos de dia (Cuicos.gd, M7b): un cerdito rosa en un circulo y su cono de vista, siempre
func _dibujar_cuicos(centro: Vector2, limite: float) -> void:
	if _cerdo == null:
		_cerdo = _pintar_cerdo()
	for cuico: Node3D in get_tree().get_nodes_in_group("cuicos"):
		if not cuico.visible or not cuico.vivo():
			continue
		var xz := Vector2(cuico.global_position.x, cuico.global_position.z)
		var p := _a_pantalla(xz)
		if p.length() > limite + 6.0:
			continue
		var f: Vector3 = cuico.frente()
		var frente := Vector2(f.x, f.z).normalized()
		var cono := PackedVector2Array([centro + p])
		for paso in CONO_PASOS + 1:
			var a := deg_to_rad(lerpf(-Cuicos.VISTA_ANGULO, Cuicos.VISTA_ANGULO, float(paso) / CONO_PASOS))
			var q := _a_pantalla(xz + frente.rotated(a) * Cuicos.VISTA)
			cono.append(centro + (q.normalized() * limite if q.length() > limite else q))
		var activo: bool = cuico.activo()
		_marcas.draw_colored_polygon(cono, CONO_ALERTA if activo else CONO_COLOR)
		if p.length() > limite:
			continue
		_marcas.draw_texture_rect(_cerdo, Rect2(centro + p - CERDO_CENTRO, CERDO_TAMANO), false)


# El cerdito del cuico, pintado una vez en una textura: dibujado con 2 poligonos y 7 circulos por
# cuico costaba ~0.3 ms por cuico por cuadro (en la laptop de JJ) y 9 llamadas de dibujo
const CERDO_TAMANO := Vector2(12.0, 14.0)    # px del minimapa
const CERDO_CENTRO := Vector2(6.0, 8.0)      # donde cae la cara dentro de la textura
const CERDO_FINO := 4                        # pixeles de la textura por pixel del minimapa
static var _cerdo: ImageTexture
static var _punto_zombi: ImageTexture


# Un punto con orilla negra, como draw_circle(borde, NEGRO) y draw_circle(radio, color)
static func _pintar_punto(borde: float, radio: float, color: Color) -> ImageTexture:
	var lado := int(ceil(borde * 2.0)) * CERDO_FINO
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	for y in lado:
		for x in lado:
			var q := (Vector2(x, y) + Vector2(0.5, 0.5)) / CERDO_FINO - Vector2(borde, borde)
			var c := Color(0, 0, 0, 0)
			if q.length() <= borde:
				c = NEGRO
			if q.length() <= radio:
				c = color
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func _pintar_cerdo() -> ImageTexture:
	var w := int(CERDO_TAMANO.x) * CERDO_FINO
	var h := int(CERDO_TAMANO.y) * CERDO_FINO
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var orejas := []
	for lado in [-1.0, 1.0]:
		orejas.append(PackedVector2Array([Vector2(lado * 4.5, -1.5), Vector2(lado * 4.0, -6.0), Vector2(lado * 1.2, -4.0)]))
	for y in h:
		for x in w:
			# El punto en px del minimapa, con la cara en el origen (como lo dibujaba _dibujar_cuicos)
			var q := (Vector2(x, y) + Vector2(0.5, 0.5)) / CERDO_FINO - CERDO_CENTRO
			var color := Color(0, 0, 0, 0)
			for oreja in orejas:
				if Geometry2D.is_point_in_polygon(q, oreja):
					color = CERDO_OSCURO
			if q.length() <= 4.8:
				color = NEGRO
			if q.length() <= 4.0:
				color = CERDO_COLOR
			if q.distance_to(Vector2(0.0, 1.2)) <= 1.9:
				color = CERDO_OSCURO
			for ojo in [Vector2(-0.7, 1.2), Vector2(0.7, 1.2)]:
				if q.distance_to(ojo) <= 0.45:
					color = NEGRO
			for ojo in [Vector2(-1.6, -1.2), Vector2(1.6, -1.2)]:
				if q.distance_to(ojo) <= 0.5:
					color = NEGRO
			img.set_pixel(x, y, color)
	return ImageTexture.create_from_image(img)


# Iconos del minimapa de la colonia: entradas de tunel (T), subidas a azotea (A), salidas a
# otra escena (S, o la inicial de la boca de la favela en "letra") y el tinaco de la plaza (gota azul).
func _dibujar_iconos(centro: Vector2, limite: float) -> void:
	for icono: Dictionary in _iconos:
		var p := _a_pantalla(Vector2(float(icono.get("x", 0.0)), float(icono.get("z", 0.0))))
		if p.length() >= limite:
			continue
		var q := centro + p
		match String(icono.get("tipo", "")):
			"tunel":
				_marcas.draw_rect(Rect2(q - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), NEGRO)
				_marcas.draw_rect(Rect2(q - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color(0.85, 0.55, 0.2))
				_marcas.draw_string(ThemeDB.fallback_font, q + Vector2(-2.5, 3.0), "T",
					HORIZONTAL_ALIGNMENT_CENTER, 7.0, 8, NEGRO)
			"azotea":
				_marcas.draw_rect(Rect2(q - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), NEGRO)
				_marcas.draw_rect(Rect2(q - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color(0.88, 0.88, 0.85))
				_marcas.draw_string(ThemeDB.fallback_font, q + Vector2(-2.5, 3.0), "A",
					HORIZONTAL_ALIGNMENT_CENTER, 7.0, 8, NEGRO)
			"salida":
				_marcas.draw_circle(q, 5.5, NEGRO)
				_marcas.draw_circle(q, 4.3, OBJETIVO_COLOR)
				_marcas.draw_string(ThemeDB.fallback_font, q + Vector2(-2.5, 3.0), String(icono.get("letra", "S")),
					HORIZONTAL_ALIGNMENT_CENTER, 6.0, 8, NEGRO)
			"tinaco":
				_marcas.draw_circle(q, 6.0, NEGRO)
				_marcas.draw_circle(q, 4.8, Color(0.28, 0.55, 0.9))
				_marcas.draw_circle(q + Vector2(0.0, 0.5), 2.0, Color(0.75, 0.88, 1.0))
			"bodega":
				_marcas.draw_rect(Rect2(q - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), NEGRO)
				_marcas.draw_rect(Rect2(q - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color(0.35, 0.55, 0.85))
				_marcas.draw_string(ThemeDB.fallback_font, q + Vector2(-2.5, 3.0), "B",
					HORIZONTAL_ALIGNMENT_CENTER, 7.0, 8, Color.WHITE)


func _dibujar_marcas() -> void:
	var centro := Vector2(tamano, tamano) / 2.0
	var limite := tamano / 2.0 - 6.0
	_dibujar_iconos(centro, limite)
	for punto in _puntos:
		var p := _a_pantalla(punto[0])
		if p.length() < limite:
			_marcas.draw_rect(Rect2(centro + p - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), NEGRO)
			_marcas.draw_rect(Rect2(centro + p - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), punto[1])

	_dibujar_puntos_mafia(centro, limite)
	_dibujar_dadores(centro, limite)
	_dibujar_ruta(centro, limite)
	_dibujar_objetivo(centro, limite)
	_dibujar_zombis(centro, limite)
	_dibujar_grupo(centro, limite)
	_dibujar_cuicos(centro, limite)
	# Flecha del jugador (al centro, salvo con centro_fijo)
	var donde := centro
	if centro_fijo:
		var p := _a_pantalla(_jugador_pos)
		donde = centro + (p.normalized() * limite if p.length() > limite else p)
	var dir := Vector2(_rumbo.dot(_derecha), -_rumbo.dot(_adelante)).normalized()
	var lado := Vector2(-dir.y, dir.x)
	var flecha := [dir * 6.0, lado * 4.5 - dir * 4.5, -dir * 2.0, -lado * 4.5 - dir * 4.5]
	var borde := PackedVector2Array()
	var cuerpo := PackedVector2Array()
	for v in flecha:
		borde.append(donde + v * 1.35)
		cuerpo.append(donde + v)
	_marcas.draw_colored_polygon(borde, NEGRO)
	_marcas.draw_colored_polygon(cuerpo, Color.WHITE)

	# Norte en la orilla
	var norte := Vector2(Vector2(0.0, -1.0).dot(_derecha), -Vector2(0.0, -1.0).dot(_adelante)) * (tamano / 2.0 - 3.0)
	_marcas.draw_circle(centro + norte, 5.5, NEGRO)
	_marcas.draw_string(ThemeDB.fallback_font, centro + norte + Vector2(-3.5, 4.0), "N",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
