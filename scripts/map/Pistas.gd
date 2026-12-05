class_name Pistas
extends CanvasLayer

# Las pistas de controles del Dia 1 (docs/diseno-progresion.md 6): un renglon arriba al centro ("WASD para
# moverte"), uno a la vez, que se quita en cuanto haces la accion y ya no vuelve (Misiones.pistas_hechas, se guarda
# con la partida). Cada pista sale cuando se cumple su `cuando` (en orden de PISTAS: las del paso de la mision, como
# sacar la resortera, van antes que mapa y mochila, que esperaban a que las hicieras y tapaban la del 2). Lo crea MisionesMundo.
# Texto de teclado y de mando: cambia con lo ultimo que tocaste (como el letrero de los NPC)

# id -> [teclado, mando, acciones que la quitan]
const PISTAS := {
	"mover": ["WASD para moverte", "Stick izquierdo para moverte", ["move_forward", "move_backward", "move_left", "move_right"]],
	"correr": ["Shift para correr", "Stick izquierdo a fondo (o L3) para correr", ["sprint"]],
	"saltar": ["Espacio para saltar (y para hablar)", "X para saltar (y para hablar)", ["jump"]],
	"resortera": ["2 para sacar la resortera; clic derecho para apuntar", "Y para sacar la resortera; LT para apuntar", ["cambiar_arma"]],
	"atacar": ["Clic para pegar (tres seguidos, combo)", "Cuadro para pegar", ["attack"]],
	"tiliches": ["B: tus tiliches", "Cruceta izquierda: tus tiliches", ["inventory_tiliches"]],
	"curarse": ["Q para comer algo y curarte", "Cruceta arriba para comer y curarte", ["curarse"]],
	"mapa": ["M para ver el mapa: la letra que parpadea es a donde vas", "Select para ver el mapa", ["inventory_map"]],
	"mochila": ["Tab para abrir la mochila", "Start para abrir la mochila", ["inventory_toggle"]],
	"diario": ["J: tus misiones (ahí escoges cuál seguir)", "Cruceta derecha: tus misiones", ["inventory_journal"]],
}

# La tabla que se usa (las del sueno, PistasSueno, traen la suya); en orden: sale la primera que aplica
var tabla: Dictionary = PISTAS
var _label: Label
var _actual := ""
var _teclado := true


func _ready() -> void:
	layer = 9
	_teclado = Input.get_connected_joypads().is_empty()
	_label = Label.new()
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.offset_top = 40.0
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 5)
	_label.visible = false
	add_child(_label)


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		_teclado = true
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.35):
		_teclado = false
	if _actual == "" or not event.is_pressed():
		return
	for accion: String in tabla[_actual][2]:
		if InputMap.has_action(accion) and event.is_action(accion):
			cumplir(_actual)
			return


# Ya la hiciste: no vuelve
func cumplir(id: String) -> void:
	Misiones.pistas_hechas[id] = true
	if _actual == id:
		_actual = ""
		_label.visible = false


func _process(_delta: float) -> void:
	_revisar()
	# Cada cuadro la primera que aplica: la del paso de la mision le gana a la que estuviera saliendo
	_actual = ""
	for id: String in tabla:
		if not Misiones.pistas_hechas.has(id) and cuando(id):
			_actual = id
			break
	_label.visible = _actual != "" and not get_tree().paused
	if _label.visible:
		_label.text = tabla[_actual][0 if _teclado else 1]


# Lo que se cumple sin una accion (cada cuadro, antes de escoger): la resortera ya en la mano cuenta (el 2 del
# teclado lo lee Player aparte: la accion cambiar_arma es del mando)
func _revisar() -> void:
	if _actual == "resortera":
		var jugador := get_tree().get_first_node_in_group("jugador")
		var pistola = jugador.get("_pistola") if jugador else null
		if pistola and pistola.activa:
			cumplir("resortera")


# Cuando sale cada una (solo en el tutorial de Santa Mugre, salvo las de arma)
func cuando(id: String) -> bool:
	var jugador := get_tree().get_first_node_in_group("jugador") as Player
	if jugador == null:
		return false
	var hechas: Dictionary = Misiones.pistas_hechas
	var tutorial := Misiones.tutorial_aqui()
	var adentro: bool = get_parent() != null and get_parent().has_method("_en_casa_propia") and get_parent()._en_casa_propia()
	match id:
		"mover":
			return tutorial
		"correr":
			return tutorial and hechas.has("mover") and not adentro
		"saltar":
			return tutorial and hechas.has("correr")
		"mapa":
			return tutorial and hechas.has("saltar") and Misiones.activa != null
		"mochila":
			return tutorial and hechas.has("saltar") and not get_node("/root/Inventory").items.is_empty()
		"curarse":
			var salud := get_node("/root/Salud")
			return get_node("/root/Inventory").mejor_curacion(1) >= 0 and salud.vida < salud.vida_max
		"resortera":
			return get_node("/root/Inventory").items.any(func(i: InventoryItemData) -> bool: return i.arma_fuego == "resortera")
		"atacar":
			return get_node("/root/Inventory").arma() != null and Misiones.paso() != null and Misiones.paso().lugar.begins_with("costales:")
		"diario":
			return Misiones.aceptadas.size() >= 2
		"tiliches":
			return Misiones.paso() != null and Misiones.paso().lugar.begins_with("chatarra:") and Misiones.visitados > 0
	return false
