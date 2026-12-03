class_name Sonidos
extends RefCounted

# Casi no hay archivos de audio en el juego: los sonidos cortos se arman en codigo y se
# guardan la primera vez que se piden (salvo ARCHIVOS).

const MUESTRAS := 22050

static var _sonidos := {}
# Los sonidos son globales: cada escena toca los que le tocan, sin listas por escena

# Los que vienen de archivo (se piden por nombre, como los armados). Casi todos son de Splice,
# comprimidos a ogg mono 44.1 kHz; la lista con origen y licencia esta en docs/sonidos.csv.
# Si un nombre esta aqui, gana sobre el que se arma en codigo en sonido().
const ARCHIVOS := {
	"paso_interior": "res://audio/jugador/paso_interior.ogg",   # pasos dentro de tiendas y casas (SonidosJugador)
	"paso_tierra": "res://audio/jugador/paso_tierra.ogg",   # tierra y pasto (SonidosJugador)
	"lanzar": "res://audio/jugador/lanzar.ogg",   # al arrojar un objeto (Lanzador)
	"salto": "res://audio/jugador/salto.ogg",   # al brincar (SonidosJugador)
	"juntar": "res://audio/items/juntar.ogg",   # al recoger un objeto (WorldItem)
	"reja": "res://audio/mundo/reja.ogg",   # reja que se abre al entrar a una fortaleza (EntradaJefe)
	"cortina": "res://audio/mundo/cortina.ogg",   # se cierran las tiendas (MapPuntos)
	"campanadas": "res://audio/mundo/campanadas.ogg",   # varias campanadas: aviso del atardecer (Supervivencia). "campana" sola (un toque) sigue armada abajo
	"ya_salieron": "res://audio/mundo/ya_salieron.ogg",   # bajito, al anochecer cuando salen los zombis (AmbienteMundo)
	"ui_mover": "res://audio/ui/ui_nav.ogg",   # navegar menus e inventario
	# El menu de pausa (InventoryUI y sus paginas), Splice, JJ 2026-11-26
	"menu_abrir": "res://audio/ui/menu_abrir.ogg",   # abrir el menu (FORTHENIGHT_fx_video_game)
	"menu_pestana": "res://audio/ui/menu_pestana.ogg",   # cambiar de pestaña o de parte (SlideSwitch_BW.61359)
	"menu_mover": "res://audio/ui/menu_mover.ogg",   # flechas entre cosas del menu (ArcadeGameButton_S011TE.16)
	"menu_hoja": "res://audio/ui/menu_hoja.ogg",   # cambiar de hoja en el Diario y el Bestiario (ESM_Horror_Game_UI_Organic_Paper_Page_Turn_Single_Flip_6)
	"menu_elegir": "res://audio/ui/menu_elegir.ogg",   # escoger algo con Enter (KSHMR_sok5_fx_video_game_synth_select_F)
	"noche_zombis": "res://audio/ambiente/noche_zombis.ogg",   # viento lejano de noche con zombis cerca (AmbienteMundo)
	"rugido": "res://audio/zombis/rugido.ogg",
	"rugido_corto": "res://audio/zombis/rugido_corto.ogg",
	"disparo_pistola": "res://audio/weapons/disparo_pistola.ogg",   # Splice (antes pistol_shot.wav, CC0); Pistola.gd
	# La recarga de la pistola (Pistola._seguir_recarga), grabados (CC0)
	"recarga_suelta": "res://audio/weapons/pistol_mag_drop.wav",  # sale con el cargador (Cargador.gd)
	"recarga_mete": "res://audio/weapons/pistol_clip_insert.wav",
	"recarga_cierra": "res://audio/weapons/pistol_cock.wav",
	# El Sotano (Raw Signal: Casino & Slots LITE, libres para juegos, sin atribucion; no se
	# redistribuyen sueltos). Los MP3 de la misma carpeta llevan .gdignore
	"slot_palanca": "res://audio/casino-effects/RawSignalCasinoLite/WAV/slot_lever_pull_01.wav",
	"slot_carrete": "res://audio/casino-effects/RawSignalCasinoLite/WAV/slot_reel_stop_01.wav",
	"slot_boton": "res://audio/casino-effects/RawSignalCasinoLite/WAV/slot_spin_button_01.wav",
	"slot_gana": "res://audio/casino-effects/RawSignalCasinoLite/WAV/slot_win_small_01.wav",
	"slot_gana_grande": "res://audio/casino-effects/RawSignalCasinoLite/WAV/slot_win_big_01.wav",
	"slot_premio_mayor": "res://audio/casino-effects/RawSignalCasinoLite/WAV/slot_jackpot_alarm_01.wav",
	"monedas_caen": "res://audio/casino-effects/RawSignalCasinoLite/WAV/coin_payout_pour_01.wav",
	"ficha_cae": "res://audio/casino-effects/RawSignalCasinoLite/WAV/coin_single_drop_01.wav",
	"apuesta_sube": "res://audio/casino-effects/RawSignalCasinoLite/WAV/ui_bet_up_01.wav",
	"carta": "res://audio/casino-effects/RawSignalCasinoLite/WAV/card_deal_01.wav",
	"ficha_mesa": "res://audio/casino-effects/RawSignalCasinoLite/WAV/chip_single_place_01.wav",
	"caballitos": "res://audio/casino-effects/RawSignalCasinoLite/WAV/dice_roll_table_01.wav",
	# El ambiente del Sotano (Splice, Alan 2026-11-19; tools/audio/a_ogg.sh). Los bucles los arma
	# Sotano._armar_ambiente; los festejos son tres pedazos de "BRS Crowd Cheers The Boat Drunk"
	"ambiente_casino": "res://audio/sotano/ambiente_casino.ogg",   # CasinoCrowdWalla_SFXB.20
	"platica_barra": "res://audio/sotano/platica_barra.ogg",       # ESM interior bar chatter walla
	"botellas_chocan": "res://audio/sotano/botellas_chocan.ogg",   # ESM glass clink bottle cheers 05
	"zumbido_neon": "res://audio/sotano/zumbido_neon.ogg",         # SPLC-4472 fluorescent hum
	"goteo_bano": "res://audio/sotano/goteo_bano.ogg",             # ASO foley dripping water 02
	"festejo_1": "res://audio/sotano/festejo_1.ogg",
	"festejo_2": "res://audio/sotano/festejo_2.ogg",
	"festejo_3": "res://audio/sotano/festejo_3.ogg",
	"musica_cumbia": "res://audio/sotano/musica_cumbia.ogg",       # stack "Cumbia del Sotano" mezclado
	# Splice (Epic Stock Media), comprimidos a ogg mono 44.1 kHz (ffmpeg, pico a -1.5 dB)
	"morir_zombi": "res://audio/zombis/morir_zombi.ogg",   # S-008
	"zombi_alerta": "res://audio/zombis/zombi_alerta.ogg",   # S-045: te detecta y pasa a perseguir
	"zombi_mordida": "res://audio/zombis/zombi_mordida.ogg",   # S-048: el ataque
	"zombi_quejido": "res://audio/zombis/zombi_quejido.ogg",   # S-050: golpe sin morir
	"latido": "res://audio/jugador/latido.ogg",   # S-054: un latido (lub-dub); se repite mas rapido con menos vida
	"paso_asfalto": "res://audio/jugador/paso_asfalto.ogg",   # S-051: un paso; la cadencia y el tono los pone quien lo toca
	"chillido": "res://audio/lombrices/chillido.ogg",   # S-090: la Madre recibe dano
	"chillido_muerte": "res://audio/lombrices/chillido_muerte.ogg",   # S-090: la Madre muere (dragon, 3.2 s)
	"madre_rugido": "res://audio/lombrices/madre_rugido.ogg",   # el rugido (resoplido) ocasional de la Madre
	"madre_escupe": "res://audio/lombrices/madre_escupe.ogg",   # la Madre escupe baba o pare crias
	# La Madre, segunda tanda (Splice, 2026-11-19, docs/sonidos.csv S-091 y S-138 a S-144). "chapoteo" era
	# sintetico; solo lo usa ella, asi que el archivo lo reemplaza en sus seis llamadas
	"chapoteo": "res://audio/lombrices/madre_chapoteo.ogg",   # S-091: entra, sale, surge del charco
	"madre_retumbo": "res://audio/lombrices/madre_retumbo.ogg",   # S-138: el aviso bajo tierra (mordida y embestida)
	"madre_mordida": "res://audio/lombrices/madre_mordida.ogg",   # S-139: la mordida que sale del piso
	"madre_embiste": "res://audio/lombrices/madre_embiste.ogg",   # S-140: arranca cada pasada de la embestida
	"madre_carne": "res://audio/lombrices/madre_carne.ogg",   # S-141: le pegas a un saco o a su carne
	"madre_saco_revienta": "res://audio/lombrices/madre_saco_revienta.ogg",   # S-142: revienta un saco
	"madre_desploma": "res://audio/lombrices/madre_desploma.ogg",   # S-143: cae tirada o aturdida
	"madre_deshace": "res://audio/lombrices/madre_deshace.ogg",   # S-144: se deshace al morir
	# Pelea y jefes: antes generados en código, ahora de Splice (2026-11-19, docs/sonidos.csv S-145 a S-155).
	# Los nombres no cambian, así que todos los que los usaban suenan con el archivo sin tocar su código
	"golpe": "res://audio/zombis/golpe.ogg",   # S-145: puñetazo del Panzón, la Catrina, el pompón, la puerta del refugio
	"squelch": "res://audio/zombis/squelch.ogg",   # S-146: espadazo a lombrices, sal, Panzón
	"reventar": "res://audio/zombis/reventar.ogg",   # S-147: el zombi revienta; la Catrina
	"gemido": "res://audio/zombis/gemido.ogg",   # S-148: el Saltabardas
	"boom": "res://audio/ui/boom.ogg",   # S-149: título de la defensa ganada, revelación del tazo
	"fizz": "res://audio/items/fizz.ogg",   # S-150: la sal quema lombrices; la Catrina
	"carton": "res://audio/catrina/carton.ogg",   # S-152: la Mojiganga y sus rompibles
	"carrizo": "res://audio/catrina/carrizo.ogg",   # S-153
	"grito_catrina": "res://audio/catrina/grito_catrina.ogg",   # S-154: sirena agresiva + rugido grave, 2.7 s
	"pisoton": "res://audio/catrina/pisoton.ogg",   # S-155
	"crias_enjambre": "res://audio/lombrices/crias_enjambre.ogg",   # 10 o mas crias yendo hacia ti (EnjambreLombrices._rumor)
	"ronda_gana": "res://audio/arcade/ronda_gana.ogg",   # S-067
	"ronda_inicia": "res://audio/arcade/ronda_inicia.ogg",   # S-067: DefensaTinaco._aplicar_noche
	"headshot_zombi": "res://audio/zombis/headshot_zombi.ogg",   # un balazo a la cabeza mata a un zombi (Zombie.recibir_golpe)
	"impacto_bala_zombi": "res://audio/weapons/impacto_bala_zombi.ogg",   # S-058: el balazo pega en un zombi (Pistola.gd). El de pared no va
	"respiracion_cansada": "res://audio/jugador/respiracion_cansada.ogg",   # S-053: loop; SonidosJugador.gd
	"comer": "res://audio/items/comer.ogg",   # S-076: ver usar_item() y InventoryItemData.sonido_de_uso()
	"beber": "res://audio/items/beber.ogg",
	"curar": "res://audio/items/curar.ogg",   # el botiquin y las medicinas
	"vida_sube": "res://audio/items/vida_sube.ogg",   # al final de los tres de arriba si de veras subio la vida
	# Ambientes en loop (LOOPS): el de dia en todo el mapa (AmbienteMundo.gd), los otros en un lugar (AmbienteZona.gd)
	"ambiente_dia": "res://audio/ambiente/ambiente_dia.ogg",   # S-079
	"ambiente_tianguis": "res://audio/ambiente/ambiente_tianguis.ogg",
	"ambiente_noche": "res://audio/ambiente/ambiente_noche.ogg",   # S-078: grillos de noche (AmbienteMundo)
	"susto_noche": "res://audio/ambiente/susto_noche.ogg",   # suena al azar de noche en el mapa para dar miedo (AmbienteMundo)
	"misterio_zombis": "res://audio/ambiente/misterio_zombis.ogg",   # al azar cerca de varios zombis, para dar misterio (AmbienteMundo)
	"ambiente_multitud": "res://audio/ambiente/ambiente_multitud.ogg",   # lugares con mucho NPC: el tianguis y la favela (Colonia._tianguis)
	"ambiente_cueva": "res://audio/ambiente/ambiente_cueva.ogg",   # cuevas y subterraneos: la arena de la Madre del Carcamo (MadreCarcamo._ready)
	"agua_fluyendo": "res://audio/ambiente/agua_fluyendo.ogg",   # agua corriendo, bajito, en esas cuevas
	"fuego_loop": "res://audio/weapons/fuego_loop.ogg",   # fuego de la molotov y de los botes prendidos (ZonaLombrices)
	"molotov_vidrio": "res://audio/weapons/molotov_vidrio.ogg",   # S-062: la botella molotov cae y se rompe (Arrojadizo._reventar)
	"bloqueo": "res://audio/weapons/bloqueo.ogg",   # S-061: golpe mientras bloqueas con la espada (Player.recibir_dano)
	"casquillo": "res://audio/weapons/casquillo.ogg",   # S-059 (Casquillo.gd)
	"recarga": "res://audio/weapons/recarga.ogg",   # S-005: la recarga suelta, sin conectar todavia (la pistola usa recarga_suelta/mete/cierra)
	# Los especiales de la espada, escogidos por JJ en Splice (2026-11-17, Epic Stock Media):
	"golpe_giratorio": "res://audio/weapons/espadazo_giro.ogg",   # el giro aereo (trebuchet_swing_complex_large_airy_07)
	"espadazo_tajo": "res://audio/weapons/espadazo_tajo.ogg",   # el tajo cargado (longsword_medium_attack_slash_scrape_05)
	"espadazo_dash": "res://audio/weapons/espadazo_estocada.ogg",   # la estocada aerea, Shift (longsword_..._scrape_06)
	"muerte": "res://audio/jugador/muerte.ogg",   # S-055: te desmayas (Supervivencia._desmayarse)
	"logro": "res://audio/arcade/logro.ogg",   # un logro (hazana) da un trofeo (Hazanas._trofeo)
	"comprar": "res://audio/items/comprar.ogg",   # S-071: compras algo en una tienda (Interior._comprar)
	"mejora_maxima": "res://audio/arcade/mejora_maxima.ogg",   # S-069: la mejora llega a su nivel maximo (MejorasUI.comprar)
	"mejora_compra": "res://audio/arcade/mejora_compra.ogg",   # S-069: compras una mejora (MejorasUI.comprar)
	"ambiente_cancha": "res://audio/ambiente/ambiente_cancha.ogg",   # la cancha de Santa Mugre y la plaza de la favela, de dia
	# La cucarrata y sus crias (Splice, 2026-11-18; audio/cucarrata/, docs/sonidos.csv S-106 a S-136)
	"cucarrata_ronda": "res://audio/cucarrata/cucarrata_ronda.ogg",   # S-106: sus patas rondando la bodega, loop (JefeCucarrata._sonar_loop)
	"cucarrata_despierta": "res://audio/cucarrata/cucarrata_despierta.ogg",   # S-107: te ve y despierta (JefeCucarrata._despertar)
	"cucarrata_grita": "res://audio/cucarrata/cucarrata_grita.ogg",   # S-108/S-125: el aviso antes del salto, y al voltearse
	"cucarrata_mordida": "res://audio/cucarrata/cucarrata_mordida.ogg",   # S-109: el salto te muerde
	"cucarrata_aterriza": "res://audio/cucarrata/cucarrata_aterriza.ogg",   # S-110: cae del salto, el aguijon pega en el piso, se voltea
	"cucarrata_pare": "res://audio/cucarrata/cucarrata_pare.ogg",   # S-111: cada pujo pariendo (Cucarrata.parir)
	"cucarrata_cria_sale": "res://audio/cucarrata/cucarrata_cria_sale.ogg",   # S-112: sale cada cria (Cucarrata.parir)
	"cucarrata_despega": "res://audio/cucarrata/cucarrata_despega.ogg",   # S-113: despega en la fase 2
	"cucarrata_alas": "res://audio/cucarrata/cucarrata_alas.ogg",   # S-114: las alas volando, loop
	"cucarrata_vuela_grito": "res://audio/cucarrata/cucarrata_vuela_grito.ogg",   # S-115: chillido cada tanto volando
	"cucarrata_aguijon_aviso": "res://audio/cucarrata/cucarrata_aguijon_aviso.ogg",   # S-116: se para en vertical para picar (el aviso para rodar)
	"cucarrata_picada": "res://audio/cucarrata/cucarrata_picada.ogg",   # S-117: se lanza con el aguijon
	"cucarrata_aguijonazo": "res://audio/cucarrata/cucarrata_aguijonazo.ogg",   # S-118: el aguijon te pega
	"cucarrata_bala_caparazon": "res://audio/cucarrata/cucarrata_bala_caparazon.ogg",   # S-120: balazo en el caparazon volando
	"cucarrata_cambio_fase": "res://audio/cucarrata/cucarrata_cambio_fase.ogg",   # S-121: cambia de fase
	"cucarrata_patalea": "res://audio/cucarrata/cucarrata_patalea.ogg",   # S-123: boca arriba pataleando, loop
	"cucarrata_machete_panza": "res://audio/cucarrata/cucarrata_machete_panza.ogg",   # S-124: machetazo en la panza tumbada
	"cucarrata_muere": "res://audio/cucarrata/cucarrata_muere.ogg",   # S-126: se muere
	"cucarrata_cae_muerta": "res://audio/cucarrata/cucarrata_cae_muerta.ogg",   # S-122/S-127: el caparazon pega en el piso (tumbada o muerta)
	"rata_corretea": "res://audio/cucarrata/rata_corretea.ogg",   # S-128: chillido de la rata cria corriendo (CriaCucarrata)
	"rata_brinca": "res://audio/cucarrata/rata_brinca.ogg",   # S-129: la rata brinca a morder
	"rata_mordida": "res://audio/cucarrata/rata_mordida.ogg",   # S-130: la rata te muerde
	"rata_muere": "res://audio/cucarrata/rata_muere.ogg",   # S-131: muere la rata
	"cucaracha_zumbido": "res://audio/cucarrata/cucaracha_zumbido.ogg",   # S-132: zumbido de la cucaracha cria volando
	"cucaracha_aviso": "res://audio/cucarrata/cucaracha_aviso.ogg",   # S-133: la cucaracha se prepara para picar
	"cucaracha_picada": "res://audio/cucarrata/cucaracha_picada.ogg",   # S-134: la cucaracha se lanza
	"cucaracha_explota": "res://audio/cucarrata/cucaracha_explota.ogg",   # S-135: revienta (chapoteo + chispa de Serenol)
	"cucaracha_muere": "res://audio/cucarrata/cucaracha_muere.ogg",   # S-136: muere aplastada
}

