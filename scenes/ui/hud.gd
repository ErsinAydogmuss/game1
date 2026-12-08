class_name Hud
extends Control
## Oyun arayüzü (HUD). Dokunuşları engellemez (MOUSE_FILTER_IGNORE); parmağı yalnızca
## TouchButton'lar yakalar. Çentik ve yuvarlak köşeler için güvenli alan payı her kenara eklenir
## (UiKit.safe_insets).
## - Sol üst: para, kova (dolu/kapasite; dokununca kova paneli: göle bırak, sat) ve rütbe (çekişmede gizli;
##   oyunun adı ve sürüm ayarlarda). Sağ üst: harita (ilk balıktan sonra), Balık Defteri (ikisi de olta sudayken gizli)
##   ve ayarlar. Yeni bir bölge açılınca harita düğmesi bir süre nabız gibi atar.
## - Sağ alt: büyük eylem düğmesi (AT / GERİ SAR / BEKLE / VUR! / SAR); ekranın her yeri de
##   aynı işi yapar, düğme ne olacağını yazar. Sol alt: sandaldayken "Kıyıya dön" (olta sudayken
##   gizli).
## - Üst orta: oyun saati çipi (vaktin ikonu, saat, açık değilse havanın ikonu; Dalga 4); dokununca
##   "Bugün" paneli (yalnızca olta boşken dokunuş alır: set_idle_touch; sol üstteki kova da: Kova paneli).
##   Çekişmede onun yerinde gerilim çubuğu (renk + ikon + sarsıntı + "BIRAK!" yazısı: renk körü oyuncu
##   da okusun).
## - Orta: kısa bildirimler ("Erken davrandın!"). Alt orta: ipucu çubuğu (konuşanın yüzü ve sözü:
##   Dede ya da Nine).
## - Sol üstte durumun altında: geliştirme sürümünde FPS; ölçüm açıkken (ayarlarda sürüm yazısına
##   5 dokunuş, her sürümde) FPS, çizim ve üçgen sayısı.

signal settings_pressed
signal book_pressed
signal map_pressed
signal shore_pressed
signal technique_pressed
## Saat çipine dokunuldu ("Bugün" paneli) ya da kovaya (kova paneli: göle bırak, sat).
signal world_pressed
signal bucket_pressed
## Sağ üstteki Görevler (ilk adımlar ve Dede'nin istekleri).
signal tasks_pressed
## Kartsız kısa yakalamada GÖLE BIRAK (eylem düğmesi o an KOVAYA).
signal release_pressed
signal action_down
signal action_up

## Ekran kenarından en az bu kadar boşluk (güvenli alan payına eklenir).
const MARGIN := 28.0
const FPS_INTERVAL := 0.5
const ACTION_SIZE := Vector2(300, 300)
## Eylem düğmesinin işleri: tür → [yazı anahtarı, ikon]. "sell": kova doluyken boşta (atılmaz,
## basınca Nine'ye).
const ACTIONS := {
	"cast": ["UI_ACT_CAST", "rod"], "retrieve": ["UI_ACT_RETRIEVE", "reel"], "wait": ["UI_ACT_WAIT", "hand"],
	"hook": ["UI_ACT_HOOK", "hook"], "reel": ["UI_ACT_REEL", "reel"], "sell": ["UI_ACT_SELL", "sell"],
	"keep": ["UI_ACT_KEEP", "bucket"],
	# Buz (Buz Gölü): basılı tut, bırak (yem oynar); delik aç; yemi yandaki deliğe indir. Ersin'in görselleri
	# (Parti 6); yoksa kodla yukarı, patlama, aşağı (GameIcon.FALLBACK).
	"jig": ["UI_ACT_JIG", "ice_jig"], "drill": ["UI_ACT_DRILL", "ice_drill"], "drop": ["UI_ACT_DROP", "ice_drop"],
}
## Kartsız kısa yakalamada eylem düğmesinin üstündeki GÖLE BIRAK (eylem düğmesinin genişliğinde).
const RELEASE_SIZE := Vector2(300, 150)
const RELEASE_GAP := 16.0
## GÖLE BIRAK göründükten bu kadar sn sonra basılır: çekişmede ekranın her yerine dokunan oyuncunun balık sudan
## çıkarkenki dokunuşu balığı yanlışlıkla bırakmasın.
const RELEASE_GUARD := 0.4
const TOAST_TIME := 1.7
## Bildirimin yanındaki ikonun boyu.
const TOAST_ICON := 104.0
## İpucu çubuğunda konuşanın yüzü ve yüzle yazı arasındaki boşluk.
const FACE := 84.0
const HINT_GAP := 18
## Sığmayan ipucu (Dede'nin uzun takım adlı öğüdü) en çok bu boya küçülür; ötekiler tam boyda sığar
## (test_hud ölçer).
const HINT_MIN_SIZE := 33
## Defter düğmesi turuncu, harita düğmesi mavi (arayüz kitindeki düğme görselleri; palet dışı renk
## kodla çizilirdi).
const BOOK_COLOR := UiKit.PRIMARY
const MAP_COLOR := UiKit.SECONDARY
## Yeni bölge açılınca harita düğmesinin nabzı (sn).
const MAP_PULSE := 4.0
const SHORE_SIZE := Vector2(280, 132)
## Teknik düğmesi (sol alt; sandalda "Kıyıya dön"ün üstünde) ve yeni teknik açılınca nabzı (sn).
const TECH_SIZE := Vector2(132, 132)
const TECH_PULSE := 4.0
## Saat çipinin dokunma kutusunun yüksekliği (en az 122): hap ince, kutu onun altına uzanır.
const CHIP_TOUCH := 122.0
## Görevler'in rozeti (yuvarlak; tek çizim) ve nabızların süresi (sn).
const BADGE_SIZE := 30.0
const TASKS_PULSE := 4.0

