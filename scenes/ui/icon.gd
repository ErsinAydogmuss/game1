class_name GameIcon
extends Control
## Oyun ikonu. Görseli varsa (assets/icons/ui, kullanıcının ChatGPT çizimleri) onu çizer;
## yoksa 100×100'lük bir tasarım alanında kodla çizer ve boyuta ölçekler. (Kazı'dan uyarlandı.)
## kind: coin, star, star_empty, close, book, settings, lock, question, hand, burst, trophy,
## sound, music, vibration, globe, up, down, rod, reel, line, bait, net, bucket, aquarium,
## bobber, hook, fish, shop, gem, map, sell (para kesesi), release (göle dönen balık), pin (haritada
## "buradasın"). Yalnızca görselle çizilenler (görseli yoksa çağıran başka ikon seçer): anchor
## ("Kıyıya dön"), compass, buoy, signpost (harita). Vakit, hava, çay, sevgi ve istek ikonları (phase_*,
## weather_*, tea, love, requests; Dalga 4) görseli yoksa SkyIcons'la tek üçgen dizisiyle çizilir.
## "fish:<id>" balık portresini, "rarity:<şekil>" nadirlik simgesini (circle, triangle,
## diamond, star, sparkle, medallion; görseli yoksa şekil tint renginde), "zone:<bölge>" bölge
## rozetini (görseli yoksa kodla: iskele, kamış, nilüfer, kaya, dere, şamandıra), "item:<eşya>" eşyanın
## görselini (çöp, kerevit, Gölün Sırrı'nın eşyaları; ItemArt.item) çizer. Görseli yoksa sırrın eşyaları
## (mektup, harita parçası, altın hamur) kodla, ötekiler soru işaretiyle. "bottle": Gölün Sırrı'nın şişesi (haritada,
## bildirimde, rehberde; Ersin'in mesajlı şişe görseli, yoksa kodla). "ad": ödüllü reklamın teklifi (oynat üçgenli
## ekran; AdOffer).

## Kodla çizilebilen ikonlar (görseli yoksa). Bilinmeyen ad soru işareti çizer (boş kalmasın);
## takımın "kind"ı bunlardan biri olmalı (test_content_db denetler).
const DRAWN: Array[String] = ["coin", "star", "star_empty", "close", "down", "up", "sound", "music",
		"vibration", "globe", "book", "settings", "question", "hand", "rod", "reel", "line", "bait",
		"net", "bobber", "hook", "fish", "bucket", "shop", "gem", "burst", "trophy", "lock", "map", "sell",
		"release", "pin", "boat", "trap", "reroll", "bottle", "x_mark", "donation_box", "wardrobe", "camera", "cat",
		"ad"]

## Kod adı -> görsel adı (assets/icons/ui/<ad>.png).
const ART_NAMES := {
	"coin": "coin", "close": "close", "star": "star", "star_empty": "star_empty", "book": "book",
	"settings": "settings", "lock": "lock", "question": "question", "hand": "hand", "burst": "burst",
	"trophy": "trophy", "rod": "rod", "reel": "reel", "bait": "bait", "bucket": "bucket",
	"aquarium": "aquarium", "hook": "hook", "shop": "shop", "map": "map", "sell": "sell",
	"release": "release", "pin": "pin", "anchor": "anchor", "compass": "compass", "buoy": "buoy",
	"signpost": "signpost", "tech_float": "tech_float", "tech_spin": "tech_spin", "tech_bottom": "tech_bottom",
	"tech_fly": "tech_fly", "tech_trap": "tech_trap", "tech_ice": "tech_ice", "tackle_bag": "tackle_bag",
	# Dalga 4 (Parti 5a): vakitler, havalar, çay, göl sevgisi, istekler (görseli yoksa SkyIcons çizer).
	"phase_morning": "phase_morning", "phase_noon": "phase_noon", "phase_evening": "phase_evening",
	"phase_night": "phase_night", "weather_clear": "weather_clear", "weather_cloudy": "weather_cloudy",
	"weather_rain": "weather_rain", "weather_fog": "weather_fog", "weather_storm": "weather_storm",
	"tea": "tea", "love": "love", "requests": "requests", "lantern": "lantern_lit",
	# Dalga 5 (Parti 5b): akvaryumun bağış kutusu (görseli yoksa kodla).
	"donation_box": "donation_box", "wardrobe": "wardrobe", "camera": "camera", "cat": "cat_tekir", "gift": "gift",
	# Buz Gölü (Parti 6): eylem düğmesinin DELİK AÇ, OYNAT ve İNDİR'i (görseli yoksa kodla patlama, yukarı, aşağı).
	"ice_drill": "ice_drill", "ice_jig": "ice_jig", "ice_drop": "ice_drop",
}
## Arayüz görseli olmayan kod adları -> takım resmi (assets/icons/gear/<ad>.png): dükkânın
## Misina, Yem, Ekstra ve tekniğe özel sekmeleri (yapay yem, kurşun, sinek).
const GEAR_ART := {"line": "line_braid", "bait": "bait_worm", "net": "net", "boat": "boat", "lure": "lure_spoon",
		"rig": "sinker", "fly": "fly_dry", "trap": "trap", "jig": "jig_balance"}
