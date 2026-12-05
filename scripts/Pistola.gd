extends Node

# La pistola del jugador (Player.gd la crea como hija). 1/2 (arma_1/arma_2) o RB (cambiar_arma)
# cambian entre ella y el arma de golpe, R (recargar) recarga; con ella el clic (attack) dispara hacia la mira, al centro de la
# pantalla: la opcion A de docs/especificaciones.md 1.4, que JJ quiso probar (la votacion
# sigue abierta). Si el centro no da en un zombi, se lo lleva el mas cercano a la mira
# dentro de AYUDA grados que se vea. Las bardas y barricadas (capa 1) tapan los tiros.
# Al zombi le pega por el mismo camino que el machete (Zombie.recibir_golpe), sin la
# congelada (a tiro rapido trababa), sin empujon y sin aturdir: la pistola debilita de lejos
# y el que mata es el machete. Balas sin fin, pero con cargador y recarga sola.
# Al tiro: fogonazo, dispersion (mas con los nervios: la intensidad del Director), una bala de
# pixelfx que vuela de la boca a donde pego, chispas si pego en pared, un casquillo de fisica (Casquillo.gd) que rebota y suena,
# empujoncito atras y el balazo grabado (audio/weapons/pistol_shot.wav) con tono al azar; si no
# esta, uno de los DISPAROS generados. En la cabeza (CABEZA_DESDE de la capsula para arriba) pega CABEZA_MULT veces.
# Como Player.gd, la cargan scripts de tools/ antes de los autoloads: nada de nombrarlos.

