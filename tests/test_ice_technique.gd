extends BaseTest
## Buz tekniği (Buz Gölü, B3; docs/gdd.md §10.10): yalnızca donmuş gölde. Delikler (en çok 3, dördüncüsü en eskisini
## dondurur; sığ suya ve karaya açılmaz), yem balıkçının yanındaki deliğe iner; basılı tutunca çıkar, bırakınca dibin
## üstüne süzülür; yalnızca oynayan yemi fark ederler; deliğin ağzına gelen yem atışı bitirir; dürtmede dokunmak
## erken, ısırmada VUR; çekişme dikey (uzaklık yemin derinliği, balık deliğin altında). Aynı girdilerle aynı sonuç.

const HZ := FishingRules.HZ
const SPOT := "ice_lake"


static func _ice_gear(rod: String = "rod_ice_1", jig: String = "jig_lead") -> GearStats:
	var none: Array[String] = []
	return GearStats.from_items(content(), { "rod": rod, "jig": jig }, none)


## Gölün ortasına yakın derin buzda bir nokta (delik açılabilen).
static func _deep_spot(lake: LakeShape) -> Vector2:
	for p: Vector2 in [Vector2(0.5, 0.5), Vector2(1.5, 0.0), Vector2(-1.0, 1.0), Vector2(0.0, -1.5)]:
		if lake.is_deep(p, 3.0):
			return p
	return Vector2.ZERO


## Buz Gölü'nde bir buz oturumu; balıkçı derin bir deliğin yanında (delik açık).
func _session(seed: int = 11) -> FishingSession:
	var session := FishingSession.new(content(), SPOT, _ice_gear(), seed, false)
	var hole := _deep_spot(session.lake)
	var ice := session.technique as IceTechnique
	ice.holes.drill(hole)
	session.relocate(hole + Vector2(0.0, ice.holes.offset_m))
	session.poll_events()
	return session


func _park_all(session: FishingSession, keep: FishShadow = null) -> void:
	for s in session.sim.shadows:
		if s == keep:
			continue
		s.pos = Vector2(-12.0, -4.0)
		s.mode = FishShadow.Mode.PAUSE
		s.timer = 1_000_000


static func _first(log: Array[Dictionary], type: String) -> Dictionary:
	for e in log:
		if str(e["type"]) == type:
			return e
	return {}


## Yemi deliğe indirir ve bekleme başlayana kadar ilerletir.
func _drop(session: FishingSession) -> bool:
	var ice := session.technique as IceTechnique
	if not session.cast(ice.holes.points[0]):
		return false
	for i in 2 * HZ:
		session.step()
		if session.state == FishingSession.State.WAITING:
			return true
	return false


## Oynatır: bekleme sürerken period adımda bir hold adım basılı tutar (yem çıkar, sonra süzülür); balık gelince
## (dürtme, ısırma) eli durur. until durumuna gelince biter.
func _jig_for(session: FishingSession, steps: int, log: Array[Dictionary], hold: int = 12, period: int = 60,
		until: FishingSession.State = FishingSession.State.IDLE) -> void:
	for i in steps:
		if until != FishingSession.State.IDLE and session.state == until:
			break
		var down := session.state == FishingSession.State.WAITING and (i % period) < hold
		if down and not session.holding:
			session.press()
		elif not down and session.holding:
			session.release()
		session.step()
		log.append_array(session.poll_events())
	if session.holding:
		session.release()


func test_ice_only_on_the_frozen_lake() -> void:
	var db := content()
	assert_eq(db.techniques_in(SPOT), ["ice"] as Array[String], "Buz Gölü'nde yalnızca buz tekniği")
	assert_true(not "ice" in db.techniques_in(db.main_spot), "ana gölde buz tekniği yok")
	for z in db.zones_of(db.main_spot):
		assert_true(not Economy.technique_allowed(db, db.main_spot, str(z["id"]), "ice"), "%s: buz yok" % z["id"])
	assert_true(not Economy.technique_allowed(db, SPOT, "ice", "float"), "buzda şamandıra yok")
	assert_true(Economy.technique_allowed(db, SPOT, "ice", "ice"), "buzda buz tekniği")
	# Buz türleri yalnızca buz tekniğiyle gelir.
	var odds := CatchOdds.species_ppm(db, Zones.place(db, SPOT, "ice"), { "technique": "ice" })
	assert_true(int(odds.get("ripus", 0)) > int(odds.get("burbot", 0)) and odds.has("crystal_fish"), str(odds))
	assert_true(CatchOdds.species_ppm(db, Zones.place(db, SPOT, "ice"), { "technique": "float" }).is_empty(),
			"şamandırayla buzda tür gelmez")


