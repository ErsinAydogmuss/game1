shader_type spatial;
// Yosunlu kaya (hedef ekrandaki kıyı kayaları): orman paketinin dokusu, yukarı bakan yüzlerde
// yosun yeşili. Yosunun kenarı dünya konumundan küçük bir dalgalanmayla kırılır (düz çizgi
// olmasın). Kayaların hepsi tek ağda birleşik (ModelLibrary.merge): tek malzeme, tek çizim.
// Kar (snow; Buz Gölü, docs/gdd.md §10.10): yukarı bakan yüzlerde yosunun yerine kar, yüzeyin geri kalanı biraz
// soğuk renkte; kar çizgisinin (snow_line, m) üstü hep karlı (uzaktaki dağların doruğu). Buz Gölü'nde ağaçlar, çalılar
// ve uzaktaki dağlar da bu malzemeyle çizilir (moss_amount 0: yosun yok).
render_mode cull_back;

uniform sampler2D albedo_texture : source_color, filter_linear;
uniform vec4 moss_color : source_color = vec4(0.42, 0.62, 0.24, 1.0);
uniform vec4 moss_dark : source_color = vec4(0.30, 0.48, 0.18, 1.0);
// Yosunun başladığı ve bittiği eğim (dünya normalinin y bileşeni) ve payı (0: yosun yok).
uniform float moss_from = 0.35;
uniform float moss_to = 0.62;
uniform float moss_amount = 1.0;
// Kar (0: yok, 1: karlı), karın başladığı ve bittiği eğim, kar çizgisinin yüksekliği ve rengi.
uniform float snow = 0.0;
uniform float snow_from = 0.18;
uniform float snow_to = 0.5;
uniform float snow_line = 1000.0;
uniform vec4 snow_color : source_color = vec4(0.94, 0.97, 1.0, 1.0);
uniform vec4 snow_shade : source_color = vec4(0.78, 0.86, 0.95, 1.0);

varying float up;
varying vec3 world;

void vertex() {
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 rock = texture(albedo_texture, UV).rgb;
	float wobble = sin(world.x * 7.0 + world.z * 3.0) * 0.06 + sin(world.z * 9.0 - world.x * 2.0) * 0.05;
	float moss = smoothstep(moss_from, moss_to, up + wobble) * moss_amount;
	vec3 green = mix(moss_dark.rgb, moss_color.rgb, clamp(up * 1.2 - 0.1 + wobble, 0.0, 1.0));
	vec3 color = mix(rock, green, moss);
	if (snow > 0.0) {
		float cap = smoothstep(snow_from, snow_to, up + wobble * 1.5);
		cap = max(cap, smoothstep(snow_line, snow_line + 1.2, world.y + wobble * 6.0));
		vec3 white = mix(snow_shade.rgb, snow_color.rgb, clamp(up * 1.1, 0.0, 1.0));
		color = mix(color * vec3(0.86, 0.92, 1.02), white, cap * snow);
	}
	ALBEDO = color;
	ROUGHNESS = 0.95;
}
