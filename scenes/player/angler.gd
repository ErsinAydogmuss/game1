class_name Angler
extends Node3D
## Balıkçı: göl düzleminde 2B yürür; karada ve iskelede durabilir, suya giremez (kıyıda durur).
## Görünüm AnglerBody (kız KayKit Rogue, oğlan Knight: character) ya da yedek ToyAngler; olta (RodModel) elin yuvasında.
## Gövde oyun sürerken değişebilir (set_body: karakter seçimi, dolap); olta yeni gövdenin eline geçer.
## Kıyafet (set_outfit; Dalga 5): şapka ve yelek gövdede, olta kaplaması RodModel'de; gövde ya da olta
## değişince yeniden giyilir.
## Sunum her kare pose / tension verir (free, hold, reel); atış, gösterme ve sevinç tek seferlik.
## Kare başı hareket _process'te (Tween yok).

## Yürüme bitti (hedefe vardı ya da kıyıda durdu).
signal arrived

const SPEED := 2.4
const TURN := 10.0
## Kıyıda bu kadar geride durur (gövde suya taşmasın).
const BODY := 0.22
## Kapalı çitin önünde durulan pay (m): gövde çitin tahtasına girmesin.
const GATE_CLEAR := 0.4
## Serbestken olta gövdeye göre dik taşınır (elin sarkan açısı oltayı suya batırmasın):
## oltanın ucu gövdenin önüne ve yukarısına.
const CARRY_DIR := Vector3(0.12, 0.9, -0.42)
## Balığı gösterirken olta gizlenir (sn).
const SHOW_TIME := 1.6
## Dokunma (dolap; Dalga 5): ayaktan başa çizgiye ekranda bu kadar (viewport yüksekliği 1080'e göre piksel).
const TOUCH_PX := 44.0
## Uzun bir karede (takılma) yürüme en çok bu kadarlık parçalarla işlenir: adım engelin
## (Dede) içinden atlamasın.
const MOVE_STEP := 0.05

## true ise KayKit modeli olsa bile kodla kurulan model kullanılır (testler, karşılaştırma).
static var force_toy: bool = false

var lake: LakeShape
## Durulan yerin yüksekliği (LakeScene.stand_height).
var height_at: Callable
## Girilemeyen daireler (iskelede oturan Dede): Vector3(x, z, yarıçap). Balıkçı çevresinden kayar.
var blockers: Array[Vector3] = []
## Adım atılabilir mi (from, to) -> bool: kapalı çitler (main verir: ShorePath.crosses_closed_gate).
## Verilmezse her yürünebilir adım serbest.
var can_step: Callable
var facing := Vector2(0.0, -1.0)
## Duruş: free (serbest), hold (olta suda), reel (çekişme).
var pose: String = "free"
## Çekişmede gerilim (0..1+): olta bükülür, balıkçı geriye yaslanır.
var tension: float = 0.0
var rod: RodModel
## Balıkçının görünüşü (SaveData.CHARACTERS: girl, boy); ağaca eklenmeden önce ya da set_body ile.
var character: String = "girl"
## Giyilen kıyafet (Outfits.look: yuva → OutfitRules satırı); set_outfit ile.
var outfit: Dictionary = {}
## Dipte olta sehpada (RodStand): eldeki olta gizlenir, eller serbest.
var rod_on_stand: bool = false
## Açılış filminde olta henüz elde değil (Dede'nin hediyesi, StoryFilm): gizli.
var rod_hidden: bool = false

var _body: Node3D
var _target := Vector2.ZERO
var _walking: bool = false
## Kıyı yolu (ShorePath.route): sıradaki noktalar ve varılamayan nokta sayısı.
var _path := PackedVector2Array()
var _path_index: int = 0
var _misses: int = 0
## 1 = olta dik taşınıyor, 0 = elde (atış, bekleme, çekme).
var _carry: float = 1.0
var _cast_time: float = -1.0
var _show_time: float = -1.0
var _speed: float = 0.0
var _y: float = 0.0
var _synced_carry: bool = false


func _ready() -> void:
	rod = RodModel.new()
	rod.name = "Rod"
	_add_body()


