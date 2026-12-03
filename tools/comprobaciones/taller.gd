extends Comprobacion

# El taller por tiers (docs/items.md 4.2): los tiliches nuevos (Materiales), el botin 90/9/1, el
# cambalache 3:1, las 24 recetas con su formula, mejorar una pieza (La Chava se queda la anterior),
# los amuletos nuevos (Bonos) y que los tiliches viejos de una partida guardada pasen a los nuevos


func correr(r: Node) -> void:
	var inv = r.autoload("Inventory")
	var tiliches = r.autoload("Tiliches")
	var taller = r.autoload("Taller")
	var bonos = r.autoload("Bonos")
	var cartera = r.autoload("Cartera")
	var guardado = r.autoload("Guardado")
	r.ok(await r.ir_a(SAFEHOUSE), "safehouse")
	inv.vaciar()
	bonos.reiniciar()
	tiliches.reiniciar()
	# Los tiliches
	r.ok(Materiales.FAMILIAS.size() == 4 and Materiales.comun(Materiales.METAL, 2) == "cobalto_84" and Materiales.comun(Materiales.HULE, 0) == "liga",
		"cuatro familias: Metal (lata, varilla, cobalto 84), Tela, Hule, Amuleto")
	r.ok(Materiales.de_clase(Materiales.Clase.ESPECIAL) == ["plata_taxco"], "el unico especial es la Plata de Taxco")
	var sin_icono := Materiales.LISTA.keys().filter(func(id: String) -> bool: return Materiales.icono(id) == null)
	r.ok(sin_icono.is_empty(), "todos tienen icono %s" % str(sin_icono))
	# El botin: 75 % suelta, 90 / 9 / 1
	seed(84)
	var cuentas := [0, 0, 0]
	var sueltan := 0
	var tiros := 20000
	for i in tiros:
		var sale := Materiales.botin(0.0, false, false)
		sueltan += 1 if not sale.is_empty() else 0
		for id: String in sale:
			cuentas[Materiales.dato(id)["nivel"]] += sale[id]
	var total: int = cuentas[0] + cuentas[1] + cuentas[2]
	r.ok(absf(float(sueltan) / tiros - 0.75) < 0.02, "suelta el 75 %% de las veces (%.3f)" % (float(sueltan) / tiros))
	r.ok(absf(float(cuentas[0]) / total - 0.9) < 0.02 and absf(float(cuentas[2]) / total - 0.01) < 0.005,
		"90 %% suelto, 1 %% fino (%.3f / %.3f / %.3f)" % [float(cuentas[0]) / total, float(cuentas[1]) / total, float(cuentas[2]) / total])
	var de_cazador := 0
	for i in 2000:
		var sale := Materiales.botin(0.0, false, true)
		for id: String in sale:
			de_cazador += sale[id]
	r.ok(de_cazador > 2000, "los cazadores sueltan dos veces (%d tiliches en 2000)" % de_cazador)
	randomize()
	# El cambalache
	inv.cangurera = load("res://resources/productos/cangurera.tres")
	tiliches.dar("lata", 10, false)
	r.ok(taller.cambalache(Materiales.METAL, 0) == 3 and tiliches.cuantos("lata") == 1 and tiliches.cuantos("varilla") == 3,
		"cambalache: 10 latas = 3 varillas y sobra 1")
	r.ok(taller.cambalache(Materiales.METAL, 0) == 0 and taller.cambalache(Materiales.METAL, 2) == 0, "con 1 no alcanza; lo fino no sube")
	# Las recetas
	r.ok(Recetas.LISTA.size() == 24, "24 piezas (%d)" % Recetas.LISTA.size())
	var faltan := Recetas.LISTA.keys().filter(func(id: String) -> bool: return Recetas.objeto(id) == null)
	r.ok(faltan.is_empty(), "cada receta tiene su .tres %s" % str(faltan))
	r.ok(Recetas.materiales("tubo") == {"lata": 4, "liga": 2} and Recetas.pesos("tubo") == 30, "tier I: 4 sueltos + 2 sueltos, $30")
	r.ok(Recetas.materiales("chaleco_llanta") == {"cuero": 4, "llanta": 2, "plata_taxco": 1}, "tier III: 4 finos + 2 finos + Plata de Taxco")
	r.ok(Recetas.materiales("botas_84") == {"llanta": 3, "cobalto_84": 2, "ojo_turba": 1}, "tier IV: 3 finos + 2 finos + su trofeo")
	# Mejorar: tubo -> marro
	tiliches.dar_varios({"lata": 4, "liga": 2, "varilla": 4, "tela": 2})
	cartera.pesos = 1000
	r.ok(taller.por_que_no("marro") == "anterior", "sin el tubo no hay marro")
	r.ok(taller.hacer("tubo") == "" and inv.items.size() == 1 and cartera.pesos == 1000 - taller.costo("tubo"), "hacer el tubo (tier I)")
	r.ok(taller.hacer("marro") == "" and inv.items.size() == 1 and inv.items[0].resource_path.ends_with("marro.tres"),
		"el marro (II) se queda con el tubo")
	# La ropa: de Equipo, aunque la traigas puesta
	tiliches.dar_varios({"hilacha": 4, "liga": 2, "tela": 4, "lata": 2})
	r.ok(taller.hacer("coderas_rodilleras") == "" and bonos.ropa["armadura"] != null, "las coderas van a Equipo, puestas")
	r.ok(taller.hacer("faja") == "" and bonos.ropa_tenida.size() == 1 and bonos.ropa["armadura"].resource_path.ends_with("faja.tres"),
		"la faja reemplaza a las coderas puestas (La Chava se las queda)")
	r.ok(taller.hechos.has("tubo") and taller.hechos.has("faja"), "se acuerda de lo hecho")
	# Los amuletos nuevos
	bonos.puestos[0] = load("res://resources/taller/ojo_venado.tres")
	bonos.puestos[1] = load("res://resources/taller/collar_santa_muerte.tres")
	r.ok(is_equal_approx(bonos.drops(), 0.1) and bonos.puede_levantarte(), "Ojo de venado: mejores drops; Santa Muerte: te levanta")
	bonos.levantado = true
	r.ok(not bonos.puede_levantarte(), "una vez por noche")
	# Los tiliches viejos de una partida guardada
	tiliches.reiniciar()
	r.ok(guardado.guardar(true), "guardar forzado")
	var cfg := ConfigFile.new()
	cfg.load("user://partida.cfg")
	cfg.set_value("tiliches", "cantidades", {"rebaba": 3, "trapo": 2, "agua_sucia": 5, "lata": 1})
	cfg.save("user://partida.cfg")
	guardado.cargar()
	r.ok(tiliches.cuantos("lata") == 4 and tiliches.cuantos("tela") == 2 and not tiliches.cantidades.has("agua_sucia"),
		"cargar: rebaba -> lata, trapo -> tela, lo de Agua se pierde")
	taller.olvidar()
	tiliches.reiniciar()
	bonos.reiniciar()
	inv.reiniciar()
