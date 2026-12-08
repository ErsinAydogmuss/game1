class_name IceLake
extends RefCounted
## Buz Gölü (Destekçi Paketi; docs/gdd.md §10.10): kimler girer, açılışta hangi gölde açılır. Saf: kayıt ve içerik
## parametre; yapıda açık olup olmadığını (enabled) çağıran verir.

const ID := "ice_lake"
## Yayın sürümünde Buz Gölü bu ayarla açılır: 1.2.0'dan beri project.godot'ta true (test_ice_lake denetler). 1.1.0'da
## kapalıydı: yarım iş paketine görünür girmesin diye yalnızca geliştirme sürümünde ve botlarda açıktı.
const ENABLED_SETTING := "olta/ice_lake"


## Bu yapıda Buz Gölü var mı (geliştirme sürümü ya da project.godot'un ayarı).
static func enabled() -> bool:
	return OS.is_debug_build() or bool(ProjectSettings.get_setting(ENABLED_SETTING, false))


## Gölün rütbe şartı (spots.json "rank"; Buz Gölü 5).
static func rank_of(db: ContentDB, spot_id: String = ID) -> int:
	return int(db.spot(spot_id).get("rank", 1))


## Girilemiyorsa nedeni: "supporter" (Destekçi Paketi yok), "rank" (rütbe yetmiyor); girilebiliyorsa "".
## Paket önce bakılır: paketsize rütbeyi söylemek "rütbe 5'te açılır" gibi yanlış bir vaat olurdu.
static func lock_reason(db: ContentDB, save: SaveData, spot_id: String = ID) -> String:
	var spot := db.spot(spot_id)
	if spot.is_empty():
		return "missing"
	if bool(spot.get("supporter", false)) and not StoreRules.is_supporter(save):
		return "supporter"
	if Rank.rank(db, save) < int(spot.get("rank", 1)):
		return "rank"
	return ""


static func is_open(db: ContentDB, save: SaveData, spot_id: String = ID) -> bool:
	return lock_reason(db, save, spot_id).is_empty()


## Açılışta (ve göl değişince) kurulacak göl: kayıttaki göl girilebiliyorsa o, yoksa ana göl (paket silindi,
## kayıt değişti ya da yapıda Buz Gölü kapalı).
static func spot_of(db: ContentDB, save: SaveData, on: bool) -> String:
	if on and save.place == ID and is_open(db, save):
		return ID
	return db.main_spot


## Donmuş göl mü (Buz Gölü).
static func is_frozen(db: ContentDB, spot_id: String) -> bool:
	return bool(db.spot(spot_id).get("frozen", false))


## Oyuncu şimdi donmuş gölde mi (açılışta kurulan göl: spot_of; paneller havayı kar diye göstersin).
static func frozen_now(db: ContentDB, save: SaveData) -> bool:
	return is_frozen(db, spot_of(db, save, enabled()))
