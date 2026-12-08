extends BaseTest
## Kayıt: gidiş-dönüş, bozuk verinin ayıklanması, atomik yazma.


func test_roundtrip_keeps_every_field() -> void:
	var s := SaveData.create_new(1000)
	s.coins = 12
	s.session = 3
	s.casts = 40
	s.catches = 9
	s.hint_step = 4
	s.records = { "carp": { "count": 2, "best_cm": 61, "best_stars": 3, "first_unix": 1200, "released": 1 } }
	s.settings = { "sfx": false, "vibration": true, "locale": "tr" }
	s.flags = { "seen_card": true }
	s.character = "boy"
	s.bucket = [{ "fish": "rudd", "size_cm": 22, "stars": 3 }]
	s.owned = PackedStringArray(["reel_smooth", "bucket_big"])
	s.loadouts = { "shared": { "reel": "reel_smooth" }, "float": { "bait": "bait_corn" }, "spin": { "rod": "rod_spin_light" } }
	s.technique = "spin"
	s.traps = [{ "id": 2, "zone": "reeds", "x": -16.5, "z": 1.25, "placed_unix": 1100, "last_unix": 1500, "progress_s": 900,
			"items": [{ "fish": "crayfish", "size_cm": 11, "stars": 2 }], "trash": "boot" }]
	s.trap_serial = 3
	s.baits = { "bait_corn": 12 }
	s.xp = 150
	s.love = 9
	s.pity = { "rare": 14, "epic": 30 }
	s.stats = { "earned": 120, "sold": 11 }
	# v5 (Dalga 4): oyun saati, çay, istekler, Gölün Sırrı.
	s.clock_s = 2000
	s.tea_at = 7
	s.requests = [{ "slot": 1, "kind": "size", "want": { "fish": "tench", "size_cm": 30 }, "goal": 1, "progress": 0,
			"day": 1, "serial": 4, "reward": { "coins": 45, "xp": 22, "love": 4 } }]
	s.request_serial = 5
	s.request_day = 1
	s.reroll_day = 0
	s.letters = 2
	s.letter_at = 6
	s.map_pieces = 1
	s.keeper = 0
	# v6 (Dalga 5): akvaryumun kutusu, Tekir, kıyafet.
	s.aquarium_box = 3600 * 12 + 5
	s.aquarium_unix = 1400
	s.cat_fed = 3
	s.cat_meal_at = 8
	s.outfit = { "hat": "hat_straw", "vest": "vest_red" }
	# v10 (Buz Gölü): oynanan göl ve buzun şans garantisi.
	s.place = "ice_lake"
	s.ice_pity = { "rare": 3 }
	var back := SaveData.from_dict(s.to_dict())
	assert_eq(back.to_dict(), s.to_dict(), "bütün alanlar aynen döner")
	assert_eq(back.to_dict()["version"], SaveData.VERSION, "sürüm yazılır")


func test_new_save_has_seed_and_id() -> void:
	var s := SaveData.create_new(5)
	assert_true(s.seed > 0, "seed atanır")
	assert_eq(s.player_id.length(), 32, "oyuncu kimliği 16 bayt hex")
	assert_eq(s.created_unix, 5, "oluşturma zamanı")


func test_bad_values_are_sanitized() -> void:
	var back := SaveData.from_dict({
		"version": 1, "coins": -5, "session": -1, "records": {
			"carp": { "count": 1, "best_cm": 50, "best_stars": 9 },
			"pike": { "count": 0 },
			"bad": "yok",
		},
		"settings": "bozuk", "character": "",
		"bucket": [{ "fish": "rudd", "size_cm": 20 }, { "fish": "", "size_cm": 9 }, "yok", { "fish": "carp", "size_cm": -3 }],
		"owned": ["reel_smooth", "reel_smooth", 5, ""],
		"loadouts": { "float": { "reel": "reel_smooth", "line": 7 }, "spin": "bozuk" },
		"baits": { "bait_corn": 5, "bait_dough": -2, "bait_maggot": "çok" },
		"xp": -10, "pity": { "rare": "3" },
	})
	var v4 := SaveData.from_dict({
		"version": 4, "technique": 5, "trap_serial": -2,
		"traps": [
			{ "id": 1, "zone": "reeds", "x": 1.0, "z": 2, "placed_unix": -9, "items": [{ "fish": "crayfish", "size_cm": 9 }, "yok"] },
			{ "zone": "", "x": 1.0, "z": 2.0 }, { "zone": "reeds", "x": "bir", "z": 2.0 }, "bozuk",
		],
	})
	assert_eq(back.coins, 0, "negatif para sıfırlanır")
	assert_eq(back.session, 0, "negatif oturum sıfırlanır")
	assert_true(back.records.has("carp"), "geçerli kayıt kalır")
	assert_eq(int(back.records["carp"]["best_stars"]), 5, "yıldız 1..5'e sıkıştırılır")
	assert_true(not back.records.has("pike"), "sayısı 0 olan kayıt düşer")
	assert_true(not back.records.has("bad"), "bozuk kayıt düşer")
	assert_eq(back.settings, {}, "bozuk ayarlar boş sözlük olur")
	assert_eq(back.character, "girl", "boş karakter varsayılana döner")
	assert_eq(back.bucket.size(), 1, "kovada yalnızca geçerli satır kalır")
	assert_eq(int(back.bucket[0]["stars"]), 1, "eksik yıldız 1 olur")
	assert_eq(back.owned, PackedStringArray(["reel_smooth"]), "takım listesi tekrarsız ve yalnızca yazı")
	assert_eq(back.loadouts, { "float": {}, "shared": { "reel": "reel_smooth" } },
			"bozuk kuşanma düşer (makara v4 göçüyle ortak sete geçer)")
	assert_eq(back.baits, { "bait_corn": 5 }, "eksi ve bozuk yem sayısı düşer")
	assert_eq(back.xp, 0, "eksi rütbe puanı sıfırlanır")
	assert_eq(back.pity, { "rare": 3 }, "sayı yazısı okunur")
	assert_eq(v4.technique, "float", "yazı olmayan teknik şamandıra olur")
	assert_eq(v4.trap_serial, 2, "eksi tuzak sayacı sıfırlanır, kurulu tuzağın kimliğinin üstüne çıkar")
	assert_eq(v4.traps.size(), 1, "bölgesi ya da yeri bozuk tuzak düşer")
	assert_eq(int(v4.traps[0]["placed_unix"]), 0, "eksi zaman sıfırlanır")
	assert_eq(float(v4.traps[0]["z"]), 2.0, "tamsayı yer okunur")
	assert_eq(v4.traps[0]["items"], [{ "fish": "crayfish", "size_cm": 9, "stars": 1 }], "tuzağın içi kova gibi ayıklanır")


