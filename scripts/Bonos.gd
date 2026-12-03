extends Node

# Autoload `Bonos`: lo que dan los amuletos puestos (dos lugares, InventoryItemData.amuleto) y
# las estampitas usadas (duran la partida). Los que pelean y cobran preguntan aqui: el jugador
# (vida, fuerza, alcance, dano que recibe, luz), los zombis (pesos) y las bolsas de tazos
# (suerte). Encima de las habilidades de los tazos, que siguen en Tazos.gd.
# Ningun bono lee al Personaje: el tono de piel no cambia el combate (CLAUDE.md).
#
# Los buffs de la farmacia (JJ, 2026-12-03; InventoryItemData.buff) son consumibles para un rato
# dificil: duran BUFF_DURA s, se pueden juntar varios y tomar otro igual vuelve a contar el minuto. El
# reloj es Time.get_ticks_msec (CLAUDE.md: los timers se atoran con el freno del golpe). No se guardan.
#
# Los amuletos puestos no ocupan lugar en el inventario y no se pierden al desmayarte; al
# reiniciar la partida se van con todo lo demas.

signal cambio

const LUGARES := 2
const ESTAMPITA_DEFENSA := 0.05
const ESTAMPITA_FUERZA := 0.05
const RECIBIDO_MIN := 0.2      # por mucho que te protejas, el golpe te hace al menos esto

var puestos: Array = [null, null]          # InventoryItemData o null
# La armadura y las botas puestas (InventoryItemData.ropa); dan sus bonos como un amuleto
var ropa := { "armadura": null, "botas": null }
# Toda la armadura y las botas que has juntado: no van en la mochila, se quedan en Equipo
var ropa_tenida: Array = []
var estampitas := { "defensa": 0, "fuerza": 0, "punto": 0 }
var levantado := false     # el Collar de la Santa Muerte ya te levanto esta noche (Supervivencia)

const BUFF_DURA := 60.0
# Lo que hace cada buff mientras dura (numeros para afinar jugando, docs/playtest-y-balance.md 3.6)
const BUFF_RECARGA := 0.7      # x el tiempo de recarga de las armas a distancia
const BUFF_ATAQUE := 1.15      # x la velocidad de los golpes
const BUFF_DEFENSA := 0.8      # x el dano que recibes
const BUFF_PUNTERIA := 2.0     # x los grados de ayuda de la mira (Pistola.AYUDA)
# Como se llaman en pantalla
const BUFF_NOMBRE := {"recarga": "Recarga rápida", "ataque": "Golpes rápidos", "defensa": "Menos daño", "punteria": "Buen tino"}
# buff -> Time.get_ticks_msec en que se acaba
var buffs := {}
var _hud: Label


func reiniciar() -> void:
	puestos = [null, null]
	ropa = { "armadura": null, "botas": null }
	ropa_tenida = []
	for k in estampitas:
		estampitas[k] = 0
	levantado = false
	buffs.clear()
	cambio.emit()


# --- Buffs ---

# Tomar un buff: "aguante" llena la barra de los especiales de una vez; los demas duran BUFF_DURA s
func tomar_buff(buff: String) -> void:
	if buff == "aguante":
		var jugador := get_tree().get_first_node_in_group("jugador")
		var estamina = jugador.get("estamina") if jugador else null
		if estamina:
			estamina.valor = 1.0
		return
	buffs[buff] = Time.get_ticks_msec() + int(BUFF_DURA * 1000.0)
	set_process(true)
	cambio.emit()


func buff_activo(buff: String) -> bool:
	return buffs.get(buff, 0) > Time.get_ticks_msec()


func factor_recarga() -> float:
	return BUFF_RECARGA if buff_activo("recarga") else 1.0


func factor_ataque() -> float:
	return BUFF_ATAQUE if buff_activo("ataque") else 1.0


func factor_punteria() -> float:
	return BUFF_PUNTERIA if buff_activo("punteria") else 1.0


# Los que se acaban, fuera; y lo que queda de cada uno, arriba a la izquierda bajo la barra de aguante
func _process(_delta: float) -> void:
	var ahora := Time.get_ticks_msec()
	var lineas: Array[String] = []
	for buff: String in buffs.keys():
		var queda: int = buffs[buff] - ahora
		if queda <= 0:
			buffs.erase(buff)
			cambio.emit()
			continue
		lineas.append("%s %d s" % [BUFF_NOMBRE.get(buff, buff), ceili(queda / 1000.0)])
	if lineas.is_empty():
		if _hud:
			_hud.visible = false
		set_process(false)
		return
	if _hud == null:
		var capa := CanvasLayer.new()
		capa.layer = 9
		add_child(capa)
		_hud = Label.new()
		_hud.position = Vector2(10.0, 34.0)
		_hud.add_theme_font_size_override("font_size", 11)
		_hud.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
		_hud.add_theme_color_override("font_outline_color", Color.BLACK)
		_hud.add_theme_constant_override("outline_size", 4)
		capa.add_child(_hud)
	_hud.visible = true
	_hud.text = "\n".join(lineas)


# Pone el amuleto en el primer lugar libre. Si estan llenos se quita el mas viejo (el del
# primer lugar), los demas se recorren y el nuevo va al ultimo. Regresa el quitado, o null:
# quien llama lo regresa al inventario
func poner(amuleto: InventoryItemData) -> InventoryItemData:
	var libre := puestos.find(null)
	if libre >= 0:
		puestos[libre] = amuleto
		cambio.emit()
		return null
	var quitado: InventoryItemData = puestos.pop_front()
	puestos.append(amuleto)
	cambio.emit()
	return quitado


