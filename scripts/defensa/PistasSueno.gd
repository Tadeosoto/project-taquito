class_name PistasSueno
extends Pistas

# Las pistas de controles del sueno (la defensa del tinaco al empezar la partida nueva, JJ 2026-12-05;
# docs/diseno-progresion.md 3): una a la vez, arriba al centro, como las del Dia 1 (Pistas), con su propia tabla y
# su propio `cuando`. Las crea DefensaTinaco en modo `sueno`. Se guardan en Misiones.pistas_hechas con "sueno_",
# y al despertar Misiones.reiniciar() las borra (DefensaTinaco._despertar marca las del Dia 1 que ya enseño).

const SUENO := {
	"sueno_mover": ["WASD para moverte; el ratón mueve la cámara", "Stick izquierdo para moverte; el derecho, la cámara", ["move_forward", "move_backward", "move_left", "move_right"]],
	"sueno_pistola": ["Clic derecho apunta, clic dispara, R recarga", "LT apunta, RT dispara, cuadro recarga", ["attack"]],
	"sueno_machete": ["¡Ya se te acercó! 1 saca el machete", "¡Ya se te acercó! Y cambia al machete", []],
	"sueno_combo": ["Clic pega (tres seguidos, combo); clic derecho bloquea", "Cuadro pega (tres seguidos, combo); LB bloquea", ["attack"]],
	"sueno_rodar": ["Alt + dirección (o doble toque) para rodar y quitarte", "B para rodar y quitarte", ["rodar"]],
	"sueno_pistola_otra": ["Ya no hay nadie cerca: 2 regresa a la pistola", "Ya no hay nadie cerca: Y regresa a la pistola", []],
	"sueno_curarse": ["Q para curarte (aquí no se acaba)", "Cruceta arriba para curarte (aquí no se acaba)", ["curarse"]],
	"sueno_tinaco": ["¡Le están pegando al tinaco! Cuídalo (la barra de arriba)", "¡Le están pegando al tinaco! Cuídalo (la barra de arriba)", []],
}
const LEJOS_PISTOLA := 40.0      # m: un cricoso a esta distancia, la de disparar
const CERCA_MACHETE := 6.0       # m: ya se te acercó, la del machete
const LIBRE := 10.0              # m sin nadie, la de regresar a la pistola
const CURARSE_BAJO := 0.7        # fraccion de vida
const TINACO_DURA := 6.0         # s que se queda la del tinaco

var _vida_antes := -1.0
var _tinaco_desde := -1.0


func _init() -> void:
	tabla = SUENO


func _revisar() -> void:
	var jugador := get_tree().get_first_node_in_group("jugador") as Player
	if jugador == null:
		return
	var pistola = jugador.get("_pistola")
	var con_pistola: bool = pistola != null and pistola.activa
	if _actual == "sueno_machete" and not con_pistola:
		cumplir("sueno_machete")
	elif _actual == "sueno_pistola_otra" and con_pistola:
		cumplir("sueno_pistola_otra")
	elif _actual == "sueno_tinaco" and _tinaco_desde >= 0.0 \
			and Time.get_ticks_msec() / 1000.0 - _tinaco_desde > TINACO_DURA:
		cumplir("sueno_tinaco")


func cuando(id: String) -> bool:
	var jugador := get_tree().get_first_node_in_group("jugador") as Player
	if jugador == null:
		return false
	var hechas: Dictionary = Misiones.pistas_hechas
	var pistola = jugador.get("_pistola")
	var con_pistola: bool = pistola != null and pistola.activa
	var salud := get_node("/root/Salud")
	match id:
		"sueno_mover":
			return true
		"sueno_pistola":
			return con_pistola and _cricoso_a(jugador) < LEJOS_PISTOLA
		"sueno_machete":
			return con_pistola and _cricoso_a(jugador) < CERCA_MACHETE
		"sueno_combo":
			return not con_pistola and hechas.has("sueno_machete")
		"sueno_rodar":
			return _me_pegaron(salud)
		"sueno_pistola_otra":
			return not con_pistola and hechas.has("sueno_combo") and _cricoso_a(jugador) > LIBRE
		"sueno_curarse":
			return salud.vida < salud.vida_max * CURARSE_BAJO
		"sueno_tinaco":
			var tinaco := get_tree().get_first_node_in_group("tinaco_defensa")
			if tinaco and tinaco.vida < tinaco.VIDA:
				if _tinaco_desde < 0.0:
					_tinaco_desde = Time.get_ticks_msec() / 1000.0
				return true
	return false


# La primera vez que baja la vida, la de rodar (y se queda hasta que ruedes)
func _me_pegaron(salud: Node) -> bool:
	if _vida_antes < 0.0:
		_vida_antes = salud.vida
	return salud.vida < _vida_antes


func _cricoso_a(jugador: Node3D) -> float:
	var cerca := INF
	for z in get_tree().get_nodes_in_group("zombis"):
		if z is Zombie and z.estado != Zombie.Estado.MUERTO:
			cerca = minf(cerca, (z as Node3D).global_position.distance_to(jugador.global_position))
	return cerca
