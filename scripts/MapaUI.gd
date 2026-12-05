extends Control

# El mapa de papel, la pestaña Mapa del menu (InventoryUI.gd; M directo). Cafe como el resto del
# menu (maqueta en docs/ux/equipo/): el minimapa entero pasado a tonos de papel por SHADER_CAFE, con
# las bardas de las fortalezas (resources/map/fortalezas.json) en tintas de mapa viejo sobre un halo
# crema, sus rejas, y quien da trabajo, la mision y tu flecha encima. A la derecha las fortalezas
# (la tuya marcada), donde estas, la hora y la leyenda. PageUp/PageDown o la rueda acercan, las
# flechas mueven.
#
# PEDAZOS: el mapa por pedazos de ZonasMapa/PiezasMapa (los que no tienes, papel oscuro rasgado
# con un signo, y la lista de pedazos a la derecha). Apagado mientras no se decide como se
# consiguen; el codigo se queda.
const PEDAZOS := false

const TEXTURA := preload("res://textures/map/minimapa.png")
const FORTALEZAS := "res://resources/map/fortalezas.json"
const AMARILLO := Color(1.0, 0.85, 0.1)
const PAPEL_FALTA := Color(0.1, 0.09, 0.08)
const ORILLA := Color(0.0, 0.0, 0.0)
const FALTA_TEXTO := Color(0.4, 0.38, 0.33)
const CAJA_MAPA := Rect2(32.0, 58.0, 368.0, 376.0)
const MARCO := Rect2(38.0, 64.0, 356.0, 364.0)
const LISTA := Rect2(410.0, 58.0, 200.0, 242.0)
const LEYENDA := Rect2(410.0, 306.0, 200.0, 128.0)
const ZOOM_MIN := 1.0
const ZOOM_MAX := 4.0
const ZOOM_PASO := 1.25
const MOVER := 320.0        # pixeles de pantalla por segundo
const LISTA_X := 422.0
const LISTA_Y := 102.0
const LISTA_PASO := 21.0
# Bardas: tinta sobre halo crema, para que se lean igual en las casas oscuras que en las calles
const HALO := Color8(246, 228, 186)
const TINTAS := {"santa_mugre": Color8(196, 132, 24),     # ocre dorado: la casa
	"la_gotera": Color8(44, 80, 132),                       # azul tinta
	"gela": Color8(156, 40, 30),                            # rojo oxido: GelA
	"industrias_gela": Color8(156, 40, 30),
	"arroyo": Color8(30, 104, 100)}                         # verde petroleo, como el agua
const ROJO := Color8(196, 52, 40)
const ANCHO_NOMBRE := 70.0  # px: un nombre mas ancho va en dos renglones
# Cada color del minimapa a su cafe (el mas cercano): terreno, pasto, arboles, casas, calles,
# banquetas, avenidas, orillas, agua. Con cuatro muestras por pixel, para que al alejar no tiemble
const TONOS := [
	[Color8(48, 60, 48), Color8(156, 118, 76)], [Color8(60, 96, 48), Color8(118, 122, 58)],
	[Color8(36, 72, 36), Color8(92, 98, 46)], [Color8(96, 96, 108), Color8(88, 54, 34)],
	[Color8(192, 192, 180), Color8(246, 228, 186)], [Color8(216, 216, 204), Color8(252, 238, 204)],
	[Color8(144, 144, 132), Color8(204, 172, 124)], [Color8(240, 204, 132), Color8(255, 210, 112)],
	[Color8(12, 12, 12), Color8(40, 26, 18)], [Color8(48, 96, 156), Color8(52, 96, 112)],
	[Color8(120, 108, 108), Color8(132, 94, 66)]]