# Recoger armadura o botas (Inventory.add_item): a la coleccion de Equipo, sin ocupar mochila.
# Si ese lugar va vacio, te la pones de una
func juntar_ropa(item: InventoryItemData) -> void:
	if item == null or not ropa.has(item.ropa):
		return
	if not tiene_ropa(item):
		ropa_tenida.append(item)
	if ropa[item.ropa] == null:
		ropa[item.ropa] = item
	cambio.emit()


func tiene_ropa(item: InventoryItemData) -> bool:
	for otra: InventoryItemData in ropa_tenida:
		if otra == item or (item.resource_path != "" and otra.resource_path == item.resource_path):
			return true
	return false


# Pone una armadura o botas de la coleccion en su lugar (la de antes se queda en la coleccion).
# Regresa la que traias, o null
func poner_ropa(item: InventoryItemData) -> InventoryItemData:
	if item == null or not ropa.has(item.ropa):
		return null
	if not tiene_ropa(item):
		ropa_tenida.append(item)
	var quitada: InventoryItemData = ropa[item.ropa]
	ropa[item.ropa] = item
	cambio.emit()
	return quitada


func quitar_ropa(lugar: String) -> InventoryItemData:
	var quitada: InventoryItemData = ropa.get(lugar)
	ropa[lugar] = null
	cambio.emit()
	return quitada


# La Chava se queda la pieza al mejorarla (Taller.hacer): sale de la coleccion y, si la traias
# puesta, de su lugar. Regresa si la tenias
func soltar_ropa(item: InventoryItemData) -> bool:
	for i in ropa_tenida.size():
		var otra: InventoryItemData = ropa_tenida[i]
		if otra == item or (item.resource_path != "" and otra.resource_path == item.resource_path):
			ropa_tenida.remove_at(i)
			for lugar: String in ropa:
				if ropa[lugar] == otra:
					ropa[lugar] = null
			cambio.emit()
			return true
	return false


func quitar(lugar: int) -> InventoryItemData:
	var quitado: InventoryItemData = puestos[lugar]
	puestos[lugar] = null
	cambio.emit()
	return quitado


func lleno() -> bool:
	return not puestos.has(null)


# Usar una estampita: "punto" va directo a los puntos de habilidad
func usar_estampita(cual: String) -> void:
	if not estampitas.has(cual):
		return
	estampitas[cual] += 1
	if cual == "punto":
		get_node("/root/Tazos").dar_puntos(1)
	cambio.emit()


# Suma de una llave de los amuletos puestos
func suma(llave: String) -> float:
	var total := 0.0
	for amuleto: InventoryItemData in puestos + ropa.values():
		if amuleto and amuleto.amuleto.has(llave):
			var v: Variant = amuleto.amuleto[llave]
			total += float(v) if not v is bool else (1.0 if v else 0.0)
	return total


func vida_extra() -> int:
	return roundi(suma("vida"))


func factor_fuerza() -> float:
	return 1.0 + suma("fuerza") + estampitas["fuerza"] * ESTAMPITA_FUERZA


# Las botas: "aguante" en fracciones (0.3 = el aguante de los especiales se llena 30 % mas
# rapido; EstaminaEspecial)
func factor_aguante() -> float:
	return 1.0 + suma("aguante")


func factor_alcance() -> float:
	return 1.0 + suma("alcance")


func factor_pesos() -> float:
	return 1.0 + suma("pesos")


func suerte() -> float:
	return suma("suerte")


func luz() -> bool:
	return suma("luz") > 0.0


# La Corona de cempasuchil (de La Mojiganga): la probabilidad de que un zombi muerto suelte
# petalos que curan PETALOS_CURA (Zombie._morir)
const PETALOS_CURA := 4
const DEFENSA_MAX := 0.6


func petalos() -> float:
	return suma("petalos")


# El Ojo de venado: fraccion del botin que pasa de suelto a bueno (Materiales.botin)
func drops() -> float:
	return suma("drops")


# El Collar de obsidiana: cuanto te cura cada zombi que matas (Zombie._morir)
func cura_zombi() -> int:
	return roundi(suma("cura_zombi"))


# El Collar de la Santa Muerte: si caes, te levantas con LEVANTARSE_VIDA una vez por noche
const LEVANTARSE_VIDA := 0.3


func puede_levantarte() -> bool:
	return suma("levantarse") > 0.0 and not levantado


# Cuanto del golpe te llega: la defensa siempre, lo de noche, lo de turbas (cazadores) y lo de
# los fuertes (cazadores y el jefe) segun quien pega
func factor_recibido(de_noche: bool, de_turba: bool, de_fuerte: bool) -> float:
	# La defensa de amuletos y armadura junta topa en DEFENSA_MAX (nunca inmune)
	var f: float = (1.0 - minf(suma("defensa"), DEFENSA_MAX)) * (1.0 - estampitas["defensa"] * ESTAMPITA_DEFENSA)
	if de_noche:
		f *= 1.0 - suma("noche")
	if de_turba:
		f *= 1.0 - suma("turba")
	if de_fuerte:
		f *= 1.0 - suma("fuertes")
	if buff_activo("defensa"):
		f *= BUFF_DEFENSA
	return maxf(f, RECIBIDO_MIN)


# Una linea para la pagina de habilidades: lo que dan las estampitas usadas
func texto_estampitas() -> String:
	var partes: Array[String] = []
	if estampitas["punto"] > 0:
		partes.append("+%d %s" % [estampitas["punto"], "punto" if estampitas["punto"] == 1 else "puntos"])
	if estampitas["defensa"] > 0:
		partes.append("-%d %% de daño" % roundi(estampitas["defensa"] * ESTAMPITA_DEFENSA * 100.0))
	if estampitas["fuerza"] > 0:
		partes.append("+%d %% de fuerza" % roundi(estampitas["fuerza"] * ESTAMPITA_FUERZA * 100.0))
	return ", ".join(partes)