## Gövdeyi değiştirir (karakter seçimi, dolap): eski gövde gider, olta ve tutuşu yeni gövdenin eline geçer.
func set_body(kind: String) -> void:
	if kind == character:
		return
	character = kind
	if _body == null:
		return
	var held := rod.transform
	rod.get_parent().remove_child(rod)
	var skeleton := _body.find_child("Skeleton3D", true, false) as Skeleton3D
	if skeleton != null and skeleton.skeleton_updated.is_connected(_apply_carry):
		skeleton.skeleton_updated.disconnect(_apply_carry)
	_synced_carry = false
	remove_child(_body)
	_body.queue_free()
	_add_body()
	rod.transform = held


## Kıyafeti giyer (Outfits.look): şapka ve yelek gövdede (yedek gövdede yok), olta kaplaması değiştiyse olta
## aynı kamışla yeniden kurulur.
func set_outfit(look: Dictionary) -> void:
	outfit = look
	if _body != null and _body.has_method("set_outfit"):
		_body.call("set_outfit", look.get("hat", {}), look.get("vest", {}))
	if rod != null and rod.skin != rod_skin():
		_rebuild_rod(rod.style, rod.gear_id, rod.reel_id)


## Olta kaplaması (kıyafetin rod satırı: { color, band }; varsayılan kamışta boş).
func rod_skin() -> Dictionary:
	return skin_of(outfit.get("rod", {}))


## Kıyafetin olta satırından kaplama (başlangıç kaplaması, yani kamışın kendi rengi, boş).
static func skin_of(item: Dictionary) -> Dictionary:
	if item.is_empty() or str(item.get("unlock", "start")) == "start" or str(item.get("color", "")).is_empty():
		return {}
	return { "color": str(item["color"]), "band": str(item.get("band", item["color"])) }


func _add_body() -> void:
	if AnglerBody.available(character) and not force_toy:
		var body := AnglerBody.new()
		body.look = character
		_body = body
	else:
		_body = ToyAngler.new()
	_body.name = "Body"
	add_child(_body)
	(_body.get("rod_mount") as Node3D).add_child(rod)
	if not outfit.is_empty() and _body.has_method("set_outfit"):
		_body.call("set_outfit", outfit.get("hat", {}), outfit.get("vest", {}))
	# Taşınan oltanın yönü, el yuvası kemikten güncellendikten sonra verilir (bir kare geride
	# kalıp yürürken titremesin). Kodla kurulan modelde iskelet yok: _process'te verilir.
	var skeleton := _body.find_child("Skeleton3D", true, false) as Skeleton3D
	if skeleton != null:
		skeleton.skeleton_updated.connect(_apply_carry)
		_synced_carry = true


func pos2() -> Vector2:
	return Vector2(position.x, position.z)


## Elindeki kamış: tekniği, kamışın ve makaranın kimliği (görünüşü RodModel.LOOKS ve REEL_LOOKS'tan;
## bilinmeyen kamışta tekniğin ilki). Biri değiştiyse olta yeniden kurulur.
func set_rod(technique: String, rod_id: String = "", reel_id: String = "") -> void:
	if rod != null and rod.style == technique and rod.gear_id == rod_id and rod.reel_id == reel_id \
			and rod.skin == rod_skin():
		return
	_rebuild_rod(technique, rod_id, reel_id)


func _rebuild_rod(technique: String, rod_id: String, reel_id: String) -> void:
	var mount := rod.get_parent() as Node3D
	var old_transform := rod.transform
	mount.remove_child(rod)
	rod.queue_free()
	rod = RodModel.new()
	rod.name = "Rod"
	rod.style = technique
	rod.gear_id = rod_id
	rod.reel_id = reel_id
	rod.skin = rod_skin()
	mount.add_child(rod)
	rod.transform = old_transform


## Ekrandaki bir nokta balıkçının gövdesinin üstünde mi (dizden başa çizgiye yakın; dolap)?
func hit(view: Camera3D, screen: Vector2) -> bool:
	if not is_visible_in_tree() or view == null:
		return false
	var low := global_position + Vector3(0.0, 0.35, 0.0)
	var high := global_position + Vector3(0.0, 1.25, 0.0)
	if view.is_position_behind(low) or view.is_position_behind(high):
		return false
	var pad := TOUCH_PX * view.get_viewport().get_visible_rect().size.y / 1080.0
	var a := view.unproject_position(low)
	var b := view.unproject_position(high)
	return Geometry2D.get_closest_point_to_segment(screen, a, b).distance_to(screen) <= pad


