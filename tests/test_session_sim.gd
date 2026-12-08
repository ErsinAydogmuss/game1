extends BaseTest
## Denge botu (SessionSim) korkulukları: ekonomi ve ilerleme temposu (docs/gdd.md §10.4).
## Sayılar tools/economy_report.gd ölçümüne pay bırakarak seçildi; fiyat, rütbe puanı, balık
## değeri, oran ya da kural değişince rapor yeniden çalıştırılır, tablo ve bu sınırlar gözden
## geçirilir. Dalga 2: bölgeler rütbeyle açılır, sandal. Dalga 3: teknikler (spin rütbe 2'de; ilk
## kamışı öncelikli alınır, Dede haber verir); sonraki teknikler kendi satırlarını ekler; kerevit
## tuzağı (rütbe 3; ilk tuzak öncelikli). Dalga 4: oyun saati ve hava (botun saati dükkânda, takım
## çantasında ve haritada durur; vakit değişince bölgesini yeniden seçer), yalnızca gece gelen Ay Turnası;
## ucuz balığı göle bırakma, çöp ve göl sevgisinin seviyeleri; Dede'nin istekleri; Gölün Sırrı (mektuplar, altın
## istekler, altın hamur, final hazır).

const SEEDS := [1000, 1077, 1154]
## Korkulukların ölçüldüğü oyun süresi (dk).
const MINUTES := 310.0
## Şansa çok bağlı geç olaylar için bot sonra bu süreye kadar sürer (saatlik para ve av MINUTES'ta ölçülür).
const LATE_MINUTES := 720.0
## [olay, en erken dk, en geç dk]: her seed'de olay bu aralıkta ilk kez olmalı.
const PACING := [
	["sell", 0.0, 5.0],            # ilk satış (kova dolar, Nine'ye gidilir)
	["buy", 0.0, 10.0],            # ilk alışveriş
	["rank_2", 0.0, 5.0],
	["rank_3", 5.0, 15.0],         # nilüferli koy açılır (hedef 8–12)
	["rank_5", 15.0, 35.0],        # kayalık burun (20–30)
	["rank_7", 38.0, 65.0],        # dere ağzı (45–60)
	["rank_9", 60.0, 120.0],       # sandal Nine'de (hedef 80–110; dere ağzında balık çabuk geldiğinden ~70–80)
	["zone:lily_cove", 5.0, 15.0], # bölge açılınca bot hemen gider
	["zone:rocky_point", 15.0, 35.0],
	["species_5", 0.0, 30.0],
	# Dalga 3 dengesi (economy_report -- --hours=16 --seeds=6): sıradaki kova öncelikli ama onun için
	# biriktirilmez (oyuncu sık dolan kovayı büyütür): büyük kova 43–54 dk (Dalga 3'ün ilk ölçümünde
	# 95–101). Cam kamış şamandıranın: bot rütbe 4'ten sonra şamandırayı az kullanır (zamanının ~%2'si),
	# kamışı tekniklerin ilk kamışlarından ve kovadan sonra alır (52–87 dk). Dalga 4'te rütbe 9'a cam
	# kamıştan önce varan bot önce sandala biriktirir (sandal öncelikli): 6 seed'de 54–150 dk. Kepçe 159–172 dk.
	["buy:rod_float_glass", 10.0, 160.0],
	# Naylon misina (120 para, rütbe 1; 9 seed'de 6–20 dk, dip kamışı 22–32). Dipten önce alındığını
	# test_pacing_guard_rails ayrıca denetler (BEFORE).
	["buy:line_mono", 0.0, 25.0],
	["buy:bucket_big", 25.0, 70.0],
	["buy:boat", 70.0, 180.0],     # rütbe 9 + biriktirme (yapı 5: canavarın takımı şamandırayı erken güçlendirir, 79–98)
	["buy:rod_spin_light", 4.0, 10.0], # spin rütbe 2'de: ilk kamışı (150) öncelikli
	["tech:spin", 4.0, 12.0],      # spinle ilk atış
	["buy:rod_carp_1", 15.0, 35.0], # dip rütbe 4'te: ilk kamışı (500) öncelikli
	["tech:bottom", 15.0, 40.0],   # dipte ilk atış
	["buy:rod_fly_1", 45.0, 120.0], # sinek rütbe 7'de: ilk kamışı (1.500) öncelikli (yapı 5: 52–55)
	["tech:fly", 45.0, 125.0],     # dere ağzında sinekle ilk atış
	["buy:trap_1", 8.0, 20.0],     # tuzak rütbe 3'te: ilk tuzak (150) öncelikli (ölçüm 10–17)
	["trap", 28.0, 55.0],          # tuzaktan ilk kerevit: bırakıldıktan 20 dk sonra, sıradaki satışta
	# Efsanevinin ilki Dalga 4'te Ay Turnası: yalnızca gece, nilüferli koyda (nilüferli koy ~10. dakikada
	# açılır, ilk gece 18. dakikada başlar; bot vakit değişince bölgesini yeniden seçer, gece oraya gider:
	# 6 seed'de 26–119 dk). İlk gecelerde gelmesi şansa bağlı: pay geniş. Mersin (sandalla derin ortada) ve
	# Kocabaş (fırtınalı gece, derin ortada dip) daha geç.
	["rarity_legendary", 20.0, 300.0],
	# Tut-bırak ve çöp (Dalga 4; sim.json: rütbe 9'dan sonra satıştan önce 5 paralık balık göle bırakılır;
	# baştan bırakan bot erken alışverişleri geciktiriyordu, büyük kova 103 dk). 6 seed'de ilk bırakış 26–104 dk
	# (koruma altındaki Ay Turnası ya da rütbe 9), ilk çöp 35–53 dk (dip açılınca), göl sevgisi 2'si 26–119 dk,
	# 6'sı (altın hamur) 145–205 dk: final hazır olurken (rütbe 12–14). İsteklerin sevgisi (4. adım) daha erkene çeker.
	["release", 15.0, 150.0],
	["trash", 15.0, 90.0],
	["love_2", 15.0, 150.0],
	["love_6", 90.0, 240.0],      # yapı 4: bölgelerin değeriyle alışveriş öne kayar, 6 seed'de 100–145
	# Dede'nin istekleri (4. adım; economy_report 16 sa × 6 seed): rütbe 2'de (0,6–3,2. dk) dolar, ilki 6,6–17,5. dakikada
	# biter, onuncusu 156–216. dakikada (saatte 4,0–4,5 istek; bot istekleri kovalamaz, günde bir dünden kalanı değiştirir).
	# İsteklerin sevgisi göl sevgisi 6'yı az öne çeker (137–227. dk; önce 145–226). Gölün Sırrı'yla (5. adım) bot
	# altın istekleri kovalar (akşam nilüferli koy, gece derin orta), seyri değişir: onuncu günlük istek 97–248. dakikada
	# (ortalama aynı, ~180 dk; saatte 3,7–4,4 istek). Altın istekler bu sayaca girmez.
	["requests", 0.0, 5.0],
	["request_1", 2.0, 30.0],
	["requests_10", 50.0, 300.0],  # 5 yuvayla (testçi "görev daha fazla gelsin") 70–152 dk; 3 yuvayla 98–220
	# Gölün Sırrı (5. adım; economy_report 16 sa × 6 seed): ilk mektup rütbe 3'te sazlıkta (9,0–12,2. dk), altıncısı
	# sandalla derin ortada (126–135). İlk altın istek üçüncü mektupla gelir, parçası akşam nilüferli koyda turnayla
	# (48,5–51,6: bot vakti gelince kovalar); dördüncü parça gece derin ortada diple yayın (127–151). Altın hamur göl
	# sevgisi 6'da, sıradaki satışta (140–188); final hazır olurken rütbe 13–14 (151–188; hedef bot ~3 sa, insan 5–6 sa).
	["letter_1", 5.0, 20.0],
	["letter_6", 100.0, 180.0],
	["piece_1", 30.0, 80.0],
	["piece_4", 110.0, 200.0],
	["dough", 90.0, 240.0],
	# Bölge canavarları (yapı 5; Bosses): bot sıradaki canavarın takımına biriktirir (shop), takımı tamamlanınca
	# bölgesinde etkili teknikle atar. 10 saat × 3 seed: İskele Reisi 115–128. dakika, Nilüfer Sultanı 146–169, Saz Ağası
	# 174–198, Kaya Dişi 182–207, Dere Hayaleti 263–281, Derin Bey (altın makara) 295–313.
	["boss:pier_king", 70.0, 200.0],
	["boss:lily_queen", 100.0, 240.0],
	["boss:reed_baron", 120.0, 280.0],
	["boss:rock_jaw", 120.0, 280.0],
	["boss:stream_ghost", 180.0, 300.0],
]
## Geç olaylar (LATE_MINUTES'a kadar). Ay Turnası yalnızca gece nilüferli koyda (gecede %0,4–2,5): bot her gece
## oraya gider ama gelmesi şansa bağlı. Dalga 5'te akvaryumun parası alışverişleri öne alınca seed 1000'de 185.
## dakikadan 343. dakikaya kaydı (bot o güne kadar nilüferli koyda 116 gece atışı yaptı; öteki seed'ler 27–154 dk).
const LATE := [
	# Yapı 5: final altı canavarı da ister: Derin Bey'le final hazır olur (önce 151–188. dakika, 10 saat × 3 seed'de
	# 295–313), Bekçi bir gece içinde (297–331; önce 213–260). Derin Bey de Bekçi gibi en iyi dip takımını ister (altın
	# makara rütbe 14, 10.000 para; altın örgü 9.000).
	["boss:deep_lord", 200.0, 420.0],
	["final_ready", 200.0, 420.0],
	["keeper", 200.0, 450.0],
	# Kepçe: bot canavarların ve Bekçi'nin takımına biriktirirken öteki alışverişler bekler; 3 seed'de 280–308
	# (önce 105–123).
	["buy:net", 90.0, 400.0],
	# Gece nilüferli koyda Efsanevi: tamamen şansa bağlı. Bot gece o koya nadiren gider (16 saatin %1–6'sı orada);
	# Tekir'in hediyeleri bitince seed 1000'de 206 → 402 dk, istek yuvaları 5 olunca 649 ve 1077'de 428 dk (ötekiler
	# 27–230; bot nilüferli koyda önceden daha çok vakit geçirse de zar).
	["fish:moon_pike", 20.0, 720.0],
]
## Önce olması gereken olaylar: test_economy'nin öneri korkuluğu (dip kamışı 4 yıldız taşır, ona
## naylon misinayla bakılır) dip açıldığında misinanın alınmış olmasına dayanır.
## Mektuplar sırayla okunur; altın istek mektubundan sonra gelir, parçası ondan sonra.
const BEFORE := [["buy:line_mono", "buy:rod_carp_1"], ["letter_1", "letter_2"], ["letter_5", "letter_6"],
		["letter_3", "golden_1"], ["golden_1", "piece_1"], ["letter_6", "piece_4"], ["piece_4", "final_ready"],
		["final_ready", "keeper"]]