## Tuzak kimliğiyle bulunur: kimliği aynı ikinci tuzak düşer, sayaç kurulu tuzakların kimliğinin
## üstüne çıkar (yeni tuzak eskisinin kimliğini almaz).
func test_trap_ids_stay_unique() -> void:
	var trap := { "zone": "reeds", "x": -16.5, "z": 1.25, "items": [] }
	var a := trap.duplicate(true)
	a["id"] = 5
	var b := trap.duplicate(true)
	b["id"] = 5
	b["x"] = -14.0
	var c := trap.duplicate(true)
	c["id"] = 2
	var s := SaveData.from_dict({ "version": SaveData.VERSION, "trap_serial": 1, "traps": [a, b, c] })
	assert_eq(s.traps.size(), 2, "kimliği aynı ikinci tuzak düşer")
	assert_eq(float(s.traps[0]["x"]), -16.5, "ilki kalır")
	assert_eq(s.trap_serial, 6, "sayaç en büyük kimliğin üstünde")
	var db := content()
	var placed := TrapSim.place(db, s, db.main_spot, "reeds", Vector2(-16.0, 1.0), 100)
	assert_true(TrapSim.find(s, int(placed["id"])) == s.traps.size() - 1, "yeni tuzağın kimliği eşsiz")


## Elle bozulmuş ya da hatalı yazılmış tek bir değer bütün ilerlemeyi sildirmez: o alan
## varsayılana döner, gerisi korunur.
func test_wrong_types_keep_the_rest() -> void:
	var back := SaveData.from_dict({
		"version": 1, "coins": null, "catches": "yedi", "casts": "12", "seed": 4242,
		"player_id": 99, "records": { "rudd": { "count": "3", "best_cm": null } },
	})
	assert_true(back != null, "türü bozuk alanlarla da kayıt okunur")
	if back == null:
		return
	assert_eq(back.coins, 0, "null para varsayılana döner")
	assert_eq(back.catches, 0, "sayı olmayan yazı varsayılana döner")
	assert_eq(back.casts, 12, "sayı yazısı okunur")
	assert_eq(back.seed, 4242, "sağlam alan korunur")
	assert_eq(back.player_id, "", "yazı olmayan kimlik boş kalır (açılışta yenisi verilir)")
	assert_true(back.records.has("rudd") and int(back.records["rudd"]["count"]) == 3, "kayıt defteri korunur")


