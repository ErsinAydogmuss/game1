class_name SaveData
extends RefCounted
## Oyuncunun kalıcı durumu. Tek bir serileştirilebilir nesne: ileride bulut kaydına doğrudan
## taşınabilir. Alan eklerken VERSION'ı artır, migrate()'e adım ekle ve test_save_data.gd'ye
## göç testi yaz.

const VERSION := 10
## Kayıtta en çok bu kadar tuzak ve tuzak başına içerik tutulur (bozuk kayıt büyümesin).
const MAX_TRAPS := 8
const MAX_TRAP_ITEMS := 8
## Dede'nin istekleri (v5): günlük yuvalar ve hikâyenin altın yuvası. v7: günlük yuva 3'ten 5'e (testçi "görevler
## daha fazla gelsin"), altın istek 3. yuvadan GOLDEN_SLOT'a taşındı (migrate). requests.json slots değişirse altın
## yuvanın anlamı da değişir: yeni sürüm ve göç gerekir (RequestRules.validate GOLDEN_SLOT'u denetler).
const MAX_REQUESTS := 6
const GOLDEN_SLOT := 5
## Gölün Sırrı (v5): her bölgeden bir mektup, dört harita parçası.
const MAX_LETTERS := 6
const MAX_MAP_PIECES := 4
## Seçilebilen balıkçılar (v6): kız (KayKit Rogue) ve oğlan (KayKit Knight). İlki varsayılan.
const CHARACTERS: Array[String] = ["girl", "boy"]
## Kıyafetin yuvaları (v6): şapka, yelek, oltanın kaplaması.
const OUTFIT_SLOTS: Array[String] = ["hat", "vest", "rod"]
## Rütbe eğrileri (progression.json "xp"): kaydın sürümüyle değişen eğri, göçte rütbe puanı yeni
## eğriye taşınır (rütbe düşmesin). Bunlar o sürümün eğrisidir, değiştirilmez; eğri yeniden
## değişirse yeni sürüm ve yeni sabit eklenir (test_save_data denetler).
const XP_CURVE_V2: Array[int] = [0, 40, 110, 220, 380, 600, 900, 1300, 1800, 2400, 3100, 3900, 4800,
		5800, 6900, 8100, 9400, 10800, 12300, 13900]
const XP_CURVE_V3: Array[int] = [0, 60, 300, 600, 950, 1400, 2050, 2900, 4000, 5000, 6200, 7600, 9200,
		11000, 13000, 15200, 17600, 20200, 23000, 26000]