const DANO := 8               # cuatro tiros a un zombi de 30 (el machete, tres golpes)
const CADENCIA := 0.22        # s entre tiros
const CARGADOR := 12
const RECARGA := 1.5          # s, sola al vaciarse
const ALCANCE := 60.0         # m
const AYUDA := 2.5            # grados alrededor de la mira
const FUERZA := 0.5           # del salpicado y el impacto (el machete es 1)
const PECHO := 1.0            # m sobre los pies donde se apunta a un zombi
const SACUDE_TIRO := 0.025    # m de la camara al disparar
const SACUDE_PEGA := 0.04     # m si le dio a uno
const SACUDE_DURA := 0.08
const TRAZO_DURA := 50        # ms del destello
const TRAZO_COLOR := Color(1.0, 0.85, 0.35)
# La bala que se ve (pixelfx bala_trazo, shaders/sprite_eje.gdshader): el tiro ya pego al
# disparar (rayo); esto solo la dibuja volando hasta ahi
const BALAS_TRAZO := 16       # se reusan, la mas vieja primero (la Tinaquera tira 8 de un jalon)
const BALA_VELOCIDAD := 150.0 # m/s
const BALA_LARGO := 1.2       # m de la estela
const BALA_LARGO_PX := 120.0  # px de la estela en la hoja
const BALA_IMPACTO_ALTO := 0.56 # m: la hoja bala_impacto pega 24 px arriba de su piso (a escala 0.5)
const BALA_BRILLO := 1.8      # el trazo mas encendido que la hoja
# Cada bala alumbra tantito el suelo bajo ella mientras vuela
const BALA_LUZ_ENERGIA := 0.6
const BALA_LUZ_RANGO := 2.5   # m
const BALA_LUZ_ABAJO := 0.3   # m bajo la punta
const DESTELLO_ENERGIA := 4.0
const DESTELLO_RANGO := 6.0
const CAPA_ZOMBIS := 2
const DISPERSION := 0.012     # rad de desvio al azar por tiro
const APUNTA_DISPERSION := 0.004 # apuntando
const CABEZA_DESDE := 1.4     # m sobre los pies (por el tamano del zombi; la capsula mide 1.8)
const CABEZA_MULT := 3
const RADIO_LOMBRIZ := 0.12    # m: grueso del rayo contra los puntos de las lombrices
const TONO_MIN := 0.94        # pitch_scale del disparo, al azar: que el tiro rapido no suene a copia
const TONO_MAX := 1.06
const DISPAROS := 4           # disparo_1..disparo_4 (Sonidos), uno al azar si falta el grabado
# Nervios: la intensidad del Director (0-1) abre la mira y el desvio
const NERVIOS_SIGUE := 2.0    # por segundo que la mira alcanza la intensidad
const NERVIOS_DISPERSION := 1.5 # con intensidad 1, el desvio es x2.5
const NERVIOS_MIRA := 6.0     # px mas de hueco en la mira con intensidad 1
const MIRA_HUECO := 3.0       # px del centro a cada raya
const MIRA_PATADA := 0.6      # grados que sube la camara por tiro (Player.patear_mira)
const APUNTA_PATADA := 0.35
const MIRA_FLORECE := 4.0     # px que se abre la mira por tiro
const MIRA_CIERRA := 30.0     # px/s que se vuelve a cerrar
const MIRA_RAYA := 5.0
const FOGONAZO_CHISPAS := 6
const FOGONAZO_DURA := 0.06   # s
const FOGONAZO_TAMANO := 0.08 # m
# Casquillos (Casquillo.gd): salen de Player.expulsion() a la derecha y arriba, en m/s
const CASQUILLOS := 12        # se reusan, el mas viejo primero
const CASQUILLO_DERECHA := 1.2
const CASQUILLO_ARRIBA := 1.5
const CASQUILLO_ATRAS := 0.3
const CASQUILLO_AZAR := 0.3
# La recarga, al ritmo de Pistol_Reload (medido en el clip de 1.667 s, en s del clip; se
# escalan a RECARGA): la izquierda suelta el cargador, baja por otro a la cintura, lo mete y
# corre la corredera. Los sonidos arrancan antes de su momento lo que tardan en sonar fuerte
const CLIP_RECARGA := 1.667
const SUELTA_EN := 0.06       # sale el cargador viejo (Cargador.gd, con su sonido)
const TOMA_EN := 0.35         # la izquierda ya trae el nuevo
const METE_EN := 0.88         # lo mete: se esconde el de la mano
const METE_SUENA := 0.06      # s del archivo pistol_clip_insert en que truena
# Recarga en seco (vaciaste el cargador: no queda bala en la recamara): tras meter el cargador
# se corta el clip y se corre la corredera a mano (Player.corredera, AgarrePistola), al ritmo de
# pistol_cock: RACK_ACERCA s para llevar la izquierda a la corredera, y luego lo que dura el
# archivo, para que la animacion y el sonido acaben juntos. En s del archivo: el primer clic
# (corredera atras) a 0.06, el segundo (la suelta) a 0.28; medidos de su envolvente
const RACK_ACERCA := 0.15
const RACK_ATRAS := 0.03      # m que se recorre la corredera
const RACK_JALA := Vector2(0.06, 0.12)   # s del archivo: se va para atras
const RACK_SUELTA := Vector2(0.28, 0.31) # regresa de golpe
const RACK_DURA_SIN_ARCHIVO := 0.8
const CIERRA_VOLUMEN := -14.0 # dB del cock: sutil, por debajo del balazo (AG)
const CARGADORES := 6         # cargadores vacios en el piso, se reusan
const MIRA_COLOR := Color(1.0, 0.95, 0.8, 0.9)
# Las demas armas de fuego (AG, 2026-11-11): la misma pistola con otros numeros. Se traen como
# objeto del inventario (InventoryItemData.arma_fuego) y la tecla 2, ya con la de fuego en la mano,
# pasa a la siguiente (siguiente()). perdigones = rayos por tiro; auto = dispara mientras
# sostengas el clic; tono = pitch del balazo; patada = x la de la pistola. Solo la pistola corre
# corredera. Numeros a ojo: docs/pruebas-balance.md
# Lo que hace sentir distinta a cada una (AG, 2026-11-18; lo que no traiga sale de POR_OMISION, que
# es la pistola de siempre):
#   sacude / empuje        x SACUDE_TIRO y x Player.RETROCESO_TIRO por tiro
#   sube / deriva          grados que la mira sube y se va de lado por tiro automatico, sin regresar
#   retroceso_modelo       (m para atras, grados que sube la boca) del modelo en la mano
#   destello               tamano del fogonazo, chispas, abertura (grados) y luz, x los de la pistola
#   fogonazo_fx            hoja de pixelfx (resources/fx/) que sale en la boca, estirada a lo
#                          largo del canon con shaders/sprite_eje ("" = solo las chispas)
#   casquillo              Casquillo.TIPOS ("laton" = el de la pistola)
#   recarga_modo           "pistola" (cargador y corredera), "cargador" (suelta uno, mete otro),
#                          "cartucho" (uno por uno cada por_cartucho s; disparar la corta) o
#                          "tambor" (el de la Matraca, largo); cargador_modelo es la escena de lo
#                          que suelta (models/armas/<arma>/, recortada del arma en Blender) y
#                          cargador_medida estira el de la pistola si no hay modelo
#   bomba                  s tras el tiro en que se bombea (suena y sale el cartucho); 0 = no
#   giro_previo / giro_baja  s que tarda en girar antes del primer tiro / en pararse al soltar
#   calor / enfria / listo  calor por tiro (1 = se sobrecalienta), por s sin disparar, y hasta
#                          cuanto baja antes de volver a disparar
#   cadera                 x la dispersion sin apuntar
#   zombi_empuje           de cerca (distancia m): lo recorre fuerza m/s, lo aturde, y si lo
#                          mata le vuela la cabeza con prob revienta (Zombie.empujar_bala)
#   zombi_lento            mientras le llegan tiros camina a factor de su velocidad (Zombie.frenar)
#   peso                   velocidad (x al caminar con ella), sin_correr (disparando), sin_rodar
#   mira / municion        "cruz" o "circulo"; "texto", "cartuchos" o "banda"
#   sonidos                clave -> nombre en Sonidos (los elige JJ, docs/sonidos.csv S-138...);
#                          si el archivo no esta, suena el balazo de la pistola con su tono
const POR_OMISION := {
	"sacude": 1.0, "empuje": 1.0, "sube": 0.0, "deriva": 0.0, "retroceso_modelo": Vector2.ZERO,
	"destello": {"tamano": 1.0, "chispas": FOGONAZO_CHISPAS, "abre": 25.0, "luz": 1.0}, "fogonazo_fx": "",
	"casquillo": "laton", "recarga_modo": "pistola", "por_cartucho": 0.0, "cargador_medida": Vector3.ONE, "cargador_modelo": "",
	"bomba": 0.0, "giro_previo": 0.0, "giro_baja": 0.6, "calor": 0.0, "enfria": 0.0, "listo": 0.0,
	"cadera": 1.0, "zombi_empuje": {}, "zombi_lento": {}, "peso": {}, "mira": "cruz", "municion": "texto",
	"sonidos": {}, "silenciosa": false,
}
const ARMAS := {
	"pistola": {"nombre": "Pistola", "dano": DANO, "cadencia": CADENCIA, "cargador": CARGADOR, "recarga": RECARGA,
		"perdigones": 1, "dispersion": DISPERSION, "apunta": APUNTA_DISPERSION, "auto": false, "alcance": ALCANCE, "tono": 1.0, "patada": 1.0},
	"escopeta": {"nombre": "La Tinaquera", "dano": 6, "cadencia": 0.85, "cargador": 6, "recarga": 2.2,
		"perdigones": 8, "dispersion": 0.06, "apunta": 0.04, "auto": false, "alcance": 22.0, "tono": 0.62, "patada": 3.0,
		"sacude": 3.5, "empuje": 4.0, "retroceso_modelo": Vector2(0.08, 14.0),
		"destello": {"tamano": 2.2, "chispas": 16, "abre": 40.0, "luz": 1.8}, "fogonazo_fx": "fogonazo_escopeta",
		"casquillo": "cartucho", "recarga_modo": "cartucho", "por_cartucho": 0.4, "bomba": 0.3,
		"zombi_empuje": {"distancia": 7.0, "fuerza": 7.0, "aturde": true, "revienta": 0.35},
		"mira": "circulo", "municion": "cartuchos",
		"sonidos": {"tiro": "disparo_tinaquera", "bomba": "bomba_tinaquera", "cartucho": "cartucho_mete", "cierra": "bomba_tinaquera"}},
	"ametralladora": {"nombre": "La Matraca", "dano": 7, "cadencia": 0.09, "cargador": 100, "recarga": 3.5,
		"perdigones": 1, "dispersion": 0.03, "apunta": 0.016, "auto": true, "alcance": 70.0, "tono": 0.8, "patada": 0.5,
		"sacude": 1.3, "empuje": 0.5, "sube": 0.22, "deriva": 0.12, "retroceso_modelo": Vector2(0.02, 3.0),
		"destello": {"tamano": 1.6, "chispas": 8, "abre": 15.0, "luz": 1.4}, "fogonazo_fx": "fogonazo_auto",
		"casquillo": "chico", "recarga_modo": "tambor", "cargador_modelo": "res://models/armas/la_matraca/tambor_matraca.scn",
		"giro_previo": 0.35, "giro_baja": 0.7, "calor": 0.02, "enfria": 0.4, "listo": 0.35,
		"zombi_lento": {"factor": 0.6, "ms": 350},
		"peso": {"velocidad": 0.75, "sin_correr": true, "sin_rodar": true}, "municion": "banda",
		"sonidos": {"tiro": "disparo_matraca", "giro": "giro_matraca", "sobrecalienta": "sobrecalienta_matraca",
			"saca": "tambor_saca", "mete": "tambor_mete", "cierra": "tambor_cierra"}},
	"subfusil": {"nombre": "La Chicharra", "dano": 4, "cadencia": 0.07, "cargador": 30, "recarga": 1.6,
		"perdigones": 1, "dispersion": 0.028, "apunta": 0.012, "auto": true, "alcance": 40.0, "tono": 1.25, "patada": 0.35,
		"sacude": 0.6, "empuje": 0.35, "sube": 0.12, "deriva": 0.18, "retroceso_modelo": Vector2(0.015, 4.0),
		"destello": {"tamano": 0.8, "chispas": 5, "abre": 20.0, "luz": 0.9}, "fogonazo_fx": "fogonazo_auto",
		"casquillo": "chico", "recarga_modo": "cargador", "cargador_modelo": "res://models/armas/la_chicharra/cargador_chicharra.scn", "cadera": 1.8,
		"zombi_lento": {"factor": 0.75, "ms": 250},
		"sonidos": {"tiro": "disparo_chicharra", "cierra": "cargador_chicharra"}},
	# La resortera (tier 1 a distancia, el tiro al blanco del tutorial; JJ 2026-12-03): debil, silenciosa (no despierta
	# zombis), sin casquillo ni fogonazo, piedra por piedra y sin fin. Numeros first guess
	"resortera": {"nombre": "Resortera", "dano": 4, "cadencia": 0.55, "cargador": 6, "recarga": 1.5,
		"perdigones": 1, "dispersion": 0.02, "apunta": 0.006, "auto": false, "alcance": 35.0, "tono": 1.0, "patada": 0.3,
		"sacude": 0.2, "empuje": 0.0, "silenciosa": true, "casquillo": "",
		"destello": {"tamano": 0.0, "chispas": 0, "abre": 0.0, "luz": 0.0},
		"recarga_modo": "cartucho", "por_cartucho": 0.25, "sonidos": {"tiro": "lanzar"}},
}
# Cuando la Matraca se calienta la boca brilla rojo (desde CALOR_BRILLA)
const CALOR_BRILLA := 0.4
const CALOR_COLOR := Color(1.0, 0.25, 0.08)
const CALOR_LUZ := 2.5
const QUIETO_ENFRIA := 0.3    # s sin disparar antes de que empiece a enfriarse
const DISPARANDO := 0.3       # s tras un tiro en que cuenta como "disparando" (peso.sin_correr)
# El fogonazo de pixelfx: m por px de la hoja (x EfectosPixel.PIXEL), con destello.tamano 1.6
const BOCA_ESCALA := 0.3
const AVISO_DURA := 1.4       # s que se ve el nombre del arma al cambiarla
const AVISO_FUNDE := 0.4
# Los momentos de las recargas que no son la de la pistola, en fraccion de la recarga
const SACA_EN := 0.12
const METE_FRAC := 0.7
const TEXTO_COLOR := Color(1.0, 0.85, 0.1)