var settings_button: TouchButton
## Görevler: Ersin'in istek parşömeni, arka plansız (tek çizim: iskelede 150 çizim sınırı); rozeti tasks_badge.
var tasks_button: TouchButton
var book_button: TouchButton
var map_button: TouchButton
var shore_button: TouchButton
## Takım çantası: elindeki tekniğin ikonu; dokununca teknik seçilir.
var technique_button: TouchButton
## Saat çipinin dokunma kutusu (görünmez; içinde hap): dokununca "Bugün" paneli.
var world_button: TouchButton
## Kova hapının dokunma kutusu (görünmez, en az CHIP_TOUCH; içinde hap): dokununca kova paneli.
var bucket_button: TouchButton
## Sol alttaki yürüme halkası: olta sudayken ve sandalda gizli (sandalda yerinde "Kıyıya dön");
## yürünemezken (kart, yakalama, geri sarma) soluk: main dimmed'i verir.
var joystick: TouchJoystick
## Teknik düğmesi gösterilsin mi (şamandıradan başka bir teknik açılınca; olta sudayken yine gizli).
var technique_allowed: bool = false:
	set(value):
		technique_allowed = value
		if technique_button != null:
			technique_button.visible = value and not _line_out
## Harita düğmesi gösterilsin mi (ilk balıktan sonra ve bölgeli gölde; olta sudayken yine gizli).
var map_allowed: bool = false:
	set(value):
		map_allowed = value
		if map_button != null:
			map_button.visible = value and not _line_out
## Ölçüm (telefonda hız: docs/iphone-kurulum.md): sol üstte FPS, çizim ve üçgen sayısı.
var perf: bool = false:
	set(value):
		perf = value
		_show_fps()
var action_button: TouchButton
## Kartsız kısa yakalamada (balık elde) GÖLE BIRAK: set_catch_choice.
var release_button: TouchButton
var tension_bar: TensionBar
## Buz Gölü: yem delikteyken solda sonar (yemin derinliği, dip, gelen balık; main verir).
var sonar: IceSonar
## Olta sudayken gizlenen düğmeler (eylem ve ayarlar dışındakiler): VUR dokunuşu onlara gitmesin.
var line_out_hidden: Array[Control] = []

var _frames: Array[MarginContainer] = []
## İpucu çubuğunun çerçevesi: iki yanda eylem düğmesi kadar boşluk (düğmenin altına girmesin).
var _hint_frame: MarginContainer
var _status: HBoxContainer
var _coins: Label
var _bucket: Label
var _rank: Label
var _rank_bar: RankBar
## Üst ortadaki saat çipinin hapı ve gösterdiği vakit ile hava (değişince ikon yenilenir).
var _world_chip: PanelContainer
var _time_label: Label
## Saat çipinin vakit ve hava ikonları (tek çizim).
var _sky: ChipSky
var _world_key: String = ""
var _fps: Label
var _hint: PanelContainer
var _hint_label: Label
## İpucu çubuğundaki konuşanın yüzü; resim yoksa yer tutucu ikon.
var _face: TextureRect
var _face_icon: Control
## Ersin'in portresi yokken konuşanların modelden çekilen yedek yüzleri: "dede", "nine" -> Texture2D.
var _faces: Dictionary = {}
var _hint_key: String = ""
var _hint_args: Array = []
var _speaker: String = "dede"
var _toast: Label
## Bildirimin ikonu (ör. kova dolu: göle dönen balık) ve ikonla yazının kutusu (canlandırılan).
var _toast_icon: GameIcon
var _toast_box: HBoxContainer
var _toast_age: float = -1.0
## Sırası gelince gösterilecek bildirimler: [metin, renk, ses, ikon] (ör. rütbe atlama, kova dolu).
var _toast_queue: Array[Array] = []
## Açılıştan sonra kare başına bir tane hazırlanacak düğme hâlleri ([renk, hâl]; panellerin renkleri:
## dükkân, ayarlar). Görsel yoksa kodla çizilir: hepsi açılışta çizilse açılış uzar, ilk açılan
## panelde çizilse panel takılır.
var _warm_later: Array[Array] = []
## Sıradaki bildirimler bu kadar sn bekler (yakalanan balığın etiketi ekrandayken).
var _toast_hold: float = 0.0
var _action_kind: String = "-"
var _line_out: bool = false
var _in_boat: bool = false
var _map_pulse: float = 0.0
var _tech_pulse: float = 0.0
var _tasks_pulse: float = 0.0
## GÖLE BIRAK'ın görünür olduğu süre (RELEASE_GUARD).
var _release_age: float = 0.0
var _tasks_icon: GameIcon
var _tasks_badge: Panel
var _clock: float = 0.0
var _fps_clock: float = 0.0


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	warm_styles()
	# Paneldeki düğme renklerinin hâlleri (UiKit.button_state): sonraki karelerde birer birer.
	# Düğme görseli varsa hepsi önbellekten gelir, çizim olmaz.
	# Reklam teklifinin rengi (AdOffer; görseli yok, kodla çizilir) de: teklif sonradan çıkar, o an takılmasın.
	for color: Color in [UiKit.SECONDARY, UiKit.NEUTRAL, AdOffer.COLOR]:
		for state: String in UiKit.BUTTON_STATES:
			_warm_later.append([color, state])
	_build_top()
	_build_bottom()
	_build_center()
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	refresh()


