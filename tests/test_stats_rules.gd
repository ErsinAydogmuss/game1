extends BaseTest
## Oyuncu istatistikleri (Kazı'nın v0.16.2 katmanı, Olta'da 1.2.1): ayarlardaki sayaçlar, oyuncu numarasının biçimi,
## kayıt sıfırlanınca taşınanlar, sunucunun ayarı ve başlıkları, ilerleme (kayıttan türer) ve sunucuya giden rapor
## (StatsRules); ayar dosyası, Stats autoload'u ve sunucunun SQL'i.


func test_state_and_counters() -> void:
	var settings := {}
	var st := StatsRules.state(settings)
	assert_true(settings.has(StatsRules.KEY), "ayarlara yazılır")
	assert_true(StatsRules.KEY != "stats", "kaydın oyun sayaçlarıyla (save.stats) karışmaz")
	assert_true(StatsRules.state(settings) == st, "aynı sözlük")
	assert_true(not StatsRules.is_off(st), "varsayılan açık")
	StatsRules.begin_session(st)
	StatsRules.begin_session(st)
	for i in 246:
		StatsRules.add_play(st, 0.25)
	StatsRules.add_play(st, -10.0)
	StatsRules.add_play(st, 3600.0 * 9.0)
	StatsRules.count_ad(st, StatsRules.REWARDED)
	StatsRules.count_ad(st, StatsRules.INTERSTITIAL)
	StatsRules.count_ad(st, StatsRules.INTERSTITIAL)
	StatsRules.count_ad(st, "başka")
	assert_eq(int(st["sessions"]), 2, "açılış")
	assert_eq(float(st["play"]), 61.75, "oyun süresi (eksi eklenmez; arka plandan dönüşün uzun karesi en çok MAX_STEP)")
	assert_eq(int(st[StatsRules.REWARDED]), 1, "ödüllü reklam")
	assert_eq(int(st[StatsRules.INTERSTITIAL]), 2, "geçiş reklamı")
	# Oyuncu satırı görmeden rapor gitmez.
	assert_true(not StatsRules.is_told(st) and not StatsRules.may_send(st), "satır görülmeden gönderilmez")
	StatsRules.set_told(st)
	assert_true(StatsRules.may_send(st), "satırı gördü: gönderilir")
	StatsRules.set_off(st, true)
	assert_true(StatsRules.is_off(st) and not StatsRules.may_send(st), "oyuncu kapattı: gönderilmez")
	# Kapalıyken sayaçlar işlemez (yeniden açınca kapalı geçen süre gitmesin).
	StatsRules.add_play(st, 0.2)
	StatsRules.count_ad(st, StatsRules.REWARDED)
	assert_eq(float(st["play"]), 61.75, "kapalıyken süre sayılmaz")
	assert_eq(int(st[StatsRules.REWARDED]), 1, "kapalıyken reklam sayılmaz")
	# JSON'dan dönen kayıt (sayılar float) da okunur.
	var loaded: Dictionary = JSON.parse_string(JSON.stringify(settings))
	assert_eq(int(StatsRules.state(loaded)["sessions"]), 2, "kayıttan")
	assert_true(StatsRules.is_off(StatsRules.state(loaded)), "kapalılık kayıtta kalır")
	assert_true(StatsRules.is_told(StatsRules.state(loaded)), "görüldü kayıtta kalır")


func test_player_number() -> void:
	var hex := "0123456789ABCDEF0123456789abcdef"
	assert_eq(StatsRules.uuid(hex), "01234567-89ab-cdef-0123-456789abcdef", "8-4-4-4-12, küçük harf")
	assert_eq(StatsRules.short_id(hex), "01234567", "kısa numara")
	assert_eq(StatsRules.short_id("abcdef0123456789abcdef0123456789"), "ABCDEF01", "kısa numara büyük harf")
	for bad in ["", "abc", "0123456789abcdef0123456789abcdeg", "0123456789abcdef0123456789abcdef00"]:
		assert_eq(StatsRules.uuid(bad), "", "bozuk numara: '%s'" % bad)
	var real := SaveData.generate_player_id()
	assert_eq(StatsRules.uuid(real).length(), 36, "kayıttaki rastgele numara uyar")