var jugador: Player
var activa := false
var arma := "pistola"         # llave de ARMAS: la que traes en la mano
var balas := CARGADOR
var _balas_de := {}           # arma -> balas que le quedaban al guardarla
var tiros := 0      # para medir el balance (MonitorDefensa)
var aciertos := 0

var _espera := 0.0
var _recargando := 0.0
var _destello: OmniLight3D
var _destello_hasta := 0
var _fogonazo: CPUParticles3D
var _balas: Array[MeshInstance3D] = []
var _bala_luces: Array[OmniLight3D] = []
var _bala_desde: Array[Vector3] = []
var _bala_hasta: Array[Vector3] = []
var _bala_va: Array[float] = []     # m andados; < 0 = guardada
var _bala_sig := 0
var _casquillos: Array[Casquillo] = []
var _cargadores: Array[Cargador] = []
var _cargador_sig := 0
var _recarga_t := -1.0        # s de la recarga que van (en reloj de la recarga); -1 = no hay
var _recarga_paso := 0        # cuantos momentos ya pasaron (SUELTA, TOMA, METE)
var _vacia := false           # esta recarga es en seco: lleva corredera y no deja bala en la recamara
var _rack_t := -1.0           # s desde que empezo la corredera; -1 = no hay
var _rack_dura := RACK_DURA_SIN_ARCHIVO
var _rack_sono := false
var _rack_sono_en := 0.0      # _rack_t en que de veras empezo a sonar (cae en un cuadro)
var _casquillo_sig := 0
var _nervios := 0.0
var _giro := 0.0              # 0-1: que tan rapido gira la Matraca (giro_previo)
var _calor := 0.0             # 0-1 (calor)
var _sobrecalentada := false
var _quieto := 0.0            # s desde el ultimo tiro
var _bomba_t := -1.0          # s que faltan para bombear; -1 = nada
var _cartucho_t := 0.0        # s para el siguiente cartucho (recarga_modo "cartucho")
var _parcial := false         # la recarga se corto: no se llena el cargador
var _calor_luz: OmniLight3D
var _aviso: Label
var _aviso_t := -1.0
var _municion: Control
var _boca: MeshInstance3D     # el fogonazo de pixelfx (fogonazo_fx), un cuadro a la vez
var _boca_materiales := {}    # hoja -> ShaderMaterial (uno por hoja, no por tiro)
var _boca_hoja := {}
var _boca_t := -1.0
var _modelos_cargador := {}   # ruta -> [Mesh, Material] (cargador_modelo), uno para todos
var _hueco := MIRA_HUECO
var _floracion := 0.0
var _mira: Control
var _texto: Label
var _capa: CanvasLayer


func _ready() -> void:
	_destello = OmniLight3D.new()
	_destello.light_color = TRAZO_COLOR
	_destello.light_energy = DESTELLO_ENERGIA
	_destello.omni_range = DESTELLO_RANGO
	_destello.top_level = true
	_destello.visible = false
	add_child(_destello)
	_calor_luz = OmniLight3D.new()
	_calor_luz.light_color = CALOR_COLOR
	_calor_luz.omni_range = 1.5
	_calor_luz.shadow_enabled = false
	_calor_luz.top_level = true
	_calor_luz.visible = false
	add_child(_calor_luz)
	_armar_fogonazo()
	_armar_balas()
	_armar_pantalla()
	var inventario := get_node_or_null("/root/Inventory")
	if inventario:
		inventario.inventory_changed.connect(_revisar_arma)


func cambiar() -> void:
	var lista := armas()
	if lista.is_empty():
		activa = false
		return
	if not lista.has(arma):
		poner(lista[0])
	activa = not activa
	Sonidos.tocar(self, "boton", -9.0)