const SHADER_CAFE := """shader_type canvas_item;
uniform vec3 desde[11];
uniform vec3 hacia[11];
vec3 cafe(vec3 c) {
	int mejor = 0;
	float d = 99.0;
	for (int i = 0; i < 11; i++) {
		vec3 e = c - desde[i];
		float k = dot(e, e);
		if (k < d) { d = k; mejor = i; }
	}
	return hacia[mejor];
}
void fragment() {
	vec2 paso = fwidth(UV) * 0.25;
	vec3 suma = cafe(texture(TEXTURE, UV + vec2(-paso.x, -paso.y)).rgb)
		+ cafe(texture(TEXTURE, UV + vec2(paso.x, -paso.y)).rgb)
		+ cafe(texture(TEXTURE, UV + vec2(-paso.x, paso.y)).rgb)
		+ cafe(texture(TEXTURE, UV + vec2(paso.x, paso.y)).rgb);
	COLOR = vec4(suma * 0.25, 1.0);
}
"""

var zoom := 1.0
var _centro := ZonasMapa.LADO_MAPA / 2.0
var _rasgados: Array[PackedVector2Array] = []
var _uvs: Array[PackedVector2Array] = []
var _fuente: Font
var _fortalezas: Array[Dictionary] = []   # clave, nombre, puntos (mapa), cerrada, rejas (mapa), mundo (x, z)
var _ventana: Control                     # recorta el mapa a su marco
var _papel: TextureRect
var _trazos: Control                      # bardas, nombres y marcas, recortados por _ventana


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fuente = MenuEstilo.FUENTE
	for i in ZonasMapa.cuantas():
		var poligono := ZonasMapa.rasgado(i)
		var uv := PackedVector2Array()
		for p in poligono:
			uv.append(p / ZonasMapa.LADO_MAPA)
		_rasgados.append(poligono)
		_uvs.append(uv)
	_leer_fortalezas()
	_ventana = Control.new()
	_ventana.position = MARCO.position
	_ventana.size = MARCO.size
	_ventana.clip_contents = true
	_ventana.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ventana)
	_papel = TextureRect.new()
	_papel.texture = TEXTURA
	_papel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_papel.stretch_mode = TextureRect.STRETCH_SCALE
	_papel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = SHADER_CAFE
	var desde := PackedVector3Array()
	var hacia := PackedVector3Array()
	for t: Array in TONOS:
		desde.append(Vector3(t[0].r, t[0].g, t[0].b))
		hacia.append(Vector3(t[1].r, t[1].g, t[1].b))
	material.set_shader_parameter("desde", desde)
	material.set_shader_parameter("hacia", hacia)
	_papel.material = material
	_papel.visible = not PEDAZOS
	_ventana.add_child(_papel)
	_trazos = Control.new()
	_trazos.position = -MARCO.position
	_trazos.size = size if size != Vector2.ZERO else Vector2(640.0, 480.0)
	_trazos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trazos.draw.connect(_dibujar_mapa)
	_ventana.add_child(_trazos)


func _leer_fortalezas() -> void:
	if not FileAccess.file_exists(FORTALEZAS):
		return
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(FORTALEZAS))
	if not datos is Dictionary:
		return
	for clave: String in datos:
		if clave.begins_with("_"):
			continue
		var f: Dictionary = datos[clave]
		var puntos := PackedVector2Array()
		var mundo := PackedVector2Array()
		for p: Array in f.get("poligono", []):
			puntos.append(ZonasMapa.a_mapa(p[0], p[1]))
			mundo.append(Vector2(p[0], p[1]))
		var rejas := PackedVector2Array()
		for r: Dictionary in f.get("rejas", []):
			rejas.append(ZonasMapa.a_mapa(r["centro"][0], r["centro"][1]))
		_fortalezas.append({"clave": clave, "nombre": f.get("nombre", clave), "puntos": puntos,
			"cerrada": f.get("cerrada", true), "rejas": rejas, "mundo": mundo})


# Al abrir: el mapa entero
func mostrar() -> void:
	zoom = ZOOM_MIN
	_centro = ZonasMapa.LADO_MAPA / 2.0
	visible = true
	_redibujar()


func acercar(pasos: int) -> void:
	zoom = clampf(zoom * pow(ZOOM_PASO, pasos), ZOOM_MIN, ZOOM_MAX)
	_limitar()
	_redibujar()


