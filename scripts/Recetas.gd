class_name Recetas

# Lo que hace La Chava en su yonke (Taller.gd): 24 piezas en cinco lineas que se mejoran por tiers
# (docs/items.md 4.2, JJ 2026-11-25). Una sola formula (TIERS): mucho de la familia de la pieza
# (principal) y poco de otra (secundaria, la del mango, la hebilla o el hilo), del nivel del tier.
# El tier anterior es la llave del siguiente: la pieza II pide la I (y se la queda), la III la II...
# No hay juegos, umbrales ni planos. Los amuletos no se mejoran: cada uno se hace solo.
#
# `tres`: el InventoryItemData que da. Las armas van a la mochila; la armadura y las botas a
# Equipo (Bonos.juntar_ropa); los amuletos a la mochila (se ponen desde ahi o desde Equipo).

const LINEAS := ["Filo", "Pesadas", "Armadura", "Botas", "Amuletos"]
const AMULETOS := 4                 # la linea de los amuletos (sin pieza anterior)

# tier -> nivel de los tiliches (Materiales.NIVELES), cuantos de la principal y de la secundaria,
# pesos y si pide Plata de Taxco. El IV ademas pide su trofeo (LISTA "trofeo")
const TIERS := {
	1: { "nivel": 0, "principal": 4, "secundaria": 2, "pesos": 30, "plata": 0 },
	2: { "nivel": 1, "principal": 4, "secundaria": 2, "pesos": 80, "plata": 0 },
	3: { "nivel": 2, "principal": 4, "secundaria": 2, "pesos": 150, "plata": 1 },
	4: { "nivel": 2, "principal": 3, "secundaria": 2, "pesos": 300, "plata": 0 },
}

const M := Materiales.METAL
const T := Materiales.TELA
const H := Materiales.HULE
const A := Materiales.AMULETO

# id -> linea, tier, tres, principal y secundaria (familias de Materiales), trofeo (tier IV) y la
# pieza anterior (id de esta lista; los amuletos no tienen)
const LISTA := {
	# --- Filo (rapido): metal ---
	"machete": { "linea": 0, "tier": 1, "tres": "res://resources/productos/machete.tres", "principal": M, "secundaria": T },
	"machete_reforzado": { "linea": 0, "tier": 2, "tres": "res://resources/productos/machete_reforzado.tres", "principal": M, "secundaria": H, "anterior": "machete" },
	"machete_canero": { "linea": 0, "tier": 3, "tres": "res://resources/taller/machete_canero.tres", "principal": M, "secundaria": T, "anterior": "machete_reforzado" },
	"macheton_84": { "linea": 0, "tier": 4, "tres": "res://resources/taller/macheton_84.tres", "principal": M, "secundaria": A, "trofeo": "escama_madre", "anterior": "machete_canero" },
	# --- Pesadas (empujan, lentas): metal ---
	"tubo": { "linea": 1, "tier": 1, "tres": "res://resources/taller/tubo.tres", "principal": M, "secundaria": H },
	"marro": { "linea": 1, "tier": 2, "tres": "res://resources/taller/marro.tres", "principal": M, "secundaria": T, "anterior": "tubo" },
	"bate_puas": { "linea": 1, "tier": 3, "tres": "res://resources/taller/bate_puas.tres", "principal": M, "secundaria": H, "anterior": "marro" },
	"femur_cobalto": { "linea": 1, "tier": 4, "tres": "res://resources/taller/femur_cobalto.tres", "principal": M, "secundaria": A, "trofeo": "corona_flores", "anterior": "bate_puas" },
	# --- Armadura: tela ---
	"coderas_rodilleras": { "linea": 2, "tier": 1, "tres": "res://resources/equipo/coderas_rodilleras.tres", "principal": T, "secundaria": H },
	"faja": { "linea": 2, "tier": 2, "tres": "res://resources/equipo/faja.tres", "principal": T, "secundaria": M, "anterior": "coderas_rodilleras" },
	"chaleco_llanta": { "linea": 2, "tier": 3, "tres": "res://resources/equipo/chaleco_llanta.tres", "principal": T, "secundaria": H, "anterior": "faja" },
	"chamarra_machetes": { "linea": 2, "tier": 4, "tres": "res://resources/equipo/chamarra_machetes.tres", "principal": T, "secundaria": M, "trofeo": "tapa_tinaco", "anterior": "chaleco_llanta" },
	# --- Botas: hule ---
	"tenis_tianguis": { "linea": 3, "tier": 1, "tres": "res://resources/equipo/tenis_tianguis.tres", "principal": H, "secundaria": T },
	"botas_obra": { "linea": 3, "tier": 2, "tres": "res://resources/equipo/botas_obra.tres", "principal": H, "secundaria": T, "anterior": "tenis_tianguis" },
	"botas_casquillo": { "linea": 3, "tier": 3, "tres": "res://resources/equipo/botas_casquillo.tres", "principal": H, "secundaria": M, "anterior": "botas_obra" },
	"botas_84": { "linea": 3, "tier": 4, "tres": "res://resources/equipo/botas_84.tres", "principal": H, "secundaria": M, "trofeo": "ojo_turba", "anterior": "botas_casquillo" },
	# --- Amuletos: frijol rojo, obsidiana o cuarzo segun el tier ---
	"escapulario": { "linea": 4, "tier": 1, "tres": "res://resources/taller/escapulario.tres", "principal": A, "secundaria": T },
	"ojo_venado": { "linea": 4, "tier": 1, "tres": "res://resources/taller/ojo_venado.tres", "principal": A, "secundaria": T },
	"collar_obsidiana": { "linea": 4, "tier": 2, "tres": "res://resources/taller/collar_obsidiana.tres", "principal": A, "secundaria": T },
	"medalla_virgen": { "linea": 4, "tier": 2, "tres": "res://resources/taller/medalla_virgen.tres", "principal": A, "secundaria": M },
	"medalla_san_judas": { "linea": 4, "tier": 3, "tres": "res://resources/taller/medalla_san_judas.tres", "principal": A, "secundaria": M },
	"pulsera_san_benito": { "linea": 4, "tier": 3, "tres": "res://resources/taller/pulsera_san_benito.tres", "principal": A, "secundaria": T },
	"liston_virgen": { "linea": 4, "tier": 4, "tres": "res://resources/taller/liston_virgen.tres", "principal": A, "secundaria": T, "trofeo": "marca_cazador" },
	"collar_santa_muerte": { "linea": 4, "tier": 4, "tres": "res://resources/taller/collar_santa_muerte.tres", "principal": A, "secundaria": M, "trofeo": "casco_gela" },
}


