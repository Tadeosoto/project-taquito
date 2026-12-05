extends Comprobacion

# El Dia 1 completo (docs/diseno-progresion.md 7), como lo jugaria alguien: partida nueva en Santa Mugre y, una por
# una, todas las del tutorial (Misiones.TUTORIAL) hasta aceptar la guardia de la reja. En cada una: la guia apunta a
# quien la da, hablarle la da, cada paso tiene a donde ir (la flecha no apunta al mismo dador), se cumple con lo que
# haria el jugador (comprar o que te fien, levantar, tumbar las latas, pegarle a los costales, hacer los tenis) y al
# acabar la guia pasa a la siguiente. Ademas: el tiempo no pasa, no hay pistola, la lista y las pistas


func correr(r: Node) -> void:
	var guardado = r.autoload("Guardado")
	var misiones = r.autoload("Misiones")
	var inv = r.autoload("Inventory")
	guardado.nueva()
	misiones.reiniciar()
	var cargo: bool = await r.ir_a("res://scenes/mapa.tscn", 120)
	r.ok(cargo, "carga Santa Mugre")
	if not cargo:
		return
	await r.segundos(2.0)
	var mundo := r.get_tree().current_scene.find_child("MisionesMundo", true, false) as MisionesMundo
	var ciclo := r.nodo("ciclo") as Ciclo
	var jugador := r.nodo("jugador") as Player
	if mundo == null or ciclo == null or jugador == null:
		r.ok(false, "hay MisionesMundo, Ciclo y jugador")
		return

	# Lo del Dia 1 que no es una mision
	r.ok(misiones.tutorial_aqui(), "partida nueva: tutorial en Santa Mugre")
	var hora: float = ciclo.tiempo()
	await r.segundos(1.5)
	r.ok(is_equal_approx(ciclo.tiempo(), hora), "en el tutorial el tiempo no pasa")
	var pistola := jugador.find_child("Pistola", true, false)
	if pistola == null:
		pistola = jugador.get("_pistola")
	r.ok(pistola != null and not pistola.armas().has("pistola"), "en el tutorial no traes pistola")
	r.ok(mundo.texto_lista().begins_with(mundo.LISTA_TUTORIAL) and mundo.texto_lista().contains("Tortillas"), "la lista del Dia 1 sale")
	var pistas := mundo.get_node_or_null("Pistas") as Pistas
	r.ok(pistas != null and pistas._actual == "mover", "la primera pista es moverte (%s)" % (pistas._actual if pistas else "sin pistas"))
	if pistas:
		var e := InputEventAction.new()
		e.action = "move_forward"
		e.pressed = true
		pistas._input(e)
		r.ok(misiones.pistas_hechas.has("mover") and pistas._actual != "mover", "al moverte se quita la pista y no vuelve")
	r.ok(misiones.objetivo_letra != "", "la guia parpadea la letra en el mapa, no el rombo")

	for id: String in misiones.TUTORIAL:
		var mision: MisionData = misiones.por_id(id)
		r.ok(mision != null, "%s existe" % id)
		if mision == null:
			return
		# La guia va a quien la da
		var guia: Dictionary = mundo._guia
		if guia.is_empty() or guia["mision"] != mision:
			r.ok(false, "la guia va a %s (va a %s)" % [id, (guia["mision"] as MisionData).id if not guia.is_empty() else "nadie"])
			return
		var indice: int = mundo.vecinos.find(guia)
		var signo := guia["signo"] as Label3D
		r.ok(signo.visible and signo.text == "!", "%s: su dador tiene \"!\"" % id)
		# La primera vez te ofrece; la segunda aceptas
		var donde_chuy: Vector3 = (guia["nodo"] as Node3D).global_position
		var linea: String = mundo._hablar(indice)
		var oferta := linea
		if not misiones.aceptada(mision):
			linea = mundo._hablar(indice)
		if id == misiones.TUTORIAL[-1]:
			# La reja: al aceptarla se acaba el Dia 1 y cae la noche (se recarga la colonia de noche)
			r.ok(misiones.aceptada(mision) and not misiones.en_tutorial(), "aceptar la guardia de la reja acaba el tutorial")
			r.ok(oferta.contains("padre Chuy") and oferta.contains("Virgen"), "el padre Chuy se presenta y habla de la Virgen")
			var reja := Vector3(-410.0, 0.0, 454.5)
			r.ok(Vector2(donde_chuy.x, donde_chuy.z).distance_to(Vector2(reja.x, reja.z)) < 8.0, "el padre Chuy te espera en la reja")
			r.ok(await r.escena_es("res://scenes/mapa.tscn", 900), "se recarga la colonia para la reja")
			await r.segundos(3.0)
			var otro := r.nodo("ciclo") as Ciclo
			r.ok(otro != null and otro.es_noche(), "en la reja es de noche")
			if otro:
				var antes: float = otro.tiempo()
				await r.segundos(1.0)
				r.ok(otro.tiempo() > antes, "y ya corre el tiempo")
			var mundo2 := r.get_tree().current_scene.find_child("MisionesMundo", true, false) as MisionesMundo
			var j2 := r.nodo("jugador") as Player
			r.ok(j2 and j2.get("_pistola") and j2.get("_pistola").armas().has("pistola"), "acabando el tutorial ya hay pistola")
			r.ok(mundo2 and not mundo2.texto_lista().begins_with(mundo2.LISTA_TUTORIAL), "la lista ya no es la del Dia 1")
			return
		if not misiones.aceptada(mision):
			r.ok(false, "%s: hablarle la da (dijo: %s)" % [id, linea])
			return
		await r.frames(3)
		r.ok(misiones.activa == mision, "%s: aceptada y es la que sigues" % id)
		for objeto: InventoryItemData in mision.al_aceptar:
			r.ok(inv.items.has(objeto), "%s: te dan %s" % [id, objeto.item_name])
		# Los pasos
		var vueltas := 0
		while misiones.activa == mision and vueltas < 10:
			vueltas += 1
			var paso: PasoMision = misiones.paso()
			var que := "%s paso %d (%s)" % [id, misiones.indice_paso, PasoMision.Tipo.keys()[paso.tipo]]
			await r.frames(3)
			if not await _cumplir(r, mundo, jugador, misiones, paso, que):
				return
		r.ok(misiones.activa != mision, "%s: se cumple" % id)
		if misiones.activa == mision:
			return
		await r.frames(3)
		r.ok(mision.pesos == 0 or r.autoload("Cartera").pesos > 0, "%s: al acabar te pagan" % id)
		r.ok(misiones.objetivo_letra == "" or not mundo._guia.is_empty(), "%s: la letra solo si hay a quien guiar" % id)
		# Lo que deja cada una
		match id:
			"tortillas":
				r.ok(inv.items.any(func(i: InventoryItemData) -> bool: return i.resource_path.ends_with("tacos.tres")), "las tortillas te dan un taco")
			"machete":
				r.ok(inv.arma() != null and inv.arma().resource_path.ends_with("machete.tres"), "traes el machete que compraste")
			"cangurera":
				r.ok(r.autoload("Tiliches").puede_guardar(), "ya tienes cangurera")
	r.ok(false, "la cadena llega a la guardia de la reja")