var player_id: String = ""
var created_unix: int = 0
var last_seen_unix: int = 0
var coins: int = 0
## Gölgelerin seed'i (1..2^31-1). Her oturum seed + oturum sayacıyla yeni gölgeler doğurur.
var seed: int = 0
## Kaçıncı açılış (her açılışta bir artar).
var session: int = 0
## Balık Defteri: balık id -> { count, best_cm, best_stars, first_unix, released }.
var records: Dictionary = {}
## Toplam atış ve yakalanan balık sayısı.
var casts: int = 0
var catches: int = 0
## Dede'nin ipucu adımı (0 = ilk açılış; ilk av senaryolu).
var hint_step: int = 0
## Bir kez gösterilen bildirimler ve benzeri bayraklar.
var flags: Dictionary = {}
## sfx, music, vibration (bool), locale ("tr"/"en"). Eski kayıttaki "easy" (kaldırılan Kolay çekme) okunmaz.
var settings: Dictionary = {}
## Seçilen balıkçı (v6): CHARACTERS'tan biri. Yeni oyunda açılış filminden önce seçilir (bayrak
## chose_character), sonra dolaptan değişir.
var character: String = "girl"
## Kovadaki balıklar (satılmayı bekleyen): [{ fish, size_cm, stars }].
var bucket: Array[Dictionary] = []
## Satın alınan takım kimlikleri (gear.json). Fiyatı 0 olan başlangıç takımı hep sahiplidir.
## Takım kimlikle tutulur, kademe numarasıyla değil: araya yeni kademe eklenince kayıt bozulmaz.
var owned: PackedStringArray = []
## Teknik -> kuşanılan takım { yuva: kimlik } (eksik yuvada başlangıç takımı); her teknikte ortak
## yuvalar (makara, misina) "shared" altında (v4).
var loadouts: Dictionary = {}
## Elindeki teknik (float, spin, bottom, fly; v4).
var technique: String = "float"
## Göldeki kerevit tuzakları (v4): [{ id, zone, x, z, placed_unix, last_unix, progress_s,
## items: [{ fish, size_cm, stars }] }]. İçerik tuzak kurulunca belli olur (gelir kuralı 4); dolma
## gerçek saatle, üst sınırlı (TrapSim).
var traps: Array[Dictionary] = []
## Kurulan tuzakların sayacı (tuzağın kimliği ve içeriğinin zarı).
var trap_serial: int = 0
## Tükenen yemler: yem kimliği -> kalan sayı (solucan sınırsız, burada tutulmaz).
var baits: Dictionary = {}
## Rütbe puanı ve göl sevgisi (bırakılan balık, toplanan çöp, istekler; hiç azalmaz).
var xp: int = 0
var love: int = 0
## Şans garantisi sayaçları: nadirlik kimliği -> o nadirlik ve üstü gelmeden geçen av sayısı.
var pity: Dictionary = {}
## Sayaçlar (istekler ve denge için): earned, spent, sold, released...
var stats: Dictionary = {}
## Oyun saati (v5, docs/gdd.md §10.5): oynanan saniye; vakit ve gün bundan türer (DayClock). Oyuncu
## yokken durur.
var clock_s: int = 0
## Son çay içildiğinde tutulan balık sayısı (iki çay arasında en az bir balık; -1 = hiç içilmedi).
var tea_at: int = -1
## Dede'nin istekleri (v5): [{ slot, kind, want: { tür, teknik, bölge, vakit ... }, goal, progress,
## day, serial, reward: { coins, xp, love, piece } }]. İstek oluşunca belli (gelir kuralı 4);
## süresi dolmaz.
var requests: Array[Dictionary] = []
## Kurulan isteklerin sayacı (isteğin zarı), yuvaların en son dolduğu ve ücretsiz değiştirmenin en son
## kullanıldığı oyun günü (-1 = hiç).
var request_serial: int = 0
var request_day: int = -1
var reroll_day: int = -1
## Gölün Sırrı (v5): okunan mektup sayısı, sıradaki şişenin sayıldığı balık sayısı (son mektuptan beri
## tutulan balıklar), toplanan harita parçası, Gölün Bekçisi'nin kaç kez tutulup bırakıldığı.
var letters: int = 0
var letter_at: int = 0
var map_pieces: int = 0
var keeper: int = 0
## Akvaryum (v6, docs/gdd.md §10.6): ziyaretçi kutusundaki para 1/3600'lük birimle (saatlik kazanç ×
## geçen gerçek saniye: kesir kaybolmaz) ve kutunun son güncellendiği gerçek saat (-1 = başlamadı).
## Kutu gerçek saatle dolar, üst sınırda durur (gelir kuralı 7; Aquarium).
var aquarium_box: int = 0
var aquarium_unix: int = -1
## Tekir (v6): kaç kez beslendi ve son beslendiğinde (ya da geldiğinde) tutulan balık sayısı; acıkması
## balık sayısından türer (gerçek saatten değil: oyuncu yokken aç kalmaz).
var cat_fed: int = 0
var cat_meal_at: int = 0
## Kıyafetler (v6): yuva (OUTFIT_SLOTS) -> kıyafet kimliği; eksik yuva varsayılan. Hangilerinin açık
## olduğu kayıttan türer (rütbe, defter, istekler, Bekçi, Tekir'in hediyeleri): ayrı liste yok.
var outfit: Dictionary = {}
## Buz Gölü (v10; Destekçi Paketi, docs/gdd.md §10.10): kaldığı göl ("" ana göl; IceLake.spot_of açılışta
## girebiliyorsa orada açar) ve Buz Gölü'nün kendi şans garantisi (nadirlik -> sayaç; ana gölün "pity"sine
## karışmaz: paketli göl ana gölün garantisini ilerletmesin).
var place: String = ""
var ice_pity: Dictionary = {}


static func create_new(now_unix: int) -> SaveData:
	var s := SaveData.new()
	s.player_id = generate_player_id()
	s.created_unix = now_unix
	s.last_seen_unix = now_unix
	s.seed = generate_seed()
	return s