# Los que se repiten solos (ya vienen con el final empalmado con el principio)
const LOOPS := ["ambiente_dia", "ambiente_noche", "ambiente_tianguis", "ambiente_cancha", "ambiente_multitud",
	"ambiente_cueva", "noche_zombis", "agua_fluyendo", "fuego_loop", "respiracion_cansada",
	"cucarrata_ronda", "cucarrata_alas", "cucarrata_patalea"]

# Sonidos con varias tomas: `sonido()` elige una al azar cada vez que lo piden (los que
# llaman solo pasan el nombre). Cada archivo se carga una vez.
const VARIANTES := {
	# El golpe que acierta en un zombi. golpe_3.ogg se quito (2026-11-16): su cuerpo esta 9 dB
	# abajo de los otros y un chasquido llega al pico, asi que no se puede igualar sin saturarlo
	"whack": [
		"res://audio/weapons/golpe_1.ogg",
		"res://audio/weapons/golpe_2.ogg",
	],
	"tinaco_golpe": [   # S-064: un zombi le pega al tinaco (TinacoDefensa.recibir_golpe)
		"res://audio/defensa/tinaco_golpe_1.ogg",
		"res://audio/defensa/tinaco_golpe_2.ogg",
	],
	"machetazo": [   # el swing de la espada y del puño (S-057), suena tambien al pegar
		"res://audio/weapons/swing_1.ogg",
		"res://audio/weapons/swing_2.ogg",
		"res://audio/weapons/swing_3.ogg",   # el que era de la estocada (2026-11-17)
	],
	"dolor": [   # S-006 y S-056: el quejido del jugador al recibir dano
		"res://audio/jugador/dolor_1.ogg",
		"res://audio/jugador/dolor_2.ogg",
		"res://audio/jugador/dolor_3.ogg",
		"res://audio/jugador/dolor_4.ogg",
	],
	# S-119: la cucarrata herida (JefeCucarrata._herir, no mas de uno cada DOLOR_CADA_MS)
	"cucarrata_herida": [
		"res://audio/cucarrata/cucarrata_herida_1.ogg",
		"res://audio/cucarrata/cucarrata_herida_2.ogg",
		"res://audio/cucarrata/cucarrata_herida_3.ogg",
	],
}