## Okunamayan kayıt üstüne yazılmadan kenara alınır: bozuksa .corrupt, daha yeni bir sürümün
## kaydıysa (eski bir yapı yüklendiyse) .newer.
func test_unreadable_saves_are_set_aside() -> void:
	var path := "user://test_save_aside.json"
	var abs_path := ProjectSettings.globalize_path(path)
	for suffix: String in [".corrupt", ".newer"]:
		DirAccess.remove_absolute(abs_path + suffix)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({ "version": SaveData.VERSION + 1, "coins": 9 }))
	f.close()
	assert_true(SaveStore.read(path) == null, "yeni sürümün kaydı okunmaz")
	assert_true(FileAccess.file_exists(path + ".newer") and not FileAccess.file_exists(path),
			"yeni sürümün kaydı kenara alınır")
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{ bozuk")
	f.close()
	assert_true(SaveStore.read(path) == null, "bozuk kayıt okunmaz")
	assert_true(FileAccess.file_exists(path + ".corrupt"), "bozuk kayıt kenara alınır")
	for suffix: String in [".corrupt", ".newer"]:
		DirAccess.remove_absolute(abs_path + suffix)


func test_old_version_is_migrated() -> void:
	var d := SaveData.migrate({ "coins": 3 })
	assert_eq(int(d["version"]), SaveData.VERSION, "sürümsüz kayıt güncel sürüme gelir")


## Gerçek bir v1 kaydı (tests/fixtures/save_v1.json, değiştirme): v2'de olta alanı gider,
## defter, ayarlar ve sayaçlar korunur, yeni alanlar boş başlar, bambu kamış kuşanılı kalır.
func test_v1_save_migrates_to_v2() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v1.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v1 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	var s := SaveData.from_dict(raw)
	var out := s.to_dict()
	assert_eq(int(out["version"]), SaveData.VERSION, "güncel sürüm")
	assert_true(not out.has("rod"), "eski olta alanı gider")
	assert_eq(s.seed, 4242, "seed korunur")
	assert_eq(s.catches, 9, "sayaçlar korunur")
	assert_eq(int(s.records["rudd"]["count"]), 7, "defter korunur")
	assert_eq(int(s.records["rudd"]["released"]), 0, "bırakılan sayısı 0 başlar")
	assert_eq(str(s.settings["locale"]), "tr", "ayarlar korunur")
	assert_true(s.bucket.is_empty() and s.owned.is_empty() and s.baits.is_empty(), "kova, takım ve yem boş")
	assert_eq(s.xp, 0, "rütbe puanı 0")
	assert_eq(Economy.equipped(content(), s, "rod"), "rod_bamboo", "bambu kamış kuşanılı kalır")
	assert_eq(SaveData.from_dict(out).to_dict(), out, "göçten sonraki kayıt gidiş-dönüşte aynı")


## v0.2'nin gerçek bir kaydı (oyunun mantığıyla üretildi; değiştirilmez): v3'e göçer. Rütbe
## eğrisi uzadı; rütbe puanı yeni eğriye taşınır, rütbe (7) ve rütbedeki ilerleme aynı kalır.
func test_v2_save_migrates_to_v3() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v2.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v2 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	var db := content()
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüm")
	assert_eq(s.seed, 4242, "seed")
	assert_eq(s.coins, 195, "para")
	assert_eq(s.bucket.size(), 2, "kovadaki balıklar")
	assert_eq(str(s.bucket[0]["fish"]), "pike", "kovadaki ilk balık")
	assert_true("reel_smooth" in s.owned and "bobber_sensitive" in s.owned, "alınan takım")
	assert_eq(Economy.equipped(db, s, "reel"), "reel_smooth", "kuşanılan makara")
	assert_eq(Economy.equipped(db, s, "bait"), "bait_maggot", "kuşanılan yem")
	assert_eq(int(s.baits["bait_maggot"]), 17, "yem sayısı")
	assert_eq(_rank_in(SaveData.XP_CURVE_V2, 902), 7, "v2'de rütbe 7 (902 puan)")
	assert_eq(Rank.rank(db, s), 7, "göçten sonra da rütbe 7")
	assert_eq(s.xp, 2054, "puan yeni eğride rütbe 7'nin aynı yerinde (900 + 2 → 2050 + 4)")
	assert_eq(int(s.pity["epic"]), 18, "Destansı sayacı")
	assert_eq(int(s.records["rudd"]["released"]), 1, "bırakılan balık")
	assert_eq(s.love, 1, "göl sevgisi")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v0.3'ün gerçek bir kaydı (denge botu büyük gölde sandalı alıp mersini bırakana kadar oynadı;
## değiştirilmez): v4'e göçer. Makara ve misina her teknikte ortak sete taşınır; kuşanılan takım,
## rütbe ve kova aynı kalır; elindeki teknik şamandıra, tuzak yok.
func test_v3_save_migrates_to_v4() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v3.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v3 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	var db := content()
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüm")
	assert_eq(s.xp, 7802, "rütbe puanı aynen")
	assert_eq(Rank.rank(db, s), 12, "rütbe")
	assert_true(Zones.BOAT in s.owned, "sandal alınmış")
	assert_true(Zones.unlocked(db, s, db.zone(db.main_spot, "deep_water")), "derin orta açık")
	assert_true(bool(s.flags.get("visited_deep_water", false)), "gidilen bölgeler bayrakta")
	assert_eq(s.bucket.size(), 4, "kovadaki balıklar")
	assert_eq(str(s.bucket[0]["fish"]), "bream", "kovadaki ilk balık")
	assert_eq(Economy.equipped(db, s, "rod"), "rod_float_glass", "kuşanılan olta")
	assert_eq(Economy.equipped(db, s, "reel"), "reel_quick", "kuşanılan makara (ortak sette)")
	assert_eq(Economy.equipped(db, s, "line"), "line_fluoro", "kuşanılan misina (ortak sette)")
	assert_eq(Economy.equipped(db, s, "hook"), "hook_large", "kuşanılan iğne")
	assert_eq(s.loadouts["shared"], { "reel": "reel_quick", "line": "line_fluoro" }, "ortak set")
	assert_true(not (s.loadouts["float"] as Dictionary).has("reel"), "makara şamandıranın setinden çıktı")
	assert_eq(s.technique, "float", "elindeki teknik şamandıra")
	assert_true(s.traps.is_empty() and s.trap_serial == 0, "tuzak yok")
	assert_eq(int(s.records["sturgeon"]["released"]), 1, "mersin göle bırakıldı")
	assert_eq(s.love, 40, "göl sevgisi")
	assert_eq(int(s.pity["legendary"]), 4, "Efsanevi sayacı")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v0.4'ün gerçek bir kaydı (denge botu spin, dip ve sinek kamışını, ilk tuzağı alıp sazlığa bırakana
## kadar oynadı; botun saniyeleri gerçek saate taşındı; değiştirilmez): okunur ve gidiş-dönüşte aynı
## kalır (v5 göçü bundan sınanır: test_v4_save_migrates_to_v5). Teknik başına setler, ortak makara ve
## misina, elindeki teknik, kurulmuş tuzak ve içeriği, tuzak sayacı.
func test_v4_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v4.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v4 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	var db := content()
	var rules := db.rules
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüm")
	assert_eq(s.technique, "fly", "elindeki teknik")
	for t: String in ["spin", "bottom", "fly"]:
		assert_true(Economy.technique_ready(db, s, t), "%s kamışı alınmış" % t)
	assert_eq(Economy.equipped(db, s, "rod", "spin"), "rod_spin_light", "spin kamışı spinin setinde")
	assert_eq(Economy.equipped(db, s, "lure", "spin"), "lure_spinner", "kuşanılan yapay yem")
	assert_eq(Economy.equipped(db, s, "rod", "bottom"), "rod_carp_1", "dip kamışı dipin setinde")
	assert_eq(Economy.equipped(db, s, "rod"), "rod_float_glass", "şamandıranın kamışı")
	assert_eq(Economy.equipped(db, s, "reel", "bottom"), "reel_smooth", "makara her teknikte ortak")
	assert_eq(Economy.equipped(db, s, "line", "fly"), "line_mono", "misina her teknikte ortak")
	assert_eq(s.traps.size(), 1, "bir tuzak kurulu")
	assert_eq(TrapSim.owned(db, s), 1, "bir tuzağı var")
	assert_eq(TrapSim.spare(db, s), 0, "boşta tuzak yok")
	assert_eq(s.trap_serial, 4, "tuzak zarı sayacı")
	if s.traps.size() == 1:
		var trap := s.traps[0]
		assert_eq(str(trap["zone"]), "reeds", "tuzak sazlıkta")
		assert_eq((trap["items"] as Array).size(), rules.trap_max, "içeriği kurulunca belli")
		assert_eq(int(trap["progress_s"]), 270, "dolma")
		TrapSim.update(rules, trap, int(trap["last_unix"]) + 2 * rules.trap_fill_s)
		assert_eq(TrapSim.ready(rules, trap), 2, "kayıttan sonra da gerçek saatle dolar")
	assert_eq(int(s.records["crayfish"]["count"]), 4, "kerevit defterde")
	assert_eq(int(s.stats["trapped"]), 3, "tuzaktan toplanan")
	var fresh := SaveData.from_dict(raw)
	assert_eq(SaveData.from_dict(fresh.to_dict()).to_dict(), fresh.to_dict(), "gidiş-dönüşte aynı")


## v0.4'ün gerçek kaydı (tests/fixtures/save_v4.json, değiştirilmez) v5'e göçer: oyun saati sabahtan
## (gün 0), çay içilmedi, istek, mektup ve harita parçası yok; ilk şişe kaydın balık sayısından
## sayılır (eski oyuncu da onu yeni balıklarla bulur); tuzakta çöp yok; v4'ün her şeyi aynen.
func test_v4_save_migrates_to_v5() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v4.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v4 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 4, "örnek v4 kaydı")
	var s := SaveData.from_dict(raw)
	var db := content()
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüme göçtü")
	assert_eq(s.clock_s, 0, "oyun saati sabahtan")
	assert_eq(DayClock.phase(db.rules, s.clock_s), "morning", "ilk vakit sabah")
	assert_eq(s.tea_at, -1, "çay içilmedi")
	assert_true(s.requests.is_empty() and s.request_day == -1 and s.reroll_day == -1, "istek yok")
	assert_eq(s.letters, 0, "mektup yok")
	assert_eq(s.letter_at, s.catches, "ilk şişe şimdiki balık sayısından sayılır")
	assert_true(s.catches > 0, "örnek kayıtta balık var")
	assert_eq(s.map_pieces, 0, "harita parçası yok")
	assert_eq(s.keeper, 0, "Bekçi tutulmadı")
	for trap in s.traps:
		assert_eq(str(trap["trash"]), "", "tuzakta çöp yok")
	assert_eq(s.love, int((raw as Dictionary)["love"]), "göl sevgisi aynen")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "göçten sonra gidiş-dönüşte aynı")


