class_name AmbientParticles
extends CPUParticles3D
## Gölün havası ve gecesi (Dalga 4): yağmur damlaları, ateşböcekleri ya da gündüz kelebekler (göl sevgisi); Buz Gölü'nde
## yağmurlu günde kar taneleri.
## Tek CPUParticles3D: tek çizim (iskelede 150 çizim sınırı); aynı anda tek tür. Kameranın baktığı yerin
## çevresinde: main her kare follow ile taşır. Parçacıklar dünyada kalır (local_coords kapalı): taşınınca
## düşen damla kaymaz. Görsel; oynanışı etkilemez.

## Türler: "" (yok), "rain", "fireflies", "butterflies", "snow".
const KINDS: Array[String] = ["", "rain", "fireflies", "butterflies", "snow"]
## Yağmur: damla sayısı, kutunun yarı boyu (m) ve yüksekliği, düşüş hızı (m/sn).
const RAIN_AMOUNT := 260
const RAIN_BOX := Vector3(11.0, 0.1, 9.0)
const RAIN_HEIGHT := 7.0
const RAIN_SPEED := 10.0
## Kar (Buz Gölü): tane sayısı, kutunun yarı boyu (m) ve yüksekliği, düşüş hızı (m/sn), tanenin boyu (m).
const SNOW_AMOUNT := 240
const SNOW_BOX := Vector3(11.0, 0.1, 9.0)
const SNOW_HEIGHT := 6.0
const SNOW_SPEED := 1.0
const SNOW_FLAKE := 0.075
## Ateşböceği: sayı, kutunun yarı boyu ve yerden yüksekliği (m).
const FIREFLY_AMOUNT := 28
const FIREFLY_BOX := Vector3(9.0, 0.5, 7.0)
const FIREFLY_HEIGHT := 0.9
## Kelebek: sayı, kutunun yarı boyu ve yerden yüksekliği (m), ömrü boyunca kanat çırpışı, kanadın yarı
## eni ve boyu (m), renkleri (her kelebek birini alır).
const BUTTERFLY_AMOUNT := 12
const BUTTERFLY_BOX := Vector3(8.0, 0.35, 6.0)
const BUTTERFLY_HEIGHT := 0.8
const BUTTERFLY_FLAPS := 16
const BUTTERFLY_WING := Vector2(0.16, 0.13)
const BUTTERFLY_COLORS: Array[Color] = [Color("#ffd54a"), Color("#fbf7ee"), Color("#ff9f43"), Color("#7ec8f2"),
		Color("#f7a8c8")]

var kind: String = ""
var _height: float = 0.0


func _init() -> void:
	local_coords = false
	emitting = false
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Türü değiştirir ("" kapatır). Aynı türde bir şey yapmaz (yağan yağmur baştan başlamasın).
func set_kind(value: String) -> void:
	if value == kind:
		return
	kind = value
	emitting = false
	match kind:
		"rain":
			_rain()
		"fireflies":
			_fireflies()
		"butterflies":
			_butterflies()
		"snow":
			_snow()
	visible = not kind.is_empty()
	if visible:
		restart()
		emitting = true


## Kelebeğe özgü ayarlar geri alınır (aynı düğüm türden türe geçer).
func _reset_butterfly() -> void:
	color_initial_ramp = null
	flatness = 0.0
	particle_flag_align_y = false


## Kameranın baktığı yer (yerin hizasında): parçacıklar onun çevresinde doğar.
func follow(point: Vector3) -> void:
	global_position = Vector3(point.x, point.y + _height, point.z)


func _rain() -> void:
	_reset_butterfly()
	_height = RAIN_HEIGHT
	amount = RAIN_AMOUNT
	lifetime = (RAIN_HEIGHT + 1.0) / RAIN_SPEED
	preprocess = lifetime
	explosiveness = 0.0
	randomness = 0.5
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = RAIN_BOX
	direction = Vector3(0.1, -1.0, 0.05)
	spread = 3.0
	gravity = Vector3.ZERO
	initial_velocity_min = RAIN_SPEED * 0.9
	initial_velocity_max = RAIN_SPEED * 1.1
	scale_amount_min = 0.8
	scale_amount_max = 1.2
	color_ramp = null
	var quad := QuadMesh.new()
	quad.size = Vector2(0.025, 0.5)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	material.albedo_color = Color(0.82, 0.88, 0.96, 0.45)
	material.disable_receive_shadows = true
	quad.material = material
	mesh = quad


## Kar taneleri: yavaşça, biraz yana kayarak düşen yumuşak beyaz noktalar (kamera hep yukarıdan bakar: tane ona döner).
func _snow() -> void:
	_reset_butterfly()
	_height = SNOW_HEIGHT
	amount = SNOW_AMOUNT
	lifetime = (SNOW_HEIGHT + 1.0) / SNOW_SPEED
	preprocess = lifetime
	explosiveness = 0.0
	randomness = 0.6
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = SNOW_BOX
	direction = Vector3(0.3, -1.0, 0.12)
	spread = 22.0
	gravity = Vector3.ZERO
	initial_velocity_min = SNOW_SPEED * 0.75
	initial_velocity_max = SNOW_SPEED * 1.25
	scale_amount_min = 0.6
	scale_amount_max = 1.35
	color_ramp = null
	var quad := QuadMesh.new()
	quad.size = Vector2(SNOW_FLAKE, SNOW_FLAKE)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.albedo_color = Color(0.97, 0.99, 1.0, 0.92)
	material.albedo_texture = _soft_dot()
	material.disable_receive_shadows = true
	quad.material = material
	mesh = quad