func test_same_seed_same_session() -> void:
	var db := content()
	var a := SessionSim.new(db, db.main_spot, 42)
	var b := SessionSim.new(db, db.main_spot, 42)
	a.run(30.0)
	b.run(30.0)
	assert_eq(a.casts, b.casts, "atış sayısı")
	assert_eq(a.catches, b.catches, "av sayısı")
	assert_eq(a.earned, b.earned, "kazanç")
	assert_eq(a.save.coins, b.save.coins, "para")
	assert_eq(a.save.owned, b.save.owned, "alınan takım")
	assert_eq(a.milestones, b.milestones, "olayların dakikaları")
	var c := SessionSim.new(db, db.main_spot, 43)
	c.run(30.0)
	assert_true(c.earned != a.earned or c.casts != a.casts, "başka seed başka oturum")


func test_pacing_guard_rails() -> void:
	var db := content()
	for seed_value: int in SEEDS:
		var sim := SessionSim.new(db, db.main_spot, seed_value)
		sim.run(MINUTES)
		for row: Array in PACING:
			var key: String = row[0]
			assert_true(sim.milestones.has(key), "seed %d: %s %d dk içinde hiç olmadı" % [seed_value, key, int(MINUTES)])
			if sim.milestones.has(key):
				assert_between(float(sim.milestones[key]), row[1], row[2], "seed %d: %s (dk)" % [seed_value, key])
		var hours := sim.elapsed / 3600.0
		# Yapı 4: ileri bölgenin balığı değerli ve iri (spots.json value_pm, size_floor): 310. dakikada saatte
		# 10.800–11.600 (önce 5.800).
		assert_between(sim.earned / hours, 7000.0, 14000.0, "seed %d: saatte para" % seed_value)
		assert_between(sim.catches / hours, 120.0, 280.0, "seed %d: saatte av" % seed_value)
		sim.run(LATE_MINUTES)
		for row: Array in LATE:
			var key: String = row[0]
			assert_true(sim.milestones.has(key), "seed %d: %s %d dk içinde hiç olmadı" % [seed_value, key, int(LATE_MINUTES)])
			if sim.milestones.has(key):
				assert_between(float(sim.milestones[key]), row[1], row[2], "seed %d: %s (dk)" % [seed_value, key])
		# Sıra (geç olaylar da: Bekçi) LATE_MINUTES'tan sonra denetlenir.
		for pair: Array in BEFORE:
			assert_true(float(sim.milestones.get(pair[0], INF)) <= float(sim.milestones.get(pair[1], -INF)),
					"seed %d: %s, %s'den önce" % [seed_value, pair[0], pair[1]])


