extends Node3D

# Dev safehouse: un patio cerrado para probar todo sin caminar el mapa, con los sistemas
# de verdad (MapPuntos, Interiores, Maquinita, Zombis, Ciclo, inventario...), no copias.
# Lo que se agregue al juego va aqui tambien.
#
#   godot --path . scenes/safehouse.tscn
#
# Hasta arriba, un negocio de cada giro; a la izquierda las maquinitas, una en cada estado;
# adelante, un objeto de cada uno (todo lo de resources/productos/); atras, casas modelo. En
# medio cabe la pelea. Las teclas de prueba estan en PAGINAS y se ven con F1 (una pagina a la vez).

const PUNTOS_JSON := "user://puntos_safehouse.json"
const CASAS_JSON := "user://casas_safehouse.json"
const BANQUETAS_JSON := "user://banquetas_safehouse.json"
const BANQUETAS := [[[-44.0, -24.0], [20.0, -24.0], [20.0, 12.0], [-44.0, 12.0], [-44.0, -24.0]]]
const NPC := preload("res://scenes/npc.tscn")
const CAJA_DIALOGO := preload("res://scenes/dialogue_box.tscn")
const SUELO_SHADER := preload("res://shaders/ps1_suelo.gdshader")
const MURO_SHADER := preload("res://shaders/ps1_combined.gdshader")
const BANQUETA := preload("res://textures/map/banqueta.png")
const OBJETOS_DIR := "res://resources/productos/"
const OBJETOS_SUELTOS := ["res://resources/agua_mala.tres", "res://resources/taco_pastor.tres"]

const LADO := 50.0        # medio patio
const MURO_ALTO := 3.0
const FACHADAS_Z := -32.0
const NEGOCIOS_X := -48.0
const SEPARACION := 1.0
# [tipo, giro, nombre, frente, fondo, aire libre]
const NEGOCIOS := [
	["abarrotes", "abarrotes", "Abarrotes", 6.0, 10.0, false],
	["licoreria", "licoreria", "Licoreria", 6.0, 10.0, false],
	["farmacia", "farmacia", "Farmacia", 7.0, 10.0, false],
	["ferreteria", "ferreteria", "Ferreteria", 6.0, 10.0, false],
	["oxxo", "oxxo", "Oxo", 7.0, 10.0, false],
	["taqueria", "taqueria", "Taqueria", 6.5, 10.0, false],
	["purificadora", "purificadora", "Purificadora", 7.0, 10.0, false],
	["gasolinera", "gasolinera", "Perez", 14.0, 16.0, false],
	["punto", "punto", "El punto", 3.0, 2.0, true],
	["puesto_tacos", "puesto_tacos", "Puesto de tacos", 2.6, 1.6, true],
	["puesto", "tejuino", "Tejuino", 2.5, 2.0, true],
	# La de Santa Mugre (mapa en Blender): local de taqueria, interior de tortilleria
	["taqueria", "tortilleria", "Tortilleria", 6.0, 10.0, false],
	# Abarrotes Doña Mary, la tiendita de cochera de Santa Mugre: local de abarrotes, interior de dona_mary
	["abarrotes", "tiendita", "Doña Mary", 6.0, 10.0, false],
	# Las tiendas de los tuneles de La Gotera (la_gotera_favela): un local angosto (la fila llega a la
	# barda del patio) con el interior del tunel
	["abarrotes", "fayuca_tunel", "Fayuca del Túnel", 2.0, 3.0, false],
	["abarrotes", "armas_tunel", "Balas y Veladoras", 2.0, 3.0, false],
]
# Frente y fondo de las casas Urbi (huellas_tiendas.json)
const CASAS := {"urbi_1p_a": Vector2(6.79, 7.37), "urbi_1p_b": Vector2(6.8, 7.37), "urbi_1p_c": Vector2(7.59, 7.37),
	"urbi_2p_a": Vector2(7.5, 6.94), "urbi_2p_b": Vector2(8.42, 6.94), "urbi_2p_c": Vector2(8.58, 6.94)}
const CASAS_Z := 41.0
const COLORES := ["#e05a47", "#f2994a", "#f2c94c", "#7cc06a", "#4aa3df", "#b07cc6"]
const MAQUINAS_X := -46.0
const MAQUINAS_Z := [-14.0, -9.0, -4.0]
const MAQUINAS_NOMBRES := ["Normal", "Sin monedas", "Segura"]
const OBJETOS_ORIGEN := Vector2(-14.0, 18.0)
const OBJETOS_COLUMNAS := 10
const OBJETOS_PASO := 3.0
const ZOMBI_DISTANCIA := 8.0
const DETERIOROS := [0.0, 0.4, 0.8]
# Tambos con fuego y un poste con chispas como los del mapa (MapAlumbrado), que aqui no hay calles
const MapAlumbrado := preload("res://scripts/map/MapAlumbrado.gd")
const EFECTOS_EN := Vector3(40.0, 0.0, 16.0)
# Tazos y habilidades (Tazos.gd)
const BOLSA_TAZO := "res://resources/productos/takis_tazo.tres"
const PUNTOS_PRUEBA := 5
const POSTE_ALTO := 5.0
const DINERO := 500
const DANO_PRUEBA := 20
const REFUGIO_EN := Vector3(30.0, 0.0, -10.0)
const TABLAS_PRUEBA := "res://resources/productos/tablas.tres"
const DANO_TINACO := 100
const TURBA_PRUEBA := 12
const PIEZA_PRUEBA_EN := Vector3(14.0, 0.0, 6.0)
## Los puntos de la mafia (M7) en fila junto a la barda oriente, en el orden de la cadena: el de cada uno da la caja
## para el siguiente
const PUNTOS_MAFIA := ["El Punto", "punto LA PALMIRA", "punto ARROYO SECO", "punto ARROYUELO", "punto REAL DEL MONTE",
		"punto HACIENDAS DE SAN JOSE", "punto PARQUES DEL BOSQUE", "punto BAHIA DE BANDERA 2575", "punto EL MANTE"]
