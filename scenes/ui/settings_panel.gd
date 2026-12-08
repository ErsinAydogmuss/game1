class_name SettingsPanel
extends Dialog
## Ayarlar: ses efektleri, müzik, titreşim, grafik (Düşük / Orta / Yüksek: GraphicsRules), dil ve yanında
## GİZLİLİK (reklamlar: privacy_requested);
## başlıkta HİKÂYE (açılış filmi yeniden:
## story_requested; olta boşken, main açmadan önce story_ready verir), Gölün Bekçisi bırakıldıysa BİTİŞ (bitiş
## filmi ve jenerik: ending_requested) ve "Nasıl oynanır?" (rehber: help_requested). (Kazı'dan uyarlandı.)
## Sürüm yazısına arka arkaya 5 kez dokununca ölçüm açılır ya da kapanır (HUD'da FPS, çizim ve
## üçgen sayısı; telefonda hız ölçümü: docs/iphone-kurulum.md). Ölçüm açıkken geliştirme sürümünde
## üç satır daha görünür (normalde panel küçülmeden sığsın): deneme düğmeleri (hepsini aç, para,
## rütbe atlama: rank_up_requested, main gerçek akışla atlatır), canlı dünya (vakit, hava, sevgi, istek bitir,
## sır: time_requested, weather_requested, love_requested, finish_request_requested, secret_requested) ve kaydı
## sıfırlama.

## Bir rütbe atlatılsın (geliştirme sürümü; main gerçek akışla: bildirim, açılan yer, Dede).
signal rank_up_requested
## Açılış filmi yeniden izlensin (main iskelede baştan oynatır; kayıt değişmez).
signal story_requested
## Fotoğraf modu (Dalga 5; başlıktaki kamera düğmesi; olta boşken: photo_ready).
signal photo_requested
## Bitiş filmi ve jenerik yeniden izlensin (Gölün Bekçisi bir kez bırakıldıysa; kayıt ve saat değişmez).
signal ending_requested
## Geliştirme sürümü (Dalga 4): saat sonraki vakte, bugünün havası sıradakine, göl sevgisi artsın
## (main gerçek akışla: oranlar, garanti, bildirim).
signal time_requested
signal weather_requested
signal love_requested
signal finish_request_requested
## Geliştirme sürümü (Gölün Sırrı): altın istek biter ya da sıradaki şişe hemen çıkar (main: gerçek akışla).
signal secret_requested
## Reklamlar ve gizlilik (Dil satırındaki GİZLİLİK; main "Reklamlar hakkında" kartını bilgi olarak açar: gizlilik
## politikası, reklam seçimleri, lisanslar).
signal privacy_requested

## Satır düğmelerinin yüksekliği: en az 122 birim (iPhone'da ~44 pt, Apple'ın önerdiği dokunma boyu).
const ROW_BUTTON := Vector2(300, 122)
## Yarım satırdaki açma / kapama düğmesi (ses ve müzik tek satırda).
const HALF_BUTTON := Vector2(220, 122)
## Grafik satırının üç düğmesi (seviye başına bir düğme; satır panelin genişliğine sığsın).
const GRAPHICS_BUTTON := Vector2(240, 122)
const GRAPHICS_KEYS := { GraphicsRules.LOW: "UI_GRAPHICS_LOW", GraphicsRules.MEDIUM: "UI_GRAPHICS_MEDIUM",
		GraphicsRules.HIGH: "UI_GRAPHICS_HIGH" }
## Geliştirme satırındaki para düğmeleri (dükkânda takım denemek için).
const DEBUG_COINS: Array[int] = [1000, 10000]
## Geliştirme satırının SEVGİ + düğmesi bu kadar göl sevgisi ekler (seviye eşiklerini denemek için).
const DEBUG_LOVE := 50
## Başlıktaki oyun logosunun kutusu (kapat düğmesinin boyunda: başlık uzamasın).
const LOGO := Vector2(170, 122)
## Panelin genişliği (başlıkta logo, başlık, HİKÂYE, "Nasıl oynanır?" ve kapat düğmesi).
const WIDTH := 1300.0
## Ölçümü açan dokunuş sayısı ve iki dokunuş arasındaki en uzun süre (sn).
const PERF_TAPS := 5
const TAP_GAP := 0.8

var _rows: VBoxContainer
## Başlıktaki "Nasıl oynanır?" düğmesi (rehberin ana girişi; yazısı refresh'te) ve HİKÂYE düğmesi
## (olta suda, kart açık ya da film oynarken pasif: story_ready).
var _guide: Button
var _story: Button
var story_ready: bool = true
var _photo: Button
var photo_ready: bool = true
## BİTİŞ (bitiş filmi; yalnızca Bekçi göle bırakıldıysa görünür, HİKÂYE gibi story_ready'yle).
var _ending: Button
var _taps: int = 0
var _since_tap: float = 0.0


