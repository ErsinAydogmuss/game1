class_name StatsRules
extends RefCounted
## Oyuncu istatistikleri (Kazı'nın v0.16.2 katmanının Olta'ya uyarlanmışı; Ersin'in kararı, 9 Aralık 2026; docs/istatistik.md,
## sunucu tools/supabase/olta_stats.sql): ayarların "player_stats" sözlüğü ve sunucuya giden rapor. Saf: test edilir
## (test_stats_rules.gd); gönderimi Stats autoload'u yapar.
##
## Oyuncu yalnızca kayıttaki rastgele oyuncu numarasıyla (SaveData.player_id, 128 bit) bilinir: isim, e-posta, reklam
## kimliği, cihaz numarası, konum gönderilmez. Sayaçlar (açılış, oyun süresi, izlenen reklamlar) ayarlarda birikir; kayıt
## sıfırlansa da kalır (carry). Oyuncu Ayarlar → Gizlilik → Oyun istatistikleri'nden kapatabilir ("off"); kapalıyken
## hiçbir şey gönderilmez. Ayarlardaki anahtar "player_stats": kaydın "stats"i oyunun kendi sayaçları (satış, bırakma).
## Oyuncu istatistik satırını (ne toplandığı, AÇIK / KAPALI) görmeden hiçbir rapor gitmez ("told": AdNoticePanel'in
## satırı ekranda açılınca); kapalıyken sayaçlar da işlemez (yeniden açınca kapalı geçen süre gitmesin).

const KEY := "player_stats"
## Reklam türleri (Ads.ad_watched).
const REWARDED := "rewarded"
const INTERSTITIAL := "interstitial"
## Açılıştan sonra ilk rapor (sn; açılışın ağır işleri bitsin), sonra oyun sürerken aralıklarla; iki rapor arası en az
## MIN_GAP (rütbe, göl ya da satın alım değişince istenen rapor bu kadar bekler; arka plana geçişte beklemez).
const FIRST_DELAY := 20.0
const SEND_EVERY := 300.0
const MIN_GAP := 30.0
## Kare başına en çok sayılan oyun süresi (sn): telefon arka plandan dönünce ilk karenin delta'sı uzakta geçen bütün
## süredir (Godot kırpmaz; main'in MAX_FRAME'i gibi).
const MAX_STEP := 0.25
## Sunucunun işlevi. Olta, Kazı'nın Supabase projesinde kendi tablosuna (olta_players) yazar (Ersin'in seçimi).
const FUNCTION := "report_olta"
## Raporun alanları (test_stats_rules: rapora kişisel bir alan girmesin; sunucu başkasını yok sayar).
const FIELDS: Array[String] = [
	"id", "platform", "version", "locale", "debug", "sessions", "play_seconds", "ads_rewarded", "ads_interstitial",
	"rank", "coins", "catches", "species", "ice_species", "bosses", "ice_boss", "letters", "map_pieces", "dough",
	"keeper", "ending", "love", "requests", "released", "lake", "technique", "techniques", "zones", "character",
	"purchases",
]
## Bayrakların önekleri (kayıttan türer: FirstSteps.VISITED).
const VISITED := "visited_"


## Ayarlardaki istatistik durumu (yoksa kurulur; aynı sözlük döner).
static func state(settings: Dictionary) -> Dictionary:
	var raw: Variant = settings.get(KEY)
	if typeof(raw) != TYPE_DICTIONARY:
		raw = {}
		settings[KEY] = raw
	var st: Dictionary = raw
	for key: String in ["sessions", "play", REWARDED, INTERSTITIAL]:
		if not st.has(key):
			st[key] = 0
	if not st.has("off"):
		st["off"] = false
	if not st.has("told"):
		st["told"] = false
	return st


## Oyuncu istatistik satırını gördü mü (görmeden rapor gitmez).
static func is_told(st: Dictionary) -> bool:
	return bool(st.get("told", false))


