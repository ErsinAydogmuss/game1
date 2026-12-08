extends BaseTest
## Gerçek parayla satın alma (Destekçi Paketi, 8 Aralık 2026): ürünlerin verisi (data/store.json), sahiplik kuralları
## (StoreRules: kaydın ayarlarında, hiç geri alınmaz, kayıt sıfırlanınca taşınır), satın alma eklentisinin
## (addons/godot-iap) projeye bağlanışı: autoload'suz dışa aktarma eklentisi, iPhone çerçeveleri, Android AAR,
## Linux yer tutucusu, paketlere girenler ve girmeyenler.

const PRESETS := "res://export_presets.cfg"


func _data() -> Dictionary:
	var f := FileAccess.open("res://data/store.json", FileAccess.READ)
	assert_true(f != null, "data/store.json var")
	if f == null:
		return {}
	var raw: Variant = JSON.parse_string(f.get_as_text())
	assert_true(raw is Dictionary, "data/store.json sözlük")
	return raw if raw is Dictionary else {}


func test_store_data_is_valid() -> void:
	var raw := _data()
	assert_eq(StoreRules.validate(raw), "", "data/store.json denetimden geçer")
	var supporter: Dictionary = (raw.get("products", {}) as Dictionary).get(StoreRules.SUPPORTER, {})
	assert_eq(str(supporter.get("id", "")), "com.juiloot.olta.supporter", "Destekçi Paketi'nin mağaza kimliği")
	assert_eq(str(supporter.get("fake_price", "")), "99,99 TL", "masaüstünde Türkiye fiyatı (Ersin'in kararı)")


func test_validate_catches_mistakes() -> void:
	assert_true(StoreRules.validate({}) != "", "products yok")
	assert_true(StoreRules.validate({ "products": { "gold": { "id": "com.x.gold", "fake_price": "1" } } }) != "",
			"bilinmeyen ürün")
	assert_true(StoreRules.validate({ "products": { "supporter": { "id": "Com.Olta.Supporter", "fake_price": "1" } } })
			!= "", "büyük harfli kimlik (Google Play kabul etmez)")
	assert_true(StoreRules.validate({ "products": { "supporter": { "id": "com.olta.supporter" } } }) != "",
			"fiyatsız (masaüstünde fiyatsız düğme olmaz)")


func test_grant_and_owns() -> void:
	var save := SaveData.create_new(1_700_000_000)
	assert_true(not StoreRules.is_supporter(save), "yeni oyuncu destekçi değil")
	assert_eq(StoreRules.owned(save).size(), 0, "hiçbir şey alınmamış")
	assert_true(StoreRules.grant(save, StoreRules.SUPPORTER), "ilk verişte true")
	assert_true(StoreRules.is_supporter(save), "destekçi")
	assert_true(not StoreRules.grant(save, StoreRules.SUPPORTER), "ikinci verişte false (mağaza aynı satın almayı yine bildirir)")
	assert_eq(StoreRules.owned(save).size(), 1, "bir kez yazılır")
	assert_true(not StoreRules.grant(save, "coins_1000"), "bilinmeyen ürün verilmez")


func test_ownership_survives_save_round_trip_and_reset() -> void:
	var save := SaveData.create_new(1_700_000_000)
	StoreRules.grant(save, StoreRules.SUPPORTER)
	var back := SaveData.from_dict(save.to_dict())
	assert_true(StoreRules.is_supporter(back), "kayıttan dönünce destekçi")
	var fresh := SaveData.create_new(1_700_000_100)
	StoreRules.carry(back, fresh)
	assert_true(StoreRules.is_supporter(fresh), "kayıt sıfırlanınca satın alınan yeni kayda geçer")
	var other := SaveData.create_new(1_700_000_100)
	StoreRules.carry(SaveData.create_new(1), other)
	assert_true(not StoreRules.is_supporter(other), "almayanın yeni kaydı da destekçi değil")


func test_broken_settings_do_not_crash() -> void:
	var save := SaveData.create_new(1)
	save.settings[StoreRules.SETTINGS_KEY] = "bozuk"
	assert_true(not StoreRules.is_supporter(save), "bozuk ayar: destekçi değil")
	assert_true(StoreRules.grant(save, StoreRules.SUPPORTER), "bozuk ayarın üstüne yazılır")
	save.settings[StoreRules.SETTINGS_KEY] = { "owned": [StoreRules.SUPPORTER, "nope", StoreRules.SUPPORTER] }
	assert_eq(StoreRules.owned(save), [StoreRules.SUPPORTER] as Array[String], "bilinmeyen ve tekrar edenler atlanır")