## v5'in alanları bozuksa ayıklanır: eksi saat sıfır, mektup ve parça sınırda, istekler (türü bilinen bir tür:
## bilinmeyen tür hiç bitmez, altın yuvada Gölün Sırrı'nı kilitlerdi; yuvası 0..3 ve tekrarsız, hedef en az 1,
## ilerleme hedefte kalır), tuzağın çöpü yazı.
func test_v5_bad_values_are_sanitized() -> void:
	var s := SaveData.from_dict({
		"version": 5, "clock_s": -40, "tea_at": -9, "letters": 99, "letter_at": -3, "map_pieces": 7, "keeper": -1,
		"request_serial": -2, "request_day": -5, "reroll_day": "dün",
		"requests": [
			{ "slot": 0, "kind": "species", "want": { "fish": "rudd", "size_cm": -4, "bad": [1] }, "goal": 3, "progress": 9,
				"reward": { "coins": 30, "xp": -1 } },
			{ "slot": 0, "kind": "zone", "goal": 2 },
			{ "slot": 7, "kind": "species" }, { "slot": 2, "kind": "" }, "bozuk", { "slot": 1, "kind": "foo", "goal": 1 },
			{ "slot": 3, "kind": "secret", "goal": 0, "want": "yok" },
		],
		"traps": [{ "id": 1, "zone": "reeds", "x": 1.0, "z": 2.0, "items": [], "trash": 5 }],
	})
	assert_eq(s.clock_s, 0, "eksi saat sıfırlanır")
	assert_eq(s.tea_at, -1, "çay sayacı en az -1")
	assert_eq(s.letters, SaveData.MAX_LETTERS, "mektup sınırda")
	assert_eq(s.letter_at, 0, "eksi şişe sayacı sıfırlanır")
	assert_eq(s.map_pieces, SaveData.MAX_MAP_PIECES, "parça sınırda")
	assert_eq(s.keeper, 0, "eksi Bekçi sayısı sıfırlanır")
	assert_eq(s.request_serial, 2, "eksi istek sayacı kayıttaki isteklerin sırasının üstünde (sırasız istekler 0 ve tekrarlanan 1)")
	assert_eq(s.request_day, -1, "gün en az -1")
	assert_eq(s.reroll_day, -1, "yazı olan gün varsayılana döner")
	assert_eq(s.requests.size(), 2, "yuvası tekrarlı, bozuk, türsüz ya da bilinmeyen türde istek düşer")
	if s.requests.size() == 2:
		var first := s.requests[0]
		assert_eq(int(first["progress"]), 3, "ilerleme hedefte kalır")
		assert_eq(first["want"], { "fish": "rudd" }, "eksi ve yazı olmayan istek bilgisi düşer")
		assert_eq(first["reward"], { "coins": 30 }, "eksi ödül düşer")
		assert_eq(int(s.requests[1]["goal"]), 1, "hedef en az 1")
		assert_eq(s.requests[1]["want"], {}, "bozuk istek bilgisi boş")
		assert_eq([int(first["serial"]), int(s.requests[1]["serial"])], [0, 1], "tekrarlanan sıra numarası yenilenir")
	assert_eq(str(s.traps[0]["trash"]), "", "yazı olmayan çöp boş")


## Son çayın ve sıradaki şişenin sayacı tutulan balıktan büyük olamaz; istek sayacı kayıttaki isteklerin
## sırasının üstünde kalır (aynı zar aynı isteği vermesin).
func test_v5_counters_follow_the_save() -> void:
	var s := SaveData.from_dict({
		"version": 5, "catches": 3, "tea_at": 50, "letter_at": 80, "request_serial": 2,
		"requests": [{ "slot": 0, "kind": "species", "serial": 7, "goal": 2 }, { "slot": 1, "kind": "zone", "serial": 4 }],
	})
	assert_eq(s.tea_at, 3, "çay sayacı balık sayısında kalır")
	assert_eq(s.letter_at, 3, "şişe sayacı balık sayısında kalır")
	assert_eq(s.request_serial, 8, "istek sayacı isteklerin en büyük sırasının bir üstü")
	var kept := SaveData.from_dict({ "version": 5, "catches": 9, "tea_at": 4, "letter_at": 6, "request_serial": 12 })
	assert_eq([kept.tea_at, kept.letter_at, kept.request_serial], [4, 6, 12], "doğru sayaçlar değişmez")
	# Şişe sayacı yoksa göçteki gibi balık sayısından sayılır (0 olsaydı eski oyuncunun şişesi hemen çıkardı).
	assert_eq(SaveData.from_dict({ "version": 5, "catches": 9 }).letter_at, 9, "eksik şişe sayacı balık sayısı")