## Kayıt sıfırlanınca (GameState.reset_save) oyuncunun seçimi, sayaçlar ve numarası yeni kayda geçer.
func test_carry_on_reset() -> void:
	var old := SaveData.create_new(1000)
	old.player_id = "0123456789abcdef0123456789abcdef"
	var st := StatsRules.state(old.settings)
	StatsRules.begin_session(st)
	StatsRules.count_ad(st, StatsRules.REWARDED)
	StatsRules.set_told(st)
	StatsRules.set_off(st, true)
	var fresh := SaveData.create_new(2000)
	fresh.player_id = SaveData.generate_player_id()
	StatsRules.carry(old, fresh)
	assert_eq(fresh.player_id, old.player_id, "oyuncu numarası aynı kalır")
	var moved := StatsRules.state(fresh.settings)
	assert_true(StatsRules.is_off(moved), "kapattıysa kapalı kalır")
	assert_true(StatsRules.is_told(moved), "satırı gördüğü kalır (kart yeniden açılmaz)")
	assert_eq(int(moved["sessions"]), 1, "sayaçlar taşınır")
	assert_eq(int(moved[StatsRules.REWARDED]), 1, "reklam sayacı taşınır")
	StatsRules.begin_session(moved)
	assert_eq(int(StatsRules.state(old.settings)["sessions"]), 1, "kopya: eski kayıt değişmez")
	# Bozuk numaralı eski kayıt yeni kaydın numarasını bozmaz.
	var broken := SaveData.create_new(1000)
	broken.player_id = ""
	var other := SaveData.create_new(2000)
	other.player_id = "abcdef0123456789abcdef0123456789"
	StatsRules.carry(broken, other)
	assert_eq(other.player_id, "abcdef0123456789abcdef0123456789", "boş numara taşınmaz")


func test_config_and_headers() -> void:
	assert_true(not StatsRules.config_ok({}), "boş: kapalı")
	assert_true(not StatsRules.config_ok({ "url": "http://x.supabase.co", "key": "sb_publishable_abcdefghijklmnop" }),
			"https değil")
	assert_true(not StatsRules.config_ok({ "url": "https://x.supabase.co/", "key": "sb_publishable_abcdefghijklmnop" }),
			"sonda eğik çizgi")
	assert_true(not StatsRules.config_ok({ "url": "https://x.supabase.co", "key": "kısa" }), "anahtar kısa")
	var cfg := { "url": "https://abcd.supabase.co", "key": "sb_publishable_abcdefghijklmnop" }
	assert_true(StatsRules.config_ok(cfg), "doğru ayar")
	assert_eq(StatsRules.endpoint(cfg), "https://abcd.supabase.co/rest/v1/rpc/report_olta",
			"Olta'nın işlevi (Kazı'nın report_stats'ı değil)")
	var fresh := StatsRules.headers("sb_publishable_abcdefghijklmnop")
	assert_true(fresh.has("apikey: sb_publishable_abcdefghijklmnop"), "apikey başlığı")
	assert_true(not str(fresh).contains("Authorization"), "yeni anahtar Bearer olarak gitmez")
	var legacy := StatsRules.headers("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.e30.x")
	assert_true(str(legacy).contains("Authorization: Bearer eyJ"), "eski anon anahtarı Bearer olarak da")


