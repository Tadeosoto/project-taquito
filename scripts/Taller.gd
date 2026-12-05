extends Node

# Autoload `Taller`: el yonke de La Chava (docs/items.md 4.2). Hacer una pieza (Recetas.gd) gasta
# tiliches (Tiliches.gd), pesos (Cartera) y la pieza del tier anterior, que La Chava se queda.
# El cambalache sube tiliches de nivel: Materiales.CAMBALACHE de uno = 1 del siguiente, de la misma
# familia, todo lo que alcance de un jalon. Recuerda que piezas has hecho (`hechos`, solo para la
# marca "hecho" de la lista) en taller.cfg del slot (Ranuras), seccion "taller", entre partidas; la vitrina de
# trofeos la guarda Tiliches.gd en el mismo archivo.

signal cambio

const ARCHIVO := "taller.cfg"   # en la carpeta del slot (Ranuras)
const SECCION := "taller"

var hechos := {}     # id de receta -> veces que la hiciste


func _ready() -> void:
	recargar()


# Otro slot (Guardado.usar_ranura)
func recargar() -> void:
	hechos = {}
	var cfg := ConfigFile.new()
	if cfg.load(Ranuras.ruta(ARCHIVO)) != OK:
		return
	# Solo las que siguen en la lista (las del taller viejo de seis juegos ya no cuentan)
	var guardados: Dictionary = cfg.get_value(SECCION, "hechos", {})
	for id: String in guardados:
		if Recetas.LISTA.has(id):
			hechos[id] = guardados[id]


func _guardar() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Ranuras.ruta(ARCHIVO))   # la vitrina se queda
	cfg.set_value(SECCION, "hechos", hechos)
	if cfg.has_section_key(SECCION, "planos"):
		cfg.erase_section_key(SECCION, "planos")
	cfg.save(Ranuras.ruta(ARCHIVO))


# Lo que cobra La Chava por hacerla. Regateo (Tazos.gd) le baja como a todo lo que se paga
# en pesos; el tono de piel no entra aqui (eso es de las tiendas, Interior._factor)
func costo(id: String) -> int:
	# La pieza que te pide una mision (los tenis del yonke en el tutorial): La Chava te la hace gratis
	var misiones := get_node_or_null("/root/Misiones")
	var tres := String(Recetas.dato(id).get("tres", ""))
	if misiones and tres != "" and misiones.falta_para_misiones(load(tres)) > 0:
		return 0
	var tazos := get_node_or_null("/root/Tazos")
	return roundi(Recetas.pesos(id) * (tazos.factor_precio() if tazos else 1.0))


# Si traes la pieza: en la mochila, o la armadura y las botas en Equipo
func tiene_pieza(item: InventoryItemData) -> bool:
	if item == null:
		return true
	return _lugar_en_mochila(item) >= 0 or get_node("/root/Bonos").tiene_ropa(item)


# Por que no se puede hacer, o "" si se puede: "anterior", "materiales", "pesos", "lleno", "cangurera"
func por_que_no(id: String) -> String:
	if Recetas.dato(id).is_empty():
		return "materiales"
	var antes := Recetas.anterior(id)
	if not tiene_pieza(antes):
		return "anterior"
	var tiliches := get_node("/root/Tiliches")
	if not tiliches.puede_guardar():
		return "cangurera"
	if not tiliches.alcanza(Recetas.materiales(id)):
		return "materiales"
	if get_node("/root/Cartera").pesos < costo(id):
		return "pesos"
	# La anterior en la mochila deja su lugar; la ropa nunca ocupa
	var item := Recetas.objeto(id)
	var libera := antes != null and _lugar_en_mochila(antes) >= 0
	if item and item.ropa == "" and not libera and not get_node("/root/Inventory").cabe(item):
		return "lleno"
	return ""


# La hace: gasta tiliches, pesos y la pieza anterior, y da la nueva. Regresa lo mismo que por_que_no
func hacer(id: String) -> String:
	var razon := por_que_no(id)
	if razon != "":
		return razon
	get_node("/root/Tiliches").gastar(Recetas.materiales(id))
	get_node("/root/Cartera").pesos -= costo(id)
	_quitar_pieza(Recetas.anterior(id))
	# Armadura y botas: Inventory.add_item las junta en Equipo (y te las pone si va vacio el lugar)
	get_node("/root/Inventory").add_item(Recetas.objeto(id))
	hechos[id] = hechos.get(id, 0) + 1
	_guardar()
	cambio.emit()
	return ""


# El cambalache: todos los de esa familia y nivel que alcancen pasan al siguiente nivel.
# Regresa cuantos del siguiente salieron (0 si no alcanzo o ya es fino)
func cambalache(familia: int, nivel: int) -> int:
	if nivel < 0 or nivel >= Materiales.NIVELES.size() - 1:
		return 0
	var tiliches := get_node("/root/Tiliches")
	var de := Materiales.comun(familia, nivel)
	var a := Materiales.comun(familia, nivel + 1)
	var salen: int = tiliches.cuantos(de) / Materiales.CAMBALACHE
	if salen <= 0 or not tiliches.puede_guardar():
		return 0
	tiliches.gastar({de: salen * Materiales.CAMBALACHE})
	tiliches.dar(a, salen, false)
	cambio.emit()
	return salen


# Se olvida de lo hecho (tecla de prueba del safehouse). Al reiniciar la partida NO se llama
func olvidar() -> void:
	hechos.clear()
	_guardar()
	cambio.emit()


func _lugar_en_mochila(item: InventoryItemData) -> int:
	var inventario := get_node("/root/Inventory")
	for i in inventario.get_item_count():
		var otro: InventoryItemData = inventario.get_item(i)
		if otro == item or (item.resource_path != "" and otro and otro.resource_path == item.resource_path):
			return i
	return -1


func _quitar_pieza(item: InventoryItemData) -> void:
	if item == null:
		return
	var i := _lugar_en_mochila(item)
	if i >= 0:
		get_node("/root/Inventory").remove_item(i)
	else:
		get_node("/root/Bonos").soltar_ropa(item)