func _process(delta: float) -> void:
	if not visible:
		return
	var mover := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if mover != Vector2.ZERO:
		_centro += mover * MOVER * delta / _escala()
		_limitar()
	_redibujar()


func _redibujar() -> void:
	_papel.position = _en_pantalla(Vector2.ZERO) - MARCO.position
	_papel.size = ZonasMapa.LADO_MAPA * _escala()
	_trazos.queue_redraw()
	queue_redraw()


func _limitar() -> void:
	var medio := MARCO.size / 2.0 / _escala()
	_centro.x = clampf(_centro.x, minf(medio.x, ZonasMapa.LADO_MAPA.x / 2.0), maxf(ZonasMapa.LADO_MAPA.x - medio.x, ZonasMapa.LADO_MAPA.x / 2.0))
	_centro.y = clampf(_centro.y, minf(medio.y, ZonasMapa.LADO_MAPA.y / 2.0), maxf(ZonasMapa.LADO_MAPA.y - medio.y, ZonasMapa.LADO_MAPA.y / 2.0))


func _escala() -> float:
	return minf(MARCO.size.x / ZonasMapa.LADO_MAPA.x, MARCO.size.y / ZonasMapa.LADO_MAPA.y) * zoom


func _en_pantalla(punto: Vector2) -> Vector2:
	return MARCO.get_center() + (punto - _centro) * _escala()


# Las cajas y la columna de la derecha (abajo de la ventana del mapa)
func _draw() -> void:
	_caja(CAJA_MAPA, Color8(30, 22, 18), MenuEstilo.ORO_OSC, 1)
	_caja(LISTA, MenuEstilo.CAJA, MenuEstilo.ORO, 2)
	_caja(LEYENDA, MenuEstilo.CAJA, MenuEstilo.ORO_OSC, 1)
	if PEDAZOS:
		_columna_pedazos(_zona_del_jugador())
	else:
		_columna()
	_leyenda()


func _caja(r: Rect2, fondo: Color, borde: Color, ancho: int) -> void:
	var estilo := MenuEstilo.caja(fondo, borde, ancho, 6)
	draw_style_box(estilo, r)


# Todo lo que va sobre el mapa, en coordenadas de esta pagina (_trazos esta corrido a la ventana)
func _dibujar_mapa() -> void:
	if PEDAZOS:
		_dibujar_pedazos()
	else:
		_bardas()
	_puntos_en_mapa()
	_dadores_en_mapa()
	_objetivo_en_mapa()
	_jugador_en_mapa()
	if not PEDAZOS:
		_texto_en(_trazos, "Zoom: rueda o RePág/AvPág", MARCO.position + Vector2(6.0, MARCO.size.y - 6.0), 10, MenuEstilo.CREMA, HORIZONTAL_ALIGNMENT_LEFT, 200.0, Color.BLACK, 2)


# --- Fortalezas ---

func _bardas() -> void:
	var limites := Rect2(MARCO.position + Vector2(3.0, 3.0), MARCO.size - Vector2(6.0, 6.0))
	for f in _fortalezas:
		var puntos := PackedVector2Array()
		for p in f["puntos"]:
			puntos.append(_en_pantalla(p))
		if f["cerrada"] and puntos.size() > 0:
			puntos.append(puntos[0])
		var tinta: Color = TINTAS.get(f["clave"], MenuEstilo.CREMA)
		var grueso := clampf(zoom, 1.0, 2.0)
		_trazos.draw_polyline(puntos, HALO, 5.0 * grueso, true)
		_trazos.draw_polyline(puntos, tinta, 3.0 * grueso, true)
		for r in f["rejas"]:
			var c := _en_pantalla(r)
			_trazos.draw_rect(Rect2(c - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color.BLACK)
			_trazos.draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), MenuEstilo.CREMA)
	for f in _fortalezas:
		_nombre_fortaleza(f, limites)


