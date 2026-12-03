class_name Ranuras
extends RefCounted
## Las tres partidas (JJ, 2026-12-03): cada una es una carpeta user://slots/<n>/ con todo lo suyo
## (partida.cfg de Guardado, personaje.cfg, libreta.cfg y taller.cfg con la vitrina). El record de
## noches (noches.cfg) es del juego y se queda en user://. Estatico para que los autoloads que cargan
## en su _ready (Personaje, Libreta, Taller, Tiliches) ya sepan la ruta antes que Guardado.
##
## La primera vez que alguien pide una ruta, los archivos sueltos de antes de los slots
## (user://partida.cfg y compania) se mudan al slot 1. El slot elegido se recuerda en user://slots.cfg.

const CUANTAS := 3
const CARPETA := "user://slots/"
const ELEGIDA := "user://slots.cfg"
const DE_LA_PARTIDA := ["partida.cfg", "personaje.cfg", "libreta.cfg", "taller.cfg"]

static var _actual := 0
## Las comprobaciones (tools/comprobaciones) escriben aqui y no en un slot del jugador
static var de_prueba := false


## La ruta de `archivo` en el slot que se esta jugando
static func ruta(archivo: String) -> String:
	return carpeta() + archivo


static func carpeta() -> String:
	if de_prueba:
		return CARPETA + "prueba/"
	return CARPETA + "%d/" % actual()


static func actual() -> int:
	if _actual == 0:
		_mudar_viejos()
		var cfg := ConfigFile.new()
		cfg.load(ELEGIDA)
		_actual = clampi(int(cfg.get_value("slots", "actual", 1)), 1, CUANTAS)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(carpeta()))
	return _actual


## Cambia de slot y lo recuerda. Quien la llama recarga los autoloads (Guardado.usar_ranura)
static func elegir(n: int) -> void:
	actual()
	_actual = clampi(n, 1, CUANTAS)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(carpeta()))
	var cfg := ConfigFile.new()
	cfg.set_value("slots", "actual", _actual)
	cfg.save(ELEGIDA)


## Lo que se ve de un slot en la pantalla de inicio; vacio si no tiene partida
static func resumen(n: int) -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(CARPETA + "%d/partida.cfg" % n) != OK:
		return {}
	var personaje := ConfigFile.new()
	personaje.load(CARPETA + "%d/personaje.cfg" % n)
	return {
		"nombre": str(personaje.get_value("personaje", "nombre", "")),
		"noche": int(cfg.get_value("noches", "noche", 0)),
		"pesos": int(cfg.get_value("cartera", "pesos", 0)),
		"segundos": float(cfg.get_value("partida", "jugado", 0.0)),
		"colonia": str(cfg.get_value("partida", "colonia", "")),
		"escena": str(cfg.get_value("partida", "escena", "")),
	}


## Borra todo lo de un slot (Borrar en la pantalla de inicio); sin `n`, el que se esta jugando
## (Partida nueva; en las comprobaciones, la carpeta de prueba)
static func borrar(n := 0) -> void:
	var dir := carpeta() if n == 0 else CARPETA + "%d/" % n
	for archivo: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + archivo))


# Los de antes de los slots: al slot 1, si ese slot todavia no tiene nada
static func _mudar_viejos() -> void:
	var destino := CARPETA + "1/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(destino))
	if FileAccess.file_exists(destino + "partida.cfg") or FileAccess.file_exists(destino + "personaje.cfg"):
		return
	for archivo: String in DE_LA_PARTIDA:
		var viejo := "user://" + archivo
		if FileAccess.file_exists(viejo):
			DirAccess.rename_absolute(ProjectSettings.globalize_path(viejo), ProjectSettings.globalize_path(destino + archivo))