func _process(delta: float) -> void:
	_clock += delta
	if _toast_hold > 0.0:
		_toast_hold -= delta
		if _toast_hold <= 0.0 and _toast_age < 0.0 and not _toast_queue.is_empty():
			_show_queued()
	if not _warm_later.is_empty():
		var job: Array = _warm_later.pop_front()
		UiKit.button_state(job[0], str(job[1]))
	if _fps.visible:
		_fps_clock += delta
		if _fps_clock >= FPS_INTERVAL:
			_fps_clock = 0.0
			var fps := int(round(Engine.get_frames_per_second()))
			if perf:
				var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				var triangles := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				_fps.text = tr("UI_PERF") % [fps, draws, int(round(triangles / 1000.0))]
			else:
				_fps.text = tr("UI_FPS") % fps
	if _toast_age >= 0.0:
		_toast_age += delta
		var t := _toast_age / TOAST_TIME
		_toast_box.modulate.a = clampf((1.0 - t) * 4.0, 0.0, 1.0)
		# Boyut yeni yazıya göre ancak yerleşimden sonra belli: merkez her kare güncellenir.
		_toast_box.pivot_offset = _toast_box.size * 0.5
		_toast_box.scale = Vector2.ONE * (1.0 + 0.25 * maxf(0.0, 1.0 - _toast_age / 0.15))
		if t >= 1.0:
			_toast_age = -1.0
			_toast_box.visible = false
			# Bekletiliyorsa (kart ya da panel açıldı) sıradaki, bekleme bitince gelir.
			if not _toast_queue.is_empty() and _toast_hold <= 0.0:
				_show_queued()
	if _map_pulse > 0.0:
		# Kart açıkken (bildirimler beklerken) nabız sayılmaz: kart kapanınca görülsün.
		if _toast_hold <= 0.0:
			_map_pulse = maxf(0.0, _map_pulse - delta)
		map_button.pivot_offset = map_button.size * 0.5
		map_button.scale = Vector2.ONE * (1.0 + 0.12 * absf(sin(_clock * 6.0)) * minf(1.0, _map_pulse))
	if _tech_pulse > 0.0:
		if _toast_hold <= 0.0:
			_tech_pulse = maxf(0.0, _tech_pulse - delta)
		technique_button.pivot_offset = technique_button.size * 0.5
		technique_button.scale = Vector2.ONE * (1.0 + 0.12 * absf(sin(_clock * 6.0)) * minf(1.0, _tech_pulse))
	# Görevler: basılıyken biraz küçülür (arka planı yok), nabız gibi atar (ilk istekler, biten ilk adım).
	if release_button.visible:
		_release_age += delta
	if _tasks_pulse > 0.0 and _toast_hold <= 0.0:
		_tasks_pulse = maxf(0.0, _tasks_pulse - delta)
	var tasks_scale := (0.9 if tasks_button.held else 1.0) * (1.0 + 0.12 * absf(sin(_clock * 6.0)) * minf(1.0, _tasks_pulse))
	if not is_equal_approx(_tasks_icon.scale.x, tasks_scale):
		_tasks_icon.pivot_offset = _tasks_icon.size * 0.5
		_tasks_icon.scale = Vector2.ONE * tasks_scale
	if _tasks_badge.is_visible_in_tree():
		var box := tasks_button.get_global_rect()
		_tasks_badge.global_position = Vector2(box.end.x - BADGE_SIZE * 0.9, box.position.y)
	# VUR! anında eylem düğmesi nabız gibi atar.
	if _action_kind == "hook":
		action_button.pivot_offset = action_button.size * 0.5
		action_button.scale = Vector2.ONE * (1.0 + 0.07 * sin(_clock * 22.0))
	else:
		action_button.scale = Vector2.ONE


## Dil değişince metinleri yeniden yazar.
func refresh() -> void:
	if not _hint_key.is_empty():
		_set_hint_text(tr(_hint_key) % _hint_args if not _hint_args.is_empty() else tr(_hint_key))
	if shore_button != null:
		shore_button.set_text(tr("UI_BOAT_RETURN"))
	if release_button != null:
		release_button.set_text(tr("UI_CARD_RELEASE"))
	var kind := _action_kind
	_action_kind = "-"
	set_action(kind)


## İpucu çubuğunda bir konuşanın yedek yüzü (Ersin'in portresi yokken modelden çekilen). Portre
## varsa yüz sözün ifadesiyle portreden gelir (Moods); ikisi de yoksa yer tutucu ikon.
func set_portrait(texture: Texture2D, speaker: String = "dede") -> void:
	_faces[speaker] = texture
	if speaker == _speaker:
		_show_face()


## Alttaki ipucu çubuğu: çeviri anahtarı, konuşan ("dede", "nine") ve biçimli sözün değerleri
## (tr(key) % args; Dede'nin takım öğüdü); boş anahtar gizler.
func show_hint(key: String, speaker: String = "dede", args: Array = []) -> void:
	if key == _hint_key and speaker == _speaker and args == _hint_args:
		return
	_hint_key = key
	_speaker = speaker
	_hint_args = args.duplicate()
	_show_face()
	_hint.visible = not key.is_empty()
	if _hint.visible:
		_set_hint_text(tr(key) % args if not args.is_empty() else tr(key))


## İpucunun yazısı; ekranın genişliğine sığmazsa HINT_MIN_SIZE'a kadar küçülür.
func _set_hint_text(text: String) -> void:
	_hint_label.text = text
	var inset := UiKit.safe_insets(self)
	var room := hint_text_room(get_viewport_rect().size.x, maxf(inset.x, inset.z))
	_hint_label.add_theme_font_size_override("font_size",
			UiKit.fit_size(text, UiKit.body_font(), UiKit.SIZE_BODY, room, HINT_MIN_SIZE))


## Şu an ipucu çubuğunda konuşan.
func hint_speaker() -> String:
	return _speaker


func _show_face() -> void:
	var texture := Moods.face(_speaker, _hint_key)
	if texture == null:
		texture = _faces.get(_speaker) as Texture2D
	_face.texture = texture
	_face.visible = texture != null
	_face_icon.visible = texture == null


## Sol üstteki durum: para, kova ve rütbe (progress: rütbe içindeki ilerleme 0..1).
func set_status(coins: int, bucket: int, capacity: int, rank: int, progress: float) -> void:
	_coins.text = UiKit.format_int(coins)
	_bucket.text = tr("UI_BUCKET_COUNT") % [bucket, capacity]
	_bucket.add_theme_color_override("font_color", UiKit.ACCENT if bucket >= capacity else UiKit.TEXT)
	_rank.text = str(rank)
	_rank_bar.progress = progress
	_rank_bar.queue_redraw()