# Arriba de su barda; si no cabe, adentro pegado a la de arriba. El arroyo a un lado (es angosto) e
# Industrias GelA a la izquierda (arriba choca con Los Reservorios). Nunca se sale del mapa
func _nombre_fortaleza(f: Dictionary, limites: Rect2) -> void:
	var renglones := _renglones(f["nombre"], 10)
	var alto := 11.0 * renglones.size()
	var ancho := 0.0
	for r in renglones:
		ancho = maxf(ancho, _fuente.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x)
	var caja := Rect2()
	var suma := Vector2.ZERO
	var puntos: PackedVector2Array = f["puntos"]
	for i in puntos.size():
		var p := _en_pantalla(puntos[i])
		caja = Rect2(p, Vector2.ZERO) if i == 0 else caja.expand(p)
		suma += p
	var medio := suma / maxf(puntos.size(), 1.0)
	var cx: float
	var arriba: float
	match f["clave"]:
		"arroyo":
			cx = medio.x + 34.0 * clampf(zoom, 1.0, 2.0)
			arriba = medio.y - alto / 2.0
		"industrias_gela":
			cx = caja.position.x - ancho / 2.0 - 5.0
			arriba = caja.get_center().y - alto / 2.0
		_:
			cx = caja.get_center().x
			arriba = caja.position.y - alto - 4.0
			if arriba < limites.position.y:
				arriba = caja.position.y + 5.0
	cx = clampf(cx, limites.position.x + ancho / 2.0, limites.end.x - ancho / 2.0)
	arriba = clampf(arriba, limites.position.y, limites.end.y - alto)
	var tinta: Color = TINTAS.get(f["clave"], MenuEstilo.CREMA)
	for i in renglones.size():
		_texto_en(_trazos, renglones[i], Vector2(cx, arriba + 9.0 + i * 11.0), 10, tinta, HORIZONTAL_ALIGNMENT_CENTER, 160.0, HALO, 3)


# Un nombre largo en dos renglones, cortado donde quedan mas parejos
func _renglones(texto: String, tamano: int) -> PackedStringArray:
	var ancho := func(t: String) -> float: return _fuente.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tamano).x
	var palabras := texto.split(" ")
	if ancho.call(texto) <= ANCHO_NOMBRE or palabras.size() < 2:
		return PackedStringArray([texto])
	var mejor := 1
	var diferencia := INF
	for i in range(1, palabras.size()):
		var d := absf(ancho.call(" ".join(palabras.slice(0, i))) - ancho.call(" ".join(palabras.slice(i))))
		if d < diferencia:
			diferencia = d
			mejor = i
	return PackedStringArray([" ".join(palabras.slice(0, mejor)), " ".join(palabras.slice(mejor))])


# La fortaleza donde esta el jugador, o -1
func _fortaleza_del_jugador() -> int:
	var jugador := _jugador()
	if jugador == null:
		return -1
	var donde := Vector2(jugador.global_position.x, jugador.global_position.z)
	for i in _fortalezas.size():
		if Geometry2D.is_point_in_polygon(donde, _fortalezas[i]["mundo"]):
			return i
	return -1


# --- Marcas ---

# Los negocios "punto" de la mafia que ya conoces (Misiones.puntos_vistos): una P en un cuadro
func _puntos_en_mapa() -> void:
	for punto: Array in Misiones.puntos_vistos:
		var p := _en_pantalla(ZonasMapa.a_mapa(punto[0].x, punto[0].y))
		_trazos.draw_rect(Rect2(p - Vector2(7.0, 7.0), Vector2(14.0, 14.0)), Color.BLACK)
		_trazos.draw_rect(Rect2(p - Vector2(5.5, 5.5), Vector2(11.0, 11.0)), MenuEstilo.CREMA)
		_texto_en(_trazos, "P", p + Vector2(0.0, 4.0), 11, Color.BLACK, HORIZONTAL_ALIGNMENT_CENTER, 20.0)