## Yalnızca görselle çizilen adların görseli yokken kodla çizilen yedeği (teknik düğmeleri,
## takım çantası, tekniğe özel sekmeler).
const FALLBACK := {"lure": "bait", "rig": "bait", "fly": "bait", "tech_float": "bobber", "tech_spin": "rod",
		"tech_bottom": "rod", "tech_fly": "rod", "tech_trap": "net", "tackle_bag": "bucket", "gift": "wardrobe",
		"jig": "bait", "tech_ice": "rod", "ice_drill": "burst", "ice_jig": "up", "ice_drop": "down", "sled": "boat"}

## Nadirlik şekli (rarities.json "shape") → arayüz kitindeki rozet görseli (assets/icons/ui).
## Görsel varsa renk tint'ten değil görselden gelir; test_art_sheet her nadirliği denetler.
const RARITY_ART := {
	"circle": "rarity_common", "triangle": "rarity_fine", "diamond": "rarity_rare",
	"star": "rarity_epic", "sparkle": "rarity_legendary", "medallion": "rarity_mythic",
}

const WOOD := Color("#b07a3b")
const WOOD_DARK := Color("#7a4f22")
const STEEL := Color("#c9d2dc")
const STEEL_DARK := Color("#6d7580")
const GOLD := Color("#ffd23f")
const GOLD_DARK := Color("#e0a015")
const INK := Color("#3a3f47")
const WATER := Color("#3fb6c8")
const RED := Color("#e63946")

var kind: String = "coin":
	set(value):
		kind = value
		queue_redraw()
## gem / ok gibi kodla çizilen ikonların rengi.
var tint: Color = Color.WHITE:
	set(value):
		tint = value
		queue_redraw()
## Görselli ikonların rengi (ör. bulunmamış balık için siyah gölge).
var modulate_art: Color = Color.WHITE:
	set(value):
		modulate_art = value
		queue_redraw()


static func make(icon_kind: String, side: float, color: Color = Color.WHITE) -> GameIcon:
	var icon := GameIcon.new()
	icon.kind = icon_kind
	icon.tint = color
	icon.custom_minimum_size = Vector2(side, side)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return icon


## Bu ikonun görseli (yoksa null).
static func texture_for(icon_kind: String) -> Texture2D:
	if icon_kind.begins_with("fish:"):
		return ItemArt.fish(icon_kind.substr(5))
	if icon_kind.begins_with("rarity:"):
		var art: String = RARITY_ART.get(icon_kind.substr(7), "")
		return ItemArt.ui(art) if not art.is_empty() else null
	if icon_kind.begins_with("zone:"):
		return ItemArt.zone(icon_kind.substr(5))
	if icon_kind.begins_with("item:"):
		return ItemArt.item(icon_kind.substr(5))
	if icon_kind == "bottle":
		return ItemArt.item("message_bottle")
	if icon_kind == "sled":
		# Buz Gölü'nde Dede'nin kızağı (Parti 6; haritanın çıkartması, rehberde de).
		return ItemArt.map_art("map_sled")
	var art: Texture2D = ItemArt.ui(str(ART_NAMES[icon_kind])) if ART_NAMES.has(icon_kind) else null
	# Eşya sayfasından kesilen ikon (Parti 5a: yanan fener story_items'ta, assets/icons/items).
	if art == null and ART_NAMES.has(icon_kind):
		art = ItemArt.item(str(ART_NAMES[icon_kind]))
	if art == null and GEAR_ART.has(icon_kind):
		art = ItemArt.gear(str(GEAR_ART[icon_kind]))
	return art


func _draw() -> void:
	var texture := texture_for(kind)
	if texture != null:
		var side := minf(size.x, size.y)
		draw_texture_rect(texture, Rect2((size - Vector2(side, side)) * 0.5, Vector2(side, side)), false, modulate_art)
		return
	var s := minf(size.x, size.y) / 100.0
	if kind in SkyIcons.KINDS:
		# Saat çipindekiler her karede görünür: tek üçgen dizisi (dönüşüm elle, set_transform'dan önce).
		SkyIcons.draw(self, kind, (size - Vector2(100, 100) * s) * 0.5, s)
		return
	draw_set_transform((size - Vector2(100, 100) * s) * 0.5, 0.0, Vector2(s, s))
	if kind.begins_with("rarity:"):
		_rarity(kind.substr(7))
		draw_set_transform(Vector2.ZERO)
		return
	if kind.begins_with("zone:"):
		_zone(kind.substr(5))
		draw_set_transform(Vector2.ZERO)
		return
	if kind.begins_with("item:"):
		_item(kind.substr(5))
		draw_set_transform(Vector2.ZERO)
		return
	match str(FALLBACK.get(kind, kind)):
		"coin", "sell":
			_coin()
		"star":
			_star(tint)
		"star_empty":
			_star(Color(tint, 0.25))
		"close":
			draw_line(Vector2(24, 24), Vector2(76, 76), tint, 14.0)
			draw_line(Vector2(76, 24), Vector2(24, 76), tint, 14.0)
		"down":
			_arrow(true)
		"up":
			_arrow(false)
		"sound":
			_sound()
		"music":
			_music()
		"vibration":
			_vibration()
		"globe", "book", "map":
			_globe()
		"settings":
			_gear()
		"question":
			_question()
		"hand":
			_hand()
		"rod":
			_rod()
		"reel":
			_reel()
		"line":
			_line_spool()
		"bait":
			_bait_jar()
		"net":
			_net()
		"bobber":
			_bobber()
		"hook":
			_hook()
		"fish", "release":
			_fish(tint if tint != Color.WHITE else Color("#f2a541"))
		"bucket":
			_bucket()
		"shop":
			_shop()
		"gem":
			_gem()
		"burst", "trophy":
			_star(GOLD)
		"lock":
			_round_rect(Rect2(24, 44, 52, 42), STEEL_DARK, 8)
			draw_arc(Vector2(50, 44), 16, PI, TAU, 18, STEEL_DARK, 8.0, true)
		"pin":
			_pin()
		"boat":
			_boat()
		"trap":
			_trap()
		"reroll":
			_reroll()
		"bottle":
			_bottle()
		"x_mark":
			_x_mark()
		"donation_box":
			_donation_box()
		"wardrobe":
			_wardrobe()
		"camera":
			_camera()
		"cat":
			_cat()
		"ad":
			_ad_screen()
		_:
			_question()
	draw_set_transform(Vector2.ZERO)