const PUNTOS_MAFIA_X := 46.0
const PUNTOS_MAFIA_Z := -36.0
const PUNTOS_MAFIA_PASO := 9.0
const CHATARRA_EN := [Vector3(17.0, 0.0, 6.0), Vector3(19.5, 0.0, 6.0)]
const MATERIALES_PRUEBA := 5   # de cada material comun y especial con Shift+P
const CANGURERA := "res://resources/productos/cangurera.tres"
const YONKE_EN := Vector3(-36.0, 0.0, 14.0)
const PANZON_DISTANCIA := 18.0   # m enfrente donde sale con Shift+J
const SALTABARDAS_DISTANCIA := 16.0   # m enfrente donde sale con Shift+G
const BOTIN_DISTANCIA := 5.0   # m enfrente a los que salen las cajitas con Shift+Z
# La estela de los golpes (EstelaBarrido.estilo): la 8 prende o apaga la del protagonista
const ESTELA := preload("res://scripts/EstelaBarrido.gd")
# El panel de F1, por paginas (en 640x480 todo junto tapaba la pantalla): F1 pasa a la
# siguiente y despues de la ultima lo esconde. `efectos`: si muestra el estado de F2-F9, 9, 0 y 8
const PAGINAS := [
	{"titulo": "Básico", "efectos": false, "texto": """Tab inventario · M mapa · U todas las piezas
Clic o F pegar · clic der. bloquear · Alt + WASD rodar
S pegando o con pistola: retroceder
Botón de en medio: verte de frente
V dron · N siguiente atardecer/amanecer
H curar · J -%d de vida · P +$100 · Shift+8 caja de diálogo de prueba
Y vaciar inventario (sin machete pegas a puñetazos)
C crear personaje · K deterioro
F12 reiniciar todo · F10 ir al mapa · F11 giro WASD (favela)
Shift+F10 Santa Mugre: la reja falla al anochecer (evento)
Ctrl+F10 las cañerías del arroyo (crías: solo sal o fuego)"""},
	{"titulo": "Pelea", "efectos": true, "texto": """1 2 machete / pistola · R recargar
2 otra vez: Tinaquera, Matraca, Chicharra (recógelas del piso)
9 golpe a tiempo (córtalo cuando gruñe) / sin aturdir
8 estela del protagonista (su mejora) / la de siempre
7 cargado: deja apretado y suelta = tajo, 2.5x
6 en el aire: giro; con Shift, clavado
Cada especial gasta 1/3 de aguante · Shift+7 aguante infinito
Shift+1 2 3 maquinita: normal, sin monedas, segura
Alt+. El Sótano: permiso y +50 fichas (flecha junto a tu casa)
Ctrl+J un golpe fuerte te avienta (vuelas, azotas y te levantas)
Alt+Y solo el marro: combo pesado, lento, avienta al zombi"""},
	{"titulo": "Zombis", "efectos": true, "texto": """Z zombi · B turba (Ctrl+B: llenar la libreta, Shift+B: borrarla) · X quitar · F8 jefe
T zombis solos de noche
0 caminan en enjambre / en fila como antes
G tablas · Shift+G Saltabardas · Shift+J Panzón · L -100 al tinaco (refugio a la derecha)
Shift+X La Mojiganga (catrina gigante, ya despierta)
, soltar 80 lombrices enfrente (hornea unos segundos)
Shift+L la Madre del Cárcamo con sus crías · Shift+, explosión
. pelea contra la cucarrata (3 fases; otra vez . = de nuevo)
Shift+. el pterodáctilo de Juárez (8 m; aire y piso)
Ctrl+. el Simi bailador (7 m; sus zombis bailan con él: Z o T para traerle)
3 sal / molotov (otra vez 3 cambia; botella vacía + gasolinera + trapo = molotov)"""},
	{"titulo": "Efectos y tazos", "efectos": true, "texto": """F2-F7 efectos de pixel (propuestas, abajo)
F9 efectos nuevos (tambos y chispas: a la derecha)
O bolsa especial de Takis · Shift+O forzar rareza
I +5 puntos · Shift+I todos los tazos
H/T en el inventario: habilidades y álbum"""},
	{"titulo": "Taller y botín", "efectos": false, "texto": """Shift+P cangurera y +5 de cada material (B en el inventario: tiliches)
Shift+U armaduras y botas (Equipo: Q/E en el inventario) · X usa el bolsillo de buff (Shift+X sigue siendo la Mojiganga)
Shift+Z cajitas de botín y monedas enfrente
Yonke a la izquierda (V adentro: vitrina; la última pestaña es el cambalache) · niño de los tazos junto
Shift+K las piezas de tier I (para mejorarlas) · Ctrl+L trofeos · Shift+Y olvidar el taller
Chatarra junto al pedazo de mapa · L en el inventario: libreta"""},
	{"titulo": "Noches sin fin", "efectos": false, "texto": """Ctrl+H ir a la víspera del siguiente hito (luego N)
Ctrl+O el tazo holo del siguiente hito, con su show
Ctrl+Y tirar tu bolsa enfrente (de noche: lider y guardias)
Ctrl+G guardar · Ctrl+Shift+G cargar lo guardado
Ctrl+K dos botellas vacías para la capilla (la Parroquia, junto al Sótano)
6 / 7 giro y tajo (en el mapa los dan los tazos)"""},
]
# Shift+F10: llegas a Santa Mugre EVENTO_ANTES s antes del fin del dia (oscurece a la mitad de la transicion de 30 s:
# unos 15 s despues de llegar); COLONIA_CICLO es el dia y la noche del Ciclo de scenes/mapa.tscn
const EVENTO_ANTES := 30.0
const COLONIA_CICLO := [480.0, 360.0]
const PANEL_ANCHO := 380.0     # px de 640: deja libre la mira y al personaje
const LOMBRICES_ENFRENTE := 8.0
const CUCARRATA_ENFRENTE := 15.0   # mide 2 m de alto y ~7 de largo
const LOMBRICES_CAJA := Vector3(32.0, 5.0, 32.0)
# Una tecla por lugar de EfectosPixel, en este orden
const EFECTOS_TECLAS := [KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7]
const EFECTOS_LUGARES := ["golpe", "impacto", "herido", "muerte", "amanecer", "recoger"]

var _jugador: Player
var _lombrices: EnjambreLombrices
var _madre: MadreCarcamo
var _cucarrata: JefeCucarrata
var _barra_cucarrata: BarraCucarrata
var _ptero: JefePtero
var _barra_ptero: BarraPtero
var _simi: JefeSimi
var _barra_simi: BarraSimi
var _barra_madre: BarraMadre
var _barra_catrina: BarraCatrina
var _zombis: Zombis
var _ciclo: Ciclo
var _salud: Node
var _cartera: Node
var _inventario: Node
var _maquinas: Array[Maquinita] = []
var _objetos: Node3D
var _panel: CanvasLayer
var _pagina := -1               # -1 = panel escondido
var _dialogo: DialogueBox
var _titulo: Label
var _ayuda: Label
var _estado: Label
var _efectos: Label
var _deterioro := 2
# Modo carrera: el refugio del test de economia (sin extras de dev, con HUD/flecha/todo en pesos)
@export var modo_carrera := false
var _hud_carrera: CanvasLayer
var _flecha_carrera: Area3D
var _refugio: Refugio
var _partida: Partida


func _enter_tree() -> void:
	# Antes del _ready de Casas y Puntos, que leen estos archivos
	_guardar(PUNTOS_JSON, {"puntos": _puntos()})
	_guardar(CASAS_JSON, {"casas": _casas()})
	_guardar(BANQUETAS_JSON, {"banquetas": BANQUETAS})


func _puntos() -> Array:
	var puntos := []
	var x := NEGOCIOS_X
	# En la carrera el punto es la tienda de mejoras; el safehouse de desarrollo no cambia.
	var lista := NEGOCIOS
	if modo_carrera:
		lista = NEGOCIOS.duplicate(true)
		for i in lista.size():
			if lista[i][1] == "punto":
				lista[i][1] = "mejoras"
	for i in lista.size():
		var n: Array = lista[i]
		var p := {"tipo": n[0], "giro": n[1], "nombre": n[2], "x": x + n[3] / 2.0, "z": FACHADAS_Z - n[4] / 2.0,
			"rotacion_y": 0.0, "ancho": n[3], "fondo": n[4], "pisos": 1, "interactivo": true, "aire_libre": n[5],
			"origen": "safehouse/%d" % i}
		# La tienda de abarrotes se ve con el estilo de la favela (cortina de lona, letrero pintado)
		if n[1] == "abarrotes":
			p["favela"] = true
			p["sin_gente"] = true
		puntos.append(p)
		x += n[3] + SEPARACION
	return puntos