# Los dadores importantes con trabajo (Misiones.dadores): su inicial en un circulo dorado
func _dadores_en_mapa() -> void:
	for dador: Array in Misiones.dadores:
		var p := _en_pantalla(ZonasMapa.a_mapa(dador[0].x, dador[0].y))
		_trazos.draw_circle(p, 8.0, Color.BLACK)
		_trazos.draw_circle(p, 6.5, MenuEstilo.ORO)
		_texto_en(_trazos, dador[1], p + Vector2(0.0, 4.0), 11, Color.BLACK, HORIZONTAL_ALIGNMENT_CENTER, 20.0)


# A donde va la mision: un rombo rojo (y su radio), aunque ese pedazo todavia no se tenga
func _objetivo_en_mapa() -> void:
	if not Misiones.hay_objetivo:
		return
	var p := _en_pantalla(ZonasMapa.a_mapa(Misiones.objetivo.x, Misiones.objetivo.y))
	if Misiones.objetivo_letra != "":
		# Un dador (la guia del tutorial): su letra en rojo, encima de la dorada de _dadores_en_mapa
		_trazos.draw_circle(p, 9.0, Color.BLACK)
		_trazos.draw_circle(p, 7.5, ROJO)
		_texto_en(_trazos, Misiones.objetivo_letra, p + Vector2(0.0, 4.0), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 20.0)
		return
	if Misiones.objetivo_radio > 0.0:
		_trazos.draw_arc(p, Misiones.objetivo_radio * _escala(), 0.0, TAU, 32, ROJO, 1.5)
	var rombo := PackedVector2Array([p + Vector2(0.0, -7.0), p + Vector2(7.0, 0.0), p + Vector2(0.0, 7.0), p + Vector2(-7.0, 0.0)])
	_trazos.draw_colored_polygon(rombo, ROJO)
	rombo.append(rombo[0])
	_trazos.draw_polyline(rombo, Color.BLACK, 1.5)


func _jugador() -> Player:
	return get_tree().get_first_node_in_group("jugador") as Player


func _zona_del_jugador() -> int:
	var jugador := _jugador()
	if jugador == null:
		return -1
	return ZonasMapa.zona_en(jugador.global_position.x, jugador.global_position.z)


# Una flecha hacia donde mira, solo si estas adentro del mapa
func _jugador_en_mapa() -> void:
	var jugador := _jugador()
	if jugador == null or _zona_del_jugador() < 0:
		return
	var p := _en_pantalla(ZonasMapa.a_mapa(jugador.global_position.x, jugador.global_position.z))
	if not MARCO.has_point(p):
		return
	var frente := -jugador.frijol.global_basis.z
	var d := Vector2(frente.x, frente.z).normalized()
	var lado := d.orthogonal()
	var flecha := PackedVector2Array([p + d * 9.0, p - d * 6.0 + lado * 6.0, p - d * 6.0 - lado * 6.0])
	_trazos.draw_colored_polygon(flecha, AMARILLO)
	flecha.append(flecha[0])
	_trazos.draw_polyline(flecha, Color.BLACK, 1.5)


# --- La columna de la derecha ---

