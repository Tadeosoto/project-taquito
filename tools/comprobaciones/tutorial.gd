extends Comprobacion

# El tutorial del Dia 1 (JJ, 2026-12-04): en una partida nueva despiertas en tu casa de Santa Mugre y,
# sin mision activa, la flecha y el minimapa te llevan a la que da la primera mision (las tortillas)


func correr(r: Node) -> void:
	var guardado = r.autoload("Guardado")
	var misiones = r.autoload("Misiones")
	guardado.nueva()
	misiones.reiniciar()
	var cargo: bool = await r.ir_a("res://scenes/mapa.tscn", 120)
	r.ok(cargo, "carga Santa Mugre")
	if not cargo:
		return
	await r.segundos(3.0)
	var mundo := r.get_tree().current_scene.find_child("MisionesMundo", true, false) as MisionesMundo
	r.ok(mundo != null, "hay MisionesMundo en Santa Mugre")
	if mundo == null:
		return
	r.ok(misiones.activa == null, "empiezas sin mision activa")
	# Las casas con reja tienen su caja de choque hasta la banqueta (no se atraviesan la reja ni las bardas)
	r.ok(r.get_tree().current_scene.find_children("*_psm_reja", "StaticBody3D", true, false).size() > 0, "las casas con reja tienen su caja de choque")
	var tortillas: Dictionary = {}
	for v: Dictionary in mundo.vecinos:
		if (v["mision"] as MisionData).id == "tortillas":
			tortillas = v
	r.ok(not tortillas.is_empty(), "la vecina de las tortillas esta en Santa Mugre")
	if tortillas.is_empty():
		return
	var lugar: Vector3 = tortillas["lugar"]
	r.ok(misiones.hay_objetivo and misiones.objetivo.distance_to(Vector2(lugar.x, lugar.z)) < 0.5,
			"sin mision, el objetivo es la vecina de las tortillas")
	r.ok(mundo._en_casa_propia(), "despiertas adentro de tu casa")
	r.ok(not mundo._flecha.visible, "en la casa no se ve la flecha de la calle")
	r.ok(mundo._texto.text.contains("Tortillas"), "el texto de abajo dice a quien buscar")
	# Las misiones de afuera no estorban el tutorial: entrada_dia ya no existe y los garrafones esperan la reja
	r.ok(misiones.todas.all(func(m: MisionData) -> bool: return m.id != "entrada_dia"), "entrada_dia ya no se ofrece")
	for v: Dictionary in mundo.vecinos:
		if (v["mision"] as MisionData).id == "garrafones":
			r.ok(not (v["signo"] as Label3D).visible, "con la reja cerrada, los garrafones no tienen \"!\"")
			mundo._hablar(mundo.vecinos.find(v))
			r.ok(not misiones.aceptada(v["mision"]), "con la reja cerrada, los garrafones no se dan")
	# Aceptada, la flecha ya es la de la mision (la tienda), no la vecina
	misiones.aceptar(tortillas["mision"])
	await r.frames(2)
	r.ok(misiones.activa == tortillas["mision"] and mundo._guia.is_empty(), "al aceptarla la guia se quita")
	# Cumplida, la guia pasa a la siguiente del tutorial (los chiles) y nada de la de antes se queda marcado
	var inv = r.autoload("Inventory")
	for objeto: InventoryItemData in (tortillas["mision"] as MisionData).pasos[1].objetos:
		inv.add_item(objeto)
	await r.segundos(0.5)
	var entrego: bool = misiones.entregar()
	await r.frames(2)
	r.ok(entrego and misiones.activa == null, "se entregan las tortillas")
	r.ok(not mundo._guia.is_empty() and (mundo._guia["mision"] as MisionData).id == "chiles", "acabando las tortillas, la guia va a los chiles")