## Nadirlik simgesi: renk tek başına yetmesin (renk körü oyuncu da ayırsın). Sıradan daire,
## Güzel üçgen, Nadir karo, Destansı yıldız, Efsanevi dört köşeli parıltı, Masalsı madalyon.
## Dolgusu tint, dış çizgisi koyu.
func _rarity(shape: String) -> void:
	var ink := Color("#2a160a")
	var c := Vector2(50, 50)
	match shape:
		"triangle":
			_outlined(PackedVector2Array([Vector2(50, 10), Vector2(91, 84), Vector2(9, 84)]), ink)
		"diamond":
			_outlined(PackedVector2Array([Vector2(50, 6), Vector2(88, 50), Vector2(50, 94), Vector2(12, 50)]), ink)
		"star":
			_outlined(_star_points(c + Vector2(0, 3), 46.0, 20.0, 5), ink)
		"sparkle":
			_outlined(_star_points(c, 48.0, 13.0, 4), ink)
		"medallion":
			draw_circle(c, 46, ink)
			draw_circle(c, 39, tint)
			draw_arc(c, 30, 0.0, TAU, 32, ink, 4.0, true)
			_outlined(_star_points(c + Vector2(0, 2), 22.0, 9.0, 5), ink)
		_:
			draw_circle(c, 40, ink)
			draw_circle(c, 33, tint)


func _outlined(points: PackedVector2Array, ink: Color) -> void:
	draw_colored_polygon(points, tint)
	var loop := points.duplicate()
	loop.append(points[0])
	draw_polyline(loop, ink, 7.0, true)


static func _star_points(center: Vector2, outer: float, inner: float, tips: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in tips * 2:
		var r := outer if i % 2 == 0 else inner
		var a := -PI * 0.5 + i * PI / tips
		points.append(center + Vector2(cos(a), sin(a)) * r)
	return points


func _question() -> void:
	_round_rect(Rect2(14, 14, 72, 72), Color("#5b6bd6"), 36)
	draw_arc(Vector2(50, 40), 14, PI, TAU + 0.6, 20, Color.WHITE, 9.0, true)
	draw_line(Vector2(56, 52), Vector2(50, 60), Color.WHITE, 9.0, true)
	draw_circle(Vector2(50, 72), 5.5, Color.WHITE)


func _coin() -> void:
	draw_circle(Vector2(50, 55), 40, Color("#a8700c"))
	draw_circle(Vector2(50, 50), 40, GOLD_DARK)
	draw_circle(Vector2(50, 50), 32, GOLD)
	draw_arc(Vector2(50, 50), 25, 0.0, TAU, 40, GOLD_DARK, 5.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(50, 36), Vector2(60, 50), Vector2(50, 64), Vector2(40, 50)]), GOLD_DARK)
	draw_circle(Vector2(37, 35), 6, Color(1, 1, 1, 0.6))


func _arrow(down: bool) -> void:
	var pts := [Vector2(37, 12), Vector2(63, 12), Vector2(63, 50), Vector2(82, 50), Vector2(50, 88),
			Vector2(18, 50), Vector2(37, 50)]
	var poly := PackedVector2Array()
	for p: Vector2 in pts:
		poly.append(p if down else Vector2(p.x, 100.0 - p.y))
	draw_colored_polygon(poly, tint)


## Hoparlör ve ses dalgaları (ayarlarda ses efektleri).
func _sound() -> void:
	_round_rect(Rect2(14, 38, 18, 26), INK, 4)
	draw_colored_polygon(PackedVector2Array([Vector2(30, 38), Vector2(52, 20), Vector2(52, 82), Vector2(30, 64)]), INK)
	for i in 3:
		var r := 14.0 + i * 11.0
		draw_arc(Vector2(52, 51), r, -0.8, 0.8, 18, GOLD.darkened(0.15 * i), 6.0, true)


## Nota (ayarlarda müzik).
func _music() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(38, 22), Vector2(80, 12), Vector2(80, 24), Vector2(38, 34)]), INK)
	_round_rect(Rect2(34, 22, 7, 52), INK, 3)
	_round_rect(Rect2(76, 12, 7, 52), INK, 3)
	draw_circle(Vector2(30, 76), 12, GOLD_DARK)
	draw_circle(Vector2(30, 74), 11, GOLD)
	draw_circle(Vector2(72, 66), 12, GOLD_DARK)
	draw_circle(Vector2(72, 64), 11, GOLD)