func _columna() -> void:
	var x := LISTA_X
	_texto("Fortalezas", Vector2(x, LISTA.position.y + 20.0), 14, MenuEstilo.ORO, HORIZONTAL_ALIGNMENT_LEFT, 180.0)
	var aqui := _fortaleza_del_jugador()
	for i in _fortalezas.size():
		var y := LISTA.position.y + 30.0 + i * LISTA_PASO
		if i == aqui:
			draw_style_box(MenuEstilo.caja(Color8(70, 45, 28), Color(0, 0, 0, 0), 0, 4), Rect2(LISTA.position.x + 6.0, y - 2.0, LISTA.size.x - 12.0, 18.0))
			draw_colored_polygon(PackedVector2Array([Vector2(LISTA.end.x - 12.0, y + 3.0), Vector2(LISTA.end.x - 12.0, y + 13.0),
				Vector2(LISTA.end.x - 18.0, y + 8.0)]), MenuEstilo.ORO)
		draw_rect(Rect2(x - 1.0, y + 2.0, 10.0, 10.0), HALO)
		draw_rect(Rect2(x + 1.0, y + 4.0, 6.0, 6.0), TINTAS.get(_fortalezas[i]["clave"], MenuEstilo.CREMA), false, 2.0)
		_texto(_fortalezas[i]["nombre"], Vector2(x + 16.0, y + 12.0), 12, MenuEstilo.CREMA, HORIZONTAL_ALIGNMENT_LEFT, 160.0)
	var y := LISTA.position.y + 32.0 + maxi(_fortalezas.size(), 5) * LISTA_PASO + 6.0
	_texto("Estás en", Vector2(x, y), 11, MenuEstilo.GRIS, HORIZONTAL_ALIGNMENT_LEFT, 180.0)
	var zona := _zona_del_jugador()
	var donde := "Afuera del mapa"
	if aqui >= 0:
		donde = _fortalezas[aqui]["nombre"]
	elif zona >= 0:
		donde = ZonasMapa.etiqueta(zona)
	_texto(donde, Vector2(x, y + 15.0), 13, MenuEstilo.ORO, HORIZONTAL_ALIGNMENT_LEFT, 182.0)
	var ciclo := get_tree().get_first_node_in_group("ciclo") as Ciclo
	if ciclo:
		_texto("Hora", Vector2(x, y + 35.0), 11, MenuEstilo.GRIS, HORIZONTAL_ALIGNMENT_LEFT, 180.0)
		var noches := get_node_or_null("/root/Noches")
		var texto := Ciclo.texto_hora(ciclo.hora())
		if noches and noches.noche > 0:
			texto += "  ·  Noche %d" % noches.noche
		_texto(texto, Vector2(x, y + 50.0), 13, MenuEstilo.CREMA, HORIZONTAL_ALIGNMENT_LEFT, 182.0)
	if aqui < 0 and zona >= 0:
		_texto("Afuera hay Serenol.", Vector2(x, LISTA.end.y - 8.0), 11, ROJO, HORIZONTAL_ALIGNMENT_LEFT, 182.0)


func _leyenda() -> void:
	var x := LEYENDA.position.x + 12.0
	_texto("Leyenda", Vector2(x, LEYENDA.position.y + 18.0), 13, MenuEstilo.ORO, HORIZONTAL_ALIGNMENT_LEFT, 180.0)
	var cosas := [["Tú", "flecha"], ["Misión activa", "rombo"], ["Te da trabajo", "circulo"], ["Barda", "barda"], ["Reja", "reja"]]
	if PEDAZOS:
		cosas.append(["Te falta ese pedazo", "pedazo"])
	for k in cosas.size():
		var y := LEYENDA.position.y + 28.0 + k * 17.0
		var c := Vector2(x + 6.0, y + 6.0)
		match cosas[k][1]:
			"flecha":
				var f := PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 5), c + Vector2(-5, 5)])
				draw_colored_polygon(f, AMARILLO)
				f.append(f[0])
				draw_polyline(f, Color.BLACK, 1.0)
			"rombo":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)]), ROJO)
			"circulo":
				draw_circle(c, 5.0, Color.BLACK)
				draw_circle(c, 4.0, MenuEstilo.ORO)
			"barda":
				draw_line(c - Vector2(7, 0), c + Vector2(7, 0), HALO, 5.0)
				draw_line(c - Vector2(7, 0), c + Vector2(7, 0), TINTAS["santa_mugre"], 3.0)
			"reja":
				draw_rect(Rect2(c - Vector2(3, 3), Vector2(6, 6)), Color.BLACK)
				draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), MenuEstilo.CREMA)
			"pedazo":
				draw_rect(Rect2(c - Vector2(5, 5), Vector2(10, 10)), PAPEL_FALTA)
		_texto(cosas[k][0], Vector2(x + 20.0, y + 10.0), 12, MenuEstilo.CREMA, HORIZONTAL_ALIGNMENT_LEFT, 160.0)


