shader_type spatial;
// Tekir (Dalga 5): köşe renkleri (gövde gri, patiler krem, kulak içi pembe) ve tekir
// çizgileri. Çizgiler kalıp pozdaki yerden hesaplanır (UV: boy ve yükseklik, UV2.x: en; modelin biriminde):
// gövdeyle birlikte kıvrılır, yürürken kaymaz. COLOR.a 1 olan yerde çizgi var. Dış çizgi yerine kenar
// koyulaşması: tek geçiş, tek çizim (çizim bütçesi).
render_mode cull_back, diffuse_lambert_wrap;

uniform vec3 stripe_color : source_color = vec3(0.27, 0.25, 0.23);
uniform vec3 back_color : source_color = vec3(0.52, 0.5, 0.47);
// Çizgilerin sıklığı (modelin biriminde; gövde ~5,7 birim boyunda) ve kuyruğun başladığı yer.
uniform float stripe_freq = 6.4;
uniform float tail_from = -1.7;
// Karına doğru çizgi söner (yükseklik, modelin biriminde).
uniform vec2 belly = vec2(1.15, 1.85);
uniform float rim_dark = 0.5;
// Destekçi Paketi: Tekir'in fuları (StoreRules.cat_scarf). Boyuna boyanır (ayrı ağ yok: çizim bütçesi): boyun
// ekseninde (boy, yükseklik düzleminde) dik bir bant ve göğüste aşağı sarkan üçgen, beyaz puantiyeli.
uniform float scarf = 0.0;
uniform vec3 scarf_color : source_color = vec3(0.78, 0.16, 0.18);
uniform vec3 scarf_dot : source_color = vec3(0.98, 0.95, 0.9);
// Boynun ortası (boy, yükseklik), boynun ekseni (gövdeden başa), bandın yarı eni, boynun yarıçapı.
uniform vec2 neck = vec2(1.78, 2.5);
uniform vec2 neck_dir = vec2(0.83, 0.55);
uniform float scarf_half = 0.2;
uniform float neck_radius = 0.8;
// Göğüsteki üçgen: bandın altından ucuna uzunluğu ve en geniş yerinde yarı eni.
uniform float bib_len = 0.95;
uniform float bib_half = 0.52;

// Fuların payı (0: yok, 1: fular) ve puantiyenin koordinatı.
float scarf_mask(vec2 p, float width, out vec2 dots) {
	vec2 d = p - neck;
	float s = dot(d, neck_dir);
	float q = dot(d, vec2(-neck_dir.y, neck_dir.x));
	dots = vec2(s, width);
	float band = step(abs(s), scarf_half) * step(abs(q), neck_radius);
	// Üçgen: bandın önünde (s > 0 yanı göğüs değil; göğüs boynun altında: q < 0), aşağı sivrilir.
	float down = -q - neck_radius * 0.15;
	float t = clamp(down / bib_len, 0.0, 1.0);
	float bib = step(0.0, down) * step(down, bib_len) * step(abs(width), bib_half * (1.0 - t))
			* step(-scarf_half, s) * step(s, scarf_half + 0.5);
	dots = vec2(s, width);
	return max(band, bib);
}

void fragment() {
	vec3 base = COLOR.rgb;
	if (COLOR.a > 0.5) {
		float along = UV.x;
		float height = UV.y;
		float width = UV2.x;
		// Kuyrukta halkalar yükseklik boyunca (kuyruk kalıp pozda dik), gövdede boy boyunca.
		float tail = smoothstep(tail_from + 0.25, tail_from - 0.25, along);
		float coord = mix(along + sin(height * 2.1) * 0.22 + abs(width) * 0.35, height * 1.15, tail);
		float wave = sin(coord * stripe_freq);
		float stripe = smoothstep(0.2, 0.55, wave);
		float dorsal = max(smoothstep(belly.x, belly.y, height), tail);
		// Sırt biraz koyu, çizgiler karına doğru söner.
		base = mix(base, back_color, smoothstep(belly.y - 0.2, belly.y + 0.6, height) * (1.0 - tail) * 0.6);
		base = mix(base, stripe_color, stripe * dorsal * 0.85);
	}
	if (scarf > 0.5) {
		vec2 dots;
		float m = scarf_mask(UV, UV2.x, dots);
		if (m > 0.5) {
			vec2 cell = fract(dots * 4.2) - 0.5;
			base = mix(scarf_color, scarf_dot, step(length(cell), 0.17));
		}
	}
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	base *= mix(1.0 - rim_dark, 1.0, smoothstep(0.08, 0.45, facing));
	ALBEDO = base;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
