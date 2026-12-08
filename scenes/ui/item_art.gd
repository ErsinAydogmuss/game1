class_name ItemArt
extends RefCounted
## Görsellere tek giriş noktası: arayüz ikonları, portreler, logo ve balık portreleri.
## Önce kullanıcının işlenmiş görselleri (assets/icons/..., assets/ui/...) kullanılır; dosya yoksa
## null döner ve çağıran yer tutucu çizer (GameIcon kodla çizer). Balık portreleri Ersin'in eşya
## görseli varsa ondan (kerevit: assets/icons/items), yoksa oyunun kendi 3D modelinden çekilir
## (FishPortrait, register_fish ile verilir); o gelene kadar balığın renginde bir madalyon üretilir.
## (Kazı'dan uyarlandı.)
## Görseller tools/process_images.gd ile üretilir (docs/gorsel-istekleri.md).

const UI := "res://assets/icons/ui/%s.png"
const PORTRAITS := "res://assets/ui/portraits/%s.png"
const ART := "res://assets/ui/art/%s"
## Arayüz kitinin 9 dilimli çerçeveleri ve düğmeleri (ör. "panel", "button_green", "frame_rare").
const FRAMES := "res://assets/ui/frames/%s.png"
## Nine'nin dükkânındaki takımın resimleri (gear.json "icon" ya da kimlik; docs/gorsel-istekleri.md
## Parti 2).
const GEAR := "res://assets/icons/gear/%s.png"
## Bölge rozetleri (docs/gorsel-istekleri.md Parti 3; yoksa GameIcon kodla çizer).
const ZONES := "res://assets/icons/zones/zone_%s.png"
## Harita çıkartmaları (Parti 3; yoksa harita süssüz). Harita kâğıdı 9 dilimli bir çerçevedir
## (FRAMES, "map_paper").
const MAP := "res://assets/ui/map/%s.png"
## Eşya görselleri (Parti 4: kerevit; Dalga 4'te göl eşyaları).
const ITEMS := "res://assets/icons/items/%s.png"

## Yer tutucunun boyu (piksel).
const PLACEHOLDER_SIZE := 128

## Büyük çerçeveler (kısa kenarı BIG_FRAME pikselden uzun): özgün görsel bellekte tutulmaz. Çerçeveler ekran kartında
## sıkıştırmasız (UiKit.framed piksellerini okuyup küçültür; çizilen o kopya): mektup ve harita kâğıdının özgünü
## (~11 MB) boşuna duruyordu. Boyu _frame_sizes'ta kalır; yeni bir boyda küçültmek gerekirse yeniden yüklenir.
const BIG_FRAME := 600

static var _cache: Dictionary = {}
static var _frame_sizes: Dictionary = {}
## Balık id -> renk (yer tutucu için) ve id -> portre dokusu (modelden çekilen).
static var _fish_colors: Dictionary = {}
static var _fish_portraits: Dictionary = {}


## Balıkların yer tutucu renkleri (fish.json "color").
static func register_fish_colors(colors: Dictionary) -> void:
	for id: Variant in colors:
		_fish_colors[str(id)] = colors[id]


## Modelden çekilen balık portresi (FishPortrait verir).
static func register_fish_portrait(id: String, texture: Texture2D) -> void:
	_fish_portraits[id] = texture


## Balığın modelden çekilen portresi var mı (göl değişince sahne baştan kurulur: portreler yeniden çekilmez).
static func has_fish_portrait(id: String) -> bool:
	return _fish_portraits.has(id)


## Balığın portresi: Ersin'in eşya görseli (kerevit), yoksa modelden çekilen, yoksa balığın renginde
## yer tutucu madalyon.
static func fish(id: String) -> Texture2D:
	var art := item(id)
	if art != null:
		return art
	if _fish_portraits.has(id):
		return _fish_portraits[id]
	return _placeholder(id)


## Eşyanın görseli (ör. "crayfish"; yoksa null).
static func item(item_name: String) -> Texture2D:
	return _load(ITEMS % item_name)


static func ui(icon_name: String) -> Texture2D:
	return _load(UI % icon_name)