## KayKit modeli mi kullanılıyor?
func is_rigged() -> bool:
	return _body is AnglerBody


## Anında yerleştirir (sahne açılışı).
func place(p: Vector2) -> void:
	_y = _height(p)
	position = Vector3(p.x, _y, p.y)
	_walking = false


## Düz bir çizgide yürür; önü su olursa kıyıda durur.
func walk_to(p: Vector2) -> void:
	walk_path(PackedVector2Array([p]))


## Yolu izler (ShorePath.route): noktalara sırayla düz yürür. Bir noktaya varamazsa (engel) bir
## sonrakine geçer; üst üste iki kez varamazsa durur.
func walk_path(points: PackedVector2Array) -> void:
	_path = points
	_path_index = 0
	_misses = 0
	if points.is_empty():
		stop()
		return
	_target = points[0]
	_walking = true


func stop() -> void:
	_path = PackedVector2Array()
	if _walking:
		_walking = false
		arrived.emit()


## Yolun kalan noktaları (bot ve testler).
func path_left() -> PackedVector2Array:
	return _path.slice(_path_index)


func is_walking() -> bool:
	return _walking


## Klavyeyle ya da yürüme halkasıyla bir adım (dir: dünya xz yönü, uzunluğu 0..1: hız ve adımın
## canlandırması onunla orantılı).
func step_dir(dir: Vector2, delta: float) -> void:
	if dir.length_squared() < 0.0001:
		return
	_walking = false
	var left := delta
	var moved := false
	while left > 0.0:
		var dt := minf(left, MOVE_STEP)
		left -= dt
		if not _move(dir.normalized() * minf(dir.length(), 1.0), SPEED * dt):
			break
		moved = true
	if moved:
		# Az itilen yürüme halkasında yavaş yürür (adımı da yavaş).
		_speed = SPEED * minf(dir.length(), 1.0)


func face(dir: Vector2) -> void:
	if dir.length_squared() > 0.0001:
		facing = dir.normalized()


## O yöne hemen döner (hızlı geçişte ekran karanlıkken; dönüş görünmesin).
func face_now(dir: Vector2) -> void:
	face(dir)
	rotation.y = atan2(-facing.x, -facing.y)


func rod_tip() -> Vector3:
	return rod.tip.global_position


## Elin dünyadaki yeri (yakalanan balık burada tutulur).
func hand_point() -> Vector3:
	return _body.call("hand_point")


func play_cast() -> void:
	_cast_time = 0.0
	_carry = 0.0
	_body.call("play_cast")


## Balığı havaya kaldırıp gösterir (olta kısa süre gizlenir).
func show_fish() -> void:
	_show_time = 0.0
	_body.call("show_fish")


func cheer() -> void:
	_show_time = 0.0
	_body.call("cheer")


func _process(delta: float) -> void:
	var moved := false
	var left := delta
	while _walking and left > 0.0:
		var dt := minf(left, MOVE_STEP)
		left -= dt
		var to := _target - pos2()
		var d := to.length()
		var last := _path_index >= _path.size() - 1
		if d < (0.05 if last else 0.15):
			_next_point()
		elif _move(to / d, minf(SPEED * dt, d)):
			moved = true
			_misses = 0
		else:
			_misses += 1
			if last or _misses >= 2:
				stop()
			else:
				_next_point()
	_speed = move_toward(_speed, SPEED if moved else 0.0, delta * (30.0 if moved else 8.0))
	var p := pos2()
	_y = move_toward(_y, _height(p), delta * 2.5)
	position = Vector3(p.x, _y, p.y)
	var want := atan2(-facing.x, -facing.y)
	rotation.y = lerp_angle(rotation.y, want, minf(1.0, delta * TURN))
	rod.bend = clampf(tension, 0.0, 1.2) if pose == "reel" else 0.0
	_body.call("animate", delta, _speed, pose, tension)
	_update_rod(delta)