func _build() -> void:
	set_header(tr("UI_SETTINGS"), "settings", WIDTH)
	# Başlıkta ayar ikonu yerine oyunun logosu (Ersin'in; yoksa ikon kalır).
	var logo := ItemArt.art("logo.png")
	if logo != null:
		var rect := TextureRect.new()
		rect.texture = logo
		rect.custom_minimum_size = LOGO
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_icon.get_parent().add_child(rect)
		_icon.get_parent().move_child(rect, _icon.get_index())
		_icon.visible = false
	# Fotoğraf modu: başlıkta kamera düğmesi (122; Dalga 5).
	_photo = Button.new()
	_photo.name = "Photo"
	_photo.custom_minimum_size = Vector2(122, 122)
	_photo.focus_mode = Control.FOCUS_NONE
	UiKit.style_button(_photo, UiKit.SECONDARY)
	var lens := GameIcon.make("camera", 84)
	lens.position = Vector2(19, 19)
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photo.add_child(lens)
	_photo.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		close_panel()
		photo_requested.emit())
	header_extra.add_child(_photo)
	# Hikâye ve rehber: başlıkta yazılı düğmeler (satır eklenince panel telefonda küçülürdü; başlıkta yer var).
	_story = UiKit.button("", UiKit.SECONDARY, UiKit.SIZE_SMALL, Vector2(0, 122))
	_story.name = "Story"
	_story.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		close_panel()
		story_requested.emit())
	header_extra.add_child(_story)
	_ending = UiKit.button("", UiKit.SECONDARY, UiKit.SIZE_SMALL, Vector2(0, 122))
	_ending.name = "Ending"
	_ending.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		close_panel()
		ending_requested.emit())
	header_extra.add_child(_ending)
	_guide = UiKit.button("", UiKit.SECONDARY, UiKit.SIZE_SMALL, Vector2(0, 122))
	_guide.name = "Guide"
	_guide.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		help_requested.emit("basics"))
	header_extra.add_child(_guide)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 12)
	body.add_child(_rows)
	GameState.changed.connect(func() -> void:
		if visible:
			refresh())


func refresh() -> void:
	set_header(tr("UI_SETTINGS"), "settings", WIDTH)
	_story.text = UiKit.upper(tr("UI_STORY_REPLAY"))
	_story.disabled = not story_ready
	_photo.disabled = not photo_ready
	_ending.text = UiKit.upper(tr("UI_ENDING_REPLAY"))
	_ending.visible = GameState.save.keeper > 0
	_ending.disabled = not story_ready
	_guide.text = UiKit.upper(tr("UI_GUIDE_OPEN"))
	clear(_rows)
	var settings := GameState.save.settings
	# Ses ve müzik tek satırda (grafik satırına yer: panel telefonda küçülmeden sığsın).
	var sound := HBoxContainer.new()
	sound.add_theme_constant_override("separation", 18)
	_rows.add_child(sound)
	_half_toggle(sound, tr("UI_SET_SFX"), "sound", bool(settings.get("sfx", true)),
			func(on: bool) -> void: GameState.set_setting("sfx", on))
	_half_toggle(sound, tr("UI_SET_MUSIC"), "music", bool(settings.get("music", true)),
			func(on: bool) -> void: GameState.set_setting("music", on))
	_toggle(tr("UI_SET_VIBRATION"), "vibration", bool(settings.get("vibration", true)),
			func(on: bool) -> void: GameState.set_setting("vibration", on))
	_graphics_row()
	var lang := _row(tr("UI_SET_LANGUAGE"), "globe")
	var lang_button := UiKit.button(tr("UI_LANG_NAME"), UiKit.SECONDARY, UiKit.SIZE_BODY, ROW_BUTTON)
	lang_button.pressed.connect(func() -> void: GameState.toggle_locale())
	lang.add_child(lang_button)
	# Gizlilik (reklamlar): Dil satırında (yeni satır panelin telefonda küçülmesine yol açardı).
	var privacy := UiKit.button(tr("UI_SET_PRIVACY"), UiKit.NEUTRAL, UiKit.SIZE_BODY, ROW_BUTTON)
	privacy.name = "Privacy"
	privacy.icon = ItemArt.ui("lock")
	privacy.add_theme_constant_override("icon_max_width", 56)
	privacy.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		privacy_requested.emit())
	lang.add_child(privacy)
	# Oyunun adı ve sürüm (eskiden HUD'un sol üstündeydi; orada artık para, kova ve rütbe var).
	# Arka arkaya 5 dokunuş ölçümü açar ya da kapatır.
	var text := "%s · %s" % [tr("UI_GAME_TITLE"),
			tr("UI_VERSION") % str(ProjectSettings.get_setting("application/config/version", "0"))]
	if bool(settings.get("perf", false)):
		text += " · " + tr("UI_PERF_ON")
	var version := UiKit.ink(text, UiKit.SIZE_SMALL, UiKit.INK_SOFT)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.mouse_filter = Control.MOUSE_FILTER_STOP
	version.gui_input.connect(_on_version_input)
	_rows.add_child(version)
	if OS.is_debug_build() and bool(settings.get("perf", false)):
		_debug_row()
		_world_row()
		var reset := _row(tr("UI_DEBUG_RESET"), "close")
		var reset_button := UiKit.button(tr("UI_DEBUG_RESET"), UiKit.DANGER, UiKit.SIZE_SMALL, ROW_BUTTON)
		# Tek dokunuş kaydı silmesin: ilk dokunuş sorar, 3 sn içinde ikincisi siler.
		var armed: Array[bool] = [false]
		reset_button.pressed.connect(func() -> void:
			if not armed[0]:
				armed[0] = true
				reset_button.text = UiKit.upper(tr("UI_DEBUG_RESET_SURE"))
				get_tree().create_timer(3.0).timeout.connect(func() -> void:
					armed[0] = false
					if is_instance_valid(reset_button):
						reset_button.text = UiKit.upper(tr("UI_DEBUG_RESET")))
				return
			close_panel()
			GameState.reset_save())
		reset.add_child(reset_button)