## İlk buz kamışı bedava (Dede'nin hediyesi), ötekiler Nine'de; jig'ler tükenmez; jig yuvası yalnızca buz tekniğinin.
func test_ice_gear() -> void:
	var db := content()
	var rods := db.rods_of("ice")
	assert_eq(rods.size(), 3, "üç buz kamışı")
	assert_eq(int(rods[0]["price"]), 0, "ilki bedava")
	assert_true(int(rods[1]["price"]) > 0 and int(rods[2]["price"]) > int(rods[1]["price"]), "ötekiler artan fiyatla")
	assert_eq(db.gear_in("jig").size(), 3, "üç jig")
	assert_eq(db.slots_for("ice"), ["rod", "reel", "line", "jig"] as Array[String], "buzun yuvaları")
	assert_eq(db.slot_technique("jig"), "ice", "jig buz tekniğinin")
	var s := SaveData.create_new(3)
	assert_true(Economy.technique_ready(db, s, "ice"), "buz kamışı baştan elde (bedava)")
	var gear := Economy.gear_for(db, s, "ice")
	assert_eq(gear.technique, "ice", "takım buz tekniğinin")
	assert_eq(str(gear.items["jig"]), "jig_lead", "başlangıç jig'i")
	assert_true(not IceTechnique.new(db.rules).uses_bait(), "yem harcanmaz")
	var best := GearStats.best(db, "ice")
	assert_eq(str(best.items["rod"]), "rod_ice_3", "en iyi buz kamışı")


func test_holes() -> void:
	var db := content()
	var lake := db.lake(SPOT)
	var holes := IceHoles.new(db.rules.technique("ice"))
	assert_eq(holes.max_holes, 3, "en çok 3 delik")
	var deep := _deep_spot(lake)
	assert_eq(holes.reason(lake, deep), "", "derin buza açılır")
	assert_eq(holes.reason(lake, Vector2(0.0, 11.0)), "land", "karaya açılmaz")
	# Kıyının hemen içi sığ: buz orada kalın.
	var shallow := Vector2.ZERO
	for i in 400:
		var p := deep + Vector2(0.0, 0.05 * i)
		if lake.is_water(p) and lake.shore_distance(p) < 0.3:
			shallow = p
			break
	assert_eq(holes.reason(lake, shallow), "shallow", "kıyı dibi sığ")
	var spots: Array[Vector2] = [deep, deep + Vector2(2.0, 0.0), deep + Vector2(-2.0, 0.0), deep + Vector2(0.0, -2.0)]
	for i in 3:
		assert_eq(holes.drill(spots[i]), Dice.NO_POINT, "%d. delik: donan yok" % (i + 1))
	assert_eq(holes.points.size(), 3, "üç delik")
	assert_eq(holes.drill(spots[3]), spots[0], "dördüncüsü en eskisini dondurur")
	assert_eq(holes.points, [spots[1], spots[2], spots[3]] as Array[Vector2], "en eskisi gitti")
	assert_eq(holes.hit(spots[1] + Vector2(0.5, 0.3)), 0, "deliğin yakınına dokunmak o delik")
	assert_eq(holes.hit(spots[1] + Vector2(3.0, 3.0)), -1, "uzağa dokunmak delik değil")
	assert_eq(holes.drill(spots[2] + Vector2(0.4, 0.0)), Dice.NO_POINT, "deliğin dibine yeni delik açılmaz")
	assert_eq(holes.points.size(), 3, "sayı aynı")
	var stand := IceHoles.stand_for(lake, spots[1], spots[1] + Vector2(0.0, 5.0), holes.offset_m)
	assert_between(stand.distance_to(spots[1]), holes.offset_m - 0.01, holes.offset_m + 0.01, "deliğin yanında durur")
	assert_true(lake.is_walkable(stand), "durduğu yer buz")
	assert_true(holes.near(stand) == 0, "durduğu yerden yemi indirir")
	var ahead := holes.spot_ahead(lake, deep + Vector2(0.0, 6.0), Vector2(0.0, -1.0))
	assert_true(not Dice.is_point(ahead) or holes.reason(lake, ahead).is_empty(), "önündeki yer uygun ya da yok")
	holes.clear()
	assert_true(holes.points.is_empty(), "temizlenir")


