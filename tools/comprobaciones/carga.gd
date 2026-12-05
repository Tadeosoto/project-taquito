extends Comprobacion

# Cargar cosas de mision (JJ, 2026-12-05): con algo en brazos no hay armas ni comer; el Espacio o el clic lo sueltan a
# tus pies con su haz y su punto en el minimapa; tirado no se entrega; sigue donde lo dejaste al cambiar de escena (y en
# brazos si lo traias); si no lo levantas a tiempo la mision vuelve a empezar


func correr(r: Node) -> void:
	var misiones = r.autoload("Misiones")
	r.autoload("Guardado").nueva()
	misiones.reiniciar()
	misiones.sin_tutorial = true
	var mundo := await _mundo(r)
	if mundo == null:
		return
	var pelota: MisionData = misiones.por_id("pelota")
	misiones.aceptar(pelota)
	await r.frames(3)
	r.ok(mundo._perro != null, "aparece la pelota")
	if mundo._perro == null:
		return
	mundo._perro.interact()
	await r.frames(3)
	var jugador := r.nodo("jugador") as Player
	r.ok(jugador.trae_carga() and jugador.figura.get("cargando"), "levantas la pelota: en brazos")
	r.ok(jugador.find_child("Haz", true, false) == null, "en brazos no lleva el haz")
	# Manos ocupadas: no se come
	var salud = r.autoload("Salud")
	r.autoload("Inventory").add_item(load("res://resources/productos/tacos.tres"))
	salud.vida = 40
	jugador._curarse()
	await r.frames(3)
	r.ok(salud.vida == 40, "con carga no te curas")
	# Soltarla
	jugador.pidio_soltar_carga.emit()
	await r.frames(3)
	r.ok(not jugador.trae_carga() and is_instance_valid(mundo._caja_suelo), "Espacio la suelta a tus pies")
	r.ok(mundo._caja_suelo.is_in_group("marca_minimapa") and not misiones.carga_suelta.is_empty(), "tirada sale en el minimapa y se recuerda")
	var donde: Vector3 = mundo._caja_suelo.global_position
	var indice := -1
	for i in mundo.vecinos.size():
		if mundo.vecinos[i]["mision"] == pelota:
			indice = i
	var linea: String = mundo._hablar(indice)
	r.ok(misiones.aceptada(pelota) and linea == mundo.TEXTO_FALTA_COSA, "tirada no se entrega")
	# Otra escena: sigue donde la dejaste
	mundo = await _mundo(r)
	if mundo == null:
		return
	r.ok(is_instance_valid(mundo._caja_suelo) and mundo._caja_suelo.global_position.distance_to(donde) < 0.1, "al volver a la escena sigue donde la dejaste")
	mundo._caja_suelo.interact()
	await r.frames(3)
	jugador = r.nodo("jugador") as Player
	r.ok(jugador.trae_carga() and misiones.carga_suelta.is_empty(), "la levantas otra vez")
	# Con ella en brazos, otra escena: la sigues trayendo
	mundo = await _mundo(r)
	if mundo == null:
		return
	jugador = r.nodo("jugador") as Player
	r.ok(jugador.trae_carga() and mundo._cosa_en_manos, "cambiando de escena la sigues trayendo")
	# Se pierde si no la levantas a tiempo: la mision vuelve a empezar
	jugador.pidio_soltar_carga.emit()
	await r.frames(3)
	misiones.carga_suelta["desde"] = Time.get_ticks_msec() - int(mundo.CARGA_PIERDE * 1000.0) - 1000
	await r.frames(5)
	r.ok(not misiones.aceptada(pelota) and misiones.carga_suelta.is_empty() and not is_instance_valid(mundo._caja_suelo),
			"si no la levantas a tiempo se pierde y la mision se suelta")
	r.ok(misiones.por_que_no(pelota) == "", "y el profe te la vuelve a dar desde cero")


func _mundo(r: Node) -> MisionesMundo:
	var cargo: bool = await r.ir_a("res://scenes/mapa.tscn", 120)
	r.ok(cargo, "carga Santa Mugre")
	await r.segundos(1.5)
	var mundo := r.get_tree().current_scene.find_child("MisionesMundo", true, false) as MisionesMundo
	if mundo == null:
		r.ok(false, "hay MisionesMundo")
	return mundo