## Bildirim: biri gösteriliyorsa ya da bekletiliyorsa (hold_toasts) sırasını bekler (rütbe atlama,
## kova dolu gibi ikincil haberler). sound: göründüğü an çalan ses (titreşimiyle; "" = yok);
## icon: yazının yanındaki GameIcon ("" = yok); key: sırada aynı anahtarlı bildirim varsa onun yerine
## geçer (bölge sınırında gidip gelen balıkçının teknik haberleri birikmesin; "" = yok).
func toast_later(text: String, color: Color = UiKit.TEXT, sound: String = "", icon: String = "", key: String = "") -> void:
	if not key.is_empty():
		for i in _toast_queue.size():
			if _toast_queue[i].size() > 4 and str(_toast_queue[i][4]) == key:
				_toast_queue.remove_at(i)
				break
	_toast_queue.append([text, color, sound, icon, key])
	if _toast_age < 0.0 and _toast_hold <= 0.0:
		_show_queued()


func _show_queued() -> void:
	var next: Array = _toast_queue.pop_front()
	toast(str(next[0]), next[1], str(next[3]))
	var sound := str(next[2])
	if not sound.is_empty():
		Sounds.play(sound)
		Sounds.haptic(30)


## Olta suda mı: eylem ve ayarlar dışındaki düğmeler gizlenir (ekranın her yeri eylem).
func set_line_out(on: bool) -> void:
	_line_out = on
	for c in line_out_hidden:
		c.visible = not on and (c != map_button or map_allowed) and (c != shore_button or _in_boat) \
				and (c != technique_button or technique_allowed) and (c != joystick or not _in_boat)


## Saat çipi ve kova dokunuş alsın mı (main her kare: yalnızca olta boşken ve kart yokken). Almazken
## görünür kalırlar (saat ve kova okunur), dokunuş oyuna geçer: olta sudayken eylem, geri sararken saklanan
## atış.
func set_idle_touch(on: bool) -> void:
	for b: TouchButton in [world_button, bucket_button, tasks_button]:
		if b != null:
			b.takes_touch = on


## Sandalda mı: "Kıyıya dön" düğmesi görünür, yürüme halkası gizlenir (sandalda yürünmez).
func set_boat(on: bool) -> void:
	_in_boat = on
	shore_button.visible = on and not _line_out
	joystick.visible = not on and not _line_out


## Yeni bölge açıldı: harita düğmesi bir süre nabız gibi atar.
func pulse_map() -> void:
	_map_pulse = MAP_PULSE


## Yeni teknik açıldı: teknik düğmesi bir süre nabız gibi atar.
func pulse_technique() -> void:
	_tech_pulse = TECH_PULSE


## Dede'nin istekleri açıldı: saat çipi bir süre nabız gibi atar.
func pulse_tasks() -> void:
	_tasks_pulse = TASKS_PULSE


## Görevler düğmesinin rozeti (görülmemiş istek ya da haberi verilmiş ama bakılmamış ilk adım; main verir). Tek
## rozet: saat çipinde rozet yok (iki rozet iskelede 150 çizim sınırını aşardı).
var tasks_badge: bool = false:
	set(value):
		tasks_badge = value
		if _tasks_badge != null:
			_tasks_badge.visible = value



## Elindeki teknik: düğmenin ikonu.
func set_technique(technique: String) -> void:
	technique_button.set_icon("tech_" + technique)


## Ortada kısa bir bildirim (metin hazır çevrilmiş gelir). icon: yanında GameIcon ("" = yok).
func toast(text: String, color: Color = UiKit.TEXT, icon: String = "") -> void:
	_toast.text = UiKit.upper(text)
	_toast.add_theme_color_override("font_color", color)
	_toast_icon.visible = not icon.is_empty()
	if not icon.is_empty():
		_toast_icon.kind = icon
	_toast_box.visible = true
	_toast_age = 0.0
	_toast_box.pivot_offset = _toast_box.size * 0.5


## Sıradaki bildirimleri bir süre bekletir (toast_later ile gelenler).
func hold_toasts(seconds: float) -> void:
	_toast_hold = maxf(_toast_hold, seconds)


## Bekletmeyi kısaltır (en çok seconds kalır): beklenen şey erken bitti (elde gösterilen balık göle döndü).
func shorten_hold(seconds: float) -> void:
	_toast_hold = minf(_toast_hold, seconds)


## Çekişmede durum ve saat çipi gizlenir (gerilim çubuğuna yer, dikkat balıkta).
func set_fighting(on: bool) -> void:
	_status.visible = not on
	world_button.visible = not on


## Saat çipi: vakit (phase_* ikonu), saat yazısı ("18:24") ve havanın ikonu (weather_*; açık havada
## "": ikon yok, vaktin ikonu yeter).
func set_world(phase: String, weather_icon: String, time_text: String) -> void:
	_time_label.text = time_text
	var key := phase + "|" + weather_icon
	if key == _world_key:
		return
	_world_key = key
	_sky.set_icons("phase_" + phase, weather_icon)


## Saat çipinin hapı, yazısı ve ikonları (bot denetimi; dokunma kutusu world_button).
func world_chip() -> Control:
	return _world_chip


func world_text() -> String:
	return _time_label.text


func world_icons() -> PackedStringArray:
	return _sky.kinds()


## Eylem düğmesinin işi: cast, retrieve, wait, hook, reel ya da "" (gizli).
func set_action(kind: String) -> void:
	if kind == _action_kind:
		return
	_action_kind = kind
	action_button.visible = not kind.is_empty()
	if ACTIONS.has(kind):
		var action: Array = ACTIONS[kind]
		_set_button(tr(str(action[0])), str(action[1]), action_color(kind))


