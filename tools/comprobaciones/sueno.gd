extends Comprobacion

# El arranque de la partida nueva (JJ, 2026-12-05; docs/diseno-progresion.md 3): el sueno en la defensa del tinaco.
# Sale el texto del parque, la noche es en facil con solo pistola y machete (sin especiales, sin mochila, la Q no
# gasta), salen las pistas del sueno, y al acabar (aqui se cierra la noche a mano) despiertas en Santa Mugre con el
# texto de la fortaleza, sin nada de lo prestado y con la guia en la primera mision del Dia 1


func correr(r: Node) -> void:
	var guardado = r.autoload("Guardado")
	var misiones = r.autoload("Misiones")
	var inv = r.autoload("Inventory")
	var salud = r.autoload("Salud")
	guardado.nueva()
	misiones.reiniciar()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DefensaTinaco.ARRANQUE_CFG))
	# Al salir del creador (Inicio._jugar) ya hay partida: Continuar regresa al sueño
	guardado.guardar_arranque("res://scenes/defensa_tinaco.tscn")
	r.ok(guardado.hay_partida() and _escena_guardada(guardado) == "res://scenes/defensa_tinaco.tscn", "cerrando a medio sueño, Continuar regresa al sueño")
	DefensaTinaco.sueno = true
	var cargo: bool = await r.ir_a("res://scenes/defensa_tinaco.tscn", 30)
	r.ok(cargo, "carga la defensa del sueño")
	if not cargo:
		DefensaTinaco.sueno = false
		return
	var defensa := r.get_tree().current_scene as DefensaTinaco
	var cine := await _esperar_cine(r, 1500)
	r.ok(cine != null and cine.tomas.size() == DefensaTinaco.GUION_SUENO.size(), "sale el texto del parque (%d tomas)" % (cine.tomas.size() if cine else 0))
	r.ok(defensa._ciclo.process_mode == Node.PROCESS_MODE_DISABLED, "la noche no corre mientras el texto")
	if cine:
		cine._saltar_todo = true
	for i in 300:
		await r.get_tree().process_frame
		if defensa._ciclo.process_mode != Node.PROCESS_MODE_DISABLED:
			break
	r.ok(defensa._ciclo.process_mode != Node.PROCESS_MODE_DISABLED, "al saltar el texto empieza la noche")
	r.ok(defensa.modo == "facil", "la noche es en fácil")
	var jugador := r.nodo("jugador") as Player
	var pistola = jugador.get("_pistola")
	r.ok(inv.equipada != null and inv.equipada.resource_path.ends_with("machete.tres"), "traes el machete")
	r.ok(pistola != null and pistola.armas().has("pistola") and pistola.activa, "arrancas con la pistola en la mano")
	r.ok(not Player.golpe_cargado and not Player.giro_aereo and not Player.estocada_aerea, "sin especiales del machete")
	var mochila := defensa.get_node_or_null("InventoryUI")
	r.ok(mochila == null or mochila.process_mode == Node.PROCESS_MODE_DISABLED, "sin mochila")
	var pistas := defensa.get_node_or_null("PistasSueno") as PistasSueno
	await r.frames(3)
	r.ok(pistas != null and pistas._actual == "sueno_mover", "la primera pista es moverte (%s)" % (pistas._actual if pistas else "sin pistas"))
	# La Q cura sin gastar
	var curas_antes: int = inv.curaciones()
	salud.vida = 30
	jugador._curarse()
	await r.segundos(1.5)
	r.ok(salud.vida > 30 and inv.curaciones() == curas_antes, "la Q cura y no se gasta (%d)" % salud.vida)
	# Se acaba (ganes o pierdas): a Santa Mugre
	defensa._cerrar_noche(false, true)
	var llego: bool = await r.escena_es("res://scenes/mapa.tscn", 1500)
	r.ok(llego, "al acabar despiertas en Santa Mugre")
	if not llego:
		return
	r.ok(not DefensaTinaco.sueno and not Inventory.curas_infinitas, "se apaga el sueño y la Q vuelve a gastar")
	r.ok(_escena_guardada(guardado) == "res://scenes/mapa.tscn", "ya despierto, Continuar te deja en Santa Mugre")
	r.ok(DefensaTinaco.ya_desperto(), "queda anotado que ya despertaste (para saltarlo en otra partida)")
	r.ok(inv.items.is_empty() and inv.equipada == null, "no te quedas con lo del sueño")
	await r.frames(5)
	var tenia := [Player.golpe_cargado, Player.giro_aereo, Player.estocada_aerea]
	misiones.ataques_de_campana()
	r.ok(tenia == [Player.golpe_cargado, Player.giro_aereo, Player.estocada_aerea], "los especiales son los de la campaña")
	r.ok(misiones.pistas_hechas.has("mover") and misiones.pistas_hechas.has("curarse"), "el Día 1 no repite mover ni curarse")
	var cine2 := await _esperar_cine(r, 600)
	r.ok(cine2 != null and cine2.tomas.size() == 5 and String(cine2.tomas[0]["texto"]) == "Todo fue un sueño.", "sale el texto de la fortaleza")
	r.ok(not guardado.intro_fortaleza, "el texto de la fortaleza sale una vez")
	if cine2:
		cine2._saltar_todo = true
	await r.segundos(3.0)
	var mundo := r.get_tree().current_scene.find_child("MisionesMundo", true, false) as MisionesMundo
	r.ok(mundo != null and not mundo._guia.is_empty() and (mundo._guia["mision"] as MisionData).id == "tortillas", "la guía va a las tortillas")
	var adentro := false
	for nodo in r.get_tree().current_scene.find_children("*", "Node", true, false):
		if nodo.get_script() and String(nodo.get_script().resource_path).ends_with("CasaPropia.gd") and nodo.get("_casa") != null:
			adentro = true
	r.ok(adentro, "despiertas adentro de tu casa")

	# Otra partida: como ya despertaste una vez, Esc dos veces salta el sueño
	guardado.nueva()
	misiones.reiniciar()
	DefensaTinaco.sueno = true
	if not await r.ir_a("res://scenes/defensa_tinaco.tscn", 30):
		return
	var otra := r.get_tree().current_scene as DefensaTinaco
	var cine3 := await _esperar_cine(r, 1500)
	if cine3:
		cine3._saltar_todo = true
	for i in 300:
		await r.get_tree().process_frame
		if otra._ciclo.process_mode != Node.PROCESS_MODE_DISABLED:
			break
	r.ok(is_instance_valid(otra._salta_sueno), "sale \"Esc dos veces: saltar el sueño\"")
	for i in 2:
		var esc := InputEventKey.new()
		esc.physical_keycode = KEY_ESCAPE
		esc.pressed = true
		otra._unhandled_input(esc)
	r.ok(await r.escena_es("res://scenes/mapa.tscn", 1500), "Esc dos veces: despiertas en tu casa")
	var cine4 := await _esperar_cine(r, 600)
	if cine4:
		cine4._saltar_todo = true
	await r.segundos(2.0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DefensaTinaco.ARRANQUE_CFG))


func _esperar_cine(r: Node, tope: int) -> Cinematica:
	for i in tope:
		await r.get_tree().process_frame
		var escena := r.get_tree().current_scene
		if escena == null:
			continue
		for nodo in escena.find_children("*", "CanvasLayer", true, false):
			if nodo is Cinematica:
				return nodo
	return null


func _escena_guardada(guardado: Node) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(guardado.archivo()) != OK:
		return ""
	return String(cfg.get_value("partida", "escena", ""))
