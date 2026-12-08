class_name SupporterPanel
extends Dialog
## Destekçi Paketi (Ersin'in kararı, 8 Aralık 2026; docs/gdd.md §11): Nine'nin dükkânının Ekstra sekmesindeki
## karttan açılır. Paketin içindekiler (her biri ikonuyla; yapıda Buz Gölü varken ilk karo o: contents), mağazanın yazdığı fiyatla SATIN AL, GERİ YÜKLE
## (Apple'ın kuralı) ve durum satırı (bekleniyor, vazgeçildi, ödeme bekliyor, mağaza yok, geri yüklendi).
## Paket alındıysa SATIN AL yerine "Sende · Teşekkürler!" ve dünyadaki süslerin düğmeleri (Tekir'in fuları,
## sandalın boyası: StoreRules seçenekleri; options_changed → main süsleri yeniler).
## Gelir kuralları: fiyat her zaman gerçek parayla yazar (bilinmiyorsa düğme fiyatsız gösterilmez, pasif); geri
## sayım, ısrar, "son fırsat" yok; panel yalnızca oyuncu açınca görünür.

## Fular ya da boya açılıp kapandı (main: _sync_supporter).
signal options_changed

const WIDTH := 1560.0
## Altı karo (Buz Gölü'yle) beş karonun eski genişliğine sığar: panel büyümez.
const TILE := Vector2(222, 236)
const TILE_GAP := 12
const TILE_ICON := 112.0
const BUTTON_H := 122.0
const BUY := Vector2(560, 122)
const RESTORE := Vector2(330, 122)
const TOGGLE := Vector2(300, 122)
## İçindekiler: [kimlik, yazının anahtarı] (ikonları _tile_icon).
const CONTENTS: Array[Array] = [["no_ads", "UI_SUPPORTER_NO_ADS"], ["outfit", "UI_SUPPORTER_OUTFIT"],
		["scarf", "UI_SUPPORTER_SCARF"], ["paint", "UI_SUPPORTER_PAINT"], ["frame", "UI_SUPPORTER_FRAME"]]
## Buz Gölü (B5): yazısında gölün rütbesi.
const ICE_CONTENT: Array = ["ice", "UI_SUPPORTER_ICE"]
## Durum satırının yazıları: Purchases'ın failed nedenleri ve geri yükleme.
const REASON_KEYS := { "cancelled": "UI_SUPPORTER_CANCELLED", "pending": "UI_SUPPORTER_PENDING",
		"error": "UI_SUPPORTER_ERROR", "offline": "UI_SUPPORTER_NO_STORE" }

var buy_button: Button
var restore_button: Button
var scarf_button: Button
var paint_button: Button

var _intro: Label
var _labels: Dictionary = {}
var _options: HBoxContainer
var _status: Label
## Paket alındıysa SATIN AL'ın yerinde: kalp ve "Sende · Teşekkürler!" (pasif gri düğme "olmuyor" gibi görünürdü).
var _owned: HBoxContainer
var _owned_label: Label
var _note: Label
## Durum satırının anahtarı (boş: yazı yok) ve değerleri.
var _status_key: String = ""


