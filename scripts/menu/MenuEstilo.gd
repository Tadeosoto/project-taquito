class_name MenuEstilo
extends RefCounted

# Los colores y piezas del menu cafe con dorado (InventoryUI y sus paginas; la maqueta esta en
# docs/ux/equipo/). Todo en la pantalla de 640x480.

const FUENTE := preload("res://fonts/PixelifySans.ttf")
const ORO := Color8(222, 172, 70)
const ORO_OSC := Color8(140, 100, 35)
const CREMA := Color8(240, 228, 200)
const GRIS := Color8(150, 140, 125)
const VERDE := Color8(170, 220, 140)
const ROJO := Color8(220, 90, 70)
const APAGADO := Color8(102, 97, 84)
const CAJA := Color8(24, 18, 16)            # fondo de las cajas
const CASILLA := Color8(58, 40, 30)         # un lugar con algo
const CASILLA_VACIA := Color8(30, 22, 20)
const ORILLA_CASILLA := Color8(96, 70, 44)
const PESTANA := Color8(34, 26, 24)
const PESTANA_ACTIVA := Color8(70, 45, 28)
const CURSOR := Color8(255, 236, 120)
const PANEL := Rect2(16.0, 40.0, 608.0, 426.0)   # el marco de adentro: aqui caben las paginas


static func caja(fondo: Color, borde: Color, ancho := 1, radio := 6) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.border_color = borde
	estilo.set_border_width_all(ancho)
	estilo.set_corner_radius_all(radio)
	estilo.anti_aliasing = false
	return estilo


static func panel(padre: Control, rect: Rect2, fondo: Color, borde: Color, ancho := 1, radio := 6) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", caja(fondo, borde, ancho, radio))
	padre.add_child(p)
	return p


static func label(padre: Control, texto: String, tam: int, color: Color, pos := Vector2.ZERO, ancho := 0.0) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = pos
	l.add_theme_font_override("font", FUENTE)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ancho > 0.0:
		l.size.x = ancho
		l.clip_text = true
	padre.add_child(l)
	return l


static func color_borde(p: Panel, color: Color, ancho := -1) -> void:
	var estilo := p.get_theme_stylebox("panel") as StyleBoxFlat
	estilo.border_color = color
	if ancho >= 0:
		estilo.set_border_width_all(ancho)


static func color_fondo(p: Panel, color: Color) -> void:
	(p.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = color


# Las esquinas amarillas del cursor alrededor de un rect (dentro de un _draw)
static func cursor(lienzo: CanvasItem, r: Rect2, color := CURSOR) -> void:
	var l := 8.0
	var a := r.grow(4.0)
	for esquina in [[a.position, Vector2(1, 1)], [Vector2(a.end.x, a.position.y), Vector2(-1, 1)],
			[Vector2(a.position.x, a.end.y), Vector2(1, -1)], [a.end, Vector2(-1, -1)]]:
		var p: Vector2 = esquina[0]
		var s: Vector2 = esquina[1]
		lienzo.draw_rect(Rect2(p.x - (3.0 if s.x < 0 else 0.0), p.y - (3.0 if s.y < 0 else 0.0), l * s.x if s.x > 0 else -l, 3.0).abs(), color)
		lienzo.draw_rect(Rect2(p.x - (3.0 if s.x < 0 else 0.0), p.y - (3.0 if s.y < 0 else 0.0), 3.0, l if s.y > 0 else -l).abs(), color)


# Una estrellita de 5 picos (la fuente no trae ★)
static func estrella(lienzo: CanvasItem, centro: Vector2, r: float, color: Color) -> void:
	var puntos := PackedVector2Array()
	for k in 10:
		var a := -PI / 2.0 + k * PI / 5.0
		var rr := r if k % 2 == 0 else r * 0.45
		puntos.append(centro + Vector2(cos(a), sin(a)) * rr)
	lienzo.draw_colored_polygon(puntos, color)