## Yem yalnızca yanındaki deliğe iner; delik yoksa atılmaz.
func test_cast_needs_a_hole() -> void:
	var session := FishingSession.new(content(), SPOT, _ice_gear(), 5, false)
	assert_true(session.technique is IceTechnique, "buz kamışıyla buz tekniği")
	session.relocate(_deep_spot(session.lake) + Vector2(0.0, 0.75))
	assert_true(not session.cast(_deep_spot(session.lake)), "delik yokken atılmaz")
	var ice := session.technique as IceTechnique
	ice.holes.drill(_deep_spot(session.lake) + Vector2(4.0, 0.0))
	assert_true(not session.cast(ice.holes.points[0]), "uzaktaki deliğe atılmaz")
	ice.holes.drill(_deep_spot(session.lake))
	assert_true(session.cast(Vector2(9.0, 9.0)), "yanındaki deliğe iner (dokunulan yer neresi olursa)")
	assert_eq(session.bobber, ice.holes.points[1], "yanındaki delik")


func test_jigging_moves_the_lure() -> void:
	var session := _session()
	_park_all(session)
	var ice := session.technique as IceTechnique
	assert_true(_drop(session), "yem deliğe indi")
	assert_eq(session.action_kind(), "jig", "eylem: oynat")
	assert_between(ice.depth, ice.top_m, ice.drop_m + 0.05, "yem buzun altına düştü")
	# Kısa dokunuş yemi ağızda tutar, atışı bitirmez.
	session.press()
	for i in ice.home_hold_steps - 2:
		session.step()
	session.release()
	session.step()
	assert_eq(session.state, FishingSession.State.WAITING, "kısa basış atışı bitirmez")
	var depth := session.lake.depth_at(session.bobber)
	assert_between(ice.rest, ice.rest_min_m, depth, "dibin üstüne iner")
	var log: Array[Dictionary] = []
	for i in 12 * HZ:
		session.step()
		log.append_array(session.poll_events())
	assert_between(ice.depth, ice.rest - 0.001, ice.rest + 0.001, "bırakınca dibe süzüldü")
	assert_true(not ice.listening(session), "duran yemi fark etmezler")
	session.press()
	for i in HZ / 4:
		session.step()
	assert_true(ice.depth < ice.rest - 0.2, "basılıyken çıktı")
	assert_true(ice.listening(session), "oynayan yemi fark ederler")
	session.release()
	for i in ice.grace_steps + 2:
		session.step()
	assert_true(ice.depth > ice.rest - 0.2, "bırakınca yine indi")
	# Uzun basılı tutmak yemi deliğin ağzına getirir: atış biter.
	log.clear()
	session.press()
	for i in 10 * HZ:
		session.step()
		log.append_array(session.poll_events())
		if session.state != FishingSession.State.WAITING:
			break
	session.release()
	var back := _first(log, "retrieve")
	assert_eq(str(back.get("reason", "")), "home", "yem deliğe geldi: geri sarma")
	for i in HZ:
		session.step()
	assert_eq(session.state, FishingSession.State.IDLE, "boşa döndü")


