extends Node
## Gerçek parayla satın alma (autoload Purchases; Destekçi Paketi, Ersin'in kararı, 8 Aralık 2026). Ne alındığı
## StoreRules'ta (saf; kaydın ayarlarında), burası mağazayla konuşur.
##
## Sağlayıcı: telefonda (iPhone, Android) godot-iap (addons/godot-iap, MIT; purchases_native.gd). Eklenti büyük
## (türleri 370 KB): yalnızca telefonda ve açılıştan sonra arka planda yüklenir, masaüstünde ve testlerde hiç
## yüklenmez. Masaüstünde ve botta sahte sağlayıcı (fake_mode: "buy" alınır, "cancel" vazgeçilir, "fail" hata,
## "pending" ödeme bekliyor, "none" mağaza yok).
##
## Akış: telefonda açılışta mağazaya bağlanır, bitmemiş ve sahip olunan satın almaları sessizce yükler (silinip
## yeniden kurulan oyunda paket kendiliğinden döner; şifre sorulmaz), fiyatları alır. buy(): mağazanın kendi
## penceresi; sonuç purchased ya da failed. restore(): GERİ YÜKLE (Apple'ın kuralı; iPhone'da Apple hesabına giriş
## penceresi çıkabilir). Ödenen paket hiç geri alınmaz (StoreRules.grant).

## Sahiplik, fiyat ya da mağazanın durumu değişti (dükkân ve dolap yenilenir).
signal changed
## Bir ürün yeni verildi (satın alındı ya da başka cihazdan / yeniden kurulumdan döndü): main teşekkür eder.
signal purchased(product: String)
## Satın alma olmadı: reason REASONS'tan biri.
signal failed(product: String, reason: String)
## GERİ YÜKLE bitti: sahip olunan ürün sayısı (-1: mağazaya ulaşılamadı).
signal restored(count: int)

const DATA_PATH := "res://data/store.json"
const NATIVE_PATH := "res://scripts/autoload/purchases_native.gd"
## failed'in nedenleri: oyuncu vazgeçti, ödeme bekliyor (Android'de nakit ödeme, iPhone'da aile onayı), hata, mağaza yok.
const REASONS: Array[String] = ["cancelled", "pending", "error", "offline"]
## Sahte mağazanın cevap süresi (sn, gerçek saat).
const FAKE_SECONDS := 0.8
## Mağaza bu kadar sürede cevap vermezse düğmeler yeniden açılır (sn; oyuncu uygulamadan çıkıp dönebilir). iPhone'da
## geri yüklemenin kendi sınırı 300 sn (AppStore.sync'in giriş penceresi): ondan uzun olmalı.
const BUSY_TIMEOUT := 330.0
## Bir karede sayılan en uzun süre (sn): mağazanın penceresi açıkken uygulama arka planda kalır (Android'de oyun durur),
## dönünce ilk karenin delta'sı uzakta geçen bütün süredir. O süre beklemeye sayılmaz: yoksa ödeme sayfasında iki
## dakika kalan oyuncunun SATIN AL'ı cevap gelmeden yeniden açılırdı.
const MAX_STEP := 0.25

## Sahte sağlayıcının kipi (masaüstü ve bot).
var fake_mode: String = "buy"
## Satın alma ya da geri yükleme sürüyor (düğmeler pasif).
var busy: bool = false
## Süren iş: "buy" (oyuncu SATIN AL'a bastı), "restore" (GERİ YÜKLE) ya da "" (açılıştaki sessiz yükleme). purchased
## bu iş sürerken gelir: main teşekkür eder ya da "paketin geri geldi" der.
var job: String = ""
## Sahte sağlayıcının sayaçları (bot denetler).
var fake_purchases: int = 0
var fake_restores: int = 0

var _platform: String = ""
var _ids: Dictionary = {}
var _fake_prices: Dictionary = {}
var _native: Node = null
var _loading: bool = false
var _busy_left: float = 0.0
var _fake_left: float = -1.0
var _fake_job: String = ""
var _fake_product: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_read_data()
	if OS.has_feature("android"):
		_platform = "android"
	elif OS.has_feature("ios"):
		_platform = "ios"
	if not _platform.is_empty() and ResourceLoader.exists(NATIVE_PATH):
		# Arka planda: eklentinin ayrıştırılması açılışı bekletmesin.
		_loading = ResourceLoader.load_threaded_request(NATIVE_PATH, "", true) == OK


func _process(delta: float) -> void:
	if _loading:
		_poll_native()
	var step := minf(delta, MAX_STEP)
	if busy:
		_busy_left -= step
		if _busy_left <= 0.0 and _fake_left < 0.0:
			busy = false
			job = ""
			changed.emit()
	if _fake_left >= 0.0:
		_fake_left -= step
		if _fake_left < 0.0:
			_fake_answer()


# --- Durum ---------------------------------------------------------------------

## Mağaza bu cihazda var ve bağlı mı (masaüstünde sahte kip).
func available() -> bool:
	if _platform.is_empty():
		return fake_mode != "none"
	return _native != null and bool(_native.get("connected"))