## Titreşen telefon.
func _vibration() -> void:
	_round_rect(Rect2(34, 14, 32, 72), INK, 8)
	_round_rect(Rect2(38, 20, 24, 56), Color("#8fd3ff"), 4)
	for side: float in [-1.0, 1.0]:
		var x := 50.0 + side * 26.0
		draw_line(Vector2(x, 34), Vector2(x + side * 6.0, 42), GOLD_DARK, 5.0, true)
		draw_line(Vector2(x + side * 6.0, 42), Vector2(x, 50), GOLD_DARK, 5.0, true)
		draw_line(Vector2(x, 50), Vector2(x + side * 6.0, 58), GOLD_DARK, 5.0, true)


## Dünya (dil seçimi).
func _globe() -> void:
	draw_circle(Vector2(50, 50), 38, Color("#2f80c9"))
	draw_circle(Vector2(50, 50), 32, Color("#4aa3e8"))
	var land := Color("#6cc070")
	draw_colored_polygon(PackedVector2Array([Vector2(30, 30), Vector2(48, 24), Vector2(52, 40), Vector2(40, 52),
			Vector2(28, 46)]), land)
	draw_colored_polygon(PackedVector2Array([Vector2(56, 54), Vector2(74, 50), Vector2(76, 66), Vector2(60, 76)]), land)
	draw_circle(Vector2(38, 32), 5, Color(1, 1, 1, 0.5))


## Çark (ayarlar; görseli yoksa).
func _gear() -> void:
	for i in 8:
		var a := i * TAU / 8.0
		var c := Vector2(50, 50) + Vector2(cos(a), sin(a)) * 32.0
		draw_circle(c, 9, STEEL_DARK)
	draw_circle(Vector2(50, 50), 32, STEEL_DARK)
	draw_circle(Vector2(50, 50), 26, STEEL)
	draw_circle(Vector2(50, 50), 11, STEEL_DARK)


## İşaret eden el (görseli yoksa basit bir ok).
func _hand() -> void:
	var skin := Color("#f2c49b")
	_round_rect(Rect2(40, 10, 18, 50), skin, 9)
	_round_rect(Rect2(26, 44, 50, 42), skin, 16)
	draw_arc(Vector2(49, 18), 9, PI, TAU, 10, skin.darkened(0.3), 3.0, true)


## Olta: kamış, makara ve misina.
func _rod() -> void:
	draw_line(Vector2(18, 88), Vector2(84, 12), WOOD_DARK, 9.0, true)
	draw_line(Vector2(18, 88), Vector2(84, 12), WOOD, 5.0, true)
	_round_rect(Rect2(12, 74, 22, 14), Color("#c69a6b"), 6)
	draw_circle(Vector2(34, 66), 10, STEEL_DARK)
	draw_circle(Vector2(34, 66), 6, STEEL)
	draw_line(Vector2(84, 12), Vector2(86, 62), Color(1, 1, 1, 0.85), 2.0, true)
	_bobber_at(Vector2(86, 70), 9.0)


func _reel() -> void:
	draw_circle(Vector2(50, 54), 36, STEEL_DARK)
	draw_circle(Vector2(50, 54), 30, STEEL)
	draw_circle(Vector2(50, 54), 12, STEEL_DARK)
	draw_line(Vector2(50, 54), Vector2(80, 30), INK, 8.0, true)
	draw_circle(Vector2(82, 28), 8, WOOD)


## Misina makarası: iki kenar, sarılı misina ve dışarı sarkan ucu.
func _line_spool() -> void:
	var line := Color("#8fd3ff")
	_round_rect(Rect2(30, 26, 40, 48), line, 6)
	for i in 5:
		draw_line(Vector2(30, 32 + i * 9), Vector2(70, 36 + i * 9), Color(1, 1, 1, 0.75), 2.5, true)
	_round_rect(Rect2(20, 16, 60, 13), WOOD_DARK, 6)
	_round_rect(Rect2(20, 71, 60, 13), WOOD_DARK, 6)
	draw_circle(Vector2(50, 22), 4, WOOD)
	draw_polyline(PackedVector2Array([Vector2(70, 46), Vector2(82, 40), Vector2(88, 50), Vector2(84, 62)]), line, 3.0, true)


## Yem kavanozu: cam, içinde toprak, kapaktan kıvrılan pembe bir solucan.
func _bait_jar() -> void:
	_round_rect(Rect2(24, 30, 52, 60), Color("#dceff5"), 12)
	_round_rect(Rect2(29, 50, 42, 35), Color("#7a4f22"), 8)
	draw_circle(Vector2(40, 60), 3, Color("#5a3a18"))
	draw_circle(Vector2(58, 70), 3, Color("#5a3a18"))
	_round_rect(Rect2(21, 22, 58, 13), RED, 6)
	var worm := PackedVector2Array([Vector2(44, 24), Vector2(38, 13), Vector2(47, 6), Vector2(58, 10), Vector2(60, 20)])
	draw_polyline(worm, Color("#c85a74"), 9.0, true)
	draw_polyline(worm, Color("#f08aa0"), 6.0, true)
	draw_line(Vector2(34, 36), Vector2(34, 80), Color(1, 1, 1, 0.55), 4.0, true)


