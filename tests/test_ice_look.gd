extends BaseTest
## Buz Gölü'nün görünüşü (B2, docs/gdd.md §10.10): ekranda yağış kar, kar gecesinde fırtına yok; donmuş gölün ışığı
## soğuk ama vakit aynı (gece yine gece); kar yağışı tek parçacık düğümü; buzun, karlı zeminin, kayaların, ağaçların ve
## dağların malzemesi; Dede'nin feneri ve kızağı; Dede'nin buzdaki hava sözleri.


func test_snow_instead_of_rain_on_ice() -> void:
	assert_eq(Weather.shown("rain", "morning", true), "snow", "buzda yağmur kar")
	assert_eq(Weather.shown("rain", "night", true), "snow", "buzda kar gecesi fırtına değil")
	assert_eq(Weather.shown("rain", "", true), "snow", "buzda günün havası kar")
	assert_eq(Weather.shown("rain", "night", false), "storm", "ana gölde yağmurlu gece fırtına")
	assert_eq(Weather.shown("rain", "noon", false), "rain", "ana gölde yağmur")
	assert_eq(Weather.shown("rain", "", false), "rain", "günün havası: fırtına yok")
	for kind: String in ["clear", "cloudy", "fog"]:
		assert_eq(Weather.shown(kind, "night", true), kind, kind + " buzda aynen")
		assert_eq(Weather.shown(kind, "night", false), kind, kind + " ana gölde aynen")


## Paneller (Bugün, defter) havayı oyuncunun bulunduğu göle göre gösterir.
func test_frozen_now_follows_the_lake() -> void:
	var db := content()
	var s := SaveData.create_new(1)
	s.xp = db.rank_xp[IceLake.rank_of(db) - 1]
	StoreRules.grant(s, StoreRules.SUPPORTER)
	assert_true(not IceLake.frozen_now(db, s), "ana gölde donmuş değil")
	s.place = IceLake.ID
	assert_eq(IceLake.frozen_now(db, s), IceLake.enabled(), "buzdaki kayıt (buz açık yapıda) donmuş")
	StoreRules.debug_revoke(s, StoreRules.SUPPORTER)
	assert_true(not IceLake.frozen_now(db, s), "paket gidince ana gölde")


## Soğuk ışık: gündüz gök ve güneş maviye kayar, parlaklık biraz kısılır (kar gözü almasın); gece aynı (fener ve gece
## görünüşü bozulmaz). Hava alanları (yağış, bulut, gece) değişmez: kar taneleri ve bulut gölgeleri aynı kurala uyar.
func test_icy_light_is_colder_but_keeps_the_time() -> void:
	for phase: String in DayClock.PHASES:
		for weather: String in ["clear", "cloudy", "rain", "fog"]:
			var look := DayLook.of(phase, weather)
			var icy := DayLook.icy(look)
			var label := "%s/%s" % [phase, weather]
			assert_eq(icy.keys(), look.keys(), label + ": aynı alanlar")
			for key: String in ["night", "rain", "cloud", "glow", "lamps", "sun_dir", "fog_begin", "fog_end"]:
				assert_eq(icy[key], look[key], "%s: %s aynı" % [label, key])
			var sky: Color = look["sky"]
			var cold: Color = icy["sky"]
			assert_true(_far(cold, DayLook.ICY_SKY) <= _far(sky, DayLook.ICY_SKY) + 0.0001, label + ": gök buzun göğüne yakın")
			assert_true((icy["sun"] as Color).b >= (look["sun"] as Color).b - 0.0001, label + ": güneş daha soğuk ya da aynı")
			assert_true(float(icy["exposure"]) <= float(look["exposure"]) + 0.0001, label + ": parlaklık artmaz")
			if float(look["night"]) >= 1.0:
				assert_eq(icy["sun"], look["sun"], label + ": gece güneşin rengi aynı")
				assert_between(float(icy["exposure"]), float(look["exposure"]) - 0.0001, float(look["exposure"]) + 0.0001,
						label + ": gece parlaklık aynı")
	var noon := DayLook.of("noon", "clear")
	assert_true(float(DayLook.icy(noon)["exposure"]) < float(noon["exposure"]), "öğle karda biraz kısık")