## Kartsız kısa yakalamada GÖLE BIRAK görünür (eylem düğmesi o an KOVAYA: set_action("keep")).
func set_catch_choice(on: bool) -> void:
	if release_button == null or release_button.visible == on:
		return
	if on:
		release_button.set_text(tr("UI_CARD_RELEASE"))
		_release_age = 0.0
	release_button.visible = on


## Eylem düğmesinin rengi (SAT dükkânın HEPSİNİ SAT'ı gibi yeşil).
static func action_color(kind: String) -> Color:
	match kind:
		"retrieve":
			return UiKit.NEUTRAL
		"wait":
			return UiKit.WAIT
		"hook":
			return UiKit.DANGER
		"reel", "sell", "keep":
			return UiKit.SUCCESS
	return UiKit.PRIMARY


## Oyunda sonradan görünen parlak düğme dokuları açılışta bir kez çizilir (her biri ~30-40 ms):
## ilk dürtme, VUR ve çekişme anında ya da ilk kartta takılma olmasın.
static func warm_styles() -> void:
	for kind: String in ACTIONS:
		UiKit.glossy(action_color(kind), false, 40)
		UiKit.glossy(action_color(kind), true, 40)
	# Balık kartının "Harika!" düğmesi.
	UiKit.button("", UiKit.SUCCESS).free()


func _set_button(text: String, icon_kind: String, color: Color) -> void:
	action_button.set_text(text)
	action_button.set_icon(icon_kind)
	action_button.set_color(color)


## Ekrandaki düğmeler (bot denetimi: boyut ve güvenli alan).
func buttons() -> Array[TouchButton]:
	return [map_button, book_button, settings_button, action_button, shore_button, technique_button, world_button,
			bucket_button, release_button, tasks_button]


# --- Kurulum ---------------------------------------------------------------------

func _frame() -> MarginContainer:
	var frame := MarginContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	_frames.append(frame)
	return frame


func _build_top() -> void:
	_status = HBoxContainer.new()
	_status.add_theme_constant_override("separation", 14)
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_status.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_frame().add_child(_status)
	_coins = _pill("coin")
	# Kova: hap, görünmez bir dokunma kutusunda (çizimsiz TouchButton, en az CHIP_TOUCH; kutu ekranın üst
	# kenarına uzanır, aşağıya taşmaz: reach_top).
	bucket_button = TouchButton.make_plain(StyleBoxEmpty.new(), StyleBoxEmpty.new())
	bucket_button.name = "BucketButton"
	bucket_button.custom_minimum_size = Vector2(CHIP_TOUCH, 0.0)
	bucket_button.reach_top = true
	bucket_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bucket_button.pressed.connect(func() -> void: bucket_pressed.emit())
	_status.add_child(bucket_button)
	_bucket = _pill("bucket", bucket_button)
	_rank = _pill("star")
	_rank_bar = RankBar.new()
	_rank.get_parent().add_child(_rank_bar)
	var top_right := HBoxContainer.new()
	top_right.add_theme_constant_override("separation", 18)
	top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.size_flags_horizontal = Control.SIZE_SHRINK_END
	top_right.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_frame().add_child(top_right)
	tasks_button = TouchButton.make_plain(StyleBoxEmpty.new(), StyleBoxEmpty.new())
	tasks_button.name = "TasksButton"
	tasks_button.custom_minimum_size = Vector2(132, 132)
	tasks_button.pressed.connect(func() -> void: tasks_pressed.emit())
	top_right.add_child(tasks_button)
	line_out_hidden.append(tasks_button)
	_tasks_icon = GameIcon.make("requests", 132)
	_tasks_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tasks_button.add_child(_tasks_icon)
	# Rozet düğmenin sağ üst köşesinde (düğmenin çocuğu: düğmeyle gizlenir).
	_tasks_badge = _badge("TasksBadge")
	tasks_button.add_child(_tasks_badge)
	map_button = TouchButton.make("", "map", MAP_COLOR, Vector2(132, 132), UiKit.SIZE_BODY, 84.0)
	map_button.pressed.connect(func() -> void: map_pressed.emit())
	map_button.visible = map_allowed
	top_right.add_child(map_button)
	line_out_hidden.append(map_button)
	book_button = TouchButton.make("", "book", BOOK_COLOR, Vector2(132, 132), UiKit.SIZE_BODY, 84.0)
	book_button.pressed.connect(func() -> void: book_pressed.emit())
	top_right.add_child(book_button)
	# Olta sudayken ekranın her yeri eylem: defter düğmesi VUR dokunuşunu almasın.
	line_out_hidden.append(book_button)
	settings_button = TouchButton.make("", "settings", UiKit.NEUTRAL, Vector2(132, 132), UiKit.SIZE_BODY, 84.0)
	settings_button.pressed.connect(func() -> void: settings_pressed.emit())
	top_right.add_child(settings_button)
	tension_bar = TensionBar.new()
	tension_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tension_bar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tension_bar.visible = false
	_frame().add_child(tension_bar)
	sonar = IceSonar.new()
	sonar.name = "Sonar"
	sonar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	sonar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sonar.visible = false
	_frame().add_child(sonar)
	_build_world_chip()