## Rütbe puanı eğriden eğriye taşınınca her eşikte ve aralığın içinde rütbe aynı kalır,
## rütbedeki ilerleme oranı korunur.
func test_xp_remap_keeps_rank_and_progress() -> void:
	var old := SaveData.XP_CURVE_V2
	var cur := SaveData.XP_CURVE_V3
	assert_eq(old.size(), cur.size(), "iki eğride rütbe sayısı aynı")
	var points: Array[int] = [0, 1, old[old.size() - 1] + 777]
	for r in old.size() - 1:
		points.append_array([old[r], old[r] + 1, (old[r] + old[r + 1]) >> 1, old[r + 1] - 1])
	for xp in points:
		var moved := SaveData.remap_xp(xp, old, cur)
		var rank := _rank_in(old, xp)
		assert_eq(_rank_in(cur, moved), rank, "%d puan (rütbe %d) → %d" % [xp, rank, moved])
		if rank < old.size():
			var before := float(xp - old[rank - 1]) / float(old[rank] - old[rank - 1])
			var after := float(moved - cur[rank - 1]) / float(cur[rank] - cur[rank - 1])
			assert_between(after, before - 0.02, before + 0.001, "%d puanda ilerleme korunur" % xp)
	assert_eq(SaveData.remap_xp(-5, old, cur), -5, "eksi puana dokunulmaz (okurken sıfırlanır)")


## progression.json'un eğrisi son kayıt sürümünün eğrisi: eğri değişirse eski kayıtların rütbesi
## düşer. Değiştirince SaveData'ya yeni sürüm, yeni eğri sabiti ve göç adımı ekle.
func test_rank_curve_is_the_latest() -> void:
	var curve: Array[int] = []
	for xp in content().rank_xp:
		curve.append(xp)
	assert_eq(curve, SaveData.XP_CURVE_V3, "progression.json xp = SaveData.XP_CURVE_V3")


static func _rank_in(curve: Array[int], xp: int) -> int:
	var rank := 1
	for i in range(1, curve.size()):
		if xp >= curve[i]:
			rank = i + 1
	return rank


## Dalga 4'ün gerçek bir kaydı (tests/fixtures/save_v5.json, değiştirilmez: denge botu final hazır olana kadar
## oynadı (altı mektup, dört harita parçası, altın hamur); botun saniyeleri gerçek saate taşındı): okunur ve
## gidiş-dönüşte aynı kalır. Oyun saati, Dede'nin istekleri ve sayaçları, Gölün Sırrı, göl sevgisi, bırakma ve çöp
## sayaçları, tuzakta çöp alanı; final gecesi (Bekçi henüz bırakılmadı). Sonraki sürümün göçü bundan sınanır.
func test_v5_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v5.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v5 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 5, "örnek v5 kaydı")
	var db := content()
	var rules := db.rules
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüm")
	assert_eq(s.clock_s, 6031, "oyun saati")
	assert_eq(DayClock.day(rules, s.clock_s), 4, "dördüncü oyun günü")
	assert_eq(DayClock.phase(rules, s.clock_s), "morning", "sabah")
	assert_eq(s.letters, Secret.LETTERS.size(), "altı mektup")
	assert_eq(s.map_pieces, SaveData.MAX_MAP_PIECES, "dört harita parçası")
	assert_true(Secret.has_dough(s), "altın hamur")
	assert_eq(s.keeper, 0, "Bekçi henüz bırakılmadı")
	# Yapı 5: final bölge canavarlarını da ister (kayıttan türer: v5'in kaydında yok).
	assert_true(not Secret.final_ready(s), "canavarlar tutulmadan final hazır değil")
	Bosses.debug_catch_all(db, s)
	assert_true(Secret.final_ready(s) and Secret.keeper_night(s), "canavarlarla final hazır: final gecesi")
	assert_true(LakeLove.level(rules, s.love) >= Secret.DOUGH_LOVE, "göl sevgisi altın hamurun seviyesinde")
	assert_eq(s.request_serial, 19, "istek sırası")
	assert_eq(s.request_day, 4, "bugünün istekleri doldu")
	assert_true(not s.requests.is_empty(), "bekleyen istek var")
	assert_true(int(s.stats["requests"]) > 0 and int(s.stats["released"]) > 0 and int(s.stats["trash"]) > 0,
			"istek, bırakma ve çöp sayaçları")
	assert_true(s.records.has("moon_pike"), "Ay Turnası defterde")
	assert_eq(s.traps.size(), 1, "bir tuzak kurulu")
	if s.traps.size() == 1:
		assert_true((s.traps[0] as Dictionary).has("trash"), "tuzakta çöp alanı")
	var cond := WorldState.conditions(db, s)
	assert_eq(str(cond["phase"]), "morning", "koşullar kaydın saatinden")
	var fresh := SaveData.from_dict(raw)
	assert_eq(SaveData.from_dict(fresh.to_dict()).to_dict(), fresh.to_dict(), "gidiş-dönüşte aynı")