## Yumuşak kenarlı beyaz nokta (kar tanesinin dokusu; tür değişince bir kez kurulur).
static func _soft_dot() -> ImageTexture:
	var side := 32
	var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	var c := (side - 1) * 0.5
	for y in side:
		for x in side:
			var d := Vector2(x - c, y - c).length() / c
			image.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - smoothstep(0.35, 1.0, d), 0.0, 1.0)))
	return ImageTexture.create_from_image(image)


func _fireflies() -> void:
	_reset_butterfly()
	_height = FIREFLY_HEIGHT
	amount = FIREFLY_AMOUNT
	lifetime = 5.0
	preprocess = lifetime
	explosiveness = 0.0
	randomness = 0.8
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = FIREFLY_BOX
	direction = Vector3(1.0, 0.2, 0.0)
	spread = 180.0
	gravity = Vector3.ZERO
	initial_velocity_min = 0.08
	initial_velocity_max = 0.3
	scale_amount_min = 0.7
	scale_amount_max = 1.3
	# Yanıp söner: iki kez parlar.
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.15, 0.35, 0.5, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.15), Color(1, 1, 1, 0.9),
			Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	color_ramp = ramp
	var sphere := SphereMesh.new()
	sphere.radius = 0.04
	sphere.height = 0.08
	sphere.radial_segments = 8
	sphere.rings = 4
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	# Parlak (HDR): ortamın parlaması (glow) ateşböceğinin çevresini aydınlatır.
	material.albedo_color = Color(2.2, 2.4, 1.0, 1.0)
	material.disable_receive_shadows = true
	sphere.material = material
	mesh = sphere


## Kelebekler (gündüz, göl sevgisi 3'ten sonra): yavaşça dolaşan, kanat çırpan renkli kelebekler. Yatay uçar
## (flatness: suya dalmaz, göğe çıkmaz; yükseklikleri doğdukları kutudan), uçtuğu yöne döner (particle_flag_align_y:
## yatay uçuşta kanatlar yatay, kamera yukarıdan bakar); kanat çırpışı butterfly.gdshader'da (yerel eksende).
func _butterflies() -> void:
	_height = BUTTERFLY_HEIGHT
	amount = BUTTERFLY_AMOUNT
	lifetime = 7.0
	preprocess = lifetime
	explosiveness = 0.0
	randomness = 0.6
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = BUTTERFLY_BOX
	direction = Vector3(1.0, 0.0, 0.0)
	spread = 180.0
	flatness = 1.0
	particle_flag_align_y = true
	gravity = Vector3.ZERO
	initial_velocity_min = 0.25
	initial_velocity_max = 0.55
	scale_amount_min = 0.8
	scale_amount_max = 1.2
	# Her kelebek bir renk (sabit geçişli ramp: karışık renk çıkmaz); doğarken ve ölürken saydam.
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var offsets := PackedFloat32Array()
	var palette := PackedColorArray()
	for i in BUTTERFLY_COLORS.size():
		offsets.append(float(i) / BUTTERFLY_COLORS.size())
		palette.append(BUTTERFLY_COLORS[i])
	colors.offsets = offsets
	colors.colors = palette
	color_initial_ramp = colors
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.1, 0.9, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	color_ramp = fade
	mesh = _butterfly_mesh()


## Kelebeğin ağı: düz iki kanat (önde büyük, arkada küçük; beyaz: rengi parçacıktan) ve ince koyu gövde. Yerel
## y ileri (parçacık y'sini uçtuğu yöne çevirir), kanatlar ±x; malzeme kanadı çırpar (butterfly.gdshader).
static func _butterfly_mesh() -> ArrayMesh:
	var w := BUTTERFLY_WING
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	for side: float in [-1.0, 1.0]:
		var root := Vector3(0.0, 0.0, 0.0)
		var tip := Vector3(side * w.x, w.y, 0.0)
		var edge := Vector3(side * w.x * 0.95, -w.y * 0.15, 0.0)
		var tail := Vector3(side * w.x * 0.6, -w.y * 0.85, 0.0)
		for p: Vector3 in [root, tip, edge, root, edge, tail]:
			verts.append(p)
			colors.append(Color.WHITE)
	# Gövde kanatlardan sonra çizilir (saydam malzeme derinlik yazmaz): hep kanatların üstünde görünür.
	var body := Color(0.22, 0.15, 0.1)
	var half := w.x * 0.08
	for p: Vector3 in [Vector3(-half, w.y * 0.5, 0.0), Vector3(half, w.y * 0.5, 0.0), Vector3(half, -w.y * 0.6, 0.0),
			Vector3(-half, w.y * 0.5, 0.0), Vector3(half, -w.y * 0.6, 0.0), Vector3(-half, -w.y * 0.6, 0.0)]:
		verts.append(p)
		colors.append(body)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := ShaderMaterial.new()
	material.shader = load("res://scenes/fx/butterfly.gdshader")
	material.set_shader_parameter("flaps", float(BUTTERFLY_FLAPS))
	mesh.surface_set_material(0, material)
	return mesh