# Cumple un paso como el jugador; false si se atora
func _cumplir(r: Node, mundo: MisionesMundo, jugador: Player, misiones: Node, paso: PasoMision, que: String) -> bool:
	var inv = r.autoload("Inventory")
	var indice: int = misiones.indice_paso
	var dador := mundo._lugar_de_vecino(misiones.activa)
	match paso.tipo:
		PasoMision.Tipo.TENER_OBJETOS:
			var tienda: Vector3 = mundo._tienda(paso.lugar)
			r.ok(misiones.hay_objetivo and Vector2(tienda.x, tienda.z).distance_to(Vector2(dador.x, dador.z)) > 2.0,
					"%s: la flecha va a la tienda (%s), no al dador" % [que, paso.lugar])
			# Sin dinero: lo que pide la mision te lo fian (Interior), y la pieza del taller te la hacen gratis (Taller.costo)
			r.autoload("Cartera").pesos = 0
			# Con uno de dos (JJ compro un solo Jarritos y se atoro): el texto lleva la cuenta, el dador dice que falta
			# y la Q no se come lo de la mision
			if paso.objetos.size() > 1:
				inv.add_item(paso.objetos[0])
				await r.frames(2)
				r.ok(mundo._texto.text.contains("(1/%d)" % paso.objetos.size()), "%s: el texto lleva la cuenta (%s)" % [que, mundo._texto.text])
				var linea: String = mundo._hablar(mundo.vecinos.find(mundo.vecinos.filter(func(v: Dictionary) -> bool: return v["mision"] == misiones.activa)[0]))
				r.ok(linea.contains("Te falta: 1 %s" % paso.objetos[1].item_name), "%s: el dador dice que falta (%s)" % [que, linea])
				if paso.objetos[0].curacion > 0:
					var cual: int = inv.mejor_curacion(100)
					r.ok(cual < 0 or inv.items[cual] != paso.objetos[0], "%s: la Q no se come %s" % [que, paso.objetos[0].item_name])
				inv.remove_item(inv.items.find(paso.objetos[0]))
			for objeto: InventoryItemData in paso.objetos:
				var receta := _receta_de(objeto)
				if receta != "":
					r.ok(r.autoload("Taller").costo(receta) == 0, "%s: La Chava te hace %s gratis" % [que, objeto.item_name])
				else:
					r.ok(misiones.falta_para_misiones(objeto) > 0, "%s: %s se fia" % [que, objeto.item_name])
				inv.add_item(objeto)
			await r.segundos(0.6)
		PasoMision.Tipo.ENTREGAR:
			r.ok((mundo.vecinos.filter(func(v: Dictionary) -> bool: return v["mision"] == misiones.activa)[0]["signo"] as Label3D).text == "?",
					"%s: el dador tiene \"?\"" % que)
			r.ok(misiones.entregar(), "%s: se entrega" % que)
		PasoMision.Tipo.RECOGER:
			await r.frames(5)
			if mundo._de_colonia(paso.lugar):
				var tipo := paso.lugar.get_slice(":", 0)
				r.ok(not mundo._piezas.is_empty(), "%s: aparecen las piezas de %s" % [que, paso.lugar])
				if mundo._piezas.is_empty():
					return false
				var lejos := (mundo._piezas[0] as Node3D).global_position.distance_to(dador)
				r.ok(lejos < 30.0, "%s: las piezas estan cerca de quien la da (%.0f m)" % [que, lejos])
				var tiliches_antes: int = _tiliches(r)
				var vueltas := 0
				while misiones.indice_paso == indice and misiones.activa != null and vueltas < 20:
					vueltas += 1
					var pieza: Node3D = mundo._piezas[0] if not mundo._piezas.is_empty() else null
					if pieza == null:
						break
					match tipo:
						"latas":
							(pieza as BlancoTutorial).tiro_recibido()
						"costales":
							(pieza as BlancoTutorial).recibir_golpe(12, pieza.global_position + Vector3.BACK)
						"chatarra":
							pieza.call("interact")
					await r.frames(2)
				if tipo == "chatarra":
					r.ok(_tiliches(r) > tiliches_antes, "%s: la chatarra da tiliches" % que)
				if tipo == "costales":
					r.ok(mundo._piezas.is_empty(), "%s: al acabar se quitan los costales" % que)
			elif paso.lugar == "perro" and misiones.activa.id == "perro_birrias":
				# El Birrias: echado junto al tinaco de la Virgen, siempre ahi
				var perro: Node3D = mundo._perro
				r.ok(perro != null, "%s: aparece el Birrias" % que)
				if perro == null:
					return false
				var tinaco := Vector2(-345.0, 404.0)
				var lejos := Vector2(perro.global_position.x, perro.global_position.z).distance_to(tinaco)
				r.ok(lejos < 7.0, "%s: el Birrias esta junto al tinaco de la Virgen (%.1f m)" % [que, lejos])
				perro.call("interact")
				await r.frames(3)
			elif paso.lugar.begins_with("marca:"):
				var cosa: Node = mundo._perro
				r.ok(cosa != null, "%s: aparece la cosa en %s" % [que, paso.lugar])
				if cosa == null:
					return false
				if cosa.has_method("interact"):
					cosa.call("interact")
				else:
					misiones.recogido()
				await r.frames(3)
				if misiones.indice_paso == indice:
					misiones.recogido()
			else:
				misiones.recogido()
		_:
			r.ok(false, "%s: tipo de paso que la prueba no sabe cumplir" % que)
			return false
	await r.frames(3)
	var avanzo: bool = misiones.indice_paso != indice or misiones.activa == null or misiones.paso() != paso
	r.ok(avanzo, "%s: se cumple" % que)
	return avanzo


func _receta_de(objeto: InventoryItemData) -> String:
	for id: String in Recetas.LISTA:
		if String(Recetas.dato(id).get("tres", "")) == objeto.resource_path:
			return id
	return ""


func _tiliches(r: Node) -> int:
	var total := 0
	for n: int in (r.autoload("Tiliches").cantidades as Dictionary).values():
		total += n
	return total
