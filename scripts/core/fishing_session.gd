class_name FishingSession
extends RefCounted
## Bir balık tutma oturumu: BOŞ → ATIŞ → BEKLEME → DÜRTME → ISIRMA → ÇEKİŞME → TUTULDU / KAÇTI.
## Saf mantık (Node yok). Sunum her karede advance(delta) çağırır, olayları poll_events() ile
## alır, gölgeleri `sim.shadows`'tan okur. İç adım sabit 1/60 sn: aynı girdilerle her fps'te ve
## video kaydında aynı sonuç çıkar.
##
## Isırmaya kadarki kısım tekniğin (technique: Technique; şamandıra FloatTechnique): takımın
## nereye düştüğü, suda ne yaptığı, girdilerin anlamı, eylem düğmesi. Teknikler dürtme, ısırma,
## erken dokunuş, kaçırma ve takılma için buradaki ortak işlevleri çağırır (start_nibbling …
## hook_fish). Çekişme (ReelModel) ve sonrası her teknikte ortak.
##
## Girdiler:
## - angler: balıkçının yeri (sunum her karede yazar).
## - cast(hedef): yalnızca BOŞ durumda. Hedef karadaysa ya da menzil dışındaysa şamandıra yine
##   suya düşer; çizgide hiç su yoksa false (sunum o zaman yürür).
## - press() / release(): eylem; parmak değdiği an işler. Şamandırada beklerken oltayı geri sarar,
##   dürtmede erken sayılır, ısırmada VUR; çekişmede basılı tutunca sarar.
## - acknowledge(): yakalanan balığın kartı kapandı; yeni atış serbest.
##
## Olaylar (sözlük; "type" ve "step" alanlı):
## cast {from, to, steps} · land {pos} · scare {shadow} · notice {shadow} · arrive {shadow} ·
## nibble {shadow, index} · bite {shadow} · early {shadow, startle} · retry {shadow} (ilk av
## kaçırılınca yeniden ısıracak) · hook {shadow, fish, distance, too_big} · warn · burst · burst_end ·
## strain · strain_end · lost {reason: early | missed | snapped | escaped, too_big} ·
## catch {fish, fish_index, size_cm, stars, rarity, percentile, shadow, zone, story?} · retrieve {reason} ·
## idle · spawn {shadow, summoned?} · despawn {shadow}. Dalışlı balıkta (Bekçi) dive_warn · dive · dive_end.
## Tekniklerin olayları (Dalga 3): spinde strike {auto} · turn_away · snag; dipte sniff (koklama) · run
## (koşu: VUR); sinekte rise (halka: VUR); retrieve nedenleri: spinde home / snag, sinekte drift / still, buzda home
## (yem deliğin ağzına geldi). Buzda (Buz Gölü) çekişme dikey: hook'un distance'ı yemin derinliği.
##
## Bölgeli gölde gölgeler balıkçının çevresinde doğar (ShadowSim); balıkçının bölgesi zone().
## access: gölge doğabilen bölgeler (Zones.open_ids; boşsa sandalsız bütün bölgeler).
## Gölün koşulları (Dalga 4: vakit, hava, göl sevgisi; WorldState.conditions) set_conditions ile
## verilir: oranlar ve yağmurda takım profili ona göre. Verilmezse koşulsuz (testler, altın test).
## Hikâyenin balığı (Gölün Bekçisi) summon ile çağrılır (ShadowSim.summon): takımı yalnızca o fark eder,
## erken dokunuşu ve kaçan vuruşu bağışlar (ilk av gibi), ama dürter ve gerçekten çekişir
## (dalışlarıyla: ReelModel). Yakalanınca catch olayında "story": true; çöp çıkmaz.

## Durumlar sona eklenir (kayıt ve testler sıra numarasını tutar). FOLLOWING: spinde balık yemin
## peşinde (Dalga 3).
enum State { IDLE, CASTING, WAITING, NIBBLING, BITING, FIGHTING, RETRIEVING, CAUGHT, LOST, FOLLOWING }