# Cupo de rugidos: con una horda de 15 todos querian rugir a la vez y tapaban todo.
# Nunca suenan mas de RUGIDOS_MAX juntos, y entre uno y otro pasan RUGIDO_SEPARA s.
# Los cortos (aviso de ataque) tienen su propio cupo, mas suelto, porque te dicen algo.
const RUGIDOS_MAX := 2
const RUGIDO_SEPARA := 2.5
const CORTOS_MAX := 3
const CORTO_SEPARA := 0.35
# El grito de "te vi" (zombi_alerta, 3 s): si te ven varios a la vez no gritan todos
const ALERTAS_MAX := 2
const ALERTA_SEPARA := 1.5
const CUPOS := {
	"rugido": [RUGIDOS_MAX, RUGIDO_SEPARA],
	"rugido_corto": [CORTOS_MAX, CORTO_SEPARA],
	"zombi_alerta": [ALERTAS_MAX, ALERTA_SEPARA],
}
static var _sonando := {"rugido": [], "rugido_corto": [], "zombi_alerta": []}   # cuando acaba cada uno (ms)
static var _ultimo := {"rugido": -100000, "rugido_corto": -100000, "zombi_alerta": -100000}


# true si `nombre` ("rugido", "rugido_corto" o "zombi_alerta") puede sonar ahora, y lo aparta
static func turno(nombre: String, tono := 1.0) -> bool:
	if not _sonando.has(nombre):
		return true
	var stream := sonido(nombre)
	if stream == null:
		return false
	var ahora := Time.get_ticks_msec()
	var cupo: Array = CUPOS[nombre]
	var lista: Array = _sonando[nombre]
	lista = lista.filter(func(fin: int) -> bool: return fin > ahora)
	_sonando[nombre] = lista
	if lista.size() >= int(cupo[0]):
		return false
	if ahora - int(_ultimo[nombre]) < int(float(cupo[1]) * 1000.0):
		return false
	_ultimo[nombre] = ahora
	lista.append(ahora + int(stream.get_length() / maxf(tono, 0.1) * 1000.0))
	return true