## Dede'nin istekleri: bot rütbe 2'de istek alır, biten istekler öder (para kazanca girer), günde en çok bir
## istek değiştirilir; yuvalar hiç taşmaz (günlük yuvalar ve tek altın yuva).
func test_bot_does_requests() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, SEEDS[0])
	var top := 0
	var golden := 0
	while sim.minutes() < 120.0:
		sim.cast_once()
		top = maxi(top, Requests.daily(db, sim.save).size())
		golden = maxi(golden, sim.save.requests.size() - Requests.daily(db, sim.save).size())
	var days := DayClock.day(db.rules, sim.save.clock_s) + 1
	assert_true(sim.requests_done >= 5, "120 dk'da biten istek: %d" % sim.requests_done)
	assert_eq(int(sim.save.stats.get("requests", 0)), sim.requests_done + sim.save.map_pieces,
			"sayaç (günlük istekler ve parça veren altın istekler)")
	assert_true(sim.request_coins > 0 and sim.request_coins < sim.earned, "isteklerin parası kazancın içinde (%d / %d)" % [
			sim.request_coins, sim.earned])
	assert_true(sim.rerolls <= days, "günde en çok bir değiştirme (%d değiştirme, %d gün)" % [sim.rerolls, days])
	assert_true(top <= db.requests.slots, "yuvalar taşmaz (%d)" % top)
	assert_true(golden <= 1, "tek altın istek (%d)" % golden)
	assert_true(sim.save.map_pieces >= 1, "120 dk'da altın istekten harita parçası (%d)" % sim.save.map_pieces)