## Yolun sıradaki noktası; yol bittiyse durur.
func _next_point() -> void:
	_path_index += 1
	if _path_index >= _path.size():
		stop()
	else:
		_target = _path[_path_index]


## Oltanın duruşu: serbestken gövdeye göre dik (yumuşak geçişle), atışta ve olta sudayken elde.
func _update_rod(delta: float) -> void:
	if _cast_time >= 0.0:
		_cast_time += delta
		if _cast_time > 0.6:
			_cast_time = -1.0
	if _show_time >= 0.0:
		_show_time += delta
		if _show_time > SHOW_TIME:
			_show_time = -1.0
	rod.visible = _show_time < 0.0 and not rod_on_stand and not rod_hidden
	var free := pose == "free" and _cast_time < 0.0
	_carry = move_toward(_carry, 1.0 if free else 0.0, delta * 4.0)
	if not _synced_carry:
		_apply_carry()


## Serbestken olta gövdeye göre dik (yumuşak geçişle), atışta ve olta sudayken elde.
func _apply_carry() -> void:
	# Sahne silinirken (göl değişti: sahne baştan kurulur) iskelet son bir kez güncellenebilir: ağaçta değilken dokunma.
	if not is_inside_tree():
		return
	if _carry <= 0.0:
		rod.transform = Transform3D.IDENTITY
		return
	var mount := (rod.get_parent() as Node3D).global_basis.orthonormalized()
	var carry := (global_basis * Basis.looking_at(CARRY_DIR.normalized(), Vector3.UP)).orthonormalized()
	var t := smoothstep(0.0, 1.0, _carry)
	rod.global_basis = Basis(mount.get_rotation_quaternion().slerp(carry.get_rotation_quaternion(), t))


## Bir adım; yer yürünebilir değilse ya da engel tam karşıdaysa false.
func _move(dir: Vector2, length: float) -> bool:
	face(dir)
	var step := avoid(blockers, pos2(), dir * length)
	if step == Vector2.ZERO:
		return false
	face(step)
	var next := pos2() + step
	var ahead := next + step.normalized() * BODY
	if not lake.is_walkable(next) or not lake.is_walkable(ahead):
		return false
	if not _gate_free(step):
		# Kapalı çite çapraz yürüyen çit boyunca kayar (dik gelen durur): halkayla yürürken takılmasın.
		var slide := Vector2.ZERO
		for along: Vector2 in [Vector2(step.x, 0.0), Vector2(0.0, step.y)]:
			if along.length() > maxf(slide.length(), step.length() * 0.3) and _gate_free(along) \
					and lake.is_walkable(pos2() + along) and lake.is_walkable(pos2() + along + along.normalized() * BODY):
				slide = along
		if slide == Vector2.ZERO:
			return false
		face(slide)
		next = pos2() + slide
	position.x = next.x
	position.z = next.y
	return true


## Bu adım (çitin önündeki payıyla) kapalı bir çiti kesmiyor mu (can_step; main verir)?
func _gate_free(step: Vector2) -> bool:
	if not can_step.is_valid() or step == Vector2.ZERO:
		return true
	return bool(can_step.call(pos2(), pos2() + step + step.normalized() * GATE_CLEAR))


## Engelden kaçınma: from'dan step kadarlık adım bir engelin içine (gövde payıyla) giriyorsa
## adımın engele doğru bileşeni atılır; balıkçı engelin çevresinden kayar (Dede'nin yanından
## geçip karaya yürür). Neredeyse tam karşıdan geliyorsa Vector2.ZERO (durur). Engelden
## uzaklaşan adım hep serbest: balıkçı bir engelin içinde kalırsa takılmaz.
static func avoid(list: Array[Vector3], from: Vector2, step: Vector2) -> Vector2:
	var out := step
	for b in list:
		var center := Vector2(b.x, b.y)
		var d := (from + out).distance_to(center)
		if d >= b.z + BODY or d >= from.distance_to(center):
			continue
		var normal := (from - center).normalized()
		out -= normal * out.dot(normal)
		if out.length() < step.length() * 0.2:
			return Vector2.ZERO
	return out


func _height(p: Vector2) -> float:
	return float(height_at.call(p)) if height_at.is_valid() else 0.0