func disparar() -> void:
	# La Tinaquera recarga cartucho por cartucho: si ya trae alguno, disparar corta la recarga
	if _recargando > 0.0 and _d("recarga_modo") == "cartucho" and balas > 0:
		_recargando = 0.0
		_terminar_recarga()
	if _espera > 0.0 or _recargando > 0.0 or _sobrecalentada:
		return
	if balas <= 0:
		_recargar()
		return
	var camara := get_viewport().get_camera_3d()
	if camara == null:
		return
	var d: Dictionary = ARMAS[arma]
	_espera = d.cadencia
	tiros += 1
	balas -= 1
	var registro = get_node_or_null("/root/Registro")
	if registro:
		registro.uso_ataque(arma)
	# Hace ruido: despierta a los zombis de alrededor (la resortera no)
	if not _d("silenciosa"):
		Zombie.ruido(jugador.global_position, Zombie.OYE_DISPARO)
	var centro := get_viewport().get_visible_rect().size / 2.0
	var origen := camara.project_ray_origin(centro)
	var mira := camara.project_ray_normal(centro)
	var desvio: float = (d.apunta if jugador._apuntando else d.dispersion * _d("cadera")) * (1.0 + NERVIOS_DISPERSION * _nervios)
	var alcance: float = d.alcance
	var espacio := jugador.get_world_3d().direct_space_state
	var excluir: Array[RID] = [jugador.get_rid()]
	var efectos := get_tree().get_first_node_in_group("efectos_pixel") as EfectosPixel
	var sacude: float = SACUDE_TIRO * _d("sacude")
	var pego_alguno := false
	var empuje: Dictionary = _d("zombi_empuje")
	var lento: Dictionary = _d("zombi_lento")
	var empujados := {}       # zombi -> true: la Tinaquera empuja una vez aunque le den 8 perdigones
	# Un rayo por perdigon (la pistola, uno): cada quien su desvio, su blanco y su trazo
	for perdigon in int(d.perdigones):
		var hacia := mira.rotated(camara.global_basis.y, randf_range(-desvio, desvio)) \
			.rotated(camara.global_basis.x, randf_range(-desvio, desvio))
		var rayo := PhysicsRayQueryParameters3D.create(origen, origen + hacia * alcance, 1 | CAPA_ZOMBIS, excluir)
		var pego := espacio.intersect_ray(rayo)
		var punto: Vector3 = pego.position if pego else origen + hacia * alcance
		# Un blanco de practica (las latas del tiro al blanco, BlancoTutorial)
		if pego and pego.collider.has_method("tiro_recibido"):
			pego.collider.tiro_recibido()
		# Un zombi o un Saltabardas (no es Zombie, pero contesta igual a recibir_golpe). La Mojiganga
		# (Catrina) y sus flores y nudo (PuntoDebil) tambien, y los cuicos (Cuico)
		var blanco: Node3D = pego.collider if pego and (pego.collider is Zombie or pego.collider is Saltabardas or pego.collider is Panzon \
			or pego.collider is Catrina or pego.collider is PuntoDebil or pego.collider is Cuico) else null
		# Lombrices (EnjambreLombrices): no tienen colliders, se les pregunta aparte. Si un punto
		# esta mas cerca que la pared o el zombi, el tiro es suyo
		var lombriz := EnjambreLombrices.rayo(get_tree(), origen, hacia, origen.distance_to(punto), RADIO_LOMBRIZ)
		if not lombriz.is_empty():
			punto = lombriz.position
			blanco = null
		# Solo un tiro que de de veras arriba de la capsula es a la cabeza; la ayuda nunca
		var tamano: float = blanco.get("_tamano") if blanco is Zombie else 1.0
		# La Mojiganga mide 6 m: su "cabeza" son sus flores, que ella cuenta aparte
		var cabeza := blanco != null and not (blanco is Catrina or blanco is PuntoDebil) and punto.y - blanco.global_position.y >= CABEZA_DESDE * tamano
		# La ayuda de punteria, solo al primer perdigon
		if blanco == null and lombriz.is_empty() and perdigon == 0:
			blanco = _ayuda(espacio, excluir, origen, mira)
			if blanco:
				punto = blanco.global_position + Vector3.UP * PECHO
		var dano := maxi(roundi(d.dano * jugador._factor_dano), 1) * (CABEZA_MULT if cabeza else 1)
		var fuente := arma + ("_cabeza" if cabeza else "")
		var cerca: bool = blanco is Zombie and not empuje.is_empty() \
			and jugador.global_position.distance_to(blanco.global_position) <= float(empuje.distancia)
		var golpe := 0
		if blanco is Zombie:
			golpe = blanco.recibir_golpe(dano, jugador.global_position, FUERZA, 80, false, cabeza, fuente, cerca and randf() < float(empuje.revienta))
		elif blanco:
			golpe = blanco.recibir_golpe(dano, jugador.global_position, FUERZA, 80, false, cabeza, fuente)
		if golpe != 0:
			if cerca:
				empujados[blanco] = true
			if blanco is Zombie and not lento.is_empty():
				blanco.frenar(float(lento.factor), int(lento.ms))
			sacude = maxf(SACUDE_PEGA, sacude)
			if not pego_alguno:
				Sonidos.tocar(self, "impacto_bala_zombi", -3.0, randf_range(0.92, 1.08))
			pego_alguno = true
		if not lombriz.is_empty():
			lombriz.enjambre.bullet_hit(lombriz.dot_index, lombriz.position, hacia)
			sacude = maxf(SACUDE_PEGA, sacude)
			if not pego_alguno:
				Sonidos.tocar(self, "squelch", -10.0)
			pego_alguno = true
		_dibujar_tiro(punto)
		if efectos:
			# Pared o suelo: chispas (al zombi ya lo salpica su agua)
			if pego and blanco == null and lombriz.is_empty():
				efectos.lanzar("bala", punto - Vector3.UP * BALA_IMPACTO_ALTO, hacia)
			# El Panzon y el Saltabardas son grandes: su impacto va donde pego la bala, no en un punto fijo del cuerpo
			elif blanco is Panzon:
				efectos.lanzar("panzon_impacto", punto, hacia)   # sangra Serenol azul
			elif blanco is Saltabardas:
				efectos.lanzar("impacto", punto, hacia)
	if pego_alguno:
		aciertos += 1
	for zombi: Zombie in empujados:
		if is_instance_valid(zombi):
			zombi.empujar_bala(zombi.global_position - jugador.global_position, float(empuje.fuerza), bool(empuje.aturde))
	_fogonazo_tiro(mira, efectos)
	if not _sonido("tiro", -4.0, randf_range(TONO_MIN, TONO_MAX)):
		var balazo := "disparo_pistola" if Sonidos.sonido("disparo_pistola") else "disparo_%d" % randi_range(1, DISPAROS)
		Sonidos.tocar(self, balazo, -10.0, randf_range(TONO_MIN, TONO_MAX) * d.tono)  # -6 dB = mitad: sonaba muy fuerte (JJ)
	jugador._sacude_fuerza = sacude
	jugador._sacude_hasta = Time.get_ticks_msec() + int(SACUDE_DURA * 1000.0)
	jugador.pose_tiro()
	jugador.empujar_tiro(mira, _d("empuje"))
	jugador.patear_mira((APUNTA_PATADA if jugador._apuntando else MIRA_PATADA) * d.patada)
	var sube: float = _d("sube")
	if sube > 0.0:
		var deriva: float = _d("deriva")
		var mitad := 0.5 if jugador._apuntando else 1.0
		jugador.subir_mira(sube * mitad, randf_range(-deriva, deriva) * mitad)
	var patada: Vector2 = _d("retroceso_modelo")
	jugador.patear_arma(patada.x, patada.y)
	_floracion += MIRA_FLORECE * (2.0 if int(d.perdigones) > 1 else 1.0)
	# La Tinaquera saca el cartucho al bombear (_bombear), las demas al tirar
	if _d("bomba") > 0.0:
		_bomba_t = _d("bomba")
	else:
		_expulsar_casquillo(camara)
	_quieto = 0.0
	if _d("calor") > 0.0:
		_calor = minf(_calor + _d("calor"), 1.0)
		if _calor >= 1.0:
			_sobrecalentada = true
			if not _sonido("sobrecalienta", -4.0):
				Sonidos.tocar(self, "recarga_cierra", -6.0, 0.6)
	if balas <= 0:
		_recargar()


# Un dato del arma en la mano; si no lo trae, el de la pistola (POR_OMISION)
func _d(clave: String) -> Variant:
	return ARMAS[arma].get(clave, POR_OMISION[clave])


# El sonido `clave` del arma en la mano (ARMAS "sonidos"), si su archivo ya esta; si no, false y
# quien llama pone el de respaldo (el de la pistola)
func _sonido(clave: String, volumen := 0.0, tono := 1.0) -> bool:
	var nombre: String = _d("sonidos").get(clave, "")
	# Solo los que ya son archivo (Sonidos.ARCHIVOS): Sonidos.sonido truena con un nombre que no conoce
	if nombre == "" or not Sonidos.ARCHIVOS.has(nombre) or Sonidos.sonido(nombre) == null:
		return false
	Sonidos.tocar(self, nombre, volumen, tono)
	return true


# El fogonazo de la boca, uno por tiro (no por perdigon): chispas, luz y la hoja de pixelfx
func _fogonazo_tiro(hacia: Vector3, _efectos: EfectosPixel) -> void:
	var canon := jugador.canon()
	var f: Dictionary = _d("destello")
	if float(f.tamano) <= 0.0:
		return   # la resortera
	_destello.global_position = canon
	_destello.light_energy = DESTELLO_ENERGIA * float(f.luz)
	_destello.omni_range = DESTELLO_RANGO * sqrt(float(f.luz))
	_destello.visible = true
	_destello_hasta = Time.get_ticks_msec() + TRAZO_DURA
	if _fogonazo.amount != int(f.chispas):
		_fogonazo.amount = int(f.chispas)
	_fogonazo.spread = float(f.abre)
	_fogonazo.scale_amount_min = 0.5 * float(f.tamano)
	_fogonazo.scale_amount_max = 1.0 * float(f.tamano)
	_fogonazo.initial_velocity_max = 6.0 * sqrt(float(f.tamano))
	_fogonazo.global_transform = Transform3D(Basis.looking_at(hacia), canon)
	_fogonazo.restart()
	var fx: String = _d("fogonazo_fx")
	if fx != "":
		_prender_boca(fx, canon, hacia, float(f.tamano))