func _process(delta: float) -> void:
	_since_tap += delta


## Grafik kalitesi: üç düğme (seçili yeşil; pasif gri görünürdü; bot adıyla bulur: Graphics_<seviye>). Seçilince
## main uygular (GameState.changed → _apply_graphics).
func _graphics_row() -> void:
	var row := _row(tr("UI_SET_GRAPHICS"), "gem")
	var current := GameState.graphics_level()
	for level: String in GraphicsRules.LEVELS:
		var chosen := level == current
		var b := UiKit.button(tr(str(GRAPHICS_KEYS[level])), UiKit.SUCCESS if chosen else UiKit.NEUTRAL,
				UiKit.SIZE_BODY, GRAPHICS_BUTTON)
		b.name = "Graphics_" + level
		b.pressed.connect(func() -> void: GameState.set_setting("graphics", level))
		row.add_child(b)


## Sürüm yazısına dokunuş (parmak kalkınca): arka arkaya PERF_TAPS dokunuşta ölçüm açılır ya da kapanır.
func _on_version_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	_taps = _taps + 1 if _since_tap <= TAP_GAP else 1
	_since_tap = 0.0
	if _taps < PERF_TAPS:
		return
	_taps = 0
	Sounds.play("ui_tap")
	Sounds.haptic(20)
	GameState.set_setting("perf", not bool(GameState.setting("perf", false)))


## Geliştirme sürümünün deneme düğmeleri, tek satırda: hepsini aç, para ekle, bir rütbe atla (en
## yüksek rütbede pasif), Destekçi Paketi'ni ver ya da sil. Satır sayısı ölçüm açıkken de aynı kalsın diye etiketsiz.
func _debug_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_rows.add_child(row)
	_debug_button(row, "DebugUnlock", tr("UI_DEBUG_UNLOCK_GO")).pressed.connect(_unlock_zones)
	for amount: int in DEBUG_COINS:
		_debug_button(row, "DebugCoins%d" % amount, tr("UI_DEBUG_COINS") % UiKit.format_int(amount)).pressed.connect(
				_add_coins.bind(amount))
	var rank := _debug_button(row, "DebugRankUp", tr("UI_DEBUG_RANK_UP"))
	rank.disabled = Rank.rank(GameState.db, GameState.save) >= GameState.db.max_rank()
	rank.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		rank_up_requested.emit())
	# Destekçi Paketi: verir ya da kayıttan siler (mağazasız deneme; Purchases.debug_toggle).
	var supporter := _debug_button(row, "DebugSupporter", tr("UI_DEBUG_SUPPORTER_OFF") if Purchases.is_supporter()
			else tr("UI_DEBUG_SUPPORTER_ON"))
	supporter.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		Purchases.debug_toggle()
		refresh())


