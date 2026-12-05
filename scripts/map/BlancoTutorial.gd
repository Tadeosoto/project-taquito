class_name BlancoTutorial
extends StaticBody3D

# Un blanco de practica del tutorial del Dia 1 (docs/diseno-progresion.md 7), lo pone MisionesMundo:
#  - "lata": el tiro al blanco. La tumba un tiro (Pistola llama tiro_recibido) y se cae.
#  - "costal": la practica del machete. Esta en el grupo "zombis" para que el golpe del jugador lo encuentre
#    (Player._atacar le llama recibir_golpe); `estado` 3 (como un Zombie MUERTO) para que el minimapa y el
#    ambiente no lo cuenten como zombi. Se mece con cada golpe y no se acaba.
# Cada golpe o tiro llama `al_golpe`.

const LATA_ALTO := 0.16
const LATA_RADIO := 0.05
const COSTAL_ALTO := 1.1
const COSTAL_RADIO := 0.28
const MECE := 0.35          # rad que se mece el costal al golpe
const MECE_VUELVE := 0.5    # s

var tipo := "lata"
var al_golpe := Callable()
var estado := 3             # para el grupo "zombis": nunca cuenta como zombi vivo
var radio_golpe := COSTAL_RADIO
var tumbada := false

var _modelo: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var forma := CollisionShape3D.new()
	var cil := CylinderShape3D.new()
	var malla := CylinderMesh.new()
	var material := StandardMaterial3D.new()
	if tipo == "costal":
		add_to_group("zombis")
		cil.radius = COSTAL_RADIO
		cil.height = COSTAL_ALTO
		malla.top_radius = COSTAL_RADIO * 0.8
		malla.bottom_radius = COSTAL_RADIO
		malla.height = COSTAL_ALTO
		material.albedo_color = Color(0.62, 0.5, 0.32)
	else:
		cil.radius = LATA_RADIO * 1.6    # un poco mas grande que la lata: que se pueda atinar
		cil.height = LATA_ALTO * 1.4
		malla.top_radius = LATA_RADIO
		malla.bottom_radius = LATA_RADIO
		malla.height = LATA_ALTO
		material.albedo_color = Color(0.8, 0.12, 0.1)
		material.metallic = 0.6
	malla.radial_segments = 10
	malla.material = material
	var alto := COSTAL_ALTO if tipo == "costal" else LATA_ALTO
	forma.shape = cil
	forma.position.y = alto / 2.0
	add_child(forma)
	_modelo = Node3D.new()
	add_child(_modelo)
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.position.y = alto / 2.0
	_modelo.add_child(mi)


# Un tiro de la resortera (o de cualquier arma): la lata se cae
func tiro_recibido() -> void:
	if tumbada:
		return
	if tipo == "lata":
		tumbada = true
		collision_layer = 0
		var haz := get_node_or_null("Haz")
		if haz:
			haz.queue_free()
		var tween := create_tween()
		tween.tween_property(_modelo, "rotation:x", PI / 2.0, 0.2)
		tween.parallel().tween_property(_modelo, "position", Vector3(0.0, -LATA_RADIO, 0.3), 0.2)
		Sonidos.tocar(self, "casquillo", -2.0, 0.8)
	_golpe()


# El golpe del jugador (Player._atacar, como a un zombi): 1 = le pego
func recibir_golpe(_dano: int, desde: Vector3, _fuerza: float = 0.0, _congela: int = 0, _melee: bool = true,
		_cabeza: bool = false, _fuente: String = "", _revienta: bool = false) -> int:
	if tipo != "costal":
		return 0
	var hacia := global_position - desde
	hacia.y = 0.0
	var eje := Vector3.UP.cross(hacia.normalized()) if hacia.length() > 0.01 else Vector3.RIGHT
	var tween := create_tween()
	tween.tween_property(_modelo, "basis", Basis(eje, MECE), 0.06)
	tween.tween_property(_modelo, "basis", Basis(), MECE_VUELVE).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_golpe()
	return 1


func _golpe() -> void:
	if al_golpe.is_valid():
		al_golpe.call()