func _texto(texto: String, donde: Vector2, tamano: int, color: Color, alinear: HorizontalAlignment, ancho := 240.0) -> void:
	_texto_en(self, texto, donde, tamano, color, alinear, ancho, Color(0, 0, 0, 0), 0)


func _texto_en(lienzo: CanvasItem, texto: String, donde: Vector2, tamano: int, color: Color, alinear: HorizontalAlignment,
		ancho := 240.0, orilla := Color.BLACK, grueso := 4) -> void:
	var origen := donde
	if alinear == HORIZONTAL_ALIGNMENT_CENTER:
		origen.x -= ancho / 2.0
	if grueso > 0:
		lienzo.draw_string_outline(_fuente, origen, texto, alinear, ancho, tamano, grueso, orilla)
	lienzo.draw_string(_fuente, origen, texto, alinear, ancho, tamano, color)


# --- El mapa por pedazos (PEDAZOS) ---

func _dibujar_pedazos() -> void:
	var aqui := _zona_del_jugador()
	var transformacion := Transform2D(0.0, Vector2.ONE * _escala(), 0.0, MARCO.get_center() - _centro * _escala())
	_trazos.draw_set_transform_matrix(transformacion)
	for i in _rasgados.size():
		if PiezasMapa.tiene(i):
			_trazos.draw_colored_polygon(_rasgados[i], Color.WHITE, _uvs[i], TEXTURA)
		else:
			_trazos.draw_colored_polygon(_rasgados[i], PAPEL_FALTA)
	var grueso := 1.5 / _escala()
	for i in _rasgados.size():
		var cerrado := _rasgados[i].duplicate()
		cerrado.append(_rasgados[i][0])
		_trazos.draw_polyline(cerrado, ORILLA, grueso * 2.0)
	if aqui >= 0:
		var cerrado := _rasgados[aqui].duplicate()
		cerrado.append(_rasgados[aqui][0])
		_trazos.draw_polyline(cerrado, AMARILLO, grueso)
	_trazos.draw_set_transform_matrix(Transform2D.IDENTITY)
	for i in _rasgados.size():
		_nombre_en_mapa(i)


func _nombre_en_mapa(zona: int) -> void:
	var donde := _en_pantalla(ZonasMapa.centro(zona))
	if not PiezasMapa.tiene(zona):
		_texto_en(_trazos, "?", donde + Vector2(0.0, 9.0), 26, FALTA_TEXTO, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var nombre := ZonasMapa.nombre(zona)
	if nombre == "":
		return
	var renglones := _renglones(nombre, 11)
	for i in renglones.size():
		_texto_en(_trazos, renglones[i], donde + Vector2(0.0, (i - (renglones.size() - 1) / 2.0) * 13.0), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)


func _columna_pedazos(aqui: int) -> void:
	_texto("Pedazos del mapa", Vector2(LISTA_X, LISTA.position.y + 20.0), 14, MenuEstilo.ORO, HORIZONTAL_ALIGNMENT_LEFT, 180.0)
	_texto("%d de %d" % [PiezasMapa.cuantas(), ZonasMapa.cuantas()], Vector2(LISTA_X, LISTA.position.y + 36.0), 11, MenuEstilo.GRIS, HORIZONTAL_ALIGNMENT_LEFT, 180.0)
	for i in ZonasMapa.cuantas():
		var tiene := PiezasMapa.tiene(i)
		var y := LISTA.position.y + 44.0 + i * LISTA_PASO
		draw_rect(Rect2(LISTA_X, y + 3.0, 8.0, 8.0), MenuEstilo.ORO if tiene else MenuEstilo.ORO_OSC, tiene)
		var color := MenuEstilo.CREMA if tiene else FALTA_TEXTO
		if i == aqui and tiene:
			color = MenuEstilo.ORO
		_texto(ZonasMapa.etiqueta(i) if tiene else "? ? ?", Vector2(LISTA_X + 16.0, y + 12.0), 12, color, HORIZONTAL_ALIGNMENT_LEFT, 170.0)
