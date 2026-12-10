extends Node
## Oyuncu istatistikleri (autoload Stats; Kazı'nın v0.16.2 katmanının Olta'ya uyarlanmışı, Ersin'in kararı 9 Aralık 2026;
## docs/istatistik.md): oyun, oyuncunun rastgele numarasıyla (SaveData.player_id) birkaç dakikada bir Supabase'e kısa bir
## rapor gönderir: açılış sayısı, oyunda geçen süre, izlenen reklamlar, ilerleme (rütbe, türler, canavarlar, Gölün Sırrı,
## göl, teknikler, bölgeler) ve satın alımlar (StatsRules.report, StatsRules.progress). Sunucu tarafı
## tools/supabase/olta_stats.sql (Kazı'nın projesinde Olta'nın tablosu; tek işlev report_olta; tablo dışarıdan okunamaz).
##
## Ayar data/stats.json (Supabase'in adresi ve açık anahtarı; boşsa istatistik kapalı). Oyuncu Ayarlar → Gizlilik → Oyun
## istatistikleri'nden kapatabilir (StatsRules "off"). Botta (--autoplay) ve ekransız çalışmada kapalı; use_fake raporları
## göndermeden toplar. Gönderilemeyen rapor (internet yok) sonraki zamanda yeniden kurulur: sayaçlar ayarlarda birikir,
## sunucu yalnızca büyüyeni yazar. Geliştirme sürümünün raporları "debug" işaretli.
## Oyuncu satırı görmeden rapor gitmez (StatsRules "told": AdNoticePanel satırı ekranda açınca mark_told); yeni oyuncu
## ilk "Reklamlar hakkında" kartında, kartı eski sürümde görmüş oyuncu main'in bir kezlik kartında (needs_notice) görür.

signal sent(report: Dictionary)

const CONFIG_PATH := "res://data/stats.json"
const TIMEOUT := 15.0
## İlerlemenin büyük adımlarına (rütbe, göl, mektup, canavar, Bekçi) bu aralıkla bakılır (sn); değişince yakında rapor.
const WATCH_EVERY := 2.0

## Deneme kipi: raporlar gönderilmez, burada birikir.
var fake: bool = false
var fake_reports: Array[Dictionary] = []
## Son isteğin sonucu (HTTP kodu; 0: henüz yok / gönderilemedi).
var last_code: int = 0

var _config: Dictionary = {}
var _enabled: bool = false
var _http: HTTPRequest
var _busy: bool = false
var _wait: float = StatsRules.FIRST_DELAY
var _since_send: float = INF
var _pending: bool = false
var _active: bool = true
var _started: bool = false
var _watch: float = 0.0
var _milestone: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var raw: Variant = null
	if FileAccess.file_exists(CONFIG_PATH):
		raw = JSON.parse_string(FileAccess.get_file_as_string(CONFIG_PATH))
	_config = raw if typeof(raw) == TYPE_DICTIONARY else {}
	var bot := OS.get_cmdline_user_args().has("--autoplay")
	_enabled = StatsRules.config_ok(_config) and not bot and DisplayServer.get_name() != "headless"
	if not _enabled:
		return
	_http = HTTPRequest.new()
	_http.timeout = TIMEOUT
	# Arka plana geçişteki rapor, uygulama kare çizmeyi bırakınca da yoluna devam etsin.
	_http.use_threads = true
	_http.request_completed.connect(_on_completed)
	add_child(_http)
	_begin()


## Deneme kipi: ayar dosyasından bağımsız açılır, raporlar fake_reports'a.
func use_fake() -> void:
	fake = true
	fake_reports.clear()
	_enabled = true
	_started = false
	_begin()


## Sunucu ayarlı ve botta değil (Gizlilik panelinin satırı yalnızca o zaman görünür).
func available() -> bool:
	return _enabled


## Açık mı (sunucu ayarlı, botta değil), oyuncu satırı gördü mü ve kapatmamış mı.
func active() -> bool:
	var st := _state()
	return _enabled and not st.is_empty() and StatsRules.may_send(st)


## Oyuncu istatistik satırını henüz görmedi (main bir kez kartı açar; görmeden rapor gitmez).
func needs_notice() -> bool:
	var st := _state()
	return _enabled and not st.is_empty() and not StatsRules.is_told(st)