## v0.5'in gerçek kaydı (tests/fixtures/save_v5.json) v6'ya göçer: akvaryumun kutusu boş ve saati başlamadı,
## Tekir kaydın balık sayısından sayar (eski oyuncunun kedisi de yeni balıklarla acıkır), kıyafet yok; balıkçı
## kız ve seçim ekranı ona çıkmaz (balık tutmuş: yeni oyun değil, Story.wants_intro); v5'in her şeyi aynen.
## v0.5'te hiç oynamamış kayıt (film görülmedi, balık yok) yeni oyun gibi seçim ekranını görür.
func test_v5_save_migrates_to_v6() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v5.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v5 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	var old: Dictionary = raw
	assert_eq(int(old["version"]), 5, "örnek v5 kaydı")
	var s := SaveData.from_dict(old)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüme göçtü")
	assert_eq(s.aquarium_box, 0, "akvaryumun kutusu boş")
	assert_eq(s.aquarium_unix, -1, "kutunun saati başlamadı")
	assert_eq(s.cat_fed, 0, "Tekir hiç beslenmedi")
	assert_eq(s.cat_meal_at, s.catches, "Tekir şimdiki balık sayısından sayar")
	assert_true(s.catches > 0, "örnek kayıtta balık var")
	assert_eq(s.outfit, {}, "kıyafet yok")
	assert_eq(s.character, "girl", "eski balıkçı kız")
	assert_true(not Story.wants_intro(s), "seçim ekranı ve film eski oyuncuya çıkmaz (balık tutmuş)")
	assert_eq(s.coins, int(old["coins"]), "para aynen")
	assert_eq(s.records.size(), (old["records"] as Dictionary).size(), "defter aynen")
	assert_eq(s.clock_s, int(old["clock_s"]), "oyun saati aynen")
	assert_eq(s.love, int(old["love"]), "göl sevgisi aynen")
	var flags: Dictionary = old["flags"]
	for key: Variant in flags:
		assert_eq(s.flags.get(key), flags[key], "bayrak aynen: %s" % key)
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "göçten sonra gidiş-dönüşte aynı")
	var fresh := SaveData.from_dict({ "version": 5, "catches": 0, "flags": {} })
	assert_true(Story.wants_intro(fresh) and not fresh.flags.has("chose_character"),
			"v0.5'te hiç oynamamış kayıt: yeni oyun gibi önce seçim ekranı")


## v0.6'nın gerçek kaydı (tests/fixtures/save_v6.json): denge botu (seed 6006) 200 dakika oynadı; final bitti
## (Bekçi göle döndü, bitiş filmi görüldü), 19 tür, rütbe 16; akvaryumun kutusunda para, Tekir 47 kez beslendi
## (beş hediyesi de geldi), balıkçı oğlan, Bekçi'nin şapkası ve lacivert yelek giyili; dolabın Olta sekmesine
## bakılmadı (dört kaplama "yeni"). Botun saniyeleri gerçek saate taşındı. Örnek değiştirilmez.
func test_v6_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v6.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v6 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 6, "örnek v6 kaydı")
	var db := content()
	var rules := db.rules
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüm")
	assert_eq(s.character, "boy", "balıkçı oğlan")
	assert_true(bool(s.flags.get("chose_character", false)), "balıkçı seçildi: seçim ekranı çıkmaz")
	assert_eq(s.keeper, 1, "Bekçi bir kez göle döndü")
	assert_true(bool(s.flags.get(Story.ENDING_FLAG, false)), "bitiş filmi görüldü: açılışta oynamaz")
	assert_true(not Secret.keeper_night(s), "final bitti: her gece sisli değil")
	assert_eq(Records.species_count(s.records), 19, "19 tür defterde")
	assert_eq(Rank.rank(db, s), 16, "rütbe 16")
	# Akvaryum: satılan türlerin hepsi tankta, kutu kaydın saatinde; saat ilerleyince üst sınırda durur.
	assert_eq(Aquarium.fish(db, s).size(), 15, "tankta v0.6'nın 15 satılan türü")
	assert_eq(s.aquarium_box, 2422, "kutudaki birikim")
	assert_eq(s.aquarium_unix, 1762011862, "kutunun saati gerçek saatte")
	var later := s.aquarium_unix + 10 * 3600
	assert_eq(Aquarium.pending(db, s, later), Aquarium.cap_coins(db, s), "on saat sonra kutu üst sınırda")
	# Tekir: beş hediyesi de geldi; kayıtta kaç balık sonra acıkacağı.
	assert_eq(s.cat_fed, 47, "Tekir 47 kez beslendi")
	assert_true(CatRules.gifts(rules, s) >= db.outfits.cat_gift_count(), "Tekir'in bütün hediyeleri geldi")
	assert_true(s.cat_meal_at <= s.catches, "son besleme kaydın balık sayısında ya da önce")
	# Kıyafetler: giyilenler açık; olta varsayılan; görülmemiş dört kaplama "yeni".
	assert_eq(Outfits.equipped(db, s, "hat"), "hat_keeper", "Bekçi'nin şapkası")
	assert_eq(Outfits.equipped(db, s, "vest"), "vest_navy", "lacivert yelek")
	assert_eq(Outfits.equipped(db, s, "rod"), db.outfits.default_of("rod"), "olta varsayılan")
	assert_eq(Outfits.new_count(db, s, "rod"), 4, "dört yeni kamış kaplaması")
	assert_eq(Outfits.new_count(db, s, "hat") + Outfits.new_count(db, s, "vest"), 0, "şapka ve yelek görüldü")
	# v0.6'nın 20 kıyafeti (sonradan eklenen kıyafetler bu örneği bozmasın): hepsi açık, başlangıçtakiler dışında
	# hepsi duyurulmuş.
	var v06 := ["hat_bucket", "hat_straw", "hat_red", "hat_beanie", "hat_cap", "hat_fly", "hat_crown", "hat_keeper",
			"vest_yellow", "vest_red", "vest_green", "vest_blue", "vest_purple", "vest_pink", "vest_navy",
			"rod_plain", "rod_red", "rod_flower", "rod_night", "rod_keeper"]
	for id: String in v06:
		assert_true(Outfits.unlocked(db, s, id), "v0.6'nın kıyafeti açık: %s" % id)
		if not id in ["hat_bucket", "vest_yellow", "rod_plain"]:
			assert_true(s.flags.has(Outfits.FLAG % id), "duyurulmuş: %s" % id)
	assert_eq(s.traps.size(), 3, "üç tuzak kurulu")
	assert_true(DayClock.day(rules, s.clock_s) > int(s.flags["keeper_day"]), "Bekçi'nin gecesinden sonraki bir gün")
	var fresh := SaveData.from_dict(raw)
	assert_eq(SaveData.from_dict(fresh.to_dict()).to_dict(), fresh.to_dict(), "gidiş-dönüşte aynı")