## Balık oynayan yeme gelir, dürter, ısırır; VUR ile dikey çekişme: uzaklık yemin derinliği, balık deliğin altında.
func test_fish_comes_to_the_jig_and_the_fight_is_vertical() -> void:
	var caught := 0
	var vertical := 0
	for seed in [3, 4, 5, 6, 7, 8]:
		var session := _session(seed)
		var ice := session.technique as IceTechnique
		assert_true(_drop(session), "yem indi")
		var log: Array[Dictionary] = []
		_jig_for(session, 90 * HZ, log, 12, 60, FishingSession.State.BITING)
		if session.state != FishingSession.State.BITING:
			continue
		assert_true(not _first(log, "notice").is_empty() and not _first(log, "arrive").is_empty(), "fark etti ve geldi")
		# Deliğin ağzındaki yem de en az fight_min_m'lik bir çekişme ister.
		var depth := maxf(ice.depth, ice.fight_min_m)
		session.press()
		log.append_array(session.poll_events())
		var hook := _first(log, "hook")
		assert_true(not hook.is_empty(), "takıldı")
		assert_between(float(hook["distance"]), depth - 0.001, depth + 0.001, "çekişmenin uzaklığı yemin derinliği (en az fight_min_m)")
		assert_eq(session.fight_point(), session.bobber, "balık deliğin altında")
		assert_between(session.reel.max_distance, depth + ice.escape_m - 0.001, depth + ice.escape_m + 0.001,
				"kaçma sınırı derinlik + pay")
		vertical += 1
		session.release()
		if reel_in(session, log):
			caught += 1
	assert_true(vertical >= 4, "oynatan oyuncuya balık gelir (%d/6)" % vertical)
	assert_true(caught >= 3, "iyi oyuncu çoğunu tutar (%d)" % caught)


## Deliğin ağzında takılan balık hemen tutulmaz: dikey çekişme en az fight_min_m (yoksa ilk adımda catch_m'nin
## içindeydi).
func test_shallow_hook_still_fights() -> void:
	var fought := 0
	for seed in [3, 4, 5, 6, 7, 8]:
		var session := _session(seed)
		var ice := session.technique as IceTechnique
		assert_true(_drop(session), "yem indi")
		var log: Array[Dictionary] = []
		_jig_for(session, 90 * HZ, log, 12, 60, FishingSession.State.BITING)
		if session.state != FishingSession.State.BITING:
			continue
		ice.depth = ice.top_m
		session.press()
		log.append_array(session.poll_events())
		var hook := _first(log, "hook")
		assert_true(not hook.is_empty(), "takıldı")
		assert_between(float(hook["distance"]), ice.fight_min_m - 0.001, ice.fight_min_m + 0.001, "en kısa çekişme")
		assert_true(ice.fight_min_m > session.rules.catch_m + 0.5, "kepçe payının epey ötesinde")
		for i in HZ / 4:
			session.step()
		assert_eq(session.state, FishingSession.State.FIGHTING, "çeyrek saniyede tutulmadı")
		fought += 1
	assert_true(fought >= 3, "denenen ısırma (%d)" % fought)


## Canavar (Ak Sakal, B4): çağrılınca oynayan yeme gelir, ısırır; takılınca dibe dalar: dikey çekişme en az
## dive_min_m'den başlar (iki dalışın payı kepçenin üstünde), dalışlı çekişme.
func test_summoned_boss_fights_from_deep() -> void:
	var hooked := 0
	for seed in [3, 4, 5, 6]:
		var session := _session(seed)
		var ice := session.technique as IceTechnique
		_park_all(session)
		session.reserve(true)
		assert_true(_drop(session), "yem indi")
		var hole: Vector2 = ice.holes.points[0]
		var point := Bosses.rise_point(content(), SPOT, session.angler, hole)
		assert_true(Dice.is_point(point), "canavar deliğin yakınında belirir")
		assert_true(session.summon(Bosses.ICE_IDS[0], point, Bosses.PERCENTILE) >= 0, "çağrıldı")
		var log: Array[Dictionary] = []
		_jig_for(session, 60 * HZ, log, 12, 60, FishingSession.State.BITING)
		if session.state != FishingSession.State.BITING:
			continue
		session.press()
		log.append_array(session.poll_events())
		var hook := _first(log, "hook")
		assert_eq(str(hook.get("fish", "")), Bosses.ICE_IDS[0], "Ak Sakal takıldı")
		assert_true(float(hook.get("distance", 0.0)) >= ice.dive_min_m - 0.001, "dibe daldı (%.2f m)" % float(hook.get("distance", 0.0)))
		assert_true(session.reel.has_dives(), "dalışlı çekişme")
		assert_true(ice.dive_min_m * 0.3 > session.rules.catch_m + 0.3, "ikinci dalışın payı kepçenin üstünde")
		hooked += 1
	assert_true(hooked >= 2, "çağrılan canavar oynayan yeme gelir (%d)" % hooked)