func _build() -> void:
	set_header(tr("UI_SUPPORTER_TITLE"), "love", WIDTH)
	_intro = UiKit.ink("", UiKit.SIZE_SMALL, UiKit.INK)
	_intro.name = "Intro"
	_intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro.custom_minimum_size = Vector2(WIDTH - 160.0, 0)
	body.add_child(_intro)
	var tiles := HBoxContainer.new()
	tiles.name = "Contents"
	tiles.alignment = BoxContainer.ALIGNMENT_CENTER
	tiles.add_theme_constant_override("separation", TILE_GAP)
	body.add_child(tiles)
	for c: Array in contents():
		tiles.add_child(_tile(str(c[0])))
	_options = HBoxContainer.new()
	_options.name = "Options"
	_options.alignment = BoxContainer.ALIGNMENT_CENTER
	_options.add_theme_constant_override("separation", 24)
	body.add_child(_options)
	scarf_button = _toggle("Scarf", StoreRules.SCARF)
	paint_button = _toggle("Paint", StoreRules.PAINT)
	_note = UiKit.ink("", 24, UiKit.INK_SOFT)
	_note.name = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.custom_minimum_size = Vector2(WIDTH - 160.0, 0)
	body.add_child(_note)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 24)
	body.add_child(foot)
	restore_button = UiKit.button("", UiKit.NEUTRAL, UiKit.SIZE_SMALL, RESTORE)
	restore_button.name = "Restore"
	restore_button.pressed.connect(_on_restore)
	foot.add_child(restore_button)
	buy_button = UiKit.button("", UiKit.SUCCESS, UiKit.SIZE_BODY, BUY)
	buy_button.name = "Buy"
	buy_button.pressed.connect(_on_buy)
	foot.add_child(buy_button)
	_owned = HBoxContainer.new()
	_owned.name = "Owned"
	_owned.alignment = BoxContainer.ALIGNMENT_CENTER
	_owned.custom_minimum_size = BUY
	_owned.add_theme_constant_override("separation", 12)
	foot.add_child(_owned)
	_owned.add_child(GameIcon.make("love", 72))
	_owned_label = UiKit.ink("", 40, UiKit.SUCCESS)
	_owned_label.add_theme_font_override("font", UiKit.display_font())
	_owned.add_child(_owned_label)
	_status = UiKit.ink("", UiKit.SIZE_SMALL, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_status.name = "Status"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(WIDTH - 160.0, 44)
	body.add_child(_status)
	Purchases.changed.connect(func() -> void:
		if visible:
			refresh())
	Purchases.failed.connect(func(_product: String, reason: String) -> void:
		_status_key = str(REASON_KEYS.get(reason, "UI_SUPPORTER_ERROR"))
		if visible:
			refresh())
	Purchases.restored.connect(func(count: int) -> void:
		if count < 0:
			_status_key = "UI_SUPPORTER_NO_STORE"
		elif Purchases.is_supporter():
			_status_key = "UI_SUPPORTER_RESTORED"
		else:
			_status_key = "UI_SUPPORTER_NOTHING"
		if visible:
			refresh())


func _tile(id: String) -> Control:
	var panel := PanelContainer.new()
	panel.name = "Item_" + id
	panel.custom_minimum_size = TILE
	panel.add_theme_stylebox_override("panel", UiKit.card_style(UiKit.CREAM_EDGE, 24, UiKit.CREAM_CARD, 3))
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	var holder := CenterContainer.new()
	holder.custom_minimum_size = Vector2(0, TILE_ICON)
	column.add_child(holder)
	holder.add_child(_tile_icon(id))
	var label := UiKit.ink("", 24, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(TILE.x - 30.0, 0)
	column.add_child(label)
	_labels[id] = label
	return panel


func _tile_icon(id: String) -> Control:
	var db := GameState.db
	match id:
		"ice":
			return GameIcon.make("zone:ice", TILE_ICON)
		"outfit":
			return OutfitIcon.make("hat", db.outfits.item("hat_captain"), TILE_ICON)
		"scarf":
			return GameIcon.make("cat", TILE_ICON)
		"paint":
			return GameIcon.make("boat", TILE_ICON)
		"frame":
			var mini := PhotoMode.MiniFrame.new()
			mini.kind = "gold"
			mini.custom_minimum_size = Vector2(TILE_ICON * 1.3, TILE_ICON * 0.9)
			mini.mouse_filter = Control.MOUSE_FILTER_IGNORE
			return mini
	# Geçiş reklamı yok: reklamın ikonu, üstünde kırmızı "yasak" işareti.
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(TILE_ICON, TILE_ICON)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := GameIcon.make("ad", TILE_ICON)
	holder.add_child(icon)
	var mark := NoMark.new()
	mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(mark)
	return holder


## "Yasak" işareti: kırmızı halka ve çapraz çizgi (panel durağan: bir kez çizilir).
class NoMark extends Control:
	const RED := Color("#e0483e")

	func _draw() -> void:
		var center := size * 0.5
		var r := minf(size.x, size.y) * 0.46
		draw_arc(center, r, 0.0, TAU, 40, RED, 9.0, true)
		var d := Vector2(r, r).normalized() * r
		draw_line(center - d, center + d, RED, 9.0, true)


func _toggle(id: String, option: String) -> Button:
	var b := UiKit.button("", UiKit.SECONDARY, UiKit.SIZE_SMALL, TOGGLE)
	b.name = id
	b.pressed.connect(func() -> void:
		var save := GameState.save
		StoreRules.set_option(save, option, not StoreRules.option_on(save, option))
		GameState.save_game()
		Sounds.play("equip")
		Sounds.haptic(10)
		options_changed.emit()
		refresh())
	_options.add_child(b)
	return b


## Paketin içindekiler: yapıda Buz Gölü varken önce o (IceLake.enabled), sonra CONTENTS.
static func contents(ice: bool = IceLake.enabled()) -> Array[Array]:
	var out: Array[Array] = []
	if ice:
		out.append(ICE_CONTENT)
	out.append_array(CONTENTS)
	return out


## İçindekilerin bir satırının yazısı (Buz Gölü'nde gölün rütbesiyle).
static func content_text(db: ContentDB, c: Array) -> String:
	var text := TranslationServer.translate(str(c[1]))
	return text % IceLake.rank_of(db) if str(c[0]) == "ice" else text


## Paketsizin giriş yazısı: Buz Gölü'nü anan (yapıda varken) ya da eski.
static func intro_key(ice: bool = IceLake.enabled()) -> String:
	return "UI_SUPPORTER_INTRO_ICE" if ice else "UI_SUPPORTER_INTRO"


## Dükkânın kartından: mağaza bağlı değilse ya da fiyat gelmediyse yeniden denenir.
func open_supporter() -> void:
	_status_key = ""
	Purchases.refresh()
	open()


func refresh() -> void:
	set_header(tr("UI_SUPPORTER_TITLE"), "love", WIDTH)
	var owned := Purchases.is_supporter()
	_intro.text = tr("UI_SUPPORTER_THANKS_INTRO") if owned else tr(intro_key())
	for c: Array in contents():
		(_labels[str(c[0])] as Label).text = content_text(GameState.db, c)
	_note.text = tr("UI_SUPPORTER_NOTE")
	_options.visible = owned
	if owned:
		var save := GameState.save
		scarf_button.text = UiKit.upper(tr("UI_SUPPORTER_SCARF_TOGGLE") % tr(
				"UI_SUPPORTER_ON" if StoreRules.cat_scarf(save) else "UI_SUPPORTER_OFF"))
		paint_button.text = UiKit.upper(tr("UI_SUPPORTER_PAINT_TOGGLE") % tr(
				"UI_SUPPORTER_ON" if StoreRules.boat_paint(save) else "UI_SUPPORTER_OFF"))
	restore_button.text = UiKit.upper(tr("UI_SUPPORTER_RESTORE"))
	restore_button.disabled = Purchases.busy
	var price := Purchases.price_text(StoreRules.SUPPORTER)
	buy_button.visible = not owned
	_owned.visible = owned
	_owned_label.text = UiKit.upper(tr("UI_SUPPORTER_OWNED"))
	if owned:
		buy_button.disabled = true
	elif Purchases.busy:
		buy_button.text = UiKit.upper(tr("UI_SUPPORTER_WAIT"))
		buy_button.disabled = true
	elif price.is_empty():
		buy_button.text = UiKit.upper(tr("UI_SUPPORTER_RETRY"))
		buy_button.disabled = false
	else:
		buy_button.text = UiKit.upper(tr("UI_SUPPORTER_BUY") % price)
		buy_button.disabled = false
	var key := _status_key
	if key.is_empty() and not owned and not Purchases.busy and price.is_empty():
		key = "UI_SUPPORTER_NO_STORE"
	_status.text = tr(key) if not key.is_empty() else ""


func _on_buy() -> void:
	Sounds.play("ui_tap")
	_status_key = ""
	if Purchases.price_text(StoreRules.SUPPORTER).is_empty():
		# Fiyat yok: mağazaya yeniden bağlan (YİNE DENE).
		Purchases.refresh()
		refresh()
		return
	Purchases.buy(StoreRules.SUPPORTER)
	refresh()


func _on_restore() -> void:
	Sounds.play("ui_tap")
	_status_key = ""
	Purchases.restore()
	refresh()


## Paket alındıysa SATIN AL'ın yerindeki yazı (bot; alınmadıysa boş).
func owned_text() -> String:
	return _owned_label.text if _owned.visible else ""


## Durum satırının yazısı (bot).
func status_text() -> String:
	return _status.text