## Bölgeli göl: bot yalnızca açık bölgede avlanır (rütbe, sandal); kıyı bölgelerini dolaşır,
## sandalı alınca zamanının bir kısmını derin ortada geçirir.
func test_bot_fishes_only_in_open_zones() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, SEEDS[0])
	while sim.minutes() < 180.0:
		sim.cast_once()
		if not Zones.unlocked(db, sim.save, db.zone(sim.spot_id, sim.zone_id)):
			assert_true(false, "%.1f dk: kapalı bölgede (%s)" % [sim.minutes(), sim.zone_id])
			return
	assert_true(sim.zone_time.size() >= 5, "bölgeleri dolaştı (%s)" % [sim.zone_time.keys()])
	assert_true(float(sim.zone_time.get("deep_water", 0.0)) > 0.0, "sandalla derin ortada avlandı")


## Sandal öncelikli: rütbesi yetince parası yetene kadar başka takım alınmaz (biriktirir), yetince
## önce sandal.
func test_shop_saves_for_the_boat() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, 7)
	sim.save.xp = db.rank_xp[8]
	var price := int(db.gear_item(Zones.BOAT)["price"])
	sim.save.coins = price - 1
	assert_eq(sim.shop(), [] as Array[String], "sandala biriktirir")
	assert_eq(sim.save.coins, price - 1, "para harcanmaz")
	sim.save.coins = price + 100
	var bought := sim.shop()
	assert_true(not bought.is_empty() and bought[0] == Zones.BOAT, "önce sandal (%s)" % [bought])
	assert_true(Economy.owns(db, sim.save, Zones.BOAT), "sandal alındı")