## İlerleme kayıttan türer: v10'un gerçek örneği (denge botunun rütbe 5'e kadarki oyunu, paketli ve buzda).
func test_progress_from_save() -> void:
	var db := content()
	var save := SaveData.from_dict(_fixture("save_v10.json"))
	var prog := StatsRules.progress(db, save)
	assert_eq(int(prog["rank"]), Rank.rank(db, save), "rütbe")
	assert_eq(int(prog["coins"]), save.coins, "para")
	assert_eq(int(prog["catches"]), save.catches, "tutulan balık")
	assert_eq(int(prog["species"]), Records.species_count(save.records, db.lake_species(db.main_spot)),
			"ana gölün türleri")
	assert_between(float(prog["species"]), 1.0, float(db.lake_species(db.main_spot).size()), "türler gölün içinde")
	assert_eq(int(prog["ice_species"]), Records.species_count(save.records, db.lake_species(IceLake.ID)),
			"buzun türleri ayrı")
	assert_eq(str(prog["lake"]), IceLake.ID if save.place == IceLake.ID else db.main_spot, "kaldığı göl")
	assert_eq(str(prog["technique"]), save.technique, "elindeki teknik")
	assert_true((prog["techniques"] as Array).has("float"), "şamandıranın kamışı başta var")
	for t: Variant in prog["techniques"]:
		assert_true(str(t) in ContentDB.TECHNIQUES, "bilinen teknik: %s" % t)
	for z: Variant in prog["zones"]:
		assert_true(save.flags.has(StatsRules.VISITED + str(z)), "gidilen bölge: %s" % z)
	assert_eq(int(prog["bosses"]), Bosses.caught_count(db, save, db.main_spot), "ana gölün canavarları")
	assert_eq(str(prog["character"]), save.character, "balıkçı")
	# Yeni oyun: her şey başta.
	var empty := StatsRules.progress(db, SaveData.create_new(0))
	assert_eq(int(empty["species"]), 0, "yeni oyunda tür yok")
	assert_eq(int(empty["ice_species"]), 0, "yeni oyunda buz türü yok (boş liste bütün türleri saymaz)")
	assert_eq(int(empty["bosses"]), 0, "canavar yok")
	assert_true(not bool(empty["keeper"]) and not bool(empty["ending"]) and not bool(empty["dough"]), "sır başta")
	assert_eq(str(empty["lake"]), db.main_spot, "yeni oyun ana gölde")
	assert_eq(StatsRules.progress(null, null), {}, "içeriksiz boş")


## Sonu: Bekçi tutuldu, bitiş görüldü, hamur verildi, Ak Sakal tutuldu.
func test_progress_story() -> void:
	var db := content()
	var save := SaveData.create_new(0)
	save.letters = 6
	save.map_pieces = 4
	save.keeper = 1
	save.flags[Secret.DOUGH_FLAG] = true
	save.flags[Story.ENDING_FLAG] = true
	save.flags[StatsRules.VISITED + "reeds"] = true
	save.flags[StatsRules.VISITED + "dock_cove"] = false
	Bosses.debug_catch_all(db, save)
	var prog := StatsRules.progress(db, save)
	assert_eq(int(prog["letters"]), 6, "mektuplar")
	assert_eq(int(prog["map_pieces"]), 4, "harita parçaları")
	assert_true(bool(prog["keeper"]) and bool(prog["ending"]) and bool(prog["dough"]), "sırrın sonu")
	assert_eq(int(prog["bosses"]), Bosses.IDS.size(), "altı canavar")
	assert_eq(prog["zones"], ["reeds"] as Array[String], "yalnızca gidilen bölgeler")