static func sonido(nombre: String) -> AudioStream:
	if VARIANTES.has(nombre):
		var tomas: Array = VARIANTES[nombre]
		var ruta: String = tomas[randi() % tomas.size()]
		if not _sonidos.has(ruta):
			_sonidos[ruta] = load(ruta)
		return _sonidos[ruta]
	if not _sonidos.has(nombre):
		if ARCHIVOS.has(nombre):
			var cargado: AudioStream = load(ARCHIVOS[nombre])
			if cargado is AudioStreamOggVorbis and LOOPS.has(nombre):
				cargado.loop = true
			_sonidos[nombre] = cargado
			return cargado
		match nombre:
			"paso":
				_sonidos[nombre] = _tono(880.0, 0.035, 0.0, 0.5)
			"boton":
				_sonidos[nombre] = _tono(220.0, 0.05, -60.0, 0.6)
			"moneda":
				_sonidos[nombre] = _tono(1500.0, 0.06, 900.0, 0.5)
			"perder":
				_sonidos[nombre] = _tono(300.0, 0.45, -180.0, 0.5)
			"silbido":
				_sonidos[nombre] = _tono(500.0, 0.9, 1400.0, 0.2)
			"trueno":
				_sonidos[nombre] = _ruido(0.8, 0.35, 3.0)
			"machetazo":
				_sonidos[nombre] = _ruido(0.14, 0.8, 1.5)
			"ladrido":
				_sonidos[nombre] = _tono(420.0, 0.11, -200.0, 0.7)
			# El golpe seco de antes, para lo que no es carne: forzar la cortina de la bodega,
			# el martillazo del taller. "whack" ya es el golpe que acierta en un zombi (archivos)
			"whack", "golpe_seco":
				_sonidos[nombre] = _whack()
			"bloqueo":
				_sonidos[nombre] = _bloqueo()
			"casquillo":
				_sonidos[nombre] = _casquillo()
			# La palomita (Arrojadizo PALOMITA): el iiiii de oidos despues del trueno
			"zumbido_oidos":
				_sonidos[nombre] = _zumbido_oidos()
			# La bocina (Senuelo): su musica en bucle y el boop al apagarse
			"bocina_musica":
				_sonidos[nombre] = _bocina_musica()
			"bocina_apaga":
				_sonidos[nombre] = _tono(620.0, 0.45, -540.0, 0.45)
			# Las campanas de Santa Mugre (scripts/mapa/Campana.gd): la de la parroquia y la de la escuela
			"campana":
				_sonidos[nombre] = _campana(196.0, 3.2, 0.5)
			"campana_escuela":
				_sonidos[nombre] = _campana(880.0, 0.9, 0.4)
			# La Madre del Carcamo y sus crias (scripts/lombrices/)
			"chillido":
				_sonidos[nombre] = _chillido()
			"chapoteo":
				_sonidos[nombre] = _chapoteo()
			# La Mojiganga (scripts/catrina/): carton que cruje, carrizo que rechina, su grito y el pisoton
			# La libreta del Nocturno: un lapiz que raya papel
			"lapiz":
				_sonidos[nombre] = _lapiz()
			"dolor":
				_sonidos[nombre] = _tono(190.0, 0.22, -70.0, 0.6)
			"morir_zombi":
				_sonidos[nombre] = _tono(120.0, 0.6, -80.0, 0.6)
			"campana":
				_sonidos[nombre] = _tono(620.0, 1.6, -8.0, 0.4)
			# Menus e inventario: survival horror de los 90 (clics secos, campanitas
			# metalicas con eco, estatica que crece). Hechos aqui, no sacados de ningun juego.
			"ui_mover":
				_sonidos[nombre] = _ui_mover()
			"ui_aceptar":
				_sonidos[nombre] = _ui_aceptar()
			"ui_cancelar":
				_sonidos[nombre] = _ui_cancelar()
			"ui_error":
				_sonidos[nombre] = _ui_error()
			"inv_abrir":
				_sonidos[nombre] = _inv_abrir()
			"inv_cerrar":
				_sonidos[nombre] = _inv_cerrar()
			"inv_girar":
				_sonidos[nombre] = _inv_girar()
			"inv_examinar":
				_sonidos[nombre] = _inv_examinar()
			"inv_usar":
				_sonidos[nombre] = _inv_usar()
			"inv_combinar":
				_sonidos[nombre] = _inv_combinar()
			"mapa_abrir":
				_sonidos[nombre] = _papel(0.38, 41)
			"mapa_cerrar":
				_sonidos[nombre] = _papel(0.24, 43)
			"ui_jugar":
				_sonidos[nombre] = _ui_jugar()
			"ui_azar":
				_sonidos[nombre] = _ui_azar()
			"inicio_partida":
				_sonidos[nombre] = _inicio_partida()
			"menu_aparece":
				_sonidos[nombre] = _menu_aparece()
			"ambiente_menu":
				_sonidos[nombre] = _ambiente_menu()
			# Abrir una bolsa especial de Takis (TazoRevelacion.gd)
			"bolsa_abrir":
				_sonidos[nombre] = _papel(0.32, 91)
			"tazo_tiembla":
				_sonidos[nombre] = _tazo_tiembla()
			"destello":
				_sonidos[nombre] = _destello()
			"brillo":
				_sonidos[nombre] = _brillo()
			"retumbo":
				_sonidos[nombre] = _retumbo()
			"zumbido":
				_sonidos[nombre] = _zumbido()
			# Las lamparas de tubo de las oficinas del palacio (PalacioOficinas): su zumbido en bucle y el
			# chispazo cuando una que parpadea vuelve a prender
			"fluorescente":
				_sonidos[nombre] = _fluorescente()
			"chispa":
				_sonidos[nombre] = _chispa()
			# Recoger una cajita de botin o una moneda (CajaBotin.gd)
			"botin":
				_sonidos[nombre] = _botin()
			"disparo", "disparo_1":
				_sonidos[nombre] = _disparo(0)
			"disparo_2":
				_sonidos[nombre] = _disparo(1)
			"disparo_3":
				_sonidos[nombre] = _disparo(2)
			"disparo_4":
				_sonidos[nombre] = _disparo(3)
			"recarga":
				_sonidos[nombre] = _recarga()
			"cortina":
				_sonidos[nombre] = _cortina()
			"cortina_tope":
				_sonidos[nombre] = _cortina_tope()
			# Cada letra de la caja de dialogo (dialogue_box.gd)
			"blip":
				_sonidos[nombre] = _tono(660.0, 0.03, -120.0, 0.25)
	return _sonidos[nombre]


# Campanita de arcade: dos notas cuadradas que suben, la segunda con mas cola
static func _botin() -> AudioStreamWAV:
	var notas := [[1318.5, 0.0, 0.05], [1975.5, 0.045, 0.16]]   # Mi6 y Si6: hz, desde s, dura s
	var salida := PackedFloat32Array()
	salida.resize(int(0.22 * MUESTRAS))
	for nota: Array in notas:
		var inicio := int(nota[1] * MUESTRAS)
		var cuantas := int(nota[2] * MUESTRAS)
		var fase := 0.0
		for i in cuantas:
			if inicio + i >= salida.size():
				break
			var t := float(i) / cuantas
			fase += nota[0] / MUESTRAS
			salida[inicio + i] += (1.0 if fmod(fase, 1.0) < 0.5 else -1.0) * 0.28 * pow(1.0 - t, 1.5)
	return _a_wav(salida)


# Toca `nombre` una vez colgado de `donde` y se borra al terminar. Suena aunque el
# juego este en pausa (el inventario pausa el arbol).
# Un loop de ambiente que acompana a `donde` mientras exista (la arena de la Madre, una cueva).
# Devuelve el reproductor, o null si ese sonido no existe
static func ambiente(donde: Node, nombre: String, volumen_db := -14.0) -> AudioStreamPlayer:
	var stream := sonido(nombre)
	if donde == null or stream == null:
		return null
	var voz := AudioStreamPlayer.new()
	voz.stream = stream
	voz.volume_db = volumen_db
	voz.process_mode = Node.PROCESS_MODE_PAUSABLE
	donde.add_child(voz)
	voz.play(randf() * stream.get_length())
	return voz


# Usar algo de la mochila (comer, beber o curar segun el item) y, si de veras subio la vida
# (`subio` > 0), al terminar suena el aviso de que sube (vida_sube)
# beber.ogg y curar.ogg vienen 7 dB mas fuertes que comer.ogg (mezcla 2026-11-17)
const USO_AJUSTE := {"beber": -5.0, "curar": -4.0}


static func usar_item(donde: Node, item: InventoryItemData, subio: int, volumen_db := -4.0) -> void:
	if donde == null or not donde.is_inside_tree() or item == null:
		return
	var uso := item.sonido_de_uso()
	var stream := sonido(uso)
	if stream == null:
		return
	var voz := AudioStreamPlayer.new()
	voz.stream = stream
	voz.volume_db = volumen_db + USO_AJUSTE.get(uso, 0.0)
	voz.process_mode = Node.PROCESS_MODE_ALWAYS
	voz.finished.connect(func() -> void:
		if subio > 0 and is_instance_valid(donde) and donde.is_inside_tree():
			tocar(donde, "vida_sube", volumen_db - 2.0)
		voz.queue_free())
	donde.add_child(voz)
	voz.play()


static func tocar(donde: Node, nombre: String, volumen_db := 0.0, tono := 1.0) -> void:
	if donde == null or not donde.is_inside_tree():
		return
	var stream := sonido(nombre)
	# Sin sonido (nombre que no existe) el reproductor nunca acaba y se quedaria colgado
	if stream == null:
		return
	var voz := AudioStreamPlayer.new()
	voz.stream = stream
	voz.volume_db = volumen_db
	voz.pitch_scale = tono
	voz.process_mode = Node.PROCESS_MODE_ALWAYS
	voz.finished.connect(voz.queue_free)
	# Si se cierra el juego mientras suena, su reproduccion quedaba viva en el AudioServer y Godot
	# avisaba de fugas al salir (AudioStreamPlayback... "leaked at exit")
	voz.tree_exiting.connect(voz.stop)
	donde.add_child(voz)
	voz.play()


