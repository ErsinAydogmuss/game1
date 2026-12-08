class_name IceHoles
extends RefCounted
## Buz tekniğinin delikleri (Buz Gölü, docs/gdd.md §10.10). En çok max delik açık durur; yenisi açılınca en eskisi
## donar. Delikler kayda yazılmaz (yeniden açmak kolay: burgu ~1 sn). Saf: göl parametre, sayılar rules.json
## techniques.ice.holes'tan (IceTechnique kurar).

## Açık deliklerin en çok sayısı.
var max_holes: int = 3
## Balıkçı deliğin bu kadar yakınındaysa yemi indirir (m).
var reach_m: float = 1.3
## Delikler arası en az uzaklık; bir deliğin bu kadar yakınına dokunmak o deliğe dokunmaktır (m).
var spacing_m: float = 1.6
## Delik en az bu kadar derin suya ve kıyıdan bu kadar içeriye açılır (m).
var min_depth_m: float = 1.5
var shore_m: float = 0.8
## Balıkçı deliği bu kadar önünde açar ve deliğin bu kadar yanında durur (m).
var offset_m: float = 0.75
## Burgunun deliği açma süresi (adım).
var drill_steps: int = 72
## Açık delikler, en eskisi başta (dünya x/z).
var points: Array[Vector2] = []


func _init(rig: TechniqueRules = null) -> void:
	if rig == null:
		return
	max_holes = maxi(1, int(rig.num("holes.max", max_holes)))
	reach_m = rig.num("holes.reach_m", reach_m)
	spacing_m = rig.num("holes.spacing_m", spacing_m)
	min_depth_m = rig.num("holes.min_depth_m", min_depth_m)
	shore_m = rig.num("holes.shore_m", shore_m)
	offset_m = rig.num("holes.offset_m", offset_m)
	drill_steps = maxi(1, rig.steps("holes.drill_s", 1.2))


## p'ye delik açılır mı? Döner: "" (evet), "land" (buzun dışı: kıyı, kar), "shallow" (su sığ ya da kıyıya çok
## yakın; buz orada kalın). Başka bir deliğin yakınına dokunmak o deliğe dokunmaktır (hit): burada sorulmaz.
static func why_not(lake: LakeShape, p: Vector2, min_depth: float, shore: float) -> String:
	if not lake.is_water(p):
		return "land"
	if lake.shore_distance(p) < shore or not lake.is_deep(p, min_depth):
		return "shallow"
	return ""


func reason(lake: LakeShape, p: Vector2) -> String:
	return why_not(lake, p, min_depth_m, shore_m)


## p'ye dokunulan delik (spacing_m içinde en yakını), yoksa -1.
func hit(p: Vector2) -> int:
	return _nearest(p, spacing_m)


## Balıkçının yemi indirebileceği delik (reach_m içinde en yakını), yoksa -1.
func near(angler: Vector2) -> int:
	return _nearest(angler, reach_m)


## Delik açar (yerinde zaten bir delik varsa açmaz: o delik). Fazlası en eskisini dondurur. Döner: donan deliğin
## yeri (donan yoksa Dice.NO_POINT).
func drill(p: Vector2) -> Vector2:
	if hit(p) >= 0:
		return Dice.NO_POINT
	points.append(p)
	if points.size() > max_holes:
		return points.pop_front()
	return Dice.NO_POINT


## Balıkçının önünde açılacak deliğin yeri: önündeki noktadan (offset_m) başlayıp 20°'lik adımlarla iki yana
## bakar (arkaya kadar); delik açılabilen ilk yön. Yoksa Dice.NO_POINT.
func spot_ahead(lake: LakeShape, angler: Vector2, facing: Vector2) -> Vector2:
	var dir := facing.normalized() if facing.length_squared() > 0.0001 else Vector2(0.0, -1.0)
	for k in 19:
		var angle := deg_to_rad(20.0 * ((k + 1) >> 1)) * (1.0 if k % 2 == 1 else -1.0)
		var p := angler + dir.rotated(angle) * offset_m
		if reason(lake, p).is_empty() and hit(p) < 0:
			return p
	return Dice.NO_POINT


## Deliği açmak (ya da yemi indirmek) için balıkçının duracağı yer: deliğin offset_m yanında, from tarafında
## (yürünebilen buzda; değilse çevresinde ilk yürünebilen yer).
static func stand_for(lake: LakeShape, hole: Vector2, from: Vector2, offset: float) -> Vector2:
	var away := from - hole
	var dir := away.normalized() if away.length_squared() > 0.0001 else Vector2(0.0, 1.0)
	for k in 19:
		var angle := deg_to_rad(20.0 * ((k + 1) >> 1)) * (1.0 if k % 2 == 1 else -1.0)
		var p := hole + dir.rotated(angle) * offset
		if lake.is_walkable(p):
			return p
	return hole + dir * offset


func clear() -> void:
	points.clear()


func _nearest(p: Vector2, radius: float) -> int:
	var best := -1
	var best_d := radius
	for i in points.size():
		var d := points[i].distance_to(p)
		if d <= best_d:
			best = i
			best_d = d
	return best