# La hoja de pixelfx del fogonazo a lo largo del canon, viendo a la camara (shaders/sprite_eje,
# como el trazo de la bala), desde su primer cuadro; _volar_boca la avanza y la esconde
func _prender_boca(fx: String, canon: Vector3, hacia: Vector3, tamano: float) -> void:
	var hoja := EfectosPixel.hoja_de(fx)
	if hoja.is_empty():
		return
	var escala := BOCA_ESCALA * sqrt(tamano / 1.6)
	var clave := "%s|%s" % [fx, escala]
	if not _boca_materiales.has(clave):
		var base := EfectosPixel.material_eje(fx, hoja["tamano"].x)
		if base == null:
			return
		var material := base.duplicate() as ShaderMaterial
		material.set_shader_parameter("pixel", EfectosPixel.PIXEL * escala)
		_boca_materiales[clave] = material
	if _boca == null:
		_boca = MeshInstance3D.new()
		_boca.mesh = EfectosPixel.malla_quad()
		_boca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_boca.custom_aabb = AABB(Vector3(-3.0, -3.0, -3.0), Vector3(6.0, 6.0, 6.0))
		_boca.top_level = true
		add_child(_boca)
	_boca.material_override = _boca_materiales[clave]
	_boca.set_instance_shader_parameter("eje", hacia.normalized())
	_boca.set_instance_shader_parameter("largo", hoja["tamano"].x * EfectosPixel.PIXEL * escala)
	_boca.set_instance_shader_parameter("cuadro_fijo", 0.0)
	_boca.global_position = canon
	_boca.visible = true
	_boca_hoja = hoja
	_boca_t = 0.0


func _volar_boca(delta: float) -> void:
	if _boca_t < 0.0:
		return
	_boca_t += delta
	var cuadro := floorf(_boca_t * float(_boca_hoja["fps"]))
	if cuadro >= float(_boca_hoja["cuadros"]) or not activa:
		_boca_t = -1.0
		_boca.visible = false
		return
	_boca.set_instance_shader_parameter("cuadro_fijo", cuadro)
	_boca.global_position = jugador.canon()


# Peso del arma (Player: no corres disparando la Matraca, ni ruedas con ella)
func sin_correr() -> bool:
	return _d("peso").get("sin_correr", false) and (_quieto < DISPARANDO or _giro > 0.0)


func sin_rodar() -> bool:
	return _d("peso").get("sin_rodar", false)


func calor() -> float:
	return _calor


# --- Cual arma de fuego ---

# Las que traes: la pistola siempre, y las que esten en el inventario
func armas() -> Array[String]:
	# En el tutorial del Dia 1 la pistola no esta: la primera arma a distancia es la resortera (docs/diseno-progresion.md 7)
	var misiones := get_node_or_null("/root/Misiones")
	var lista: Array[String] = []
	if not (misiones and misiones.tutorial_aqui()):
		lista.append("pistola")
	var inventario := get_node_or_null("/root/Inventory")
	if inventario:
		for cosa in inventario.items:
			var id: String = cosa.arma_fuego
			if ARMAS.has(id) and not lista.has(id):
				lista.append(id)
	return lista


# El objeto del inventario del arma en la mano (Player._mostrar_arma saca de ahi su modelo); null con la pistola
func item() -> InventoryItemData:
	var inventario := get_node_or_null("/root/Inventory")
	if inventario and arma != "pistola":
		for cosa in inventario.items:
			if cosa.arma_fuego == arma:
				return cosa
	return null


# La tecla 2 con el arma de fuego ya en la mano: la que sigue de las que traes
func siguiente() -> void:
	var lista := armas()
	if lista.is_empty():
		return
	poner(lista[(lista.find(arma) + 1) % lista.size()])


func poner(id: String) -> void:
	if id == arma or not ARMAS.has(id):
		return
	# A media recarga, la recarga se pierde
	if _recargando > 0.0:
		_recargando = 0.0
		_terminar_recarga()
	_balas_de[arma] = balas
	arma = id
	balas = _balas_de.get(id, int(ARMAS[id].cargador))
	_espera = 0.3
	_giro = 0.0
	_bomba_t = -1.0
	Sonidos.tocar(self, "boton", -6.0)
	avisar(ARMAS[id].nombre)
	if _mira:
		_mira.queue_redraw()


# El nombre del arma un rato al centro de la pantalla (al cambiarla con 2)
func avisar(texto: String) -> void:
	if _aviso == null:
		return
	_aviso.text = texto
	_aviso_t = AVISO_DURA


# Soltaste o vendiste la que traias en la mano: de vuelta a la pistola
func _revisar_arma() -> void:
	var lista := armas()
	if lista.is_empty():
		activa = false
	elif not lista.has(arma):
		poner(lista[0])


func _cargador() -> int:
	return int(ARMAS[arma].cargador)


func recargando() -> bool:
	return _recargando > 0.0


# El casquillo salta de la corredera a la derecha y arriba de la camara, suelto en el mundo
func _expulsar_casquillo(camara: Camera3D) -> void:
	var escena := get_tree().current_scene
	if escena == null or _d("casquillo") == "":
		return
	if _casquillos.size() < CASQUILLOS:
		var nuevo := Casquillo.new()
		escena.add_child(nuevo)
		# El jugador esta en la capa 1: sin esto el casquillo nace dentro de su capsula y suena al disparar
		nuevo.add_collision_exception_with(jugador)
		_casquillos.append(nuevo)
	_casquillos = _casquillos.filter(func(c: Casquillo) -> bool: return is_instance_valid(c))
	if _casquillos.is_empty():
		return
	_casquillo_sig %= _casquillos.size()
	var casquillo := _casquillos[_casquillo_sig]
	_casquillo_sig += 1
	casquillo.vestir(_d("casquillo"))
	var b := camara.global_basis
	var azar := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * CASQUILLO_AZAR
	casquillo.soltar(jugador.expulsion(), b.x * CASQUILLO_DERECHA + Vector3.UP * CASQUILLO_ARRIBA + b.z * CASQUILLO_ATRAS + azar)


# El zombi vivo mas cercano a la mira, dentro de AYUDA grados, que se vea desde la camara
func _ayuda(espacio: PhysicsDirectSpaceState3D, excluir: Array[RID], origen: Vector3, hacia: Vector3) -> Zombie:
	var mejor: Zombie = null
	var bonos := get_node_or_null("/root/Bonos")
	var mejor_angulo := deg_to_rad(AYUDA * (bonos.factor_punteria() if bonos else 1.0))
	for zombi: Zombie in Zombie.activos:
		var pecho := zombi.global_position + Vector3.UP * PECHO
		var a := pecho - origen
		if a.length() > ALCANCE or zombi.estado == Zombie.Estado.MUERTO:
			continue
		var angulo := a.angle_to(hacia)
		if angulo >= mejor_angulo:
			continue
		var vista := PhysicsRayQueryParameters3D.create(origen, pecho, 1, excluir)
		if espacio.intersect_ray(vista):
			continue
		mejor = zombi
		mejor_angulo = angulo
	return mejor