# Como tocar(), pero el reproductor cuelga de la raiz: sigue sonando aunque `desde` se borre
# en ese mismo cuadro (un objeto que recoges) o se cambie de escena (la reja de una fortaleza)
static func tocar_suelto(desde: Node, nombre: String, volumen_db := 0.0, tono := 1.0) -> void:
	if desde == null or not desde.is_inside_tree():
		return
	tocar(desde.get_tree().root, nombre, volumen_db, tono)


# --- Menus e inventario ------------------------------------------------------

# Cursor: un tic corto y brillante con un clic encima
static func _ui_mover() -> AudioStreamWAV:
	var b := _vacio(0.06)
	var azar := RandomNumberGenerator.new()
	azar.seed = 47
	var fase := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		fase += 1750.0 / MUESTRAS
		var clic := (azar.randf_range(-1.0, 1.0) if t < 0.003 else 0.0) * 0.4
		b[i] = sin(fase * TAU) * exp(-t * 90.0) * 0.45 + clic
	return _a_wav(_eco(b, [19, 29], 0.25, 0.08, 0.3))


# No se puede: dos zumbidos graves desafinados
static func _ui_error() -> AudioStreamWAV:
	var b := _vacio(0.24)
	var f1 := 0.0
	var f2 := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		f1 += 110.0 / MUESTRAS
		f2 += 117.0 / MUESTRAS
		var golpe := 1.0 if t < 0.09 or (t > 0.13 and t < 0.22) else 0.0
		var cuadrada := (1.0 if fmod(f1, 1.0) < 0.5 else -1.0) + (1.0 if fmod(f2, 1.0) < 0.5 else -1.0)
		b[i] = cuadrada * 0.15 * golpe   # 0.24 sonaba 7 dB sobre los demas de la UI (mezcla 2026-11-17)
	return _a_wav(_eco(b, [31], 0.2, 0.06, 0.2))


# Abrir: un pestillo de dos tiempos (clic-clac), el primero agudo y el segundo firme
static func _inv_abrir() -> AudioStreamWAV:
	var b := _vacio(0.16)
	b = _mezclar(b, _clic(2600.0, 140.0, 0.35, 61), 0.0)
	b = _mezclar(b, _clic(1250.0, 90.0, 0.6, 62), 0.07)
	return _a_wav(_eco(b, [23, 37], 0.3, 0.12, 0.25))


# Cerrar: un solo clic grave y sordo con un poco de cuerpo abajo
static func _inv_cerrar() -> AudioStreamWAV:
	var b := _vacio(0.14)
	b = _mezclar(b, _clic(320.0, 70.0, 0.6, 63), 0.0)
	var fase := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		fase += 70.0 / MUESTRAS
		b[i] += sin(fase * TAU) * exp(-t * 35.0) * 0.35
	return _a_wav(_eco(b, [29, 43], 0.3, 0.12, 0.2))


# Cambiar de objeto: el tic mas ligero de todos
static func _inv_girar() -> AudioStreamWAV:
	return _a_wav(_eco(_clic(2200.0, 180.0, 0.4, 64), [17], 0.2, 0.05, 0.15))


# Un clic limpio: un chasquido de 2.5 ms (ruido filtrado) y un cuerpo seno que se
# apaga rapido segun `caida`. Sin cola de ruido, para que no suene a barrido.
static func _clic(frecuencia: float, caida: float, volumen: float, semilla: int) -> PackedFloat32Array:
	var b := _vacio(minf(6.0 / caida + 0.01, 0.12))
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var ruido := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), 0.7)
		var chasquido := ruido * (1.0 - minf(t / 0.0025, 1.0)) * 0.6
		b[i] = (sin(TAU * frecuencia * t) * exp(-t * caida) + chasquido) * volumen
	return b


# Suma `fuente` a una copia de `destino` desde `desde` segundos (los Packed se pasan por valor)
static func _mezclar(destino: PackedFloat32Array, fuente: PackedFloat32Array, desde: float) -> PackedFloat32Array:
	var inicio := int(desde * MUESTRAS)
	for i in fuente.size():
		if inicio + i >= destino.size():
			break
		destino[inicio + i] += fuente[i]
	return destino


# Ambiente del menu: zumbido grave y viento lejano que se repiten sin costura.
# Las frecuencias son multiplos de 1/LARGO Hz para que cada una cierre ciclos
# completos en el bucle; el viento se funde de su final a su principio.
static func _ambiente_menu() -> AudioStreamWAV:
	const LARGO := 8.0
	const FUNDIDO := 0.5
	var cuantas := int(LARGO * MUESTRAS)
	var b := _vacio(LARGO)
	var tonos: Array[float] = [55.0, 82.5, 110.125]
	var pesos: Array[float] = [0.5, 0.22, 0.12]
	var azar := RandomNumberGenerator.new()
	azar.seed = 81
	var extra := int(FUNDIDO * MUESTRAS)
	var viento := PackedFloat32Array()
	viento.resize(cuantas + extra)
	var bajo := 0.0
	var mas_bajo := 0.0
	for i in viento.size():
		bajo = lerpf(bajo, azar.randf_range(-1.0, 1.0), 0.04)
		mas_bajo = lerpf(mas_bajo, bajo, 0.08)
		viento[i] = mas_bajo
	# El pedazo de mas al final se funde sobre el principio: el ruido cierra el bucle
	for i in extra:
		var f := float(i) / extra
		viento[i] = lerpf(viento[cuantas + i], viento[i], f)
	for i in cuantas:
		var t := float(i) / MUESTRAS
		var lfo := 0.75 + 0.25 * sin(TAU * t / LARGO)
		var dron := 0.0
		for k in tonos.size():
			dron += sin(TAU * tonos[k] * t) * pesos[k]
		var rafaga := 0.55 + 0.45 * sin(TAU * t * 2.0 / LARGO + 1.3)
		b[i] = dron * lfo * 0.5 + viento[i] * rafaga * 2.2
	var wav := _a_wav(b)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = cuantas
	return wav


# Examinar: un zumbido grave que se abre, como acercarse a algo
static func _inv_examinar() -> AudioStreamWAV:
	var b := _vacio(0.45)
	var fase := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		fase += lerpf(98.0, 110.0, t) / MUESTRAS
		var onda := sin(fase * TAU) + sin(fase * 2.0 * TAU) * 0.5 + sin(fase * 3.01 * TAU) * 0.25
		b[i] = onda * sin(PI * t) * 0.3
	return _a_wav(_eco(b, [61, 83, 101], 0.55, 0.5, 0.4))


# Papel que se desdobla: rafagas de ruido de fuerza al azar
static func _papel(duracion: float, semilla: int) -> AudioStreamWAV:
	var b := _vacio(duracion)
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var ruido := 0.0
	var anterior := 0.0
	var fuerza := 0.0
	for i in b.size():
		if i % 300 == 0:
			fuerza = azar.randf_range(0.0, 1.0) * azar.randf_range(0.0, 1.0)
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), 0.6)
		var crujido := ruido - anterior
		anterior = ruido
		var t := float(i) / b.size()
		b[i] = crujido * fuerza * minf(t * 20.0, 1.0) * (1.0 - t) * 0.9
	return _a_wav(_eco(b, [17, 29], 0.2, 0.05, 0.5))


# --- Tazos (TazoRevelacion.gd) -------------------------------------------------

# El tazo temblando adentro de la bolsa: golpecitos de carton duro, cada vez mas seguidos
static func _tazo_tiembla() -> AudioStreamWAV:
	var b := _vacio(0.9)
	var t := 0.0
	var paso := 0.11
	var i := 0
	while t < 0.8:
		b = _mezclar(b, _clic(900.0 + 260.0 * (i % 3), 160.0, 0.35, 100 + i), t)
		t += paso
		paso = maxf(paso * 0.86, 0.035)
		i += 1
	return _a_wav(_eco(b, [13, 21], 0.2, 0.05, 0.25))