static func set_told(st: Dictionary) -> void:
	st["told"] = true


## Rapor gidebilir mi: oyuncu satırı gördü ve kapatmadı.
static func may_send(st: Dictionary) -> bool:
	return is_told(st) and not is_off(st)


## Oyuncu kendi kapattı mı.
static func is_off(st: Dictionary) -> bool:
	return bool(st.get("off", false))


static func set_off(st: Dictionary, off: bool) -> void:
	st["off"] = off


## Oyun bir kez daha açıldı.
static func begin_session(st: Dictionary) -> void:
	st["sessions"] = int(st.get("sessions", 0)) + 1


## Oyunda geçen süre (sn; uygulama öndeyken; kapalıyken sayılmaz, kare başına en çok MAX_STEP).
static func add_play(st: Dictionary, seconds: float) -> void:
	if is_off(st):
		return
	st["play"] = float(st.get("play", 0)) + clampf(seconds, 0.0, MAX_STEP)


## Sonuna kadar izlenen ödüllü reklam ya da gösterilen geçiş reklamı.
static func count_ad(st: Dictionary, kind: String) -> void:
	if is_off(st):
		return
	if kind == REWARDED or kind == INTERSTITIAL:
		st[kind] = int(st.get(kind, 0)) + 1


## Kayıt sıfırlanınca (GameState.reset_save) oyuncunun seçimi (kapalıysa kapalı kalır), sayaçlar ve oyuncu numarası
## yeni kayda geçer: aynı oyuncu baştan başlar, Ayarlar'daki numarası değişmez.
static func carry(old: SaveData, fresh: SaveData) -> void:
	if old == null or fresh == null:
		return
	var raw: Variant = old.settings.get(KEY)
	if typeof(raw) == TYPE_DICTIONARY:
		fresh.settings[KEY] = (raw as Dictionary).duplicate(true)
	if not uuid(old.player_id).is_empty():
		fresh.player_id = old.player_id


## Kayıttaki oyuncu numarası (32 onaltılık hane) → sunucunun beklediği biçim (8-4-4-4-12); bozuksa boş.
static func uuid(player_id: String) -> String:
	var hex := player_id.to_lower()
	if hex.length() != 32 or not hex.is_valid_hex_number():
		return ""
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4), hex.substr(16, 4), hex.substr(20)]


## Gizlilik panelinde gösterilen kısa oyuncu numarası (silme isteğinde oyuncu bunu yazar): ilk 8 hane, büyük harf.
static func short_id(player_id: String) -> String:
	var id := uuid(player_id)
	return "" if id.is_empty() else id.substr(0, 8).to_upper()


## Sunucunun ayarı (data/stats.json): Supabase projesinin adresi ve açık (publishable / anon) anahtarı. İkisi de boşsa
## istatistik kapalı; doluysa biçimi doğru olmalı.
static func config_ok(cfg: Dictionary) -> bool:
	var url := str(cfg.get("url", ""))
	var key := str(cfg.get("key", ""))
	if url.is_empty() or key.is_empty():
		return false
	return url.begins_with("https://") and not url.ends_with("/") and key.length() >= 20 and not key.contains(" ")


## Raporun gideceği adres (sunucunun Olta için tek işlevi: report_olta).
static func endpoint(cfg: Dictionary) -> String:
	return str(cfg.get("url", "")) + "/rest/v1/rpc/" + FUNCTION


## İsteğin başlıkları. Supabase'in yeni açık anahtarı (sb_publishable_...) yalnızca "apikey" başlığıyla gider; eski
## anon anahtarı (JWT) "Authorization" başlığıyla da.
static func headers(key: String) -> PackedStringArray:
	var out := PackedStringArray(["Content-Type: application/json", "apikey: " + key])
	if not key.begins_with("sb_"):
		out.append("Authorization: Bearer " + key)
	return out


