class_name IceTechnique
extends Technique
## Buz (Buz Gölü, Destekçi Paketi; docs/gdd.md §10.10): yalnızca donmuş gölde. Balıkçı buzda burguyla delik açar
## (IceHoles: en çok 3; dördüncüsü en eskisini dondurur). Yem (jig) balıkçının yanındaki deliğe iner, buzun altına:
## basılı tutunca yukarı çekilir, bırakınca süzülerek dibin biraz üstüne iner (oynatma). Buzun altındaki gölgeler
## yalnızca oynayan yemi (durunca kısa bir süre daha) her yönden fark eder, deliğe gelir, dürter (bu sırada dokunmak
## balığı ürkütür: oynatan el durmayı bir an geç fark eder, ilk forgive dokunuşta balık yalnızca irkilir, sonra
## kaçar), ısırır: VUR. Yem deliğin ağzına gelince atış biter (uzun basılı tutmak: geri sarma). Çekişme
## dikey ve kısa: uzaklık yemin derinliği (en az fight_min_m), balık uzaklık + escape_m'yi geçerse buzun altında kaçar; gerilim, kopma
## ve kaçma ortak (ReelModel). Yem kullanmaz (jig tükenmez). Sayılar rules.json techniques.ice; zarlar balığın kendi
## zarından (aynı girdilerle aynı sonuç).

## Yemin basılıyken çıkış, bırakınca iniş hızı (m/sn).
var up_speed: float = 1.5
var down_speed: float = 1.5
## Duran yemi balıklar bu kadar adım daha fark eder.
var grace_steps: int = 48
## Yem bu derinliğe (deliğin ağzı) kesintisiz home_hold_steps basılı tutulunca gelirse atış biter (m; kısa dokunuş
## yemi ağızda tutar, atışı bitirmez). Deliğe düşen yem önce drop_m derinde belirir, sonra kendiliğinden dibe süzülür.
var top_m: float = 0.3
var home_hold_steps: int = 36
var drop_m: float = 0.3
## Yem dibin bu kadar üstüne iner, en az rest_min_m derine (m).
var bottom_gap_m: float = 0.4
var rest_min_m: float = 0.8
## Dikey çekişmede balık derinlik + bu kadar uzaklaşırsa kaçar (m).
var escape_m: float = 2.0
## Dikey çekişmenin en kısa uzaklığı (m): deliğin ağzında takılan balık da takılınca dibe kaçar (yoksa ilk adımda
## tutulurdu: catch_m).
var fight_min_m: float = 1.5
## Dalışlı balığın (canavar) çekişmesinin en kısa başlangıcı (m).
var dive_min_m: float = 4.0
## Geri sarma süresi (adım; yem zaten deliğin ağzında).
var retrieve_steps: int = 18
## Dürterken bu kadar dokunuşu balık bağışlar (yalnızca irkilir; sonraki kaçırır).
var forgive: int = 1
## Açık delikler (oturumun takımı değişse de teknik aynıysa korunur; kayda yazılmaz).
var holes: IceHoles

## Atış başına: yemin derinliği (buzun altında, m), indiği en derin yer, en son kaç adım önce oynadı.
var depth: float = 0.0
var rest: float = 0.0
var _since_move: int = 0
## Kesintisiz basılı adım.
var _held: int = 0


func _init(fishing_rules: FishingRules) -> void:
	super(fishing_rules, "ice")
	up_speed = rig.num("up_speed", up_speed)
	down_speed = rig.num("down_speed", down_speed)
	grace_steps = rig.steps("moving_grace", 0.8)
	top_m = rig.num("top_m", top_m)
	home_hold_steps = rig.steps("home_hold", 0.6)
	drop_m = rig.num("drop_m", drop_m)
	bottom_gap_m = rig.num("bottom_gap_m", bottom_gap_m)
	rest_min_m = rig.num("rest_min_m", rest_min_m)
	escape_m = rig.num("escape_m", escape_m)
	fight_min_m = rig.num("fight_min_m", fight_min_m)
	dive_min_m = rig.num("dive_min_m", dive_min_m)
	retrieve_steps = maxi(1, rig.steps("retrieve", 0.3))
	forgive = maxi(0, int(rig.num("forgive", forgive)))
	holes = IceHoles.new(rig)