## Ürünün fiyatı, mağazanın yazdığı gibi (oyuncunun para birimiyle; "99,99 TL"). Bilinmiyorsa boş: satın alma düğmesi
## fiyatsız gösterilmez (gelir kuralı: fiyat her zaman gerçek parayla yazar).
func price_text(product: String) -> String:
	if _platform.is_empty():
		return str(_fake_prices.get(product, "")) if fake_mode != "none" else ""
	if _native == null:
		return ""
	return str(_native.call("price", product))


func owns(product: String) -> bool:
	return GameState.save != null and StoreRules.owns(GameState.save, product)


func is_supporter() -> bool:
	return GameState.save != null and StoreRules.is_supporter(GameState.save)


## SATIN AL basılabilir mi.
func can_buy(product: String) -> bool:
	return not busy and available() and not owns(product) and not price_text(product).is_empty()


## Mağaza bağlı değilse ya da fiyat gelmediyse yeniden dener (dükkânın sekmesi açılınca).
func refresh() -> void:
	if _native != null and not busy:
		_native.call("refresh")


# --- Satın alma ----------------------------------------------------------------

func buy(product: String) -> void:
	if not can_buy(product) or not _ids.has(product):
		return
	_set_busy()
	job = "buy"
	if _platform.is_empty():
		_fake_start("buy", product)
		return
	_native.call("buy", product)


## GERİ YÜKLE: mağazadan sahip olunanları yeniden yükler.
func restore() -> void:
	if busy:
		return
	if _platform.is_empty():
		if fake_mode == "none":
			restored.emit(-1)
			return
		_set_busy()
		job = "restore"
		_fake_start("restore", "")
		return
	if _native == null:
		restored.emit(-1)
		return
	_set_busy()
	job = "restore"
	_native.call("restore")


## Geliştirme sürümünün DESTEKÇİ düğmesi: paketi verir (teşekkürüyle) ya da kayıttan siler (telefonda paketi denemek
## için; mağazaya gitmez).
func debug_toggle() -> void:
	if GameState.save == null:
		return
	if is_supporter():
		StoreRules.debug_revoke(GameState.save, StoreRules.SUPPORTER)
		GameState.save_game()
		changed.emit()
		return
	job = "buy"
	_granted(StoreRules.SUPPORTER)
	job = ""


# --- Sağlayıcıdan gelenler (purchases_native.gd ve sahte sağlayıcı) ------------------

## Mağaza bir ürünü onayladı (satın alma, geri yükleme ya da açılıştaki sessiz yükleme).
func _granted(product: String) -> void:
	if GameState.save == null:
		return
	if StoreRules.grant(GameState.save, product):
		GameState.save_game()
		changed.emit()
		purchased.emit(product)


## Oyuncunun başlattığı satın alma bitti (verildiyse _granted ondan önce çağrıldı).
func _bought(product: String) -> void:
	busy = false
	job = ""
	changed.emit()
	if not owns(product):
		failed.emit(product, "error")


func _failed(product: String, reason: String) -> void:
	busy = false
	job = ""
	changed.emit()
	failed.emit(product, reason if REASONS.has(reason) else "error")


func _restored(count: int) -> void:
	busy = false
	job = ""
	changed.emit()
	restored.emit(count)


## Bağlantı ya da fiyatlar değişti.
func _native_changed() -> void:
	changed.emit()


# --- İç işler --------------------------------------------------------------------

func _read_data() -> void:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		return
	var raw: Variant = JSON.parse_string(f.get_as_text())
	if not raw is Dictionary or not (raw as Dictionary).get("products") is Dictionary:
		return
	var products: Dictionary = (raw as Dictionary)["products"]
	for key: Variant in products:
		var p: Variant = products[key]
		if p is Dictionary:
			_ids[str(key)] = str((p as Dictionary).get("id", ""))
			_fake_prices[str(key)] = str((p as Dictionary).get("fake_price", ""))


func _poll_native() -> void:
	var status := ResourceLoader.load_threaded_get_status(NATIVE_PATH)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	_loading = false
	if status != ResourceLoader.THREAD_LOAD_LOADED:
		push_warning("Purchases: satın alma eklentisi yüklenemedi")
		return
	var script := ResourceLoader.load_threaded_get(NATIVE_PATH) as GDScript
	if script == null:
		return
	_native = script.new() as Node
	_native.name = "Native"
	add_child(_native)
	_native.call("start", self, _ids)


func _set_busy() -> void:
	busy = true
	_busy_left = BUSY_TIMEOUT
	changed.emit()


func _fake_start(job: String, product: String) -> void:
	_fake_job = job
	_fake_product = product
	_fake_left = FAKE_SECONDS


func _fake_answer() -> void:
	if _fake_job == "restore":
		fake_restores += 1
		_restored(StoreRules.owned(GameState.save).size() if GameState.save != null else 0)
		return
	var product := _fake_product
	match fake_mode:
		"buy":
			fake_purchases += 1
			_granted(product)
			_bought(product)
		"cancel":
			_failed(product, "cancelled")
		"pending":
			_failed(product, "pending")
		_:
			_failed(product, "error")
