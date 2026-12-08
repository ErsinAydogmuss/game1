class_name InputRouter
extends Node
## Dokunma, fare ve klavye girdisini oyuna çevirir.
## - Olta suda değilken: karaya ya da iskeleye dokun → oraya yürü (kıyıda durur);
##   suya dokun → oraya at (main menzil dışındaysa önce yaklaştırır).
## - Olta sudayken ekranın her yeri eylem düğmesidir: parmak değdiği an action_pressed,
##   son parmak kalkınca action_released (çekişmede basılı tutunca sarılır).
## - Olta suda değilken dünyadaki bir hedefe dokun (Dede, Nine'nin dükkânı) → target_tapped(kimlik).
## - Sol alttaki yürüme halkası (TouchJoystick): halkada başlayan dokunuşu kendisi alır, buraya gelmez;
##   yönü klavyenin yürümesi gibi kameraya göre (world_dir).
## - Mac: tıkla (yürü, at), WASD / oklar (yürü), Space (eylem; basılıyken sar).
## "modal" grubundaki görünür paneller (ayarlar, balık kartı) açıkken dokunuşlar oyuna geçmez.
## Ekrandaki TouchButton'lar dokunuşu kendileri alır (set_input_as_handled), buraya gelmez.

signal walk_requested(target: Vector2)
signal cast_requested(target: Vector2)
signal action_pressed
signal action_released
## Klavyeyle yürüme yönü (dünya xz, uzunluğu 0..1).
signal walk_step(direction: Vector2)
## Dünyadaki bir hedefe (Dede, Nine'nin dükkânı) dokunuldu (olta suda değilken).
signal target_tapped(id: String)

## Fareyle basılı tutulan "parmak", Space tuşu ve HUD'daki eylem düğmesi. Hepsi aynı listede:
## sarma, son parmak (ya da tuş, düğme) kalkınca biter.
const MOUSE_POINTER := -2
const KEY_POINTER := -3
const BUTTON_POINTER := -4

## Ekran noktası → göl düzlemi (Vector2(x, z)); yoksa Dice.NO_POINT (Main.ground_point).
var ground_point: Callable
## Olta suda mı (FishingSession.line_out)?
var line_out: Callable
## Dokunulabilen hedefler, sırayla denenir: [kimlik, Callable(ekran noktası) -> bool]. İlk tutan
## hedef dokunuşu alır (main: Dede, Nine ve dükkânı, sandal).
var hit_targets: Array[Array] = []
## Hedefler yalnızca bu true iken dokunulur (main: olta boşta). Değilken dokunuş atışa ya da yürümeye
## düşer: dönen oltaya verilen atış dokunuşu bir hedefe (ör. iskelenin yanındaki sandal) yutulmasın.
var targets_active: Callable = func() -> bool: return true
var lake: LakeShape
## Kameranın yatay açısı (WASD yönleri buna göre).
var view_yaw: float = FollowCamera.YAW
## true iken klavyeyle yürüme olur (olta suda değil, panel yok).
var walking_allowed: bool = true
## HUD'daki eylem düğmesi (release_all basılı görünümünü söndürür).
var action_button: TouchButton
## Sol alttaki yürüme halkası (main verir): klavye basılı değilken yürüme yönü ondan.
var joystick: TouchJoystick

var _down: Dictionary = {}


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		_pointer(touch.index, touch.position, touch.pressed)
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.device == InputEvent.DEVICE_ID_EMULATION or mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		_pointer(MOUSE_POINTER, mouse.position, mouse.pressed)
	elif event.is_action(&"action") and not event.is_echo():
		_pointer(KEY_POINTER, Vector2.INF, event.is_pressed())


func _process(_delta: float) -> void:
	if blocked():
		release_all()
		return
	if not walking_allowed:
		return
	# Klavye öncelikli; basılı değilse yürüme halkası (az itince yavaş).
	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	if input.length_squared() <= 0.0001 and joystick != null:
		input = joystick.output
	if input.length_squared() > 0.0001:
		walk_step.emit(world_dir(input, view_yaw))


## Ekrandaki yön (x sağ, y aşağı; klavye ya da halka) → dünyadaki yürüme yönü (xz), kameranın
## yatay açısına göre: ekranın yukarısı kameradan uzağa. Uzunluk korunur.
static func world_dir(input: Vector2, yaw: float) -> Vector2:
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector2(cos(yaw), -sin(yaw))
	return right * input.x - forward * input.y


## Açık bir panel var mı?
func blocked() -> bool:
	for node in get_tree().get_nodes_in_group("modal"):
		var modal := node as CanvasItem
		if modal != null and modal.is_visible_in_tree():
			return true
	return false


## Eylem düğmesi ve tuş gibi ekrandışı "parmaklar" (main bağlar).
func pointer(index: int, pressed: bool) -> void:
	_pointer(index, Vector2.INF, pressed)


## Basılı parmakları bırakır (odak kaybı, panel açılışı). Düğmenin basılı görünümü de söner.
func release_all() -> void:
	if not _down.is_empty():
		_down.clear()
		action_released.emit()
	if action_button != null:
		action_button.cancel()
	if joystick != null and joystick.active():
		joystick.release()


func _pointer(index: int, pos: Vector2, pressed: bool) -> void:
	if not pressed:
		if _down.erase(index) and _down.is_empty():
			action_released.emit()
		return
	if blocked():
		return
	if bool(line_out.call()) or index == KEY_POINTER or index == BUTTON_POINTER:
		_down[index] = true
		action_pressed.emit()
		get_viewport().set_input_as_handled()
		return
	if bool(targets_active.call()):
		for target in hit_targets:
			if bool((target[1] as Callable).call(pos)):
				target_tapped.emit(str(target[0]))
				get_viewport().set_input_as_handled()
				return
	var p: Vector2 = ground_point.call(pos)
	if not Dice.is_point(p):
		return
	# Donmuş gölde (Buz Gölü) buzun üstü yer: dokunulan yere yürünür (delik ve atış buz tekniğinin işi).
	if lake.is_water(p) and not lake.on_dock(p) and not lake.frozen:
		cast_requested.emit(p)
	else:
		walk_requested.emit(p)
	get_viewport().set_input_as_handled()