## Takımın resmi (yoksa null; dükkân kodla çizilen ikonu kullanır).
static func gear(icon_name: String) -> Texture2D:
	return _load(GEAR % icon_name)


## Bölgenin rozeti (yoksa null).
static func zone(zone_id: String) -> Texture2D:
	return _load(ZONES % zone_id)


## Harita çıkartması (ör. "map_trees"; yoksa null).
static func map_art(art_name: String) -> Texture2D:
	return _load(MAP % art_name)


## Arayüz kitinden 9 dilimli bir çerçeve ya da düğme görseli (yoksa null; UiKit.framed kullanır). Büyük çerçeve
## (BIG_FRAME) önbelleğe girmez: çağıran tutmazsa bırakılır.
static func frame(frame_name: String) -> Texture2D:
	var path := FRAMES % frame_name
	if _cache.has(path):
		return _cache[path]
	var texture: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_frame_sizes[path] = Vector2i(texture.get_size()) if texture != null else Vector2i.ZERO
	if texture == null or mini(texture.get_width(), texture.get_height()) <= BIG_FRAME:
		_cache[path] = texture
	return texture


## Çerçevenin özgün boyu (piksel; yoksa sıfır): büyük çerçeveyi yeniden yüklemeden.
static func frame_size(frame_name: String) -> Vector2i:
	var path := FRAMES % frame_name
	if _cache.has(path):
		var texture: Texture2D = _cache[path]
		return Vector2i(texture.get_size()) if texture != null else Vector2i.ZERO
	if not _frame_sizes.has(path):
		frame(frame_name)
	return _frame_sizes[path]


## Arayüz kitinde bu çerçevenin görseli var mı?
static func has_frame(frame_name: String) -> bool:
	return frame_size(frame_name) != Vector2i.ZERO


## Çerçeve görselini dışarıdan verir (testler; dosya yokken UiKit.framed'i denemek için).
static func register_frame(frame_name: String, texture: Texture2D) -> void:
	_cache[FRAMES % frame_name] = texture


## register_frame'i geri alır: sonraki istekte dosyadan yüklenir (testler).
static func forget_frame(frame_name: String) -> void:
	_cache.erase(FRAMES % frame_name)
	_frame_sizes.erase(FRAMES % frame_name)


static func portrait(mood: String) -> Texture2D:
	return _load(PORTRAITS % mood)


## file: uzantısıyla (ör. "logo.png").
static func art(file: String) -> Texture2D:
	return _load(ART % file)


## Altın çerçeveli, balığın renginde yumuşak kenarlı bir disk ve parıltı (önbellekli).
static func _placeholder(id: String) -> Texture2D:
	var key := "placeholder:" + id
	if _cache.has(key):
		return _cache[key]
	var color: Color = _fish_colors.get(id, Color("#7fb8c8"))
	var side := PLACEHOLDER_SIZE
	var center := Vector2(side, side) * 0.5
	var k := side / 128.0
	# Dıştan içe: koyu altın kenar, altın çerçeve, balığın koyu rengi, balığın rengi, parıltı.
	var rings: Array[Array] = [
		[Vector2.ZERO, 58.0 * k, Color("#a8700c")], [Vector2.ZERO, 54.0 * k, Color("#ffd23f")],
		[Vector2.ZERO, 45.0 * k, color.darkened(0.35)], [Vector2.ZERO, 39.0 * k, color],
		[Vector2(-14, -14) * k, 9.0 * k, Color(1, 1, 1, 0.55)],
	]
	var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	for y in side:
		for x in side:
			var p := Vector2(x + 0.5, y + 0.5)
			var out := Color(0, 0, 0, 0)
			for ring in rings:
				var r: float = ring[1]
				var cover := clampf(r - p.distance_to(center + (ring[0] as Vector2)) + 0.5, 0.0, 1.0)
				if cover > 0.0:
					var c: Color = ring[2]
					out = out.blend(Color(c, c.a * cover))
			image.set_pixel(x, y, out)
	image.generate_mipmaps()
	var texture := ImageTexture.create_from_image(image)
	_cache[key] = texture
	return texture


static func _load(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var texture: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_cache[path] = texture
	return texture