## Kepçe: tahta sap, çember ve ağ.
func _net() -> void:
	draw_line(Vector2(14, 90), Vector2(46, 54), WOOD_DARK, 9.0, true)
	draw_line(Vector2(14, 90), Vector2(46, 54), WOOD, 5.0, true)
	var center := Vector2(62, 38)
	var r := 26.0
	draw_circle(center, r, Color(1, 1, 1, 0.18))
	for k: float in [-16.0, -8.0, 0.0, 8.0, 16.0]:
		var half := sqrt(r * r - k * k)
		draw_line(center + Vector2(-half, k), center + Vector2(half, k), Color(1, 1, 1, 0.65), 2.0, true)
		draw_line(center + Vector2(k, -half), center + Vector2(k, half), Color(1, 1, 1, 0.65), 2.0, true)
	draw_arc(center, r, 0.0, TAU, 32, STEEL_DARK, 6.0, true)


## Kerevit tuzağı: yan yatmış, ağlı, halkalı silindir ve ipine bağlı turuncu şamandıra.
func _trap() -> void:
	var body := Rect2(16, 26, 56, 40)
	_round_rect(body, Color("#3f5b3a"), 18)
	for x: float in [24.0, 34.0, 44.0, 54.0, 64.0]:
		draw_line(Vector2(x, 28), Vector2(x - 6, 64), Color(1, 1, 1, 0.35), 2.0, true)
	for x: float in [20.0, 44.0, 68.0]:
		draw_line(Vector2(x, 26), Vector2(x, 66), STEEL_DARK, 4.0, true)
	draw_line(Vector2(70, 50), Vector2(80, 76), Color("#b08a5a"), 3.0, true)
	draw_circle(Vector2(82, 80), 12, Color("#f26b1d"))
	draw_circle(Vector2(78, 76), 4, Color(1, 1, 1, 0.7))


func _bobber() -> void:
	_bobber_at(Vector2(50, 54), 32.0)


func _bobber_at(center: Vector2, r: float) -> void:
	draw_circle(center, r, Color.WHITE)
	draw_colored_polygon(_arc_points(center, r, r, PI, TAU, 18), RED)
	draw_line(center - Vector2(0, r * 1.6), center - Vector2(0, r), INK, maxf(2.0, r * 0.18), true)
	draw_circle(center + Vector2(-r * 0.35, -r * 0.45), r * 0.18, Color(1, 1, 1, 0.8))


func _hook() -> void:
	draw_line(Vector2(56, 10), Vector2(56, 62), STEEL_DARK, 8.0, true)
	draw_arc(Vector2(42, 62), 14, 0.0, PI, 16, STEEL_DARK, 8.0, true)
	draw_line(Vector2(28, 62), Vector2(32, 50), STEEL_DARK, 8.0, true)
	draw_circle(Vector2(56, 12), 6, STEEL)


## Balık (renk: tint).
func _fish(color: Color) -> void:
	_ellipse(Vector2(46, 52), 32, 20, color.darkened(0.2))
	_ellipse(Vector2(46, 50), 32, 19, color)
	draw_colored_polygon(PackedVector2Array([Vector2(74, 50), Vector2(94, 32), Vector2(90, 50), Vector2(94, 68)]),
			color.darkened(0.15))
	draw_colored_polygon(PackedVector2Array([Vector2(40, 32), Vector2(56, 22), Vector2(60, 34)]), color.darkened(0.25))
	draw_circle(Vector2(28, 46), 6.5, Color.WHITE)
	draw_circle(Vector2(27, 46), 3.5, INK)
	draw_circle(Vector2(26, 44.5), 1.3, Color.WHITE)


func _bucket() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(20, 36), Vector2(80, 36), Vector2(72, 88), Vector2(28, 88)]), WOOD)
	for y: float in [50.0, 72.0]:
		draw_line(Vector2(22, y), Vector2(78, y), STEEL_DARK, 5.0)
	draw_arc(Vector2(50, 36), 30, PI, TAU, 18, STEEL_DARK, 4.0, true)
	_ellipse(Vector2(50, 36), 30, 7, WATER)


func _shop() -> void:
	for i in 6:
		var x0 := 14.0 + i * 12.0
		var poly := PackedVector2Array([Vector2(x0, 16), Vector2(x0 + 12, 16), Vector2(x0 + 12 + (i - 2.5) * 1.6, 42),
				Vector2(x0 + (i - 2.5) * 1.6, 42)])
		draw_colored_polygon(poly, RED if i % 2 == 0 else Color("#fbf3e4"))
	_round_rect(Rect2(18, 50, 64, 38), Color("#9b6a3c"), 6)
	_round_rect(Rect2(12, 46, 76, 10), Color("#c48c55"), 4)
	draw_circle(Vector2(50, 70), 10, GOLD_DARK)
	draw_circle(Vector2(50, 70), 6, GOLD)


func _gem() -> void:
	var outline := PackedVector2Array([Vector2(50, 8), Vector2(86, 40), Vector2(50, 92), Vector2(14, 40)])
	draw_colored_polygon(outline, tint.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([Vector2(50, 8), Vector2(86, 40), Vector2(50, 50), Vector2(14, 40)]), tint)
	draw_colored_polygon(PackedVector2Array([Vector2(50, 8), Vector2(66, 22), Vector2(50, 40), Vector2(34, 22)]),
			tint.lightened(0.35))
	outline.append(outline[0])
	draw_polyline(outline, tint.darkened(0.55), 4.0, true)