## Oyuncunun ilerlemesi (kayıttan türer; ayrı sayaç yok): rütbe, para, tutulan balık, defterdeki türler (ana göl ve Buz
## Gölü ayrı; canavarlar sayılmaz), bölge canavarları (ana gölün n/6'sı) ve Ak Sakal, Gölün Sırrı (mektup, harita parçası,
## altın hamur, Bekçi, bitiş filmi), göl sevgisinin seviyesi, biten istekler, göle bırakılanlar, kaldığı göl, elindeki
## teknik, kamışı alınmış teknikler, gidilen bölgeler, balıkçı.
static func progress(db: ContentDB, save: SaveData) -> Dictionary:
	if db == null or save == null:
		return {}
	var main := db.main_spot
	var ice_list: PackedStringArray = db.lake_species(IceLake.ID) if not db.spot(IceLake.ID).is_empty() else PackedStringArray()
	var techniques: Array[String] = []
	for t: String in ContentDB.TECHNIQUES:
		if Economy.technique_ready(db, save, t):
			techniques.append(t)
	var zones: Array[String] = []
	for key: Variant in save.flags:
		var k := str(key)
		if k.begins_with(VISITED) and bool(save.flags[key]):
			zones.append(k.substr(VISITED.length()))
	zones.sort()
	var ice_boss := false
	for id: String in Bosses.ICE_IDS:
		ice_boss = ice_boss or Bosses.caught(save, id)
	return {
		"rank": Rank.rank(db, save),
		"coins": save.coins,
		"catches": save.catches,
		"species": Records.species_count(save.records, db.lake_species(main)),
		"ice_species": 0 if ice_list.is_empty() else Records.species_count(save.records, ice_list),
		"bosses": Bosses.caught_count(db, save, main),
		"ice_boss": ice_boss,
		"letters": save.letters,
		"map_pieces": save.map_pieces,
		"dough": bool(save.flags.get(Secret.DOUGH_FLAG, false)),
		"keeper": save.keeper > 0,
		"ending": bool(save.flags.get(Story.ENDING_FLAG, false)),
		"love": LakeLove.level(db.rules, save.love),
		"requests": int(save.stats.get("requests", 0)),
		"released": int(save.stats.get("released", 0)),
		"lake": save.place if not save.place.is_empty() else main,
		"technique": save.technique,
		"techniques": techniques,
		"zones": zones,
		"character": save.character,
	}


## Sunucuya giden rapor ({ "p": {...} }: report_olta'nın tek argümanı). info: platform, version, locale, debug,
## purchases (satın alınan ürünler); prog: progress().
static func report(st: Dictionary, player_id: String, info: Dictionary, prog: Dictionary) -> Dictionary:
	var p := {
		"id": uuid(player_id),
		"platform": str(info.get("platform", "")),
		"version": str(info.get("version", "")),
		"locale": str(info.get("locale", "")),
		"debug": bool(info.get("debug", false)),
		"sessions": int(st.get("sessions", 0)),
		"play_seconds": int(float(st.get("play", 0))),
		"ads_rewarded": int(st.get(REWARDED, 0)),
		"ads_interstitial": int(st.get(INTERSTITIAL, 0)),
		"purchases": _strings(info.get("purchases", [])),
	}
	for key: String in ["rank", "coins", "catches", "species", "ice_species", "bosses", "letters", "map_pieces", "love",
			"requests", "released"]:
		p[key] = maxi(0, int(prog.get(key, 0)))
	for key: String in ["ice_boss", "dough", "keeper", "ending"]:
		p[key] = bool(prog.get(key, false))
	for key: String in ["lake", "technique", "character"]:
		p[key] = str(prog.get(key, ""))
	for key: String in ["techniques", "zones"]:
		p[key] = _strings(prog.get(key, []))
	return { "p": p }


static func _strings(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(raw) == TYPE_ARRAY or typeof(raw) == TYPE_PACKED_STRING_ARRAY:
		for v: Variant in raw:
			out.append(str(v))
	return out