const STEP := 1.0 / FishingRules.HZ
## Bir karede en fazla bu kadar adım (uzun bir takılmadan sonra oyun "koşmasın").
const MAX_STEPS_PER_FRAME := 30
## Çekişmede balık kıyıya bu kadar yaklaşabilir (m): şamandıra ve gölge karaya çizilmez.
const FIGHT_SHORE := 0.3

var state: State = State.IDLE
## Toplam adım (oturum saati).
var steps: int = 0
var angler := Vector2.ZERO
## Takımın (şamandıra, yem, kurşun, sinek) suyundaki yeri.
var bobber := Vector2.ZERO
var cast_from := Vector2.ZERO
## Parmak (ya da eylem tuşu) basılı mı?
var holding: bool = false
var sim: ShadowSim
## Çekişme sürerken dolu.
var reel: ReelModel
var hooked: FishShadow
## Oltaya takılan balığın yönü (balıkçıdan şamandıraya).
var hook_dir := Vector2(0.0, -1.0)
## Çekişmede balığın hook_dir yönünde gidebileceği en uzak su (balıkçıdan uzaklık, m).
var fight_reach: float = 0.0
## Çekişmede balığın balıkçıya en çok yaklaştığı yer: o yönde suyun başladığı uzaklık (kıyıdan
## FIGHT_SHORE içeride, iskelenin dışında; sandalda 0). Son metrelerde balık kuma ve iskelenin
## altına çekilmez, suyun kenarında durur (çekişmenin kendisi değişmez: reel.distance).
var fight_near: float = 0.0
## Son yakalanan balık (catch olayının içeriği) ve son kaçırma nedeni.
var last_catch: Dictionary = {}
var last_loss: String = ""
## Çekişmede son kaçan balık (last_catch'in alanlarıyla; misina koptu ya da kaçtı): reklamla kurtarılabilir
## (rescue). Yeni bir atışta, balık kurtarılınca ya da başka balık takılınca silinir. Olaylara girmez (altın test).
var last_lost: Dictionary = {}
## Takılan balık fazla iriyse yıldızı (takımı taşımıyor: ReelModel.excess), değilse 0. hook ve
## çekişmede kaybedilince lost olayında too_big olarak gelir (Dede eksik takımı söyler).
var too_big: int = 0
var lake: LakeShape
## Atış noktasının tanımı (ContentDB.spot: bölgeler, ağırlıklar).
var spot_def: Dictionary = {}
var rules: FishingRules
## Kuşanılmış takım (menzil, sarma, fren, misina, iğne, şamandıra, yem, kepçe).
var gear: GearStats
## Elindeki teknik (gear.technique; teknik yalnızca boştayken değişir).
var technique: Technique
## Atış sürerken gelen başka tekniğin takımı: boşa dönünce kuşanılır (set_gear).
var _pending_gear: GearStats = null
## Gölün koşulları (vakit, hava, sevgi; boşsa koşulsuz).
var _cond: Dictionary = {}

# Durum sayaçları (teknikler de okur ve yazar).
## Atışta, dürtmede, geri sarmada ve kaçırmadan sonra kalan adım.
var timer: int = 0
## Takım kaç adımdır suda (gölgelerin toplanması).
var waiting_steps: int = 0
## Isırmadan beri geçen adım ve vuruş penceresi.
var bite_steps: int = 0
var window: int = 60

var _db: ContentDB
var _acc: float = 0.0
var _nibbles_left: int = 0
var _nibble_index: int = 0
var _events: Array[Dictionary] = []


## gear: kuşanılmış takım (GearStats.starter = bambu olta). seed: oturum tohumu
## (Dice.derive(kayıt seed'i, oturum sayısı)). first_catch: ilk av senaryolu olsun (oyuncu
## henüz balık tutmadı). pity_floor: şans garantisi (CatchOdds.pity_floor; -1 = yok). conditions:
## gölün koşulları (ilk gölgeler de onlarla doğar; boşsa koşulsuz).
func _init(db: ContentDB, spot_id: String, gear_stats: GearStats, seed: int, first_catch: bool,
		pity_floor: int = -1, access: PackedStringArray = PackedStringArray(), conditions: Dictionary = {}) -> void:
	_db = db
	rules = db.rules
	gear = gear_stats if gear_stats != null else GearStats.starter(db)
	var spot := db.spot(spot_id)
	spot_def = spot
	lake = db.lake(spot_id)
	angler = spot.get("start", Vector2.ZERO)
	_cond = conditions.duplicate()
	technique = Techniques.make(gear.technique, rules)
	var odds := _odds(pity_floor)
	odds["reach"] = gear.range_m
	if not access.is_empty():
		odds["open"] = access
	sim = ShadowSim.new(db, spot, lake, seed, first_catch, angler, odds)
	sim.set_rig(_rig())


