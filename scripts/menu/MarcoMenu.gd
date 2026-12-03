extends Control

# El fondo del menu: noche con puntitos y el marco cafe con orilla dorada (MenuEstilo.PANEL). Va
# hasta atras en InventoryUI; las paginas se dibujan encima, dentro del marco.

var _puntos := PackedVector2Array()
var _manchas := PackedVector2Array()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var azar := RandomNumberGenerator.new()
	azar.seed = 3
	for i in 120:
		_puntos.append(Vector2(azar.randi_range(0, 639), azar.randi_range(0, 479)))
	var r := MenuEstilo.PANEL
	for i in 1800:
		_manchas.append(Vector2(azar.randi_range(int(r.position.x) + 6, int(r.end.x) - 6), azar.randi_range(int(r.position.y) + 6, int(r.end.y) - 6)))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color8(20, 18, 26))
	for p in _puntos:
		draw_rect(Rect2(p, Vector2.ONE), Color8(60, 56, 70))
	var r := MenuEstilo.PANEL
	draw_style_box(MenuEstilo.caja(Color8(38, 26, 20), MenuEstilo.ORO, 3, 10), r)
	for p in _manchas:
		draw_rect(Rect2(p, Vector2.ONE), Color8(30, 20, 15))
	draw_style_box(MenuEstilo.caja(Color(0, 0, 0, 0), MenuEstilo.ORO_OSC, 1, 7), r.grow(-6.0))
