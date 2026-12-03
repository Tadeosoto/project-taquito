shader_type spatial;
// El pelo largo ralo de las zombis (PeloZombi.gd). La malla es fija y va pegada al hueso Head
// (BoneAttachment3D), pero solo guarda las raices: aqui, en la GPU, cada hebra cae recta hacia
// abajo en el mundo desde su raiz, se abre alrededor de la cabeza como cortina, se mece un poco y
// cada tira mira a la camara. Asi aguanta cualquier pose (la zombi va encorvada) sin simular.
// Antes era verlet en GDScript con un ImmediateMesh por zombi (~1.3 ms por mujer por paso).
//   VERTEX:  la raiz de la hebra (espacio del hueso Head; todos los vertices de la hebra igual)
//   CUSTOM0: x lo que lleva de la hebra en unidades del hueso, y lo mismo de 0 (raiz) a 1 (punta),
//            z medio ancho con signo (un lado o el otro), w el largo de un tramo
//   COLOR:   el tono de la hebra
render_mode cull_disabled, world_vertex_coords;

uniform vec3 color : source_color = vec3(0.05, 0.045, 0.045);
uniform float roughness_ = 0.9;
uniform float specular_ = 0.1;  // la tira mira a la camara: con mas brillo se veia gris de espaldas
uniform vec3 centro_cabeza;       // espacio del hueso Head
uniform float radio_cabeza = 0.1; // idem
uniform float mece = 0.04;        // m que se mece la punta
uniform float mece_vel = 1.6;

// El punto a `s` m de la raiz
vec3 punto(vec3 raiz, float s, float t, vec3 centro, float radio, vec2 afuera, float fase) {
	vec3 p = raiz + vec3(0.0, -s, 0.0);
	p.xz += vec2(sin(TIME * mece_vel + fase + t * 2.0), cos(TIME * mece_vel * 0.8 + fase * 1.3)) * mece * t * t;
	// Dentro de la altura de la cabeza, la hebra no se mete: se abre hacia afuera, del lado de su raiz
	float dy = p.y - centro.y;
	if (abs(dy) < radio) {
		float minimo = sqrt(radio * radio - dy * dy);
		vec2 h = p.xz - centro.xz;
		float lejos = max(dot(h, afuera), minimo);
		vec2 lado = h - afuera * dot(h, afuera);
		p.xz = centro.xz + afuera * lejos + lado;
	}
	return p;
}

void vertex() {
	float escala = length(MODEL_MATRIX[0].xyz);
	vec3 raiz = VERTEX;
	vec3 centro = (MODEL_MATRIX * vec4(centro_cabeza, 1.0)).xyz;
	float radio = radio_cabeza * escala;
	vec2 afuera = raiz.xz - centro.xz;
	afuera = length(afuera) > 0.00001 ? normalize(afuera) : vec2(0.0, -1.0);
	// Cada zombi y cada hebra se mecen distinto
	float fase = dot(MODEL_MATRIX[3].xz, vec2(1.3, 0.7)) + dot(raiz, vec3(37.0, 11.0, 23.0));
	float s = CUSTOM0.x * escala;
	float t = CUSTOM0.y;
	vec3 p = punto(raiz, s, t, centro, radio, afuera, fase);
	vec3 q = punto(raiz, s + CUSTOM0.w * escala, t, centro, radio, afuera, fase);
	vec3 lado = cross(q - p, CAMERA_POSITION_WORLD - p);
	float l = length(lado);
	if (l > 0.0000001) {
		p += lado / l * CUSTOM0.z * escala;
	}
	VERTEX = p;
	NORMAL = normalize(CAMERA_POSITION_WORLD - p);
}

void fragment() {
	ALBEDO = color * COLOR.rgb;
	ROUGHNESS = roughness_;
	SPECULAR = specular_;
}
