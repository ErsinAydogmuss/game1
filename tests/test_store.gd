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


func test_store_error_codes() -> void:
	assert_eq(StoreRules.reason_for("user-cancelled"), "cancelled", "vazgeçti")
	assert_eq(StoreRules.reason_for("deferred-payment"), "pending", "iPhone'da aile onayı bekliyor: hata değil")
	assert_eq(StoreRules.reason_for("pending"), "pending", "ödeme bekliyor")
	assert_eq(StoreRules.reason_for("network-error"), "offline", "internet yok")
	assert_eq(StoreRules.reason_for("service-disconnected"), "offline", "mağaza bağlantısı koptu")
	assert_eq(StoreRules.reason_for("billing-unavailable"), "offline", "cihazda Play faturalandırması yok")
	assert_eq(StoreRules.reason_for("item-unavailable"), "error", "ürün yok")
	assert_eq(StoreRules.reason_for(""), "error", "kodsuz hata")
	var purchases: GDScript = load("res://scripts/autoload/purchases.gd")
	var reasons: Array = purchases.get_script_constant_map()["REASONS"]
	for code: String in ["user-cancelled", "deferred-payment", "network-error", "unknown"]:
		assert_true(reasons.has(StoreRules.reason_for(code)), "neden Purchases.REASONS'ta: %s" % code)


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


## Destekçinin dünyadaki süsleri (Tekir'in fuları, sandalın boyası): yalnızca destekçide, varsayılan açık,
## açılıp kapanır; destekçi olmayanın seçeneği yazılmaz.
func test_supporter_options() -> void:
	var save := SaveData.create_new(1000)
	assert_true(not StoreRules.cat_scarf(save) and not StoreRules.boat_paint(save), "paketsiz süs yok")
	StoreRules.set_option(save, StoreRules.SCARF, true)
	assert_true(not StoreRules.cat_scarf(save), "paketsiz seçenek işe yaramaz")
	assert_true(not save.settings.has(StoreRules.SETTINGS_KEY), "paketsiz kayda bir şey yazılmaz")
	StoreRules.grant(save, StoreRules.SUPPORTER)
	assert_true(StoreRules.cat_scarf(save) and StoreRules.boat_paint(save), "paketle ikisi de açık")
	StoreRules.set_option(save, StoreRules.PAINT, false)
	assert_true(StoreRules.cat_scarf(save) and not StoreRules.boat_paint(save), "boya kapatıldı, fular açık")
	assert_true(StoreRules.is_supporter(save), "seçenek sahipliği silmez")
	var back := SaveData.from_dict(JSON.parse_string(JSON.stringify(save.to_dict())))
	assert_true(not StoreRules.boat_paint(back) and StoreRules.cat_scarf(back), "seçenekler kayıtla döner")
	StoreRules.set_option(back, StoreRules.PAINT, true)
	assert_true(StoreRules.boat_paint(back), "boya yeniden açıldı")
	StoreRules.set_option(back, "magic", true)
	assert_true(not (back.settings[StoreRules.SETTINGS_KEY] as Dictionary).has("magic"), "bilinmeyen seçenek yazılmaz")


## Sandalın boyası: paletin sandalın kullandığı iki ahşap sütunu boyanır, öteki renkler aynı; sandalın kendi
## malzemesine dokunulmaz (kopya).
func test_boat_paint_recolors_only_the_boat_columns() -> void:
	if not ModelLibrary.has("boat"):
		return
	var holder := Node3D.new()
	var nodes := ModelLibrary.merge(holder, "Boat", [["boat", Transform3D.IDENTITY]])
	var plain := nodes[0].material_override as StandardMaterial3D
	var painted := LakeScene.painted_boat(plain) as StandardMaterial3D
	assert_true(painted != null and painted != plain, "boyalı kopya kuruldu")
	var before := plain.albedo_texture.get_image()
	var after := painted.albedo_texture.get_image()
	after.convert(before.get_format())
	for column: Array in LakeScene.PAINT_COLUMNS:
		var x := int(column[0]) + 8
		var y := LakeScene.PAINT_REF_Y
		assert_true(not before.get_pixel(x, y).is_equal_approx(after.get_pixel(x, y)), "sütun %d boyandı" % x)
		var want: Color = column[1]
		assert_true(absf(after.get_pixel(x + 8, y).r - want.r) < 0.03, "dayanak satırında boyanın rengi (%d)" % x)
	for p: Vector2i in [Vector2i(100, 100), Vector2i(400, 450), Vector2i(360, 300)]:
		assert_true(before.get_pixelv(p).is_equal_approx(after.get_pixelv(p)), "öteki renk aynı: %s" % str(p))
	holder.free()