# Destello al voltearlo: un acorde brillante de tres campanitas con eco largo
static func _destello() -> AudioStreamWAV:
	var b := _vacio(0.7)
	var tonos: Array[float] = [1320.0, 1661.0, 1976.0]
	for i in b.size():
		var t := float(i) / MUESTRAS
		var suma := 0.0
		for k in tonos.size():
			var arranca := k * 0.035
			if t >= arranca:
				suma += sin(TAU * tonos[k] * (t - arranca)) * exp(-(t - arranca) * 6.0)
		b[i] = suma * 0.22
	return _a_wav(_eco(b, [53, 89, 131], 0.45, 0.6, 0.45))


# El brillo del holografico: un barrido agudo que sube y tiembla, como celofan
static func _brillo() -> AudioStreamWAV:
	var b := _vacio(1.4)
	var fase := 0.0
	var azar := RandomNumberGenerator.new()
	azar.seed = 93
	for i in b.size():
		var t := float(i) / b.size()
		fase += lerpf(1800.0, 4200.0, t) * (1.0 + 0.03 * sin(t * 90.0)) / MUESTRAS
		var chispa := azar.randf_range(-1.0, 1.0) * 0.15 if azar.randf() < 0.02 else 0.0
		b[i] = (sin(fase * TAU) * 0.12 + chispa) * sin(PI * t)
	return _a_wav(_eco(b, [41, 67], 0.4, 0.4, 0.4))


# Retumbo: un grave que crece y tiembla antes del golpe
static func _retumbo() -> AudioStreamWAV:
	var b := _vacio(0.9)
	var azar := RandomNumberGenerator.new()
	azar.seed = 95
	var ruido := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		var s := float(i) / MUESTRAS
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), 0.03)
		var grave := sin(TAU * (42.0 + 8.0 * sin(s * 30.0)) * s)
		b[i] = (grave * 0.55 + ruido * 2.5) * t * t
	return _a_wav(b)


# Zumbido: aire que pasa rapido, ruido que se abre y se cierra
static func _zumbido() -> AudioStreamWAV:
	var b := _vacio(0.45)
	var azar := RandomNumberGenerator.new()
	azar.seed = 97
	var ruido := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), lerpf(0.05, 0.6, t))
		b[i] = ruido * sin(PI * t) * 0.8
	return _a_wav(b)



# El zumbido de una lampara de tubo vieja: 120 Hz con armonicos asperos (el balastro) y un siseo debajo. Medio
# segundo exacto (60 vueltas de 120 Hz) para que el bucle no truene
static func _fluorescente() -> AudioStreamWAV:
	var b := _vacio(0.5)
	var azar := RandomNumberGenerator.new()
	azar.seed = 121
	var siseo := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		var base := sin(TAU * 120.0 * t)
		var aspero := clampf(base * 3.0, -1.0, 1.0) * 0.35 + sin(TAU * 240.0 * t) * 0.3 + sin(TAU * 360.0 * t) * 0.15
		siseo = lerpf(siseo, azar.randf_range(-1.0, 1.0), 0.5)
		b[i] = (base * 0.25 + aspero) * 0.45 + siseo * 0.05
	var wav := _a_wav(b)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = b.size()
	return wav


# Chispazo electrico: unos tronidos secos y desparejos en una decima de segundo
static func _chispa() -> AudioStreamWAV:
	var b := _vacio(0.14)
	var azar := RandomNumberGenerator.new()
	azar.seed = 131
	var golpe := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		if azar.randf() < 0.004:
			golpe = azar.randf_range(0.6, 1.0)
		golpe *= 0.993
		b[i] = azar.randf_range(-1.0, 1.0) * golpe * (1.0 - t) * 0.8
	return _a_wav(b)


# Pistola (Pistola.gd): un estallido seco de ruido con un golpe grave abajo y un poco de
# eco de calle, mas corto que el cohete
# Las variantes del balazo (Pistola elige una al azar): semilla, tono del cuerpo (de, a),
# cuanto dura el cuerpo, cuanto el estallido, que tan aspero es el ruido y la cola del eco
const DISPAROS := [
	{"semilla": 61, "tono": Vector2(160.0, 55.0), "cuerpo": 22.0, "estallido": 38.0, "aspero": 0.6, "eco": 0.3},
	{"semilla": 73, "tono": Vector2(185.0, 62.0), "cuerpo": 26.0, "estallido": 46.0, "aspero": 0.75, "eco": 0.25},
	{"semilla": 89, "tono": Vector2(140.0, 48.0), "cuerpo": 18.0, "estallido": 32.0, "aspero": 0.5, "eco": 0.38},
	{"semilla": 97, "tono": Vector2(170.0, 58.0), "cuerpo": 24.0, "estallido": 52.0, "aspero": 0.85, "eco": 0.3},
]


static func _disparo(variante: int) -> AudioStreamWAV:
	var v: Dictionary = DISPAROS[variante]
	var tono: Vector2 = v["tono"]
	var b := _vacio(0.35)
	var azar := RandomNumberGenerator.new()
	azar.seed = v["semilla"]
	var fase := 0.0
	var ruido := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		fase += lerpf(tono.x, tono.y, minf(t / 0.12, 1.0)) / MUESTRAS
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), v["aspero"])
		var golpe := sin(fase * TAU) * exp(-t * v["cuerpo"])
		var estallido := ruido * exp(-t * v["estallido"]) * 1.6
		b[i] = clampf(golpe * 0.8 + estallido, -1.0, 1.0)
	return _a_wav(_eco(b, [47, 89], v["eco"], 0.25, 0.35))


# Dos clics metalicos: sale el cargador y entra el otro
static func _recarga() -> AudioStreamWAV:
	var b := _vacio(0.5)
	var azar := RandomNumberGenerator.new()
	azar.seed = 67
	for desde: float in [0.0, 0.32]:
		var fase := 0.0
		for i in int(0.06 * MUESTRAS):
			var t := float(i) / MUESTRAS
			fase += 2400.0 / MUESTRAS
			var j := int(desde * MUESTRAS) + i
			b[j] += (sin(fase * TAU) * 0.5 + azar.randf_range(-1.0, 1.0) * 0.5) * exp(-t * 90.0) * 0.8
	return _a_wav(b)


# La cortina de lamina enrollandose o bajando: el traqueteo de las tablillas, en bucle (MapPuntos
# lo toca mientras se mueve). 20 tablillas por segundo, asi el segundo cierra sin costura.
static func _cortina() -> AudioStreamWAV:
	var b := _vacio(1.0)
	var azar := RandomNumberGenerator.new()
	azar.seed = 83
	for k in 20:
		var clic := _clic(azar.randf_range(900.0, 1500.0), azar.randf_range(140.0, 220.0), azar.randf_range(0.18, 0.3), 200 + k)
		b = _mezclar(b, clic, k * 0.05 + azar.randf_range(0.0, 0.012))
	# Un rumor grave de lamina debajo
	var ruido := 0.0
	for i in b.size():
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), 0.04)
		b[i] += ruido * 0.25
	var wav := _a_wav(b)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = b.size()
	return wav


# El golpe de la cortina al llegar al piso (o al rollo de arriba)
static func _cortina_tope() -> AudioStreamWAV:
	var b := _golpe_grave(85.0, 14.0, 0.7, 0.45)
	b = _mezclar(b, _clic(620.0, 40.0, 0.35, 91), 0.0)
	b = _mezclar(b, _clic(1100.0, 60.0, 0.2, 92), 0.07)
	return _a_wav(_eco(b, [23, 37], 0.3, 0.15, 0.3))


static func _vacio(duracion: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(duracion * MUESTRAS))
	return b


# Eco de cuarto: varios retardos (ms) que se realimentan y se oscurecen, sumados al
# sonido seco. `cola` alarga el sonido en segundos para que el eco se apague solo.
static func _eco(seco: PackedFloat32Array, retardos: Array[int], realimentacion: float, cola: float, mezcla: float) -> PackedFloat32Array:
	var total := seco.size() + int(cola * MUESTRAS)
	var salida := PackedFloat32Array()
	salida.resize(total)
	for i in seco.size():
		salida[i] = seco[i]
	for ms: int in retardos:
		var d := int(ms * MUESTRAS / 1000.0)
		var linea := PackedFloat32Array()
		linea.resize(total)
		var oscuro := 0.0
		for i in total:
			var entrada := seco[i] if i < seco.size() else 0.0
			var atras := linea[i - d] if i >= d else 0.0
			oscuro = lerpf(oscuro, atras, 0.45)
			linea[i] = entrada + oscuro * realimentacion
		for i in total:
			salida[i] += (linea[i] - (seco[i] if i < seco.size() else 0.0)) * mezcla / retardos.size()
	# Que la cola no corte de golpe
	var fundido := mini(int(0.03 * MUESTRAS), total)
	for i in fundido:
		salida[total - 1 - i] *= float(i) / fundido
	return salida