## Alışveriş: rütbesi yeten en ucuz takım önce; para yetmezse biriktirir; kilitli olanı almaz.
func test_shop_buys_cheapest_unlocked_first() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, 7)
	sim.save.coins = 280
	# Rütbe 1: misina (120) ve makara (150) alınır; iğne (150) için 10 para eksik kalır.
	assert_eq(sim.shop(), ["line_mono", "reel_smooth"] as Array[String], "ucuzdan pahalıya")
	assert_eq(sim.save.coins, 10, "kalan para")
	assert_true(Economy.owns(db, sim.save, "line_mono") and Economy.owns(db, sim.save, "reel_smooth"), "sahip")
	assert_eq(Economy.equipped(db, sim.save, "line"), "line_mono", "alınan kuşanılır")
	# Cam kamış rütbe 2 ister: para olsa da rütbe 1'de alınmaz.
	sim.save.coins = 5000
	var bought := sim.shop()
	assert_true(not ("rod_float_glass" in bought), "rütbesi yetmeyen alınmaz")
	assert_true("hook_medium" in bought, "rütbe 1 takımı alınır")
	assert_true(sim.next_upgrade("rod").get("id", "") == "rod_float_glass", "sıradaki kamış cam")


## Kerevit tuzağı: bot ilk tuzağı alır, sazlığın sığ suyuna bırakır; satışlardan sonra kerevit
## girmiş tuzağı toplar (kovaya ve deftere), sonraki tuzakları da bırakır.
func test_bot_sets_and_empties_traps() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, SEEDS[0])
	sim.run(120.0)
	assert_true(sim.milestones.has("trap_set") and TrapSim.owned(db, sim.save) >= 1, "tuzak alınır ve bırakılır")
	assert_eq(sim.save.traps.size(), TrapSim.owned(db, sim.save), "sahip olunan bütün tuzaklar kurulu")
	var lake := db.lake(sim.spot_id)
	for t in sim.save.traps:
		var p := TrapSim.position(t)
		assert_true(TrapSim.zone_allows(db, sim.spot_id, str(t["zone"])), "tuzak bölgesinde (%s)" % t["zone"])
		assert_true(lake.is_water(p) and lake.depth_at(p) <= db.rules.trap_depth, "sığ suda (%.2f m)" % lake.depth_at(p))
	assert_true(sim.trapped >= 3, "kerevit toplanır (%d)" % sim.trapped)
	assert_true(sim.save.records.has("crayfish"), "kerevit defterde")
	assert_eq(int(sim.save.stats.get("trapped", 0)), sim.trapped, "sayaç")


## Kova doluyken atılmaz (oyunda eylem düğmesi SAT olur): bot atıştan önce satar; satıştan sonra
## tuzaktan gelen kerevitler kovayı doldursa da. Kova dolu diye göle bırakılan balık olmaz (yalnızca
## koruma altındaki tür bırakılır).
func test_full_bucket_is_sold_before_casting() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, SEEDS[0])
	while sim.minutes() < 200.0:
		sim.cast_once()
	# Bırakılanlar ucuz balık (rütbe 9'dan sonra satıştan önce) ve koruma altındakiler; kova dolu diye hiç.
	assert_eq(sim.full_released, 0, "kova dolu diye balık bırakılmadı")
	while not Bucket.is_full(db, sim.save):
		sim.save.bucket.append({ "fish": "rudd", "size_cm": 20, "stars": 1 })
	var sold := sim.sells
	sim.cast_once()
	assert_true(sim.sells > sold, "dolu kovayla atıştan önce satılır")


## Tut-bırak (Dalga 4): rütbe 9'dan önce her şey satılır (takım için); sonra satıştan önce ucuz balık göle
## bırakılır (göl sevgisi, para yok, defterde bırakılan), değerli balık satılır.
func test_cheap_fish_are_released_after_rank_9() -> void:
	var db := content()
	var cheap := Economy.fish_value(db, "rudd", 15)
	var dear := Economy.fish_value(db, "pike", 80)
	assert_true(cheap <= int(SessionSim.load_timing().get("release_value_max", 0)), "15 cm kızılkanat ucuz (%d)" % cheap)
	for late: bool in [false, true]:
		var sim := SessionSim.new(db, db.main_spot, SEEDS[0])
		sim.save.xp = db.rank_xp[8] if late else db.rank_xp[3]
		for entry: Array in [["rudd", 15], ["pike", 80]]:
			Records.add(sim.save.records, str(entry[0]), int(entry[1]), 1, 0)
			sim.save.bucket.append({ "fish": str(entry[0]), "size_cm": int(entry[1]), "stars": 1 })
		var love := sim.save.love
		sim.call("_sell_and_shop")
		if late:
			assert_eq(sim.released, 1, "rütbe 9: ucuz balık bırakılır")
			assert_eq(sim.earned, dear, "rütbe 9: yalnızca değerli balık satılır")
			assert_eq(sim.save.love, love + 1, "rütbe 9: göl sevgisi +1")
			assert_eq(int((sim.save.records["rudd"] as Dictionary)["released"]), 1, "defterde bırakılan")
		else:
			assert_eq(sim.released, 0, "rütbe 4: hepsi satılır")
			assert_eq(sim.earned, cheap + dear, "rütbe 4: ikisi de satılır")