func _star(color: Color) -> void:
	var poly := PackedVector2Array()
	for i in 10:
		var r := 44.0 if i % 2 == 0 else 19.0
		var a := -PI * 0.5 + i * PI / 5.0
		poly.append(Vector2(50, 54) + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(poly, color)


## Harita iğnesi: ucu aşağıda (noktayı gösterir), kırmızı baş, beyaz göz.
func _pin() -> void:
	var dark := RED.darkened(0.35)
	draw_colored_polygon(PackedVector2Array([Vector2(30, 46), Vector2(70, 46), Vector2(50, 96)]), dark)
	draw_circle(Vector2(50, 38), 28, dark)
	draw_colored_polygon(PackedVector2Array([Vector2(33, 46), Vector2(67, 46), Vector2(50, 90)]), RED)
	draw_circle(Vector2(50, 37), 25, RED)
	draw_circle(Vector2(50, 37), 10, Color.WHITE)
	draw_circle(Vector2(41, 27), 5, Color(1, 1, 1, 0.55))


## Değiştir (Dede'nin isteği başkasıyla): çember üstünde birbirini kovalayan iki ok (rengi tint).
func _reroll() -> void:
	var c := Vector2(50, 50)
	for start: float in [200.0, 20.0]:
		var a0 := deg_to_rad(start)
		var a1 := deg_to_rad(start + 130.0)
		draw_arc(c, 30.0, a0, a1, 20, tint, 11.0, true)
		# Okun başı yayın ucunda, yayın yönünde (açı artarken).
		var tip := c + Vector2(cos(a1), sin(a1)) * 30.0
		var along := Vector2(-sin(a1), cos(a1))
		var out := Vector2(cos(a1), sin(a1))
		draw_colored_polygon(PackedVector2Array([tip + along * 16.0, tip + out * 14.0, tip - out * 14.0]), tint)


## Görseli olmayan eşya: Gölün Sırrı'nın eşyaları kodla (mektup, harita parçası, altın hamur), ötekiler soru
## işareti.
func _item(id: String) -> void:
	match id:
		"letter":
			_letter()
		"map_piece":
			_map_piece()
		"golden_dough":
			_dough()
		_:
			_question()


## Yan yatmış mantarlı cam şişe, içinde mühürlü rulo mektup.
func _bottle() -> void:
	var glass := Color("#93e0cf")
	var points := PackedVector2Array([Vector2(14, 58), Vector2(20, 42), Vector2(58, 34), Vector2(66, 30), Vector2(80, 26),
			Vector2(84, 38), Vector2(70, 42), Vector2(64, 48), Vector2(26, 70)])
	draw_colored_polygon(points, Color("#4f9f90"))
	var inner := PackedVector2Array()
	var center := Vector2(46, 48)
	for q in points:
		inner.append(center + (q - center) * 0.86)
	draw_colored_polygon(inner, glass)
	draw_colored_polygon(PackedVector2Array([Vector2(30, 52), Vector2(52, 44), Vector2(56, 54), Vector2(34, 62)]),
			Color("#f5e8c6"))
	draw_line(Vector2(42, 48), Vector2(46, 58), Color("#d8423a"), 4.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(80, 26), Vector2(92, 22), Vector2(95, 33), Vector2(84, 38)]),
			Color("#a8743f"))
	draw_line(Vector2(24, 50), Vector2(56, 38), Color(1, 1, 1, 0.55), 3.0, true)
	draw_line(Vector2(10, 80), Vector2(90, 80), WATER, 5.0, true)


## Dolap (balıkçının kıyafetleri): iki kapaklı ahşap dolap, tepesinde askı, kapak tokmakları.
func _wardrobe() -> void:
	_round_rect(Rect2(16, 22, 68, 70), WOOD_DARK, 8)
	_round_rect(Rect2(20, 26, 29, 62), WOOD, 5)
	_round_rect(Rect2(51, 26, 29, 62), WOOD, 5)
	draw_circle(Vector2(45, 57), 3.5, GOLD)
	draw_circle(Vector2(55, 57), 3.5, GOLD)
	draw_polyline(PackedVector2Array([Vector2(36, 18), Vector2(50, 8), Vector2(64, 18), Vector2(36, 18)]), STEEL_DARK,
			4.0, true)
	draw_arc(Vector2(50, 6), 4.0, PI, TAU * 1.1, 10, STEEL_DARK, 3.0, true)


## Tekir'in yüzü (rehber; Parti 5b'nin cat_tekir görseli yoksa): gri tekir, sivri kulaklar, çizgiler, bıyıklar.
func _cat() -> void:
	var fur := Color("#aaa69e")
	var stripe := Color("#55504a")
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(50 + side * 34, 50), Vector2(50 + side * 30, 14),
				Vector2(50 + side * 12, 32)]), fur)
		draw_colored_polygon(PackedVector2Array([Vector2(50 + side * 29, 44), Vector2(50 + side * 27, 22),
				Vector2(50 + side * 17, 34)]), Color("#e99aa0"))
	draw_circle(Vector2(50, 58), 32.0, fur)
	for x: float in [40.0, 50.0, 60.0]:
		draw_line(Vector2(x, 28), Vector2(x, 40), stripe, 4.0, true)
	draw_circle(Vector2(50, 70), 12.0, Color("#f4ecdc"))
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(50 + side * 13, 56), 5.5, Color("#3b6e2f"))
		draw_circle(Vector2(50 + side * 13, 56), 2.5, Color("#14100c"))
		for k in 2:
			draw_line(Vector2(50 + side * 10, 70 + k * 5), Vector2(50 + side * 38, 66 + k * 9), Color("#3a3f47"), 1.6, true)
	draw_colored_polygon(PackedVector2Array([Vector2(46, 64), Vector2(54, 64), Vector2(50, 69)]), Color("#e99aa0"))