# Campana de bronce: el golpe y varios parciales que no son armonicos exactos (por eso suena a
# campana y no a flauta), cada uno apagandose a su paso; los agudos se van primero
static func _campana(frecuencia: float, duracion: float, volumen: float) -> AudioStreamWAV:
	var parciales := [[0.5, 0.5, 1.0], [1.0, 1.0, 1.4], [1.19, 0.6, 1.8], [1.56, 0.45, 2.4], [2.0, 0.5, 3.0], [2.66, 0.25, 4.2], [3.76, 0.15, 6.0]]
	var b := _vacio(duracion)
	for i in b.size():
		var t := float(i) / MUESTRAS
		var valor := 0.0
		for p: Array in parciales:
			valor += sin(TAU * frecuencia * float(p[0]) * t) * float(p[1]) * exp(-t * float(p[2]) * 3.2 / duracion)
		# El badajo: un chasquido de ruido en los primeros milisegundos
		if t < 0.012:
			valor += (randf() * 2.0 - 1.0) * (1.0 - t / 0.012) * 0.8
		b[i] = valor * volumen * 0.3
	return _a_wav(b)


static func _a_wav(b: PackedFloat32Array) -> AudioStreamWAV:
	var datos := PackedByteArray()
	datos.resize(b.size() * 2)
	for i in b.size():
		datos.encode_s16(i * 2, int(clampf(b[i], -1.0, 1.0) * 32000.0))
	return _wav(datos)


# Onda cuadrada de `frecuencia` Hz que sube o baja `barrido` Hz en `duracion` s
static func _tono(frecuencia: float, duracion: float, barrido: float, volumen: float) -> AudioStreamWAV:
	var datos := PackedByteArray()
	var cuantas := int(duracion * MUESTRAS)
	datos.resize(cuantas * 2)
	var fase := 0.0
	for i in cuantas:
		var t := float(i) / cuantas
		fase += (frecuencia + barrido * t) / MUESTRAS
		var valor := (1.0 if fmod(fase, 1.0) < 0.5 else -1.0) * volumen * (1.0 - t)
		datos.encode_s16(i * 2, int(valor * 32000.0))
	return _wav(datos)


# Ruido que se apaga: con `filtro` bajo suena a golpe, alto a siseo
static func _ruido(duracion: float, filtro: float, caida: float) -> AudioStreamWAV:
	var datos := PackedByteArray()
	var cuantas := int(duracion * MUESTRAS)
	datos.resize(cuantas * 2)
	var azar := RandomNumberGenerator.new()
	azar.seed = 11
	var valor := 0.0
	for i in cuantas:
		var t := float(i) / cuantas
		valor = lerpf(valor, azar.randf_range(-1.0, 1.0), filtro)
		datos.encode_s16(i * 2, int(valor * 32000.0 * pow(1.0 - t, caida)))
	return _wav(datos)


# El golpe que pega: un chasquido seco de ruido encima de un retumbo grave
static func _whack() -> AudioStreamWAV:
	var datos := PackedByteArray()
	var cuantas := int(0.13 * MUESTRAS)
	datos.resize(cuantas * 2)
	var azar := RandomNumberGenerator.new()
	azar.seed = 23
	var fase := 0.0
	for i in cuantas:
		var t := float(i) / cuantas
		fase += lerpf(150.0, 50.0, t) / MUESTRAS
		var chasquido := azar.randf_range(-1.0, 1.0) * pow(1.0 - minf(t * 4.0, 1.0), 2.0)
		var retumbo := sin(fase * TAU) * pow(1.0 - t, 2.0)
		datos.encode_s16(i * 2, int(clampf(chasquido * 0.9 + retumbo * 0.75, -1.0, 1.0) * 32000.0))
	return _wav(datos)


# Golpe parado con el machete: un golpe sordo en el cuerpo, el chasquido del choque y la hoja que
# vibra (parciales que no son armonicos, como una lamina), con un poco de eco
# El casquillo de laton que cae al piso: un "tin" agudo, tres parciales inarmonicos que se
# apagan en ~80 ms y un chasquido al principio (Casquillo.gd le sube el tono al azar)
static func _casquillo() -> AudioStreamWAV:
	const DURA := 0.18
	var b := PackedFloat32Array()
	b.resize(int(DURA * MUESTRAS))
	var azar := RandomNumberGenerator.new()
	azar.seed = 17
	var parciales := [[3200.0, 38.0, 0.35], [4700.0, 55.0, 0.25], [6100.0, 70.0, 0.15]]
	for i in b.size():
		var t := float(i) / MUESTRAS
		var tin := azar.randf_range(-1.0, 1.0) * exp(-t * 400.0) * 0.3
		for p: Array in parciales:
			tin += sin(TAU * p[0] * t) * exp(-t * p[1]) * p[2]
		b[i] = tin
	return _a_wav(b)



# El pitido de oidos de cuando te truena algo cerca: un tono muy agudo que entra mientras se
# apaga el trueno, se queda y se va apagando. Dos tonos casi iguales para que lata tantito.
# Lo que dura es lo que quedan aturdidos los zombis (Arrojadizo.PALOMITA)
static func _zumbido_oidos() -> AudioStreamWAV:
	const DURA := 4.0
	const ENTRA := 0.25
	var b := PackedFloat32Array()
	b.resize(int(DURA * MUESTRAS))
	for i in b.size():
		var t := float(i) / MUESTRAS
		var entra := smoothstep(0.05, ENTRA, t)
		var sale := pow(1.0 - t / DURA, 1.6)
		var pito := sin(TAU * 3900.0 * t) * 0.6 + sin(TAU * 3906.0 * t + 0.4) * 0.3
		b[i] = pito * entra * sale * 0.5
	return _a_wav(b)


# La musica de la bocina (Senuelo), en bucle: dos compases a 120 bpm (los PULSO de las ondas)
# de bombo, tarola, hi-hat y un bajo, tocados por una bocina chafa a todo volumen: sin graves
# (filtro pasa altos), saturada (tanh y recorte) y con pocos bits. Hasta que JJ ponga la suya
# (audio/armas/bocina.ogg en ARCHIVOS)
static func _bocina_musica() -> AudioStreamWAV:
	const TIEMPO := 0.5            # s por golpe
	const GOLPES := 8
	const NOTAS := [110.0, 110.0, 130.8, 98.0, 110.0, 146.8, 130.8, 98.0]
	var b := PackedFloat32Array()
	b.resize(int(TIEMPO * GOLPES * MUESTRAS))
	var azar := RandomNumberGenerator.new()
	azar.seed = 120
	var fase_bajo := 0.0
	var antes := 0.0
	var filtrado := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		var golpe := int(t / TIEMPO)
		var en := fmod(t, TIEMPO)
		var octavo := fmod(t, TIEMPO * 0.5)
		var bombo := sin(TAU * (60.0 + 140.0 * exp(-en * 30.0)) * en) * exp(-en * 9.0)
		var tarola := azar.randf_range(-1.0, 1.0) * exp(-en * 22.0) * (0.8 if golpe % 2 == 1 else 0.0)
		var hihat := azar.randf_range(-1.0, 1.0) * exp(-octavo * 90.0) * 0.35
		fase_bajo += NOTAS[golpe % NOTAS.size()] / MUESTRAS
		var bajo := (1.0 if fmod(fase_bajo, 1.0) < 0.5 else -1.0) * 0.45 * minf(en * 40.0, 1.0)
		var x := bombo + tarola + hihat + bajo
		# Bocina chafa: se come los graves (pasa altos de un polo, ~150 Hz)
		filtrado = 0.96 * (filtrado + x - antes)
		antes = x
		var sucio := tanh(filtrado * 4.0) / tanh(4.0)
		sucio = clampf(sucio * 1.3, -0.85, 0.85)
		b[i] = snappedf(sucio, 1.0 / 24.0) * 0.8
	var wav := _a_wav(b)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = b.size()
	return wav