## Satılamayan (değeri 0) balık yalnızca koruma altındaki tür olabilir; o da kovaya girmez. Yoksa
## kova satışla boşalmazdı: dolu kovada atılmadığı için oyuncu takılıp kalırdı.
func test_every_kept_fish_can_be_sold() -> void:
	var db := content()
	for def in db.fish:
		var id := str(def["id"])
		if not Bucket.release_only(db, id):
			assert_true(Economy.fish_value(db, id, 1) > 0, "%s kovaya girer ama satılmaz" % id)


## Yeni tekniğin ilk kamışı öncelikli: rütbesi yetince parası yetene kadar biriktirir, yetince önce
## o; yapay yemler ancak spin kamışı alınınca alışverişe girer. Kamış alınınca bot spini dener.
func test_shop_buys_the_new_technique_first() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, 7)
	sim.save.xp = db.rank_xp[1]
	var price := int(db.gear_item("rod_spin_light")["price"])
	sim.save.coins = price - 1
	assert_eq(sim.shop(), [] as Array[String], "spin kamışına biriktirir")
	assert_true(not ("lure" in sim.call("_buy_categories")), "kamış yokken yapay yem alınmaz")
	sim.save.coins = price + 120
	var bought := sim.shop()
	assert_true(not bought.is_empty() and bought[0] == "rod_spin_light", "önce spin kamışı (%s)" % [bought])
	assert_true(Economy.technique_ready(db, sim.save, "spin"), "spin hazır")
	assert_true("lure" in sim.call("_buy_categories"), "kamış alınınca yapay yem de alışverişte")
	sim.call("_choose_technique")
	assert_eq(sim.technique, "spin", "yeni tekniği dener (merak)")
	sim.cast_once()
	assert_true(sim.milestones.has("tech:spin"), "spinle ilk atış sayılır")


## Akvaryum (Dalga 5): bot dükkâna her uğrayışta bağış kutusunu toplar (oyundaki gibi); para kazancın içinde,
## sayaç kayıtla aynı, bir uğrayışta toplanan para üst sınırı aşmaz (uzun aradan sonra tam üst sınır);
## satılmayan türler tanka girmez.
func test_bot_collects_the_aquarium() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, SEEDS[0])
	var sells := 0
	var got := 0
	var over := PackedStringArray()
	while sim.minutes() < 90.0:
		sim.cast_once()
		if sim.sells != sells:
			var gain := sim.aquarium_coins - got
			# Tank yalnızca büyür: satıştan sonraki üst sınır satıştakinden küçük değil.
			if gain > Aquarium.cap_coins(db, sim.save):
				over.append("%d > %d" % [gain, Aquarium.cap_coins(db, sim.save)])
			sells = sim.sells
			got = sim.aquarium_coins
	assert_true(sim.aquarium_coins > 0 and sim.aquarium_coins < sim.earned,
			"kutunun parası kazancın içinde (%d / %d)" % [sim.aquarium_coins, sim.earned])
	assert_eq(int(sim.save.stats.get("aquarium_coins", 0)), sim.aquarium_coins, "sayaç kayıtla aynı")
	assert_true(sim.milestones.has("aquarium"), "ilk bağış dönüm noktası")
	assert_true(sells > 3 and over.is_empty(), "bir uğrayışta en çok üst sınır (%d satış; %s)" % [sells, ", ".join(over)])
	var now := int(sim.elapsed)
	var cap := Aquarium.cap_coins(db, sim.save)
	assert_eq(Aquarium.collect(db, sim.save, now + 86400), cap, "bir gün uzak kalınca kutuda tam üst sınır (%d)" % cap)
	for f in Aquarium.fish(db, sim.save):
		assert_true(int(f["value"]) > 0, "tanktaki %s satılan bir tür" % f["fish"])
	# Oyun sonunda saatte ~400 para (docs/gdd.md §10.6; 16 sa × 6 seed: 398–426). Bot türleri çabuk toplar: 90
	# dakikada tankın çoğu dolu, bağış saatte ~360 (balıktan saatte ~5.000'in yanında küçük bir pay).
	var rate := Aquarium.rate_ph(db, sim.save)
	assert_between(float(rate), 150.0, 450.0, "90 dakikada saatlik bağış (%d tür)" % Aquarium.fish(db, sim.save).size())