static func dato(id: String) -> Dictionary:
	return LISTA.get(id, {})


# Las de una linea, de tier I a IV (como estan arriba)
static func de_linea(linea: int) -> Array[String]:
	var ids: Array[String] = []
	for id: String in LISTA:
		if LISTA[id]["linea"] == linea:
			ids.append(id)
	return ids


# Los tiliches que pide: id -> cuantos (la principal, la secundaria, la plata y el trofeo)
static func materiales(id: String) -> Dictionary:
	var receta := dato(id)
	if receta.is_empty():
		return {}
	var tier: Dictionary = TIERS[receta["tier"]]
	var pide := {}
	_sumar(pide, Materiales.comun(receta["principal"], tier["nivel"]), tier["principal"])
	_sumar(pide, Materiales.comun(receta["secundaria"], tier["nivel"]), tier["secundaria"])
	if tier["plata"] > 0:
		_sumar(pide, "plata_taxco", tier["plata"])
	if receta.has("trofeo"):
		_sumar(pide, receta["trofeo"], 1)
	return pide


static func pesos(id: String) -> int:
	var receta := dato(id)
	return TIERS[receta["tier"]]["pesos"] if not receta.is_empty() else 0


static func objeto(id: String) -> InventoryItemData:
	var ruta: String = dato(id).get("tres", "")
	return load(ruta) if ruta != "" and ResourceLoader.exists(ruta) else null


# La pieza del tier anterior que se queda La Chava (null en el tier I y en los amuletos)
static func anterior(id: String) -> InventoryItemData:
	var antes: String = dato(id).get("anterior", "")
	return objeto(antes) if antes != "" else null


static func nombre(id: String) -> String:
	var o := objeto(id)
	return o.item_name if o else id


static func tier_romano(id: String) -> String:
	return ["", "I", "II", "III", "IV"][dato(id).get("tier", 0)]


static func _sumar(pide: Dictionary, id: String, n: int) -> void:
	if id != "" and n > 0:
		pide[id] = pide.get(id, 0) + n
