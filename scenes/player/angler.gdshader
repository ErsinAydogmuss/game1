shader_type spatial;
// Balıkçının gövdesi (Dalga 5, kıyafetler): boyanmış KayKit dokusu, mat ve kenar ışıklı (eski StandardMaterial3D'nin
// ayarları: pürüz 0,8, rim 0,25, rim tint 0,6). Yeleğin renk hücresi (dokuda sarı; kızda tunik ve kollar, oğlanda
// yağmurluk) kıyafetin rengine boyanır: hücredeki parlaklık geçişi korunur (tools/recolor_texture.gd gibi). Tek
// malzeme: çizim eklemez; dış çizgi next_pass'te.
render_mode cull_back;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
// Yeleğin hücresi (UV: x, y, genişlik, yükseklik) ve hücrenin boyalı rengindeki doğrusal parlaklık.
uniform vec4 vest_cell = vec4(0.0, 0.25, 0.125, 0.25);
uniform float vest_base = 0.52;
uniform vec3 vest_color : source_color = vec3(1.0);
uniform bool vest_on = false;
// Destekçi Paketi'nin altın yeleği: hücre parlak (ışığın parıltısı, sıcak kenar ışığı ve yanıp sönen pullar;
// varsayılan sarı yelekten ayrılsın). 0: mat.
uniform float vest_shine = 0.0;
// Pulların sıklığı (dokunun biriminde) ve payı.
uniform float glitter_scale = 700.0;
uniform float glitter_share = 0.08;

float glitter_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec3 c = texture(albedo_texture, UV).rgb;
	float shine = 0.0;
	if (vest_on && UV.x >= vest_cell.x && UV.x < vest_cell.x + vest_cell.z && UV.y >= vest_cell.y
			&& UV.y < vest_cell.y + vest_cell.w) {
		float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
		c = vest_color * (lum / vest_base);
		shine = vest_shine;
		if (shine > 0.0) {
			float g = glitter_hash(floor(UV * glitter_scale));
			float twinkle = 0.5 + 0.5 * sin(TIME * 3.0 + g * 60.0);
			c = mix(c, vec3(1.0, 0.93, 0.62), step(1.0 - glitter_share, g) * twinkle * shine);
		}
	}
	ALBEDO = c;
	ROUGHNESS = mix(0.8, 0.45, shine);
	SPECULAR = mix(0.5, 0.8, shine);
	RIM = mix(0.25, 0.7, shine);
	RIM_TINT = mix(0.6, 1.0, shine);
}