## Gerçek zamanı sabit adımlara çevirir.
func advance(delta: float) -> void:
	_acc = minf(_acc + maxf(delta, 0.0), STEP * MAX_STEPS_PER_FRAME)
	while _acc >= STEP - 0.000001:
		_acc -= STEP
		step()


## Tek bir sabit adım (1/60 sn). Testler doğrudan çağırabilir.
func step() -> void:
	steps += 1
	match state:
		State.CASTING:
			timer -= 1
			if timer <= 0:
				technique.land(self)
		State.WAITING, State.NIBBLING, State.BITING, State.FOLLOWING:
			technique.step(self)
		State.FIGHTING:
			_step_fight()
		State.RETRIEVING, State.LOST:
			timer -= 1
			if timer <= 0:
				_to_idle()
	var listening := technique.listening(self)
	for e in sim.step(angler, bobber, listening, waiting_steps):
		if str(e["type"]) != "arrive":
			push_event(e)
			continue
		var s := sim.find(int(e["shadow"]))
		if s == null:
			continue
		technique.on_arrive(self, s, e)


func poll_events() -> Array[Dictionary]:
	var out := _events
	_events = []
	return out


# --- Girdiler --------------------------------------------------------------------------

func cast(target: Vector2) -> bool:
	if state != State.IDLE:
		return false
	sim.locate(angler)
	var point := technique.landing_point(self, target)
	if not Dice.is_point(point) or angler.distance_to(point) < technique.min_cast(self):
		return false
	last_lost = {}
	cast_from = angler
	bobber = point
	var dist := angler.distance_to(point)
	timer = maxi(1, FishingRules.to_steps(rules.flight_base + rules.flight_per_m * dist))
	state = State.CASTING
	push_event({ "type": "cast", "from": angler, "to": point, "steps": timer })
	return true


func press() -> void:
	holding = true
	if state == State.FIGHTING:
		reel.holding = true
	else:
		technique.press(self)


## Parmak kalktı. Basılı değilken gelen bırakma (ayarlar, odak kaybı) tekniğe gitmez: spinde
## duruş sayılmasın.
func release() -> void:
	var was := holding
	holding = false
	if state == State.FIGHTING:
		reel.holding = false
	elif was:
		technique.release(self)


func acknowledge() -> void:
	if state == State.CAUGHT:
		_to_idle()


# --- Sunum için sorgular ---------------------------------------------------------------

## Olta suda mı (ekranın her yeri eylem düğmesi)?
func line_out() -> bool:
	return state in [State.CASTING, State.WAITING, State.NIBBLING, State.BITING, State.FIGHTING, State.FOLLOWING]


## Eylem düğmesinin şu anki işi: cast, retrieve, wait (dürtme: dokunma!), hook, reel ya da "".
func action_kind() -> String:
	match state:
		State.IDLE:
			return "cast"
		State.FIGHTING:
			return "reel"
	return technique.action_kind(self)


## Çekişmede balığın yeri (balıkçıdan hook_dir yönünde, reel.distance uzakta; suyun bittiği
## yerin ötesine ve suyun başladığı yerin berisine çizilmez: fight_reach, fight_near). Dikey çekişmede (buz)
## balık deliğin altında: deliğin yeri.
func fight_point() -> Vector2:
	if reel == null or technique.vertical():
		return bobber
	return angler + hook_dir * clampf(reel.distance, fight_near, maxf(fight_near, fight_reach))


func range_m() -> float:
	return gear.range_m