static func generate_player_id() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()


## 1 ile 2^31-1 arasında rastgele seed (0 "atanmadı" demek).
static func generate_seed() -> int:
	var bytes := Crypto.new().generate_random_bytes(4)
	var value := (bytes[0] << 24 | bytes[1] << 16 | bytes[2] << 8 | bytes[3]) & 0x7FFFFFFF
	return maxi(1, value)


func to_dict() -> Dictionary:
	return {
		"version": VERSION,
		"player_id": player_id,
		"created_unix": created_unix,
		"last_seen_unix": last_seen_unix,
		"coins": coins,
		"seed": seed,
		"session": session,
		"records": records.duplicate(true),
		"casts": casts,
		"catches": catches,
		"hint_step": hint_step,
		"flags": flags.duplicate(),
		"settings": settings.duplicate(),
		"character": character,
		"bucket": bucket.duplicate(true),
		"owned": Array(owned),
		"loadouts": loadouts.duplicate(true),
		"technique": technique,
		"traps": traps.duplicate(true),
		"trap_serial": trap_serial,
		"baits": baits.duplicate(),
		"xp": xp,
		"love": love,
		"pity": pity.duplicate(),
		"stats": stats.duplicate(),
		"clock_s": clock_s,
		"tea_at": tea_at,
		"requests": requests.duplicate(true),
		"request_serial": request_serial,
		"request_day": request_day,
		"reroll_day": reroll_day,
		"letters": letters,
		"letter_at": letter_at,
		"map_pieces": map_pieces,
		"keeper": keeper,
		"aquarium_box": aquarium_box,
		"aquarium_unix": aquarium_unix,
		"cat_fed": cat_fed,
		"cat_meal_at": cat_meal_at,
		"outfit": outfit.duplicate(),
		"place": place,
		"ice_pity": ice_pity.duplicate(),
	}


## Sözlükten kayıt. Alanların türü bozuksa (elle değiştirilmiş ya da hatalı kayıt) o alan
## varsayılana döner, gerisi korunur: tek bir bozuk değer bütün ilerlemeyi sildirmez.
static func from_dict(raw: Dictionary) -> SaveData:
	var d := migrate(raw)
	var s := SaveData.new()
	s.player_id = _text(d, "player_id", "")
	s.created_unix = _int(d, "created_unix", 0)
	s.last_seen_unix = _int(d, "last_seen_unix", 0)
	s.coins = maxi(0, _int(d, "coins", 0))
	s.seed = maxi(0, _int(d, "seed", 0))
	s.session = maxi(0, _int(d, "session", 0))
	s.records = _records(d.get("records", {}))
	s.casts = maxi(0, _int(d, "casts", 0))
	s.catches = maxi(0, _int(d, "catches", 0))
	s.hint_step = maxi(0, _int(d, "hint_step", 0))
	var raw_flags: Variant = d.get("flags", {})
	if typeof(raw_flags) == TYPE_DICTIONARY:
		s.flags = (raw_flags as Dictionary).duplicate()
	var raw_settings: Variant = d.get("settings", {})
	if typeof(raw_settings) == TYPE_DICTIONARY:
		s.settings = (raw_settings as Dictionary).duplicate()
	var character := _text(d, "character", CHARACTERS[0])
	s.character = character if character in CHARACTERS else CHARACTERS[0]
	s.bucket = _bucket(d.get("bucket", []))
	s.owned = _ids(d.get("owned", []))
	s.loadouts = _loadouts(d.get("loadouts", {}))
	var technique := _text(d, "technique", "float")
	s.technique = technique if not technique.is_empty() else "float"
	s.traps = _traps(d.get("traps", []))
	s.trap_serial = maxi(0, _int(d, "trap_serial", 0))
	# Tuzak kimliğiyle bulunur (dokunma, toplama, kaldırma): sayaç kurulu tuzakların kimliğinin üstünde
	# kalmalı, yoksa yeni tuzak eskisinin kimliğini alır (elle düzenlenmiş ya da bozuk kayıt).
	for trap in s.traps:
		s.trap_serial = maxi(s.trap_serial, int(trap["id"]) + 1)
	s.baits = _counts(d.get("baits", {}))
	s.xp = maxi(0, _int(d, "xp", 0))
	s.love = maxi(0, _int(d, "love", 0))
	s.pity = _counts(d.get("pity", {}))
	s.stats = _counts(d.get("stats", {}))
	s.clock_s = maxi(0, _int(d, "clock_s", 0))
	# Son çay ve sıradaki şişenin sayacı tutulan balık sayısından büyük olamaz (bozuk kayıtta çay ve şişe
	# o kadar balık beklemesin).
	s.tea_at = clampi(_int(d, "tea_at", -1), -1, s.catches)
	s.requests = _requests(d.get("requests", []))
	s.request_serial = maxi(0, _int(d, "request_serial", 0))
	# İstek zarı sırasıyla atılır: sayaç kayıttaki isteklerin sırasının üstünde (tuzaklardaki gibi; aynı
	# zar aynı isteği vermesin).
	for request in s.requests:
		s.request_serial = maxi(s.request_serial, int(request.get("serial", -1)) + 1)
	s.request_day = maxi(-1, _int(d, "request_day", -1))
	s.reroll_day = maxi(-1, _int(d, "reroll_day", -1))
	s.letters = clampi(_int(d, "letters", 0), 0, MAX_LETTERS)
	s.letter_at = clampi(_int(d, "letter_at", s.catches), 0, s.catches)
	s.map_pieces = clampi(_int(d, "map_pieces", 0), 0, MAX_MAP_PIECES)
	s.keeper = maxi(0, _int(d, "keeper", 0))
	s.aquarium_box = maxi(0, _int(d, "aquarium_box", 0))
	s.aquarium_unix = maxi(-1, _int(d, "aquarium_unix", -1))
	s.cat_fed = maxi(0, _int(d, "cat_fed", 0))
	# Kedinin sayacı da tutulan balıktan büyük olamaz (bozuk kayıtta kedi o kadar balık beklemesin).
	s.cat_meal_at = clampi(_int(d, "cat_meal_at", s.catches), 0, s.catches)
	s.outfit = _outfit(d.get("outfit", {}))
	s.place = _text(d, "place", "")
	s.ice_pity = _counts(d.get("ice_pity", {}))
	return s


