extends Comprobacion

# La regla unica de las misiones (docs/diseno-progresion.md 4 y 5.1): para cada dador, de dia y de noche, en el
# tutorial y despues, tiene "!" si y solo si hablarle te ofrece la mision. Y varias aceptadas a la vez sin romperse:
# la nueva pasa a ser la que sigues, lo de cada una aparece al seguirla, y al guardar y cargar sigues la misma


func correr(r: Node) -> void:
	var guardado = r.autoload("Guardado")
	var misiones = r.autoload("Misiones")
	guardado.nueva()
	misiones.reiniciar()
	var cargo: bool = await r.ir_a("res://scenes/mapa.tscn", 120)
	r.ok(cargo, "carga Santa Mugre")
	if not cargo:
		return
	await r.segundos(2.0)
	var mundo := r.get_tree().current_scene.find_child("MisionesMundo", true, false) as MisionesMundo
	if mundo == null:
		r.ok(false, "hay MisionesMundo")
		return

	# En el tutorial solo se ofrece la que sigue (y las opcionales)
	r.ok(misiones.en_tutorial(), "partida nueva: estas en el tutorial")
	var ofrecidas := _ofrecidas(mundo)
	r.ok(ofrecidas.has("tortillas") and ofrecidas.all(func(id: String) -> bool: return id == "tortillas" or id in misiones.TUTORIAL_OPCIONALES),
			"en el tutorial solo se ofrece la que sigue (%s)" % ", ".join(ofrecidas))
	_revisar(r, mundo, "tutorial, de dia")
	# Uno que no es del tutorial dice que no y no la da
	for v: Dictionary in mundo.vecinos:
		if (v["mision"] as MisionData).id == "perro":
			var linea: String = mundo._hablar(mundo.vecinos.find(v))
			r.ok(not misiones.aceptada(v["mision"]) and not linea.contains(mundo.TEXTO_ACEPTAR.strip_edges()), "en el tutorial el del perro no ofrece")

	# Ya sin tutorial (como despues de la guardia de la reja): de dia y de noche
	misiones.guardias_reja = 1
	mundo._actualizar_signos()
	r.ok(not misiones.en_tutorial(), "con la reja abierta se acaba el tutorial")
	_revisar(r, mundo, "libre, de dia")
	var tinaco := misiones.por_id("defender_tinaco") as MisionData
	r.ok(misiones.por_que_no(tinaco) == misiones.NO_HORA, "defender el tinaco no se ofrece de dia")
	misiones.anochecer()
	mundo._actualizar_signos()
	_revisar(r, mundo, "libre, de noche")
	r.ok(misiones.por_que_no(tinaco) == "", "defender el tinaco se ofrece de noche")
	misiones.amanecer()
	mundo._actualizar_signos()

	# Varias a la vez: la nueva pasa a ser la que sigues; la pelota aparece al seguir la suya
	var pelota := misiones.por_id("pelota") as MisionData
	var perro := misiones.por_id("perro") as MisionData
	misiones.aceptar(pelota)
	await r.frames(2)
	r.ok(misiones.activa == pelota and mundo._perro != null, "al aceptar la pelota la sigues y la pelota aparece")
	misiones.aceptar(perro)
	await r.frames(2)
	r.ok(misiones.activa == perro and misiones.aceptada(pelota), "al aceptar otra, la sigues y la anterior queda en pausa")
	r.ok(misiones.elegir(pelota) and misiones.activa == pelota, "se puede volver a seguir la pelota")
	await r.frames(2)
	r.ok(mundo._perro != null and mundo._perro_de == pelota, "al volver a ella, la pelota esta")
	# Guardar y cargar: sigues la misma, con las dos aceptadas
	guardado.guardar(true)
	misiones.reiniciar()
	guardado.cargar()
	r.ok(misiones.aceptadas.size() == 2 and misiones.activa != null and misiones.activa.id == "pelota",
			"al cargar sigues la misma mision (%s)" % (misiones.activa.id if misiones.activa else "ninguna"))

	# Sin dinero no se traba: lo que te falta para tus misiones te lo fian en la tienda
	var tortillas := misiones.por_id("tortillas") as MisionData
	misiones.sin_tutorial = true
	misiones.aceptar(tortillas)
	var objeto: InventoryItemData = tortillas.pasos[0].objetos[0]
	r.ok(misiones.falta_para_misiones(objeto) == 2, "te faltan 2 tortillas para la mision (fiables)")
	r.autoload("Inventory").add_item(objeto)
	r.ok(misiones.falta_para_misiones(objeto) == 1, "con una ya comprada te falta 1")
	r.ok(misiones.falta_para_misiones(perro.pasos[0].objetos[0] if not perro.pasos[0].objetos.is_empty() else objeto) <= 1, "lo que no piden no se fia")


# Los ids de las misiones que los dadores ofrecen ahorita
func _ofrecidas(mundo: MisionesMundo) -> Array:
	var ids := []
	for v: Dictionary in mundo.vecinos:
		if mundo._por_que_no(v["mision"]) == "":
			ids.append((v["mision"] as MisionData).id)
	return ids


# Cada dador: "!" visible si y solo si se ofrece. Solo los que estan en la escena (de noche se van)
func _revisar(r: Node, mundo: MisionesMundo, cuando: String) -> void:
	var malos := []
	for v: Dictionary in mundo.vecinos:
		if not (v["nodo"] as Node3D).is_inside_tree():
			continue
		var mision: MisionData = v["mision"]
		var ofrece := mundo._por_que_no(mision) == ""
		var esperando: bool = mision == Misiones.activa and Misiones.paso() != null and Misiones.paso().tipo == PasoMision.Tipo.ENTREGAR
		if (v["signo"] as Label3D).visible != (ofrece or esperando):
			malos.append(mision.id)
	r.ok(malos.is_empty(), "%s: \"!\" si y solo si se ofrece (mal: %s)" % [cuando, ", ".join(malos)])