## Takım değişti (dükkân, takım çantası): menzil ve sarma sonraki atıştan, yemin çekimi sonraki
## gölgeden geçerli. Teknik değiştiyse (yalnızca boştayken) gölgeler yeni tekniğin oranıyla yeniden
## doğar: defterin gösterdiği oran gerçek oran kalır. Atış sürerken başka tekniğin takımı gelirse atış
## eski takımla biter, yenisi boşa dönünce kuşanılır (_pending_gear).
func set_gear(gear_stats: GearStats) -> void:
	if state != State.IDLE and Techniques.resolve(gear_stats.technique) != technique.id:
		_pending_gear = gear_stats
		return
	_pending_gear = null
	gear = gear_stats
	sim.set_reach(gear.range_m)
	if state == State.IDLE and _apply_technique():
		return
	# Aynı teknikte takım değişti (dipte yem sepeti toplanmayı hızlandırır).
	sim.set_rig(_rig())
	sim.set_odds(_odds(sim.pity_floor))


## Gölün koşulları değişti (vakit, hava, sevgi): bundan sonra doğan gölgeler yeni oranla; o koşulda
## gelmeyen türün dolaşan gölgesi çekilir (gündüz olunca Ay Turnası); yağmurda takım profili güçlenir.
## Aynı koşulda bir şey yapmaz. Zar atılmaz.
func set_conditions(cond: Dictionary) -> void:
	if cond == _cond:
		return
	_cond = cond.duplicate()
	sim.set_rig(_rig())
	sim.set_odds(_odds(sim.pity_floor))
	sim.recycle_unfit()


## Gölün koşulları (boşsa koşulsuz).
func conditions() -> Dictionary:
	return _cond


## Gölge doğabilen bölgeler değişti (rütbe atladı, sandala binildi ya da inildi).
func set_access(open: PackedStringArray) -> void:
	sim.set_access(open)


## Balıkçı başka yere geçti (harita, sandal): yalnızca boştayken; gölgeler yeni yerin çevresinde.
## Balıkçı yürüdü: yeri ve avlandığı bölge hemen (atıştan önce; oturumun adımı beklenmeden).
func locate(p: Vector2) -> void:
	angler = p
	sim.locate(p)


func relocate(p: Vector2) -> void:
	angler = p
	for e in sim.relocate(p):
		push_event(e)


## Balıkçının avlandığı bölge (sıra): bölgeli gölde gölgelerin doğduğu bölge (ShadowSim.player_zone:
## durduğu yerin bölgesi, kapalıysa yakındaki açık bölge); tek bölgeli gölde durduğu yerinki.
func zone() -> int:
	return sim.player_zone if lake.zone_ids.size() > 1 else lake.zone_at(angler)


## Balıkçının bölgesinin kimliği (bölgesiz yerde boş).
func zone_id() -> String:
	var k := zone()
	return lake.zone_ids[k] if k >= 0 and k < lake.zone_ids.size() else ""


## Bölgenin tanımı (sıra: LakeShape.zone_ids; bilinmeyen sırada boş).
func zone_def(k: int) -> Dictionary:
	var zones: Array = spot_def.get("zones", [])
	return zones[k] if k >= 0 and k < zones.size() else {}


## Şans garantisi değişti (bir balık tutuldu).
func set_pity_floor(floor: int) -> void:
	sim.pity_floor = floor


## Hikâyenin balığını çağırır (Gölün Bekçisi; sunum ne zaman ve nerede olduğuna karar verir: Secret.keeper_due,
## keeper_point): point'te belirir, takıma o gelir. Döner: gölgenin kimliği (doğamazsa -1).
func summon(fish_id: String, point: Vector2, percentile: int) -> int:
	var s := sim.summon(fish_id, point, percentile)
	if s == null:
		return -1
	push_event({ "type": "spawn", "shadow": s.id, "summoned": true })
	return s.id


## Göldeki çağrılan gölge (yoksa null).
func summoned() -> FishShadow:
	return sim.summoned_shadow()


## Çağrılan gölge gider (sabah oldu): yaklaşıyor, dürtüyor ya da oltadaysa gitmez. Gittiyse true.
func dismiss_summoned() -> bool:
	return sim.dismiss_summoned()


## Takımı hikâye balığına ayırır (Gölün Bekçisi'nin gecesi, X'te dip: KeeperPresenter her kare verir): açıkken
## öteki gölgeler takımı fark etmez, ona toplanmaz (ShadowSim.reserved); Bekçi belirmeden yem kapılmasın.
func reserve(on: bool) -> void:
	sim.reserved = on