static func _bloqueo() -> AudioStreamWAV:
	var b := _golpe_grave(85.0, 18.0, 0.7, 0.45)
	var azar := RandomNumberGenerator.new()
	azar.seed = 91
	var parciales := [[1180.0, 9.0, 0.32], [1910.0, 12.0, 0.24], [2970.0, 16.0, 0.16], [4230.0, 22.0, 0.1]]
	for i in b.size():
		var t := float(i) / MUESTRAS
		var choque := azar.randf_range(-1.0, 1.0) * exp(-t * 120.0) * 0.8
		var lamina := 0.0
		for p: Array in parciales:
			lamina += sin(TAU * p[0] * t) * exp(-t * p[1]) * p[2]
		b[i] += choque + lamina
	return _a_wav(_eco(b, [23, 37], 0.3, 0.15, 0.25))



# Un resonador de dos polos en `frecuencia` Hz; `radio` cerca de 1 = mas angosto
static func _resonar(entrada: float, frecuencia: float, radio: float, estado: Array) -> float:
	var y: float = (1.0 - radio) * entrada + 2.0 * radio * cos(TAU * frecuencia / MUESTRAS) * estado[0] - radio * radio * estado[1]
	estado[1] = estado[0]
	estado[0] = y
	return y




# El chillido de la Madre: un barrido agudo que se quiebra, con un temblor
static func _chillido() -> AudioStreamWAV:
	var b := _vacio(0.9)
	var fase := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		var s := float(i) / MUESTRAS
		fase += (lerpf(1300.0, 380.0, t) + sin(s * 55.0) * 60.0) / MUESTRAS
		var onda := sin(fase * TAU) + 0.4 * sin(fase * TAU * 2.01)
		b[i] = onda * 0.35 * minf(t * 10.0, 1.0) * pow(1.0 - t, 1.5)
	return _a_wav(b)





# Un lapiz rayando: tres trazos cortos de ruido agudo que suben y bajan
static func _lapiz() -> AudioStreamWAV:
	var b := _vacio(0.45)
	var azar := RandomNumberGenerator.new()
	azar.seed = 71
	var ruido := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), 0.75)
		var trazo := maxf(sin(t * PI * 6.0), 0.0)
		b[i] = ruido * 0.35 * trazo * (1.0 - t * 0.5)
	return _a_wav(b)


# Algo grande que sale del lodo: un golpe sordo y agua que cae
static func _chapoteo() -> AudioStreamWAV:
	var b := _vacio(0.8)
	var azar := RandomNumberGenerator.new()
	azar.seed = 23
	var agua := 0.0
	var fase := 0.0
	for i in b.size():
		var t := float(i) / b.size()
		fase += lerpf(90.0, 40.0, t) / MUESTRAS
		agua = lerpf(agua, azar.randf_range(-1.0, 1.0), 0.18)
		b[i] = sin(fase * TAU) * pow(1.0 - minf(t * 3.0, 1.0), 2.0) * 0.8 + agua * 2.2 * minf(t * 8.0, 1.0) * pow(1.0 - t, 1.8)
	return _a_wav(b)


static func _wav(datos: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MUESTRAS
	wav.data = datos
	return wav


# Aceptar: un clic firme con un golpecito grave abajo, sin campana
static func _ui_aceptar() -> AudioStreamWAV:
	var b := _vacio(0.12)
	b = _mezclar(b, _clic(1400.0, 100.0, 0.55, 91), 0.0)
	b = _mezclar(b, _golpe_grave(110.0, 40.0, 0.35, 0.1), 0.0)
	return _a_wav(_eco(b, [29, 41], 0.3, 0.12, 0.22))


# Cancelar: un clic suave y grave, de la familia de cerrar pero un poco mas agudo
static func _ui_cancelar() -> AudioStreamWAV:
	var b := _clic(450.0, 75.0, 0.55, 92)
	return _a_wav(_eco(b, [27, 39], 0.3, 0.1, 0.2))


# Jugar: un doble clic pesado con un golpe grave
static func _ui_jugar() -> AudioStreamWAV:
	var b := _vacio(0.3)
	b = _mezclar(b, _clic(900.0, 80.0, 0.5, 93), 0.0)
	b = _mezclar(b, _clic(600.0, 60.0, 0.6, 94), 0.06)
	b = _mezclar(b, _golpe_grave(75.0, 14.0, 0.4, 0.25), 0.06)
	return _a_wav(_eco(b, [41, 59, 73], 0.4, 0.3, 0.28))


# Al azar: cuatro clics que suben rapido y un clic firme mas grave al final
static func _ui_azar() -> AudioStreamWAV:
	var b := _vacio(0.32)
	var tonos: Array[float] = [900.0, 1200.0, 1600.0, 2100.0]
	for k in tonos.size():
		b = _mezclar(b, _clic(tonos[k], 150.0, 0.4, 70 + k), k * 0.045)
	b = _mezclar(b, _clic(700.0, 70.0, 0.6, 75), 0.2)
	b = _mezclar(b, _golpe_grave(100.0, 30.0, 0.25, 0.1), 0.2)
	return _a_wav(_eco(b, [31, 47], 0.35, 0.15, 0.25))


# Empezar la partida: un golpe grave que retumba y un segundo mas quedito, con un eco
# largo y oscuro, como cruzar una puerta que no debias. Sin metal.
static func _inicio_partida() -> AudioStreamWAV:
	var b := _vacio(1.6)
	var fase := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		fase += lerpf(62.0, 41.0, minf(t * 2.0, 1.0)) / MUESTRAS
		b[i] = sin(fase * TAU) * minf(t * 300.0, 1.0) * exp(-t * 2.2) * 0.68
	b = _mezclar(b, _clic(240.0, 45.0, 0.35, 95), 0.0)
	b = _mezclar(b, _golpe_grave(48.0, 5.0, 0.35, 0.9), 0.4)
	return _a_wav(_eco(b, [79, 113, 149, 197], 0.72, 2.5, 0.45))


# El menu aparece: un zumbido grave que crece y se apaga en un golpe sordo
static func _menu_aparece() -> AudioStreamWAV:
	var b := _vacio(1.1)
	var fase := 0.0
	var crecer := 0.7
	for i in b.size():
		var t := float(i) / MUESTRAS
		fase += 73.42 / MUESTRAS
		var sobre := smoothstep(0.0, crecer, t) * (exp(-(t - crecer) * 6.0) if t > crecer else 1.0)
		b[i] = (sin(fase * TAU) + sin(fase * 1.5 * TAU) * 0.3) * sobre * 0.35
	b = _mezclar(b, _golpe_grave(60.0, 9.0, 0.55, 0.4), crecer)
	b = _mezclar(b, _clic(300.0, 60.0, 0.3, 96), crecer)
	return _a_wav(_eco(b, [67, 97, 131], 0.55, 1.0, 0.35))


# Utilizar (curarse): un pop suave, un seno que cae rapido con un soplo
static func _inv_usar() -> AudioStreamWAV:
	var b := _vacio(0.12)
	var azar := RandomNumberGenerator.new()
	azar.seed = 97
	var fase := 0.0
	var ruido := 0.0
	for i in b.size():
		var t := float(i) / MUESTRAS
		fase += lerpf(600.0, 250.0, minf(t / 0.06, 1.0)) / MUESTRAS
		ruido = lerpf(ruido, azar.randf_range(-1.0, 1.0), 0.3)
		b[i] = (sin(fase * TAU) * 0.6 + ruido * 0.15) * minf(t * 600.0, 1.0) * exp(-t * 35.0)
	return _a_wav(_eco(b, [31, 43], 0.3, 0.1, 0.2))


# Combinar: dos clacs, uno agudo y uno mas grave, como piezas que embonan
static func _inv_combinar() -> AudioStreamWAV:
	var b := _vacio(0.2)
	b = _mezclar(b, _clic(1100.0, 110.0, 0.55, 98), 0.0)
	b = _mezclar(b, _clic(700.0, 80.0, 0.65, 99), 0.08)
	b = _mezclar(b, _golpe_grave(90.0, 30.0, 0.25, 0.1), 0.08)
	return _a_wav(_eco(b, [29, 43], 0.35, 0.12, 0.22))


# Golpe grave: un seno de `frecuencia` Hz que se apaga segun `caida`, sin ataque duro
static func _golpe_grave(frecuencia: float, caida: float, volumen: float, duracion: float) -> PackedFloat32Array:
	var b := _vacio(duracion)
	for i in b.size():
		var t := float(i) / MUESTRAS
		b[i] = sin(TAU * frecuencia * t) * minf(t * 500.0, 1.0) * exp(-t * caida) * volumen
	return b
