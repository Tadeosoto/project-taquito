extends Control

# La barra de pestañas de arriba (Q/E o LB/RB cambian) y la linea de teclas de abajo del menu.
# InventoryUI la pone encima de todo y le dice cual esta activa (poner) y que teclas mostrar (ayuda).

const Y := 8.0
const ALTO := 26.0
const TAM := 12

var nombres: Array = []
var _activa := 0
var _avisos := {}          # indice -> true: lleva "!" (puntos sin gastar, notas nuevas)
var _apagadas := {}        # indice -> true: no se puede (Tiliches sin cangurera)
var _teclas: Array = []    # [[tecla, que hace], ...]
var control := false       # con control: LB/RB en vez de Q/E


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func poner(activa: int, avisos := {}, apagadas := {}) -> void:
	_activa = activa
	_avisos = avisos
	_apagadas = apagadas
	queue_redraw()


func ayuda(teclas: Array) -> void:
	_teclas = teclas
	queue_redraw()


func _draw() -> void:
	var f := MenuEstilo.FUENTE
	var anchos: Array[float] = []
	var total := 0.0
	for i in nombres.size():
		var t := _texto(i)
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM).x + 18.0
		anchos.append(w)
		total += w + 4.0
	var x := (size.x - total + 4.0) / 2.0
	draw_string(f, Vector2(x - 26.0, Y + 18.0), "LB" if control else "Q", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MenuEstilo.GRIS)
	for i in nombres.size():
		var activa := i == _activa
		var r := Rect2(x, Y, anchos[i], ALTO)
		draw_style_box(MenuEstilo.caja(MenuEstilo.PESTANA_ACTIVA if activa else MenuEstilo.PESTANA,
			MenuEstilo.ORO if activa else MenuEstilo.ORO_OSC, 2 if activa else 1, 6), r)
		var color := MenuEstilo.ORO if activa else (MenuEstilo.APAGADO if _apagadas.has(i) else MenuEstilo.GRIS)
		if _avisos.has(i) and not activa:
			color = MenuEstilo.CREMA
		draw_string(f, Vector2(x + 9.0, Y + 18.0), _texto(i), HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, color)
		x += anchos[i] + 4.0
	draw_string(f, Vector2(x + 8.0, Y + 18.0), "RB" if control else "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MenuEstilo.GRIS)
	# Teclas de abajo
	var tx := 40.0
	var ty := size.y - 38.0
	for par in _teclas:
		var tecla: String = par[0]
		var que: String = par[1]
		var bw := f.get_string_size(tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 10.0
		draw_style_box(MenuEstilo.caja(MenuEstilo.PESTANA_ACTIVA, MenuEstilo.ORO_OSC, 1, 4), Rect2(tx, ty, bw, 15.0))
		draw_string(f, Vector2(tx + 5.0, ty + 12.0), tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MenuEstilo.CREMA)
		draw_string(f, Vector2(tx + bw + 5.0, ty + 12.0), que, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, MenuEstilo.GRIS)
		tx += bw + f.get_string_size(que, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 20.0


func _texto(i: int) -> String:
	var t: String = nombres[i]
	if i == _activa:
		t = t.to_upper()
	if _avisos.has(i):
		t += " !"
	return t