# R: recarga antes de vaciar el cargador. La bala de la recamara se queda: 12+1
func recargar() -> void:
	if balas < _cargador() + (1 if arma == "pistola" else 0):
		_recargar()


func _recargar() -> void:
	if _recargando > 0.0:
		return
	_parcial = false
	_bomba_t = -1.0
	if _d("recarga_modo") == "cartucho":
		# La acaba el ultimo cartucho (_seguir_recarga), no el reloj
		_recargando = INF
		_recarga_t = 0.0
		_recarga_paso = 0
		_cartucho_t = _d("por_cartucho") * 0.6
		if jugador.has_method("pose_recarga"):
			jugador.pose_recarga()
		return
	_vacia = balas <= 0 and arma == "pistola"
	var recarga: float = ARMAS[arma].recarga
	var cock := Sonidos.sonido("recarga_cierra")
	_rack_dura = cock.get_length() if cock else RACK_DURA_SIN_ARCHIVO
	# En seco dura hasta meter el cargador mas la corredera; si no, el clip entero
	_recargando = (METE_EN * RECARGA / CLIP_RECARGA + RACK_ACERCA + _rack_dura) if _vacia else recarga
	_recarga_t = 0.0
	_recarga_paso = 0
	_rack_t = -1.0
	_rack_sono = false
	if jugador.has_method("pose_recarga"):
		jugador.pose_recarga()


# La corredera mientras dura: {peso de la mano en ella (0-1), d m que va para atras}; vacio si no hay
func rack() -> Dictionary:
	if _rack_t < 0.0:
		return {}
	# En s del archivo que suena: los clics y la corredera van juntos aunque caiga a medio cuadro
	var s := _rack_t - (_rack_sono_en if _rack_sono else RACK_ACERCA)
	var peso := 1.0
	if s < 0.0:
		peso = smoothstep(0.0, RACK_ACERCA, _rack_t)
	elif s > RACK_SUELTA.y:
		peso = 1.0 - smoothstep(RACK_SUELTA.y, _rack_dura, s)
	var d := 0.0
	if s >= RACK_JALA.x and s < RACK_SUELTA.x:
		d = RACK_ATRAS * smoothstep(RACK_JALA.x, RACK_JALA.y, s)
	elif s >= RACK_SUELTA.x and s < RACK_SUELTA.y:
		d = RACK_ATRAS * (1.0 - (s - RACK_SUELTA.x) / (RACK_SUELTA.y - RACK_SUELTA.x))
	return {"peso": peso, "d": d}


# La bala de la boca a donde pego (una por perdigon; el fogonazo va aparte, _fogonazo_tiro)
func _dibujar_tiro(punto: Vector3) -> void:
	var canon := jugador.canon()
	if canon.distance_to(punto) > 0.05 and not _balas.is_empty():
		var i := _bala_sig
		_bala_sig = (_bala_sig + 1) % _balas.size()
		_bala_desde[i] = canon
		_bala_hasta[i] = punto
		_bala_va[i] = 0.0
		_balas[i].set_instance_shader_parameter("eje", (punto - canon).normalized())
		_balas[i].set_instance_shader_parameter("largo", 0.01)
		_balas[i].global_position = canon
		_balas[i].visible = true


func _process(delta: float) -> void:
	if _destello_hasta > 0 and Time.get_ticks_msec() >= _destello_hasta:
		_destello_hasta = 0
		_destello.visible = false
	_volar_balas(delta)
	_volar_boca(delta)
	_sentir_nervios(delta)
	var libre := jugador.is_physics_processing() and jugador.can_process()
	_mira.visible = activa and libre
	_texto.visible = libre
	_texto.text = _texto_arma()
	_municion.visible = activa and libre and _d("municion") != "texto"
	if _municion.visible:
		_municion.queue_redraw()
	if _aviso_t > 0.0:
		_aviso_t -= delta
		_aviso.visible = libre
		_aviso.modulate.a = clampf(_aviso_t / AVISO_FUNDE, 0.0, 1.0)
	elif _aviso.visible:
		_aviso.visible = false
	# La boca roja de la Matraca caliente
	var brilla := activa and _calor > CALOR_BRILLA
	_calor_luz.visible = brilla
	if brilla:
		_calor_luz.global_position = jugador.canon()
		_calor_luz.light_energy = CALOR_LUZ * (_calor - CALOR_BRILLA) / (1.0 - CALOR_BRILLA)
		if _d("calor") > 0.0:
			_mira.queue_redraw()
	# Lo pesado de la que traes (Player.lastres)
	var velocidad: float = _d("peso").get("velocidad", 1.0) if activa else 1.0
	if velocidad < 1.0:
		jugador.lastres["arma"] = velocidad
	elif jugador.lastres.has("arma"):
		jugador.lastres.erase("arma")


func _physics_process(delta: float) -> void:
	_espera = maxf(_espera - delta, 0.0)
	if _recargando > 0.0:
		_recargando -= delta
		_seguir_recarga(delta)
		if _recargando <= 0.0:
			_recargando = 0.0
			if not _parcial:
				balas = _cargador() if (_vacia or arma != "pistola") else _cargador() + 1
			if arma != "pistola" and activa and not _parcial and not _sonido("cierra", CIERRA_VOLUMEN + 6.0):
				Sonidos.tocar(self, "recarga_cierra", CIERRA_VOLUMEN + 6.0)
			_parcial = false
			_terminar_recarga()
	_quieto += delta
	_enfriar(delta)
	if _bomba_t >= 0.0:
		_bomba_t -= delta
		if _bomba_t < 0.0:
			_bombear()
	# Las automaticas disparan mientras sostengas el clic (la pistola, un tiro por clic: Player._unhandled_input)
	var quiere: bool = activa and ARMAS[arma].auto and Input.is_action_pressed("attack") and jugador.puede_disparar()
	var previo: float = _d("giro_previo")
	if previo > 0.0:
		# La Matraca gira antes del primer tiro y sigue girando un rato al soltar
		if quiere and _recargando <= 0.0 and not _sobrecalentada and balas > 0:
			if _giro <= 0.0 and not _sonido("giro", -8.0):
				Sonidos.tocar(self, "recarga_cierra", -14.0, 0.5)
			_giro = minf(_giro + delta / previo, 1.0)
		else:
			_giro = maxf(_giro - delta / float(_d("giro_baja")), 0.0)
		quiere = quiere and _giro >= 1.0
	if quiere:
		disparar()


# El calor de la Matraca baja si no disparas; sobrecalentada no dispara hasta bajar a `listo`
func _enfriar(delta: float) -> void:
	if _calor <= 0.0:
		return
	if _quieto > QUIETO_ENFRIA or _sobrecalentada:
		_calor = maxf(_calor - float(_d("enfria")) * delta, 0.0)
	if _sobrecalentada and _calor <= float(_d("listo")):
		_sobrecalentada = false


# La Tinaquera tras el tiro: bombea (suena, patea tantito) y sale el cartucho rojo
func _bombear() -> void:
	if not activa:
		return
	if not _sonido("bomba", -6.0):
		Sonidos.tocar(self, "recarga_cierra", CIERRA_VOLUMEN + 4.0, 0.85)
	jugador.patear_arma(0.03, 0.0)
	var camara := get_viewport().get_camera_3d()
	if camara:
		_expulsar_casquillo(camara)


