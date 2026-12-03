class_name Materiales

# Los tiliches: los materiales del taller (El Yonke de La Chava; docs/items.md 4.2, JJ 2026-11-25).
# Van a los Tiliches (Tiliches.gd), no al inventario.
#   - COMUN: cuatro familias, una por espacio de equipo (arma, armadura, botas, amuletos), en tres
#     niveles (suelto, bueno, fino). Los sueltan los zombis; el cambalache de La Chava sube de nivel
#     (CAMBALACHE sueltos = 1 bueno, CAMBALACHE buenos = 1 fino), asi lo del inicio sirve hasta el final.
#   - ESPECIAL: la Plata de Taxco (se compra en el punto; la piden las recetas de tier III).
#   - TROFEO: los de las hazanas y de los jefes. Se quedan entre partidas (la vitrina).
#
# No nombra autoloads: Zombie.gd, que lo usa, lo cargan scripts de tools/.

enum Clase { COMUN, ESPECIAL, TROFEO }
const FAMILIAS := ["Metal", "Tela", "Hule", "Amuleto"]
const ESPACIOS := ["Arma", "Armadura", "Botas", "Amuletos"]   # para que es cada familia
const METAL := 0
const TELA := 1
const HULE := 2
const AMULETO := 3
const NIVELES := ["Suelto", "Bueno", "Fino"]
const ICONOS := "res://textures/materiales/%s.png"   # 16 x 16, de tools/taller/iconos.gd

# Lo que suelta un zombi que matas (botin), igual todo el juego. Probabilidades de 0 a 1
const SUELTA := 0.75           # que suelte un material, de una familia al azar...
const BUENO := 0.09            # ...y de que nivel: 90 % suelto, 9 % bueno, 1 % fino
const FINO := 0.01
const TIRADAS_CAZADOR := 2     # los cazadores (y jefes) sueltan dos veces
const CHATARRA := Vector2i(2, 4)    # sueltos en un monton de chatarra
const CAMBALACHE := 3          # de un nivel para uno del siguiente