## Yem yalnızca balıkçının yanındaki deliğe iner: dokunulan delik (yakınsa), yoksa balıkçıya en yakın delik.
## Yanında delik yoksa Dice.NO_POINT (sunum önce delik açar).
func landing_point(s: FishingSession, target: Vector2) -> Vector2:
	var k := holes.hit(target)
	if k < 0 or s.angler.distance_to(holes.points[k]) > holes.reach_m:
		k = holes.near(s.angler)
	return holes.points[k] if k >= 0 else Dice.NO_POINT


## Delik balıkçının dibinde: en kısa atış yok.
func min_cast(_s: FishingSession) -> float:
	return 0.0


## Yem deliğe girdi: buzun hemen altında; oradan dibe süzülür (iniş de oynatmadır). Delik sessiz: korkutma yarıçapı
## 0 (ShadowSim.scare yalnızca vazgeçmiş balıkların sıkılmasını sıfırlar: yeni atışı yeniden fark edebilirler).
func land(s: FishingSession) -> void:
	s.land_rig()
	s.sim.scare(s.bobber, 1.0)
	rest = maxf(rest_min_m, s.lake.depth_at(s.bobber) - bottom_gap_m)
	depth = minf(drop_m, rest)
	_since_move = 0
	_held = 0


func step(s: FishingSession) -> void:
	match s.state:
		FishingSession.State.WAITING:
			s.waiting_steps += 1
			_jig(s)
		FishingSession.State.NIBBLING:
			s.timer -= 1
			if s.timer <= 0:
				s.next_nibble()
		FishingSession.State.BITING:
			s.bite_steps += 1
			if s.bite_steps >= s.window:
				s.missed()


## Yalnızca oynayan (ya da az önce duran) yemi fark ederler.
func listening(s: FishingSession) -> bool:
	return s.state == FishingSession.State.WAITING and _since_move <= grace_steps


func on_arrive(s: FishingSession, fish: FishShadow, e: Dictionary) -> void:
	if s.state == FishingSession.State.WAITING and fish == s.sim.approacher:
		s.push_event(e)
		s.start_nibbling()
	else:
		s.sim.lose_interest(fish)


## Beklerken basılı tutmak yemi çeker (step); dürtmede erken (ilk forgive dokunuşta balık yalnızca irkilir), ısırmada
## VUR.
func press(s: FishingSession) -> void:
	match s.state:
		FishingSession.State.NIBBLING:
			var fish := s.sim.approacher
			s.early(fish != null and fish.startles < forgive)
		FishingSession.State.BITING:
			s.hook_fish()


func action_kind(s: FishingSession) -> String:
	match s.state:
		FishingSession.State.WAITING:
			return "jig"
		FishingSession.State.NIBBLING:
			return "wait"
		FishingSession.State.BITING:
			return "hook"
	return ""


func uses_bait() -> bool:
	return false


## Çekişme dikey: balık deliğin altında, uzaklığı yemin derinliği (en az fight_min_m).
func vertical() -> bool:
	return true


## Canavar (dalışlı balık: fight.stages; B4, Ak Sakal) yemi kapınca dibe dalar: çekişme dibin üstünden (rest), en az
## dive_min_m'den başlar (iki dalışın payları catch_m'nin üstünde kalsın; sığ delikte buzun altında uzaklaşır).
func fight_distance(s: FishingSession) -> float:
	if s.hooked_dives():
		return maxf(maxf(depth, rest), dive_min_m)
	return maxf(depth, fight_min_m)


func escape_margin(s: FishingSession) -> float:
	return escape_m + s.gear.escape_extra


## Yem bu adımda kımıldadı mı (çekiliyor ya da süzülüyor; sunum: delikte parıltı).
func moving() -> bool:
	return _since_move == 0


## Yem bir adım oynar: basılıysa çıkar (kesintisiz uzun basışla deliğin ağzına gelince atış biter), değilse dibin
## üstüne süzülür.
func _jig(s: FishingSession) -> void:
	var before := depth
	_held = _held + 1 if s.holding else 0
	if s.holding:
		depth -= up_speed * FishingSession.STEP
		if depth <= top_m:
			depth = top_m
			if _held >= home_hold_steps:
				s.retrieve(retrieve_steps, "home")
				return
	elif depth < rest:
		depth = minf(rest, depth + down_speed * FishingSession.STEP)
	if depth != before:
		_since_move = 0
	else:
		_since_move += 1