## Kayıt bu yapının bilmediği daha yeni bir sürümden mi (eski bir yapı yüklendiyse)?
static func is_newer(raw: Dictionary) -> bool:
	return _int(raw, "version", 0) > VERSION


## Eski sürüm kayıtları güncel biçime getirir. Her sürüm için bir adım (v1 ilk sürüm).
static func migrate(raw: Dictionary) -> Dictionary:
	var d := raw.duplicate(true)
	var v := _int(d, "version", 0)
	if v < 1:
		v = 1
	if v < 2:
		# v2 (H2 dükkân): tek "rod" alanı gitti. v1'de yalnızca bambu olta vardı; o da başlangıç
		# takımında (rod_bamboo), yani hep sahipli ve boş kuşanılmışta zaten seçili. Kova, takım,
		# yem, rütbe puanı, göl sevgisi ve sayaçlar boş başlar; bütün balık kayıtları korunur.
		d.erase("rod")
		for key: String in ["bucket", "owned"]:
			if not d.has(key):
				d[key] = []
		for key: String in ["loadouts", "baits", "pity", "stats"]:
			if not d.has(key):
				d[key] = {}
		v = 2
	if v < 3:
		# v3 (Dalga 2, büyük göl): rütbeler bölgeleri açtığı için rütbe eğrisi uzadı. Puan yeni
		# eğriye taşınır: oyuncunun rütbesi ve rütbesindeki ilerlemesi aynı kalır.
		d["xp"] = remap_xp(_int(d, "xp", 0), XP_CURVE_V2, XP_CURVE_V3)
		v = 3
	if v < 4:
		# v4 (Dalga 3, teknikler): makara ve misina her teknikte ortak; şamandıranın setindekiler
		# "shared" setine taşınır (kuşanılan takım aynı kalır). Elindeki teknik şamandıra; tuzak yok.
		var loadouts: Variant = d.get("loadouts", {})
		if typeof(loadouts) == TYPE_DICTIONARY:
			var float_set: Variant = (loadouts as Dictionary).get("float", {})
			if typeof(float_set) == TYPE_DICTIONARY:
				var shared := {}
				for slot: String in ["reel", "line"]:
					if (float_set as Dictionary).has(slot):
						shared[slot] = (float_set as Dictionary)[slot]
						(float_set as Dictionary).erase(slot)
				if not shared.is_empty():
					(loadouts as Dictionary)["shared"] = shared
		d["technique"] = "float"
		d["traps"] = []
		d["trap_serial"] = 0
		v = 4
	if v < 5:
		# v5 (Dalga 4, canlı dünya): oyun saati sabahtan başlar; istek, mektup ve harita parçası yok.
		# İlk şişe şimdiki balık sayısından sayılır (eski oyuncu da onu yeni balıklarla bulur);
		# tuzaklarda çöp yok (sanitize: trash "").
		d["clock_s"] = 0
		d["tea_at"] = -1
		d["requests"] = []
		d["request_serial"] = 0
		d["request_day"] = -1
		d["reroll_day"] = -1
		d["letters"] = 0
		d["letter_at"] = maxi(0, _int(d, "catches", 0))
		d["map_pieces"] = 0
		d["keeper"] = 0
		v = 5
	if v < 6:
		# v6 (Dalga 5, yuva): akvaryumun kutusu boş, saati ilk açılışta başlar; Tekir şimdiki balık sayısından
		# sayar (eski oyuncunun kedisi de birkaç balık sonra acıkır); kıyafet yok. Eski oyuncunun balıkçısı
		# kız (v5'e kadar tek balıkçı "rogue"). Seçim ekranı yalnızca yeni oyunda çıkar (Story.wants_intro: film
		# görülmedi, hiç balık yok): balık tutmuş eski oyuncu dolaptan değiştirir, v0.5'te hiç oynamamış kayıt
		# seçer (bayrak yazılmaz).
		d["aquarium_box"] = 0
		d["aquarium_unix"] = -1
		d["cat_fed"] = 0
		d["cat_meal_at"] = maxi(0, _int(d, "catches", 0))
		d["outfit"] = {}
		d["character"] = CHARACTERS[0]
		v = 6
	if v < 7:
		# v7 (testçi düzeltmeleri): Dede'nin günlük yuvası 3'ten 5'e; altın istek (türü "secret") 3. yuvadan GOLDEN_SLOT'a
		# (yerinde kalsa günlük kart gibi görünür, aynı harita parçası için ikinci altın istek doğardı). Yeni iki günlük
		# yuva sonraki oyun gününde dolar.
		var requests: Variant = d.get("requests", [])
		if typeof(requests) == TYPE_ARRAY:
			for entry: Variant in requests:
				if typeof(entry) == TYPE_DICTIONARY and str((entry as Dictionary).get("kind", "")) == "secret":
					(entry as Dictionary)["slot"] = GOLDEN_SLOT
		v = 7
	if v < 8:
		# v8 (yapı 4; testçi: "balıklar çok az para ediyor"): kovadaki balık tutulduğu bölgeyi taşır ("zone": ileri
		# bölgenin balığı değerli, Economy.entry_value). Eski kayıttaki balıkların bölgesi bilinmez: çarpanı 1 (eski
		# değeri aynen; kova bir satışta boşalır).
		v = 8
	if v < 9:
		# v9 (yapı 5; testçi: "her bölgenin etkili oltası olsun"): kovadaki balık bölgenin etkili tekniğiyle tutulduysa
		# "eff" (değeri bölgenin effective_pm katı: ContentDB.EFFECTIVE_PM 1,2). Eski kayıttaki balıklarda yok: çarpanı 1 (kova bir satışta boşalır).
		v = 9
	if v < 10:
		# v10 (Buz Gölü, Destekçi Paketi): kaldığı göl ve Buz Gölü'nün şans garantisi. Eski kayıt ana gölde açılır,
		# Buz Gölü'nün garantisi sıfırdan (ana gölün "pity"si aynen).
		d["place"] = ""
		d["ice_pity"] = {}
		v = 10
	d["version"] = v
	return d