func _casas() -> Array:
	var casas := []
	var x := -24.0
	var i := 0
	for modelo: String in CASAS:
		var medida: Vector2 = CASAS[modelo]
		casas.append({"modelo": modelo, "x": x + medida.x / 2.0, "z": CASAS_Z, "rotacion_y": PI, "ancho": medida.x, "fondo": medida.y,
			"pisos": 1 if modelo.contains("1p") else 2, "color": COLORES[i], "colonia": ""})
		x += medida.x
		i += 1
	return casas


func _guardar(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


func _ready() -> void:
	Player.golpe_cargado = true
	Player.giro_aereo = true
	Player.estocada_aerea = true
	_jugador = get_node("Player")
	# Para probar sin cambiar el personaje guardado: -- --protagonista=N (Personaje.PROTAGONISTAS)
	# y --estela=N (EstelaBarrido.Estilo)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--protagonista="):
			get_node("/root/Personaje").protagonista = int(arg.trim_prefix("--protagonista="))
			_jugador.aplicar_personaje()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--estela="):
			ESTELA.estilo = int(arg.trim_prefix("--estela="))
	_zombis = get_node("Zombis")
	# -- --catrina: La Mojiganga de una vez (como Shift+X), para probar el modelo sin tocar teclas;
	# con -- --salir=<s> imprime como va y sale
	if "--catrina" in OS.get_cmdline_user_args():
		_probar_catrina.call_deferred()
	_ciclo = get_node("Ciclo")
	_salud = get_node("/root/Salud")
	_cartera = get_node("/root/Cartera")
	_inventario = get_node("/root/Inventory")
	if not modo_carrera:
		_cartera.pesos = DINERO
	_patio()
	if modo_carrera:
		# El refugio del test: quieto, de dia y sin zombis; el jugador compra y sale por la flecha
		_zombis.espontaneos = false
		_zombis.set_physics_process(false)
		_ciclo.process_mode = Node.PROCESS_MODE_DISABLED
		_carrera()
		return
	_poner_maquinas()
	_objetos = Node3D.new()
	_objetos.name = "Objetos"
	add_child(_objetos)
	_poner_objetos()
	var npc := NPC.instantiate()
	npc.set("dialogue", "Aquí se prueba de todo, joven.")
	npc.set("nombre", "Doña Chuy")
	npc.set("modelo", Civiles.al_azar())
	npc.position = Vector3(10.0, 0.0, -14.0)
	add_child(npc)
	_refugio = Refugio.new()
	_refugio.name = "Refugio"
	_refugio.position = REFUGIO_EN
	add_child(_refugio)
	_partida = Partida.new()
	_partida.name = "Partida"
	_partida.zombis_path = _zombis.get_path()
	_partida.supervivencia_path = get_node("Supervivencia").get_path()
	_partida.refugio_path = _refugio.get_path()
	_partida.piezas_en_el_mapa = false
	_partida.habilidades_de_tazos = false
	# Uno por mision (Misiones.ARCHIVOS) y el ultimo para el nino de los tazos
	var vecinos: Array[Vector3] = [Vector3(-14.0, 0.0, 2.0), Vector3(-8.0, 0.0, 2.0), Vector3(-2.0, 0.0, 2.0), Vector3(4.0, 0.0, 2.0), Vector3(10.0, 0.0, 2.0), Vector3(16.0, 0.0, 2.0), Vector3(22.0, 0.0, 2.0), Vector3(28.0, 0.0, 2.0), Vector3(34.0, 0.0, 2.0), Vector3(-22.0, 0.0, 10.0), Vector3(-14.0, 0.0, 10.0), Vector3(-6.0, 0.0, 10.0), Vector3(2.0, 0.0, 10.0), Vector3(10.0, 0.0, 10.0), Vector3(18.0, 0.0, 10.0), Vector3(-38.0, 0.0, 10.0), Vector3(-30.0, 0.0, 10.0), Vector3(26.0, 0.0, 10.0), Vector3(34.0, 0.0, 10.0), Vector3(-22.0, 0.0, 2.0), Vector3(-30.0, 0.0, 2.0), Vector3(-38.0, 0.0, 2.0), Vector3(-46.0, 0.0, 10.0), Vector3(-46.0, 0.0, 2.0)]
	var puntos_mafia := {}
	for i in PUNTOS_MAFIA.size():
		puntos_mafia[PUNTOS_MAFIA[i]] = Vector3(PUNTOS_MAFIA_X, 0.0, PUNTOS_MAFIA_Z + i * PUNTOS_MAFIA_PASO)
	_partida.misiones_config = {"puntos_path": PUNTOS_JSON, "casas_path": CASAS_JSON, "vecinos_fijos": vecinos,
			"perro_fijo": Vector3(38.0, 0.0, 20.0), "puntos_fijos": puntos_mafia}
	add_child(_partida)
	_poner_pieza_prueba()
	_poner_templo()
	var gente := Gente.new()
	gente.name = "Gente"
	gente.banquetas_path = BANQUETAS_JSON
	gente.puntos_path = PUNTOS_JSON
	add_child(gente)
	# Los cuicos de dia (M7b): con la caja de la mafia te disparan
	var cuicos := Cuicos.new()
	cuicos.name = "Cuicos"
	cuicos.banquetas_path = BANQUETAS_JSON
	add_child(cuicos)
	# Drops raros (S5): tres escondites en las orillas del patio, dos con algo cada dia
	var drops := DropsRaros.new()
	drops.name = "DropsRaros"
	drops.fijos = [Vector2(-40.0, 38.0), Vector2(40.0, 38.0), Vector2(46.0, 20.0)] as Array[Vector2]
	drops.por_dia = 2
	add_child(drops)
	_letrero("NEGOCIOS", Vector3(-10.0, 6.0, FACHADAS_Z))
	_letrero("MAQUINITAS", Vector3(MAQUINAS_X, 4.5, -9.0))
	_letrero("OBJETOS", Vector3(0.0, 3.0, OBJETOS_ORIGEN.y - 3.0))
	_letrero("CASAS", Vector3(0.0, 9.0, CASAS_Z))
	_efectos_demo()
	# El taller de La Chava (YonkeMapa.gd), con su barda de lamina porque aqui no hay baldio
	var yonke := YonkeMapa.new()
	yonke.name = "Yonke"
	yonke.position = YONKE_EN
	yonke.con_barda = true
	yonke.puntos_path = get_node("Puntos").get_path()
	add_child(yonke)
	# Palomas (scripts/mapa/Palomas.gd, las de la plaza de Santa Mugre): se espantan si pasas corriendo
	var palomas := Palomas.new()
	palomas.name = "Palomas"
	palomas.tam = Vector2(8.0, 8.0)
	palomas.position = Vector3(14.0, 0.0, 6.0)
	add_child(palomas)
	_armar_panel()


# --- Modo carrera: el refugio del test de economia ---

func _carrera() -> void:
	var pruebas := get_node_or_null("/root/Pruebas")
	if pruebas == null:
		return
	if not pruebas.es_carrera():
		pruebas.nueva_carrera()
	var mejoras := get_node_or_null("/root/Mejoras")
	if mejoras:
		mejoras.activo = true
		mejoras.aplicar_en_jugador(_jugador)
	_salud.reiniciar()
	_armar_hud_carrera()
	_poner_flecha_noche()


# Lo que se ve en el refugio: noche, dinero, buffs y controles
func _armar_hud_carrera() -> void:
	_hud_carrera = CanvasLayer.new()
	_hud_carrera.layer = 4
	add_child(_hud_carrera)
	var fondo := ColorRect.new()
	fondo.color = Color(0.0, 0.0, 0.0, 0.45)
	fondo.position = Vector2(8.0, 8.0)
	fondo.size = Vector2(260.0, 66.0)
	_hud_carrera.add_child(fondo)
	var texto := Label.new()
	texto.name = "Texto"
	texto.position = Vector2(12.0, 10.0)
	texto.add_theme_font_size_override("font_size", 15)
	texto.add_theme_color_override("font_color", Color(1.0, 0.85, 0.1))
	texto.add_theme_color_override("font_outline_color", Color.BLACK)
	texto.add_theme_constant_override("outline_size", 4)
	_hud_carrera.add_child(texto)
	var indicaciones := Label.new()
	indicaciones.text = "C: personaje · Esc: salir · flecha amarilla: empezar la noche"
	indicaciones.position = Vector2(12.0, 50.0)
	indicaciones.add_theme_font_size_override("font_size", 11)
	indicaciones.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	indicaciones.add_theme_color_override("font_outline_color", Color.BLACK)
	indicaciones.add_theme_constant_override("outline_size", 3)
	_hud_carrera.add_child(indicaciones)
	_actualizar_hud_carrera()
	if _cartera:
		_cartera.cambio.connect(_actualizar_hud_carrera)
	var pruebas := get_node_or_null("/root/Pruebas")
	if pruebas:
		pruebas.cambio.connect(_actualizar_hud_carrera)
	var mejoras := get_node_or_null("/root/Mejoras")
	if mejoras:
		mejoras.cambio.connect(_actualizar_hud_carrera)


func _actualizar_hud_carrera() -> void:
	if _hud_carrera == null:
		return
	var pruebas := get_node_or_null("/root/Pruebas")
	var mejoras := get_node_or_null("/root/Mejoras")
	var texto := _hud_carrera.get_node_or_null("Texto") as Label
	if texto == null:
		return
	var buffs := []
	if mejoras:
		for id in mejoras.buffs:
			buffs.append(mejoras.dato(id).get("nombre", id))
	texto.text = "REFUGIO · Noche %d\n$%d · C: personaje%s" % [
		pruebas.noche if pruebas else 1,
		_cartera.pesos if _cartera else 0,
		("\nBuffs: " + ", ".join(buffs)) if not buffs.is_empty() else "",
	]


# La flecha amarilla que inicia la noche (la misma de las tiendas)
func _poner_flecha_noche() -> void:
	_flecha_carrera = Area3D.new()
	_flecha_carrera.name = "FlechaNoche"
	_flecha_carrera.position = Vector3(0.0, 0.5, 14.0)
	_flecha_carrera.collision_layer = 0
	_flecha_carrera.collision_mask = 1
	add_child(_flecha_carrera)
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 1.0
	forma.shape = esfera
	_flecha_carrera.add_child(forma)
	_flecha_carrera.add_child(MapPuntos.flecha())
	var letrero := Label3D.new()
	letrero.text = "NOCHE"
	letrero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	letrero.pixel_size = 0.012
	letrero.modulate = Color(1.0, 0.85, 0.1)
	letrero.position = Vector3(0.0, 2.2, 0.0)
	_flecha_carrera.add_child(letrero)
	_flecha_carrera.body_entered.connect(_al_pisar_flecha)


func _al_pisar_flecha(body: Node3D) -> void:
	if not (body is Player):
		return
	var pruebas := get_node_or_null("/root/Pruebas")
	if pruebas:
		pruebas.empezar_noche()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file("res://scenes/defensa_tinaco.tscn")


func _salir_carrera() -> void:
	var pruebas := get_node_or_null("/root/Pruebas")
	if pruebas:
		pruebas.cerrar()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/inicio.tscn")


# La parroquia de Santa Mugre (scenes/casas/templo.tscn) junto a la casa y el Sotano: el padre Chuy
# y la capilla (F3, Templo.gd), de dia como en la colonia
func _poner_templo() -> void:
	var templo: Node = load("res://scripts/interiores/CasaPropia.gd").new()
	templo.name = "Templo"
	templo.set("escena", load("res://scenes/casas/templo.tscn"))
	templo.set("player_path", _jugador.get_path())
	templo.set("zombis_path", _zombis.get_path())
	templo.set("flecha_en", Vector3(-9.0, 0.0, 40.2))
	templo.set("calle_giro", PI)
	templo.set("nombre", "Parroquia (capilla)")
	templo.set("abierto", "dia")
	templo.set("texto_cerrado", "El portón está cerrado. El padre abre al amanecer.")
	add_child(templo)


func _poner_pieza_prueba() -> void:
	var pieza := PiezaMapa.new()
	pieza.position = PIEZA_PRUEBA_EN
	add_child(pieza)
	# Y unos montones de chatarra para el taller (Chatarra.gd)
	for monton in get_tree().get_nodes_in_group("chatarra"):
		monton.queue_free()
	for en: Vector3 in CHATARRA_EN:
		var monton := Chatarra.new()
		monton.position = en
		add_child(monton)


# --- El patio ---

func _patio() -> void:
	var piso := StaticBody3D.new()
	piso.name = "Piso"
	add_child(piso)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(LADO * 2.0, 1.0, LADO * 2.0)
	forma.shape = caja
	forma.position.y = -0.5
	piso.add_child(forma)
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * LADO * 2.0
	var malla := MeshInstance3D.new()
	malla.mesh = plano
	malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SUELO_SHADER
	material.set_shader_parameter("albedo_texture", BANQUETA)
	material.set_shader_parameter("tile_size", 2.0)
	material.set_shader_parameter("jitter_enabled", false)
	material.set_shader_parameter("wobble_enabled", false)
	material.set_shader_parameter("affine_enabled", false)
	malla.material_override = material
	piso.add_child(malla)
	var muro := ShaderMaterial.new()
	muro.shader = MURO_SHADER
	muro.set_shader_parameter("tint", Color(0.42, 0.44, 0.48))
	muro.set_shader_parameter("deterioro_modo", 2)
	muro.set_shader_parameter("jitter_enabled", false)
	muro.set_shader_parameter("wobble_enabled", false)
	muro.set_shader_parameter("affine_enabled", false)
	for lado in [Vector3(0.0, 0.0, -1.0), Vector3(0.0, 0.0, 1.0), Vector3(-1.0, 0.0, 0.0), Vector3(1.0, 0.0, 0.0)]:
		var medida := Vector3(LADO * 2.0 + 2.0, MURO_ALTO, 1.0) if lado.x == 0.0 else Vector3(1.0, MURO_ALTO, LADO * 2.0 + 2.0)
		_muro(medida, lado * (LADO + 0.5) + Vector3.UP * MURO_ALTO / 2.0, muro)


func _muro(medida: Vector3, donde: Vector3, material: Material) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.position = donde
	add_child(cuerpo)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = medida
	forma.shape = caja
	cuerpo.add_child(forma)
	var malla := MeshInstance3D.new()
	var cubo := BoxMesh.new()
	cubo.size = medida
	malla.mesh = cubo
	malla.material_override = material
	cuerpo.add_child(malla)


# Dos tambos y un poste que echa chispas, armados con lo mismo que el mapa
func _efectos_demo() -> void:
	var tambos: Array[Transform3D] = [Transform3D(Basis.IDENTITY, EFECTOS_EN), Transform3D(Basis.IDENTITY, EFECTOS_EN + Vector3(2.5, 0.0, 1.5))]
	var cuerpo := StaticBody3D.new()
	add_child(cuerpo)
	for tambo in tambos:
		cuerpo.add_child(MapAlumbrado.colision_tambo(tambo))
	for nodo in MapAlumbrado.armar_tambos(tambos, 0.0):
		add_child(nodo)
	var poste := Vector3(EFECTOS_EN.x + 6.0, 0.0, EFECTOS_EN.z)
	var material := ShaderMaterial.new()
	material.shader = MURO_SHADER
	material.set_shader_parameter("tint", Color(0.34, 0.35, 0.36))
	material.set_shader_parameter("jitter_enabled", false)
	material.set_shader_parameter("wobble_enabled", false)
	material.set_shader_parameter("affine_enabled", false)
	_muro(Vector3(0.2, POSTE_ALTO, 0.2), poste + Vector3.UP * POSTE_ALTO / 2.0, material)
	var chispas: Array[Vector3] = [poste + Vector3.UP * (POSTE_ALTO - 0.3)]
	var nodo := MapAlumbrado.armar_chispas(chispas, 0.0)
	if nodo:
		add_child(nodo)
	_letrero("EFECTOS", EFECTOS_EN + Vector3(3.0, 4.0, 0.0))


func _letrero(texto: String, donde: Vector3, tamano := 0.02) -> void:
	var label := Label3D.new()
	label.text = texto
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = tamano
	label.modulate = Color(1.0, 0.85, 0.1)
	label.position = donde
	add_child(label)


# --- Maquinitas: una de cada estado ---

func _poner_maquinas() -> void:
	for i in MAQUINAS_Z.size():
		var maquina := Maquinita.new()
		maquina.name = "Maquinita%d" % i
		maquina.id = "safehouse/maquinita/%d" % i
		maquina.position = Vector3(MAQUINAS_X, 0.0, MAQUINAS_Z[i])
		maquina.rotation.y = PI / 2.0
		add_child(maquina)
		_maquinas.append(maquina)
		_letrero(MAQUINAS_NOMBRES[i], maquina.position + Vector3.UP * 2.5, 0.008)
	_reiniciar_maquinas()


func _reiniciar_maquinas() -> void:
	for i in _maquinas.size():
		_poner_estado(_maquinas[i], i)


func _poner_estado(maquina: Maquinita, estado: int) -> void:
	maquina.placa.segura = estado == Tragamonedas.Estado.SEGURA
	maquina.placa.caja_monedas_interna = 5 if estado == Tragamonedas.Estado.SIN_MONEDAS else Tragamonedas.CAJA_INICIAL
	maquina.mostrar_estado(maquina.placa.estado())


func _maquina_cercana() -> Maquinita:
	var mejor: Maquinita = null
	for maquina in _maquinas:
		if mejor == null or maquina.global_position.distance_squared_to(_jugador.global_position) < mejor.global_position.distance_squared_to(_jugador.global_position):
			mejor = maquina
	return mejor


# --- Objetos: uno de cada uno, y lo nuevo sale solo ---

func _poner_objetos() -> void:
	for hijo in _objetos.get_children():
		hijo.free()
	var rutas: Array = OBJETOS_SUELTOS.duplicate()
	for archivo in ResourceLoader.list_directory(OBJETOS_DIR):
		if archivo.ends_with(".tres"):
			rutas.append(OBJETOS_DIR + archivo)
	for i in rutas.size():
		var objeto: Node3D = load("res://scripts/WorldItem.gd").new()
		objeto.set("item_data", load(rutas[i]))
		objeto.position = Vector3(OBJETOS_ORIGEN.x + (i % OBJETOS_COLUMNAS) * OBJETOS_PASO, 0.5, OBJETOS_ORIGEN.y + (i / OBJETOS_COLUMNAS) * OBJETOS_PASO)
		_objetos.add_child(objeto)


# --- Teclas de prueba ---

func _exit_tree() -> void:
	ESTELA.estilo = ESTELA.Estilo.NORMAL
	get_node("/root/Personaje").mejora_estela = false


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var tecla: int = event.physical_keycode
	if modo_carrera:
		if tecla == KEY_C:
			_crear_personaje()
		elif tecla == KEY_ESCAPE:
			_salir_carrera()
		return
	if tecla == KEY_F1:
		_pagina += 1
		if _pagina >= PAGINAS.size():
			_pagina = -1
		_mostrar_pagina()
		return
	# En una tienda, en una maquinita o volando estas teclas son de ellos
	if not (_jugador.can_process() and _jugador.is_physics_processing()):
		return
	if event.ctrl_pressed and _tecla_noches(tecla, event.shift_pressed):
		get_viewport().set_input_as_handled()
		return
	match tecla:
		KEY_Z when event.shift_pressed:
			# Una cajita de cada color y monedas, enfrente (CajaBotin.gd)
			var frente := -_jugador.frijol.global_transform.basis.z
			frente.y = 0.0
			CajaBotin.soltar(self, _jugador.global_position + frente.normalized() * BOTIN_DISTANCIA + Vector3.UP,
				{"lata": 1, "varilla": 1, "cobalto_84": 1, "plata_taxco": 1}, 6)
		KEY_Z:
			_zombi()
		KEY_X when event.shift_pressed:
			# La Mojiganga a 18 m enfrente, despierta (scripts/catrina/Catrina.gd)
			var enfrente_c := -_jugador.frijol.global_transform.basis.z
			enfrente_c.y = 0.0
			_soltar_catrina(_jugador.global_position + enfrente_c.normalized() * PANZON_DISTANCIA)
		KEY_X:
			_zombis.limpiar()
		KEY_T:
			_zombis.set_physics_process(not _zombis.is_physics_processing())
		KEY_H:
			_salud.vida = _salud.vida_max
		KEY_J when event.ctrl_pressed:
			# Un golpe fuerte desde enfrente (como la patada del Simi): sales volando (Player._salir_volando)
			var frente_g := -_jugador.frijol.global_transform.basis.z
			_jugador.recibir_dano(1, _jugador.global_position + frente_g, 3.0)
		KEY_J when event.shift_pressed:
			# El Panzon a 18 m enfrente: ruge, embiste, avienta losas (Panzon.gd)
			var enfrente_p := -_jugador.frijol.global_transform.basis.z
			enfrente_p.y = 0.0
			_zombis.aparecer_panzon(_jugador.global_position + enfrente_p.normalized() * PANZON_DISTANCIA)
		KEY_J:
			_salud.vida -= DANO_PRUEBA
		KEY_P:
			# Shift: materiales para el taller (Tiliches.gd), sin trofeos
			if event.shift_pressed:
				# Los tiliches van en la cangurera: se la pone si no la trae
				if _inventario.cangurera == null:
					_inventario.add_item(load(CANGURERA))
				for id: String in Materiales.LISTA:
					if not Materiales.es_trofeo(id):
						Tiliches.dar(id, MATERIALES_PRUEBA, false)
			else:
				_cartera.pesos += 100
		KEY_Y when event.alt_pressed:
			# Solo el marro: el combo pesado, lento y con knockback (Player.PESADO)
			_inventario.vaciar()
			_inventario.add_item(load("res://resources/taller/marro.tres"))
		KEY_Y when event.shift_pressed:
			# El taller se olvida de ti: lo hecho y la vitrina
			Taller.olvidar()
			Tiliches.vaciar_vitrina()
		KEY_K when event.shift_pressed:
			# Las piezas de tier I de cada linea (las armas a la mochila, la ropa a Equipo), para
			# probar las mejoras del taller
			for id: String in Recetas.LISTA:
				if Recetas.dato(id)["tier"] == 1 and Recetas.dato(id)["linea"] != Recetas.AMULETOS:
					_inventario.add_item(Recetas.objeto(id))
		KEY_L when event.ctrl_pressed:
			for id: String in Materiales.de_clase(Materiales.Clase.TROFEO):
				Tiliches.dar(id, 3, false)
		KEY_Y:
			_inventario.vaciar()
			_inventario.cangurera = null
			_inventario.inventory_changed.emit()
		KEY_B:
			# Ctrl+B: llenar la libreta del Nocturno; Shift+B: olvidarla (para volver a descubrirla)
			if event.ctrl_pressed:
				get_node("/root/Libreta").llenar()
			elif event.shift_pressed:
				get_node("/root/Libreta").olvidar()
			else:
				_zombis.aparecer_turba(TURBA_PRUEBA)
		KEY_U when event.shift_pressed:
			# Las ocho piezas de armadura y botas (resources/equipo/), para la pestaña Equipo
			for archivo in DirAccess.get_files_at("res://resources/equipo/"):
				if archivo.ends_with(".tres") or archivo.ends_with(".tres.remap"):
					_inventario.add_item(load("res://resources/equipo/" + archivo.trim_suffix(".remap")))
		KEY_U:
			for zona in ZonasMapa.cuantas():
				PiezasMapa.dar(zona)
		KEY_G when event.shift_pressed:
			# Un Saltabardas a 16 m enfrente: grita, salta y se te sube (machaca golpe o brinco)
			var enfrente := -_jugador.frijol.global_transform.basis.z
			enfrente.y = 0.0
			_zombis.aparecer_saltabardas(_jugador.global_position + enfrente.normalized() * SALTABARDAS_DISTANCIA)
		KEY_G:
			_inventario.add_item(load(TABLAS_PRUEBA))
		KEY_L:
			if event.shift_pressed:
				_soltar_madre()
			else:
				_refugio.recibir_golpe(DANO_TINACO)
		KEY_1, KEY_2, KEY_3:
			# Sin Shift, 1-5 cambian de arma (Player._tecla_arma)
			if event.shift_pressed:
				_poner_estado(_maquina_cercana(), tecla - KEY_1)
		KEY_K:
			_deterioro = wrapi(_deterioro + 1, 0, DETERIOROS.size())
			Deterioro.configurar(DETERIOROS[_deterioro], 150.0)
		KEY_F12:
			_reiniciar()
		KEY_C:
			_crear_personaje()
		KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7:
			_zombis.efectos.cambiar(EFECTOS_LUGARES[EFECTOS_TECLAS.find(tecla)])
			_mostrar_efectos()
		KEY_F11:
			_jugador.giro_con_wasd = not _jugador.giro_con_wasd
		KEY_F8:
			var frente := -_jugador.frijol.global_transform.basis.z
			frente.y = 0.0
			_zombis.aparecer_jefe(_jugador.global_position + frente.normalized() * ZOMBI_DISTANCIA * 2.0)
		KEY_F9:
			EfectosPixel.poner_extras(not EfectosPixel.extras)
			_mostrar_efectos()
		KEY_9:
			Player.pelea_a_tiempo = not Player.pelea_a_tiempo
			_mostrar_efectos()
		KEY_0:
			Zombie.enjambre = not Zombie.enjambre
			_mostrar_efectos()
		KEY_8 when event.shift_pressed:
			# La caja de dialogo sola (DialogueBox), con sus lineas de prueba
			if _dialogo == null:
				_dialogo = CAJA_DIALOGO.instantiate()
				add_child(_dialogo)
			_dialogo.decir(DialogueBox.PRUEBA, "Doña Chuy", null, 1.15)
		KEY_8:
			# Prende o apaga la estela del protagonista (su mejora, Personaje.ESTELAS)
			var personaje := get_node("/root/Personaje")
			personaje.mejora_estela = not personaje.mejora_estela
			ESTELA.estilo = personaje.estela()
			_mostrar_efectos()
		KEY_6:
			# El giro y la estocada en el aire juntos (en la campana van por separado)
			Player.giro_aereo = not Player.giro_aereo
			Player.estocada_aerea = Player.giro_aereo
			_mostrar_efectos()
		KEY_7:
			# Shift+7: aguante infinito, para probar los especiales sin la barra (EstaminaEspecial)
			if event.shift_pressed:
				_jugador.estamina.infinita = not _jugador.estamina.infinita
			else:
				Player.golpe_cargado = not Player.golpe_cargado
			_mostrar_efectos()
		KEY_O:
			if event.shift_pressed:
				Tazos.rareza_forzada = wrapi(Tazos.rareza_forzada + 1, -1, TazoData.Rareza.size())
			else:
				_inventario.add_item(load(BOLSA_TAZO))
		KEY_I:
			# Shift: uno de cada tazo que falte, para ver el album lleno y los premios de serie
			if event.shift_pressed:
				for tazo: TazoData in Tazos.todos:
					if not Tazos.coleccion.has(tazo.id):
						Tazos.dar_tazo(tazo)
			else:
				Tazos.dar_puntos(PUNTOS_PRUEBA)
		KEY_PERIOD:
			if event.alt_pressed:
				# El Sotano (scripts/sotano/): el permiso de los Gotera y fichas para probar
				var fichas := get_node_or_null("/root/Fichas")
				if fichas:
					fichas.permiso = 1
					fichas.fichas += 50
			elif event.ctrl_pressed:
				_simi_bailador()
			elif event.shift_pressed:
				_pterodactilo()
			else:
				_cucarrata_pare()
		KEY_COMMA:
			if event.shift_pressed:
				EnjambreLombrices.explotar_en_mira(get_tree(), get_viewport())
			else:
				_soltar_lombrices()
		KEY_F10 when event.ctrl_pressed:
			# Las cañerías del arroyo como desde el mapa (PasoJefe): al salir o desmayarte vuelves aqui
			get_viewport().set_input_as_handled()
			PasoJefe.entrar(self, "res://scenes/tuneles.tscn")
			return
		KEY_F10 when event.shift_pressed:
			# El evento de la reja (F1): a Santa Mugre poco antes de anochecer, con la reja ya abierta y que falle seguro
			get_viewport().set_input_as_handled()
			Misiones.guardias_reja = maxi(Misiones.guardias_reja, 1)
			Misiones.reja_enfriamiento = 0
			Misiones.reja_forzar = true
			var hora: float = (COLONIA_CICLO[0] - EVENTO_ANTES) / (COLONIA_CICLO[0] + COLONIA_CICLO[1])
			PasoColonia.ir_a(self, PasoColonia.MAPA_COLONIA, "poniente", hora, "santa_mugre")
			return
		KEY_F10:
			# Al cambiar de escena este nodo ya no tiene viewport
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/map_test.tscn")
			return
		_:
			return
	get_viewport().set_input_as_handled()


# Las teclas de la noche sin fin (con Ctrl; pagina "Noches sin fin"). Regresa si la uso
func _tecla_noches(tecla: int, shift: bool) -> bool:
	var noches := get_node("/root/Noches")
	match tecla:
		KEY_H:
			# La noche antes del siguiente hito: la N lleva a esa noche
			for hito: HitoNoche in noches.tabla.hitos:
				if hito.noche > noches.noche + 1:
					noches.noche = hito.noche - 1
					_partida.noche = noches.noche
					print("Safehouse: noche %d, el siguiente anochecer es el hito de la %d" % [noches.noche, hito.noche])
					return true
			noches.noche += 1
			_partida.noche = noches.noche
		KEY_O:
			for hito: HitoNoche in noches.tabla.hitos:
				if not noches.hitos_dados.has(hito.noche):
					noches.hitos_dados[hito.noche] = true
					var tazo: TazoData = noches.dar_premio(hito)
					if tazo:
						_revelar_tazo(tazo)
					return true
		KEY_Y:
			_partida.soltar_bolsa_aqui()
		KEY_K:
			# Para probar la capilla (Templo.gd): envases que el padre Chuy recibe
			for i in 2:
				_inventario.add_item(load("res://resources/productos/botella_vacia.tres"))
		KEY_G:
			var guardado := get_node("/root/Guardado")
			if shift:
				var escena: String = guardado.cargar()
				if escena != "":
					get_tree().change_scene_to_file(escena)
			else:
				print("Safehouse: guardado %s" % guardado.guardar(true))
		_:
			return false
	return true


func _revelar_tazo(tazo: TazoData) -> void:
	get_tree().paused = true
	var show := TazoRevelacion.abrir(get_tree().root, tazo, false, Tazos.ultima_serie)
	await show.termino
	get_tree().paused = false


# La misma pantalla de Jugar, con el juego en pausa; al cerrarla ya eres el nuevo
func _crear_personaje() -> void:
	_jugador.detener()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var capa := CanvasLayer.new()
	capa.layer = 20
	add_child(capa)
	var creador: Control = load("res://scripts/CreadorPersonaje.gd").new()
	capa.add_child(creador)
	var cerrar := func() -> void:
		capa.queue_free()
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_jugador.reanudar()
		_jugador.aplicar_personaje()
	creador.connect("listo", cerrar)
	creador.connect("volver", cerrar)


# La pelea contra la cucarrata (scripts/cucarrata/JefeCucarrata.gd) CUCARRATA_ENFRENTE m enfrente,
# con su barra: tres fases (camina y muerde, pare crias, vuela y pica). Otra vez . la empieza de nuevo
func _cucarrata_pare() -> void:
	if _cucarrata != null and is_instance_valid(_cucarrata):
		_cucarrata.queue_free()
	for cria in get_tree().get_nodes_in_group("lombrices"):
		if cria is CriaCucarrata:
			cria.queue_free()
	_cucarrata = JefeCucarrata.new()
	add_child(_cucarrata)
	var frente := -_jugador.frijol.global_transform.basis.z
	frente.y = 0.0
	frente = frente.normalized()
	# Un poco de lado: justo enfrente la tapa tu cuerpo desde la camara
	var donde := _jugador.global_position + frente * CUCARRATA_ENFRENTE + frente.cross(Vector3.UP) * 4.0
	donde.y = 0.0
	_cucarrata.global_position = donde
	_cucarrata.look_at(donde - frente, Vector3.UP)   # la cabeza (-Z) hacia ti
	if _barra_cucarrata == null:
		_barra_cucarrata = BarraCucarrata.new()
		add_child(_barra_cucarrata)
	_barra_cucarrata.jefe = _cucarrata


# El pterodactilo de Juarez (scripts/ptero/JefePtero.gd) 25 m enfrente, ya despierto: despega y empieza
# en el aire. Anda en un circulo de 40 m alrededor de donde estabas. Otra vez Shift+. = de nuevo
func _pterodactilo() -> void:
	if _ptero != null and is_instance_valid(_ptero):
		_ptero.queue_free()
	var frente := -_jugador.frijol.global_transform.basis.z
	frente.y = 0.0
	frente = frente.normalized()
	_ptero = JefePtero.new()
	_ptero.centro = Vector3(_jugador.global_position.x, 0.0, _jugador.global_position.z)
	_ptero.radio = 40.0
	_ptero.piso = 0.0
	add_child(_ptero)
	var donde := _jugador.global_position + frente * 25.0
	_ptero.global_position = Vector3(donde.x, _ptero.piso, donde.z)
	_ptero.look_at(_ptero.global_position - frente, Vector3.UP)
	if _barra_ptero == null:
		_barra_ptero = BarraPtero.new()
		add_child(_barra_ptero)
	_barra_ptero.jefe = _ptero
	_ptero.despertar()


# El Simi bailador (scripts/simi/JefeSimi.gd) 30 m enfrente, ya peleando: los zombis que haya (Z, o
# T para que salgan solos de noche) van a bailar con el. Otra vez Ctrl+. = de nuevo
func _simi_bailador() -> void:
	if _simi != null and is_instance_valid(_simi):
		_simi.queue_free()
	var frente := -_jugador.frijol.global_transform.basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var donde := _jugador.global_position + frente * 30.0
	_simi = JefeSimi.new()
	_simi.centro = Vector3(donde.x, 0.0, donde.z)
	_simi.radio = 40.0
	_simi.piso = 0.0
	add_child(_simi)
	_simi.global_position = _simi.centro
	_simi.rotation.y = atan2(-frente.x, -frente.z)
	if _barra_simi == null:
		_barra_simi = BarraSimi.new()
		add_child(_barra_simi)
	_barra_simi.jefe = _simi
	_simi.empezar()


# Un enjambre de lombrices (scripts/lombrices/) LOMBRICES_ENFRENTE m enfrente, en el piso
func _soltar_lombrices() -> void:
	if _lombrices == null:
		_lombrices = EnjambreLombrices.new()
		_lombrices.hornear_al_entrar = false
		_lombrices.caja = LOMBRICES_CAJA
		add_child(_lombrices)
	var frente := -_jugador.frijol.global_transform.basis.z
	frente.y = 0.0
	var donde := _jugador.global_position + frente.normalized() * LOMBRICES_ENFRENTE
	donde.y = 0.0
	_lombrices.global_position = donde
	# Solas (,): sin Madre, en fase 3 para ver todo; Shift+L la vuelve a conectar
	if _lombrices.horneado.is_connected(_armar_madre):
		_lombrices.horneado.disconnect(_armar_madre)
	if _madre:
		_madre.visible = false
		_madre.set_physics_process(false)
	_lombrices.fase = 3
	_lombrices.soltar(donde)


# La Madre del Carcamo (MadreCarcamo.gd) bajo el piso donde se sueltan las crias; sin charco,
# se esconde en el piso. Con ella el enjambre arranca en fase 1
func _soltar_madre() -> void:
	_soltar_lombrices()
	if not _lombrices.horneado.is_connected(_armar_madre):
		_lombrices.horneado.connect(_armar_madre)


func _armar_madre() -> void:
	if _madre == null:
		_madre = MadreCarcamo.new()
		_madre.enjambre = _lombrices
		add_child(_madre)
		_barra_madre = BarraMadre.new()
		_barra_madre.madre = _madre
		_barra_madre.enjambre = _lombrices
		add_child(_barra_madre)
		_madre.muerta.connect(_lombrices.disolver)
	_madre.charco = _lombrices.global_position
	_madre.reiniciar()
	_madre.set_physics_process(true)


func _probar_catrina() -> void:
	var enfrente := -_jugador.frijol.global_transform.basis.z
	enfrente.y = 0.0
	_soltar_catrina(_jugador.global_position + enfrente.normalized() * PANZON_DISTANCIA)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--salir="):
			await get_tree().create_timer(float(arg.trim_prefix("--salir="))).timeout
			for catrina in get_tree().get_nodes_in_group("catrina"):
				print("Safehouse: Catrina viva, estado %d, vida %d, modelo %s" % [catrina.estado, catrina.vida(),
					"Blender" if catrina.get("_provisional") == null else "provisional"])
			get_tree().quit()


func _soltar_catrina(lugar: Vector3) -> void:
	for vieja in get_tree().get_nodes_in_group("catrina"):
		vieja._quitar()
	var catrina := Catrina.new()
	catrina.jugador = _jugador
	catrina.zombis = _zombis
	catrina.dormida = false
	add_child(catrina)
	catrina.global_position = Vector3(lugar.x, 0.0, lugar.z)
	catrina.rotation.y = atan2(-(_jugador.global_position.x - lugar.x), -(_jugador.global_position.z - lugar.z))
	if _barra_catrina == null:
		_barra_catrina = BarraCatrina.new()
		add_child(_barra_catrina)
	_barra_catrina.catrina = catrina


func _zombi() -> void:
	var frente := -_jugador.frijol.global_transform.basis.z
	frente.y = 0.0
	var donde := _jugador.global_position + frente.normalized() * ZOMBI_DISTANCIA
	_zombis.sacar(Vector3(donde.x, 0.1, donde.z), false)


func _reiniciar() -> void:
	_zombis.limpiar()
	_zombis.set_physics_process(true)
	_salud.reiniciar()
	_cartera.pesos = DINERO
	_inventario.reiniciar()
	_zombis.noches = 0
	_zombis.director.reiniciar()
	_partida.reiniciar()
	PiezasMapa.reiniciar()
	Misiones.reiniciar()
	# El safehouse prueba todo: sin la cadena del tutorial
	Misiones.sin_tutorial = true
	Tazos.reiniciar()
	Tiliches.reiniciar()
	Bonos.reiniciar()
	for pieza in get_tree().get_nodes_in_group("piezas_mapa"):
		pieza.queue_free()
	_poner_pieza_prueba()
	for bolsa in get_tree().get_nodes_in_group("bolsa_muerte"):
		bolsa.queue_free()
	_reiniciar_maquinas()
	_poner_objetos()
	_ciclo._tiempo = _ciclo.inicio


# --- Lo que se ve encima ---

func _armar_panel() -> void:
	_panel = CanvasLayer.new()
	_panel.name = "Panel"
	_panel.layer = 7
	# Arranca oculto (JJ): F1 lo muestra
	_panel.visible = false
	add_child(_panel)
	var fondo := PanelContainer.new()
	# Debajo de la barra de vida (Supervivencia)
	fondo.position = Vector2(6.0, 26.0)
	# Con el raton capturado el cursor esta en el centro: si el panel llega ahi se comia el
	# mirar y el pegar
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caja := StyleBoxFlat.new()
	caja.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	caja.set_content_margin_all(6.0)
	fondo.add_theme_stylebox_override("panel", caja)
	_panel.add_child(fondo)
	fondo.custom_minimum_size.x = PANEL_ANCHO
	var columna := VBoxContainer.new()
	fondo.add_child(columna)
	_titulo = _renglon(columna, Color(0.6, 0.9, 1.0))
	_ayuda = _renglon(columna, Color.WHITE)
	_efectos = _renglon(columna, Color(0.8, 0.8, 0.8))
	_mostrar_efectos()
	_estado = _renglon(columna, Color(1.0, 0.85, 0.1))
	_mostrar_pagina()


# Un texto del panel: angosto, y lo largo baja de renglon en vez de ensanchar el panel
func _renglon(columna: VBoxContainer, color: Color) -> Label:
	var texto := Label.new()
	texto.add_theme_font_size_override("font_size", 11)
	texto.add_theme_color_override("font_color", color)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size.x = PANEL_ANCHO
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columna.add_child(texto)
	return texto


func _mostrar_pagina() -> void:
	_panel.visible = _pagina >= 0
	if _pagina < 0:
		return
	var pagina: Dictionary = PAGINAS[_pagina]
	_titulo.text = "DEV SAFEHOUSE · %s (%d/%d) · F1 siguiente" % [pagina.titulo, _pagina + 1, PAGINAS.size()]
	_ayuda.text = pagina.texto % DANO_PRUEBA if _pagina == 0 else pagina.texto
	_efectos.visible = pagina.efectos
	_mostrar_efectos()
	# El panel no se encoge solo al pasar a una pagina mas corta
	_panel.get_child(0).size = Vector2.ZERO


# El estado de las teclas que cambian algo, solo las de la pagina abierta
func _mostrar_efectos() -> void:
	if _efectos == null:
		return
	var renglones := PackedStringArray()
	match _pagina:
		1:
			renglones.append("9 pelea: " + ("golpe a tiempo" if Player.pelea_a_tiempo else "sin aturdir"))
			renglones.append("8 estela: %d %s" % [ESTELA.estilo, ESTELA.NOMBRES[ESTELA.estilo]])
			renglones.append("7 cargado: %s · 6 giro: %s" % ["sí" if Player.golpe_cargado else "no", "sí" if Player.giro_aereo else "no"])
			renglones.append("Shift+7 aguante: " + ("infinito" if _jugador.estamina.infinita else "se gasta"))
		2:
			renglones.append("0 zombis: " + ("enjambre" if Zombie.enjambre else "en fila (como antes)"))
		3:
			for i in EFECTOS_LUGARES.size():
				var lugar: String = EFECTOS_LUGARES[i]
				renglones.append("F%d %s: %s" % [i + 2, lugar, _zombis.efectos.nombre_variante(lugar)])
			renglones.append("F9 efectos nuevos: " + ("prendidos" if EfectosPixel.extras else "apagados"))
	_efectos.text = "
".join(renglones)


func _process(_delta: float) -> void:
	if _panel == null or not _panel.visible:
		return
	var zombis := 0
	for z in get_tree().get_nodes_in_group("zombis"):
		if z.get("estado") != Zombie.Estado.MUERTO:
			zombis += 1
	_estado.text = "Vida %d/%d · $%d · Objetos %d/%d · %s · Zombis %d%s · Director %s %.2f · Deterioro %.1f" % [
		_salud.vida, _salud.vida_max, _cartera.pesos, _inventario.get_item_count(), _inventario.capacidad(),
		"Noche" if _ciclo.es_noche() else "Dia", zombis, "" if _zombis.is_physics_processing() else " (no salen solos)",
		_zombis.director.nombre_fase(), _zombis.director.intensidad, DETERIOROS[_deterioro]] \
		+ "\nTazos %d/%d · Puntos %d libres de %d · Bolsas: %s" % [Tazos.distintos().size(), Tazos.todos.size(), Tazos.libres(), Tazos.puntos,
		"al azar" if Tazos.rareza_forzada < 0 else TazoData.RAREZAS[Tazos.rareza_forzada]]