func state_name() -> String:
	return str(State.find_key(state)).to_lower()


func seconds() -> float:
	return float(steps) / FishingRules.HZ


# --- Tekniklerin ortak işlevleri -------------------------------------------------------

func push_event(e: Dictionary) -> void:
	e["step"] = steps
	_events.append(e)


## Takım suya değdi: bekleme başlar.
func land_rig() -> void:
	state = State.WAITING
	waiting_steps = 0
	push_event({ "type": "land", "pos": bobber })


## Olta geri sarılır (yaklaşan balık ilgisini kaybeder). steps: geri sarma süresi (adım; verilmezse
## kuraldaki); reason: nedeni (spinde "home" yem geldi, "snag" yem takıldı; sinekte "drift").
func retrieve(retrieve_steps: int = -1, reason: String = "") -> void:
	if sim.approacher != null:
		sim.lose_interest(sim.approacher)
	sim.end_gather()
	state = State.RETRIEVING
	timer = maxi(1, rules.retrieve_steps if retrieve_steps < 0 else retrieve_steps)
	var e := { "type": "retrieve" }
	if not reason.is_empty():
		e["reason"] = reason
	push_event(e)


## Yaklaşan balık takıma vardı: dürtmeler (tekniğin sayısıyla) başlar.
func start_nibbling() -> void:
	var s := sim.approacher
	state = State.NIBBLING
	_nibbles_left = 0 if s.scripted else technique.roll_nibbles(s.rng)
	_nibble_index = 0
	timer = technique.roll_gap(s.rng)


## Sıradaki dürtme; dürtme kalmadıysa ısırma (vuruş penceresi açılır).
func next_nibble() -> void:
	var s := sim.approacher
	if _nibbles_left > 0:
		_nibbles_left -= 1
		_nibble_index += 1
		push_event({ "type": technique.nibble_event(), "shadow": s.id, "index": _nibble_index })
		timer = technique.roll_gap(s.rng)
	else:
		open_window(technique.bite_event())


## Vuruş penceresi açılır (ısırma, spinde saldırı, sinekte halka): olay type'tır.
func open_window(type: String, extra: Dictionary = {}) -> void:
	var s := sim.approacher
	state = State.BITING
	bite_steps = 0
	window = technique.window(self, s)
	var e := { "type": type, "shadow": s.id }
	e.merge(extra)
	push_event(e)


## Dürtmede (ısırmadan önce) dokunuş: balık irkilir ya da kaçar (ilk av ve hikâye balığı hep irkilir; forgive:
## bu dokunuşu teknik bağışlar, balık yalnızca irkilir: buzda oynatan elin ilk dokunuşu).
func early(forgive: bool = false) -> void:
	var s := sim.approacher
	if BiteRules.early_outcome(s.scripted or s.summoned or forgive) == "startle":
		s.startles += 1
		# İlk av sözünü tutar: sık sık dokunan çocuk da ısırmayı görsün (sayaç baştan başlamaz).
		if not s.scripted:
			timer = technique.roll_gap(s.rng)
		push_event({ "type": "early", "shadow": s.id, "startle": true })
		return
	push_event({ "type": "early", "shadow": s.id, "startle": false })
	sim.flee(s, bobber)
	lose("early")


## Vuruş penceresi kaçtı: balık gider (ilk av ve hikâye balığı gitmez, yeniden ısırır).
func missed() -> void:
	var s := sim.approacher
	if s.scripted or s.summoned:
		# İlk av ve Bekçi: balık gitmez, biraz sonra yeniden ısırır.
		state = State.NIBBLING
		_nibbles_left = 0
		timer = technique.roll_gap(s.rng)
		push_event({ "type": "retry", "shadow": s.id })
		return
	sim.flee(s, bobber)
	lose("missed")


## Takılan balık dalışlı mı (fight.stages: Gölün Bekçisi, bölge canavarları)? Buzda çekişmenin derinliği
## (IceTechnique.fight_distance).
func hooked_dives() -> bool:
	if hooked == null:
		return false
	return not (_db.fish_def(hooked.fish_index)["fight"].get("stages", PackedFloat32Array()) as PackedFloat32Array).is_empty()


