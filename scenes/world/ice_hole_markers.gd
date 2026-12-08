class_name IceHoleMarkers
extends Node3D
## Buz Gölü'nün açık delikleri (IceHoles.points): buzda koyu, yuvarlak bir su; çevresinde buzun mavi kenarı ve
## burgunun saçtığı düzensiz kar ve buz kırıntısı halkası. Bütün delikler tek ağ, tek malzeme (tek çizim, gölgesiz);
## ağ yalnızca delikler değişince yeniden kurulur (sync). Kırıntının biçimi deliğin yerinden (her delik kendi
## biçiminde, yeniden kurulunca aynı).

## Suyun, kenarın ve kırıntının yarıçapı (m; delik gerçeğinden biraz iri: telefonda seçilsin).
const WATER := 0.19
const RIM := 0.25
const CHIPS := 0.36
const CHIPS_JAG := 0.1
const SEGMENTS := 18
## Buzun üstündeki yükseklikler (halkalar Ripples.Y 0,025'te, bunların üstünde).
const Y_CHIPS := 0.006
const Y_RIM := 0.01
const Y_WATER := 0.014
const CHIP_COLOR := Color("#f2f7fb")
const RIM_COLOR := Color("#8fc9df")
const WATER_EDGE := Color("#1a5469")
const WATER_DEEP := Color("#0a2733")

var _node: MeshInstance3D
var _shown: Array[Vector2] = []


func _ready() -> void:
	_node = MeshInstance3D.new()
	_node.name = "Holes"
	_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_node.material_override = MeshBatch.vertex_material()
	add_child(_node)


## Deliklerin yeri değiştiyse ağ yeniden kurulur.
func sync(points: Array[Vector2]) -> void:
	if points == _shown:
		return
	_shown = points.duplicate()
	if _shown.is_empty():
		_node.mesh = null
		return
	var batch := MeshBatch.new()
	for p in _shown:
		_hole(batch, p)
	_node.mesh = batch.mesh()


## Görünen delik sayısı (bot).
func count() -> int:
	return _shown.size()


func _hole(batch: MeshBatch, p: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(p.x * 100.0), roundi(p.y * 100.0)))
	var jag := PackedFloat32Array()
	for i in SEGMENTS:
		jag.append(rng.randf_range(0.0, CHIPS_JAG))
	var chips := PackedVector3Array()
	var rim := PackedVector3Array()
	var edge := PackedVector3Array()
	var deep := PackedVector3Array()
	for i in SEGMENTS:
		var j := (i + 1) % SEGMENTS
		var a := TAU * i / SEGMENTS
		var b := TAU * (i + 1) / SEGMENTS
		_ring(chips, p, a, b, RIM - 0.02, CHIPS + jag[i], CHIPS + jag[j], Y_CHIPS)
		_ring(rim, p, a, b, WATER - 0.01, RIM, RIM, Y_RIM)
		_fan(edge, p, a, b, WATER, Y_WATER)
		_fan(deep, p, a, b, WATER * 0.62, Y_WATER + 0.002)
	batch.triangles(chips, CHIP_COLOR)
	batch.triangles(rim, RIM_COLOR)
	batch.triangles(edge, WATER_EDGE)
	batch.triangles(deep, WATER_DEEP)


## Yukarı bakan üçgen dilimi (merkez, a, b; Godot'nun ön yüzü yukarıdan saat yönü).
static func _fan(out: PackedVector3Array, p: Vector2, a: float, b: float, r: float, y: float) -> void:
	out.append(Vector3(p.x, y, p.y))
	out.append(_at(p, a, r, y))
	out.append(_at(p, b, r, y))


## Yukarı bakan halka dilimi: iç yarıçap inner, dış yarıçap a'da outer_a, b'de outer_b.
static func _ring(out: PackedVector3Array, p: Vector2, a: float, b: float, inner: float, outer_a: float,
		outer_b: float, y: float) -> void:
	var ia := _at(p, a, inner, y)
	var ib := _at(p, b, inner, y)
	var oa := _at(p, a, outer_a, y)
	var ob := _at(p, b, outer_b, y)
	out.append_array([ia, oa, ob, ia, ob, ib])


static func _at(p: Vector2, angle: float, r: float, y: float) -> Vector3:
	return Vector3(p.x + cos(angle) * r, y, p.y + sin(angle) * r)