## Saat çipi: durum haplarıyla aynı hap; ikonlar tek çizim (SkyIcons), saatin yazısı sabit genişlikte
## (rakamlar değiştikçe çip kıpırdamasın). Hap, görünmez bir dokunma kutusunda (TouchButton, en az
## CHIP_TOUCH; çizim eklemez): durum haplarıyla aynı hizada. Kutu ekranın üst kenarına uzanır, aşağıya
## taşmaz (reach_top): çipin altındaki suya atış yutulmaz (sinekte dere ağzının yukarısı orada).
func _build_world_chip() -> void:
	world_button = TouchButton.make_plain(StyleBoxEmpty.new(), StyleBoxEmpty.new())
	world_button.name = "WorldChip"
	world_button.custom_minimum_size = Vector2(CHIP_TOUCH, 0.0)
	world_button.reach_top = true
	world_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	world_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	world_button.pressed.connect(func() -> void: world_pressed.emit())
	_frame().add_child(world_button)
	_world_chip = PanelContainer.new()
	_world_chip.add_theme_stylebox_override("panel", UiKit.framed("pill", UiKit.pill_style(), 34.0))
	_world_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	world_button.add_child(_world_chip)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_chip.add_child(row)
	_sky = ChipSky.new()
	row.add_child(_sky)
	_time_label = _pill_label("06:00")
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var font := UiKit.display_font()
	var widest := 0.0
	for d in 10:
		widest = maxf(widest, font.get_string_size(str(d), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.SIZE_BODY + 4).x)
	_time_label.custom_minimum_size.x = ceilf(widest * 4.0
			+ font.get_string_size(":", HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.SIZE_BODY + 4).x) + 4.0
	row.add_child(_time_label)


## Kırmızı yuvarlak rozet (tek çizim; top_level: kapsayıcı yerleştirmez, yeri _process'te).
static func _badge(badge_name: String) -> Panel:
	var badge := Panel.new()
	badge.name = badge_name
	badge.top_level = true
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.size = Vector2(BADGE_SIZE, BADGE_SIZE)
	var dot := StyleBoxFlat.new()
	dot.bg_color = UiKit.DANGER
	dot.set_corner_radius_all(int(BADGE_SIZE * 0.5))
	dot.set_border_width_all(4)
	dot.border_color = Color.WHITE
	dot.anti_aliasing = true
	badge.add_theme_stylebox_override("panel", dot)
	badge.visible = false
	return badge


## Durum hapı: ikon + sayı (Luckiest Guy); parent verilmezse durum satırına. Etiketi döndürür. Hap üst kenarda
## durur (kovanın dokunma kutusu daha uzun: öteki haplar ona göre uzamasın).
func _pill(icon_kind: String, parent: Control = null) -> Label:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UiKit.framed("pill", UiKit.pill_style(), 34.0))
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	(parent if parent != null else _status).add_child(pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(row)
	row.add_child(GameIcon.make(icon_kind, 58))
	var label := _pill_label("0")
	row.add_child(label)
	return label


## Hapın sayısı: Luckiest Guy, dış çizgili, gölgesiz (gölge ayrı bir çizim geçişi: her hap yazısı
## 3 yerine 2 çizim; iskelede 150 çizim sınırı).
static func _pill_label(text: String) -> Label:
	var label := UiKit.title(text, UiKit.SIZE_BODY + 4)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	return label


func _build_bottom() -> void:
	_hint = PanelContainer.new()
	_hint.add_theme_stylebox_override("panel", hint_style())
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hint.size_flags_vertical = Control.SIZE_SHRINK_END
	_hint.visible = false
	_hint_frame = _frame()
	_hint_frame.add_child(_hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", HINT_GAP)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_child(row)
	_face = TextureRect.new()
	_face.custom_minimum_size = Vector2(FACE, FACE)
	_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	row.add_child(_face)
	_face_icon = GameIcon.make("bobber", 64)
	row.add_child(_face_icon)
	_show_face()
	# Hap görseli krem: üstünde koyu mürekkep; görsel yoksa koyu hap üstünde açık yazı.
	_hint_label = UiKit.ink("", UiKit.SIZE_BODY) if ItemArt.has_frame("pill") else UiKit.label("", UiKit.SIZE_BODY)
	row.add_child(_hint_label)
	action_button = TouchButton.make("", "rod", UiKit.PRIMARY, ACTION_SIZE, UiKit.SIZE_TITLE, 120.0)
	action_button.click = false
	action_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	action_button.size_flags_vertical = Control.SIZE_SHRINK_END
	action_button.pressed.connect(func() -> void: action_down.emit())
	action_button.released.connect(func() -> void: action_up.emit())
	_frame().add_child(action_button)
	set_action("cast")
	# Kartsız kısa yakalamada (testçi: "her balıkta göle bırak ya da kovaya sorsun") eylem düğmesi KOVAYA,
	# üstünde GÖLE BIRAK.
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 0)
	right.size_flags_horizontal = Control.SIZE_SHRINK_END
	right.size_flags_vertical = Control.SIZE_SHRINK_END
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame().add_child(right)
	release_button = TouchButton.make("", "release", UiKit.SECONDARY, RELEASE_SIZE, UiKit.SIZE_BODY, 64.0)
	release_button.name = "QuickRelease"
	release_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	release_button.pressed.connect(func() -> void:
		if _release_age >= RELEASE_GUARD:
			release_pressed.emit())
	release_button.visible = false
	right.add_child(release_button)
	var under := Control.new()
	under.custom_minimum_size = Vector2(0.0, ACTION_SIZE.y + RELEASE_GAP)
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(under)
	# "Kıyıya dön": Ersin'in çapası (Parti 3), yoksa sandal.
	var shore_icon := "anchor" if GameIcon.texture_for("anchor") != null else "boat"
	shore_button = TouchButton.make(tr("UI_BOAT_RETURN"), shore_icon, UiKit.SECONDARY, SHORE_SIZE, UiKit.SIZE_BODY, 64.0)
	shore_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	shore_button.size_flags_vertical = Control.SIZE_SHRINK_END
	shore_button.pressed.connect(func() -> void: shore_pressed.emit())
	shore_button.visible = false
	# Sol alt: teknik düğmesi, sandalda altında "Kıyıya dön".
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 16)
	left.alignment = BoxContainer.ALIGNMENT_END
	left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.size_flags_vertical = Control.SIZE_SHRINK_END
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame().add_child(left)
	technique_button = TouchButton.make("", "tech_float", UiKit.SUCCESS, TECH_SIZE, UiKit.SIZE_BODY, 104.0)
	technique_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	technique_button.pressed.connect(func() -> void: technique_pressed.emit())
	technique_button.visible = false
	left.add_child(technique_button)
	line_out_hidden.append(technique_button)
	left.add_child(shore_button)
	line_out_hidden.append(shore_button)
	# Yürüme halkası sol alt köşede (teknik düğmesi üstünde); sağ kenarı ipucu çubuğunun payının solunda.
	joystick = TouchJoystick.new()
	joystick.name = "Joystick"
	joystick.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.add_child(joystick)
	line_out_hidden.append(joystick)
	# FPS sol üstte, durum haplarının altında (sol alt "Kıyıya dön"ün yeri).
	_fps = UiKit.label("", UiKit.SIZE_SMALL, UiKit.MUTED)
	_fps.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_fps.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_fps.custom_minimum_size = Vector2(0, 230)
	_fps.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_show_fps()
	_frame().add_child(_fps)