## Satır ekranda açıldı (AdNoticePanel): bundan sonra rapor gidebilir.
func mark_told() -> void:
	var st := _state()
	if st.is_empty() or StatsRules.is_told(st):
		return
	StatsRules.set_told(st)
	GameState.save_game()
	request_send()


## Gizlilik panelinin satırı: oyuncu istatistiği açar ya da kapatır. Açınca yakında bir rapor gider.
func set_allowed(allowed: bool) -> void:
	var st := _state()
	if st.is_empty():
		return
	StatsRules.set_off(st, not allowed)
	GameState.save_game()
	if allowed:
		request_send()


func allowed() -> bool:
	var st := _state()
	return not st.is_empty() and not StatsRules.is_off(st)


## Oyuncunun kısa numarası (Gizlilik panelinde; silme isteği için).
func short_id() -> String:
	return StatsRules.short_id(GameState.save.player_id) if GameState.save != null else ""


## Yakında bir rapor (ilerleme, satın alım): iki rapor arası en az MIN_GAP.
func request_send() -> void:
	_pending = true


func _begin() -> void:
	if _started:
		return
	var st := _state()
	if st.is_empty():
		return
	_started = true
	StatsRules.begin_session(st)
	_wait = StatsRules.FIRST_DELAY
	_since_send = INF
	_milestone = _milestone_key()
	if not Ads.ad_watched.is_connected(_on_ad_watched):
		Ads.ad_watched.connect(_on_ad_watched)
	if not Purchases.purchased.is_connected(_on_purchased):
		Purchases.purchased.connect(_on_purchased)


func _process(delta: float) -> void:
	if not _enabled:
		return
	if not _started:
		_begin()
		return
	var st := _state()
	if st.is_empty():
		return
	if _active:
		StatsRules.add_play(st, delta)
	_watch -= delta
	if _watch <= 0.0:
		_watch = WATCH_EVERY
		var key := _milestone_key()
		if key != _milestone:
			_milestone = key
			request_send()
	_wait -= delta
	_since_send += delta
	if not StatsRules.may_send(st):
		return
	if _wait <= 0.0 or (_pending and _since_send >= StatsRules.MIN_GAP):
		_send()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			_active = false
			# Arka plana geçerken son durum hemen gider (telefon uygulamayı kapatabilir).
			if _enabled and _started and active():
				_send()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			_active = true
		NOTIFICATION_WM_CLOSE_REQUEST:
			if _enabled and _started and active():
				_send()


func _send() -> void:
	# Önceki istek sürüyorsa (arka plandan dönüş) bu rapor bitince gitsin: sırası kaybolmaz.
	if _busy and not fake:
		_pending = true
		return
	_wait = StatsRules.SEND_EVERY
	_pending = false
	_since_send = 0.0
	var report := _report()
	if report.is_empty():
		return
	if fake:
		fake_reports.append(report)
		sent.emit(report)
		return
	var err := _http.request(StatsRules.endpoint(_config), StatsRules.headers(str(_config.get("key", ""))),
			HTTPClient.METHOD_POST, JSON.stringify(report))
	_busy = err == OK
	if err != OK:
		last_code = 0


func _on_completed(_result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_busy = false
	last_code = code
	if code >= 200 and code < 300:
		sent.emit({})


func _report() -> Dictionary:
	var st := _state()
	var save := GameState.save
	if st.is_empty() or save == null or StatsRules.uuid(save.player_id).is_empty():
		return {}
	return StatsRules.report(st, save.player_id, {
		"platform": OS.get_name(),
		"version": str(ProjectSettings.get_setting("application/config/version", "")),
		"locale": TranslationServer.get_locale(),
		"debug": OS.is_debug_build(),
		"purchases": StoreRules.owned(save),
	}, StatsRules.progress(GameState.db, save))


## İlerlemenin büyük adımları: değişince yakında bir rapor gider (oyuncu yarın açmasa da bugünkü adımı görülsün).
func _milestone_key() -> String:
	var save := GameState.save
	if save == null or GameState.db == null:
		return ""
	return "%d|%s|%d|%d|%d|%d" % [Rank.rank(GameState.db, save), save.place, save.letters, save.map_pieces,
			save.keeper, save.records.size()]


func _state() -> Dictionary:
	return StatsRules.state(GameState.save.settings) if GameState.save != null else {}


func _on_ad_watched(kind: String) -> void:
	var st := _state()
	if not st.is_empty():
		StatsRules.count_ad(st, kind)


func _on_purchased(_product: String) -> void:
	request_send()
