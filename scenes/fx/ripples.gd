class_name Ripples
extends Node3D
## Suda büyüyüp solan halkalar (şamandıra düşünce, dürtmede, ısırmada, balık çırpınınca).
## Süreler _process(delta) toplamıyla ölçülür (video kaydında da doğru akar). Göl ve veri dokusu
## verilirse (set_lake) halkanın karaya düşen parçası çizilmez.
## Halkalar havuzdan: biten halkanın düğümü ve malzemesi gizlenip yeniden kullanılır. Her halkada yeni düğüm ve
## malzeme kurmak ekran kartında yeni tampon demekti (Efsanevi gölgenin izi saniyede üç halka; Kazı'da böyle
## kurulup silinen nesneler telefonun ekran kartı sürücüsünü belleksiz bırakıyordu: docs/performans-notlari.md §3.3).

const Y := 0.025
## Havuzda bekleyen en çok düğüm (fazlası silinir).
const POOL_MAX := 24
## Donmuş gölde halka yalnızca bir deliğin içinde: deliğin bu kadar yakınındaki halka deliğin ortasına
## taşınır ve en çok HOLE_RING yarıçapa büyür (m); deliksiz yerdeki halka çizilmez (buzun altı).
const HOLE_SNAP := 0.6
const HOLE_RING := 0.2

var _shader: Shader
var _mesh: PlaneMesh
## Her biri: { node, age, duration }.
var _live: Array[Dictionary] = []
## Gizli, yeniden kullanılacak halkalar.
var _pool: Array[MeshInstance3D] = []
## Kıyıda solma: göl ve veri dokusu (set_lake; yoksa solmaz).
var _lake: LakeShape
var _lake_texture: Texture2D
## Donmuş göl (Buz Gölü): açık deliklerin yeri (main verir; IceHoles.points); null değilse halkalar yalnızca
## deliklerde.
var holes: Variant = null


func _ready() -> void:
	_shader = load("res://scenes/fx/ripple.gdshader")
	_mesh = PlaneMesh.new()
	_mesh.size = Vector2.ONE


## Halkalar karada çizilmesin (LakeTexture.apply_shore): göl ve onun veri dokusu.
func set_lake(lake: LakeShape, texture: Texture2D) -> void:
	_lake = lake
	_lake_texture = texture
	for node: MeshInstance3D in _pool:
		LakeTexture.apply_shore(node.material_override as ShaderMaterial, lake, texture)
	for r in _live:
		LakeTexture.apply_shore((r["node"] as MeshInstance3D).material_override as ShaderMaterial, lake, texture)


## p noktasında radius (m) yarıçapa büyüyen, duration sn süren bir halka.
func spawn(p: Vector2, radius: float, duration: float, color: Color = Color(1, 1, 1, 0.85), thickness: float = 0.1) -> void:
	if holes != null:
		var hole := _hole_near(p)
		if not Dice.is_point(hole):
			return
		p = hole
		radius = minf(radius, HOLE_RING)
		thickness = minf(thickness, 0.08)
	var node: MeshInstance3D = _pool.pop_back() if not _pool.is_empty() else _make()
	var material := node.material_override as ShaderMaterial
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("thickness", thickness)
	material.set_shader_parameter("progress", 0.0)
	node.position = Vector3(p.x, Y, p.y)
	node.scale = Vector3(radius * 2.0, 1.0, radius * 2.0)
	node.visible = true
	_live.append({ "node": node, "age": 0.0, "duration": maxf(duration, 0.05) })


## p'nin HOLE_SNAP yakınındaki en yakın delik (yoksa Dice.NO_POINT).
func _hole_near(p: Vector2) -> Vector2:
	var best := Dice.NO_POINT
	var best_d := HOLE_SNAP
	for h: Vector2 in (holes as Array):
		var d := h.distance_to(p)
		if d <= best_d:
			best = h
			best_d = d
	return best


## Görünen ya da havuzdaki halka sayısı (test).
func live_count() -> int:
	return _live.size()


func pool_count() -> int:
	return _pool.size()


func _make() -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = _mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = _shader
	material.render_priority = 2
	if _lake != null:
		LakeTexture.apply_shore(material, _lake, _lake_texture)
	node.material_override = material
	add_child(node)
	return node


func _process(delta: float) -> void:
	for i in range(_live.size() - 1, -1, -1):
		var r := _live[i]
		r["age"] = float(r["age"]) + delta
		var t := float(r["age"]) / float(r["duration"])
		var node: MeshInstance3D = r["node"]
		if t >= 1.0:
			_live.remove_at(i)
			if _pool.size() < POOL_MAX:
				node.visible = false
				_pool.append(node)
			else:
				node.queue_free()
			continue
		(node.material_override as ShaderMaterial).set_shader_parameter("progress", t)