## FPS etiketi: geliştirme sürümünde (video kaydında, Movie Maker'ın "movie" özelliğinde değil) ya
## da ölçüm açıkken; ölçümde okunaklı renkte.
func _show_fps() -> void:
	if _fps == null:
		return
	_fps.visible = perf or (OS.is_debug_build() and not OS.has_feature("movie"))
	_fps.add_theme_color_override("font_color", UiKit.TEXT if perf else UiKit.MUTED)
	# Ölçümde açık zeminde (kum, su) de okunsun: koyu dış çizgi.
	_fps.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.15, 0.85))
	_fps.add_theme_constant_override("outline_size", 8 if perf else 0)
	_fps_clock = FPS_INTERVAL


func _build_center() -> void:
	_toast_box = HBoxContainer.new()
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.add_theme_constant_override("separation", 16)
	_toast_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_toast_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_toast_box.visible = false
	_toast_icon = GameIcon.make("question", TOAST_ICON)
	_toast_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_toast_icon.visible = false
	_toast_box.add_child(_toast_icon)
	_toast = UiKit.title("", 64, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, 14)
	_toast.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_toast_box.add_child(_toast)
	var frame := _frame()
	# Bildirim ortanın biraz üstünde: şamandırayı ve balıkçıyı kapatmasın.
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 230)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	box.add_child(_toast_box)
	frame.add_child(box)


## İpucu çubuğunun hapı (arayüz kitinin hap görseli; yoksa koyu hap).
static func hint_style() -> StyleBox:
	return UiKit.framed("pill", UiKit.pill_style(), 46.0)


## İpucu çubuğunda yazıya kalan en geniş yer (tek satır): çubuk iki yandaki eylem düğmesi payının
## arasında (16:9 ekranda viewport 1920 genişlik; telefonda daha geniş); içinde yüz, boşluk ve hapın
## payları var. Her söz buna sığmalı (test_hud).
static func hint_text_room(viewport_width: float = 1920.0, inset: float = 0.0) -> float:
	var side := MARGIN + inset + ACTION_SIZE.x + 24.0
	var pill := hint_style()
	return viewport_width - 2.0 * side - FACE - HINT_GAP - pill.get_margin(SIDE_LEFT) - pill.get_margin(SIDE_RIGHT)


func _apply_safe_area() -> void:
	var inset := UiKit.safe_insets(self)
	for frame in _frames:
		frame.add_theme_constant_override("margin_left", int(MARGIN + inset.x))
		frame.add_theme_constant_override("margin_top", int(MARGIN + inset.y))
		frame.add_theme_constant_override("margin_right", int(MARGIN + inset.z))
		frame.add_theme_constant_override("margin_bottom", int(MARGIN + inset.w))
	var side := int(MARGIN + maxf(inset.x, inset.z) + ACTION_SIZE.x + 24.0)
	_hint_frame.add_theme_constant_override("margin_left", side)
	_hint_frame.add_theme_constant_override("margin_right", side)


## Rütbe içindeki ilerleme: ince bir çubuk (sayının yanında).
class RankBar extends Control:
	var progress: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(96, 18)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		draw_rect(rect, Color(0.0, 0.0, 0.0, 0.35))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(progress, 0.0, 1.0), rect.size.y)), UiKit.ACCENT)