## Geliştirme sürümünün canlı dünya satırı (Dalga 4; telefonda vakit, hava, sevgi, istekler ve sırrı denemek
## için): VAKİT + (sonraki vakit), HAVA (bugünün havası sıradakine), SEVGİ + (göl sevgisi), İSTEK BİTİR (Dede'nin
## ilk bitmemiş isteği biter ve öder; istek yoksa pasif), SIR + (altın istek biter ya da sıradaki şişe çıkar; mektuplar
## bitince sıradaki bölge canavarı tutulmuş sayılır;
## mektuplar ve parçalar bitince pasif).
func _world_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_rows.add_child(row)
	_debug_button(row, "DebugTime", tr("UI_DEBUG_TIME")).pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		time_requested.emit())
	_debug_button(row, "DebugWeather", tr("UI_DEBUG_WEATHER")).pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		weather_requested.emit())
	_debug_button(row, "DebugLove", tr("UI_DEBUG_LOVE") % UiKit.format_int(DEBUG_LOVE)).pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		love_requested.emit())
	var finish := _debug_button(row, "DebugRequest", tr("UI_DEBUG_REQUEST"))
	finish.disabled = Requests.daily(GameState.db, GameState.save).is_empty() \
			and Requests.golden(GameState.db, GameState.save).is_empty()
	finish.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		finish_request_requested.emit())
	var secret := _debug_button(row, "DebugSecret", tr("UI_DEBUG_SECRET"))
	secret.disabled = Secret.next_letter(GameState.save) < 0 and Requests.golden(GameState.db, GameState.save).is_empty() \
			and Bosses.all_caught(GameState.save)
	secret.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		secret_requested.emit())


## Satırı eşit paylaşan düğme (bot adıyla bulur: dokunuştan sonra satırlar yeniden kurulur).
func _debug_button(row: HBoxContainer, id: String, text: String) -> Button:
	var b := UiKit.button(text, UiKit.SECONDARY, UiKit.SIZE_SMALL, Vector2(0, ROW_BUTTON.y))
	b.name = id
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(b)
	return b


## Geliştirme sürümü: para eklenir (dükkânda takım denemek için).
func _add_coins(amount: int) -> void:
	GameState.save.coins += amount
	Sounds.play("coins")
	Sounds.haptic(20)
	GameState.save_game()
	GameState.changed.emit()


## Geliştirme sürümü: rütbe en yüksek bölgenin rütbesine çıkar; sandal, tekniklerin ilk kamışları ve
## ilk tuzak verilir (bütün bölgeler ve teknikler açılır; telefonda her bölgede ölçüm ve deneme için).
## Para ve defter değişmez.
func _unlock_zones() -> void:
	var db := GameState.db
	var save := GameState.save
	var top := 1
	for z in db.zones_of(db.main_spot):
		top = maxi(top, int(z["rank"]))
	# Buz Gölü'nün rütbesi de (paketi DESTEKÇİ düğmesi verir).
	if not db.spot(IceLake.ID).is_empty():
		top = maxi(top, IceLake.rank_of(db))
	save.xp = maxi(save.xp, db.rank_xp[top - 1])
	if not Zones.BOAT in save.owned:
		save.owned.append(Zones.BOAT)
	# Telefonda bütün teknikleri denemek için tekniklerin ilk kamışı ve ilk tuzak da verilir.
	for t: String in ContentDB.TECHNIQUES:
		var rods := db.rods_of(t)
		if t != "float" and not rods.is_empty() and not Economy.technique_ready(db, save, t):
			save.owned.append(str(rods[0]["id"]))
			Economy.equip(db, save, str(rods[0]["id"]))
	if TrapSim.owned(db, save) == 0 and not TrapSim.next_trap(db, save).is_empty():
		save.owned.append(str(TrapSim.next_trap(db, save)["id"]))
	Sounds.play("ui_tap")
	GameState.save_game()
	GameState.changed.emit()


func _row(text: String, icon_kind: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	_rows.add_child(row)
	row.add_child(GameIcon.make(icon_kind, 72))
	var label := UiKit.ink(text, UiKit.SIZE_BODY)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return row


## Satırın yarısında açma / kapama (ikon, yazı, düğme).
func _half_toggle(row: HBoxContainer, text: String, icon_kind: String, on: bool, apply: Callable) -> void:
	var half := HBoxContainer.new()
	half.add_theme_constant_override("separation", 18)
	half.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(half)
	half.add_child(GameIcon.make(icon_kind, 72))
	var label := UiKit.ink(text, UiKit.SIZE_BODY)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	half.add_child(label)
	var b := UiKit.button(tr("UI_ON") if on else tr("UI_OFF"), UiKit.SUCCESS if on else UiKit.NEUTRAL,
			UiKit.SIZE_BODY, HALF_BUTTON)
	b.pressed.connect(func() -> void: apply.call(not on))
	half.add_child(b)


func _toggle(text: String, icon_kind: String, on: bool, apply: Callable) -> void:
	var row := _row(text, icon_kind)
	var b := UiKit.button(tr("UI_ON") if on else tr("UI_OFF"), UiKit.SUCCESS if on else UiKit.NEUTRAL,
			UiKit.SIZE_BODY, ROW_BUTTON)
	b.pressed.connect(func() -> void: apply.call(not on))
	row.add_child(b)
