class_name PeloZombi
extends MeshInstance3D
# El pelo largo ralo de las zombis (ZombiSerenol, JJ 2026-11-17): mechones delgados de una a tres
# hebras que cuelgan del casco con manchones pelones, como si hubiera tenido el pelo largo.
# En la GPU (JJ, 2026-12-02): antes cada hebra era una cadena verlet en GDScript redibujada en un
# ImmediateMesh por zombi, ~1.3 ms por mujer a 30 Hz mas ~23 ms al aparecer, y una horda de 30
# bajaba de ~90 a ~21 FPS. Ahora hay VARIANTES mallas fijas (armadas una vez) con solo las raices,
# pegadas al hueso Head (BoneAttachment3D); shaders/pelo_zombi.gdshader baja cada hebra recta en
# el mundo, la abre alrededor de la cabeza como cortina, la mece y pone cada tira de frente a la
# camara. No gasta CPU por cuadro y aguanta cualquier pose. Sin cabeza (tiro a la cabeza) el hueso se encoge y
# el pelo con el. Mas lejos de VE_HASTA no se dibuja.

const PUNTOS := 9
const MECHONES := 40           # puntos del casco de donde salen (cada uno con 1 a 3 hebras)
const LARGO := Vector2(0.3, 0.75)   # m
const ANCHO := Vector2(0.003, 0.008) # m
const VARIANTES := 4           # las zombis se reparten estas mallas
const VE_HASTA := 45.0
const COLOR := Color(0.05, 0.045, 0.045)
const SHADER := preload("res://shaders/pelo_zombi.gdshader")

# Lo que comparten todas (la misma malla del monstruo_02): el casco en el espacio del esqueleto, y
# el centro y radio de la cabeza en el del hueso Head
static var _casco: PackedVector3Array
static var _centro_local := Vector3.ZERO
static var _radio := 0.1       # en unidades del hueso Head
static var _alto_cabeza := 0.1
static var _material: ShaderMaterial
static var _variantes: Array[ArrayMesh] = []


func armar(sk: Skeleton3D) -> void:
	var cabeza := sk.find_bone("Head")
	if cabeza < 0:
		queue_free()
		return
	if _casco.is_empty():
		_medir_casco(sk, cabeza)
	if _variantes.size() < VARIANTES:
		_variantes.append(_armar_malla(sk, cabeza))
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_material.set_shader_parameter("color", COLOR)
		_material.set_shader_parameter("centro_cabeza", _centro_local)
		_material.set_shader_parameter("radio_cabeza", _radio)
	mesh = _variantes.pick_random()
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_range_end = VE_HASTA
	# El shader la dobla fuera de su caja: una caja holgada para que no se recorte
	var r := _alto_cabeza * 8.0
	custom_aabb = AABB(_centro_local - Vector3(r, r * 1.5, r), Vector3(r * 2.0, r * 2.5, r * 2.0))
	var pegado := BoneAttachment3D.new()
	pegado.name = "PeloCabeza"
	pegado.bone_name = "Head"
	sk.add_child(pegado)
	if get_parent():
		get_parent().remove_child(self)
	pegado.add_child(self)
	transform = Transform3D.IDENTITY


# El casco: los vertices de arriba de la cabeza, menos la frente y la cara (mira a +Z)
static func _medir_casco(sk: Skeleton3D, cabeza: int) -> void:
	var piel := sk.get_parent().find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var rep := ZombiSerenol.reposo(piel, sk)
	var cab_rest := sk.get_bone_global_rest(cabeza)
	var alto := -INF
	for r in rep:
		alto = maxf(alto, r.y)
	var hh := alto - cab_rest.origin.y
	var suma := Vector3.ZERO
	var n := 0
	var casco := PackedVector3Array()
	for r in rep:
		var d := r - cab_rest.origin
		if d.y > 0.0 and absf(d.x) < hh and absf(d.z) < hh:
			suma += r
			n += 1
		if d.y > hh * 0.45 and not (d.z > hh * 0.2 and d.y < hh * 0.85):
			casco.append(r)
	var centro := suma / maxf(n, 1)
	var rmax := 0.0
	for r in casco:
		rmax = maxf(rmax, r.distance_to(centro))
	_casco = casco
	var inversa := cab_rest.affine_inverse()
	_centro_local = inversa * centro
	_radio = rmax * 0.95 / cab_rest.basis.get_scale().x
	_alto_cabeza = hh / cab_rest.basis.get_scale().x