## Buz Gölü'nün sonarı (buzda balıkçıların "flaşörü"): delikten dibe su sütunu; yem turuncu bir nokta (misinası
## buzdan iner), gelen balık yeşil bir leke (yaklaştıkça dipten yeme yükselir; ısırınca kırmızı, titrer), altta
## yemin derinliği. Balığın derinliği yalnızca görünüş (gölgeler düzlemde). Her kare yeniden çizilir: yalnızca
## dikdörtgen, doku ve dokulu kutu (UiKit.soft_box, UiKit.disc; ekran kartında her kare nesne kurulmaz).
class IceSonar extends Control:
	const SIZE := Vector2(150, 520)
	const TOP := 64.0
	const BOTTOM := 450.0
	const COLUMN := Rect2(28, 0, 94, 0)
	const ICE := Color("#d6eef8")
	const WATER := Color(0.12, 0.36, 0.46, 0.6)
	const FLOOR := Color("#6b5236")
	const JIG := Color("#ffb02e")
	const FISH := Color("#7ee081")
	const BITE := Color("#ff6b5a")

	## Yemin derinliği ve deliğin altındaki dip (m); gelen balığın yakınlığı (0: yok, 1: yemde); ısırıyor mu.
	var depth: float = 0.0
	var bottom: float = 3.0
	var fish: float = 0.0
	var biting: bool = false
	var _clock: float = 0.0
	var _label: Label
	var _shown_cm: int = -1
	var _back := UiKit.soft_box(Color(0.05, 0.06, 0.1, 0.72), 24)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = SIZE
		_label = UiKit.title("", 34, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, 10)
		_label.position = Vector2(0, BOTTOM + 14)
		_label.size = Vector2(SIZE.x, 50)
		add_child(_label)

	func _process(delta: float) -> void:
		if not visible:
			return
		_clock += delta
		queue_redraw()
		var cm := roundi(depth * 10.0)
		if cm != _shown_cm:
			_shown_cm = cm
			_label.text = tr("UI_ICE_DEPTH") % UiKit.format_float(cm / 10.0)

	## Derinliğin sütundaki yüksekliği (dip sütunun altında; sütun en az 3 m).
	func _y(d: float) -> float:
		var span := maxf(3.0, ceilf(bottom))
		return TOP + (BOTTOM - TOP) * clampf(d / span, 0.0, 1.0)

	func _draw() -> void:
		draw_style_box(_back, Rect2(Vector2.ZERO, SIZE))
		var x := COLUMN.position.x
		var w := COLUMN.size.x
		var floor_y := _y(bottom)
		draw_rect(Rect2(x, TOP, w, floor_y - TOP), WATER)
		draw_rect(Rect2(x, TOP - 22, w, 22), ICE)
		draw_rect(Rect2(x, floor_y, w, BOTTOM - floor_y + 10), FLOOR)
		# Metre çizgileri.
		var span := maxf(3.0, ceilf(bottom))
		for m in range(1, int(span)):
			if m < bottom:
				draw_rect(Rect2(x, _y(m) - 1, 14, 3), Color(1, 1, 1, 0.35))
		var cx := x + w * 0.5
		var jig_y := _y(depth)
		# Misina buzdan yeme.
		draw_rect(Rect2(cx - 1.5, TOP, 3, jig_y - TOP), Color(1, 1, 1, 0.55))
		if fish > 0.02:
			var shake := Vector2(sin(_clock * 41.0), cos(_clock * 37.0)) * 4.0 if biting else Vector2.ZERO
			var fy := lerpf(maxf(depth, bottom - 0.3), depth, fish)
			var color := BITE if biting else Color(FISH, clampf(fish * 1.4, 0.0, 1.0))
			draw_texture_rect(UiKit.disc(), Rect2(Vector2(x + 6, _y(fy) - 14) + shake, Vector2(w - 12, 28)), false, color)
		draw_texture_rect(UiKit.disc(), Rect2(cx - 13, jig_y - 13, 26, 26), false, JIG)


## Gerilim çubuğu: yeşil → sarı → kırmızı dolgu, sınırda çizgi, altında kopma sayacı; balık
## çırpınırken "!" ve sarsıntı, kırmızıdayken "BIRAK!" yazısı.
class TensionBar extends Control:
	const BAR := Vector2(720, 54)
	## Çubuğun gösterdiği en yüksek gerilim (patlamada 1'in üstüne çıkar).
	const SHOWN_MAX := 1.3

	var tension: float = 0.0
	var limit: float = 0.85
	var strain: float = 0.0
	var warn: bool = false
	var red: bool = false
	var distance: float = 0.0
	var _clock: float = 0.0
	var _label: Label
	var _alert: Label
	var _shown_red: int = -1
	# Her kare yeniden çizilir: yuvarlak kutular dokulu (UiKit.soft_box; StyleBoxFlat her çizimde ekran kartında yeni
	# tampon kurardı).
	var _back := UiKit.soft_box(Color(0.05, 0.06, 0.1, 0.72), 27)
	var _fills := {}

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = BAR + Vector2(0, 92)
		_label = UiKit.title("", UiKit.SIZE_TITLE, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, 12)
		_label.position = Vector2(0, BAR.y + 26)
		_label.size = Vector2(BAR.x, 64)
		add_child(_label)
		_alert = UiKit.title("!", 76, UiKit.ACCENT, HORIZONTAL_ALIGNMENT_CENTER, 14)
		_alert.position = Vector2(-96, -14)
		_alert.size = Vector2(80, 80)
		add_child(_alert)

	func _process(delta: float) -> void:
		if not visible:
			return
		_clock += delta
		queue_redraw()
		_alert.visible = warn and fmod(_clock, 0.25) < 0.17
		if int(red) != _shown_red:
			_shown_red = int(red)
			_label.add_theme_color_override("font_color", UiKit.BAD if red else UiKit.TEXT)
		_label.text = UiKit.upper(tr("UI_LET_GO")) if red else tr("UI_DISTANCE") % UiKit.format_float(distance)

	func _fill(color: Color) -> StyleBox:
		if not _fills.has(color):
			_fills[color] = UiKit.soft_box(color, 22)
		return _fills[color]

	func _draw() -> void:
		var shake := Vector2.ZERO
		if warn or red:
			shake = Vector2(sin(_clock * 53.0), cos(_clock * 47.0)) * (7.0 if red else 3.5)
		var rect := Rect2(shake + Vector2(0, 12), BAR)
		draw_style_box(_back, rect.grow(6))
		var red_from := limit / SHOWN_MAX
		var zone := Rect2(rect.position + Vector2(rect.size.x * red_from, 0), Vector2(rect.size.x * (1.0 - red_from), rect.size.y))
		draw_rect(zone, Color(0.9, 0.2, 0.22, 0.35))
		var fill := clampf(tension / SHOWN_MAX, 0.0, 1.0)
		var color := UiKit.GOOD
		if tension > limit:
			color = UiKit.BAD
		elif tension > limit * 0.8:
			color = UiKit.ACCENT
		if fill > 0.0:
			draw_style_box(_fill(color), Rect2(rect.position, Vector2(maxf(rect.size.x * fill, 44.0), rect.size.y)))
		var x := rect.position.x + rect.size.x * red_from
		draw_line(Vector2(x, rect.position.y - 10), Vector2(x, rect.end.y + 10), UiKit.TEXT, 5.0)
		if strain > 0.0:
			draw_rect(Rect2(rect.position + Vector2(0, rect.size.y + 8), Vector2(rect.size.x * strain, 10)), UiKit.BAD)
