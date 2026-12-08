extends BaseTest
## Buz Gölü'nün türleri (B4, docs/gdd.md §10.10): kendi şans garantisi (save.ice_pity), buzda bırakmak göl sevgisi
## vermez, akvaryum ve kıyafetlerin tür sayısı buz türlerini almaz (paket ana gölde avantaj vermez); beş tür ve Ak
## Sakal Buz Gölü'nün defterinde.

const ICE_FISH := ["ripus", "arctic_char", "burbot", "lake_trout", "crystal_fish"]


func _zone(spot: String) -> Dictionary:
	return content().zones_of(spot)[0]


## Buz Gölü'nün defteri: beş tür ve Ak Sakal (6); nadirlikleri tasarımdaki gibi; hepsi yalnızca buzla gelir, ana gölde
## yok.
func test_ice_lake_has_six_species() -> void:
	var db := content()
	var book := db.lake_species(IceLake.ID)
	assert_eq(book.size(), 6, "Buz Gölü 0/6")
	var expected := { "ripus": "common", "arctic_char": "fine", "burbot": "rare", "lake_trout": "epic",
		"crystal_fish": "legendary", "white_beard": "legendary" }
	var main := db.lake_species(db.main_spot)
	for id: String in expected:
		assert_true(id in book, "%s: Buz Gölü'nün defterinde" % id)
		assert_true(not id in main, "%s: ana gölde yok" % id)
		assert_eq(db.rarity_id(int(db.fish_by_id(id)["rarity"])), expected[id], "%s: nadirliği" % id)
		assert_true(WorldState.from_frozen(db, id), "%s: donmuş gölün türü" % id)
		for t: String in db.techniques_in(db.main_spot):
			if t != ContentDB.ICE:
				assert_eq(db.affinity(id, t), 0.0, "%s: %s ile gelmez" % [id, t])
	assert_true(not WorldState.from_frozen(db, "rudd") and not WorldState.from_frozen(db, Secret.KEEPER_ID),
			"ana gölün türleri donmuş gölün değil")
	assert_true(bool(_zone(IceLake.ID)["frozen"]) and not bool(_zone(db.main_spot)["frozen"]),
			"donmuş gölün bölgesi donmuş")


## Buzun şans garantisi ayrı: buzdaki av yalnızca save.ice_pity'yi, ana göldeki yalnızca save.pity'yi ilerletir;
## garantinin tabanı ve defterdeki "kaç av kaldı" o gölün sayacından.
func test_ice_pity_is_separate() -> void:
	var db := content()
	var save := SaveData.create_new(7)
	var ice := _zone(IceLake.ID)
	var main := _zone(db.main_spot)
	var common := db.rarity_index("common")
	var rare := db.rarity_index("rare")
	var every := int(db.rarity_def(rare)["pity"])
	for i in every:
		CatchOdds.note_catch(db, save, common, ice, ContentDB.ICE)
	assert_eq(int(save.ice_pity.get("rare", 0)), every, "buzun sayacı ilerledi")
	assert_eq(int(save.pity.get("rare", 0)), 0, "ana gölün sayacı aynı")
	assert_eq(CatchOdds.pity_floor(db, save, ice, ContentDB.ICE), CatchOdds.pity_floor(db, save, ice, ContentDB.ICE),
			"kararlı")
	assert_true(CatchOdds.pity_floor(db, save, ice, ContentDB.ICE) >= rare, "buzda Nadir garantisi doldu")
	assert_eq(CatchOdds.pity_floor(db, save, main, "float"), -1, "ana gölde garanti yok")
	assert_eq(CatchOdds.pity_left(db, save, rare, ice), 0, "buzda: şimdi")
	assert_eq(CatchOdds.pity_left(db, save, rare, main), every, "ana gölde: baştan")
	CatchOdds.note_catch(db, save, common, main, "float")
	assert_eq(int(save.pity.get("rare", 0)), 1, "ana göldeki av ana gölünkini ilerletir")
	assert_eq(int(save.ice_pity.get("rare", 0)), every, "buzunkine dokunmaz")
	CatchOdds.note_catch(db, save, rare, ice, ContentDB.ICE)
	assert_eq(int(save.ice_pity.get("rare", 0)), 0, "buzda Nadir tutulunca buzunki sıfırlanır")
	assert_eq(int(save.pity.get("rare", 0)), 1, "ana gölünki kalır")


## Göl sevgisi ana gölün: buzda (frozen) ya da buzun türünü (ana göle taşınan kovadan da) bırakmak sevgi vermez;
## defterde bırakılan sayısı ve sayaç yine yazılır. Ana gölde ana gölün türü eskisi gibi.
func test_release_on_ice_gives_no_love() -> void:
	var db := content()
	var save := SaveData.create_new(7)
	for id: String in ["ripus", "lake_trout", "rudd"]:
		Records.add(save.records, id, 30, 1, 0)
	var out := WorldState.release(db, save, "lake_trout", true)
	assert_eq(int(out["love"]), 0, "buzda bırakmak sevgi vermez")
	assert_eq(save.love, 0, "sevgi aynı")
	assert_eq(int(save.records["lake_trout"].get("released", 0)), 1, "defterde bırakıldı")
	assert_eq(int(save.stats.get("released", 0)), 1, "sayaç")
	assert_eq(int(WorldState.release(db, save, "ripus")["love"]), 0, "buzun türü ana gölde de sevgi vermez")
	assert_eq(int(WorldState.release(db, save, "rudd", true)["love"]), 0, "buzda ana gölün türü de")
	assert_true(int(WorldState.release(db, save, "rudd")["love"]) > 0, "ana gölde ana gölün türü sevgi verir")


## Akvaryum ve kıyafetlerin tür sayısı yalnızca ana gölün türleri: buz türleri ve Ak Sakal sayılmaz.
func test_ice_species_stay_out_of_main_progress() -> void:
	var db := content()
	var save := SaveData.create_new(7)
	for id: String in ICE_FISH:
		Records.add(save.records, id, 40, 2, 0)
	Records.add(save.records, "white_beard", 130, 5, 0)
	for id: String in ICE_FISH:
		assert_true(not id in Aquarium.species(db), "%s: akvaryuma girmez" % id)
	assert_true(Aquarium.fish(db, save).is_empty(), "tank boş")
	assert_eq(Records.species_count(save.records, db.lake_species(db.main_spot)), 0, "kıyafetin tür sayısı 0")
	for e: Dictionary in db.outfits.items:
		if str(e["unlock"]) == "species":
			assert_eq(Outfits.progress(db, save, str(e["id"])).x, 0, "%s: buz türleri ilerletmez" % e["id"])
	Records.add(save.records, "rudd", 20, 1, 0)
	assert_eq(Records.species_count(save.records, db.lake_species(db.main_spot)), 1, "ana gölün türü sayılır")