# Cada momento de la recarga una vez, cuando su tiempo (en s del clip) ya paso
func _seguir_recarga(delta: float) -> void:
	if _recarga_t < 0.0:
		# Se corto a media corredera (en seco el reloj es INF y solo la corredera lo acaba):
		# termina ya, si no se quedaba "recargando..." para siempre
		if is_inf(_recargando):
			_recargando = 0.0
		return
	# El buff de recarga (Bonos.factor_recarga) corre el reloj de la recarga mas rapido
	var bonos := get_node_or_null("/root/Bonos")
	_recarga_t += delta / (bonos.factor_recarga() if bonos else 1.0)
	if not activa:
		# Cambiaste de arma a media recarga: termina sin ruido ni cargadores (cartucho por cartucho
		# se queda con los que ya metio)
		if _d("recarga_modo") == "cartucho":
			_parcial = true
			_recargando = 0.0
		_terminar_recarga()
		return
	match _d("recarga_modo"):
		"cartucho":
			_seguir_cartuchos(delta)
			return
		"cargador", "tambor":
			_seguir_cargador()
			return
	# El cargador que cae, el nuevo en la mano y la corredera son de la pistola
	if arma != "pistola":
		return
	var clip := _recarga_t * CLIP_RECARGA / RECARGA
	if _recarga_paso == 0 and clip >= SUELTA_EN:
		_recarga_paso = 1
		_soltar_cargador()
	if _recarga_paso == 1 and clip >= TOMA_EN:
		_recarga_paso = 2
		jugador.cargador_en_mano(true)
	if _recarga_paso == 2 and clip >= METE_EN - METE_SUENA * CLIP_RECARGA / RECARGA:
		_recarga_paso = 3
		Sonidos.tocar(self, "recarga_mete", -4.0)
	if _recarga_paso == 3 and clip >= METE_EN:
		_recarga_paso = 4
		jugador.cargador_en_mano(false)
		if _vacia:
			# Se corta el clip (vuelve a sostenerla) y empieza la corredera. Lo que falta de la
			# recarga es justo la corredera, asi acaba con el sonido
			if jugador.figura.has_method("cortar_recarga"):
				jugador.figura.cortar_recarga()
			_rack_t = 0.0
			# La acaba la corredera (abajo), no el reloj
			_recargando = INF
			return
	if _rack_t >= 0.0:
		_rack_t += delta
		if not _rack_sono and _rack_t >= RACK_ACERCA:
			_rack_sono = true
			_rack_sono_en = _rack_t
			Sonidos.tocar(self, "recarga_cierra", CIERRA_VOLUMEN)
		elif (_rack_sono and _rack_t >= _rack_sono_en + _rack_dura) or _rack_t > RACK_ACERCA + _rack_dura + 1.0:
			# Se acabo el archivo: se acaba la recarga en este mismo cuadro
			_recargando = 0.0


# La Tinaquera: un cartucho cada por_cartucho s, hasta llenar (disparar la corta: disparar())
func _seguir_cartuchos(delta: float) -> void:
	_cartucho_t -= delta
	if _cartucho_t > 0.0:
		return
	balas = mini(balas + 1, _cargador())
	if not _sonido("cartucho", -4.0):
		Sonidos.tocar(self, "recarga_mete", -8.0, 1.25)
	jugador.patear_arma(0.01, 2.0)
	_cartucho_t = _d("por_cartucho")
	if balas >= _cargador():
		_recargando = 0.0


# La Chicharra y la Matraca: sale el cargador o el tambor (Cargador.gd, estirado) y entra otro
func _seguir_cargador() -> void:
	var frac := _recarga_t / maxf(float(ARMAS[arma].recarga), 0.01)
	if _recarga_paso == 0 and frac >= SACA_EN:
		_recarga_paso = 1
		_sonido("saca", -4.0)
		_soltar_cargador()
	if _recarga_paso == 1 and frac >= METE_FRAC:
		_recarga_paso = 2
		if not _sonido("mete", -4.0):
			Sonidos.tocar(self, "recarga_mete", -4.0, 0.85 if arma == "ametralladora" else 1.1)


func _terminar_recarga() -> void:
	_recarga_t = -1.0
	_rack_t = -1.0
	jugador.cargador_en_mano(false)
	jugador.corredera(0.0)


# El cargador vacio sale de la cacha y cae (Cargador.gd); su sonido va con el
func _soltar_cargador() -> void:
	var escena := get_tree().current_scene
	if escena == null:
		return
	_cargadores = _cargadores.filter(func(c: Cargador) -> bool: return is_instance_valid(c))
	if _cargadores.size() < CARGADORES:
		var nuevo := Cargador.new()
		escena.add_child(nuevo)
		nuevo.add_collision_exception_with(jugador)
		_cargadores.append(nuevo)
	_cargador_sig %= _cargadores.size()
	var cargador := _cargadores[_cargador_sig]
	_cargador_sig += 1
	var excluir: Array[RID] = [jugador.get_rid()]
	var modelo := _modelo_cargador(_d("cargador_modelo"))
	cargador.soltar(jugador.cargador(), excluir, _d("cargador_medida"), modelo[0], modelo[1])


# La malla y el material de la escena de cargador_modelo (tools/armas/caricatura.gd la arma con un
# solo MeshInstance3D); [null, null] = el cargador de la pistola
func _modelo_cargador(ruta: String) -> Array:
	if ruta == "":
		return [null, null]
	if not _modelos_cargador.has(ruta):
		var escena := load(ruta) as PackedScene
		var par := [null, null]
		if escena:
			var raiz := escena.instantiate()
			var mallas := raiz.find_children("*", "MeshInstance3D", true, false)
			if not mallas.is_empty():
				var malla := mallas[0] as MeshInstance3D
				par = [malla.mesh, malla.get_surface_override_material(0)]
			raiz.free()
		_modelos_cargador[ruta] = par
	return _modelos_cargador[ruta]


# El arma (1/2 la cambian) y cuantas curaciones traes (Q, Player._curarse)
func _texto_arma() -> String:
	var inventario := get_node_or_null("/root/Inventory")
	var curar := "\nQ curar (%d)" % (inventario.curaciones() if inventario else 0)
	if activa:
		var nombre: String = ARMAS[arma].nombre
		var cuantas := "%d+1" % _cargador() if balas > _cargador() else "%d/%d" % [balas, _cargador()]
		var otra := "\n2 cambia de arma" if armas().size() > 1 else ""
		var estado := "  recargando..." if _recargando > 0.0 else ("  ¡caliente!" if _sobrecalentada else "  " + cuantas)
		return nombre + estado + otra + curar
	var arma: InventoryItemData = inventario.arma() if inventario else null
	return (arma.item_name if arma else "Puño") + curar


# --- Fogonazo, balas y nervios ---

# Chispas amarillas de la boca, una rafaga por tiro
func _armar_fogonazo() -> void:
	_fogonazo = CPUParticles3D.new()
	_fogonazo.emitting = false
	_fogonazo.one_shot = true
	_fogonazo.amount = FOGONAZO_CHISPAS
	_fogonazo.lifetime = FOGONAZO_DURA
	_fogonazo.explosiveness = 1.0
	_fogonazo.local_coords = false
	_fogonazo.direction = Vector3.FORWARD
	_fogonazo.spread = 25.0
	_fogonazo.gravity = Vector3.ZERO
	_fogonazo.initial_velocity_min = 3.0
	_fogonazo.initial_velocity_max = 6.0
	_fogonazo.scale_amount_min = 0.5
	_fogonazo.scale_amount_max = 1.0
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * FOGONAZO_TAMANO
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = TRAZO_COLOR
	material.disable_fog = true
	quad.material = material
	_fogonazo.mesh = quad
	_fogonazo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fogonazo.top_level = true
	add_child(_fogonazo)