static func _far(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


## Kar tek CPUParticles3D'de (yağmurun düğümü; tek çizim), yavaş düşer, kelebeğin ayarlarını taşımaz.
func test_snow_particles() -> void:
	assert_true("snow" in AmbientParticles.KINDS, "kar bir tür")
	# set_kind ağaçta çalışır (restart): ayarlar doğrudan kurulur (bot oyunda kind'ı denetler).
	var p := AmbientParticles.new()
	p.call("_butterflies")
	p.call("_snow")
	assert_eq(p.amount, AmbientParticles.SNOW_AMOUNT, "tane sayısı")
	assert_true(p.initial_velocity_max < AmbientParticles.RAIN_SPEED * 0.25, "kar yağmurdan çok yavaş düşer")
	assert_true(p.color_initial_ramp == null and p.flatness == 0.0 and not p.particle_flag_align_y,
			"kelebeğin ayarları geri alındı")
	assert_true(p.mesh is QuadMesh, "tane bir dörtgen")
	var material := (p.mesh as QuadMesh).material as StandardMaterial3D
	assert_true(material != null and material.billboard_mode == BaseMaterial3D.BILLBOARD_PARTICLES
			and material.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "kameraya dönük, ışıksız")
	p.free()


## strings.csv'nin anahtarları (birleştirilen anahtarlar test_content_db'nin taramasına girmez).
static func _keys() -> Dictionary:
	var out := {}
	var f := FileAccess.open("res://localization/strings.csv", FileAccess.READ)
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() >= 3 and not row[1].is_empty() and not row[2].is_empty():
			out[row[0]] = true
	return out


## Saat çipinde ve panellerde kar ikonu kodla (Ersin'in görseli yok: çipin atlasına girmez).
func test_snow_icon_is_drawn() -> void:
	assert_true("weather_snow" in SkyIcons.KINDS, "kar ikonu var")
	assert_true("weather_snow" in SkyIcons.DRAWN_ONLY, "kodla çizilir")
	assert_true(_keys().has("WEATHER_snow"), "Karlı / Snowy çevirisi")


## Dede'nin buzdaki hava sözleri (main._world_line: "UI_DEDE_ICE_WEATHER_" + Weather.shown): açık havada söz yok.
func test_ice_weather_lines_exist() -> void:
	var keys := _keys()
	for kind: String in ["cloudy", "snow", "fog"]:
		assert_true(keys.has("UI_DEDE_ICE_WEATHER_" + kind), "buzda %s sözü" % kind)


## Donmuş gölün sahnesi: buz kendi gölgelendiricisinde, zemin karlı (çimen karoları yok), kayalar, ağaçlar ve uzaktaki
## dağlar karlı (yosun yok), dağlar tek ağda; Dede'nin feneri gece lamba (ışık havuzu), feneri ve kızağı balıkçıya
## engel; ana göl eskisi gibi. (Buzun altındaki gölgenin seçildiğini ice botu ölçer: ÖLÇÜ satırları.)
func test_frozen_scene_materials() -> void:
	var db := content()
	var ice_lake := db.lake(IceLake.ID)
	var scene := LakeScene.new()
	scene.setup(ice_lake)
	var ice := scene.find_child("Ice", false, false) as MeshInstance3D
	assert_true(ice != null, "buz var")
	var ice_mat := ice.material_override as ShaderMaterial
	assert_true(ice_mat != null and ice_mat.shader.resource_path == "res://scenes/world/ice.gdshader", "buzun gölgelendiricisi")
	var ground := (scene.find_child("Terrain", false, false) as MeshInstance3D).material_override as ShaderMaterial
	assert_eq(float(ground.get_shader_parameter("snow")), 1.0, "zemin karlı")
	assert_true(not bool(ground.get_shader_parameter("use_tiles")), "çimen karoları kullanılmaz")
	var snowy := 0
	var mossy := 0
	for node in scene.find_children("*", "MeshInstance3D", true, false):
		var m := (node as MeshInstance3D).material_override as ShaderMaterial
		if m == null or m.shader == null or not m.shader.resource_path.ends_with("moss.gdshader"):
			continue
		if float(m.get_shader_parameter("snow")) > 0.5:
			snowy += 1
		if float(m.get_shader_parameter("moss_amount")) > 0.0:
			mossy += 1
	assert_true(snowy >= 3, "kayalar, ağaçlar ve dağlar karlı (%d malzeme)" % snowy)
	assert_eq(mossy, 0, "buzda yosun yok")
	assert_eq(scene.find_children("Mountains*", "MeshInstance3D", true, false).size(), 1, "uzaktaki dağlar tek ağ")
	assert_true(scene.lamp_points().is_empty(), "kamp kurulmadan lamba yok")
	assert_true(scene.camp_blockers().is_empty(), "kamp kurulmadan engel yok")
	var spot := db.spot(IceLake.ID)
	var seat: Vector2 = spot["elder"]
	scene.build_ice_camp(seat, spot["elder_face"], 0.45)
	var lamps := scene.lamp_points()
	assert_eq(lamps.size(), 1, "Dede'nin feneri tek lamba")
	assert_between(lamps[0].distance_to(seat), 0.4, 1.2, "fener Dede'nin yanında")
	assert_eq(scene.camp_blockers().size(), 2, "fener ve kızak engel")
	assert_true(scene.find_child("Sled", true, false) != null, "kızak var")
	var main_scene := LakeScene.new()
	main_scene.setup(db.lake(db.main_spot))
	var main_ground := (main_scene.find_child("Terrain", false, false) as MeshInstance3D).material_override as ShaderMaterial
	assert_eq(float(main_ground.get_shader_parameter("snow")), 0.0, "ana gölün zemini karsız")
	assert_true(main_scene.find_child("Ice", false, false) == null, "ana gölde buz yok")
	assert_eq(main_scene.lamp_points().size(), 2, "ana gölde kamp ateşi ve fener")
	main_scene.free()
	scene.free()
