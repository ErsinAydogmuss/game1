extends BaseTest
## Buz Gölü (Destekçi Paketi, docs/gdd.md §10.10): kimler girer, açılışta hangi göl kurulur, donmuş gölde yürünür,
## ana gölün işleri (akvaryum) buzun balıklarını saymaz, iki gölün bölgeleri karışmaz.


func _save_at_rank(db: ContentDB, rank: int, supporter: bool) -> SaveData:
	var s := SaveData.create_new(1)
	s.xp = db.rank_xp[rank - 1]
	if supporter:
		StoreRules.grant(s, StoreRules.SUPPORTER)
	return s


func test_ice_lake_is_in_the_content() -> void:
	var db := content()
	var spot := db.spot(IceLake.ID)
	assert_true(not spot.is_empty(), "Buz Gölü var")
	assert_true(IceLake.is_frozen(db, IceLake.ID), "donmuş")
	assert_true(not IceLake.is_frozen(db, db.main_spot), "ana göl donmamış")
	assert_eq(IceLake.rank_of(db), 5, "rütbe 5'te açılır")
	assert_true(bool(spot["supporter"]), "paketin gölü")
	assert_true(not bool(db.spot(db.main_spot)["supporter"]), "ana göl herkesin")
	assert_eq(int(spot["max_shadows"]), 3, "buzun altında az gölge")
	var ice := ["ripus", "arctic_char", "burbot", "lake_trout", "crystal_fish"]
	for id: String in ice:
		assert_true(id in (spot["fish_ids"] as PackedStringArray), id + " buzda yaşar")
		assert_true(not id in (db.spot(db.main_spot)["fish_ids"] as PackedStringArray), id + " ana gölde yok")
	assert_true(db.spot(IceLake.ID)["elder"] != Dice.NO_POINT, "Dede'nin yeri var")


## 1.2.0'dan beri yayın sürümünde de Buz Gölü açık: project.godot'un ayarı (geliştirme sürümü ayara bakmaz; ayar
## unutulursa mağazadaki oyunda Buz Gölü, rehberin sayfası ve paketin karosu görünmez).
func test_release_build_has_the_ice_lake() -> void:
	assert_true(bool(ProjectSettings.get_setting(IceLake.ENABLED_SETTING, false)), "project.godot: olta/ice_lake=true")
	assert_true(IceLake.enabled(), "bu yapıda Buz Gölü var")


## Paket önce bakılır (paketsize "rütbe 5'te açılır" demek yanlış vaat), sonra rütbe.
func test_who_can_enter() -> void:
	var db := content()
	assert_eq(IceLake.lock_reason(db, _save_at_rank(db, 1, false)), "supporter", "paketsiz: paket")
	assert_eq(IceLake.lock_reason(db, _save_at_rank(db, 9, false)), "supporter", "rütbesi yeten paketsiz: yine paket")
	assert_eq(IceLake.lock_reason(db, _save_at_rank(db, 4, true)), "rank", "paketli, rütbe 4: rütbe")
	assert_eq(IceLake.lock_reason(db, _save_at_rank(db, 5, true)), "", "paketli, rütbe 5: açık")
	assert_true(IceLake.is_open(db, _save_at_rank(db, 12, true)), "sonra hep açık")
	assert_eq(IceLake.lock_reason(db, _save_at_rank(db, 5, true), "no_such_lake"), "missing", "bilinmeyen göl")
	assert_eq(IceLake.lock_reason(db, _save_at_rank(db, 1, false), db.main_spot), "", "ana göl herkese açık")


## Açılışta kayıttaki göl kurulur; girilemiyorsa (paket silindi, buz kapalı yapı) ana göl.
func test_which_lake_opens() -> void:
	var db := content()
	var s := _save_at_rank(db, 6, true)
	assert_eq(IceLake.spot_of(db, s, true), db.main_spot, "yeni kayıt ana gölde")
	s.place = IceLake.ID
	assert_eq(IceLake.spot_of(db, s, true), IceLake.ID, "buzdaki kayıt buzda açılır")
	assert_eq(IceLake.spot_of(db, s, false), db.main_spot, "buz kapalı yapıda ana göl")
	StoreRules.debug_revoke(s, StoreRules.SUPPORTER)
	assert_eq(IceLake.spot_of(db, s, true), db.main_spot, "paket gidince ana göl")
	var other := _save_at_rank(db, 6, true)
	other.place = "no_such_lake"
	assert_eq(IceLake.spot_of(db, other, true), db.main_spot, "bilinmeyen göl: ana göl")