## v7 (testçi düzeltmeleri): günlük yuva 3'ten 5'e; v6 kaydında 3. yuvadaki altın istek (türü "secret") göçle
## SaveData.GOLDEN_SLOT'a taşınır (yerinde kalsa günlük kart gibi görünür, aynı parça için ikinci altın istek doğardı);
## günlükler yerinde, yeni iki yuva ertesi gün dolar. Daha yeni sürümün kaydını eski yapı açmaz (is_newer).
func test_v6_golden_request_moves_to_v7() -> void:
	var db := content()
	var raw := {
		"version": 6, "seed": 1, "catches": 40, "xp": db.rank_xp[4], "clock_s": 0, "request_day": 0,
		"requests": [
			{ "slot": 0, "kind": "zone", "want": { "zone": "reeds" }, "goal": 3, "progress": 1, "day": 0, "serial": 0,
				"reward": { "coins": 40, "xp": 20, "love": 0 } },
			{ "slot": 3, "kind": "secret", "want": { "event": "catch", "fish": "pike" }, "goal": 1, "progress": 0, "day": 0,
				"serial": 5, "reward": { "coins": 200, "xp": 100, "love": 8, "piece": 1 } },
		],
	}
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "v7 üzerinden güncel sürüme göçtü")
	var golden := Requests.golden(db, s)
	assert_eq(int(golden.get("serial", -1)), 5, "altın istek yeni yuvasında")
	assert_eq(int(golden.get("slot", -1)), SaveData.GOLDEN_SLOT, "altın yuva")
	assert_eq(Requests.daily(db, s).size(), 1, "günlük istek yerinde, 3. yuva artık günlük ve boş")
	assert_true(Requests.offer_golden(db, s).is_empty(), "aynı parça için ikinci altın istek yok")
	s.clock_s = DayClock.day_s(db.rules)
	assert_eq(Requests.refill(db, s, db.main_spot).size(), 4, "yeni günde boş dört günlük yuva dolar")
	assert_true(SaveData.is_newer({ "version": SaveData.VERSION + 1 }), "daha yeni kaydı eski yapı açmaz")


## v7'nin gerçek kaydı (tests/fixtures/save_v7.json): denge botu (seed 7007) 71 dakika oynadı; rütbe 8, beş günlük
## istek ve 5. yuvada altın istek (harita parçası 2), dört mektup. Örnek değiştirilmez.
func test_v7_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v7.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v7 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 7, "örnek v7 kaydı")
	var db := content()
	var s := SaveData.from_dict(raw)
	assert_eq(Requests.daily(db, s).size(), 5, "beş günlük istek")
	assert_eq(int(Requests.golden(db, s).get("slot", -1)), SaveData.GOLDEN_SLOT, "altın istek 5. yuvada")
	assert_eq(s.letters, 4, "dört mektup")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v8 (yapı 4): kovadaki balık tutulduğu bölgeyi taşır (değer çarpanı). v7'nin kovası aynen gelir (bölgesiz: çarpan 1);
## bölge yazıysa kalır, boş ya da yazı olmayan bölge düşer.
func test_v7_bucket_moves_to_v8_without_zones() -> void:
	var db := content()
	var raw := { "version": 7, "seed": 1, "catches": 3, "bucket": [
		{ "fish": "pike", "size_cm": 100, "stars": 3 },
		{ "fish": "rudd", "size_cm": 20, "stars": 2, "zone": "deep_water" },
		{ "fish": "perch", "size_cm": 30, "stars": 2, "zone": 5 },
		{ "fish": "perch", "size_cm": 31, "stars": 2, "zone": "" },
	] }
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüme göçtü")
	assert_eq(s.bucket.size(), 4, "kova aynen")
	assert_true(not s.bucket[0].has("zone"), "eski kayıtta bölge yok")
	assert_eq(Economy.entry_value(db, s.bucket[0]), Economy.fish_value(db, "pike", 100), "eski balığın değeri aynen")
	assert_eq(str(s.bucket[1].get("zone", "")), "deep_water", "bölge yazıysa kalır")
	assert_true(not s.bucket[2].has("zone") and not s.bucket[3].has("zone"), "bozuk ya da boş bölge düşer")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v8'in gerçek kaydı (tests/fixtures/save_v8.json): denge botu (seed 8008) 150 dakika oynadı; kovada ileri bölgelerin
## balıkları bölgeleriyle. Örnek değiştirilmez.
func test_v8_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v8.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v8 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 8, "örnek v8 kaydı")
	var db := content()
	var s := SaveData.from_dict(raw)
	var zoned := 0
	for entry in s.bucket:
		if entry.has("zone"):
			zoned += 1
			assert_true(Economy.entry_value(db, entry) >= Economy.fish_value(db, str(entry["fish"]), int(entry["size_cm"])),
					"bölgenin çarpanı değeri düşürmez")
	assert_true(zoned > 0, "kovada bölgeli balık var")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v9 (yapı 5): kovadaki balık bölgenin etkili tekniğiyle tutulduysa "eff" (değeri bölgenin effective_pm katı). v8'in
## kovası aynen gelir (eff yok: çarpan 1); eff yalnızca true ise kalır.
func test_v8_bucket_moves_to_v9_without_effective() -> void:
	var db := content()
	var raw := { "version": 8, "seed": 1, "catches": 3, "bucket": [
		{ "fish": "trout", "size_cm": 40, "stars": 2, "zone": "stream_mouth" },
		{ "fish": "trout", "size_cm": 40, "stars": 2, "zone": "stream_mouth", "eff": true },
		{ "fish": "perch", "size_cm": 30, "stars": 2, "eff": false },
		{ "fish": "perch", "size_cm": 31, "stars": 2, "eff": "evet" },
	] }
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüme göçtü")
	assert_eq(s.bucket.size(), 4, "kova aynen")
	assert_true(not s.bucket[0].has("eff"), "eski kayıtta etkili teknik yok")
	assert_eq(Economy.entry_value(db, s.bucket[0]), Economy.value_in(db, "trout", 40, "stream_mouth"),
			"eski balığın değeri aynen")
	assert_true(bool(s.bucket[1].get("eff", false)), "eff true ise kalır")
	assert_true(Economy.entry_value(db, s.bucket[1]) > Economy.entry_value(db, s.bucket[0]),
			"etkili teknikle tutulan balık daha değerli")
	assert_true(not s.bucket[2].has("eff") and not s.bucket[3].has("eff"), "false ya da bozuk eff düşer")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v9'un gerçek kaydı (tests/fixtures/save_v9.json): denge botu (seed 9009) 198 dakika oynadı; kovada etkili teknikle