func test_purchases_is_wired_into_the_project() -> void:
	assert_eq(str(ProjectSettings.get_setting("autoload/Purchases", "")), "*res://scripts/autoload/purchases.gd",
			"Purchases autoload'u")
	assert_true(not ProjectSettings.has_setting("autoload/GodotIapPlugin"),
			"eklentinin kendi autoload'u yok (türleri her açılışta yüklenirdi; Purchases telefonda arka planda yükler)")
	var plugins: PackedStringArray = ProjectSettings.get_setting("editor_plugins/enabled", PackedStringArray())
	assert_true(plugins.has("res://addons/olta_iap/plugin.cfg"), "Olta'nın dışa aktarma eklentisi açık")
	assert_true(not plugins.has("res://addons/godot-iap/plugin.cfg"), "godot-iap'in editör eklentisi kapalı (autoload ekler)")
	assert_true(FileAccess.file_exists("res://addons/godot-iap/LICENSE"), "eklentinin lisansı depoda")
	for part: String in ["res://addons/godot-iap/android/GodotIap.release.aar",
			"res://addons/godot-iap/android/GodotIap.debug.aar",
			"res://addons/godot-iap/android/GodotIap.gdap",
			"res://addons/godot-iap/bin/ios/GodotIap.framework/GodotIap",
			"res://addons/godot-iap/bin/ios/SwiftGodotRuntime.framework/SwiftGodotRuntime",
			"res://addons/godot-iap/bin/linux/libgodot_iap_stub.so"]:
		assert_true(FileAccess.file_exists(part), "eklentinin parçası depoda: " + part.trim_prefix("res://addons/godot-iap/"))
	var ext := ConfigFile.new()
	assert_eq(ext.load("res://addons/godot-iap/bin/godot_iap.gdextension"), OK, ".gdextension okunur")
	assert_eq(str(ext.get_value("libraries", "linux.x86_64", "")), "linux/libgodot_iap_stub.so",
			"Linux'ta boş yer tutucu (her açılışta hata basılmasın)")
	assert_true(str(ext.get_value("libraries", "ios.arm64", "")).begins_with("ios/"), "iPhone kütüphanesi")


func test_native_provider_parses() -> void:
	# Telefonda arka planda yüklenen sağlayıcı ve eklentinin betikleri bu Godot'da ayrışır.
	var script := load("res://scripts/autoload/purchases_native.gd") as GDScript
	assert_true(script != null and script.can_instantiate(), "purchases_native.gd ayrışır")


func test_presets_package_the_plugin_right() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(PRESETS), OK, "export_presets.cfg okunur")
	var ios := ""
	var android := ""
	for section: String in cfg.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options"):
			match str(cfg.get_value(section, "name", "")):
				"iPhone":
					ios = section
				"Android":
					android = section
	var editor_only: Array[String] = ["addons/godot-iap/godot_iap_plugin.gd", "addons/godot-iap/android_export.gd",
			"addons/olta_iap/*"]
	for section: String in [ios, android]:
		var exclude := str(cfg.get_value(section, "exclude_filter", ""))
		for f: String in editor_only:
			assert_true(exclude.contains(f), "%s: editör parçası pakete girmez: %s" % [section, f])
	# Android'de iPhone'un çerçevesi pakete girmezse extension_list.cfg onu saymaz: telefonda "kütüphane yok" hatası olmaz.
	assert_true(str(cfg.get_value(android, "exclude_filter", "")).contains("addons/godot-iap/bin/*"),
			"Android: iPhone ve Mac kütüphaneleri pakete girmez")
	assert_true(not str(cfg.get_value(ios, "exclude_filter", "")).contains("addons/godot-iap/bin/*"),
			"iPhone: .gdextension pakete girer")
	assert_eq(str(cfg.get_value(android + ".options", "openiap/android_store", "")), "play",
			"Android: Google Play'in faturalandırması (cihaza bakıp tahmin etmez)")
