class_name AdNoticePanel
extends Dialog
## "Reklamlar hakkında" (Kazı'nın v0.14 kartı; KVKK aydınlatması): reklamlar ilk kez yüklenmeden önce bir kez (Ads:
## ısınmadan sonra, olta boşken): oyun neden reklam gösterir, reklamları kim sunar, hangi bilgiler gider, seçimler
## nereden değişir. ANLADIM ya da kapatınca main reklamları başlatır (Ads.start: AB'de Google'ın onay penceresi,
## iPhone'da izleme izni ondan sonra). GİZLİLİK POLİTİKASI sayfayı açar.
## Ayarlar'ın GİZLİLİK düğmesi aynı kartı bilgi olarak açar (open_info): ANLADIM yerine REKLAM SEÇİMLERİ (Google'ın
## formu; yalnızca gerektiğinde: Ads.privacy_options_required) ve LİSANSLAR (licenses_requested).
## Oyuncu istatistikleri (Stats; sunucu ayarlıysa: Stats.available): yazının altında satır: ne toplandığı, oyuncu
## numarası (silme isteği için) ve AÇIK / KAPALI (Stats.set_allowed); ilk kartta da (aydınlatma) ve bilgi kartında.
## Satır ekranda açılınca Stats.mark_told (görmeden rapor gitmez). Kartı eski sürümde görmüş oyuncuya main bir kez
## open_stats ile açar: ANLADIM'lı, kapanınca reklamlar yeniden başlamaz.

signal licenses_requested

const WIDTH := 1300.0
const ICON := 190.0
const BUTTON_H := 122.0
const STATS_ICON := 100.0
const STATS_BUTTON := 260.0

var ok_button: Button
var policy_button: Button
var choices_button: Button
var licenses_button: Button
## Oyuncu istatistiklerinin satırı ve düğmesi (Stats.available değilse gizli).
var stats_row: HBoxContainer
var stats_button: Button
## Ayarlar'dan bilgi olarak mı açıldı (kapanınca reklamlar başlamaz: zaten başlamış ya da kapalı).
var info: bool = false
## İstatistiklerin bir kezlik kartı (open_stats): info gibi reklamları başlatmaz, ANLADIM'lı.
var stats_intro: bool = false

var _text: Label
var _stats_title: Label
var _stats_text: Label


func _build() -> void:
	set_header(tr("UI_ADS_NOTICE_TITLE"), "ad", WIDTH)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	body.add_child(row)
	row.add_child(GameIcon.make("ad", ICON))
	_text = UiKit.ink("", UiKit.SIZE_SMALL + 2, UiKit.INK)
	_text.name = "Text"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.custom_minimum_size = Vector2(WIDTH - ICON - 140.0, 0)
	row.add_child(_text)
	_build_stats()
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 20)
	body.add_child(buttons)
	policy_button = _button("Policy", UiKit.NEUTRAL, buttons)
	policy_button.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		OS.shell_open(Ads.PRIVACY_URL))
	choices_button = _button("Choices", UiKit.NEUTRAL, buttons)
	choices_button.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		Ads.show_privacy_options())
	licenses_button = _button("Licenses", UiKit.NEUTRAL, buttons)
	licenses_button.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		licenses_requested.emit())
	ok_button = _button("Ok", UiKit.SUCCESS, buttons)
	ok_button.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		close_panel())


## Oyuncu istatistiklerinin satırı: ikon, başlık ve oyuncu numarası, kısa açıklama, AÇIK / KAPALI.
func _build_stats() -> void:
	stats_row = HBoxContainer.new()
	stats_row.name = "Stats"
	stats_row.add_theme_constant_override("separation", 30)
	body.add_child(stats_row)
	var icon := GameIcon.make("trophy", STATS_ICON)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats_row.add_child(icon)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_row.add_child(column)
	_stats_title = UiKit.ink("", UiKit.SIZE_BODY, UiKit.INK)
	_stats_title.name = "StatsTitle"
	column.add_child(_stats_title)
	_stats_text = UiKit.ink("", UiKit.SIZE_SMALL, UiKit.INK_SOFT)
	_stats_text.name = "StatsText"
	_stats_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_text.custom_minimum_size = Vector2(WIDTH - STATS_ICON - STATS_BUTTON - 150.0, 0)
	column.add_child(_stats_text)
	stats_button = UiKit.button("", UiKit.SUCCESS, UiKit.SIZE_BODY, Vector2(STATS_BUTTON, BUTTON_H))
	stats_button.name = "StatsToggle"
	stats_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats_button.pressed.connect(func() -> void:
		Sounds.play("ui_tap")
		Stats.set_allowed(not Stats.allowed())
		_sync_stats())
	stats_row.add_child(stats_button)


func _sync_stats() -> void:
	stats_row.visible = Stats.available()
	if not stats_row.visible:
		return
	var id := Stats.short_id()
	_stats_title.text = tr("UI_SET_STATS") if id.is_empty() else "%s · %s" % [tr("UI_SET_STATS"), tr("UI_STATS_ID") % id]
	_stats_text.text = tr("UI_STATS_NOTICE")
	var on := Stats.allowed()
	stats_button.text = UiKit.upper(tr("UI_ON") if on else tr("UI_OFF"))
	UiKit.style_button(stats_button, UiKit.SUCCESS if on else UiKit.NEUTRAL)


func _button(id: String, color: Color, parent: HBoxContainer) -> Button:
	var b := UiKit.button("", color, UiKit.SIZE_SMALL, Vector2(0, BUTTON_H))
	b.name = id
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b


## İlk kez: ANLADIM'la (kapanınca main reklamları başlatır).
func open_notice() -> void:
	info = false
	stats_intro = false
	open()
	_mark_told()


## Kartı eski sürümde görmüş oyuncuya bir kez (1.2.1): istatistik satırıyla, ANLADIM'la; reklamlar zaten başladı.
func open_stats() -> void:
	info = true
	stats_intro = true
	open()
	_mark_told()


## Ayarlar'dan: gizlilik politikası, reklam seçimleri (gerekirse) ve lisanslar.
func open_info() -> void:
	info = true
	stats_intro = false
	open()
	_mark_told()


func _mark_told() -> void:
	if stats_row.visible:
		Stats.mark_told()


func refresh() -> void:
	set_header(tr("UI_ADS_NOTICE_TITLE"), "ad", WIDTH)
	_text.text = tr("UI_ADS_NOTICE_BODY")
	policy_button.text = UiKit.upper(tr("UI_PRIVACY_POLICY"))
	choices_button.text = UiKit.upper(tr("UI_SET_PRIVACY_OPTIONS"))
	choices_button.visible = info and not stats_intro and Ads.privacy_options_required()
	licenses_button.text = UiKit.upper(tr("UI_LICENSES"))
	licenses_button.visible = info and not stats_intro
	ok_button.text = UiKit.upper(tr("UI_ADS_NOTICE_OK"))
	ok_button.visible = not info or stats_intro
	_sync_stats()