## Reklam izleyen oyuncu (A3; docs/gdd.md §11): teklif çıkınca hep izleyen bot reklamsıza göre saatte en çok %70 daha
## fazla kazanır (economy_report --ads, 16 sa × 6 seed: %48–69, ortalama %55; satış Kazı gibi günde 8 ve 10 dakikada
## bir, Ersin'in kararı 27 Kasım 2026; önce %17–30; 240 dakikada seed'e göre %10–60), en az %5 (izlemeye değsin);
## saatte en çok 10 ödüllü reklam (8–9); geçiş reklamı gelir; tekne ve rütbeler reklamsızdan belirgin önce gelmez
## (ilerleme rütbeye bağlı; reklamın süresi oyuncunun zamanından gider).
func test_ad_watcher_earns_a_fair_bonus() -> void:
	var db := content()
	for seed_value: int in [SEEDS[0], SEEDS[1]]:
		var plain := SessionSim.new(db, db.main_spot, seed_value)
		plain.run(240.0)
		var watcher := SessionSim.new(db, db.main_spot, seed_value)
		watcher.ads = true
		watcher.run(240.0)
		assert_eq(plain.ad_rewarded + plain.ad_interstitials, 0, "seed %d: reklamsız oyuncu reklam izlemez" % seed_value)
		var gain := (watcher.earned / watcher.elapsed) / maxf(1.0, plain.earned / plain.elapsed) - 1.0
		assert_between(gain, 0.05, 0.70, "seed %d: reklamlı oyuncunun saatlik parası (%+.1f%%)" % [seed_value, 100.0 * gain])
		var hours := watcher.elapsed / 3600.0
		assert_between(watcher.ad_rewarded / hours, 1.0, 10.0, "seed %d: saatte ödüllü reklam" % seed_value)
		assert_true(watcher.ad_interstitials > 0, "seed %d: geçiş reklamı gelir" % seed_value)
		assert_eq(watcher.ad_coins, int(watcher.ad_place_coins.get(AdRules.SELL, 0))
				+ int(watcher.ad_place_coins.get(AdRules.REQUEST, 0)) + int(watcher.ad_place_coins.get(AdRules.AQUARIUM, 0)),
				"seed %d: reklamın parası yerlerin toplamı" % seed_value)
		for key: String in ["rank_5", "rank_9", "buy:boat"]:
			if plain.milestones.has(key) and watcher.milestones.has(key):
				assert_true(float(watcher.milestones[key]) >= 0.8 * float(plain.milestones[key]),
						"seed %d: %s reklamla çok erken değil (%.0f / %.0f dk)" % [seed_value, key,
						float(watcher.milestones[key]), float(plain.milestones[key])])


## Tekir (Dalga 5): bot dükkâna uğrayınca kedi açsa kovadaki en ucuz balığı verir; sayaçlar kayıtla aynı, kedi hiçbir
## satışta bir öğünden fazla yemez (tokken yemez).
func test_bot_feeds_the_cat() -> void:
	var db := content()
	var sim := SessionSim.new(db, db.main_spot, SEEDS[1])
	var sells := 0
	var most := 0
	var fed := 0
	while sim.minutes() < 120.0:
		sim.cast_once()
		if sim.sells != sells:
			most = maxi(most, sim.cat_meals - fed)
			sells = sim.sells
			fed = sim.cat_meals
	assert_true(sim.cat_meals > 0, "120 dakikada kedi beslendi (%d)" % sim.cat_meals)
	assert_eq(sim.save.cat_fed, sim.cat_meals, "kayıttaki besleme sayısı")
	assert_eq(int(sim.save.stats.get("cat_fed", 0)), sim.cat_meals, "sayaç")
	assert_true(most <= 1, "bir satışta en çok bir öğün")
	assert_true(sim.milestones.has("cat"), "ilk besleme dönüm noktası")
	# Kedi her cat_meal_every balıkta bir acıkır (tokken yemez): öğün sayısı balık sayısının o kadarda biri kadar.
	var meals_max := floori(float(sim.save.catches) / db.rules.cat_meal_every)
	assert_true(sim.cat_meals <= meals_max, "kedi tokken yemez (%d öğün, %d balık)" % [sim.cat_meals, sim.save.catches])