# id -> nombre, descripcion, clase, familia (-1 si no es comun), nivel (0-2; -1)
const LISTA := {
	"lata": { "nombre": "Lata", "descripcion": "Una lata aplastada. Lámina es lámina.", "clase": Clase.COMUN, "familia": METAL, "nivel": 0 },
	"varilla": { "nombre": "Varilla", "descripcion": "Un pedazo de varilla de construcción.", "clase": Clase.COMUN, "familia": METAL, "nivel": 1 },
	"cobalto_84": { "nombre": "Cobalto 84", "descripcion": "Fierro azul que brilla. Nadie dice de dónde sale.", "clase": Clase.COMUN, "familia": METAL, "nivel": 2 },
	"hilacha": { "nombre": "Hilacha", "descripcion": "Hilos sueltos de alguna camisa.", "clase": Clase.COMUN, "familia": TELA, "nivel": 0 },
	"tela": { "nombre": "Tela", "descripcion": "Un pedazo de tela entero. Casi limpio.", "clase": Clase.COMUN, "familia": TELA, "nivel": 1 },
	"cuero": { "nombre": "Cuero", "descripcion": "Cuero de verdad, de chamarra o de cinto.", "clase": Clase.COMUN, "familia": TELA, "nivel": 2 },
	"liga": { "nombre": "Liga", "descripcion": "Una liga de las de amarrar billetes.", "clase": Clase.COMUN, "familia": HULE, "nivel": 0 },
	"hule": { "nombre": "Hule", "descripcion": "Un pedazo de hule grueso, de manguera o de tapete.", "clase": Clase.COMUN, "familia": HULE, "nivel": 1 },
	"llanta": { "nombre": "Llanta", "descripcion": "Un cacho de llanta. Aguanta lo que le echen.", "clase": Clase.COMUN, "familia": HULE, "nivel": 2 },
	"frijol_rojo": { "nombre": "Frijol rojo", "descripcion": "Un frijol rojo de los de la suerte.", "clase": Clase.COMUN, "familia": AMULETO, "nivel": 0 },
	"obsidiana": { "nombre": "Obsidiana", "descripcion": "Piedra negra de las de antes. Corta.", "clase": Clase.COMUN, "familia": AMULETO, "nivel": 1 },
	"cuarzo": { "nombre": "Cuarzo", "descripcion": "Un cuarzo transparente. La Chava dice que cura.", "clase": Clase.COMUN, "familia": AMULETO, "nivel": 2 },
	"plata_taxco": { "nombre": "Plata de Taxco", "descripcion": "Plata de verdad. Solo la venden en el punto.", "clase": Clase.ESPECIAL, "familia": -1, "nivel": -1 },
	"marca_cazador": { "nombre": "Marca de cazador", "descripcion": "Trofeo: mataste a un cazador.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"ojo_turba": { "nombre": "Ojo de turba", "descripcion": "Trofeo: mataste a cinco cazadores en diez segundos.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"tapa_tinaco": { "nombre": "Tapa del tinaco", "descripcion": "Trofeo: pasaste una noche sin que le pegaran al tinaco.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"diente_jefe": { "nombre": "Diente del jefe", "descripcion": "Trofeo: mataste al garrafonero.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"chancla_oro": { "nombre": "Chancla de oro", "descripcion": "Trofeo: mataste a uno sin arma, a puro chanclazo y puño.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"casco_gela": { "nombre": "Casco de GelA", "descripcion": "Trofeo: el casco de un zombi con uniforme de GelA.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"escama_madre": { "nombre": "Escama de la Madre", "descripcion": "Trofeo: una placa del lomo de la Madre del Cárcamo.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
	"corona_flores": { "nombre": "Corona de flores", "descripcion": "Trofeo: la corona de la Mojiganga, cuando la venciste.", "clase": Clase.TROFEO, "familia": -1, "nivel": -1 },
}

# Los tiliches de antes del 2026-12-02 (seis familias) -> el de ahora, para partidas guardadas.
# Los que no estan aqui (Lumbre, Agua, los especiales viejos, Ceniza, Cobalto) se pierden
const VIEJOS := {
	"rebaba": "lata", "tuerca": "varilla", "engrane": "cobalto_84", "trapo": "tela",
	"alambrito": "liga", "cable": "hule", "cobre": "llanta",
	"pabilo": "frijol_rojo", "veladora": "obsidiana", "agua_bendita": "cuarzo",
	"varilla_corta": "varilla", "varilla_84": "cobalto_84",
}


# El id de ahora de un tilich guardado (o "" si ya no existe)
static func actual(id: String) -> String:
	if LISTA.has(id):
		return id
	return VIEJOS.get(id, "")


static func dato(id: String) -> Dictionary:
	return LISTA.get(id, {})


static func nombre(id: String) -> String:
	return dato(id).get("nombre", id)


static func es_trofeo(id: String) -> bool:
	return dato(id).get("clase", -1) == Clase.TROFEO


static func icono(id: String) -> Texture2D:
	var ruta := ICONOS % id
	return load(ruta) if ResourceLoader.exists(ruta) else null


# El comun de esa familia y nivel
static func comun(familia: int, nivel: int) -> String:
	for id: String in LISTA:
		if LISTA[id]["familia"] == familia and LISTA[id]["nivel"] == nivel:
			return id
	return ""


static func de_clase(clase: Clase) -> Array[String]:
	var ids: Array[String] = []
	for id: String in LISTA:
		if LISTA[id]["clase"] == clase:
			ids.append(id)
	return ids


# Lo que suelta un zombi: id -> cuantos. El botin es igual todo el juego (zona y noche ya no
# cuentan; se quedan en la firma porque los llaman de varios lados). `mejor`: fraccion que pasa de
# suelto a bueno (el Ojo de venado, Bonos "drops")
static func botin(_zona: float, _de_noche: bool, cazador: bool, mejor := 0.0) -> Dictionary:
	var sale := {}
	for i in (TIRADAS_CAZADOR if cazador else 1):
		if randf() < SUELTA:
			_sumar(sale, comun(randi() % FAMILIAS.size(), nivel_al_azar(mejor)))
	return sale


# 0, 1 o 2: 90 % suelto, 9 % bueno, 1 % fino (con `mejor`, menos suelto y mas bueno)
static func nivel_al_azar(mejor := 0.0) -> int:
	var r := randf()
	if r < FINO:
		return 2
	if r < FINO + BUENO + mejor:
		return 1
	return 0


# Un monton de chatarra en la calle: unos sueltos
static func chatarra() -> Dictionary:
	var sale := {}
	for i in randi_range(CHATARRA.x, CHATARRA.y):
		_sumar(sale, comun(randi() % FAMILIAS.size(), 0))
	return sale


static func _sumar(sale: Dictionary, id: String) -> void:
	if id != "":
		sale[id] = sale.get(id, 0) + 1