# Metros del mundo por unidad del esqueleto, y "abajo" en el espacio del esqueleto, sumando las
# escalas y giros de sus padres hasta el modelo (el modelo trae la estatura de esta zombi)
func _escala_esqueleto(sk: Skeleton3D) -> Basis:
	var b := Basis.IDENTITY
	var n: Node = sk
	while n is Node3D:
		b = (n as Node3D).transform.basis * b
		if n == get_parent():
			break
		n = n.get_parent()
	return b


# Una variante: mechones al azar como malla fija (solo las raices y los largos)
func _armar_malla(sk: Skeleton3D, cabeza: int) -> ArrayMesh:
	var cab_rest := sk.get_bone_global_rest(cabeza)
	var inversa := cab_rest.affine_inverse()
	var hacia_mundo := _escala_esqueleto(sk)
	var metro := 1.0 / maxf(hacia_mundo.get_scale().x, 0.000001)   # unidades del esqueleto por metro
	var centro := cab_rest * _centro_local
	var escala_hueso := cab_rest.basis.get_scale().x
	var alto_sk := _alto_cabeza * escala_hueso
	# Mechones ralos: puntos entre vertices vecinos del casco, menos en los manchones pelones (cada
	# variante los tiene en otro lado)
	var giro := Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
	var anclas: Array[Vector3] = []
	var largos := PackedFloat32Array()
	var anchos := PackedFloat32Array()
	var intentos := 0
	var puestos := 0
	while puestos < MECHONES and intentos < 3000:
		intentos += 1
		var a := _casco[randi() % _casco.size()]
		var b := _casco[randi() % _casco.size()]
		if a.distance_to(b) > alto_sk * 0.35:
			continue
		var p := a.lerp(b, randf())
		var d := (p - centro).normalized()
		if sin(d.x * 5.0 + giro.x) * sin(d.z * 4.0 + giro.y) + sin(d.y * 7.0 + giro.z) < -0.2:
			continue
		puestos += 1
		var largo := randf_range(LARGO.x, LARGO.y)
		for h in randi_range(1, 3):
			var lado := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * alto_sk * 0.04
			anclas.append(p + lado)
			largos.append(largo * randf_range(0.75, 1.1) * metro)
			anchos.append(randf_range(ANCHO.x, ANCHO.y) * metro)
	# A la malla, en el espacio del hueso Head: cada punto de la hebra son dos vertices en su raiz
	# (uno a cada lado); el shader los baja `s` y los abre
	var verts := PackedVector3Array()
	var custom0 := PackedFloat32Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	for i in anclas.size():
		var raiz := inversa * anclas[i]
		var tramo := largos[i] / (PUNTOS - 1) / escala_hueso
		var tono := 0.6 + 0.8 * float(i % 5) / 4.0
		var base := verts.size()
		for k in PUNTOS:
			var medio := anchos[i] * (1.0 - float(k) / PUNTOS * 0.8) / escala_hueso
			for signo in [-1.0, 1.0]:
				verts.append(raiz)
				custom0.append_array([tramo * k, float(k) / (PUNTOS - 1), medio * signo, tramo])
				colores.append(Color(tono, tono, tono))
		for k in PUNTOS - 1:
			var a := base + k * 2
			indices.append_array([a, a + 1, a + 3, a, a + 3, a + 2])
	var arreglos := []
	arreglos.resize(Mesh.ARRAY_MAX)
	arreglos[Mesh.ARRAY_VERTEX] = verts
	arreglos[Mesh.ARRAY_COLOR] = colores
	arreglos[Mesh.ARRAY_CUSTOM0] = custom0
	arreglos[Mesh.ARRAY_INDEX] = indices
	var formato := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arreglos, [], {}, formato)
	return malla