## Donmuş gölde buzun üstü yürünür (iskele yok); suyun derinliği ve bölgesi aynen durur (gölgeler buzun altında).
func test_frozen_lake_is_walkable() -> void:
	var db := content()
	var ice := db.lake(IceLake.ID)
	var main := db.lake(db.main_spot)
	assert_true(ice.frozen and not main.frozen, "yalnızca buz donmuş")
	var middle := Vector2(0.0, 0.0)
	assert_true(ice.is_water(middle), "gölün ortası su")
	assert_true(ice.is_walkable(middle), "buzun üstü yürünür")
	assert_true(ice.depth_at(middle) > 1.0, "buzun altı derin")
	assert_true(ice.zone_at(middle) >= 0, "buzun altında bölge var")
	assert_true(not ice.is_walkable(Vector2(200.0, 200.0)), "dünyanın dışı yürünmez")
	var start: Vector2 = db.spot(IceLake.ID)["start"]
	assert_true(ice.is_walkable(start), "başlangıç yürünür")
	assert_true(ice.is_walkable(db.spot(IceLake.ID)["elder"]), "Dede'nin yeri yürünür")
	# Ana gölde suyun üstü yürünmez (değişmedi).
	var lake_point := Vector2.ZERO
	var found := false
	for z in db.zones_of(db.main_spot):
		for stand: Vector2 in (z["stands"] as Array):
			var p := stand + Vector2(0.0, -3.0)
			if main.is_water(p) and not main.on_dock(p):
				lake_point = p
				found = true
				break
		if found:
			break
	assert_true(found, "ana gölde atış noktasının önü su")
	assert_true(not main.is_walkable(lake_point), "ana gölde su yürünmez")


## Akvaryum yalnızca ana gölün türlerini alır (buzun balıkları tanka girmez; kapasite aynı).
func test_aquarium_keeps_to_the_main_lake() -> void:
	var db := content()
	var kinds := Aquarium.species(db)
	for id: String in ["ripus", "arctic_char", "burbot", "lake_trout", "crystal_fish"]:
		assert_true(not id in kinds, id + " tanka girmez")
	assert_eq(Aquarium.capacity(db), 15, "tank 15 tür")


## Bozuk göl verisi yakalanır: iki gölde aynı bölge kimliği, donmuş ya da paketli ana göl, geçersiz rütbe.
func test_lake_validation() -> void:
	var dir := "user://test_bad_lakes"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for file: String in ["rarities.json", "rules.json", "progression.json", "fish.json", "gear.json", "requests.json",
			"outfits.json"]:
		_write(dir.path_join(file), FileAccess.get_file_as_string("res://data/" + file))
	var data := JSON.parse_string(FileAccess.get_file_as_string("res://data/spots.json")) as Dictionary
	for s: Variant in data["spots"]:
		var spot: Dictionary = s
		if str(spot["id"]) == "big_lake":
			spot["frozen"] = true
		if str(spot["id"]) == IceLake.ID:
			spot["rank"] = 99
			((spot["zones"] as Array)[0] as Dictionary)["id"] = "reeds"
	_write(dir.path_join("spots.json"), JSON.stringify(data))
	var db := ContentDB.load_from(dir)
	var all := " | ".join(db.errors)
	assert_true("bölge kimliği başka gölde de var: reeds" in all, "iki gölde aynı bölge yakalanır: " + all)
	assert_true("ana göl baştan açık ve donmamış olmalı" in all, "donmuş ana göl yakalanır")
	assert_true("ice_lake: gölün rütbesi geçersiz" in all, "geçersiz rütbe yakalanır")
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.path_join(file)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
