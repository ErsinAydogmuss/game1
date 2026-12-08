class_name StoreRules
extends RefCounted
## Gerçek parayla satın alınanlar (saf mantık; Destekçi Paketi, 8 Aralık 2026). Sahiplik kaydın ayarlarında
## ("store": {"owned": [ürün, ...]}): kayıt sürümü değişmez. Satın almayı mağaza yapar (Purchases, autoload); burası
## yalnızca neyin alındığını tutar ve okur. Ürünler tek seferlik (non-consumable): bir kez verilir, hiç geri alınmaz
## (mağazanın bir an boş cevap vermesi ödenmiş bir paketi silmesin), kayıt sıfırlanınca yeni kayda geçer (carry).
##
## Gelir kuralları (CLAUDE.md): şans ve oyun parası satılmaz. Destekçi Paketi geçiş reklamlarını kaldırır ve
## yalnızca görünüş verir (kıyafetler, Tekir'in fuları, sandalın boyası, çerçeve); ödüllü reklamlar isteğe bağlı kalır.

const SETTINGS_KEY := "store"
## Destekçi Paketi.
const SUPPORTER := "supporter"
## Bilinen ürünler (data/store.json'daki anahtarlar; yenisi sona eklenir, anahtarlar değişmez: kayıtlar tutar).
const PRODUCTS: Array[String] = [SUPPORTER]
## Destekçinin açıp kapatabildiği süsler (kaydın ayarlarında "store" → seçenek → false: kapalı; yoksa açık):
## Tekir'in fuları, sandalın boyası.
const SCARF := "scarf"
const PAINT := "paint"
const OPTIONS: Array[String] = [SCARF, PAINT]
## Mağaza kimliğinin biçimi: App Store ve Google Play'in ikisine de uyan (küçük harf, rakam, nokta, alt çizgi).
const ID_PATTERN := "^[a-z0-9][a-z0-9_.]{2,99}$"


## Kayıtta sahip olunan ürünler (bilinmeyenler atlanır).
static func owned(save: SaveData) -> Array[String]:
	var out: Array[String] = []
	if save == null:
		return out
	var st: Variant = save.settings.get(SETTINGS_KEY)
	if not st is Dictionary:
		return out
	var list: Variant = (st as Dictionary).get("owned")
	if not list is Array:
		return out
	for p: Variant in list as Array:
		var id := str(p)
		if PRODUCTS.has(id) and not out.has(id):
			out.append(id)
	return out


static func owns(save: SaveData, product: String) -> bool:
	return owned(save).has(product)


## Destekçi mi (geçiş reklamı yok, destekçi süsleri açık).
static func is_supporter(save: SaveData) -> bool:
	return owns(save, SUPPORTER)


## Destekçinin süsü görünüyor mu (destekçi ve seçenek kapatılmamış).
static func option_on(save: SaveData, option: String) -> bool:
	if not is_supporter(save) or not OPTIONS.has(option):
		return false
	var st: Variant = save.settings.get(SETTINGS_KEY)
	return not (st is Dictionary and (st as Dictionary).get(option) == false)


## Tekir'in fuları.
static func cat_scarf(save: SaveData) -> bool:
	return option_on(save, SCARF)


## Sandalın boyası.
static func boat_paint(save: SaveData) -> bool:
	return option_on(save, PAINT)


## Süsü açar ya da kapatır (destekçi değilse bir şey yapmaz).
static func set_option(save: SaveData, option: String, on: bool) -> void:
	if not is_supporter(save) or not OPTIONS.has(option):
		return
	var st: Variant = save.settings.get(SETTINGS_KEY)
	var d: Dictionary = (st as Dictionary).duplicate() if st is Dictionary else {}
	d[option] = on
	save.settings[SETTINGS_KEY] = d


## Ürünü kayda yazar. Yeni verildiyse true (zaten varsa ya da ürün bilinmiyorsa false).
static func grant(save: SaveData, product: String) -> bool:
	if save == null or not PRODUCTS.has(product) or owns(save, product):
		return false
	var list := owned(save)
	list.append(product)
	var st: Variant = save.settings.get(SETTINGS_KEY)
	var d: Dictionary = (st as Dictionary).duplicate() if st is Dictionary else {}
	d["owned"] = list
	save.settings[SETTINGS_KEY] = d
	return true


## Yalnızca geliştirme sürümünün DESTEKÇİ düğmesi ve testler: ürünü kayıttan siler (oyun hiçbir zaman silmez).
static func debug_revoke(save: SaveData, product: String) -> void:
	var list := owned(save)
	if not list.has(product):
		return
	list.erase(product)
	var d: Dictionary = (save.settings[SETTINGS_KEY] as Dictionary).duplicate()
	d["owned"] = list
	save.settings[SETTINGS_KEY] = d


## Mağazanın hata kodu (godot-iap / OpenIAP: "user-cancelled", "deferred-payment"...) → Purchases'ın nedeni
## (Purchases.REASONS). iPhone'da aile onayı (Ask to Buy) hata değil, bekleyen ödemedir: oyuncu yeniden basmasın.
## "already-owned" burada yok: onu sağlayıcı geri yüklemeyle karşılar.
static func reason_for(code: String) -> String:
	match code:
		"user-cancelled":
			return "cancelled"
		"deferred-payment", "pending":
			return "pending"
		"network-error", "service-disconnected", "service-timeout", "connection-closed", "init-connection", \
				"not-prepared", "billing-unavailable", "iap-not-available":
			return "offline"
	return "error"


## Kayıt sıfırlanınca satın alınanlar yeni kayda geçer (GameState.reset_save).
static func carry(old: SaveData, fresh: SaveData) -> void:
	for p: String in owned(old):
		grant(fresh, p)


## data/store.json'un denetimi: sorun yoksa boş yazı.
static func validate(raw: Variant) -> String:
	if not raw is Dictionary or not (raw as Dictionary).get("products") is Dictionary:
		return "products sözlüğü yok"
	var products: Dictionary = (raw as Dictionary)["products"]
	var re := RegEx.create_from_string(ID_PATTERN)
	var seen := {}
	for key: Variant in products:
		var name := str(key)
		if not PRODUCTS.has(name):
			return "bilinmeyen ürün: %s (StoreRules.PRODUCTS'a sona ekle)" % name
		var p: Variant = products[key]
		if not p is Dictionary:
			return "%s: sözlük değil" % name
		var id := str((p as Dictionary).get("id", ""))
		if re.search(id) == null:
			return "%s: kimlik biçimi yanlış: %s" % [name, id]
		if seen.has(id):
			return "%s: kimlik iki üründe: %s" % [name, id]
		seen[id] = true
		if str((p as Dictionary).get("fake_price", "")).is_empty():
			return "%s: fake_price yok" % name
	for name: String in PRODUCTS:
		if not products.has(name):
			return "ürün data/store.json'da yok: %s" % name
	return ""