## Yaklaşan balık oltaya takıldı: çekişme başlar.
func hook_fish() -> void:
	var s := sim.approacher
	hooked = s
	sim.hook(s)
	# Takım balıkla birlikte gelir: dipte takıma toplanan öteki gölgeler olağan hızına döner.
	sim.end_gather()
	var offset := bobber - angler
	hook_dir = offset.normalized() if offset.length_squared() > 0.0001 else Vector2(0.0, -1.0)
	var dist := offset.length()
	var fight: Dictionary = _db.fish_def(s.fish_index)["fight"]
	# Balık kıyıya kadar kaçabilir; ama şamandıranın en az kaçma payı ötesine (kıyı yakınsa
	# çizimi kıyıda durur), en çok menzil + kaçma payına. İğne kaçma payını büyütür.
	var extra := rules.escape_extra + gear.escape_extra
	var cap := range_m() + extra
	if technique.vertical():
		# Buz: balık deliğin altında; uzaklık yemin derinliği, kaçma sınırı derinlik + tekniğin payı.
		dist = technique.fight_distance(self)
		cap = dist + technique.escape_margin(self)
		fight_reach = cap
		fight_near = 0.0
	else:
		fight_reach = _water_reach(dist, cap)
		fight_near = _water_start(dist)
	# Senaryolu ilk balık hiçbir zaman fazla iri sayılmaz (boyu çekişmeye girmez).
	reel = ReelModel.new(rules, fight, gear.reel_speed, dist,
			clampf(fight_reach, minf(dist + extra, cap), cap), s.scripted, Dice.derive(s.seed, 1), gear,
			0 if s.scripted else s.percentile)
	reel.holding = holding
	too_big = s.stars if reel.excess > 0 else 0
	state = State.FIGHTING
	push_event({ "type": "hook", "shadow": s.id, "fish": s.fish_id, "distance": dist, "too_big": too_big })


## Balık kaçtı ya da misina koptu: kısa bir beklemeden sonra boşa döner.
func lose(reason: String) -> void:
	sim.end_gather()
	state = State.LOST
	timer = maxi(1, rules.lost_steps)
	last_loss = reason
	reel = null
	push_event({ "type": "lost", "reason": reason, "too_big": too_big })
	too_big = 0


# --- İç işler ----------------------------------------------------------------------

## Balıkçıdan hook_dir yönünde, from_dist'ten dışarı doğru suyun sürdüğü en uzak uzaklık
## (kıyıdan FIGHT_SHORE payıyla, en çok cap).
func _water_reach(from_dist: float, cap: float) -> float:
	var d := from_dist
	while d + 0.1 <= cap:
		var p := angler + hook_dir * (d + 0.1)
		if not lake.is_water(p) or lake.on_dock(p) or lake.shore_distance(p) < FIGHT_SHORE:
			break
		d += 0.1
	return d


## Balıkçıdan hook_dir yönünde suyun başladığı uzaklık (kıyıdan FIGHT_SHORE içeride, iskelenin
## dışında; en çok limit: şamandıranın uzaklığı). Balıkçı sudaysa (sandal) 0.
func _water_start(limit: float) -> float:
	var d := 0.0
	while d < limit:
		var p := angler + hook_dir * d
		if lake.is_water(p) and not lake.on_dock(p) and lake.shore_distance(p) >= FIGHT_SHORE:
			return d
		d += 0.1
	return limit


func _step_fight() -> void:
	for what in reel.step():
		match what:
			"caught":
				_caught()
				return
			"snap":
				_fight_lost("snapped")
				return
			"escaped":
				_fight_lost("escaped")
				return
			_:
				push_event({ "type": what })
	hooked.pos = fight_point()


## Balık tutuldu: last_catch (ve "catch" olayı). Dipte balığın yanında çöp çıkabilir ("trash": eşya ya da "";
## zar gölgenin seed'inden: Trash.with_catch); hikâyenin balığında çöp yok, "story": true.
func _caught() -> void:
	var s := hooked
	last_catch = _catch_info(s)
	last_catch["trash"] = "" if s.summoned else Trash.with_catch(rules, s.seed, technique.id)
	last_lost = {}
	sim.remove(s)
	hooked = null
	reel = null
	too_big = 0
	state = State.CAUGHT
	var e := last_catch.duplicate()
	e["type"] = "catch"
	push_event(e)


