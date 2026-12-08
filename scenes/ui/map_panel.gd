class_name MapPanel
extends Dialog
## Göl haritası (docs/gdd.md §10.1): HUD'daki harita düğmesiyle açılır (ilk balıktan sonra; olta
## sudayken gizli). Göl gerçek verisinden çizilir (MapView): bölgelerin rozeti ve adı, kilitli
## bölgede kilit ve neden, "Buradasın", Nine'nin dükkânı, kapalı çitler ve şamandıralar, Ersin'in
## çıkartmaları; çerçevesi Ersin'in harita kâğıdı (yoksa kodla çizilen çerçeve). Bir bölgenin rozetine
## dokununca bölge kartı açılır (zone_requested → main ZonePanel'i açar: o bölgenin balıkları ve oranları, GİT ya
## da kilidin nedeni; GİT haritayı kapatıp oraya geçirir). Başlıkta öteki gölün düğmesi (Buz Gölü, docs/gdd.md
## §10.10; IceLake.enabled() iken): girilebiliyorsa lake_requested, paketsizde Destekçi panelini açar (yalnızca bilgi),
## rütbe yetmezse notta nedeni.

signal zone_requested(zone_id: String)
signal lake_requested(spot_id: String)
signal supporter_requested

## Haritanın en büyük boyu (gölün oranıyla küçülür) ve panelin en dar genişliği. Yükseklik telefonda
## (iPhone 14, alt güvenli payla) panel küçülmeden sığacak kadar: kapatma düğmesi 122 birim kalır.
const MAP := Vector2(1500, 660)
const MIN_WIDTH := 1000.0
## Panelin iç payları ve haritanın çerçevesi (genişliğe eklenir).
const FRAME_PAD := 110.0
## Kodla çizilen çerçevenin iç payı (MAP ve FRAME_PAD bununla ölçüldü) ve harita kâğıdının köşe
## payının ekrandaki boyu. Kâğıdın payı daha kalın: harita o kadar küçülür, panelin boyu aynı kalır.
const FRAME_MARGIN := 6.0
const PAPER_CORNER := 70.0

## Haritanın gölü (main verir), balıkçının yeri ve bölgesi, işaretler (dükkân, Dede).
var spot_id: String = ""
var zone_id: String = ""
var here := Vector2.ZERO
var marks: Array[Dictionary] = []

var view: MapView
var _note: Label
var _frame_style: StyleBox


func _build() -> void:
	set_header(tr("UI_MAP"), "map", MIN_WIDTH)
	var frame := PanelContainer.new()
	var sb := UiKit.card_style(Color("#8a6136"), 20, Color("#e9dcb8"), 6)
	sb.set_content_margin_all(FRAME_MARGIN)
	_frame_style = UiKit.framed("map_paper", sb, PAPER_CORNER)
	frame.add_theme_stylebox_override("panel", _frame_style)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	body.add_child(frame)
	view = MapView.new()
	view.custom_minimum_size = MAP
	view.zone_pressed.connect(_on_zone)
	frame.add_child(view)
	_note = UiKit.ink("", 28, UiKit.INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	body.add_child(_note)


## Açar: balıkçının yeri ve bölgesi, işaretler ([{ "kind": "shop" | "dede", "pos": Vector2 }]).
func open_map(position: Vector2, current: String, map_marks: Array[Dictionary]) -> void:
	here = position
	zone_id = current
	marks = map_marks
	open()


func refresh() -> void:
	_note.text = tr("UI_MAP_HINT")
	_sync_lake()
	view.show_lake(GameState.db, GameState.save, spot_id, here, zone_id, marks)
	# Harita gölün oranında: boş kâğıt payı kalmasın.
	var extra := _frame_extra()
	view.custom_minimum_size = view.fitted_size(MAP - extra)
	set_header(tr("UI_MAP"), "map", maxf(MIN_WIDTH, view.custom_minimum_size.x + FRAME_PAD + extra.x))


## Öteki göl: ana göldeyken Buz Gölü, Buz Gölü'ndeyken ana göl.
func other_lake() -> String:
	var db := GameState.db
	return db.main_spot if spot_id != db.main_spot else IceLake.ID


## Başlıktaki göl düğmesi (her açılışta yeniden: rengi kilide göre). Buz Gölü yapıda kapalıysa yok.
func _sync_lake() -> void:
	for child in header_extra.get_children():
		header_extra.remove_child(child)
		child.queue_free()
	var db := GameState.db
	var target := other_lake()
	if not IceLake.enabled() or db.spot(IceLake.ID).is_empty():
		return
	var ice := target == IceLake.ID
	var locked := not IceLake.is_open(db, GameState.save, target)
	header_extra.add_child(GameIcon.make("zone:ice" if ice else "zone:" + str(db.zones_of(target)[0]["id"]), 96))
	var button := UiKit.button(UiKit.upper(tr("SPOT_" + target)),
			UiKit.NEUTRAL if locked else UiKit.SECONDARY, UiKit.SIZE_BODY, Vector2(0, 122))
	button.name = "Lake"
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(_on_lake.bind(target))
	header_extra.add_child(button)


func _on_lake(target: String) -> void:
	var db := GameState.db
	match IceLake.lock_reason(db, GameState.save, target):
		"":
			Sounds.play("ui_tap")
			lake_requested.emit(target)
		"supporter":
			Sounds.play("ui_tap")
			_note.text = tr("UI_ICE_LOCK_SUPPORTER")
			supporter_requested.emit()
		"rank":
			Sounds.play("error")
			_note.text = tr("UI_ICE_LOCK_RANK") % IceLake.rank_of(db, target)


## Çerçevenin (kâğıdın) payının kodla çizilen çerçevenin payından fazlası (iki yan toplam).
func _frame_extra() -> Vector2:
	var pad := Vector2(_frame_style.get_margin(SIDE_LEFT) + _frame_style.get_margin(SIDE_RIGHT),
			_frame_style.get_margin(SIDE_TOP) + _frame_style.get_margin(SIDE_BOTTOM))
	return (pad - Vector2.ONE * FRAME_MARGIN * 2.0).max(Vector2.ZERO)


## Bölgenin kartı (kilitli bölgede de: balıkları ve nedeni); kilitliyse rozet de sallanır.
func _on_zone(id: String) -> void:
	var db := GameState.db
	var z := db.zone(spot_id, id)
	if z.is_empty():
		return
	Sounds.play("ui_tap")
	if not Zones.lock_reason(db, GameState.save, z).is_empty():
		view.shake(id)
	zone_requested.emit(id)
