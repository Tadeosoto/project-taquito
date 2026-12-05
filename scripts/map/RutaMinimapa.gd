class_name RutaMinimapa
extends RefCounted

# La ruta a pie en el minimapa (docs/diseno-progresion.md 9 paso 7): A* (AStar2D) sobre las banquetas de la colonia
# (resources/mapa/<colonia>/banquetas.json, polilineas). Nodos = los puntos de cada banqueta, partidos cada TRAMO m;
# aristas = a lo largo de cada una, mas entre puntos de banquetas distintas a menos de CRUCE m (las esquinas y los
# cruces de calle). Se arma una vez por escena; MapMinimapa pide la ruta solo cuando cambia el objetivo o te sales
# de ella (`hay_que_rehacer`, una vez por segundo)

const TRAMO := 8.0          # m entre nodos de una banqueta larga
const CRUCE := 14.0         # m: dos banquetas asi de cerca se unen (cruzar la calle)
const DESVIO := 12.0        # m fuera de la ruta: se rehace
const CERCA := 15.0         # m: ya llegando, sin ruta

var _astar := AStar2D.new()
var _puntos: PackedVector2Array = []
var ruta: PackedVector2Array = []
var _hacia := Vector2.INF


static func de_archivo(archivo: String) -> RutaMinimapa:
	if archivo == "" or not FileAccess.file_exists(archivo):
		return null
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(archivo))
	if not datos is Dictionary or not (datos as Dictionary).has("banquetas"):
		return null
	var nueva := RutaMinimapa.new()
	nueva._armar(datos["banquetas"])
	return nueva


func _armar(lineas: Array) -> void:
	var de_linea: PackedInt32Array = []
	for n in lineas.size():
		var linea: Array = lineas[n]
		var anterior := -1
		for k in linea.size():
			var p := Vector2(float(linea[k][0]), float(linea[k][1]))
			# Partida en tramos: los cruces se buscan entre nodos, y una banqueta de 100 m tiene dos puntos
			var pasos := 1
			if anterior >= 0:
				pasos = maxi(1, ceili(_puntos[anterior].distance_to(p) / TRAMO))
			for t in range(1, pasos + 1) if anterior >= 0 else [1]:
				var q := _puntos[anterior].lerp(p, float(t) / pasos) if anterior >= 0 else p
				var id := _puntos.size()
				_puntos.append(q)
				de_linea.append(n)
				_astar.add_point(id, q)
				if anterior >= 0:
					_astar.connect_points(anterior, id)
				anterior = id
	# Los cruces: rejilla de CRUCE m para no comparar todos contra todos
	var rejilla := {}
	for i in _puntos.size():
		var celda := Vector2i(floori(_puntos[i].x / CRUCE), floori(_puntos[i].y / CRUCE))
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for j: int in rejilla.get(celda + Vector2i(dx, dy), []):
					if de_linea[j] != de_linea[i] and _puntos[i].distance_to(_puntos[j]) < CRUCE:
						_astar.connect_points(i, j)
		if not rejilla.has(celda):
			rejilla[celda] = []
		rejilla[celda].append(i)


func nodos() -> int:
	return _puntos.size()


# Si hay que pedir la ruta otra vez: otro objetivo, o te saliste DESVIO m de ella
func hay_que_rehacer(desde: Vector2, hacia: Vector2) -> bool:
	if hacia.distance_to(_hacia) > 1.0:
		return true
	if ruta.size() < 2:
		return desde.distance_to(hacia) > CERCA
	var cerca := INF
	for i in ruta.size() - 1:
		cerca = minf(cerca, Geometry2D.get_closest_point_to_segment(desde, ruta[i], ruta[i + 1]).distance_to(desde))
	return cerca > DESVIO


func rehacer(desde: Vector2, hacia: Vector2) -> PackedVector2Array:
	_hacia = hacia
	ruta = []
	if _puntos.is_empty() or desde.distance_to(hacia) < CERCA:
		return ruta
	var a := _astar.get_closest_point(desde)
	var b := _astar.get_closest_point(hacia)
	ruta = _astar.get_point_path(a, b)
	if ruta.is_empty():
		return ruta
	ruta.insert(0, desde)
	ruta.append(hacia)
	return ruta
