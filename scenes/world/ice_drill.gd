class_name IceDrill
extends Node3D
## El burgusu (Buz Gölü; Dede'nin hediyesi): delik açılırken deliğin yerinde dikilir, döner ve buza gömülür;
## dibinden kar ve buz kırıntısı saçılır. Kodla tek ağ (şaft, T kol, kırmızı tutamaklar, sarmal bıçak) ve tek
## CPUParticles3D (kırıntı; tek çizim). Süre _process(delta) toplamıyla; açılış ısındırması (ShaderWarmup) gizli
## düğümün malzemelerini de çizer.

## Burgunun boyu ve gömülme derinliği (m).
const LENGTH := 1.05
const SINK := 0.3
## Dönüş hızı (tur/sn).
const SPIN := 2.2
const SHAFT := Color("#9aa3ad")
const HANDLE := Color("#2a2d33")
const GRIP := Color("#d42b2b")
const BLADE := Color("#e3e9ef")

var _body: Node3D
var _chips: CPUParticles3D
var _time: float = 0.0
var _duration: float = 0.0


func _ready() -> void:
	_body = Node3D.new()
	_body.name = "Auger"
	add_child(_body)
	var batch := MeshBatch.new()
	# Gerçeğinden kalın: oyunun kamerasından seçilsin.
	batch.cylinder(0.032, 0.032, LENGTH, Vector3(0, LENGTH * 0.5, 0), SHAFT, 6)
	# T kol ve iki tutamak.
	batch.box(Vector3(0.5, 0.055, 0.055), Vector3(0, LENGTH, 0), HANDLE)
	for side: float in [-1.0, 1.0]:
		batch.cylinder(0.04, 0.04, 0.16, Vector3(side * 0.24, LENGTH + 0.06, 0), GRIP, 6)
	# Sarmal bıçak: dipte yukarı dönerek çıkan eğik levhalar.
	for i in 6:
		var angle := TAU * i / 4.0
		var y := 0.05 + 0.065 * i
		batch.box(Vector3(0.16, 0.016, 0.07), Vector3(cos(angle) * 0.07, y, sin(angle) * 0.07), BLADE,
				Vector3(0.0, -angle, deg_to_rad(18.0)))
	var mesh := batch.build(_body, "Mesh")
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_chips = CPUParticles3D.new()
	_chips.name = "Chips"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.045, 0.045)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Buz kırıntısı hafif mavi: karın beyazında da seçilir.
	material.albedo_color = Color("#bfe2f4")
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad.material = material
	_chips.mesh = quad
	_chips.amount = 28
	_chips.lifetime = 0.55
	_chips.emitting = false
	_chips.local_coords = false
	_chips.direction = Vector3.UP
	_chips.spread = 70.0
	_chips.initial_velocity_min = 0.9
	_chips.initial_velocity_max = 1.8
	_chips.gravity = Vector3(0, -7.0, 0)
	_chips.scale_amount_min = 0.6
	_chips.scale_amount_max = 1.4
	_chips.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_chips.emission_sphere_radius = 0.08
	_chips.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_chips)
	visible = false


## at'te seconds sn sürecek delme başlar.
func start(at: Vector3, seconds: float) -> void:
	position = at
	_time = 0.0
	_duration = maxf(seconds, 0.05)
	_body.position = Vector3.ZERO
	visible = true
	_chips.position = Vector3(0, 0.02, 0)
	_chips.emitting = true


## Delme biter ya da yarıda kalır: burgu kalkar (kırıntının son parçaları düşer).
func stop() -> void:
	_chips.emitting = false
	_body.visible = false
	_duration = 0.0
	_time = 0.0


func is_drilling() -> bool:
	return _duration > 0.0


## Delmenin ilerlemesi (0..1).
func progress() -> float:
	return clampf(_time / _duration, 0.0, 1.0) if _duration > 0.0 else 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	if _duration <= 0.0:
		# Kırıntılar düşene kadar görünür, sonra gizlenir.
		_time += delta
		if _time > _chips.lifetime + 0.1:
			visible = false
			_body.visible = true
		return
	_time += delta
	_body.visible = true
	_body.rotation.y = -TAU * SPIN * _time
	_body.position.y = -SINK * smoothstep(0.0, 1.0, progress())
	if _time >= _duration:
		stop()
