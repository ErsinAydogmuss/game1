shader_type spatial;
// Donmuş göl (Buz Gölü, docs/gdd.md §10.10): suyun yerinde buz (yüzey y = 0). Renk göl veri dokusundan
// (LakeTexture: R derinlik × depth_scale = metre, G kıyı uzaklığı): kıyıda kar örtülü beyaz buz, derine doğru
// berrak, koyu mavi buz (altından geçen balık gölgeleri seçilsin: gölgeler ShadowLayer'da, buzun hemen üstünde,
// buzun altındaymış gibi mavi ve yumuşak). Üstünde:
// - rüzgârın süpürdüğü kar öbekleri (kıyıda sık, ortada seyrek; kar yağarken artar: world_rain),
// - çatlaklar (iki katlı hücre ağı; bölge bölge, kırık çizgiler),
// - buzun içinde donmuş hava kabarcıkları (berrak buzda), kırağı benekleri,
// - güneşte yanıp sönen pırıltılar (gece az).
// Karada çizilmez (kıyı uzaklığı < 0: karlı zemin). Vakit ve hava (world_light.gdshaderinc): gece buzun kendi ışığı,
// bulut gölgeleri, lambaların ışık havuzu. Compatibility renderer: derinlik dokusu yok, her şey veri dokusundan.
// Görsel; oynanışı etkilemez.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://scenes/world/noise.gdshaderinc"
#include "res://scenes/world/world_light.gdshaderinc"

uniform sampler2D lake_data : filter_linear, repeat_disable;
uniform vec2 lake_origin = vec2(0.0);
uniform vec2 lake_size = vec2(1.0);
// Veri dokusundaki derinliğin metresi (gölün en derini; LakeTexture verir).
uniform float depth_scale = 3.5;
uniform vec4 snow_color : source_color = vec4(0.95, 0.97, 1.0, 1.0);
uniform vec4 snow_shade : source_color = vec4(0.80, 0.87, 0.95, 1.0);
uniform vec4 shallow_ice : source_color = vec4(0.76, 0.89, 0.95, 1.0);
uniform vec4 clear_ice : source_color = vec4(0.42, 0.66, 0.80, 1.0);
uniform vec4 deep_ice : source_color = vec4(0.21, 0.43, 0.62, 1.0);
uniform vec4 crack_color : source_color = vec4(0.96, 0.99, 1.0, 1.0);
// Ortada kar örtüsünün payı (0..1; kıyıda hep örtülü).
uniform float cover = 0.32;

varying vec2 world_xz;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

// Hücre ağının kenarı (iki en yakın hücre merkezine uzaklık farkı: kenarda 0).
float cell_edge(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 r = g + hash22(i + g) * 0.85 + 0.075 - f;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return sqrt(d2) - sqrt(d1);
}

void fragment() {
	vec2 p = world_xz;
	vec4 d = texture(lake_data, (p - lake_origin) / lake_size);
	float shore = d.g * 12.0 - 4.0;
	if (shore < 0.0) {
		discard;
	}
	float meters = d.r * depth_scale;
	float big = value_noise(p * 0.21 + 3.0);
	float mid = value_noise(p * 0.9 - 5.3);
	float fine = value_noise(p * 4.1 + 1.7);
	// Buzun kendisi: sığda beyazımsı, derine doğru berrak ve koyu; yer yer bulanık (beyaz buz) lekeler.
	vec3 ice = mix(shallow_ice.rgb, clear_ice.rgb, smoothstep(0.15, 1.6, meters));
	ice = mix(ice, deep_ice.rgb, smoothstep(1.6, 4.5, meters));
	ice = mix(ice, shallow_ice.rgb, smoothstep(0.55, 0.85, big) * 0.35);
	ice *= 0.96 + mid * 0.08;
	float clear = smoothstep(0.4, 2.0, meters);
	// Kırağı: ince, dağınık beyaz benekler.
	float frost = smoothstep(0.62, 0.9, value_noise(p * 6.5 - 2.1)) * 0.35;
	// Donmuş kabarcıklar: seyrek hücrelerde küçük beyaz halkalı noktalar (berrak buzda).
	vec2 bp = p * 2.6;
	vec2 bc = floor(bp);
	float bh = hash12(bc + 41.0);
	float bd = length(fract(bp) - (hash22(bc + 3.1) * 0.6 + 0.2));
	float bubble = step(0.86, bh) * (1.0 - smoothstep(0.05, 0.1, bd)) * (0.5 + 0.5 * smoothstep(0.02, 0.07, bd)) * clear;
	// Çatlaklar: seyrek büyük hücreler (≈5 m), yer yer içlerinde ince ikinci kat; çizgiler gürültüyle kırılır.
	vec2 jag = vec2(value_noise(p * 2.3), value_noise(p * 2.3 + 17.0)) - 0.5;
	float e1 = cell_edge(p * 0.2 + jag * 0.1);
	float e2 = cell_edge(p * 0.75 + jag * 0.3 + 31.0);
	float region = smoothstep(0.5, 0.72, value_noise(p * 0.11 + 7.0));
	float crack = (1.0 - smoothstep(0.0, 0.018, e1)) * (0.6 + 0.4 * smoothstep(0.3, 0.6, mid));
	crack = max(crack, (1.0 - smoothstep(0.0, 0.028, e2)) * region * 0.5);
	// Kar: kıyıda örtülü, ortada rüzgârın uzattığı öbekler (x boyunca); kar yağarken örtü artar.
	float near = 1.0 - smoothstep(0.3, 2.2, shore);
	float drift = big * 0.45 + value_noise(vec2(p.x * 0.22, p.y * 1.4) + 9.0) * 0.4 + fine * 0.15;
	float edge = 0.72 - cover * 0.35 - near * 0.42 - world_rain * 0.12;
	float snow = smoothstep(edge, edge + 0.08, drift);
	snow = max(snow, 1.0 - smoothstep(0.15, 0.45, shore));
	vec3 white = mix(snow_shade.rgb, snow_color.rgb, smoothstep(0.3, 0.75, mid * 0.6 + fine * 0.4));
	vec3 color = mix(ice, crack_color.rgb, frost);
	color = mix(color, crack_color.rgb, crack * 0.85);
	color = mix(color, crack_color.rgb, bubble * 0.7);
	color = mix(color, white, snow);
	color *= 1.0 - cloud_shade(p) * 0.15;
	// Pırıltı: karda çok, berrak buzda az.
	float spark = snow_glitter(p) * mix(0.45, 1.0, snow);
	ALBEDO = color;
	ROUGHNESS = mix(0.2, 0.85, snow);
	SPECULAR = mix(0.55, 0.3, snow);
	EMISSION = color * world_glow + pool_glow(color, p) * 1.2 + vec3(spark) * 0.9;
}