## Oynatmayan oyuncuya balık gelmez (yem dipte durur).
func test_still_jig_draws_nothing() -> void:
	var noticed := 0
	for seed in [3, 4, 5, 6]:
		var session := _session(seed)
		assert_true(_drop(session), "yem indi")
		for i in 40 * HZ:
			session.step()
			for e in session.poll_events():
				if str(e["type"]) == "notice" and i > 8 * HZ:
					noticed += 1
	assert_eq(noticed, 0, "duran yeme gelen yok")


## Dürtmede dokunmak erken: oynatan elin ilk dokunuşunu balık bağışlar (irkilir), ikincisinde kaçar.
func test_touch_while_nibbling_is_early() -> void:
	for seed in [3, 4, 5, 6, 7, 8, 9, 10]:
		var session := _session(seed)
		assert_true(_drop(session), "yem indi")
		var log: Array[Dictionary] = []
		_jig_for(session, 90 * HZ, log, 12, 60, FishingSession.State.NIBBLING)
		if session.state != FishingSession.State.NIBBLING:
			continue
		assert_eq(session.action_kind(), "wait", "dürterken: bekle")
		session.press()
		var first := _first(session.poll_events(), "early")
		assert_true(bool(first.get("startle", false)), "ilk dokunuşta balık irkilir")
		assert_eq(session.state, FishingSession.State.NIBBLING, "balık kaldı")
		session.release()
		session.press()
		var second := _first(session.poll_events(), "early")
		assert_true(not second.is_empty() and not bool(second["startle"]), "ikincisinde kaçar")
		assert_eq(session.state, FishingSession.State.LOST, "kaçtı")
		session.release()
		return
	assert_true(false, "hiçbir seed'de dürtme olmadı")


func test_same_inputs_same_result() -> void:
	var runs: Array = []
	for run in 2:
		var session := _session(21)
		_drop(session)
		var log: Array[Dictionary] = []
		_jig_for(session, 40 * HZ, log, 10, 50)
		var types := PackedStringArray()
		for e in log:
			types.append("%s@%d" % [e["type"], int(e["step"])])
		runs.append(types)
	assert_eq(runs[0], runs[1], "aynı seed, aynı girdi: aynı olaylar")


## Donmuş gölün bölgesinde yalnızca buz tekniği; buz tekniği donmamış gölde yok (ContentDB denetler).
func test_validation_keeps_ice_on_the_frozen_lake() -> void:
	var db := content()
	var saved := db.errors.duplicate()
	var frozen := { "id": "x", "rank": 1, "min_depth": 0.8, "fish_ids": PackedStringArray(["ripus"]),
			"fish_weights": PackedInt32Array([1]), "stands": [] as Array[Vector2], "gates": [] as Array[PackedVector2Array],
			"buoys": [] as Array[Vector2], "boat": false, "boat_from": 5.0, "current": Vector2.ZERO,
			"techniques": PackedStringArray(["float"]), "trap_ids": PackedStringArray(), "trap_weights": PackedInt32Array(),
			"effective": "float", "effective_pm": 1000, "value_pm": 1000, "size_floor": 0, "suggest": "" }
	db.errors.clear()
	db.call("_validate_zone", "lake", frozen, {}, true)
	assert_true(_has(db.errors, "donmuş gölde yalnızca buz tekniği"), "donmuş gölde şamandıra hata: %s" % str(db.errors))
	var thawed := frozen.duplicate()
	thawed["techniques"] = PackedStringArray(["float", "ice"])
	db.errors.clear()
	db.call("_validate_zone", "lake", thawed, {}, false)
	assert_true(_has(db.errors, "buz tekniği yalnızca donmuş gölde"), "ana gölde buz hata: %s" % str(db.errors))
	db.errors = saved


static func _has(errors: PackedStringArray, part: String) -> bool:
	for e in errors:
		if part in e:
			return true
	return false
