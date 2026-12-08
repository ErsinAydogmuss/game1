extends Node
## Purchases'ın telefondaki sağlayıcısı: godot-iap (addons/godot-iap, MIT; iPhone'da StoreKit 2, Android'de Play
## Billing). Yalnızca telefonda, açılıştan sonra arka planda yüklenir (Purchases._poll_native): eklentinin dosyaları
## buradaki preload'larla birlikte iş parçacığında ayrıştırılır.
##
## Satın almaları eklentinin "purchase flow"u doğrular ve bitirir (Android'de onaylar: onaylanmayan satın almayı
## Google 3 günde iade eder; iPhone'da işlemi bitirir). Sunucumuz yok (oyun tek kişilik, çevrimdışı oynanır):
## iPhone'da cihazın kendi doğrulaması (StoreKit'in imzalı işlemleri: confirm_on_device_ios), Android'de Play'in
## bildirdiği tamamlanmış satın alma (_confirm_android).

const Wrapper := preload("res://addons/godot-iap/godot_iap.gd")
const Types := preload("res://addons/godot-iap/types.gd")
const Failure := preload("res://addons/godot-iap/purchase_flow_failure.gd")

## Mağazaya bağlı mı.
var connected: bool = false

var _owner: Node
var _ids: Dictionary = {}
var _by_sku: Dictionary = {}
var _prices: Dictionary = {}
var _iap: GodotIapWrapper
var _flow: RefCounted
## Oyuncunun şu an satın aldığı ürün (mağazanın cevabını teşekküre ya da hataya çevirmek için).
var _buying: String = ""
var _working: bool = false


func start(owner: Node, ids: Dictionary) -> void:
	_owner = owner
	_ids = ids
	for product: Variant in ids:
		_by_sku[str(ids[product])] = str(product)
	_iap = Wrapper.new()
	_iap.name = "GodotIap"
	add_child(_iap)
	var confirm: Callable = _iap.confirm_on_device_ios({ "grant": _grant }) if OS.has_feature("ios") \
			else _confirm_android
	_flow = _iap.create_purchase_flow({
		"confirm_with_backend": confirm,
		"is_consumable": func(_sku: Variant) -> bool: return false,
	})
	_flow.connect("purchase_processed", _on_processed)
	_iap.purchase_error.connect(_on_error)
	_iap.disconnected.connect(_on_disconnected)
	await _connect()


## Bağlantı ya da fiyatlar eksikse yeniden dener (dükkânın sekmesi açılınca).
func refresh() -> void:
	if _working:
		return
	if not connected:
		await _connect()
	elif _prices.size() < _ids.size():
		await _fetch_prices()
		_owner.call("_native_changed")


func price(product: String) -> String:
	return str(_prices.get(product, ""))


func buy(product: String) -> void:
	var sku := str(_ids.get(product, ""))
	if sku.is_empty() or not connected:
		_owner.call("_failed", product, "offline")
		return
	_buying = product
	var props: Variant = Types.RequestPurchaseProps.new()
	props.request = Types.RequestPurchasePropsByPlatforms.new()
	props.request.google = Types.RequestPurchaseAndroidProps.new()
	var skus: Array[String] = [sku]
	props.request.google.skus = skus
	props.request.apple = Types.RequestPurchaseIosProps.new()
	props.request.apple.sku = sku
	props.type = Types.ProductQueryType.IN_APP
	_iap.request_purchase(props)


func restore() -> void:
	if _working or not connected:
		await _connect()
	if not connected:
		_owner.call("_restored", -1)
		return
	if OS.has_feature("ios"):
		# AppStore.sync(): Apple hesabına giriş penceresi çıkabilir; vazgeçilirse yine de cihazdakiler okunur.
		await _iap.restore_purchases()
	var outcomes: Variant = await _flow.call("recover_purchases", true)
	if not outcomes is Array:
		_owner.call("_restored", -1)
		return
	var count := 0
	for product: Variant in _ids:
		if bool(_owner.call("owns", str(product))):
			count += 1
	_owner.call("_restored", count)