## Ödüllü reklamın teklifi (AdOffer, "Reklamlar hakkında"): ayaklı küçük mavi ekran, ortasında altın oynat üçgeni
## (Kazı'nınki).
func _ad_screen() -> void:
	var body := Color("#3d8bff")
	var dark := body.darkened(0.45)
	draw_rect(Rect2(36, 72, 28, 12), dark)
	draw_rect(Rect2(26, 80, 48, 8), dark)
	draw_rect(Rect2(10, 22, 80, 58), dark)
	draw_rect(Rect2(10, 16, 80, 58), body)
	draw_rect(Rect2(17, 23, 66, 44), Color("#16233f"))
	draw_colored_polygon(PackedVector2Array([Vector2(42, 31), Vector2(64, 45), Vector2(42, 59)]), GOLD)
	draw_circle(Vector2(20, 20), 3.5, Color(1, 1, 1, 0.5))


## Fotoğraf makinesi (fotoğraf modu): koyu gövde, deklanşör, büyük mavi mercek, flaş.
func _camera() -> void:
	_round_rect(Rect2(12, 30, 76, 54), INK, 12)
	_round_rect(Rect2(30, 20, 26, 14), INK, 4)
	_round_rect(Rect2(66, 22, 14, 10), RED, 3)
	draw_circle(Vector2(50, 57), 21.0, STEEL)
	draw_circle(Vector2(50, 57), 15.0, Color("#2a63d6"))
	draw_circle(Vector2(50, 57), 8.0, Color("#1b2f5e"))
	draw_circle(Vector2(44, 51), 4.0, Color(1, 1, 1, 0.7))
	_round_rect(Rect2(18, 36, 12, 7), GOLD, 2)


## Akvaryumun bağış kutusu: kırmızı ahşap kutu, üstünde para yuvası, yuvaya düşen altın para.
func _donation_box() -> void:
	_round_rect(Rect2(18, 40, 64, 46), Color("#7a2e1e"), 8)
	_round_rect(Rect2(22, 44, 56, 38), Color("#c0503a"), 6)
	_round_rect(Rect2(14, 34, 72, 12), WOOD_DARK, 4)
	_round_rect(Rect2(36, 37, 28, 5), Color("#1c1410"), 2)
	draw_circle(Vector2(50, 22), 13, Color("#b8860b"))
	draw_circle(Vector2(50, 22), 10, GOLD)
	draw_line(Vector2(50, 15), Vector2(50, 29), Color("#b8860b"), 3.0, true)
	draw_circle(Vector2(50, 64), 9, GOLD)
	draw_circle(Vector2(50, 64), 6, Color("#e8b830"))


## Hazine haritasının kırmızı X'i (koyu kenarlı; haritada Bekçi'nin yeri).
func _x_mark() -> void:
	for d: Vector2 in [Vector2(30, 30), Vector2(30, -30)]:
		draw_line(Vector2(50, 50) - d, Vector2(50, 50) + d, Color("#4a2a12"), 22.0, true)
	for d: Vector2 in [Vector2(28, 28), Vector2(28, -28)]:
		draw_line(Vector2(50, 50) - d, Vector2(50, 50) + d, RED, 14.0, true)


## Mühürlü mektup: krem zarf, kapağı ve kırmızı mühür.
func _letter() -> void:
	_round_rect(Rect2(12, 26, 76, 52), Color("#c79f62"), 8)
	_round_rect(Rect2(15, 29, 70, 46), Color("#f7ecd0"), 6)
	draw_polyline(PackedVector2Array([Vector2(16, 31), Vector2(50, 56), Vector2(84, 31)]), Color("#c79f62"), 4.0, true)
	draw_circle(Vector2(50, 56), 10, Color("#a8322c"))
	draw_circle(Vector2(50, 56), 7, Color("#d8423a"))


## Harita parçası: yırtık kenarlı parşömen, kesik çizgili yol ve kırmızı çarpı.
func _map_piece() -> void:
	var edge := PackedVector2Array([Vector2(16, 18), Vector2(84, 14), Vector2(80, 34), Vector2(88, 52), Vector2(78, 66),
			Vector2(84, 86), Vector2(20, 84), Vector2(24, 62), Vector2(12, 44), Vector2(22, 30)])
	draw_colored_polygon(edge, Color("#b98a4e"))
	var inner := PackedVector2Array()
	var center := Vector2(50, 50)
	for q in edge:
		inner.append(center + (q - center) * 0.9)
	draw_colored_polygon(inner, Color("#eed9a6"))
	for i in 5:
		var a := Vector2(26 + i * 9.0, 70 - i * 7.0)
		draw_line(a, a + Vector2(5, -4), Color("#8f6b47"), 3.0, true)
	draw_line(Vector2(62, 28), Vector2(76, 42), Color("#d8423a"), 6.0, true)
	draw_line(Vector2(76, 28), Vector2(62, 42), Color("#d8423a"), 6.0, true)


