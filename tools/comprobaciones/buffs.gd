extends Comprobacion

# Los buffs de la farmacia (Bonos.tomar_buff, InventoryItemData.buff; JJ 2026-12-03): van al bolsillo
# de buff, se gastan al usarlos, duran Bonos.BUFF_DURA s, se juntan, y el suero llena el aguante


func correr(r: Node) -> void:
	var inv = r.autoload("Inventory")
	var bonos = r.autoload("Bonos")
	r.ok(await r.ir_a(SAFEHOUSE), "safehouse")
	inv.vaciar()
	bonos.reiniciar()
	var vaporub: InventoryItemData = load("res://resources/productos/vaporub.tres")
	var bebida: InventoryItemData = load("res://resources/productos/bebida_energetica.tres")
	var suero: InventoryItemData = load("res://resources/productos/suero_oral.tres")
	var gotas: InventoryItemData = load("res://resources/productos/gotas_ojos.tres")
	var cafiaspirina: InventoryItemData = load("res://resources/productos/cafiaspirina.tres")
	r.ok(vaporub.curacion == 0 and vaporub.moneda == 0 and vaporub.precio > 0, "el vaporub ya no cura y cuesta pesos")
	for item: InventoryItemData in [vaporub, bebida, suero, gotas, cafiaspirina]:
		r.ok(inv.bolsillo_de(item) == "buff", "%s va en el bolsillo de buff" % item.item_name)
	var antes: float = bonos.factor_recibido(false, false, false)
	inv.add_item(vaporub)
	inv.al_bolsillo(vaporub)
	r.ok(inv.usar_buff() != "" and inv.items.is_empty(), "usar el vaporub lo gasta")
	r.ok(bonos.buff_activo("defensa") and is_equal_approx(bonos.factor_recibido(false, false, false), antes * bonos.BUFF_DEFENSA), "vaporub: menos daño")
	bonos.tomar_buff("ataque")
	bonos.tomar_buff("punteria")
	bonos.tomar_buff("recarga")
	r.ok(bonos.buff_activo("defensa") and bonos.factor_ataque() > 1.0 and bonos.factor_punteria() > 1.0 and bonos.factor_recarga() < 1.0, "se juntan varios")
	var jugador = r.nodo("jugador")
	jugador.estamina.valor = 0.0
	bonos.tomar_buff("aguante")
	r.ok(is_equal_approx(jugador.estamina.valor, 1.0), "el suero llena el aguante")
	# Ya vencido (el reloj es de ticks: se adelanta a mano)
	for buff: String in bonos.buffs:
		bonos.buffs[buff] = Time.get_ticks_msec() - 1
	await r.frames(2)
	r.ok(not bonos.buff_activo("defensa") and bonos.buffs.is_empty() and is_equal_approx(bonos.factor_recibido(false, false, false), antes), "al minuto se acaban")
	bonos.reiniciar()
