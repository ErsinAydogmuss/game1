@tool
extends EditorPlugin
## godot-iap'in (addons/godot-iap, MIT) yalnızca dışa aktarma parçası. Eklentinin kendi editör eklentisi açılınca
## project.godot'a GodotIapPlugin autoload'ını ekler: 370 KB'lık türler dosyası her açılışta (testlerde, botlarda,
## masaüstünde de) yüklenirdi. Olta onu açmaz; satın almayı Purchases yalnızca telefonda, arka planda yükler.
## Bu eklenti godot-iap'in dışa aktarma işini aynen kaydeder: Android'de AAR, Maven bağımlılıkları ve Gradle
## şablonunun hazırlığı (AGP, compile SDK), iPhone'da GodotIap ve SwiftGodotRuntime çerçevelerinin gömülmesi.

const IapPlugin := preload("res://addons/godot-iap/godot_iap_plugin.gd")

var _export: EditorExportPlugin


func _enter_tree() -> void:
	_export = IapPlugin.GodotIapExportPlugin.new()
	add_export_plugin(_export)


func _exit_tree() -> void:
	if _export != null:
		remove_export_plugin(_export)
		_export = null