# Unos cuadros reusados que dibujan la bala (pixelfx bala_trazo) a lo largo de su linea
func _armar_balas() -> void:
	var material := EfectosPixel.material_eje("bala_trazo", BALA_LARGO_PX, BALA_BRILLO)
	if material == null:
		return
	for i in BALAS_TRAZO:
		var bala := MeshInstance3D.new()
		bala.mesh = EfectosPixel.malla_quad()
		bala.material_override = material
		bala.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# El shader la estira hasta un par de metros hacia atras
		bala.custom_aabb = AABB(Vector3(-3.0, -3.0, -3.0), Vector3(6.0, 6.0, 6.0))
		bala.top_level = true
		bala.visible = false
		bala.set_instance_shader_parameter("fase", randf())
		add_child(bala)
		_balas.append(bala)
		var luz := OmniLight3D.new()
		luz.light_color = TRAZO_COLOR
		luz.light_energy = BALA_LUZ_ENERGIA
		luz.omni_range = BALA_LUZ_RANGO
		luz.shadow_enabled = false
		luz.top_level = true
		luz.visible = false
		add_child(luz)
		_bala_luces.append(luz)
		_bala_desde.append(Vector3.ZERO)
		_bala_hasta.append(Vector3.ZERO)
		_bala_va.append(-1.0)


# La punta avanza a BALA_VELOCIDAD hasta donde pego; la cola la alcanza y se guarda
func _volar_balas(delta: float) -> void:
	for i in _balas.size():
		if _bala_va[i] < 0.0:
			continue
		var total := _bala_desde[i].distance_to(_bala_hasta[i])
		_bala_va[i] += BALA_VELOCIDAD * delta
		var punta := minf(_bala_va[i], total)
		var cola := maxf(_bala_va[i] - BALA_LARGO, 0.0)
		if cola >= total:
			_bala_va[i] = -1.0
			_balas[i].visible = false
			_bala_luces[i].visible = false
			continue
		var dir := (_bala_hasta[i] - _bala_desde[i]) / total
		_balas[i].global_position = _bala_desde[i] + dir * punta
		_bala_luces[i].global_position = _balas[i].global_position - Vector3.UP * BALA_LUZ_ABAJO
		_bala_luces[i].visible = true
		_balas[i].set_instance_shader_parameter("largo", maxf(punta - cola, 0.01))


# La mira se abre con la intensidad del Director (Zombis.director), que sube con el dano y
# las muertes cerca; sin Zombis en la escena, nada
func _sentir_nervios(delta: float) -> void:
	var mando := get_tree().get_first_node_in_group("zombis_mando") as Zombis
	var meta: float = clampf(mando.director.intensidad, 0.0, 1.0) if mando and mando.director else 0.0
	_nervios = move_toward(_nervios, meta, NERVIOS_SIGUE * delta)
	_floracion = move_toward(_floracion, 0.0, MIRA_CIERRA * delta)
	var hueco := MIRA_HUECO + NERVIOS_MIRA * _nervios + _floracion
	if roundi(hueco) != roundi(_hueco):
		_hueco = hueco
		_mira.queue_redraw()


# --- La mira y el arma en pantalla ---

# La cruz de la pistola y las automaticas, o el circulo de la Tinaquera (lo que abre su rafaga).
# Con calor, una barra bajo la mira
func _dibujar_mira() -> void:
	var hueco := float(roundi(_hueco))
	if _d("mira") == "circulo":
		var radio := hueco * 2.0 + 10.0
		_mira.draw_arc(Vector2.ZERO, radio, 0.0, TAU, 24, Color.BLACK, 3.0)
		_mira.draw_arc(Vector2.ZERO, radio, 0.0, TAU, 24, MIRA_COLOR, 1.0)
		_mira.draw_rect(Rect2(-1.0, -1.0, 2.0, 2.0), MIRA_COLOR)
	else:
		for lado: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			_mira.draw_line(lado * hueco, lado * (hueco + MIRA_RAYA), Color.BLACK, 3.0)
			_mira.draw_line(lado * hueco, lado * (hueco + MIRA_RAYA), MIRA_COLOR, 1.0)
	if _d("calor") > 0.0 and _calor > 0.0:
		var ancho := 30.0
		var y := hueco + MIRA_RAYA + 6.0
		_mira.draw_rect(Rect2(-ancho / 2.0 - 1.0, y - 1.0, ancho + 2.0, 5.0), Color.BLACK)
		var color := CALOR_COLOR if _sobrecalentada else MIRA_COLOR.lerp(CALOR_COLOR, _calor)
		_mira.draw_rect(Rect2(-ancho / 2.0, y, ancho * _calor, 3.0), color)


# Abajo a la derecha, sobre el texto: un cartucho por bala (Tinaquera) o la banda (Matraca)
func _dibujar_municion() -> void:
	var total := _cargador()
	match _d("municion"):
		"cartuchos":
			for i in total:
				var x := -float(total - i) * 9.0
				var lleno := i < balas
				_municion.draw_rect(Rect2(x - 1.0, -15.0, 8.0, 16.0), Color.BLACK)
				_municion.draw_rect(Rect2(x, -14.0, 6.0, 10.0), Color(0.8, 0.15, 0.1) if lleno else Color(0.25, 0.1, 0.1))
				_municion.draw_rect(Rect2(x, -4.0, 6.0, 4.0), Color(0.85, 0.65, 0.25) if lleno else Color(0.3, 0.25, 0.15))
		"banda":
			var ancho := 110.0
			_municion.draw_rect(Rect2(-ancho - 1.0, -9.0, ancho + 2.0, 10.0), Color.BLACK)
			var parte := float(balas) / maxf(float(total), 1.0)
			_municion.draw_rect(Rect2(-ancho, -8.0, ancho * parte, 8.0), Color(0.85, 0.65, 0.25))
			# Las rayitas de la banda, una cada 10 balas
			for i in range(1, total / 10):
				var x := -ancho + ancho * float(i * 10) / float(total)
				_municion.draw_line(Vector2(x, -8.0), Vector2(x, 0.0), Color(0, 0, 0, 0.6), 1.0)

func _armar_pantalla() -> void:
	_capa = CanvasLayer.new()
	_capa.layer = 4
	add_child(_capa)
	_mira = Control.new()
	_mira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mira.set_anchors_preset(Control.PRESET_CENTER)
	_mira.draw.connect(_dibujar_mira)
	_capa.add_child(_mira)
	# Las balas que quedan, segun el arma (ARMAS "municion"): cartuchos rojos o la banda
	_municion = Control.new()
	_municion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_municion.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_municion.position = Vector2(-10.0, -76.0)
	_municion.draw.connect(_dibujar_municion)
	_capa.add_child(_municion)
	_aviso = Label.new()
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_aviso.offset_top = 70.0
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.add_theme_font_size_override("font_size", 22)
	_aviso.add_theme_color_override("font_color", TEXTO_COLOR)
	_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_aviso.add_theme_constant_override("outline_size", 6)
	_aviso.visible = false
	_capa.add_child(_aviso)
	_texto = Label.new()
	_texto.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_texto.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_texto.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_texto.offset_right = -10.0
	_texto.offset_bottom = -6.0
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_texto.add_theme_font_size_override("font_size", 14)
	_texto.add_theme_color_override("font_color", TEXTO_COLOR)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 4)
	_capa.add_child(_texto)