# --- İç işler --------------------------------------------------------------------

func _connect() -> void:
	if _working:
		# Açılıştaki bağlantı sürüyor (iPhone'da init_connection bekler): ikinci bir bağlantı kurma, onu bekle.
		while _working:
			await get_tree().process_frame
		return
	_working = true
	connected = await _iap.init_connection()
	if connected:
		# Bitmemiş ve sahip olunan satın almalar sessizce (giriş penceresi olmadan): yeniden kurulan oyunda paket döner.
		await _flow.call("recover_purchases", true)
		await _fetch_prices()
	_working = false
	_owner.call("_native_changed")


func _fetch_prices() -> void:
	var request: Variant = Types.ProductRequest.new()
	var skus: Array[String] = []
	for product: Variant in _ids:
		skus.append(str(_ids[product]))
	request.skus = skus
	request.type = Types.ProductQueryType.IN_APP
	var products: Array = await _iap.fetch_products(request)
	for p: Variant in products:
		var sku := str(p.get("id"))
		if _by_sku.has(sku):
			_prices[_by_sku[sku]] = str(p.get("display_price"))


## Mağazanın onayladığı satın almayı kayda yazar (eklenti işlemi bundan sonra bitirir). Aynı satın alma birden çok
## gelebilir: StoreRules.grant ikincisinde bir şey yapmaz. Kayda yazılamadıysa false: eklenti işlemi bitirmez, sonraki
## açılışta yeniden gelir.
func _grant(purchase: Dictionary, _is_consumable: bool) -> bool:
	var product := str(_by_sku.get(str(purchase.get("productId", "")), ""))
	if product.is_empty():
		return true
	_owner.call("_granted", product)
	return bool(_owner.call("owns", product))


## Android: Play'in bildirdiği tamamlanmış satın alma (bekleyen ödemeyi akış zaten ayırır).
func _confirm_android(purchase: Dictionary, is_consumable: bool) -> Variant:
	if str(purchase.get("purchaseState", "")) != "purchased":
		return { "status": "store_pending" }
	if not _grant(purchase, is_consumable):
		return Failure.new("Satın alma kayda yazılamadı")
	return { "status": "entitled", "alreadyGranted": false }


func _on_processed(purchase: Dictionary, status: Variant) -> void:
	var product := str(_by_sku.get(str(purchase.get("productId", "")), ""))
	if product.is_empty() or product != _buying:
		return
	_buying = ""
	match str(status.get("status")):
		"entitled":
			_owner.call("_bought", product)
		"store_pending":
			_owner.call("_failed", product, "pending")
		_:
			_owner.call("_failed", product, "error")


func _on_error(error: Dictionary) -> void:
	# Fiyat, geri yükleme ve doğrulama gibi öteki işlerin hataları "method" taşır: satın alma sürüyor.
	if _buying.is_empty() or error.has("method"):
		return
	var product := _buying
	var code := str(error.get("code", ""))
	if code == "already-owned":
		# Başka cihazda ya da önceki kurulumda alınmış: geri yükle, satın alınmış say.
		_buying = ""
		await _flow.call("recover_purchases", true)
		_owner.call("_bought", product)
		return
	_buying = ""
	_owner.call("_failed", product, StoreRules.reason_for(code))


## Mağaza bağlantısı koptu (Android'de Play'in faturalandırma hizmeti): sonraki SATIN AL ya da dükkânın sekmesi
## yeniden bağlanır, bağlanınca bitmemiş satın almalar yine yüklenir. Süren satın almanın cevabı kaybolabilir:
## oyuncu "Mağazaya bağlanılamadı" görür; ödendiyse paket bağlanınca gelir.
func _on_disconnected() -> void:
	connected = false
	if not _buying.is_empty():
		var product := _buying
		_buying = ""
		_owner.call("_failed", product, "offline")
	_owner.call("_native_changed")