## tutulan ve tutulmayan balıklar. Örnek değiştirilmez.
func test_v9_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v9.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v9 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 9, "örnek v9 kaydı")
	var db := content()
	var s := SaveData.from_dict(raw)
	var eff := 0
	for entry in s.bucket:
		if entry.has("eff"):
			eff += 1
			var plain := Economy.value_in(db, str(entry["fish"]), int(entry["size_cm"]), str(entry.get("zone", "")))
			assert_true(Economy.entry_value(db, entry) >= plain, "etkili tekniğin çarpanı değeri düşürmez")
	assert_true(eff > 0 and eff < s.bucket.size(), "kovada etkili teknikle tutulan ve tutulmayan balık var")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v10 (Buz Gölü, docs/gdd.md §10.10): oynanan göl "place" (boş: ana göl) ve buzun ayrı şans garantisi "ice_pity".
## v9'un kaydı ana gölde açılır, buzun garantisi boş başlar; bozuk değerler ayıklanır.
func test_v9_save_moves_to_v10_on_the_main_lake() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v9.json"))
	if typeof(raw) != TYPE_DICTIONARY:
		assert_true(false, "v9 kaydı okunur")
		return
	var before := SaveData.from_dict(raw)
	var s := SaveData.from_dict(raw)
	assert_eq(int(s.to_dict()["version"]), SaveData.VERSION, "güncel sürüme göçtü")
	assert_eq(s.place, "", "eski kayıt ana gölde")
	assert_true(s.ice_pity.is_empty(), "buzun garantisi boş başlar")
	assert_eq(s.pity, before.pity, "ana gölün garantisi aynen")
	var bad := SaveData.from_dict({ "version": 10, "seed": 1, "place": 5, "ice_pity": { "rare": -4, "epic": "x", "fine": 7 } })
	assert_eq(bad.place, "", "yazı olmayan göl boş")
	assert_eq(bad.ice_pity.get("fine", 0), 7, "doğru sayaç kalır")
	assert_true(int(bad.ice_pity.get("rare", 0)) >= 0, "eksi sayaç düşer")
	assert_true(not bad.ice_pity.has("epic"), "sayı olmayan sayaç düşer")
	assert_eq(SaveData.from_dict(bad.to_dict()).to_dict(), bad.to_dict(), "gidiş-dönüşte aynı")


## v10'un gerçek kaydı (tests/fixtures/save_v10.json): denge botu (seed 10010) rütbe 5'e kadar oynadı, Destekçi
## Paketi'ni aldı ve Buz Gölü'ne geçti. Örnek değiştirilmez.
func test_v10_save_reads_back() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_v10.json"))
	assert_eq(typeof(raw), TYPE_DICTIONARY, "v10 kaydı okunur")
	if typeof(raw) != TYPE_DICTIONARY:
		return
	assert_eq(int((raw as Dictionary)["version"]), 10, "örnek v10 kaydı")
	var db := content()
	var s := SaveData.from_dict(raw)
	assert_eq(s.place, IceLake.ID, "Buz Gölü'nde")
	assert_true(IceLake.is_open(db, s), "paket ve rütbe 5: buz açık")
	assert_eq(IceLake.spot_of(db, s, true), IceLake.ID, "açılışta buzda")
	assert_eq(IceLake.spot_of(db, s, false), db.main_spot, "buzu kapalı yapıda ana gölde")
	assert_eq(SaveData.from_dict(s.to_dict()).to_dict(), s.to_dict(), "gidiş-dönüşte aynı")


## v6'nın alanları bozuksa ayıklanır: eksi kutu sıfır, saat en az -1, kedinin sayacı tutulan balıkta kalır,
## kıyafette yalnızca bilinen yuvalar ve yazı kimlikler, bilinmeyen balıkçı kız olur.
func test_v6_bad_values_are_sanitized() -> void:
	var s := SaveData.from_dict({
		"version": 6, "catches": 5, "aquarium_box": -40, "aquarium_unix": -9, "cat_fed": -2, "cat_meal_at": 90,
		"outfit": { "hat": 5, "vest": "", "cape": "hat_straw", "rod": "rod_gold" }, "character": "dragon",
	})
	assert_eq(s.aquarium_box, 0, "eksi kutu sıfırlanır")
	assert_eq(s.aquarium_unix, -1, "kutunun saati en az -1")
	assert_eq(s.cat_fed, 0, "eksi besleme sıfırlanır")
	assert_eq(s.cat_meal_at, 5, "kedinin sayacı balık sayısında kalır")
	assert_eq(s.outfit, { "rod": "rod_gold" }, "kıyafette bilinmeyen yuva, boş ve yazı olmayan kimlik düşer")
	assert_eq(s.character, "girl", "bilinmeyen balıkçı kız olur")
	assert_eq(SaveData.from_dict({ "version": 6, "character": "boy" }).character, "boy", "oğlan okunur")
	assert_eq(SaveData.from_dict({ "version": 6, "outfit": "bozuk" }).outfit, {}, "bozuk kıyafet boş")
	# Kedinin sayacı yoksa balık sayısından sayılır (0 olsaydı eski kayıtta kedi hemen acıkırdı).
	assert_eq(SaveData.from_dict({ "version": 6, "catches": 9 }).cat_meal_at, 9, "eksik kedi sayacı balık sayısı")
	assert_true(not SaveData.create_new(5).flags.has("chose_character"), "yeni oyunda balıkçı seçilmedi")


func test_store_writes_atomically() -> void:
	var path := "user://test_save_store.json"
	var s := SaveData.create_new(77)
	s.coins = 5
	SaveStore.write(s, path)
	var back := SaveStore.read(path)
	assert_true(back != null, "yazılan kayıt okunur")
	if back != null:
		assert_eq(back.coins, 5, "para aynı")
	assert_true(not FileAccess.file_exists(path + ".tmp"), "geçici dosya kalmaz")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	assert_true(SaveStore.read(path) == null, "olmayan kayıt null döner")