## Altın hamur: parlak altın renkli yuvarlak hamur topu, üstünde parıltı.
func _dough() -> void:
	_ellipse(Vector2(50, 60), 34, 24, GOLD_DARK)
	_ellipse(Vector2(50, 56), 32, 22, GOLD)
	_ellipse(Vector2(40, 48), 10, 6, Color(1, 1, 1, 0.55))
	draw_colored_polygon(_star_points(Vector2(76, 26), 12.0, 4.0, 4), Color.WHITE)


## Kürekli sandal (yandan): ahşap gövde, oturak ve kürek.
func _boat() -> void:
	draw_line(Vector2(22, 30), Vector2(64, 72), WOOD_DARK, 6.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(8, 50), Vector2(92, 50), Vector2(80, 74), Vector2(22, 74)]), WOOD_DARK)
	draw_colored_polygon(PackedVector2Array([Vector2(12, 52), Vector2(88, 52), Vector2(78, 70), Vector2(24, 70)]), WOOD)
	draw_line(Vector2(16, 58), Vector2(84, 58), WOOD.lightened(0.25), 4.0, true)
	draw_line(Vector2(12, 80), Vector2(88, 80), WATER, 5.0, true)


## Bölge rozeti (Ersin'in görseli yoksa): yuvarlak su zemininde bölgenin simgesi.
func _zone(id: String) -> void:
	var water := Color("#5cc4dc") if id != "deep_water" else Color("#2f6fa8")
	if id == "ice":
		water = Color("#cfe9f3")
	draw_circle(Vector2(50, 50), 46, Color("#2b4a5c"))
	draw_circle(Vector2(50, 50), 41, water)
	match id:
		"dock_cove":
			for i in 4:
				_round_rect(Rect2(34, 18 + i * 16, 32, 12), WOOD if i % 2 == 0 else WOOD.lightened(0.12), 3)
			_round_rect(Rect2(30, 14, 6, 66), WOOD_DARK, 2)
			_round_rect(Rect2(64, 14, 6, 66), WOOD_DARK, 2)
		"reeds":
			for k in 3:
				var x := 34.0 + k * 15.0
				draw_line(Vector2(x, 82), Vector2(x + 2, 34 + k * 5), Color("#3f7a35"), 4.0, true)
				_round_rect(Rect2(x - 3, 30 + k * 5, 9, 20), Color("#7a4f22"), 4)
			draw_colored_polygon(PackedVector2Array([Vector2(26, 82), Vector2(36, 52), Vector2(40, 82)]), Color("#5aa548"))
			draw_colored_polygon(PackedVector2Array([Vector2(60, 82), Vector2(72, 56), Vector2(74, 82)]), Color("#5aa548"))
		"lily_cove":
			_ellipse(Vector2(48, 58), 28, 18, Color("#3f9a45"))
			draw_colored_polygon(PackedVector2Array([Vector2(48, 58), Vector2(76, 50), Vector2(76, 64)]), water)
			for k in 6:
				var a := TAU * k / 6.0
				_ellipse(Vector2(44, 42) + Vector2(cos(a), sin(a)) * 8.0, 7, 7, Color("#f6a6c8"))
			draw_circle(Vector2(44, 42), 6, Color("#ffd23f"))
		"rocky_point":
			_ellipse(Vector2(40, 60), 22, 16, Color("#7d838a"))
			_ellipse(Vector2(62, 54), 16, 13, Color("#9aa1a8"))
			_ellipse(Vector2(36, 54), 9, 6, Color("#b4bac0"))
			_ellipse(Vector2(60, 48), 6, 4, Color("#c4cad0"))
		"stream_mouth":
			for k in 3:
				var y := 36.0 + k * 14.0
				var pts := PackedVector2Array()
				for i in 9:
					pts.append(Vector2(22 + i * 7.0, y + sin(i * 1.2 + k) * 4.0))
				draw_polyline(pts, Color.WHITE, 5.0, true)
			_ellipse(Vector2(30, 76), 8, 5, Color("#9aa1a8"))
			_ellipse(Vector2(70, 74), 7, 4, Color("#9aa1a8"))
		"ice":
			# Buz Gölü: buzun üstünde kar tanesi (üç kol, uçlarında çatallar).
			var flake := Color("#3f7fa6")
			for k in 6:
				var dir := Vector2.from_angle(TAU * k / 6.0 - PI * 0.5)
				var tip := Vector2(50, 50) + dir * 30.0
				draw_line(Vector2(50, 50), tip, flake, 5.0, true)
				var mid := Vector2(50, 50) + dir * 18.0
				draw_line(mid, mid + dir.rotated(0.8) * 9.0, flake, 4.0, true)
				draw_line(mid, mid + dir.rotated(-0.8) * 9.0, flake, 4.0, true)
		"deep_water":
			_bobber_at(Vector2(50, 56), 20.0)
			draw_arc(Vector2(50, 76), 20, 0.2, PI - 0.2, 12, Color(1, 1, 1, 0.7), 4.0, true)
		_:
			_fish(Color("#f2a541"))


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := _arc_points(center, rx, ry, 0.0, TAU, 28)
	points.remove_at(points.size() - 1)
	draw_colored_polygon(points, color)


static func _arc_points(center: Vector2, rx: float, ry: float, from: float, to: float, steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in steps + 1:
		var a := lerpf(from, to, float(i) / steps)
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return points


func _round_rect(rect: Rect2, color: Color, radius: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	draw_style_box(sb, rect)
