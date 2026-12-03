extends Comprobacion

# El menu de pausa cafe (InventoryUI, PaginaEquipo, MapaUI): la armadura y las botas (Bonos.ropa),
# los tres bolsillos, que los dos se guarden, y que las seis pestañas abran sin errores


func correr(r: Node) -> void:
	var inv = r.autoload("Inventory")
	var bonos = r.autoload("Bonos")
	var guardado = r.autoload("Guardado")
	r.ok(await r.ir_a(SAFEHOUSE), "safehouse")
	inv.vaciar()
	# Ropa
	var chaleco: InventoryItemData = load("res://resources/equipo/chaleco_llanta.tres")
	var faja: InventoryItemData = load("res://resources/equipo/faja.tres")
	var botas: InventoryItemData = load("res://resources/equipo/botas_84.tres")
	r.ok(chaleco.es_ropa() and not chaleco.es_amuleto() and chaleco.tier == 3, "el chaleco es ropa de nivel III, no amuleto")
	var vida_antes: int = bonos.vida_extra()
	inv.add_item(chaleco)
	inv.add_item(botas)
	r.ok(inv.items.is_empty() and bonos.tiene_ropa(chaleco) and bonos.tiene_ropa(botas), "recoger armadura y botas: a Equipo, no a la mochila")
	r.ok(bonos.ropa["armadura"] == chaleco and bonos.ropa["botas"] == botas, "con su lugar vacio, te las pones de una")
	r.ok(bonos.vida_extra() == vida_antes, "la armadura no da vida")
	r.ok(is_equal_approx(bonos.factor_recibido(false, false, false), 0.8), "da protección: -20 %% de daño (%.2f)" % bonos.factor_recibido(false, false, false))
	r.ok(is_equal_approx(bonos.factor_aguante(), 1.6), "las botas llenan el aguante más rápido (%.2f)" % bonos.factor_aguante())
	inv.add_item(faja)
	r.ok(bonos.ropa["armadura"] == chaleco and bonos.tiene_ropa(faja), "otra armadura se junta sin quitarte la puesta")
	bonos.poner_ropa(faja)
	r.ok(bonos.ropa["armadura"] == faja and bonos.tiene_ropa(chaleco) and inv.items.is_empty(), "ponerte otra: la de antes se queda en Equipo")
	r.ok(inv.quitar_puesto("botas") and bonos.ropa["botas"] == null and bonos.tiene_ropa(botas) and inv.items.is_empty(), "quitarse las botas: siguen en Equipo")
	# Bolsillos
	var botiquin: InventoryItemData = load("res://resources/productos/botiquin.tres")
	var caguama: InventoryItemData = load("res://resources/productos/caguama.tres")
	var sal: InventoryItemData = load("res://resources/productos/sal.tres")
	var estampita := InventoryItemData.new()
	estampita.item_name = "Estampita de prueba"
	estampita.estampita = "defensa"
	for item in [botiquin, caguama, sal, estampita]:
		inv.add_item(item)
	r.ok(Inventory.bolsillo_de(botiquin) == "curar" and Inventory.bolsillo_de(sal) == "lanzar" and Inventory.bolsillo_de(estampita) == "buff",
		"cada cosa a su bolsillo")
	var chica := botiquin if botiquin.curacion < caguama.curacion else caguama
	inv.al_bolsillo(chica)
	r.ok(inv.mejor_curacion(999) == inv.items.find(chica), "Q usa lo del bolsillo de curar aunque no sea lo mejor")
	inv.al_bolsillo(sal)
	inv.al_bolsillo(estampita)
	var antes: int = bonos.estampitas["defensa"]
	r.ok(inv.usar_buff() != "" and bonos.estampitas["defensa"] == antes + 1 and not inv.items.has(estampita), "X usa la estampita del bolsillo")
	r.ok(inv.bolsillo("buff") == null, "ya gastada, el bolsillo queda vacio")
	# Guardado
	r.ok(guardado.guardar(true), "guardar forzado")
	bonos.reiniciar()
	inv.reiniciar()
	guardado.cargar()
	r.ok(bonos.ropa["armadura"] != null and bonos.ropa["armadura"].resource_path == faja.resource_path, "cargar: la armadura puesta")
	r.ok(bonos.ropa_tenida.size() == 3, "cargar: la ropa juntada (%d)" % bonos.ropa_tenida.size())
	r.ok(inv.bolsillo("curar") != null and inv.bolsillo("curar").resource_path == chica.resource_path, "cargar: el bolsillo de curar")
	r.ok(inv.bolsillo("lanzar") != null, "cargar: el bolsillo de lanzar")
	# El menu: cada pestaña
	await r.frames(5)
	var ui = r.nodo("inventario_ui")
	r.ok(ui != null, "el menu esta en el safehouse")
	if ui == null:
		return
	inv.add_item(load("res://resources/productos/cangurera.tres"))
	ui.abrir(false)
	await r.frames(3)
	r.ok(ui.visible and r.get_tree().paused, "Tab abre y pausa")
	for i in ui.PESTANAS_MENU.size():
		ui.ir_a_pestana(i, false)
		await r.frames(3)
		r.ok(ui.pestana_actual() == i, "pestaña %s" % ui.PESTANAS_MENU[i])
	ui.ir_a_pestana(ui.TAZOS, false)
	r.ok(ui.current_state == ui.InventoryState.HABILIDADES, "Tazos abre en Habilidades")
	ui._tecla_partes("inventory_skills")
	r.ok(ui.current_state == ui.InventoryState.ALBUM and ui.pestana_actual() == ui.TAZOS, "H cambia al Álbum, sigue en Tazos")
	ui._tecla_partes("inventory_skills")
	r.ok(ui.current_state == ui.InventoryState.HABILIDADES, "H otra vez: Habilidades")
	ui.ir_a_pestana(ui.LIBRETA, false)
	r.ok(ui.current_state == ui.InventoryState.DIARIO, "Libreta abre en el Diario")
	ui._tecla_partes("inventory_journal")
	r.ok(ui.current_state == ui.InventoryState.LIBRETA and ui.pestana_actual() == ui.LIBRETA, "J cambia al Bestiario, sigue en Libreta")
	ui._tecla_partes("inventory_journal")
	r.ok(ui.current_state == ui.InventoryState.DIARIO, "J otra vez: Diario")
	ui.ir_a_pestana(0, false)
	ui._tecla_partes("inventory_guide")
	r.ok(ui.current_state == ui.InventoryState.LIBRETA, "L desde la Mochila abre el Bestiario")
	ui.ir_a_pestana(1, false)
	await r.frames(2)
	ui.equipo_ui.fila = 3
	ui.equipo_ui.columna = 1
	ui.equipo_ui._ponerse()
	r.ok(bonos.ropa["armadura"] == null and bonos.ropa_tenida.size() == 3, "Equipo: Enter sobre la puesta se la quita (se queda en Equipo)")
	ui.equipo_ui.columna = 2
	ui.equipo_ui._ponerse()
	r.ok(bonos.ropa["armadura"] != null and bonos.ropa["armadura"].resource_path == chaleco.resource_path, "Equipo: Enter sobre otra juntada te la pone")
	r.ok(is_instance_valid(ui.equipo_ui._jugador_modelo), "Equipo: el personaje en 3D")
	ui.cerrar()
	await r.frames(2)
	r.ok(not ui.visible and not r.get_tree().paused, "cerrar despausa")
	bonos.reiniciar()
	inv.reiniciar()