## Tutulan ya da kaçan balığın künyesi (last_catch, last_lost): tür, boy, yıldız, nadirlik, gölge, bölge.
func _catch_info(s: FishShadow) -> Dictionary:
	var info := {
		"fish": s.fish_id, "fish_index": s.fish_index, "size_cm": s.size_cm, "stars": s.stars,
		"rarity": s.rarity, "percentile": s.percentile, "shadow": s.id, "seed": s.seed,
		"zone": lake.zone_ids[s.zone] if s.zone >= 0 and s.zone < lake.zone_ids.size() else "",
	}
	if s.summoned:
		info["story"] = true
	return info


## Reklamla kurtarılan balık (AdRules.RESCUE; Ads, main): son kaçan balık tutulmuş sayılır, kaçtığı andaki türü, boyu
## ve yıldızıyla (zar çekilmez; çöp çıkmaz). Kaçan gölge hâlâ göldeyse çekilir. Yalnızca olta boşken ya da kaçışın
## kısa beklemesinde; kurtarılacak balık yoksa false. Sonrası olağan yakalayış ("catch" olayı, acknowledge).
func rescue() -> bool:
	if last_lost.is_empty() or state not in [State.LOST, State.IDLE]:
		return false
	var info := last_lost
	last_lost = {}
	var s := sim.find(int(info["shadow"]))
	if s != null:
		sim.remove(s)
	info.erase("too_big")
	info["trash"] = ""
	info["rescued"] = true
	last_catch = info
	reel = null
	too_big = 0
	state = State.CAUGHT
	var e := last_catch.duplicate()
	e["type"] = "catch"
	push_event(e)
	return true


func _fight_lost(reason: String) -> void:
	last_lost = _catch_info(hooked)
	last_lost["too_big"] = too_big
	hooked.pos = _water_near(fight_point())
	sim.flee(hooked, angler)
	hooked = null
	lose(reason)


## p karadaysa (balıkçı kıyıdan geriye, balık kıyının ötesine kaçtı) şamandıraya doğru ilk su noktası.
func _water_near(p: Vector2) -> Vector2:
	var count := maxi(1, ceili(p.distance_to(bobber) / 0.1))
	for i in count + 1:
		var q := p.lerp(bobber, float(i) / count)
		if lake.is_water(q):
			return q
	return bobber


func _to_idle() -> void:
	state = State.IDLE
	push_event({ "type": "idle" })
	if _pending_gear != null:
		set_gear(_pending_gear)
	else:
		_apply_technique()


## Takımın tekniği elindekinden farklıysa (boştayken) değiştirir: gölgeler yeni tekniğin
## profiliyle fark eder ve yeni oranla, balıkçının çevresinde yeniden doğar. Değiştiyse true.
func _apply_technique() -> bool:
	if Techniques.resolve(gear.technique) == technique.id:
		return false
	technique = Techniques.make(gear.technique, rules)
	sim.set_rig(_rig())
	sim.set_odds(_odds(sim.pity_floor))
	relocate(angler)
	return true


## Gölgelerin oranının bağlamı: yemin (yapay yemin, sineğin) çekimi, teknik, gölün koşulları
## (CatchOdds.context) ve şans garantisi.
func _odds(pity_floor: int) -> Dictionary:
	var odds := CatchOdds.context(gear, technique.id, _cond)
	odds["pity_floor"] = pity_floor
	return odds


## Gölgelerin okuduğu takım profili: tekniğinki bu takımla (rig_for); yağmurda gölgeler daha uzaktan
## fark eder ve daha hızlı yaklaşır (rules.json weather). Koşulsuz ve kuru havada rig_for'un kendisi.
func _rig() -> TechniqueRules:
	var profile := technique.rig_for(gear)
	if str(_cond.get("weather", "")) == "rain":
		return profile.with_boost(rules.rain_notice, rules.rain_approach)
	return profile