## Rütbe puanını bir eğriden ötekine taşır: rütbe ve rütbedeki ilerleme oranı korunur; en yüksek
## rütbenin ötesindeki puan son aralığın oranıyla büyür.
static func remap_xp(xp: int, from: Array[int], to: Array[int]) -> int:
	if xp <= 0:
		return xp
	var last := from.size() - 1
	for r in last:
		if xp < from[r + 1]:
			var part := float(xp - from[r]) / float(from[r + 1] - from[r])
			return to[r] + floori(part * float(to[r + 1] - to[r]))
	var scale := float(to[last] - to[last - 1]) / float(from[last] - from[last - 1])
	return to[last] + floori(float(xp - from[last]) * scale)


## Bozuk ya da eksik kayıt satırlarını ayıklar.
static func _records(raw: Variant) -> Dictionary:
	var out := {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for key: Variant in raw:
		var entry: Variant = (raw as Dictionary)[key]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var e: Dictionary = entry
		var count := maxi(0, _int(e, "count", 0))
		if count <= 0:
			continue
		out[str(key)] = {
			"count": count,
			"best_cm": maxi(0, _int(e, "best_cm", 0)),
			"best_stars": clampi(_int(e, "best_stars", 1), 1, 5),
			"first_unix": maxi(0, _int(e, "first_unix", 0)),
			"released": clampi(_int(e, "released", 0), 0, count),
		}
	return out


## Kıyafet: yalnızca bilinen yuvalar ve boş olmayan yazı kimlikler (kimliği bilinmeyen kıyafet oyunda
## varsayılana döner: Outfits).
static func _outfit(raw: Variant) -> Dictionary:
	var out := {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for slot: String in OUTFIT_SLOTS:
		var id: Variant = (raw as Dictionary).get(slot)
		if typeof(id) == TYPE_STRING and not str(id).is_empty():
			out[slot] = str(id)
	return out


## Kova satırları: balık kimliği yazı, boy ve yıldız sayı olmalı; bozuk satır düşer.
static func _bucket(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for entry: Variant in raw:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var e: Dictionary = entry
		var fish := _text(e, "fish", "")
		var size := _int(e, "size_cm", 0)
		if fish.is_empty() or size <= 0:
			continue
		var item := { "fish": fish, "size_cm": size, "stars": clampi(_int(e, "stars", 1), 1, 5) }
		# v8: tutulduğu bölge (değer çarpanı); yoksa yazılmaz.
		var zone := _text(e, "zone", "")
		if not zone.is_empty():
			item["zone"] = zone
		# v9: etkili teknikle tutuldu (yalnızca true yazılır).
		if typeof(e.get("eff")) == TYPE_BOOL and bool(e["eff"]):
			item["eff"] = true
		out.append(item)
	return out


## Tekrarsız kimlik listesi (yazı olmayan ve boş öğeler düşer).
static func _ids(raw: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	if typeof(raw) != TYPE_ARRAY:
		return out
	for item: Variant in raw:
		if typeof(item) == TYPE_STRING and not str(item).is_empty() and not str(item) in out:
			out.append(str(item))
	return out


## Teknik -> { yuva: kimlik }; yazı olmayan değerler düşer.
static func _loadouts(raw: Variant) -> Dictionary:
	var out := {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for technique: Variant in raw:
		var slots: Variant = (raw as Dictionary)[technique]
		if typeof(slots) != TYPE_DICTIONARY:
			continue
		var clean := {}
		for slot: Variant in slots:
			var id: Variant = (slots as Dictionary)[slot]
			if typeof(id) == TYPE_STRING and not str(id).is_empty():
				clean[str(slot)] = str(id)
		out[str(technique)] = clean
	return out


## Tuzaklar: bölgesi yazı, yeri sayı, zamanları sıfır ya da pozitif olmalı; içerik satırları kova
## gibi ayıklanır; bozuk tuzak ve kimliği öncekiyle aynı olan tuzak düşer.
static func _traps(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	var ids := {}
	for entry: Variant in raw:
		if typeof(entry) != TYPE_DICTIONARY or out.size() >= MAX_TRAPS:
			continue
		var e: Dictionary = entry
		var zone := _text(e, "zone", "")
		var x: Variant = e.get("x")
		var z: Variant = e.get("z")
		if zone.is_empty() or not typeof(x) in [TYPE_INT, TYPE_FLOAT] or not typeof(z) in [TYPE_INT, TYPE_FLOAT] \
				or not is_finite(float(x)) or not is_finite(float(z)):
			continue
		var id := maxi(0, _int(e, "id", 0))
		if ids.has(id):
			continue
		ids[id] = true
		var items := _bucket(e.get("items", []))
		if items.size() > MAX_TRAP_ITEMS:
			items.resize(MAX_TRAP_ITEMS)
		out.append({
			"id": id,
			"zone": zone,
			"x": float(x),
			"z": float(z),
			"placed_unix": maxi(0, _int(e, "placed_unix", 0)),
			"last_unix": maxi(0, _int(e, "last_unix", 0)),
			"progress_s": maxi(0, _int(e, "progress_s", 0)),
			"items": items,
			# Tuzağa giren çöp (v5; kurulunca belli, boşsa yok).
			"trash": _text(e, "trash", ""),
		})
	return out


## İstekler: türü (kind) bilinen bir tür olmalı (RequestRules.KINDS; bilinmeyen tür hiç bitmez, altın yuvada
## Gölün Sırrı'nı kilitlerdi); yuva 0..MAX_REQUESTS-1 ve tekrarsız; hedef en az 1, ilerleme 0..hedef; istenenler
## (want) yazı ya da sıfır/pozitif sayı; ödül sıfır/pozitif sayılar.
static func _requests(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	var slots := {}
	for entry: Variant in raw:
		if typeof(entry) != TYPE_DICTIONARY or out.size() >= MAX_REQUESTS:
			continue
		var e: Dictionary = entry
		var kind := _text(e, "kind", "")
		var slot := _int(e, "slot", -1)
		if not kind in RequestRules.KINDS or slot < 0 or slot >= MAX_REQUESTS or slots.has(slot):
			continue
		slots[slot] = true
		var want := {}
		var raw_want: Variant = e.get("want", {})
		if typeof(raw_want) == TYPE_DICTIONARY:
			for key: Variant in raw_want:
				var value: Variant = (raw_want as Dictionary)[key]
				if typeof(value) == TYPE_STRING:
					want[str(key)] = str(value)
				elif typeof(value) in [TYPE_INT, TYPE_FLOAT] and int(value) >= 0:
					want[str(key)] = int(value)
		var goal := maxi(1, _int(e, "goal", 1))
		out.append({
			"slot": slot,
			"kind": kind,
			"want": want,
			"goal": goal,
			"progress": clampi(_int(e, "progress", 0), 0, goal),
			"day": maxi(0, _int(e, "day", 0)),
			"serial": maxi(0, _int(e, "serial", 0)),
			"reward": _counts(e.get("reward", {})),
		})
	# Sıra numarası eşsiz olmalı (ödeme isteği onunla bulur): bozuk kayıtta tekrarlanan numara en büyüğün
	# üstünden yenilenir (zarı oluşurken atıldı: numara yalnızca kimlik).
	var top := -1
	for r in out:
		top = maxi(top, int(r["serial"]))
	var seen := {}
	for r in out:
		if seen.has(int(r["serial"])):
			top += 1
			r["serial"] = top
		seen[int(r["serial"])] = true
	return out


## Kimlik -> sıfır ya da pozitif tamsayı; bozuk değerler düşer.
static func _counts(raw: Variant) -> Dictionary:
	var out := {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for key: Variant in raw:
		var holder := { "v": (raw as Dictionary)[key] }
		var n := _int(holder, "v", -1)
		if n >= 0:
			out[str(key)] = n
	return out


## Tamsayı alan: sayı ya da sayı yazısı değilse varsayılan (int(null) betiği durdurur).
static func _int(d: Dictionary, key: String, fallback: int) -> int:
	var v: Variant = d.get(key, fallback)
	match typeof(v):
		TYPE_INT, TYPE_FLOAT:
			return int(v)
		TYPE_STRING:
			var text: String = v
			return text.to_int() if text.is_valid_int() else fallback
	return fallback


## Yazı alan: yazı değilse varsayılan.
static func _text(d: Dictionary, key: String, fallback: String) -> String:
	var v: Variant = d.get(key, fallback)
	return str(v) if typeof(v) == TYPE_STRING else fallback