func test_report() -> void:
	var st := StatsRules.state({})
	StatsRules.begin_session(st)
	st["play"] = 754.9
	StatsRules.count_ad(st, StatsRules.REWARDED)
	var prog := {
		"rank": 4, "coins": 350, "catches": 40, "species": 9, "ice_species": 0, "bosses": 1, "ice_boss": false,
		"letters": 2, "map_pieces": 0, "dough": false, "keeper": false, "ending": false, "love": 2, "requests": 3,
		"released": 5, "lake": "big_lake", "technique": "spin", "techniques": ["float", "spin"] as Array[String],
		"zones": ["dock_cove", "reeds"] as Array[String], "character": "girl",
	}
	# Satın alımlar oyunun iç adlarıyla (StoreRules.owned): sunucunun görünümü "supporter"a bakar.
	var buyer := SaveData.create_new(0)
	StoreRules.grant(buyer, StoreRules.SUPPORTER)
	var body := StatsRules.report(st, "0123456789abcdef0123456789abcdef", {
		"platform": "iOS", "version": "1.2.1", "locale": "tr", "debug": false,
		"purchases": StoreRules.owned(buyer),
	}, prog)
	assert_true(body.has("p"), "işlevin tek argümanı")
	var p: Dictionary = body["p"]
	assert_eq(str(p["id"]), "01234567-89ab-cdef-0123-456789abcdef", "oyuncu numarası")
	assert_eq(int(p["sessions"]), 1, "açılış")
	assert_eq(int(p["play_seconds"]), 754, "saniye (tam sayı)")
	assert_eq(int(p["ads_rewarded"]), 1, "ödüllü")
	assert_eq(int(p["ads_interstitial"]), 0, "geçiş")
	assert_eq(int(p["rank"]), 4, "rütbe")
	assert_eq(int(p["species"]), 9, "türler")
	assert_eq(str(p["lake"]), "big_lake", "göl")
	assert_eq(p["techniques"], ["float", "spin"] as Array[String], "teknikler")
	assert_eq(p["zones"], ["dock_cove", "reeds"] as Array[String], "bölgeler")
	assert_eq(p["purchases"], [StoreRules.SUPPORTER] as Array[String], "satın alımlar")
	# Gönderilen raporda isim ya da başka kişisel alan yok; her alan sunucunun bildiği alan.
	for key: String in p:
		assert_true(key in StatsRules.FIELDS, "beklenen alan: " + key)
	for key: String in StatsRules.FIELDS:
		assert_true(p.has(key), "alan raporda: " + key)
	# Gerçek kayıttan kurulan rapor da aynı alanlarla.
	var real := StatsRules.report(st, SaveData.generate_player_id(), {},
			StatsRules.progress(content(), SaveData.create_new(0)))["p"] as Dictionary
	assert_eq(real.size(), StatsRules.FIELDS.size(), "kayıttan kurulan rapor da tam")
	var text := JSON.stringify(body)
	assert_true(JSON.parse_string(text) != null, "JSON'a yazılır")


func test_config_file_and_scripts() -> void:
	assert_true(FileAccess.file_exists("res://data/stats.json"), "ayar dosyası var")
	var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/stats.json"))
	assert_true(typeof(cfg) == TYPE_DICTIONARY, "ayar dosyası JSON")
	var d: Dictionary = cfg
	var empty := str(d.get("url", "")).is_empty() and str(d.get("key", "")).is_empty()
	assert_true(empty or StatsRules.config_ok(d), "ayar ya boş (kapalı) ya da doğru biçimde")
	# Yalnızca açık anahtar oyuna girer: gizli anahtar (sb_secret_, service_role) asla.
	var key := str(d.get("key", ""))
	assert_true(not key.begins_with("sb_secret_") and not key.contains("service_role"), "gizli anahtar değil")
	var script := load("res://scripts/autoload/stats.gd") as GDScript
	assert_true(script != null and script.can_instantiate(), "Stats derlenir")
	assert_true(FileAccess.file_exists("res://tools/supabase/olta_stats.sql"), "sunucunun SQL'i depoda")
	var sql := FileAccess.get_file_as_string("res://tools/supabase/olta_stats.sql")
	# SQL'in işlevi raporun bütün alanlarını okur (yeni alan eklenince SQL de güncellenmeli).
	for field: String in StatsRules.FIELDS:
		assert_true(sql.contains("'%s'" % field), "SQL alanı okur: " + field)
	assert_true(sql.contains("function public.%s(" % StatsRules.FUNCTION), "SQL'de işlev")
	assert_true(not sql.contains("public.players ") and not sql.contains("report_stats"),
			"Kazı'nın tablosuna ve işlevine dokunmaz")
	# Görünümlerin destekçi sütunu oyunun gönderdiği ürün adına bakar.
	for product: String in StoreRules.PRODUCTS:
		assert_true(sql.contains("'%s' = any (purchases)" % product), "SQL ürünün iç adına bakar: " + product)
	assert_true(not sql.contains("com.juiloot.olta.supporter"), "mağaza kimliğine bakmaz (oyun iç adı gönderir)")


static func _fixture(name: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/" + name))
	return data if typeof(data) == TYPE_DICTIONARY else {}