## Buz Gölü (B5; docs/gdd.md §10.10): rütbe 5'te Destekçi Paketi'yle buza geçen bot (SessionSim madde 16) oyundaki gibi
## oynar (buz tekniği, kızakla satış, buz takımı) ve aynı seed'in ana gölde kalan koşusundan az kazanır: geçişten sonraki
## 60 ve 240 dakikada parası ve rütbe puanı ana gölünkinden az (oyun parası gerçek parayla satılmasın). Buzda Dede'nin
## istekleri ilerlemez, göl sevgisi değişmez, şans garantisi buzun sayacıyla.
func test_ice_lake_bot_earns_less() -> void:
	var db := content()
	for seed_value: int in [SEEDS[0], SEEDS[2]]:
		var ice := SessionSim.new(db, db.main_spot, seed_value)
		ice.ice_from_rank = IceLake.rank_of(db)
		while not ice.on_ice and ice.minutes() < 120.0:
			ice.cast_once()
		assert_true(ice.on_ice, "seed %d: rütbe %d'te buza geçti" % [seed_value, IceLake.rank_of(db)])
		assert_true(StoreRules.is_supporter(ice.save), "seed %d: paket alındı" % seed_value)
		assert_eq(ice.save.place, IceLake.ID, "seed %d: kayıtta Buz Gölü" % seed_value)
		var at := ice.ice_at
		var main := SessionSim.new(db, db.main_spot, seed_value)
		main.run(at)
		assert_eq(main.minutes(), at, "seed %d: ana gölde kalan koşu geçişin dakikasında durur" % seed_value)
		var coins0 := main.earned
		var xp0 := main.save.xp
		var love := ice.save.love
		var requests := ice.requests_done
		var main_pity := ice.save.pity.duplicate(true)
		for window: float in [60.0, 240.0]:
			main.run(at + window)
			ice.run(at + window)
			var ice_coins := ice.earned - coins0
			var main_coins := main.earned - coins0
			assert_true(ice_coins < main_coins, "seed %d, %d dk: buzda %d para, ana gölde %d" % [seed_value, int(window),
					ice_coins, main_coins])
			assert_true(ice.save.xp - xp0 < main.save.xp - xp0, "seed %d, %d dk: buzda %d puan, ana gölde %d" % [
					seed_value, int(window), ice.save.xp - xp0, main.save.xp - xp0])
		assert_eq(ice.technique, ContentDB.ICE, "seed %d: buz tekniği" % seed_value)
		assert_eq(ice.zone_id, "ice", "seed %d: buzun bölgesinde" % seed_value)
		for id: String in ["ripus", "arctic_char", "burbot"]:
			assert_true(ice.save.records.has(id), "seed %d: %s tutuldu" % [seed_value, id])
		assert_true(ice.milestones.has("buy:jig_balance"), "seed %d: buz takımı alındı" % seed_value)
		assert_true(not ice.milestones.keys().any(func(k: String) -> bool:
				return k.begins_with("buy:rod_") and not k.begins_with("buy:rod_ice") and float(ice.milestones[k]) > at),
				"seed %d: buzda ana gölün kamışı alınmaz" % seed_value)
		assert_eq(ice.requests_done, requests, "seed %d: buzda istekler ilerlemez" % seed_value)
		assert_eq(ice.save.love, love, "seed %d: buzda göl sevgisi değişmez" % seed_value)
		assert_eq(ice.save.pity, main_pity, "seed %d: ana gölün şans garantisi buzda ilerlemez" % seed_value)
		assert_true(not ice.save.ice_pity.is_empty(), "seed %d: buzun şans garantisi kendi sayacında" % seed_value)
