extends Node3D
## Ana sahne: her şeyi bağlar. Göl (LakeScene), balıkçı (Angler), iskelede oturan Dede (Elder),
## iskelenin başında Nine ve dükkânı (Nine, ShopStall), şamandıra, misina, gölgeler, kamera, arayüz
## ve balık tutma oturumu (FishingSession). Oyun mantığı oturumdadır; burası
## olayları dinleyip ses, titreşim, hareket ve yazıya çevirir. Her sesin bir görsel ve titreşim
## karşılığı vardır (iPhone'un sessiz anahtarı açık olabilir).
## Girdiyi InputRouter okur; --autoplay botu (yalnızca debug) gerçek dokunma olayları gönderir.

## Olta sudayken kamera eğimi; çekişmede ve balık gösterilirken yakınlaşma.
const LINE_PITCH := deg_to_rad(60.0)
const FIGHT_ZOOM := 0.9
const SHOW_ZOOM := 0.62
## Balık gösterilirken balıkçının önünde, kameraya doğru bu kadar uzakta (m).
const SHOW_REACH := 0.95
## Kartsız yakalayışta (tekrar eden balık) bildirimden sonra bu kadar sn içinde yeni atış serbest.
const QUICK_CATCH_TIME := 1.3
## Kovaya giren balıkta seçim (GÖLE BIRAK ya da KOVAYA) balık elde göründükçe: dokunulmazsa kovada kalır.
## Suya dokunmak (yeni atış) seçimi beklemeden bitirir.
const QUICK_CHOICE_TIME := CatchFx.HOLD_TIME
## Space ya da AT düğmesiyle balıkçının önüne atış uzaklığı (m).
const FORWARD_CAST := 6.0
## Kart, balık elde gösterildikten bu kadar sn sonra açılır.
const CARD_DELAY := 0.9
## Kart kapandıktan bu kadar sonra bekleyen bildirimler gelir (sn).
const TOAST_AFTER_CARD := 0.5
## Panel kapandıktan sonra sıradaki bildirimin beklediği süre (sn).
const TOAST_AFTER_PANEL := 0.3
## Dede'nin ipuçları bu kadar balık tutulana kadar görünür.
const HINT_CATCHES := 3
## Dede iskelenin +x kenarında, suya bakan uçtan bu kadar geride oturur; yüzü kameraya dönük
## olsun diye +x'ten +z'ye bu kadar döner (kamera +x +z tarafında).
const ELDER_ALONG := 2.4
const ELDER_TURN := deg_to_rad(25.0)
## Dede'nin ya da Nine'nin sözü ipucu çubuğunda bu kadar kalır (sn).
const LINE_TIME := 4.0
## Fazla iri balıktan sonra Dede'nin takım öğüdü (UI_DEDE_TOO_BIG_BUY, _EQUIP, _BOTH, _RANK): atışta
## silinmez, biraz daha uzun kalır.
const TOO_BIG_PREFIX := "UI_DEDE_TOO_BIG_"
const ADVICE_TIME := 6.0
## Buz: balıkçı bir yerin bu kadar yakınındaysa (offset_m'nin ötesi) yürümeden deler (m).
const DRILL_REACH := 0.35
## Buz: burgunun titreşim tıkırtısının aralığı (sn).
const DRILL_TICK := 0.22
## Buz: sonarın gelen balığı göstermeye başladığı uzaklık (m).
const SONAR_RANGE := 3.5
## Buz Gölü'ne ilk gelişte Dede'nin hediyesi (el burgusu ve buz kamışı) verildi.
const ICE_GIFT_FLAG := "ice_gift"
## Dede'nin dolu kovayı söyleyen sözleri: kova boşalınca (bırakma, satış) biter.
const BUCKET_LINES: Array[String] = ["UI_DEDE_BUCKET", "UI_DEDE_BUCKET_CAST"]
const STEP_SOUND_EVERY := 0.36
## İlk atıştan önce ilk av gölgesinin çevresinde halka aralığı (sn): "bu gölge!"
const FIRST_CUE_EVERY := 1.6
## Efsanevi bir gölge balıkçıya bu kadar yaklaşınca (m) Dede uyarır ve kısa ezgi çalar; Dede o
## gölgeye bu kadar sn bakar.
const LEGEND_NOTICE_M := 9.0
const LEGEND_LOOK_TIME := 3.0
## Çekilen yapay yemin arkasındaki iz halkalarının aralığı (sn); sürüklenen sineğinki.
const WAKE_EVERY := 0.2
const FLY_TRAIL_EVERY := 0.45
## Takım çantasından açılan dükkânda balıkçı Nine'ye bundan uzaksa kova satılmaz (tezgâha gelinir).
const SHOP_NEAR := 6.0
## Buz Gölü'nde Dede'nin oturduğu ters kovanın yüksekliği (m).
const ICE_SEAT := 0.42
## SAT ile (kova dolu) tezgâha geçince balıkçının durduğu yer: tezgâhın önünden bu kadar ileride (m).
const SELL_GAP := 1.3
## Olta sudayken kameranın odağı balıkçıyla takımın arasında, yolun bu kadarında.
const FOCUS_SHARE := 0.45
## Dipte takım uzağa düşer (14–18 m): kamera biraz yatar (FAR_PITCH) ve ikisi de görünsün diye en
## çok FAR_MAX_ZOOM kadar uzaklaşır. Balıkçının ayağı ekranın FAR_LOW çizgisinin üstünde (ipucu
## çubuğunun üstü), takım FAR_HIGH çizgisinin altında (üstteki para ve kova göstergeleri) kalır;
## ekran payı: -1 alt kenar, 1 üst kenar. Sığmazsa balıkçı ve sehpa görünür kalır, takım yukarı
## taşar.
const FAR_PITCH := deg_to_rad(45.0)
const FAR_MAX_ZOOM := 1.3
## Sinekte takım akıntıda balıkçının önünde, 6–12 m'de: aynı çerçeve, eğim şamandıranınki gibi
## (LINE_PITCH), kamera en çok FLY_MAX_ZOOM kadar uzaklaşır (sinek küçük; uzaktan seçilmez).
const FLY_MAX_ZOOM := 1.15
const FAR_LOW := -0.5
const FAR_HIGH := 0.8
## Tuzağa bu kadar yakından (m) dokunulunca toplanır; uzaktaysa balıkçı önce yürür. Tuzakların dolması
## (gerçek saatle) bu aralıkla (sn) yenilenir.
const TRAP_REACH := 5.0
const TRAP_SYNC_EVERY := 1.0
## Gölün Sırrı (5. adım): şişeye bu kadar yakından (m) dokunulunca alınır; uzaktaysa balıkçı kıyı yolundan
## yürür (başka sudaki şişeye geçilir: sandal derin ortanın ilk şamandırasına, sandaldan kıyıdakine iniş). Dede'nin
## şişeyi söylediği bayrak (mektubun numarasıyla) ve altın isteklerin ilk sözünün bayrağı.
const BOTTLE_REACH := Secret.REACH
const BOTTLE_FLAG := "told_bottle_%d"
const GOLDEN_TOLD_FLAG := "told_golden"
## Gece lambaların ışık havuzları (yarıçap m, güç): Nine'nin feneri balıkçının çevresinde (ilk gece
## hediye; bayrak LANTERN_FLAG), kamp ateşi, iskelenin başındaki fener direği, dükkân.
const LANTERN_FLAG := "lantern"
const LANTERN_TOLD := "told_lantern"
const LANTERN_POOL := Vector2(6.0, 0.85)
const CAMP_POOL := Vector2(4.0, 1.0)
const POST_POOL := Vector2(3.2, 0.8)
const SHOP_POOL := Vector2(3.5, 0.7)
## Fırtınada şimşekler arası (sn; en az 12: yanıp sönme yok, çocuklar için yumuşak) ve şimşekten sonra gök
## gürültüsüne kadar (sn; uzak fırtına: önce ışık, sonra ses).
const STORM_GAP := Vector2(12.0, 30.0)
const THUNDER_DELAY := Vector2(0.6, 1.8)
## Dede'yle çay: ekran bu kadar sn karanlık kalır (vakit geçer); Dede balıkçıya bu kadar yakınsa (m)
## kamera TEA_SHOT sn ona yaklaşır (TEA_ZOOM), sonra balıkçıya döner.
const TEA_HOLD := 0.6
const TEA_NEAR := 8.0
const TEA_SHOT := 2.0
const TEA_ZOOM := 0.62
## Bir karenin en uzun adımı (sn). Telefonda uygulama arka plandan dönünce ilk karenin delta'sı uzakta geçen
## bütün süredir (Godot uzun boşluğu kırpmaz): oyun saati, Bekçi'nin beklemesi ve sunum sıçramasın (saat oyuncu
## yokken akmaz).
const MAX_FRAME := 0.25
## Reklamlar (A2): kaçan balığın teklif kartı kaçıştan bu kadar sn sonra açılır (kaçış görülsün; kaçışın beklemesi
## 0,8 sn: kart açılınca oyun donar, olta boşa dönmeden kurtarılır). Reklamların durumuna bakma aralığı (sn).
const RESCUE_DELAY := 0.5
const ADS_EVERY := 0.25
## Dede'nin vakte ve havaya ilk sözünün bayrağı (vaktin ya da havanın kimliğiyle; kayıtta).
const TIME_FLAG := "told_time_%s"
const WEATHER_FLAG := "told_weather_%s"
## Göl sevgisinin Dede'nin konuştuğu seviyeleri (UI_DEDE_LOVE_<seviye>) ve sözün bayrağı. 6. seviyede ("Nine'ye
## uğra") Nine altın hamuru verir (Gölün Sırrı, Secret.DOUGH_LOVE).
const LOVE_LINES: Array[int] = [2, 6, 10]
const LOVE_FLAG := "told_love_%d"
## Dede her çöp eşyasının ilk gelişinde konuşur (bayrak; söz UI_DEDE_TRASH_<eşya>).
const TRASH_FLAG := "told_trash_%s"
## Göl sevgisinin bu seviyesinden sonra gündüzleri kelebekler uçar (göl güzelleşir: LakeScene.set_love).
const BUTTERFLY_LOVE := 3
## Dede'nin istekleri (Dalga 4, 4. adım): ilk isteklerin sözü bir kez (bayrak); çipin rozeti için Bugün
## panelinin son açılışındaki istek sayacı (request_serial: ondan sonra gelen istek yenidir).
const REQ_TOLD_FLAG := "told_requests"
const REQ_SEEN_FLAG := "requests_seen"
## İlk adımlar (Görevler): eski kayıtta önceden biten adımlar ilk açılışta sessizce görülmüş sayılır (bayrak); Görevler
## paneli en son kaç bitmiş adımla açıldı (rozet).
const STEPS_INIT_FLAG := "steps_init"
const STEPS_VIEWED_FLAG := "steps_viewed"
## Final (Gölün Bekçisi): Dede'nin "bu gece sis basacak" sözünün bayrağı; Bekçi'nin sudan çıktığı yerin halkaları.
const FINAL_TOLD_FLAG := "told_final"
## Nine'nin akvaryumu tanıttığı söz bir kez (tankta ilk balık varken dükkân açılınca).
const AQUARIUM_FLAG := "told_aquarium"
## Tekir (Dalga 5): evi iskelenin kara ucuna göre (sağında, çimende); balıkçının ekranda yanında (kameranın sağı ya da
## solu: kedi kendine yakın yanı seçer) ve biraz kameraya doğru yürür: arkasında kalsa balıkçının gövdesi örterdi
## (m); Dede'nin ilk sözleri (bir kez): tanışma (ilk dokunuş), ilk açlık, ilk besleme.
const CAT_HOME := Vector2(1.3, 0.9)
const CAT_SIDE := 0.8
const CAT_TOWARD := 0.3
const CAT_HELLO_FLAG := "told_cat"
const CAT_HUNGRY_FLAG := "told_cat_hungry"
const CAT_FED_FLAG := "told_cat_fed"
## Balıkçı seçildi (Dalga 5): yeni oyunda açılış filminden önce seçim ekranı; eski kayıtların göçü bayrağı koyar.
const CHOSE_FLAG := "chose_character"
## Dede dolabı söyledi (ilk yeni kıyafette; oyuncu dolabı kendisi açtıysa söylenmiş sayılır).
const OUTFIT_TOLD_FLAG := "told_outfit"
## Karttan açılan fotoğraf modunda kameranın başlangıç uzaklığı (balıkçı ve tutulan balık yakın).
const PHOTO_CARD_ZOOM := 0.5
const KEEPER_RINGS: Array[Vector2] = [Vector2(2.4, 1.6), Vector2(3.6, 2.0)]
const TURQUOISE := Color(0.62, 1.0, 0.95, 0.85)

var session: FishingSession
var lake: LakeShape
var scene: LakeScene
var angler: Angler
var elder: Elder
var nine: Nine
var cat: Cat
## Kedinin evinin bölgesi (iskele koyu: balıkçı orada değilse ya da sandaldaysa kedi evine döner) ve az önce aç mıydı
## (ilk açlıkta Dede söyler).
var _cat_zone: String = ""
var _cat_was_hungry: bool = false
var shop: ShopStall
var bobber: Bobber
var line: FishingLine
## Dipte balıkçının yanındaki sehpa (kamış ve zil).
var stand: RodStand
## Kerevit tuzaklarının işaretleri (suda turuncu şamandıra, dolma rozeti).
var traps: TrapMarkers
var shadows: ShadowLayer
var ripples: Ripples
var catch_fx: CatchFx
## Çekişmede sudan sıçrayan balık (alabalıklar).
var fish_jump: FishJump
## Bölgede avlanılmadığı için şamandıraya dönülen teknik (sinek dere ağzı dışında; _fit_technique;
## kayıtta da: uygulama yeniden açılınca avlanıldığı bölgeye dönen yine ele alır, _hold) ve oturumun
## bölgesinin bir kez belli olup olmadığı (ilk geçiş sessiz).
const HELD_FLAG := Economy.HELD_FLAG
var _held_technique: String = ""
var _zone_known: bool = false
var camera: FollowCamera
var input: InputRouter
var hud: Hud
var card: FishCard
var settings_panel: SettingsPanel
var shop_panel: ShopPanel
var book_panel: BookPanel
var map_panel: MapPanel
## Haritada bir bölgeye dokununca: o bölgenin balıkları ve oranları, GİT (testçi: "hangi bölgede hangi balık").
var zone_panel: ZonePanel
## Takım çantası (sol alttaki teknik düğmesi): teknik seçilir, tuzak bırakılır.
var technique_panel: TechniquePanel
var loadout_panel: LoadoutPanel
## Boş tuzağın paneli (bekle ya da kaldır).
var trap_panel: TrapPanel
## Atılan tuzak taşınan tuzak mı (düşünce "Tuzak buraya taşındı").
var _trap_moved := false
## Defter akvaryumun balık şeridinden açıldı: kapanınca akvaryum yeniden açılır.
var _book_from_aquarium := false
var aquarium_panel: AquariumPanel
var wardrobe_panel: WardrobePanel
## Fotoğraf modu (Dalga 5): Ayarlar'dan ya da balık kartından; açıkken oyun donar (_panel_open), arayüz gizli.
var photo: PhotoMode
## Fotoğraf karttan açıldı: kart gizli, balık balıkçının önünde; çıkınca kart geri gelir.
var _photo_from_card: bool = false
## Karttan fotoğrafta balıkçı kameraya döner; çıkınca bu yöne geri döner (sıfır: dönmedi).
var _photo_facing := Vector2.ZERO
## Yeni oyunda balıkçı seçiliyor: seçilince açılış filmi başlar.
var _choosing: bool = false
## "Bugün" paneli (saat çipine dokununca): vakit, bugünün ve yarının havası, Dede'yle çay, göl sevgisi.
var day_panel: DayPanel
var tasks_panel: TasksPanel
## Kova paneli (kovaya dokununca): tür başına göle bırak, hepsini bırak, sat.
var bucket_panel: BucketPanel
## "Nasıl oynanır?" rehberi: ayarlardan, takım çantasından ve dükkândan açılır, onların üstünde durur.
var guide_panel: GuidePanel
## Reklamlar (A2; Ersin'in kararı 4 Kasım 2026): teklif kartı (kaçan balık, Dede'nin isteği), "Reklamlar hakkında"
## (ilk kez ısınmadan sonra; Ayarlar'ın GİZLİLİK'inden bilgi olarak) ve lisanslar.
var ad_offer: AdOfferPanel
var ad_notice: AdNoticePanel
var license_panel: LicensePanel
var supporter_panel: SupporterPanel
## Bu oturumda "Reklamlar hakkında" kartı açıldı mı (bir kez).
var _ad_notice_shown: bool = false
var _stats_notice_shown: bool = false
## Teklif bekleyen Dede isteklerinin parası (ödendikçe toplanır; olta boşa dönünce teklif kartı) ve açık kartın
## teklifi (reklam izlenince bir kez daha verilir).
var _ad_request_coins: int = 0
var _ad_offer_coins: int = 0
## Kaçan balığın teklifine kalan süre (sn; -1 yok) ve reklamların durumuna bakma saati.
var _ad_rescue_wait: float = -1.0
var _ads_clock: float = 0.0
## Açılış filminin örtüsü (sözler, ATLA) ve çekimleri (kamera, dev gölge); film yokken _film boş.
var story_panel: StoryPanel
var _film: StoryFilm
## Haritadan hızlı geçişte ekran kararır (en üstte).
var fade: Fade
## Oyun saati (Dalga 4): vakit, gün ve hava; saat oyun akarken ilerler (botlarda donuk: frozen).
var world_clock: WorldClock
## Verilen gölge haritası boyu (GraphicsRules; başta projenin ayarı).
var _shadow_size: int = int(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size", 2048))
## Yağmur ya da ateşböcekleri (tek çizim) ve fırtınada sıradaki şimşeğe kalan süre (sn).
var ambient: AmbientParticles
var _storm_wait: float = STORM_GAP.x
## Şimşekten sonra gök gürültüsüne kalan süre (sn; bekleyen yoksa -1), fırtınanın oyun saati ve şimşeklerin
## anları (bot denetimi: en az STORM_GAP.x arayla; en çok 8).
var _thunder_wait: float = -1.0
var _storm_clock: float = 0.0
var storm_log: Array[float] = []
var thunder_count: int = 0
## Çaydan sonra kameranın Dede'ye yakın kaldığı süre (sn; Dede uzaktaysa 0).
var _tea_shot: float = 0.0
## true iken kamerayı main sürmez (yalnızca debug: bot yakın çekim yapar).
var bot_camera: bool = false

var _save_ref: SaveData
var _paused: bool = false
var _pending_cast := Dice.NO_POINT
var _quick_catch: float = -1.0
## Kartsız kısa yakalamada GÖLE BIRAK / KOVAYA seçimi var mı (balık kovaya girdi) ve balığın sudan çıktığı yer
## (bırakınca oraya atlar).
var _quick_choice: bool = false
var _quick_out := Vector2.ZERO
var _step_clock: float = 0.0
var _cue_clock: float = 0.0
## Açılacak kart (balık elde gösterilirken bekler) ve kalan süre.
var _card_info: Dictionary = {}
var _card_outcome: Dictionary = {}
## Kıyı yolu: dokunulan yere sudan geçmeden yürünür (ShorePath).
var path: ShorePath
## Oyunun gölü (spots.json "main") ve balıkçının bölgesi (değişince oranlar ve garanti yenilenir).
var spot_id: String = ""
var zone_id: String = ""
## Balıkçı sandalda mı (derin ortada, bir şamandıranın yanında) ve hangi şamandırada.
var in_boat: bool = false
## Oturumun bölge erişiminin ve çitlerin kurulduğu rütbe (rütbe dışarıdan değişirse yenilenir).
var _access_rank: int = 0
var _buoy: int = -1
var _card_wait: float = -1.0
## İpucu çubuğunda şu an gösterilen anahtar (değişince Dede konuşur).
var _hint_shown: String = ""
## Dede'nin ya da Nine'nin sözü (onlara dokununca, bir olayda), kalan süresi, biçimli sözün
## değerleri (ya da onları o anki dilde kuran işlev: takım adları dil değişince de doğru) ve konuşan.
var _line: String = ""
var _line_time: float = 0.0
var _line_args: Array = []
var _line_args_fn: Callable = Callable()
## Yem bu atışta bitti: olta dönünce Dede söyler.
var _bait_out: bool = false
var _line_speaker: String = "dede"
## Dede'nin saate bağlı sözleri (fener, vakte ve havaya ilk sözler) bekliyor: olta boşta, kart yokken ve
## başka söz bitince söylenir (çekişmede ipucunu, anlatılan hikâyeyi ezmesin; _world_line).
var _world_line_due: bool = false
## Göl sevgisinin görünüşü bir kez yenilenecek (çok balık birden bırakılınca bitkiler bir kez kurulsun).
var _love_scene_due: bool = false
## Bir istek bitti: Dede "aferin" der (yakalayışın sözlerinin sırasında ya da olta boşa dönünce).
var _request_done: bool = false
## Gölün görünüşünün önbelleği: saat (tam saniye) ve hava düğmesinin bayrakları değişmedikçe aynı
## (DayLook.at her kare yeniden hesaplanmasın; _current_look).
var _look_cache: Dictionary = {}
var _look_clock: int = -1
var _look_day: int = -1
var _look_kind: String = ""
## Dede'nin haber verdiği efsanevi gölgeler (kimlik → true) ve o gölgeye bakma süresi.
var _announced: Dictionary = {}
var _legend_id: int = -1
var _legend_look: float = 0.0
## Dede'nin son öğüdünün ve Nine'nin son uğurlama sözünün sırası.
var _tip_index: int = 0
var _nine_index: int = 0
## Sahnede gösterilen teknik (suya atılan takım, teknik düğmesinin ikonu) ve elindeki kamışın
## görünüşü (teknik, kamış ve makara: _sync_technique).
var _shown_technique: String = ""
var _shown_look: String = ""
var _wake_clock: float = 0.0
## Uzaktaki tuzağa dokunuldu: balıkçı yürür, varınca toplar (tuzağın kimliği; yoksa -1). Dokunma
## denetiminin bulduğu tuzak (hit_targets → _on_target) ve dolmanın yenilenme sayacı.
var _pending_trap: int = -1
var _trap_tap: int = -1
var _trap_clock: float = 0.0
## SAT ile tezgâha geçildi: kararma bitince dükkân Kova sekmesinde açılır.
var _pending_sell: bool = false
## Dükkânın bu açılışında satış yapıldı mı (kapanınca geçiş reklamı).
var _sold_here: bool = false
## Gölün Sırrı: suda şişe ve mektubun paneli; uzaktaki şişeye dokunuldu (balıkçı yürür ya da sandal gider, varınca
## alır), az önce okunan mektup (panel kapanınca Dede konuşur; 0 = yok), biten altın isteğin Dede sözü (parça,
## harita tamam).
var bottle: BottleMarker
var letter_panel: LetterPanel
var _pending_bottle: bool = false
var _letter_read: int = 0
var _golden_line: String = ""
## Gölün Bekçisi (final): karşılaşma (sisli gece, X, dip: KeeperPresenter), bitiş filminden sonraki jenerik,
## Bekçi'nin kartı kapanınca bitiş filmi oynayacak mı (ilk bırakılışta), oynayan film bitiş filmi mi,
## Ayarlar'dan yeniden mi izleniyor (o zaman kayıt ve saat değişmez) ve filmin şafağı oldu mu.
var keeper: KeeperPresenter
## Bölge canavarları (yapı 5): karşılaşma (BossPresenter).
var boss: BossPresenter
var credits_panel: CreditsPanel
var _ending_due: bool = false
var _ending: bool = false
var _ending_replay: bool = false
var _dawn_done: bool = false
## Buz Gölü'nde mi (donmuş dağ gölü; Destekçi Paketi, docs/gdd.md §10.10). Nine, dükkân, akvaryum, Tekir, sandal,
## tuzak, şişe ve Bekçi ana gölde kalır; Dede ters bir kovanın üstünde oturur; satış Dede'nin kızağıyla (dükkân
## buradan açılır, satış da yapılır). Göl değişince sahne baştan kurulur (_travel_lake).
var on_ice: bool = false
## Buz tekniği (Buz Gölü, B3): deliklerin görünüşü ve burgu (yalnızca buzda kurulur); yürüyüş bitince açılacak
## delik ve yemin indirileceği delik; süren delmenin kalan süresi (sn) ve yeri; burgunun titreşim saati.
var ice_marks: IceHoleMarkers
var ice_drill: IceDrill
var _drill_target := Dice.NO_POINT
var _drop_target := Dice.NO_POINT
var _drilling: float = 0.0
var _drill_hole := Dice.NO_POINT
var _drill_tick: float = 0.0


func _ready() -> void:
	# Kaldığı göl (kayıtta): Buz Gölü'ne girebiliyorsa orada, yoksa ana gölde açılır.
	spot_id = IceLake.spot_of(GameState.db, GameState.save, IceLake.enabled())
	on_ice = IceLake.is_frozen(GameState.db, spot_id)
	lake = GameState.db.lake(spot_id)
	scene = LakeScene.new()
	if not on_ice:
		scene.keep_clear.append_array(ShopStall.clear_zones(lake.dock))
	scene.zones = GameState.db.zones_of(spot_id)
	add_child(scene)
	scene.setup(lake)
	shadows = ShadowLayer.new()
	shadows.db = GameState.db
	add_child(shadows)
	ripples = Ripples.new()
	add_child(ripples)
	shadows.ripples = ripples
	# Gölgeler ve halkalar kıyıda söner: kumun üstüne çizilmez (su gibi göl veri dokusundan).
	shadows.set_lake(lake, scene.data_texture)
	ripples.set_lake(lake, scene.data_texture)
	catch_fx = CatchFx.new()
	add_child(catch_fx)
	fish_jump = FishJump.new()
	add_child(fish_jump)
	fish_jump.left.connect(func(at: Vector2) -> void:
		ripples.spawn(at, 0.8, 0.6, Color(1, 1, 1, 0.85), 0.16)
		Sounds.play("splash", 2.0, 1.15)
		Sounds.haptic(30))
	fish_jump.landed.connect(func(at: Vector2) -> void:
		ripples.spawn(at, 1.1, 0.7, Color(1, 1, 1, 0.9), 0.18)
		Sounds.play("splash")
		Sounds.haptic(20))
	angler = Angler.new()
	angler.character = GameState.save.character
	angler.lake = lake
	angler.height_at = scene.stand_height
	add_child(angler)
	elder = Elder.new()
	add_child(elder)
	shop = ShopStall.new()
	add_child(shop)
	nine = Nine.new()
	add_child(nine)
	cat = Cat.new()
	cat.height_at = scene.stand_height
	add_child(cat)
	_seat_elder()
	_place_shop()
	cat.path = path
	if on_ice:
		shop.visible = false
		nine.visible = false
		cat.visible = false
	else:
		_cat_zone = str(Zones.at(GameState.db, spot_id, _cat_home()).get("id", ""))
	bobber = Bobber.new()
	add_child(bobber)
	if on_ice:
		ice_marks = IceHoleMarkers.new()
		add_child(ice_marks)
		ice_drill = IceDrill.new()
		add_child(ice_drill)
		ripples.holes = [] as Array[Vector2]
	stand = RodStand.new()
	add_child(stand)
	traps = TrapMarkers.new()
	add_child(traps)
	traps.landed.connect(_on_trap_landed)
	bottle = BottleMarker.new()
	bottle.ripples = ripples
	add_child(bottle)
	camera = FollowCamera.new()
	add_child(camera)
	ambient = AmbientParticles.new()
	add_child(ambient)
	elder.camera = camera
	nine.camera = camera
	cat.camera = camera
	line = FishingLine.new()
	line.camera = camera
	line.visible = false
	line.from_point = func() -> Vector3: return stand.tip_point() if angler.rod_on_stand else angler.rod_tip()
	line.to_point = func() -> Vector3: return bobber.line_point()
	add_child(line)
	_build_ui()
	_build_input()
	world_clock = WorldClock.new()
	add_child(world_clock)
	world_clock.setup(GameState.db, GameState.save)
	world_clock.conditions_changed.connect(_on_conditions_changed)
	world_clock.phase_changed.connect(_on_phase_changed)
	world_clock.clock_moved.connect(_sync_world_chip)
	# Yeni oyun günü: Dede'nin boş istek yuvaları dolar.
	world_clock.day_changed.connect(func(_day: int) -> void: _refill_requests())
	keeper = KeeperPresenter.new()
	add_child(keeper)
	keeper.setup(GameState.db, spot_id, ripples, camera, hud)
	keeper.speak.connect(func(key: String) -> void: _say(key))
	keeper.presence_changed.connect(func(_present: bool) -> void: _sync_music())
	boss = BossPresenter.new()
	add_child(boss)
	boss.setup(GameState.db, spot_id, ripples, camera, hud)
	boss.speak.connect(func(key: String, args: Array) -> void: _say(key, "dede", args))
	_start_session()
	_refresh_status()
	# Eski kayıt: rütbesi çoktan gelmiş teknik de bir kez haber verilir; gece açılan kayıtta fener, yağmurlu
	# günde Dede'nin yağmur sözü.
	_announce_techniques()
	_check_lantern()
	_world_line_due = true
	GameState.changed.connect(_on_state_changed)
	# Paket verilince ya da (geliştirme düğmesiyle) silinince süsler ve giyilen kıyafet (paketin kıyafeti varsayılana döner).
	Purchases.changed.connect(_sync_outfit)
	GameState.focus_lost.connect(_on_focus_lost)
	GameState.focus_gained.connect(_on_focus_gained)
	get_viewport().size_changed.connect(_apply_graphics)
	_apply_graphics()
	ItemArt.register_fish_colors(GameState.db.fish_colors())
	FishPortrait.render_all(self, GameState.db)
	_load_faces()
	# Gölgelendirici ısındırma: açılış perdesinin arkasında, oyunda sonradan görünen malzemeler birkaç kare çizilir
	# (ilk balıkta, ilk gecede, dolapta takılma olmasın; docs/performans-notlari.md §2.1). Ekransızda çizim yok.
	# Göl değişti (sahne yeniden kuruldu): gölgelendiriciler zaten ısındı; ekran karanlıktan açılır.
	var arriving := GameState.arriving
	GameState.arriving = false
	if arriving:
		fade.cover()
	elif DisplayServer.get_name() != "headless":
		var warmup := ShaderWarmup.new()
		add_child(warmup)
		warmup.run(self)
	# Bot göl değişirken kökte bekler (AutoplayBot), yeni sahneye kendisi bağlanır: ikinci bir bot kurulmaz.
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--autoplay") \
			and get_tree().root.get_node_or_null("AutoplayBot") == null:
		var bot: Node = load("res://scripts/dev/autoplay.gd").new()
		bot.set("main", self)
		add_child(bot)


## Kayda göre yeni bir oturum (yeni gölgeler); ilk balık tutulmadıysa ilk av senaryolu.
func _start_session() -> void:
	_stop_intro()
	keeper.reset()
	boss.reset()
	_ending_due = false
	var save := GameState.save
	_save_ref = save
	var start: Dictionary = Zones.at(GameState.db, spot_id, GameState.db.spot(spot_id)["start"])
	var gear := _gear()
	world_clock.reset(save)
	var cond := world_clock.conditions()
	_sync_world_chip()
	_sync_music()
	_request_done = false
	# Gölün görünüşü hemen kaydın vaktinde ve havasında (sahne sabah ışığıyla kurulur; gece açılan oyun
	# sabahtan kaymasın).
	_look_clock = -1
	scene.set_look(_current_look(), true)
	# Göl, kaydın göl sevgisiyle güzelleşmiş (çiçekler, nilüferler, berrak su; kayıt değişince de).
	_sync_love_scene()
	_tea_shot = 0.0
	session = FishingSession.new(GameState.db, spot_id, gear, Dice.derive(save.seed, save.session),
			save.catches == 0, CatchOdds.pity_floor(GameState.db, save, start, gear.technique, cond),
			Zones.open_ids(GameState.db, save, spot_id), cond)
	zone_id = ""
	_zone_known = false
	_held_technique = str(save.flags.get(HELD_FLAG, ""))
	in_boat = false
	_buoy = -1
	_access_rank = Rank.rank(GameState.db, save)
	if path != null:
		_update_gates()
	scene.dock_boat()
	hud.set_boat(false)
	_follow_zone()
	angler.set_body(save.character)
	_sync_outfit()
	angler.place(session.angler)
	angler.face(Vector2(0, -1))
	_place_cat()
	bobber.hide_bobber()
	line.visible = false
	angler.rod_on_stand = false
	stand.show_stand(false)
	_sync_technique()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	traps.clear()
	_refresh_traps()
	# Dede'nin istekleri: açıksa ve bugün dolmadıysa boş yuvalar dolar (eski kayıt; kayıt değişince de). Oturum
	# kurulduktan sonra: ödenmemiş istek ödenirse (sevgi, rütbe) koşul ve erişim yeni oturuma geçer.
	_init_steps()
	_refill_requests()
	_letter_read = 0
	_golden_line = ""
	bottle.hide_bottle()
	_sync_bottle()
	fish_jump.clear()
	_quick_catch = -1.0
	_quick_choice = false
	_announced.clear()
	_legend_look = 0.0
	camera.pitch = FollowCamera.PITCH
	camera.zoom = 1.0
	camera.snap(_focus())
	# Kayıt değişti (bot, sıfırlama): eski kaydın seçim ekranı açık kalmasın (yeni kayıt isterse yeniden açılır).
	if _choosing and wardrobe_panel.is_first() and wardrobe_panel.visible:
		wardrobe_panel.close_panel()
	_choosing = false
	if Story.wants_intro(save):
		if save.flags.has(CHOSE_FLAG):
			_play_intro()
		else:
			# Yeni oyun: önce balıkçı seçilir (dolabın seçim ekranı), film seçilenle oynar.
			_choosing = true
			wardrobe_panel.open_first()
	elif save.keeper > 0 and not save.flags.has(Story.ENDING_FLAG) and not on_ice:
		# Bekçi göle döndü ama bitiş filmi görülmedi (kart açıkken uygulama kapandı): film şimdi.
		_play_ending()
	# Buz Gölü'ne ilk geliş: Dede'nin hediyesi el burgusu ve buz kamışı (kamış bedava; bir kez). Nasıl oynanacağını
	# Dede buz tekniğine ilk geçişte söyler (_sync_technique: UI_DEDE_TECH_FIRST_ice).
	if on_ice and not save.flags.has(ICE_GIFT_FLAG):
		save.flags[ICE_GIFT_FLAG] = true
		GameState.save_game()
		hud.toast_later(tr("UI_ICE_GIFT"), UiKit.ACCENT, "buy", "gift", "ice_gift")
	if on_ice:
		ice_marks.sync([] as Array[Vector2])
		ripples.holes = [] as Array[Vector2]
		_drilling = 0.0
		_drill_target = Dice.NO_POINT
		_drop_target = Dice.NO_POINT
		ice_drill.stop()


## Açılış filmi (docs/gdd.md §10.5; yeni oyunda bir kez): göl arkada yaşar, kamerayı film sürer.
## Arayüz, ipucu, ilk gölgenin halkası, yürüme ve yürüme halkası kapalı.
func _play_intro() -> void:
	_film = StoryFilm.new()
	_film.setup(camera, angler, elder, nine, shadows, ripples, GameState.db, spot_id)
	_film.begin()
	angler.stop()
	input.release_all()
	hud.visible = false
	story_panel.play()


## Film bitti (ya da ATLA): açılışta bayrak kayda, kamera oyunun açısına kayar, "Gölgeyi gördün mü?" ipucu
## başlar (Dede söyler); bitiş filminde jenerik başlar (kamera filmin son çekiminde kalır). Bitiş filmi atlandıysa
## anları da olur: balıkçı iskelede, saat sabah, göl çiçekli (kamera son çekime kayar).
func _end_intro(skipped: bool) -> void:
	if _ending:
		if skipped:
			_film.skip_ending()
		_dawn()
		_ending_seen()
		credits_panel.play()
		_sync_music()
		return
	_stop_intro()
	Story.mark_seen(GameState.save)
	GameState.save_game()


## Bitiş filmi (Story.ENDING; Gölün Bekçisi göle bırakılınca bir kez, kart açıkken uygulama kapandıysa açılışta,
## Ayarlar'da BİTİŞ ile yeniden): göl arkada yaşar, kamerayı ve ışığı film sürer, arayüz gizli. Balıkçı sandalla
## X'ten başlar (Bekçi sandalın çevresinde döner); şafakta iskeleye döner, ilk seferde oyunun saati sonraki sabaha
## geçer (moment "dawn": _dawn); göl sevgisinin en üst görünüşüne geçer ("bloom"; ilk seferde bayrak kayda, kalıcı:
## _ending_seen). Sonra jenerik. replay: kayıt ve saat değişmez.
func _play_ending(replay: bool = false) -> void:
	_ending = true
	_ending_replay = replay
	_dawn_done = false
	_moor_at_x()
	_film = StoryFilm.new()
	_film.setup(camera, angler, elder, nine, shadows, ripples, GameState.db, spot_id)
	_film.moment.connect(_on_film_moment)
	_film.begin(true)
	angler.stop()
	input.release_all()
	hud.visible = false
	story_panel.play(Story.ENDING, false)
	_sync_music()


## Bitiş filminin anı: şafakta kararmada balıkçı iskeleye geçer (ilk seferde gece bitmediyse saat sonraki
## sabaha); göl çiçek açar (sevginin en üst görünüşü, ışıltılı halkalar).
func _on_film_moment(kind: String) -> void:
	match kind:
		"dawn":
			if not fade.play(_dawn):
				_dawn()
		"bloom":
			_ending_seen()
			var start: Vector2 = GameState.db.spot(spot_id)["start"]
			for k in 6:
				ripples.spawn(start + Vector2(randf_range(-6.0, 6.0), randf_range(-9.0, -3.0)), randf_range(0.8, 1.6),
						1.4, Color(1.0, 0.95, 0.7, 0.8), 0.1)


## Bitiş filminin şafağı (bir kez; film atlanınca jenerikten önce): balıkçı iskelenin başına (sandaldan iner);
## ilk seferde gece bitmediyse oyunun saati sonraki sabaha.
func _dawn() -> void:
	if _dawn_done:
		return
	_dawn_done = true
	_to_dock_start()
	if not _ending_replay and DayClock.phase(GameState.db.rules, GameState.save.clock_s) == "night":
		world_clock.skip(GameState.save)
	GameState.save_game()


## İlk bitiş filmi görüldü (göl çiçek açtı ya da film atlandı): bayrak kayda, göl sevgisinin en üst görünüşü
## bundan sonra kalıcı (_sync_love_scene).
func _ending_seen() -> void:
	if _ending_replay or GameState.save.flags.has(Story.ENDING_FLAG):
		return
	GameState.save.flags[Story.ENDING_FLAG] = true
	GameState.save_game()
	_sync_love_scene()


## Jenerik bitti (ya da ATLA): film biter, arayüz ve oyunun kamerası geri; Dede'nin bekleyen sözleri sırayla.
func _on_credits_finished(_skipped: bool) -> void:
	_stop_intro()
	GameState.save_game()
	_world_line_due = true


## Ayarlar'da BİTİŞ (Bekçi bir kez bırakıldıysa; olta boşken): ekran kararır, balıkçı sandalla X'e geçer (Bekçi
## sandalın çevresinde döner), şafakta iskeleye; bitiş filmi ve jenerik baştan. Kayıt ve saat değişmez.
func _replay_ending() -> void:
	if GameState.save.keeper <= 0 or session.state != FishingSession.State.IDLE or _card_up() or _film != null \
			or fade.busy():
		return
	_stop_for_travel()
	fade.play(func() -> void:
		# Oyun sonrasında sisli gecede X'te dolaşan Bekçi filmin dev gölgesinin yanında kalmasın (derinlere döner).
		session.dismiss_summoned()
		_play_ending(true))


## Balıkçı iskelenin başına (sandaldaysa iner; kararmanın içinde): oturumun başı gibi sessiz (bölgenin adı ve
## teknik bildirimi filmin altında kalırdı).
func _to_dock_start() -> void:
	var db := GameState.db
	var start: Vector2 = db.spot(spot_id)["start"]
	_leave_boat()
	angler.place(start)
	angler.face_now(Vector2(0.0, -1.0))
	zone_id = ""
	_zone_known = false
	var zone: Dictionary = Zones.at(db, spot_id, start)
	session.set_pity_floor(_pity(str(zone.get("id", ""))))
	session.relocate(start)
	_follow_zone()


## Ayarlar'da HİKÂYE: ekran kararır, balıkçı iskelenin başına geçer (sandaldaysa iner), film baştan.
## Kayıt değişmez: film zaten görülmüş, bitince iskeledesin.
func _replay_story() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or _film != null or fade.busy():
		return
	_stop_for_travel()
	fade.play(func() -> void:
		_to_dock_start()
		_snap_camera()
		_play_intro())


## Hikâyenin devamı (Story.CHAPTERS): rütbesi gelmiş ilk bölümü Dede anlatır, bir kez (bayrak kayda).
## Anlattıysa true.
func _tell_story() -> bool:
	var save := GameState.save
	var chapter := Story.next_chapter(Rank.rank(GameState.db, save), save)
	if chapter == 0:
		return false
	_say(Story.tell(chapter, save))
	_line_time = ADVICE_TIME
	GameState.save_game()
	return true


## Film durur (bitti ya da kayıt değişti): dev gölge silinir, olta elde, arayüz geri; jenerik de durur.
func _stop_intro() -> void:
	if credits_panel != null:
		credits_panel.stop()
	if _film == null:
		return
	_film.end()
	_film = null
	_ending = false
	story_panel.stop()
	hud.visible = true
	_sync_music()


func _on_state_changed() -> void:
	_apply_graphics()
	hud.refresh()
	shop.refresh()
	# Kayıt dışarıdan değiştiyse (ayarlar, bot) para, kova ve rütbe de güncel olsun.
	_refresh_status()
	# Kaydın gölü artık bu değil (kayıt sıfırlandı, paket silindi, rütbe düştü): sahne o gölle baştan kurulur.
	if IceLake.spot_of(GameState.db, GameState.save, IceLake.enabled()) != spot_id:
		if not GameState.arriving:
			_reload_lake()
		return
	if GameState.save != _save_ref:
		# Kayıt değişti (sıfırlama): göl baştan. Eski kaydın Bekçi kartı yeni kayıtta bitiş filmi açmasın.
		_ending_due = false
		if card.visible:
			card.close_card()
		_card_wait = -1.0
		catch_fx.clear()
		_start_session()
		return
	hud.perf = bool(GameState.setting("perf", false))
	_refresh_traps()
	_sync_bottle()
	# Rütbe dışarıdan değiştiyse (geliştirme sürümünde "Hepsini aç", bot): erişim ve çitler.
	var rank := Rank.rank(GameState.db, GameState.save)
	if rank != _access_rank:
		_access_rank = rank
		session.set_access(Zones.open_ids(GameState.db, GameState.save, spot_id, in_boat))
		_update_gates()
		_announce_techniques()
		_refill_requests()


## Grafik kalitesi (GraphicsRules; Ayarlar: Düşük / Orta / Yüksek): 3D'nin çözünürlüğü, güneşin gölgesi ve
## haritası, kenar yumuşatma, parlama; telefonda 90/120 Hz ekranda kare sınırı 60. Ayar ve pencere boyu değişince.
## Her ayar yalnızca değeri değişince verilir (kayıt her değiştiğinde çağrılır; Light3D'nin gölgesini aynı değerle
## vermek bile ışığın bağlı olduğu her şeyi yeniden eşletir, kenar yumuşatma 3D tamponlarını yeniden kurdurur).
func _apply_graphics() -> void:
	var level := GameState.graphics_level()
	var view := get_viewport()
	var render_scale := GraphicsRules.render_scale(DisplayServer.window_get_size(), level)
	if not is_equal_approx(render_scale, view.scaling_3d_scale):
		view.scaling_3d_scale = render_scale
	var msaa := GraphicsRules.msaa(level)
	if msaa != view.msaa_3d:
		view.msaa_3d = msaa as Viewport.MSAA
	var shadow := GraphicsRules.shadow_size(level)
	if shadow != _shadow_size:
		_shadow_size = shadow
		RenderingServer.directional_shadow_atlas_set_size(shadow,
				bool(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/16_bits", true)))
	var shadows := GraphicsRules.shadows(level)
	if scene.sun.shadow_enabled != shadows:
		scene.sun.shadow_enabled = shadows
	var glow := GraphicsRules.glow(level)
	if scene.environment.glow_enabled != glow:
		scene.environment.glow_enabled = glow
	var max_fps := GraphicsRules.max_fps(OS.get_name(), DisplayServer.screen_get_refresh_rate())
	if Engine.max_fps != max_fps:
		Engine.max_fps = max_fps


## Uygulama öne geldi: oyun sürer, tuzakların dolması (oyun kapalıyken de) yenilenir.
func _on_focus_gained() -> void:
	_paused = false
	story_panel.held = false
	credits_panel.held = false
	_refresh_traps()


func _on_focus_lost() -> void:
	# Arama, Denetim Merkezi, arka plan: çekişme donar, parmak bırakılmış sayılır; film de durur.
	_paused = true
	story_panel.held = true
	credits_panel.held = true
	input.release_all()
	session.release()
	_stop_loops()
	_cancel_drill()


## Makara, gerilim ve zil döngüleri susar (kaçtı, tutuldu, odak kaybı, ayarlar).
func _stop_loops() -> void:
	Sounds.set_loop("reel", false)
	Sounds.set_loop("strain", false)
	Sounds.set_loop("bell_run", false)
	Sounds.set_loop("drill", false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()


## Android'in Geri tuşu (ya da kenardan kaydırma): en öndeki kapatılabilir şeyi kapatır: kapatma düğmesi görünen ve
## çalışan panel (seçim ekranı ve reklam açıkken teklif kartı kapanmaz), balık kartı (dokunuşla kapanır olduysa),
## fotoğraf modu. Hiçbiri yoksa bir şey olmaz. Oyun kapanmaz (project.godot quit_on_go_back = false): Godot'nun
## varsayılanı oyunu hemen kapatıyordu, son kayıttan sonrası kaybolurdu (Kazı, docs/performans-notlari.md §6).
func go_back() -> void:
	var top: Control = null
	for node in get_tree().get_nodes_in_group("modal"):
		var item := node as Control
		if item == null or not item.is_visible_in_tree():
			continue
		var dialog := item as Dialog
		# Kapatma düğmesinin görünürlüğü panelin isteği (seçim ekranı gizler); görseli yokken yerine kodla "X" çizilir,
		# düğme ağaca girmez: bu yüzden ağaçta mı diye değil, görünür mü diye bakılır.
		if dialog != null and (dialog.close_button == null or not dialog.close_button.visible
				or dialog.close_button.disabled):
			continue
		if item == card and not card.can_close():
			continue
		if dialog == null and item != card and item != photo:
			continue
		if top == null or item.is_greater_than(top):
			top = item
	if top == null:
		return
	if top == photo:
		photo.close_photo()
	elif top == card:
		card.close_card()
	else:
		(top as Dialog).close_panel()


func _process(delta: float) -> void:
	delta = minf(delta, MAX_FRAME)
	# Odak kaybında ve bir panel (ayarlar, dükkân, defter...) açıkken oyun donar (çekişmedeki
	# balık kaçmasın). Balık kartı panel değildir: kart açıkken balık gösterimi sürer. Sıradaki
	# bildirimler (rütbe, açılan yer) de bekler: karartmanın altında kalmasın, panel kapanınca çıkar.
	if _paused or _panel_open():
		Ads.playing = false
		hud.hold_toasts(TOAST_AFTER_PANEL)
		return
	# Reklamların oyun süresi (geçiş reklamının 20 dakikası, bekleme süreleri) yalnızca oyun ekranda akarken.
	Ads.playing = _film == null and not fade.busy()
	if session.state == FishingSession.State.IDLE:
		session.angler = angler.pos2()
	if _pending_sell and not fade.busy():
		_pending_sell = false
		_on_shop()
	_check_pending_cast()
	_check_pending_trap()
	_check_pending_bottle()
	if on_ice:
		_tend_drill(delta)
		_check_pending_ice()
	# Oyun saati: filmde ve kararmada da durur (panel ve odak kaybı yukarıda). Gölün Bekçisi de (sisli gece, X).
	if _film == null and not fade.busy():
		world_clock.tick(delta, GameState.save)
		if not on_ice:
			keeper.update(delta, session, GameState.save, world_clock.conditions(), in_boat and _buoy == Secret.KEEPER_BUOY)
		boss.update(delta, session, GameState.save, keeper.due())
	_sync_look(delta)
	_trap_clock += delta
	if _trap_clock >= TRAP_SYNC_EVERY:
		_trap_clock = 0.0
		_refresh_traps()
		_check_outfits()
		_check_steps()
	session.advance(delta)
	for e in session.poll_events():
		_on_event(e)
	if _card_wait >= 0.0:
		_card_wait -= delta
		if _card_wait < 0.0:
			card.show_catch(GameState.db, _card_info, _card_outcome)
	if _card_up():
		# Kart açıkken (ya da açılacakken) rütbe ve kova bildirimleri bekler: kartın arkasında kalmasın.
		hud.hold_toasts(TOAST_AFTER_CARD)
	if _quick_catch >= 0.0:
		_quick_catch += delta
		if _quick_catch >= (QUICK_CHOICE_TIME if _quick_choice else QUICK_CATCH_TIME):
			_quick_catch = -1.0
			_quick_choice = false
			session.acknowledge()
	_tend_ads(delta)
	_present(delta)


# --- Girdi -------------------------------------------------------------------------

func _build_input() -> void:
	input = InputRouter.new()
	input.lake = lake
	input.action_button = hud.action_button
	input.joystick = hud.joystick
	input.ground_point = ground_point
	input.line_out = func() -> bool: return session.line_out()
	input.hit_targets = [
		# Tekir küçük ve dar dokunma alanlı: Dede'den önce (Dede'nin yanında oturabilir).
		["cat", func(screen: Vector2) -> bool: return not in_boat and not on_ice and cat.hit(camera, screen)],
		# Şişe ve tuzak küçük: balıkçıdan önce (bırakılan tuzak balıkçının hemen önüne düşer, ekranda başının
		# üstünde görünür; yoksa ona dokunmak dolabı açardı).
		["bottle", func(screen: Vector2) -> bool: return not on_ice and bottle.hit(camera, screen)],
		["trap", func(screen: Vector2) -> bool:
			_trap_tap = -1 if in_boat or on_ice else traps.hit(camera, screen)
			return _trap_tap >= 0],
		# Balıkçının kendisi: dolap (sandalda değil: orada her dokunuş atış).
		["angler", func(screen: Vector2) -> bool: return not in_boat and angler.hit(camera, screen)],
		["dede", func(screen: Vector2) -> bool: return elder.hit(camera, screen)],
		# Tezgâhtaki akvaryum dükkândan önce (dükkânın zarfı tankı da kapsar).
		["aquarium", func(screen: Vector2) -> bool: return not on_ice and shop.tank_hit(camera, screen)],
		["shop", func(screen: Vector2) -> bool:
			return not on_ice and (nine.hit(camera, screen) or shop.hit(camera, screen))],
		["boat", func(screen: Vector2) -> bool: return not in_boat and not on_ice and scene.boat_hit(camera, screen)],
	]
	input.targets_active = func() -> bool: return session.state == FishingSession.State.IDLE and not _card_up() \
			and _drilling <= 0.0
	add_child(input)
	input.target_tapped.connect(_on_target)
	input.walk_requested.connect(_on_walk_requested)
	input.cast_requested.connect(_on_cast_requested)
	input.action_pressed.connect(_on_action_down)
	input.action_released.connect(_on_action_up)
	input.walk_step.connect(func(dir: Vector2) -> void:
		if in_boat:
			return
		_pending_cast = Dice.NO_POINT
		_forget_pickups()
		angler.step_dir(dir, get_process_delta_time()))


## Ekran noktasının göldeki karşılığı: önce iskele güvertesi, sonra su / zemin düzlemi.
func ground_point(screen: Vector2) -> Vector2:
	var origin := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	if absf(dir.y) < 0.0001:
		return Dice.NO_POINT
	var deck := (LakeScene.DOCK_HEIGHT + 0.04 - origin.y) / dir.y
	if deck > 0.0:
		var on_deck := origin + dir * deck
		var q := Vector2(on_deck.x, on_deck.z)
		if lake.on_dock(q):
			return q
	var t := -origin.y / dir.y
	if t <= 0.0:
		return Dice.NO_POINT
	var p := origin + dir * t
	return Vector2(p.x, p.z)


func _on_walk_requested(target: Vector2) -> void:
	if session.state != FishingSession.State.IDLE or in_boat or _card_up():
		return
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	_walk_route(target)


## Suya dokunuş: menzildeyse hemen atar; değilse önce yaklaşır (kıyıda durursa oradan atar).
## Olta dönerken (kaçtı, geri sarma, kartsız kısa yakalama) gelen dokunuş kaybolmaz: dönünce
## atılır. Kartlı yakalamada saklanmaz: kartı kapatan dokunuş olta da atmasın.
func _on_cast_requested(target: Vector2) -> void:
	var returning := session.state in [FishingSession.State.LOST, FishingSession.State.RETRIEVING] \
			or _quick_catch_up()
	if returning:
		_pending_cast = target
		# Seçim sürerken suya dokunmak "kovaya, yeniden at" demek: beklemeden.
		if _quick_catch_up() and _quick_choice:
			_end_quick_catch()
		return
	# Tuzaktan ilk kerevitin kartı açılmak üzere (oturum boşta): dokunuş atış değil.
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	# Kova dolu: atılmaz, balıkçı suya yürümeye de başlamaz (eylem düğmesi SAT).
	if _bucket_full():
		_refuse_cast()
		return
	# Buz Gölü: delerken buza dokunuş yok sayılır (yeniden başlamasın; burgu bitince yem iner).
	if on_ice and _drilling > 0.0:
		return
	_forget_pickups()
	# Buz Gölü: buza dokunuş delik açar ya da yemi deliğe indirir (_ice_tap).
	if on_ice:
		_ice_tap(target)
		return
	# Sandalda yürünmez: dokunulan yöne atılır (şamandıra menzilin içine düşer).
	if in_boat or angler.pos2().distance_to(target) <= session.range_m() - 0.3:
		angler.stop()
		_try_cast(target)
		return
	_pending_cast = target
	# Düz yürüyünce (kıyıda ya da kapalı çitte durur) menzile giriyorsa düz yürür; girmiyorsa (koyun
	# öbür yakası) kıyı yolundan hedefe en yakın kıyıya gider. Menzile girince atar.
	if _straight_reach(target) <= session.range_m() - 0.5:
		angler.walk_to(target)
	else:
		_walk_route(target)


## Kıyı yolundan yürür (yol bulunamazsa eski göllerde düz: ızgaranın dışında da yürünür;
## sınırlı dünyada yürünmez). Hedef kilitli bir bölgedeyse balıkçı çitin önünde durur, Dede ne
## zaman gidileceğini söyler; bekleyen atış iptal olur (kilitli suya atılmaz).
func _walk_route(target: Vector2) -> void:
	var points := path.route(angler.pos2(), target)
	if points.is_empty():
		if lake.world_band == INF:
			angler.walk_to(target)
		return
	angler.walk_path(points)
	var goal := path.nearest_open(target)
	if Dice.is_point(goal) and points[points.size() - 1].distance_to(goal) > 1.0:
		var reason := Zones.lock_reason(GameState.db, GameState.save, Zones.at(GameState.db, spot_id, target))
		if not reason.is_empty():
			_pending_cast = Dice.NO_POINT
			var key := str(reason["key"])
			_say("UI_DEDE_GATE")
			hud.toast(tr(key) % int(reason["rank"]) if key == "UI_ZONE_LOCKED_RANK" else tr(key), UiKit.ACCENT, "lock")


## Kilitli bölgelerin çitleri kıyı yolunu keser; bölge açılınca (rütbe) çit açılır. Yolun ızgarası
## yalnızca bir çit değiştiyse ve bir kez kurulur.
func _update_gates() -> void:
	var db := GameState.db
	var changed := false
	for z in db.zones_of(spot_id):
		var gates: Array = z["gates"]
		var closed := not Zones.unlocked(db, GameState.save, z)
		scene.set_gate_open(str(z["id"]), not closed)
		for i in gates.size():
			var g: PackedVector2Array = gates[i]
			changed = path.set_gate("%s_%d" % [z["id"], i], g[0], g[1], closed, false) or changed
	if changed:
		path.refresh()


## Hedefe düz yürüyünce (kıyıda, dünyanın sınırında ya da kapalı çitte durur) hedefe kalan uzaklık.
func _straight_reach(target: Vector2) -> float:
	var from := angler.pos2()
	var dir := (target - from).normalized()
	var stop := from
	var length := from.distance_to(target)
	var d := 0.2
	while d <= length:
		var p := from + dir * d
		if not lake.is_walkable(p) or path.crosses_closed_gate(from, p + dir * Angler.GATE_CLEAR):
			break
		stop = p
		d += 0.2
	return stop.distance_to(target)


func _check_pending_cast() -> void:
	if not Dice.is_point(_pending_cast) or session.state != FishingSession.State.IDLE:
		return
	var close := angler.pos2().distance_to(_pending_cast) <= session.range_m() - 0.5
	if close or not angler.is_walking():
		var target := _pending_cast
		_pending_cast = Dice.NO_POINT
		angler.stop()
		if on_ice:
			# Buzda dokunulan yer delik açar ya da yemi oradaki deliğe indirir (en yakın deliğe değil).
			_ice_tap(target)
		else:
			_try_cast(target)


func _try_cast(target: Vector2) -> void:
	# Hangi yoldan gelirse gelsin (dokunuş, AT, bekleyen atış) önceki hedef (bekleyen tuzak da)
	# unutulur, yürüme biter.
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	angler.stop()
	# Kova doluyken hiçbir yoldan atılmaz (kural tek yerde): önce satılır.
	if _bucket_full():
		_refuse_cast()
		return
	# Buz Gölü: yem yalnızca balıkçının yanındaki deliğe iner; yanında delik yoksa önce önüne bir delik açılır
	# (delik açılınca yem kendiliğinden iner).
	if on_ice:
		var holes := _ice_holes()
		if holes == null or _drilling > 0.0:
			return
		session.angler = angler.pos2()
		var hole := session.technique.landing_point(session, target)
		if not Dice.is_point(hole):
			var spot := holes.spot_ahead(lake, angler.pos2(), angler.facing)
			if Dice.is_point(spot):
				_start_drill(spot)
			else:
				_refuse_ice()
			return
		target = hole
	# Balıkçının yeri ve avlandığı bölge hemen (yürüyüş bu karede bittiyse): teknik bölgeye uyar
	# (sinek dere ağzı dışında atılmasın), kamış ve takımın görünüşü de.
	session.locate(angler.pos2())
	_follow_zone()
	_sync_technique()
	# Çok yakına (en kısa atıştan az) dokunulduysa o yönde biraz öteye atılır: suya dokunan
	# oyuncu "suya dokun" hatası almasın.
	var offset := target - angler.pos2()
	var near := session.technique.min_cast(session) + 0.3
	if offset.length() > 0.001 and offset.length() < near:
		target = angler.pos2() + offset.normalized() * near
	angler.face(target - angler.pos2())
	if session.cast(target):
		return
	# Dipte dokunuş bir yöndür: o yönde avlanılan bölgenin suyu yoksa (komşu bölgenin suyu) en yakın
	# uygun yöne atılır.
	var dir := _cast_dir(offset) if session.technique.id == "bottom" else Vector2.ZERO
	if dir != Vector2.ZERO and session.cast(angler.pos2() + dir * FORWARD_CAST):
		angler.face(dir)
		return
	if on_ice:
		_refuse_ice()
		return
	Sounds.play("error")
	Sounds.haptic(30)
	hud.toast(tr("UI_NO_WATER"), UiKit.MUTED)


func _on_action_down() -> void:
	if _card_up():
		return
	if _quick_catch_up():
		# KOVAYA: balık kovada kalır, olta boşa döner.
		_end_quick_catch()
		return
	if session.state == FishingSession.State.IDLE and _bucket_full():
		# SAT (kova dolu): Nine'ye.
		_go_sell()
		return
	if session.state == FishingSession.State.IDLE and _drilling > 0.0:
		return
	if session.state == FishingSession.State.IDLE:
		# Space / AT: balıkçının önüne; önü kara ise suyun olduğu en yakın yöne (buzda: yanındaki deliğe, yoksa
		# önüne delik açılır).
		var dir := _cast_dir()
		_try_cast(angler.pos2() + (dir if dir != Vector2.ZERO else angler.facing) * FORWARD_CAST)
		return
	session.press()


## Atış yönü: base yönü (verilmezse balıkçının baktığı yön); orada takım suya düşmüyorsa 15°
## adımlarla iki yana (arkaya kadar) bakılır, o yöne yakın ve suya iyi düşen yön seçilir. Hiçbir
## yönde düşmüyorsa Vector2.ZERO.
func _cast_dir(base: Vector2 = Vector2.ZERO) -> Vector2:
	var from := angler.pos2()
	session.angler = from
	var shortest := session.technique.min_cast(session)
	var facing := base.normalized() if base.length_squared() > 0.0001 else angler.facing
	var best := Vector2.ZERO
	var best_score := -INF
	for k in 25:
		var angle := deg_to_rad(15.0 * ((k + 1) >> 1)) * (1.0 if k % 2 == 1 else -1.0)
		var dir := facing.rotated(angle)
		# Takımın düşeceği yer tekniğin kuralıyla (spinde en kısa atış daha uzun).
		var landing := session.technique.landing_point(session, from + dir * FORWARD_CAST)
		if not Dice.is_point(landing) or from.distance_to(landing) < shortest:
			continue
		# Önce baktığı yöne yakın, sonra suya iyi düşen yön.
		var score := lake.shore_distance(landing) - absf(angle)
		if k == 0:
			return dir
		if score > best_score:
			best_score = score
			best = dir
	return best


func _on_action_up() -> void:
	session.release()


## Kova dolu mu (atılmaz; eylem düğmesi SAT).
func _bucket_full() -> bool:
	return Bucket.is_full(GameState.db, GameState.save)


## Kova doluyken atış istendi: atılmaz; hata sesi, titreşim, Dede SAT'ı söyler.
func _refuse_cast() -> void:
	_pending_cast = Dice.NO_POINT
	Sounds.play("error")
	Sounds.haptic(30)
	_say("UI_DEDE_BUCKET_CAST")


## Eylem düğmesinin işi: oturumunki; boştayken kova doluysa SAT. Kart açıkken düğme gizli.
func _action_kind() -> String:
	if _card_up():
		return ""
	if session.state == FishingSession.State.IDLE and _bucket_full():
		return "sell"
	if _quick_catch_up() and _quick_choice:
		return "keep"
	# Buzda boşken: delerken BEKLE, yanında delik varsa İNDİR, yoksa DELİK AÇ.
	if on_ice and session.state == FishingSession.State.IDLE:
		if _drilling > 0.0:
			return "wait"
		var holes := _ice_holes()
		return "drop" if holes != null and holes.near(angler.pos2()) >= 0 else "drill"
	return session.action_kind()


## SAT (kova dolu): Nine yakındaysa (SHOP_NEAR, sandalda değil) dükkân hemen açılır. Değilse ekran
## kararır; sandaldaysa kıyıya inilir; balıkçı tezgâhın önüne Nine'ye dönük gelir, gölgeler orada
## doğar; kararma bitince dükkân Kova sekmesinde açılır (_pending_sell).
func _go_sell() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or fade.busy():
		return
	if on_ice:
		_on_shop()
		return
	if not in_boat and angler.global_position.distance_to(nine.global_position) <= SHOP_NEAR:
		_on_shop()
		return
	var db := GameState.db
	var spot := _sell_spot()
	_stop_for_travel()
	fade.play(func() -> void:
		_leave_boat()
		angler.place(spot)
		angler.face_now(Vector2(nine.global_position.x, nine.global_position.z) - spot)
		session.set_pity_floor(_pity(str(Zones.at(db, spot_id, spot).get("id", ""))))
		session.relocate(spot)
		_follow_zone()
		_snap_camera()
		_pending_sell = true
		_interstitial())


## SAT'ta balıkçının geldiği yer: tezgâhın önünde, Nine'nin karşısında (yürünebilen ilk yer).
func _sell_spot() -> Vector2:
	var front := ShopStall.front_for(lake.dock)
	var facing := ShopStall.facing_dir()
	for gap: float in [SELL_GAP, SELL_GAP + 0.4, SELL_GAP + 0.8]:
		var p := front + facing * gap
		if lake.is_walkable(p):
			return p
	return front + facing * SELL_GAP


# --- Olaylar -------------------------------------------------------------------------

func _on_event(e: Dictionary) -> void:
	# Gölün Bekçisi: belirişi, dalışları ve kaçışı (halkalar, ses, titreşim, Dede'nin sözü).
	keeper.on_event(e, session)
	boss.on_event(e, session)
	match str(e["type"]):
		"cast":
			GameState.save.casts += 1
			TechniqueHints.note_cast(GameState.save, session.technique.id)
			# Dede'nin öğüdü (Nine'nin sözü) atışın ipuçlarına yer açar. Takım öğüdü kalır: hangi takımın
			# gerektiğini söyleyen tek yer (kopunca hemen yeniden atan oyuncu da okuyabilsin).
			if not _line.begins_with(TOO_BIG_PREFIX):
				_line_time = 0.0
			catch_fx.clear()
			# Buzda yem deliğe bırakılır: savuruş yok.
			if not on_ice:
				angler.play_cast()
			var to: Vector2 = e["to"]
			var from: Vector2 = e["from"]
			var seconds := float(int(e["steps"])) / FishingRules.HZ
			bobber.fly(angler.rod_tip(), Vector3(to.x, 0.0, to.y), seconds, from.distance_to(to) * session.rules.arc)
			Sounds.play("cast", -8.0 if on_ice else 0.0, 1.3 if on_ice else 1.0)
			Sounds.haptic(8)
		"land":
			var p: Vector2 = e["pos"]
			bobber.land(Vector3(p.x, 0.0, p.y))
			match bobber.kind:
				"lure":
					ripples.spawn(p, 0.45, 0.7)
					Sounds.play("lure")
				"sinker":
					# Ağır kurşun: büyük halka, pes şapırtı.
					ripples.spawn(p, 0.9, 1.0)
					Sounds.play("plop", 0.0, 0.8)
				"fly":
					# Sinek tüy gibi konar: küçük halka, kısık tıkırtı.
					ripples.spawn(p, 0.3, 0.6, Color(1, 1, 1, 0.6), 0.1)
					Sounds.play("lure", -8.0, 1.4)
				"jig":
					# Jig deliğin suyuna süzülür: küçük halka, ince şıpırtı.
					ripples.spawn(p, 0.2, 0.5, Color(1, 1, 1, 0.7), 0.08)
					Sounds.play("plop", -6.0, 1.5)
				_:
					ripples.spawn(p, 0.7, 0.9)
					Sounds.play("plop")
			Sounds.haptic(12)
		"follow":
			# Yırtıcı oynayan yemin peşine düştü: arkasında bir halka, hafif titreşim.
			var follower := session.sim.find(int(e["shadow"]))
			if follower != null:
				ripples.spawn(follower.pos, follower.length * 0.7, 0.6, Color(1, 1, 1, 0.55), 0.1)
			Sounds.haptic(10)
		"strike":
			# Saldırı: su sıçrar. Basılıyken balık kendiliğinden takılır (ardından hook); değilse yemi
			# alır, VUR anı.
			if not bool(e.get("auto", false)):
				bobber.go_under()
			ripples.spawn(session.bobber, 1.0, 0.7, Color(1, 1, 1, 0.9), 0.16)
			Sounds.play("strike")
			Sounds.haptic(70)
			camera.shake(0.07)
		"turn_away":
			var bored := session.sim.find(int(e["shadow"]))
			if bored != null:
				ripples.spawn(bored.pos, bored.length * 0.6, 0.5, Color(1, 1, 1, 0.45), 0.1)
			hud.toast(tr("UI_TURNED_AWAY"), UiKit.MUTED)
		"snag":
			ripples.spawn(session.bobber, 0.5, 0.6, Color(1, 1, 1, 0.6), 0.12)
			hud.toast(tr("UI_SNAGGED"), UiKit.ACCENT)
			Sounds.play("snag")
			Sounds.haptic(40)
			# İlk takılmada Dede nedenini söyler (otlu yerde yem bekletilmez).
			if not GameState.save.flags.has("told_snag"):
				GameState.save.flags["told_snag"] = true
				_say("UI_DEDE_SNAG")
		"scare":
			var s := session.sim.find(int(e["shadow"]))
			if s != null:
				ripples.spawn(s.pos, s.length, 0.6, Color(1, 1, 1, 0.6), 0.16)
			Sounds.play("scare")
			if GameState.save.catches < HINT_CATCHES:
				hud.toast(tr("UI_SCARED"), UiKit.ACCENT)
		"sniff":
			# Dipte balık kokluyor: zil bir kez çınlar, kamışın ucu seğirir, kurşunun üstünde halka.
			stand.sniff()
			ripples.spawn(session.bobber, 0.4, 0.6, Color(1, 1, 1, 0.6), 0.1)
			Sounds.play("bell")
			Sounds.haptic(15)
		"run":
			# Koşu: zil durmadan çalar (döngü ve 2B zil _present_bottom'da), misina akar.
			ripples.spawn(session.bobber, 1.0, 0.8, Color(1, 1, 1, 0.9), 0.14)
			Sounds.haptic(70)
			camera.shake(0.06)
		"nibble":
			bobber.nibble()
			ripples.spawn(session.bobber, 0.45, 0.6, Color(1, 1, 1, 0.7), 0.12)
			Sounds.play("nibble")
			Sounds.haptic(15)
		"bite":
			bobber.go_under()
			ripples.spawn(session.bobber, 1.0, 0.8, Color(1, 1, 1, 0.9), 0.14)
			Sounds.play("bite")
			Sounds.haptic(70)
			camera.shake(0.06)
		"early":
			if bool(e["startle"]):
				hud.toast(tr("UI_STARTLE"), UiKit.ACCENT)
				Sounds.play("nibble")
			else:
				hud.toast(tr("UI_EARLY"), UiKit.BAD)
				Sounds.play("escape")
			Sounds.haptic(30)
		"retry":
			bobber.land(Vector3(session.bobber.x, 0.0, session.bobber.y))
			hud.toast(tr("UI_RETRY"), UiKit.ACCENT)
			Sounds.play("hint")
		"hook":
			# Yem balık takılınca harcanır (kaçan gölge yemi yemez). Biten yem solucana döner; oturumun
			# takımı da: yeni gölgeler solucanın oranlarıyla doğar (defter ve dükkânla aynı). Dede,
			# olta dönünce ve o an başka bir söz (kova dolu) yokken söyler.
			var technique := session.technique.id
			var bait_id := Economy.equipped(GameState.db, GameState.save, "bait", technique)
			Economy.use_bait(GameState.db, GameState.save, technique)
			if Economy.equipped(GameState.db, GameState.save, "bait", technique) != bait_id:
				session.set_gear(_gear())
				_bait_out = true
			bobber.start_fight(bobber.global_position)
			ripples.spawn(session.bobber, 1.2, 0.7, Color(1, 1, 1, 0.9), 0.18)
			Sounds.play("hook")
			if int(e.get("too_big", 0)) > 0:
				# Takım bu iriliği taşımıyor: sakinken de kırmızıya çeker.
				hud.toast(tr("UI_TOO_BIG"), UiKit.BAD, "burst")
				Sounds.haptic(80)
				camera.shake(0.16)
			else:
				Sounds.haptic(40)
				camera.shake(0.09)
		"warn":
			Sounds.play("warn")
			Sounds.haptic(35)
		"burst":
			# Alabalık sudan sıçrar (şapırtısı ve halkası sıçrayışın); öteki balık yerinde çırpınır.
			if not _jump_if_trout():
				ripples.spawn(session.fight_point(), 0.9, 0.5, Color(1, 1, 1, 0.8), 0.18)
				Sounds.play("splash")
				Sounds.haptic(20)
		"rise":
			# Sinek: alabalık halka çıkarır, sinek suya çekilir: VUR anı.
			bobber.go_under()
			ripples.spawn(session.bobber, 0.8, 0.8, Color(1, 1, 1, 0.9), 0.12)
			Sounds.play("rise")
			Sounds.haptic(50)
			camera.shake(0.04)
		"strain":
			# Gıcırtı döngüsü _present'te her kare (duraklamadan sonra da) açılır.
			Sounds.haptic(25)
		"lost":
			_on_lost(str(e["reason"]), int(e.get("too_big", 0)))
		"catch":
			_on_catch()
		"retrieve":
			# Süre oturumdan: takılan yemi kurtarmak uzun sürer.
			var steps := session.timer if session.state == FishingSession.State.RETRIEVING else session.rules.retrieve_steps
			bobber.fly_back(angler.rod_tip(), float(steps) / FishingRules.HZ)
			Sounds.play("reel_in")
			if str(e.get("reason", "")) == "still":
				# Sinek akmayan suya düştü: kımıldamadan döndü. İlk kez Dede nedenini söyler.
				hud.toast(tr("UI_FLY_STILL"), UiKit.ACCENT, "tech_fly")
				Sounds.haptic(20)
				if not GameState.save.flags.has("told_fly_still"):
					GameState.save.flags["told_fly_still"] = true
					_say("UI_DEDE_FLY_STILL")
		"idle":
			if bobber.look != Bobber.Look.RETURNING:
				bobber.hide_bobber()


## too_big: kaçan balık fazla iriyse yıldızı (Dede eksik takımı söyler).
func _on_lost(reason: String, too_big: int = 0) -> void:
	_stop_loops()
	if too_big > 0 and reason in ["snapped", "escaped"]:
		_advise_gear(too_big, str(session.last_lost.get("fish", "")))
	match reason:
		"missed":
			hud.toast(tr("UI_MISSED"), UiKit.BAD)
			Sounds.play("escape")
		"snapped":
			hud.toast(tr("UI_SNAPPED"), UiKit.BAD)
			Sounds.play("snap")
			Sounds.haptic(90)
			camera.shake(0.12)
		"escaped":
			hud.toast(tr("UI_ESCAPED"), UiKit.BAD)
			Sounds.play("escape")
	if reason == "snapped":
		bobber.hide_bobber()
	else:
		bobber.fly_back(angler.rod_tip(), float(session.rules.lost_steps) / FishingRules.HZ)
	# Reklamlar (AdRules.RESCUE): kaçan Nadir+ balık (takımın taşıyabildiği; hikâyenin balığı değil) reklamla
	# kurtarılabilir. Teklif kartı kaçış görülünce (RESCUE_DELAY).
	if reason in ["snapped", "escaped"] and _rescue_worth():
		_ad_rescue_wait = RESCUE_DELAY


func _on_catch() -> void:
	_stop_loops()
	# Havadaki alabalık elde gösterilir: sıçrayışı bitmeden kalkar (iki balık görünmesin, sonradan şapırtı yok).
	fish_jump.clear()
	var info := session.last_catch
	var fish_id := str(info["fish"])
	var rarity := int(info["rarity"])
	var save := GameState.save
	var db := GameState.db
	var size_cm := int(info["size_cm"])
	var stars := int(info["stars"])
	var outcome := Records.add(save.records, fish_id, size_cm, stars, GameState.clock.now_unix())
	save.catches += 1
	var technique := session.technique.id
	# Hikâyenin balığı (Gölün Bekçisi) şans garantisine sayılmaz: çağrıldı, zarla gelmedi.
	var story := bool(info.get("story", false))
	if not story:
		CatchOdds.note_catch(db, save, rarity, Zones.place(db, spot_id, str(info.get("zone", ""))), technique,
				world_clock.conditions())
	session.set_pity_floor(_pity(zone_id, technique))
	var ranked := Rank.add_xp(db, save, Rank.catch_xp(db, rarity, stars))
	# Rütbe atlama, göle dönen balık, göl sevgisi, çöp gibi bildirimler balığın etiketi sönünce (üst üste
	# binmesin): bildirim sırası her şeyden önce bekletilir.
	hud.hold_toasts(CatchFx.HOLD_TIME)
	# Balık kovaya girer. Koruma altındaki tür (mersin) hep göle döner (göl sevgisi verir). Kova
	# doluyken atılmaz (SAT); yine de dolu kovaya gelen balık (çekişmede kova dolduysa) göle döner.
	var protected := Bucket.release_only(db, fish_id)
	var was_full := Bucket.is_full(db, save)
	var catch_zone := str(info.get("zone", ""))
	var effective := not story and ContentDB.is_effective(db.zone(spot_id, catch_zone), technique)
	var kept := Bucket.add(db, save, fish_id, size_cm, stars, catch_zone, effective)
	# Kartın "Göle bırak"ı yalnızca kovaya giren balıkta (dolu kovada balık zaten göle döndü).
	outcome["kept"] = kept
	# Dede'nin istekleri: av sayılır (bölgesi gölgenin, vakti ve havası şimdiki); biten istek öder. Bildirimi
	# rütbeninkinden önce (rütbeyi o atlatmış olabilir).
	var cond := world_clock.conditions()
	var paid := _note_request({ "type": "catch", "fish": fish_id, "size_cm": size_cm, "rarity": rarity,
			"technique": technique, "zone": str(info.get("zone", "")), "phase": str(cond["phase"]),
			"weather": str(cond["weather"]) })
	var zone_news := _after_rank(_join_ranks(ranked, paid))
	# Göle dönen balık: önce haberi, sonra (seviye atladıysa) sevginin bildirimi.
	if protected:
		hud.toast_later(tr("UI_RELEASED") % tr("FISH_" + fish_id), UiKit.ACCENT, "", "release")
	elif not kept:
		hud.toast_later(tr("UI_BUCKET_FULL"), UiKit.ACCENT, "", "release")
	if not kept:
		_release_fish(fish_id)
	# Dipte balığın yanında çöp (zarı gölgenin: FishingSession.last_catch "trash"). Çöp isteği bitip rütbe
	# atlatırsa (yeni bölge) Dede onu söyler: aşağıdaki sözler onu ezmez.
	var trash := str(info.get("trash", ""))
	if not trash.is_empty():
		zone_news = _find_trash(trash) or zone_news
	GameState.save_game()
	_refresh_status()
	# Son mektuptan beri yeterince balık: sıradaki şişe suda belirir.
	_sync_bottle()
	# Bölgenin önerdiği teknik (Dede bir kez; yeni haber varsa sonraki balıkta). Oyuncu orada o teknikle
	# tuttuysa öneriye gerek kalmadı.
	if technique == str(db.zone(spot_id, zone_id).get("suggest", "")):
		save.flags[Elder.SUGGEST_FLAG % zone_id] = true
	# Dede'nin sözü: yeni bir haber (bölge, teknik) varsa onu söyledi; göle dönen balıkta haber bildirimde.
	if kept and not zone_news:
		var suggestion := Elder.suggestion(db, save, spot_id, zone_id, technique)
		if Bucket.is_full(db, save) and not was_full:
			# Kova bu balıkla doldu: Dede SAT'ı söyler (eylem düğmesi SAT olur, basınca Nine'ye gidilir).
			# Aynı balıkla yeni bölge açıldıysa Dede onu söyler; kovayı yeşil SAT düğmesi ve atış denemesinde
			# Dede'nin sözü hatırlatır.
			_say("UI_DEDE_BUCKET")
		elif _request_done:
			# Bu balıkla Dede'nin bir isteği bitti (altın istekte haritanın sözü).
			_request_done = false
			_say_request_done()
		elif not suggestion.is_empty():
			save.flags[Elder.SUGGEST_FLAG % zone_id] = true
			_say(suggestion)
		elif _boss_hint_due():
			_say_boss_hint()
		elif _trap_line_due():
			_say_trap_open()
		else:
			# Yeni rütbenin hikâye bölümü (başka haber yoksa; varsa sonraki balıkta ya da Dede'ye dokununca).
			_tell_story()
	bobber.hide_bobber()
	# Balığın sudan çıktığı yerde halka: çekişmenin son noktası (kıyıda suyun kenarı).
	var out_at := Vector2(bobber.fight_point.x, bobber.fight_point.z)
	ripples.spawn(out_at, 1.0, 0.8)
	# Bölge canavarı (yapı 5): ödülü ve sayacı (bildirim balığın etiketi sönünce); elde gösterilir, kartı açılır.
	# Buz Gölü'nün canavarı (Ak Sakal, B4) ana gölün altısına sayılmaz: bildiriminde sayaç yok.
	if Bosses.is_boss(fish_id):
		var reward := Bosses.reward(db, fish_id)
		save.coins += reward
		save.stats["boss_coins"] = int(save.stats.get("boss_coins", 0)) + reward
		var done := tr("UI_BOSS_DONE_ICE") % [tr("FISH_" + fish_id), reward] if not Bosses.IDS.has(fish_id) \
				else tr("UI_BOSS_DONE") % [tr("FISH_" + fish_id), reward, Bosses.caught_count(db, save, db.main_spot),
				Bosses.IDS.size()]
		hud.toast_later(done, UiKit.rarity_color(db, rarity), "coins", "coin", "boss")
		GameState.save_game()
		_refresh_status()
	if story and fish_id == Secret.KEEPER_ID:
		# Gölün Bekçisi elde gösterilmez (5 m): sudan çıktığı yerde turkuaz halkalar, herkes sevinir, Masalsı kart.
		# Kart kapanınca ilk seferde bitiş filmi.
		for ring in KEEPER_RINGS:
			ripples.spawn(out_at, ring.x, ring.y, TURQUOISE, 0.16)
		angler.cheer()
		elder.cheer()
		camera.shake(0.1)
		Sounds.play("reel_in")
		Sounds.find(rarity)
		Sounds.haptic(140)
		_card_info = info
		_card_outcome = outcome
		_card_wait = CARD_DELAY
		_ending_due = not save.flags.has(Story.ENDING_FLAG)
		return
	# Balık elde: kaldırıp gösterir, üstünde adı ve boyu; Nadir ve üstünde ışık sütunu.
	var color := UiKit.rarity_color(GameState.db, rarity)
	catch_fx.show_catch(GameState.db.fish_by_id(fish_id), int(info["size_cm"]), tr("FISH_" + fish_id), color,
			_show_point, rarity >= Records.CARD_RARITY, func() -> Vector3: return angler.global_position,
			UiKit.rarity_icon(db, rarity))
	if bool(outcome["new_species"]) or bool(outcome["new_record"]) or rarity >= Records.CARD_RARITY:
		angler.cheer()
		elder.cheer()
	else:
		angler.show_fish()
		elder.approve()
	Sounds.play("reel_in")
	Sounds.find(rarity)
	Sounds.haptic(50)
	if bool(outcome["new_record"]):
		Sounds.play("record")
	if Records.wants_card(rarity, outcome):
		_card_info = info
		_card_outcome = outcome
		_card_wait = CARD_DELAY
	else:
		# Kartsız yakalama: adı ve boyu balığın üstündeki etikette (CatchTag); bildirim yok. Kovaya girdiyse
		# balık elde dururken GÖLE BIRAK ya da KOVAYA (dokunulmazsa kovada kalır).
		_quick_catch = 0.0
		_quick_choice = kept
		_quick_out = out_at


## Bölgenin canavarını Dede bir kez anlatır (yapı 5): balıkçı bölgede etkili teknikle tuttu, canavar tutulmadı ve
## takımı eksik (tamamsa canavar zaten çıkar). Bayrak boss_told_<canavar>.
func _boss_hint_due() -> bool:
	var db := GameState.db
	var id := db.boss_of(zone_id)
	if id.is_empty() or Bosses.caught(GameState.save, id) or GameState.save.flags.has("boss_told_" + id):
		return false
	var technique := session.technique.id
	return ContentDB.is_effective(db.zone(spot_id, zone_id), technique) or technique == Bosses.technique_of(db,
			spot_id, id)


func _say_boss_hint() -> void:
	var id := GameState.db.boss_of(zone_id)
	GameState.save.flags["boss_told_" + id] = true
	var ready := Bosses.missing(GameState.db, id, session.gear).is_empty()
	_say("UI_DEDE_BOSS_READY" if ready else "UI_DEDE_BOSS_HINT", "dede", [tr("FISH_" + id)])


## Rütbe atladıysa (av ya da tuzak): oturumun erişimi ve çitler yenilenir; rütbe bildirimi, açılan
## bölge (adı rozetiyle, Dede söyler, harita düğmesi nabız gibi atar), açılan teknik ve tuzak. Dede
## bir haber söylediyse true (kovanın hatırlatması o zaman sonraki balığa kalır). Boş değişim (istek
## bitmedi) bir şey yapmaz.
func _after_rank(ranked: Dictionary) -> bool:
	if ranked.is_empty() or int(ranked["new_rank"]) <= int(ranked["old_rank"]):
		return false
	var db := GameState.db
	var save := GameState.save
	var news := false
	session.set_access(Zones.open_ids(db, save, spot_id, in_boat))
	_update_gates()
	var rank := int(ranked["new_rank"])
	_access_rank = rank
	hud.toast_later(tr("UI_RANK_UP") % [rank, tr("RANK_" + db.rank_title(rank))], UiKit.ACCENT, "rank_up", "star")
	var opened := Zones.unlocked_between(db, spot_id, int(ranked["old_rank"]), rank)
	for z in opened:
		hud.toast_later(tr("UI_ZONE_OPENED") % tr("ZONE_" + str(z["id"])), UiKit.ACCENT, "", "zone:" + str(z["id"]))
	if not opened.is_empty():
		news = true
		_say("UI_DEDE_ZONE_OPEN")
		hud.pulse_map()
	# Yeni teknik ya da tuzak açıldı (tekniğin sözü bölgeninkinden önemli: Nine'nin sattığı kamış;
	# tuzağın sözü bölgenin sözünü ezmez, sonraki balığa kalır).
	if _announce_techniques(not opened.is_empty()):
		news = true
	# Dede'nin istekleri bu rütbede açıldıysa yuvalar hemen dolar (Dede saate dokunmayı olta boşa dönünce
	# söyler: _world_line); sıradaki altın istek ve şişe de rütbe bekliyor olabilir.
	_refill_requests()
	_sync_bottle()
	return news


## İki rütbe değişimi birleşir (av ve biten istekler): en eski rütbeden en yenisine; biri boşsa öteki.
static func _join_ranks(a: Dictionary, b: Dictionary) -> Dictionary:
	if a.is_empty():
		return b
	if b.is_empty():
		return a
	return { "old_rank": mini(int(a["old_rank"]), int(b["old_rank"])),
			"new_rank": maxi(int(a["new_rank"]), int(b["new_rank"])) }


# --- Dede'nin istekleri ---------------------------------------------------------------

## Yeni oyun gününde (ve istekler açılınca) boş yuvalar dolar (Requests.refill). İlk isteklerde Dede saate
## dokunmayı söyler (_world_line: bir kez, çip nabız gibi atar); sonraki günlerde bildirim. Sıradaki altın istek
## (Gölün Sırrı: mektubu okununca ve rütbesi gelince; yeni günü beklemez) bildirimle; ilkinde Dede haritasını
## anlatır. Çipte rozet: Bugün panelinde görülmemiş istek.
func _refill_requests() -> void:
	var save := GameState.save
	# Hedefine varmış ama ödenmemiş istek (bozuk ya da yarıda kalmış kayıt) yuvasını tutmasın: önce öder.
	var finished := Requests.finished(save)
	if not finished.is_empty():
		_after_rank(_pay_requests(finished))
	# İstekler hep ana gölün (buzdayken gelen yeni günde de): türleri, bölgeleri ve teknikleri oranın.
	var fresh := Requests.refill(GameState.db, save, GameState.db.main_spot)
	if not fresh.is_empty():
		if save.flags.has(REQ_TOLD_FLAG):
			hud.toast_later(tr("UI_REQ_NEW_DAY"), UiKit.ACCENT, "", "requests", "requests")
		else:
			_world_line_due = true
		GameState.save_game()
	_offer_golden()
	_sync_request_badge()


## Sıradaki altın istek gelebiliyorsa gelir (Requests.offer_golden): bildirim (parçanın resmiyle), Dede'nin ilk
## sözü sıraya (bir kez), çipte rozet.
func _offer_golden() -> void:
	if Requests.offer_golden(GameState.db, GameState.save).is_empty():
		return
	hud.toast_later(tr("UI_GOLDEN_NEW"), UiKit.ACCENT, "", "item:map_piece", "golden")
	_world_line_due = true
	GameState.save_game()
	_sync_request_badge()


## Görevler'in rozeti: Bugün ya da Görevler panelinin son açılışından sonra gelen (görülmemiş) bir istek (altın istek
## de) ya da Görevler'in son açılışından beri biten ilk adım. Saat çipinde rozet yok (tek rozet: çizim sınırı).
func _sync_request_badge() -> void:
	var save := GameState.save
	var seen := int(save.flags.get(REQ_SEEN_FLAG, 0))
	var unseen := false
	for r in save.requests:
		unseen = unseen or int(r["serial"]) >= seen
	hud.tasks_badge = unseen or _steps_unviewed()


## Görevler paneli son açıldığından beri biten ilk adım var mı (bütün adımlar bitmediyse)?
func _steps_unviewed() -> bool:
	var db := GameState.db
	var save := GameState.save
	if FirstSteps.all_done(db, save, db.main_spot):
		return false
	return FirstSteps.done_count(db, save, db.main_spot) > int(save.flags.get(STEPS_VIEWED_FLAG, 0))


## Görevler paneli açıldı: ilk adımlar görüldü (rozet).
func _mark_steps_viewed() -> void:
	GameState.save.flags[STEPS_VIEWED_FLAG] = FirstSteps.done_count(GameState.db, GameState.save, GameState.db.main_spot)
	GameState.save_game()
	_sync_request_badge()


## Yeni biten ilk adımlar (her saniye, olta boşken): "Görev tamam: …" (yıldız), Görevler nabız gibi atar, rozet.
## Eski kayıtta önceden bitenler oturumun başında sessizce görülmüş sayılır (_init_steps).
func _check_steps() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or _film != null:
		return
	var save := GameState.save
	var fresh := FirstSteps.fresh(GameState.db, save, GameState.db.main_spot)
	if fresh.is_empty():
		return
	for id in fresh:
		FirstSteps.mark_seen(save, id)
		hud.toast_later(tr("UI_STEP_DONE") % tr(str(FirstSteps.STEP_KEYS[id])), UiKit.ACCENT, "equip", "star", "step_" + id)
	hud.pulse_tasks()
	GameState.save_game()
	_sync_request_badge()


## Oturumun başı: ilk adımlar bu sürümde yeni; eski kayıtta önceden biten adımlar bildirim çıkarmaz.
func _init_steps() -> void:
	var db := GameState.db
	var save := GameState.save
	if save.flags.has(STEPS_INIT_FLAG):
		return
	save.flags[STEPS_INIT_FLAG] = true
	FirstSteps.mark_all_seen(db, save, db.main_spot)
	save.flags[STEPS_VIEWED_FLAG] = FirstSteps.done_count(db, save, db.main_spot)


## Görevler paneli açıldı: istekler görüldü (rozet söner). İstekler (altın istek de) varken açıldıysa Dede'nin
## "saate dokun"u gereksiz: söylenmiş sayılır.
func _mark_requests_seen() -> void:
	var save := GameState.save
	save.flags[REQ_SEEN_FLAG] = save.request_serial
	if not Requests.daily(GameState.db, save).is_empty():
		save.flags[REQ_TOLD_FLAG] = true
	if not Requests.golden(GameState.db, save).is_empty():
		save.flags[GOLDEN_TOLD_FLAG] = true
	# Kayda hemen: uygulama kapanırsa rozet ve Dede'nin "saate dokun"u geri gelmesin.
	GameState.save_game()
	_sync_request_badge()


## Oyunun bir olayı (av, bırakma, çöp, tuzak) Dede'nin isteklerine sayılır (Requests.note); biten istekler
## öder. Döner: isteklerin rütbe değişimi (yoksa boş; çağıran kendi değişimiyle birleştirir).
func _note_request(event: Dictionary) -> Dictionary:
	# Dede'nin istekleri ana gölün (B4, docs/gdd.md §10.10): Buz Gölü'ndeki av ve bırakma sayılmaz.
	if on_ice:
		return {}
	return _pay_requests(Requests.note(GameState.save, event))


## Biten istekler öder (Requests.pay; bir kez): para, rütbe puanı, göl sevgisi; altın istek harita parçası
## (bildirimi parçanın resmiyle, Dede'nin sözü haritanın: bir parça daha ya da harita tamam). Her biri
## bildirimle (para sesiyle; sırada: balığın etiketi sönünce, panel ya da kart kapanınca), sevgi (_after_love),
## Dede'nin "aferin"i sıraya. Döner: rütbe değişimi (ödeme yoksa boş).
func _pay_requests(done: Array[Dictionary]) -> Dictionary:
	var ranked := {}
	for r in done:
		var paid := Requests.pay(GameState.db, GameState.save, r)
		if paid.is_empty():
			continue
		var piece := int(paid.get("piece", 0))
		if piece > 0:
			hud.toast_later(tr("UI_GOLDEN_DONE") % [piece, SaveData.MAX_MAP_PIECES, UiKit.format_int(int(paid["coins"]))],
					UiKit.ACCENT, "coins", "item:map_piece")
			_golden_line = "UI_DEDE_GOLDEN_DONE"
			if GameState.save.map_pieces >= SaveData.MAX_MAP_PIECES:
				# Yapı 5: Bekçi bölge canavarlarını da bekler.
				_golden_line = "UI_DEDE_MAP_DONE" if Bosses.all_caught(GameState.save) else "UI_DEDE_MAP_BOSSES"
		else:
			hud.toast_later(tr("UI_REQ_DONE") % UiKit.format_int(int(paid["coins"])), UiKit.ACCENT, "coins", "requests")
		# Reklamlar (AdRules.REQUEST): olta boşa dönünce "ödülü 2 katına çıkar" teklifi (harita parçası değil, para).
		_ad_request_coins += int(paid["coins"])
		_after_love(paid["loved"])
		ranked = _join_ranks(ranked, paid["ranked"])
		_request_done = true
		_world_line_due = true
	if not ranked.is_empty():
		_refresh_status()
	# Biten altın isteğin ardından sıradaki (mektubu ve rütbesi zaten geldiyse) hemen gelir.
	if not _golden_line.is_empty():
		_offer_golden()
	return ranked


## Dede'nin "aferin"i: biten altın istekte haritanın sözü (bir parça daha, harita tamam), yoksa günlük isteğinki.
func _say_request_done() -> void:
	if not _golden_line.is_empty():
		_say(_golden_line)
		_golden_line = ""
		return
	_say("UI_DEDE_REQ_DONE")


## Bugün panelinde bir istek değiştirildi (günde bir; Requests.reroll): yuvada yenisi (görülmüş sayılır),
## panel yenilenir.
func _on_reroll(slot: int) -> void:
	var save := GameState.save
	if Requests.reroll(GameState.db, save, GameState.db.main_spot, slot).is_empty():
		# Değiştirecek başka istek yok (bugünkü verilerle olmaz): yalnızca titreşim.
		Sounds.haptic(30)
		return
	GameState.save_game()
	Sounds.haptic(15)
	day_panel.refresh()
	if tasks_panel.visible:
		tasks_panel.refresh()
	_mark_requests_seen()


## Geliştirme sürümü (Ayarlar'da İSTEK BİTİR): Dede'nin ilk bitmemiş isteği biter ve gerçek akışla öder
## (bildirim, sevgi, rütbe; panel kapanınca görünür).
func _debug_finish_request() -> void:
	var save := GameState.save
	var list := Requests.daily(GameState.db, save)
	var golden := Requests.golden(GameState.db, save)
	if not golden.is_empty():
		list.append(golden)
	for r in list:
		if int(r["progress"]) < int(r["goal"]):
			r["progress"] = int(r["goal"])
			var done: Array[Dictionary] = [r]
			_after_rank(_pay_requests(done))
			break
	GameState.save_game()
	_refresh_status()
	GameState.changed.emit()


## Geliştirme sürümü (Ayarlar'da SIR +; telefonda Gölün Sırrı'nı denemek için): altın istek varsa biter ve gerçek
## akışla öder (parça); yoksa sıradaki mektubun şişesi hemen çıkar (rütbesi ve balığı sayılır, derin ortada sandal
## verilir).
func _debug_secret() -> void:
	var db := GameState.db
	var save := GameState.save
	var golden := Requests.golden(db, save)
	if not golden.is_empty():
		golden["progress"] = int(golden["goal"])
		var done: Array[Dictionary] = [golden]
		_after_rank(_pay_requests(done))
	else:
		var i := Secret.next_letter(save)
		if i < 0 and not Bosses.all_caught(save):
			# Mektuplar bitti: sıradaki bölge canavarı tutulmuş sayılır (yapı 5; finalin şartı).
			for id in Bosses.IDS:
				if not Bosses.caught(save, id):
					var def := db.fish_by_id(id)
					Records.add(save.records, id, (def["size_cm"] as Vector2i).x, 5, GameState.clock.now_unix())
					break
		if i >= 0:
			var letter := Secret.LETTERS[i]
			save.xp = maxi(save.xp, db.rank_xp[int(letter["rank"]) - 1])
			save.catches = maxi(save.catches, Secret.LETTER_GAP)
			save.letter_at = mini(save.letter_at, save.catches - Secret.LETTER_GAP)
			if bool(db.zone(spot_id, str(letter["zone"])).get("boat", false)) and not Zones.BOAT in save.owned:
				save.owned.append(Zones.BOAT)
	GameState.save_game()
	_refresh_status()
	GameState.changed.emit()


## Şans garantisi: bölgede (boşsa gölde), bu teknikle (verilmezse elindeki), gölün o anki koşulunda
## gelebilen kademeler (CatchOdds.pity_floor; gündüz nilüferli koyda Efsanevi garanti yok).
func _pity(zone: String, technique: String = "") -> int:
	var db := GameState.db
	var t := technique if not technique.is_empty() else session.technique.id
	return CatchOdds.pity_floor(db, GameState.save, Zones.place(db, spot_id, zone), t, world_clock.conditions())


## Gölün koşulu değişti (vakit, hava, sevgi seviyesi): oturumun oranları, takım profili ve şans
## garantisi yenilenir (o koşulda gelmeyen türün gölgesi çekilir).
func _on_conditions_changed(cond: Dictionary) -> void:
	session.set_conditions(cond)
	session.set_pity_floor(_pity(zone_id))
	_sync_world_chip()


## Üst ortadaki saat çipi: vakit, saat ve açık değilse havanın ikonu (yağmurlu gece fırtına).
func _sync_world_chip() -> void:
	var cond := world_clock.conditions()
	var phase := str(cond["phase"])
	var weather := str(cond["weather"])
	var shown := Weather.shown(weather, phase, on_ice)
	var icon := "" if shown == "clear" else "weather_" + shown
	hud.set_world(phase, icon, DayClock.clock_text(GameState.db.rules, GameState.save.clock_s))


## Vakit değişti: kısa bildirim (vaktin ikonuyla; sırada bekleyen vakit bildiriminin yerine geçer: panel
## açıkken iki vakit atlanırsa yalnızca sonuncusu) ve kayıt. İlk gece Nine fener verir; Dede fenerin, vaktin
## ve havanın ilk sözünü olta boşa dönünce söyler (_world_line_due).
func _on_phase_changed(phase: String) -> void:
	hud.toast_later(tr("UI_PHASE_NOW_" + phase), UiKit.TEXT, "phase", "phase_" + phase, "phase")
	_check_lantern()
	_world_line_due = true
	_sync_music()
	GameState.save_game()


## Müzik: vaktin parçası; dükkân açıkken Nine'nin valsi, Gölün Bekçisi gölde ya da oltadayken onun parçası, bitiş
## filminde ve jenerikte bitişin parçası (Sounds.MUSIC).
func _sync_music() -> void:
	var track := DayClock.phase(GameState.db.rules, GameState.save.clock_s)
	if _ending:
		track = "ending"
	elif shop_panel.visible:
		track = "shop"
	elif keeper != null and keeper.present():
		track = "keeper"
	Sounds.set_music(track)


## Dede'nin bekleyen sözlerinden sıradaki (her biri bir kez; bayrak söylenince kayda): önce Dede'nin
## istekleri (ilk istekler: Görevlerine bak, Görevler nabız gibi atar; biten istek: aferin), sonra ilk altın istek,
## suda yeni bir şişe, final hazır ("bu gece sis basacak"), Nine'nin feneri (ilk gece), ilk kez çıkan çöp
## eşyası, göl sevgisinin seviyesi (LOVE_LINES), hava (bulut, yağmur, sis; yağmurlu gece fırtına: Kocabaş'ın
## gecesi), en son vakit (öğle, akşam, yeni günün sabahı). Söylediyse true (sırada başkası olabilir).
func _world_line() -> bool:
	var save := GameState.save
	var db := GameState.db
	if not save.flags.has(REQ_TOLD_FLAG) and not Requests.daily(db, save).is_empty():
		save.flags[REQ_TOLD_FLAG] = true
		_say("UI_DEDE_REQ_FIRST")
		hud.pulse_tasks()
		return true
	if _request_done:
		_request_done = false
		_say_request_done()
		return true
	# Gölün Sırrı: ilk altın istek (Dede eski haritasını anlatır; Görevler nabız gibi atar), suda yeni bir şişe.
	if not save.flags.has(GOLDEN_TOLD_FLAG) and not Requests.golden(db, save).is_empty():
		save.flags[GOLDEN_TOLD_FLAG] = true
		_say("UI_DEDE_GOLDEN_FIRST")
		_line_time = ADVICE_TIME
		hud.pulse_tasks()
		return true
	var letter := save.letters + 1
	if bottle.visible and not save.flags.has(BOTTLE_FLAG % letter):
		save.flags[BOTTLE_FLAG % letter] = true
		if letter == 1:
			_say("UI_DEDE_BOTTLE_FIRST")
		else:
			# Bölgenin adı her gösterişte o anki dilde (dil değişince eski dilde kalmasın).
			var zone := Secret.bottle_zone(save)
			_say("UI_DEDE_BOTTLE")
			_line_args_fn = func() -> Array: return [tr("ZONE_" + zone)]
		return true
	# Final hazır (altı mektup, dört parça, altın hamur): Dede sisli geceyi ve X'i söyler (bir kez).
	if Secret.keeper_night(save) and not save.flags.has(FINAL_TOLD_FLAG):
		save.flags[FINAL_TOLD_FLAG] = true
		_say("UI_DEDE_FINAL")
		_line_time = ADVICE_TIME
		return true
	# İlk yeni kıyafet: Dede dolabı söyler (oyuncu dolabı o arada açtıysa söylemez).
	if Outfits.new_count(db, save) > 0 and not save.flags.has(OUTFIT_TOLD_FLAG):
		save.flags[OUTFIT_TOLD_FLAG] = true
		_say("UI_DEDE_OUTFIT_FIRST")
		return true
	# Tekir ilk kez acıktı: Dede nasıl besleneceğini söyler (kedi o arada beslendiyse söylemez).
	if cat.hungry and not save.flags.has(CAT_HUNGRY_FLAG):
		save.flags[CAT_HUNGRY_FLAG] = true
		_say("UI_DEDE_CAT_HUNGRY")
		return true
	if bool(save.flags.get(LANTERN_FLAG, false)) and not save.flags.has(LANTERN_TOLD):
		save.flags[LANTERN_TOLD] = true
		_say("UI_DEDE_LANTERN")
		return true
	for item in GameState.db.rules.trash_ids:
		if Trash.found(save, item) > 0 and not save.flags.has(TRASH_FLAG % item):
			save.flags[TRASH_FLAG % item] = true
			_say("UI_DEDE_TRASH_" + item)
			return true
	var love := LakeLove.level(GameState.db.rules, save.love)
	for at in LOVE_LINES:
		if love >= at and not save.flags.has(LOVE_FLAG % at):
			save.flags[LOVE_FLAG % at] = true
			# 6'nın sözü "Nine'ye uğra": altın hamur zaten alındıysa söylenmez.
			if at == Secret.DOUGH_LOVE and Secret.has_dough(save):
				continue
			_say("UI_DEDE_LOVE_%d" % at)
			return true
	var cond := world_clock.conditions()
	var phase := str(cond["phase"])
	var weather := str(cond["weather"])
	var kind := Weather.shown(weather, phase, on_ice)
	# Buz Gölü'nde havanın kendi sözleri (kar, dağın sisi; ilk kez orada).
	var told := WEATHER_FLAG % (("ice_" if on_ice else "") + kind)
	if kind != "clear" and not save.flags.has(told):
		save.flags[told] = true
		_say(("UI_DEDE_ICE_WEATHER_" if on_ice else "UI_DEDE_WEATHER_") + kind)
		return true
	var new_day := phase == "morning" and DayClock.day(GameState.db.rules, save.clock_s) > 0
	if (phase in ["noon", "evening"] or new_day) and not save.flags.has(TIME_FLAG % phase):
		save.flags[TIME_FLAG % phase] = true
		_say("UI_DEDE_TIME_" + phase)
		return true
	return false


## Kaydın şimdiki görünüşü (DayLook.at): saat tam saniyeyle ilerlediği için ancak saat ya da hava düğmesinin
## bayrakları değişince yeniden hesaplanır.
func _current_look() -> Dictionary:
	var save := GameState.save
	var day := int(save.flags.get(Weather.DEBUG_DAY, -1))
	var kind := str(save.flags.get(Weather.DEBUG_KIND, ""))
	if save.clock_s != _look_clock or day != _look_day or kind != _look_kind or _look_cache.is_empty():
		_look_clock = save.clock_s
		_look_day = day
		_look_kind = kind
		_look_cache = DayLook.at(GameState.db.rules, save)
		if on_ice:
			_look_cache = DayLook.icy(_look_cache)
	return _look_cache


## Gölün görünüşü (vakit ve hava: DayLook; vaktin son dakikasında sonrakine geçer), gece lambaların ışık
## havuzları, yağmur ya da ateşböcekleri, fırtınada şimşek.
func _sync_look(delta: float) -> void:
	var save := GameState.save
	# Bitiş filmi kendi ışığını verir (gece sisi, şafaktan sonra açık sabah).
	var look := _film.look if _film != null and not _film.look.is_empty() else _current_look()
	scene.set_look(look)
	var lamps := float(look["lamps"])
	var pools: Array[Vector4] = []
	if lamps > 0.01:
		if bool(save.flags.get(LANTERN_FLAG, false)):
			var at := angler.pos2()
			pools.append(Vector4(at.x, at.y, LANTERN_POOL.x, LANTERN_POOL.y * lamps))
		if on_ice:
			# Buz Gölü: Dede'nin yanındaki fener (yoksa Dede'nin yeri).
			var lamp := scene.lamp_points()
			var at := lamp[0] if not lamp.is_empty() else Vector2(elder.global_position.x, elder.global_position.z)
			pools.append(Vector4(at.x, at.y, CAMP_POOL.x, CAMP_POOL.y * lamps))
		else:
			var lamp_spots := scene.lamp_points()
			pools.append(Vector4(lamp_spots[0].x, lamp_spots[0].y, CAMP_POOL.x, CAMP_POOL.y * lamps))
			pools.append(Vector4(lamp_spots[1].x, lamp_spots[1].y, POST_POOL.x, POST_POOL.y * lamps))
			pools.append(Vector4(shop.global_position.x, shop.global_position.z, SHOP_POOL.x, SHOP_POOL.y * lamps))
	scene.set_pools(pools)
	var kind := ""
	var falling := float(look["rain"]) > 0.5
	if falling:
		kind = "snow" if on_ice else "rain"
	elif on_ice:
		# Buz Gölü: kışın ateşböceği ve kelebek yok.
		kind = ""
	elif float(look["night"]) > 0.5 and float(look["fog_begin"]) > 20.0:
		kind = "fireflies"
	elif float(look["night"]) < 0.3 and float(look["fog_begin"]) > 20.0 \
			and scene.love_level() >= BUTTERFLY_LOVE:
		kind = "butterflies"
	ambient.set_kind(kind)
	ambient.follow(Vector3(camera.target.x, 0.0, camera.target.z))
	# Ortam sesi görünüşle: yağmur, gece (cırcır böceği, kurbağa) ya da göl (kuşlar); Buz Gölü'nde kar ya da
	# rüzgâr ve buzun çıtırtısı.
	if on_ice:
		Sounds.set_ambience("snow" if falling else "ice")
	else:
		Sounds.set_ambience("rain" if falling else ("night" if float(look["night"]) > 0.5 else "lake"))
	# Fırtına (yağmurlu gece): en az STORM_GAP.x saniye arayla yumuşak şimşek, biraz sonra uzak gök gürültüsü
	# (titreşimiyle).
	if _thunder_wait >= 0.0:
		_thunder_wait -= delta
		if _thunder_wait < 0.0:
			Sounds.play("thunder")
			Sounds.haptic(40, 0.3)
			thunder_count += 1
	var cond := world_clock.conditions()
	# Kar yağarken (Buz Gölü) şimşek çakmaz.
	if Weather.stormy(str(cond["weather"]), str(cond["phase"])) and _film == null and not on_ice:
		_storm_clock += delta
		_storm_wait -= delta
		if _storm_wait <= 0.0:
			_storm_wait = randf_range(STORM_GAP.x, STORM_GAP.y)
			scene.flash()
			Sounds.haptic(25)
			_thunder_wait = randf_range(THUNDER_DELAY.x, THUNDER_DELAY.y)
			storm_log.append(_storm_clock)
			if storm_log.size() > 8:
				storm_log.pop_front()
	else:
		_storm_wait = STORM_GAP.x


## Nine'nin feneri: ilk gece hediye (bildirim; Dede'nin sözü _world_line'da); geceleri balıkçının çevresi
## aydınlanır.
func _check_lantern() -> void:
	var save := GameState.save
	if bool(save.flags.get(LANTERN_FLAG, false)) or DayClock.phase(GameState.db.rules, save.clock_s) != "night":
		return
	save.flags[LANTERN_FLAG] = true
	hud.toast_later(tr("UI_LANTERN_GIFT"), UiKit.ACCENT, "lantern", "lantern")


## Dede'yle çay ("Bugün" paneli; iki çay arasında en az bir balık: WorldState.can_tea): ekran kararır,
## saat sonraki vaktin başına geçer (WorldClock.tea: vakit bildirimi (ekran açılınca), oranlar, garanti),
## görünüş hemen yeni vaktin; Dede yakındaysa kamera ekran açıldıktan sonra TEA_SHOT sn ona yakın kalır.
## Dede'nin çay sözü, çay sesi, titreşim; vaktin ilk sözü ondan sonra. Ücretsiz (zaman atlama parayla
## satılmaz).
func _on_tea() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or _film != null or fade.busy() \
			or not WorldState.can_tea(GameState.save):
		return
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	fade.play(func() -> void:
		var save := GameState.save
		# Vaktin bildirimi ekran açılınca (karanlığın altında kalmasın, sesi çayınkine binmesin).
		hud.hold_toasts(TEA_HOLD + Fade.TIME)
		if not world_clock.tea(save):
			return
		scene.set_look(_current_look(), true)
		GameState.save_game()
		var to_elder := Vector2(elder.global_position.x, elder.global_position.z) - angler.pos2()
		if not in_boat and to_elder.length() <= TEA_NEAR:
			angler.face_now(to_elder)
			# Yakın çekim karanlıkta başlar: ekran açıldıktan sonra da TEA_SHOT sn sürsün.
			_tea_shot = TEA_SHOT + TEA_HOLD + Fade.TIME
			camera.zoom = TEA_ZOOM
			camera.snap(_focus())
		elder.approve()
		_say("UI_DEDE_TEA")
		Sounds.play("tea")
		Sounds.haptic(20)
		_interstitial(), TEA_HOLD)


## Geliştirme sürümü (Ayarlar'da VAKİT +, HAVA, SEVGİ +): saat sonraki vakte, bugünün havası sıradakine,
## göl sevgisi SettingsPanel.DEBUG_LOVE artar; oranlar ve garanti gerçek akışla yenilenir.
func _debug_time() -> void:
	world_clock.skip(GameState.save)
	GameState.save_game()
	GameState.changed.emit()


func _debug_weather() -> void:
	Weather.cycle_debug(GameState.db.rules, GameState.save)
	world_clock.refresh(GameState.save)
	_world_line_due = true
	GameState.save_game()
	GameState.changed.emit()


func _debug_love() -> void:
	_after_love(LakeLove.add(GameState.db.rules, GameState.save, SettingsPanel.DEBUG_LOVE))
	GameState.save_game()
	GameState.changed.emit()


## Geliştirme sürümü (Ayarlar'da RÜTBE +1): bir sonraki rütbenin puanı verilir, gerçek rütbe atlama
## akışıyla (bildirim, açılan bölge ve teknik, Dede'nin sözü, nabızlar; panel kapanınca görünür).
func _debug_rank_up() -> void:
	var db := GameState.db
	var save := GameState.save
	_after_rank(Rank.add_xp(db, save, Rank.xp_to_next(db, save)))
	GameState.save_game()
	_refresh_status()
	GameState.changed.emit()


# --- Sunum ---------------------------------------------------------------------------

## Balıkçının bölgesi değişti mi (yürüdü, geçti): oranlar, defter ve dükkân o bölgenin; şans
## garantisi o bölgede gelebilen kademeler için.
func _follow_zone() -> void:
	var now := session.zone_id()
	if now != zone_id:
		# Başka bir bölgeye girildi (oturumun başı sayılmaz): adı kısa bir bildirimle. Gidilen bölge
		# haritada artık "Yeni!" değil.
		if not zone_id.is_empty() and not now.is_empty() and GameState.db.zones_of(spot_id).size() > 1:
			hud.toast(tr("ZONE_" + now), UiKit.TEXT, "zone:" + now)
		if not now.is_empty():
			GameState.save.flags["visited_" + now] = true
		zone_id = now
		shop_panel.zone_id = now
		book_panel.zone_id = now
		technique_panel.zone_id = now
		session.set_pity_floor(_pity(now))
	_fit_technique()
	_zone_known = true


## Elindeki teknik bu bölgede avlanılmıyorsa (sinek dere ağzı dışında; buz yalnızca Buz Gölü'nde, orada
## yalnızca buz) olta boşken şamandıraya (donmuş gölde buza: _fallback_technique) dönülür (bölgenin adından sonra bildirim; oturumun başında sessizce) ve teknik hatırlanır:
## avlanıldığı bölgeye dönünce kendiliğinden yeniden ele geçer (oyuncu bu arada başka teknik
## seçmediyse). Dere ağzının kıyı şeridi dar: sınırda gidip gelen balıkçı sineği yitirmez. Her kare.
func _fit_technique() -> void:
	if session.state != FishingSession.State.IDLE:
		return
	var db := GameState.db
	var save := GameState.save
	var fallback := _fallback_technique()
	# Oyuncu burada başka bir teknik seçtiyse bırakılan unutulur (göl değişince elindeki teknik orada
	# avlanılmaz: bırakılan kalır, ana göle dönünce geri gelir).
	if save.technique != fallback and not _held_technique.is_empty() \
			and Economy.technique_allowed(db, spot_id, zone_id, save.technique):
		_hold("")
	if not _held_technique.is_empty() and Economy.technique_allowed(db, spot_id, zone_id, _held_technique) \
			and Economy.technique_ready(db, save, _held_technique):
		save.technique = _held_technique
		_hold("")
		_use_technique_gear()
		if _zone_known:
			hud.toast_later(tr("UI_TECH_" + save.technique), UiKit.TEXT, "", "tech_" + save.technique, "technique")
		return
	if Economy.technique_allowed(db, spot_id, zone_id, save.technique):
		return
	_hold(save.technique)
	save.technique = fallback
	_use_technique_gear()
	if _zone_known:
		hud.toast_later(tr("UI_TECH_ICE_ONLY" if on_ice else "UI_TECH_FLY_ONLY"), UiKit.ACCENT, "", "tech_" + fallback,
				"technique")


## Elindeki teknik burada avlanılmıyorsa geçilen teknik: şamandıra; donmuş gölde gölün ilk hazır tekniği (buz).
func _fallback_technique() -> String:
	return Economy.fallback_technique(GameState.db, GameState.save, spot_id, zone_id)


## Bırakılan teknik (boşsa unutulur); kayıtta da tutulur.
func _hold(technique: String) -> void:
	_held_technique = technique
	if technique.is_empty():
		GameState.save.flags.erase(HELD_FLAG)
	else:
		GameState.save.flags[HELD_FLAG] = technique


## Elindeki tekniğin (save.technique) takımı oturuma geçer; şans garantisi o tekniğe göre.
func _use_technique_gear() -> void:
	_technique_pity(GameState.save.technique)
	session.set_gear(_gear())


func _present(delta: float) -> void:
	_follow_zone()
	_sync_technique()
	_update_cat()
	var reel := session.reel
	var fighting := session.state == FishingSession.State.FIGHTING and reel != null
	shadows.sync(session.sim, angler.pos2(), fighting and reel.thrashing(), delta)
	if fighting:
		var fp := session.fight_point()
		bobber.fight_point = Vector3(fp.x, 0.0, fp.y)
	# Buzda jig yukarı çekilirken yem gibi: misina gergin, makara tıkırdar, balıkçı kamışı kaldırır.
	var lure_reeling := _present_lure(delta) or _present_jig(delta)
	_present_fly(delta)
	if on_ice:
		_present_ice()
	var on_stand := _present_bottom()
	var show_line := session.line_out() or bobber.look == Bobber.Look.RETURNING
	line.visible = show_line and bobber.visible
	if line.visible:
		match session.state:
			FishingSession.State.CASTING:
				line.sag = 0.08
			FishingSession.State.FIGHTING:
				line.sag = 0.03
			_:
				# Çekilen yemde misina gergin; dipte uzun misina sehpadan kurşuna gerili.
				if lure_reeling:
					line.sag = 0.05
				elif bobber.kind == "sinker":
					line.sag = 0.1
				elif bobber.kind == "fly":
					line.sag = 0.22
				elif bobber.kind == "jig":
					line.sag = 0.03
				else:
					line.sag = 0.25 if bobber.kind == "lure" else 0.35
		line.shake = 0.0
		if fighting:
			line.shake = clampf(reel.tension, 0.0, 1.3) * (1.6 if reel.thrashing() else 0.6)
		elif on_stand and session.state == FishingSession.State.BITING:
			# Koşu: misina akar ve titrer.
			line.shake = 0.8
	var tension := reel.tension if fighting else 0.0
	angler.tension = tension
	# Dede olta sudayken şamandırayı izler (efsanevi gölgeyi haber verdiyse önce ona bakar); Nine
	# yaklaşan balıkçıya bakar. Filmde haber yok (arayüz gizli: söz ve bildirim kaybolurdu); sıradaki
	# bildirimler film bitince çıkar.
	if _film == null:
		_notice_legends(delta)
	else:
		hud.hold_toasts(TOAST_AFTER_PANEL)
	elder.has_focus = session.line_out() and bobber.visible
	elder.focus = bobber.global_position
	if _legend_look > 0.0:
		var point := shadows.shadow_point(_legend_id)
		if point != Vector3.INF:
			elder.focus = point
			elder.has_focus = true
	nine.watch(angler.global_position + Vector3(0.0, 1.1, 0.0))
	# Köylünün sözü kart açıkken saymaz (ipucu çubuğu kartın altında gizli).
	if not _card_up():
		_line_time = maxf(0.0, _line_time - delta)
	if _bait_out and _line_time <= 0.0 and session.state == FishingSession.State.IDLE and not _card_up() and _film == null:
		_bait_out = false
		_say("UI_DEDE_BAIT_OUT")
	# Final hazır oldu (son parça, mektup ya da hamur): Dede'nin sözü sıraya.
	if not _world_line_due and Secret.keeper_night(GameState.save) and not GameState.save.flags.has(FINAL_TOLD_FLAG):
		_world_line_due = true
	# Saate bağlı sözler (fener, vaktin ve havanın ilk sözü) sırayla: olta boşta, kart yokken, başka söz bitince.
	if _world_line_due and _line_time <= 0.0 and session.state == FishingSession.State.IDLE and not _card_up() \
			and _film == null:
		_world_line_due = _world_line()
	match session.state:
		FishingSession.State.FIGHTING:
			angler.pose = "reel"
		FishingSession.State.CASTING, FishingSession.State.WAITING, FishingSession.State.NIBBLING, \
				FishingSession.State.BITING, FishingSession.State.FOLLOWING:
			# Dipte kamış sehpada: balıkçının eli boş.
			angler.pose = "free" if on_stand else ("reel" if lure_reeling else "hold")
		_:
			# Buzda delerken burgunun kolunu çevirir (olta elde değil).
			angler.pose = "reel" if _drilling > 0.0 else "free"
	if on_ice:
		angler.rod_hidden = _drilling > 0.0
	if lure_reeling:
		# Yem çekilirken makaranın tıkırtısı (çekişmedekinden kısık ve pes).
		Sounds.set_loop("reel", true, -4.0, 0.8)
	elif on_stand and session.state == FishingSession.State.BITING:
		# Dipte koşu: misina makaradan akar (hızlı tıkırtı, zilin altında).
		Sounds.set_loop("reel", true, -6.0, 1.7)
	else:
		Sounds.set_loop("reel", fighting and reel.holding, 0.0, 0.9 + 0.3 * tension)
	# Burgu buzu oyar: kazıma hırıltısı ve kırıntının çıtırtısı (titreşim tıkırtısı _tend_drill'de).
	Sounds.set_loop("drill", _drilling > 0.0)
	Sounds.set_loop("strain", fighting and reel.in_red)
	# Arayüz.
	hud.set_action(_action_kind())
	hud.tension_bar.visible = fighting
	hud.set_fighting(fighting)
	hud.set_line_out(session.line_out())
	# Saat çipi ve kova yalnızca olta boşken ve kartsız kısa yakalamada dokunuş alır (geri sararken oraya
	# dokunuş atış olarak saklansın; balık eldeyken kovaya dokunan atış değil kova ister).
	hud.set_idle_touch((session.state == FishingSession.State.IDLE or _quick_catch_up()) and not _card_up())
	hud.set_catch_choice(_quick_catch_up() and _quick_choice)
	if fighting:
		hud.tension_bar.tension = reel.tension
		hud.tension_bar.limit = session.rules.limit
		hud.tension_bar.strain = reel.strain()
		hud.tension_bar.warn = reel.thrashing()
		hud.tension_bar.red = reel.in_red
		hud.tension_bar.distance = reel.distance
	# Filmde ipucu ve ilk gölgenin halkası yok (film bitince başlar).
	if _film == null:
		_update_hint()
		_first_cue(delta)
	input.walking_allowed = session.state == FishingSession.State.IDLE and not _card_up() and not in_boat \
			and _drilling <= 0.0
	# Yürünemezken (kart, yakalama, geri sarma) halka soluk: görünür kalır, düğmeler zıplamasın.
	hud.joystick.dimmed = not input.walking_allowed
	# Yürürken adım sesi.
	if angler.is_walking():
		_step_clock += delta
		if _step_clock >= STEP_SOUND_EVERY:
			_step_clock = 0.0
			Sounds.play("step")
	# Kamera: olta sudayken eğilir ve balıkçı ile şamandıranın ortasına bakar; çekişmede yakınlaşır.
	# Filmde kamerayı film sürer.
	if _film != null:
		_film.update(delta)
		return
	if bot_camera:
		return
	# Çaydan sonra kısa yakın çekim: balıkçı yürür, atar, sandala biner ya da elde balık gösterilirse biter.
	if _tea_shot > 0.0:
		_tea_shot = maxf(0.0, _tea_shot - delta)
		if session.state != FishingSession.State.IDLE or angler.is_walking() or in_boat or catch_fx.is_showing():
			_tea_shot = 0.0
	camera.target = _focus()
	var line_view := session.line_out() or session.state == FishingSession.State.LOST
	var far := _far_frame()
	var pitch := FollowCamera.PITCH
	if far.x >= 0.0:
		pitch = _far_pitch()
	elif line_view:
		pitch = LINE_PITCH
	camera.pitch = lerpf(camera.pitch, pitch, minf(1.0, delta * 2.5))
	var zoom := 1.0
	if far.x >= 0.0:
		zoom = far.y
	elif fighting:
		zoom = FIGHT_ZOOM
	elif catch_fx.is_showing():
		zoom = SHOW_ZOOM
	elif _tea_shot > 0.0:
		zoom = TEA_ZOOM
	camera.zoom = lerpf(camera.zoom, zoom, minf(1.0, delta * 2.5))


## Yapay yem suda: oturumun yerinde (basılıyken balıkçıya gelir); oynarken arkasında iz halkaları
## (üst üste binince V biçimli iz), bırakınca batar. Yem çekiliyorsa true.
func _present_lure(delta: float) -> bool:
	if bobber.kind != "lure" or bobber.look != Bobber.Look.FLOATING:
		return false
	bobber.drag_to(Vector3(session.bobber.x, 0.0, session.bobber.y))
	var moving := session.holding and session.state in [FishingSession.State.WAITING, FishingSession.State.FOLLOWING]
	bobber.sink = move_toward(bobber.sink, 0.0 if moving else 1.0, delta * (5.0 if moving else 1.2))
	if moving:
		_wake_clock += delta
		if _wake_clock >= WAKE_EVERY:
			_wake_clock = 0.0
			ripples.spawn(session.bobber, 0.28, 0.6, Color(1, 1, 1, 0.5), 0.12)
	return moving


# --- Buz tekniği (Buz Gölü, B3) -------------------------------------------------------

## Oturumun açık delikleri (elindeki teknik buz değilse null).
func _ice_holes() -> IceHoles:
	var ice := session.technique as IceTechnique
	return ice.holes if ice != null else null


## Buza dokunuş. Bir deliğe dokunulduysa yem o deliğe iner (uzaktaysa önce yanına yürünür); delik açılabilen
## yerse balıkçı yanına yürür ve burguyla deler (sonra yem kendiliğinden iner); sığ suda ya da kıyıya yakın (buz
## orada kalın) yalnızca oraya yürünür.
func _ice_tap(p: Vector2) -> void:
	var holes := _ice_holes()
	if holes == null or _drilling > 0.0:
		return
	var k := holes.hit(p)
	if k >= 0:
		var hole := holes.points[k]
		if angler.pos2().distance_to(hole) <= holes.reach_m:
			_try_cast(hole)
		else:
			_drop_target = hole
			_walk_route(IceHoles.stand_for(lake, hole, angler.pos2(), holes.offset_m))
		return
	if holes.reason(lake, p).is_empty():
		if angler.pos2().distance_to(p) <= holes.offset_m + DRILL_REACH:
			_start_drill(p)
		else:
			_drill_target = p
			_walk_route(IceHoles.stand_for(lake, p, angler.pos2(), holes.offset_m))
		return
	if lake.is_water(p):
		hud.toast(tr("UI_ICE_THICK"), UiKit.MUTED)
	_walk_route(p)


## Yürüyüş bitti: bekleyen delik açılır ya da yem bekleyen deliğe iner (balıkçı oraya varamadıysa unutulur).
func _check_pending_ice() -> void:
	if session.state != FishingSession.State.IDLE or angler.is_walking() or _drilling > 0.0:
		return
	var holes := _ice_holes()
	if Dice.is_point(_drill_target):
		var p := _drill_target
		_drill_target = Dice.NO_POINT
		_start_drill(p)
	elif Dice.is_point(_drop_target):
		var hole := _drop_target
		_drop_target = Dice.NO_POINT
		if holes != null and angler.pos2().distance_to(hole) <= holes.reach_m:
			_try_cast(hole)


## Burgu p'de delmeye başlar (balıkçı yanındaysa ve orası delinebiliyorsa): balıkçı deliğe döner, olta elden
## kalkar, burgu döner ve buza gömülür, kırıntı saçılır (IceHoles.drill_steps).
func _start_drill(p: Vector2) -> void:
	var holes := _ice_holes()
	if holes == null or angler.pos2().distance_to(p) > holes.offset_m + DRILL_REACH or not holes.reason(lake, p).is_empty():
		return
	angler.stop()
	angler.face(p - angler.pos2())
	_drill_hole = p
	_drilling = float(holes.drill_steps) / FishingRules.HZ
	_drill_tick = 0.0
	ice_drill.start(Vector3(p.x, 0.0, p.y), _drilling)
	Sounds.play("snag", -6.0, 0.6)
	Sounds.haptic(20)


## Delme sürer (oyun saatiyle; panel açıkken durur): titreşim tıkırtısı; bitince delik açılır (dördüncüsü en eskisini
## dondurur), deliğin suyunda halka, yem kendiliğinden iner.
func _tend_drill(delta: float) -> void:
	if _drilling <= 0.0:
		return
	_drilling -= delta
	_drill_tick += delta
	if _drill_tick >= DRILL_TICK:
		_drill_tick = 0.0
		Sounds.haptic(6)
	if _drilling > 0.0:
		return
	_drilling = 0.0
	var holes := _ice_holes()
	if holes == null:
		return
	var frozen := holes.drill(_drill_hole)
	ice_marks.sync(holes.points)
	ripples.holes = holes.points
	ripples.spawn(_drill_hole, 0.2, 0.6)
	Sounds.play("plop", -2.0, 1.25)
	Sounds.haptic(25)
	if Dice.is_point(frozen):
		hud.toast(tr("UI_ICE_FROZE"), UiKit.MUTED)
	_try_cast(_drill_hole)


## Buzda yem inemiyor, delik de açılamıyor (önü sığ ya da kıyı): hata sesi ve neden.
func _refuse_ice() -> void:
	Sounds.play("error")
	Sounds.haptic(30)
	hud.toast(tr("UI_ICE_THICK"), UiKit.MUTED)


## Jig delikte: oynarken (çekilirken ya da süzülürken) deliğin suyunda parıltı çakar, durunca söner. Jig yukarı
## çekiliyorsa true (misina gergin, makara tıkırdar, balıkçı kamışı kaldırır).
func _present_jig(delta: float) -> bool:
	if bobber.kind != "jig" or bobber.look != Bobber.Look.FLOATING:
		return false
	var ice := session.technique as IceTechnique
	if ice == null:
		return false
	var moving := session.state == FishingSession.State.WAITING and ice.moving()
	bobber.sink = move_toward(bobber.sink, 0.0 if moving else 1.0, delta * (6.0 if moving else 2.0))
	return moving and session.holding


## Buzun her karesi: deliklerin görünüşü ve halkaların delikleri kayda (oturumun teknik nesnesi) uyar; yem delikteyken
## sonar yemin derinliğini, dibi ve gelen balığı gösterir.
func _present_ice() -> void:
	var holes := _ice_holes()
	var points: Array[Vector2] = holes.points if holes != null else ([] as Array[Vector2])
	ice_marks.sync(points)
	ripples.holes = points
	var ice := session.technique as IceTechnique
	var on := ice != null and bobber.kind == "jig" and bobber.look in [Bobber.Look.FLOATING, Bobber.Look.UNDER] \
			and session.state in [FishingSession.State.WAITING, FishingSession.State.NIBBLING, FishingSession.State.BITING]
	hud.sonar.visible = on
	if not on:
		return
	hud.sonar.bottom = lake.depth_at(session.bobber)
	hud.sonar.depth = ice.depth
	var near := 1.0
	if session.state == FishingSession.State.WAITING:
		var fish := session.sim.approacher
		near = 0.0 if fish == null else clampf(1.0 - fish.pos.distance_to(session.bobber) / SONAR_RANGE, 0.0, 1.0)
	hud.sonar.fish = near
	hud.sonar.biting = session.state == FishingSession.State.BITING


## Sinek suda: oturumun yerinde (akıntıyla sürüklenir), arkasında seyrek, küçük iz halkaları.
func _present_fly(delta: float) -> void:
	if bobber.kind != "fly" or bobber.look != Bobber.Look.FLOATING:
		return
	bobber.drag_to(Vector3(session.bobber.x, 0.0, session.bobber.y))
	_wake_clock += delta
	if _wake_clock >= FLY_TRAIL_EVERY:
		_wake_clock = 0.0
		ripples.spawn(session.bobber, 0.18, 0.5, Color(1, 1, 1, 0.4), 0.08)


## Çekişmede çırpınan balık sıçrayan türdense (fish.json fight.jumps) sudan sıçrar: balıkçıdan uzağa,
## orası su değilse (dar dere) suya düşen en yakın yöne, hiçbiri değilse yerinde. Sıçradıysa true.
func _jump_if_trout() -> bool:
	var fish := session.hooked
	# Buzun altındaki balık sıçrayamaz.
	if on_ice or fish == null or session.state != FishingSession.State.FIGHTING or fish_jump.is_jumping():
		return false
	var def := GameState.db.fish_by_id(fish.fish_id)
	if not bool((def["fight"] as Dictionary).get("jumps", false)):
		return false
	var at := session.fight_point()
	var reach := FishJump.reach_for(fish.size_cm)
	var away := (at - angler.pos2()).normalized()
	var heading := Vector2.ZERO
	for k in 7:
		var dir := away.rotated(deg_to_rad(45.0 * ((k + 1) >> 1)) * (1.0 if k % 2 == 1 else -1.0))
		if lake.is_water(at + dir * reach) and not lake.on_dock(at + dir * reach):
			heading = dir
			break
	return fish_jump.jump(def, fish.size_cm, at, heading)


## Dip: kurşun suya düşünce kamış sehpaya konur (balıkçının yanında, atış yönüne bakar); koklamada
## zil tek tük çalar (sniff olayı), koşuda durmadan çalar ve 2B zil işareti çıkar. Kamış
## sehpadaysa true.
func _present_bottom() -> bool:
	var on := session.technique.id == "bottom" and session.state in [FishingSession.State.WAITING,
			FishingSession.State.NIBBLING, FishingSession.State.BITING]
	if on != angler.rod_on_stand:
		angler.rod_on_stand = on
		if on:
			stand.place(angler.global_position, session.bobber - angler.pos2(), _stand_room,
					RodStand.BOAT_SIDE if in_boat else RodStand.SIDE)
			stand.position.y = scene.stand_height(Vector2(stand.position.x, stand.position.z))
		stand.show_stand(on)
	var running := on and session.state == FishingSession.State.BITING
	stand.set_running(running)
	Sounds.set_loop("bell_run", running)
	return on


## Sehpa burada durabilir mi: karada ya da iskelede (sandalda balıkçının yanı: küpeşte).
func _stand_room(p: Vector2) -> bool:
	return in_boat or lake.is_walkable(p)


## Elindeki kamış kuşanılan kamış ve makaranın görünüşünde (dükkânda yenisi alınınca, kuşanılınca;
## dipte sehpadaki kamış da). Oturumun tekniği değiştiyse (Takım Çantası, ilk kamış) suya atılan
## takımın görünüşü ve teknik düğmesinin ikonu da. Takım suda ya da dönerken beklenir. Yeni bir
## tekniğe ilk geçişte Dede nasıl oynandığını söyler (ilk atışlarda ipuçları da: TechniqueHints).
func _sync_technique() -> void:
	if bobber.look != Bobber.Look.HIDDEN:
		return
	var technique := session.technique.id
	var db := GameState.db
	var save := GameState.save
	var rod_id := Economy.equipped(db, save, "rod", technique)
	var reel_id := Economy.equipped(db, save, "reel", technique)
	# Olta kaplaması (kıyafet) da görünüşün parçası: dolaptan değişince sehpadaki kamış da.
	var look := "%s|%s|%s|%s" % [technique, rod_id, reel_id, Outfits.equipped(db, save, "rod")]
	if look != _shown_look:
		_shown_look = look
		angler.set_rod(technique, rod_id, reel_id)
		if technique == "bottom":
			stand.set_rod(rod_id, reel_id, angler.rod_skin())
	if technique == _shown_technique:
		return
	_shown_technique = technique
	bobber.set_kind(Bobber.kind_for(technique))
	hud.set_technique(technique)
	var intro := "told_tech_" + technique
	if technique != "float" and not GameState.save.flags.has(intro):
		GameState.save.flags[intro] = true
		_say("UI_DEDE_TECH_FIRST_" + technique)
		_line_time = ADVICE_TIME


## Yakalanan balığın gösterildiği yer: balıkçının önünde, kameraya doğru uzatılmış ve göğüs
## hizasında. Yukarıdan bakan kamerada şapkanın kenarı (~0,5 m) altında kalmasın; ekranda
## iskelenin açık tahtasının önünde görünür.
func _show_point() -> Vector3:
	var toward := Vector3(sin(FollowCamera.YAW), 0.0, cos(FollowCamera.YAW))
	return angler.global_position + toward * SHOW_REACH + Vector3(0.0, 1.0, 0.0)


func _focus() -> Vector3:
	var a := angler.position + Vector3(0, 0.6, 0)
	if _tea_shot > 0.0:
		# Çay: Dede ile balıkçının arasında, Dede'ye yakın.
		return (elder.global_position + Vector3(0, 0.6, 0)).lerp(a, 0.3)
	if catch_fx.is_showing():
		return _show_point() + Vector3(0, -0.2, 0)
	if session.line_out() or session.state == FishingSession.State.LOST:
		var p := _line_point()
		var far := _far_frame()
		return a.lerp(Vector3(p.x, 0.0, p.y), far.x if far.x >= 0.0 else FOCUS_SHARE)
	return a


## Kameranın baktığı takım: çekişmede balık; kaçtıktan sonra geri dönen takımın görünen yeri (balık
## çekişmede kaçtıysa oturumun takımı eski atış noktasında kalır); yoksa oturumun takımı.
func _line_point() -> Vector2:
	match session.state:
		FishingSession.State.FIGHTING:
			return session.fight_point()
		FishingSession.State.LOST:
			return Vector2(bobber.position.x, bobber.position.z)
	return session.bobber


## Uzağa atılan teknikte (dip, sinek) olta suda: kameranın çerçevesi (odağın balıkçıyla takım
## arasındaki yoldaki payı, zoom; eğim _far_pitch). Takım (ya da çekişmedeki balık) uzaktaysa kamera
## uzaklaşır, balıkçı ipucu çubuğunun üstünde kalır; yakınsa eskisi gibi. Başka teknikte ya da olta
## suda değilse (-1, 1).
func _far_frame() -> Vector2:
	var technique := session.technique.id
	if not technique in ["bottom", "fly"] or not (session.line_out() or session.state == FishingSession.State.LOST):
		return Vector2(-1.0, 1.0)
	var fighting := session.state == FishingSession.State.FIGHTING
	var base := FIGHT_ZOOM if fighting else 1.0
	var ahead := (_line_point() - angler.pos2()).dot(FollowCamera.screen_up())
	if ahead < 1.0:
		return Vector2(FOCUS_SHARE, base)
	var max_zoom := maxf(base, FAR_MAX_ZOOM if technique == "bottom" else FLY_MAX_ZOOM)
	var view := FollowCamera.fit(ahead, _far_pitch(), FOCUS_SHARE, base, max_zoom, FAR_LOW, FAR_HIGH)
	return Vector2(view.x / ahead, view.y)


## Uzağa atılan teknikte kameranın eğimi: dipte yatık (FAR_PITCH), sinekte şamandıranınki gibi.
func _far_pitch() -> float:
	return FAR_PITCH if session.technique.id == "bottom" else LINE_PITCH


## Efsanevi (ve üstü) bir gölge yaklaşınca Dede bir kez haber verir: sözü, kısa ezgi, titreşim ve
## o gölgeye bakışı. Çekişmede ve kart açıkken söylemez (sırası gelince söyler).
func _notice_legends(delta: float) -> void:
	_legend_look = maxf(0.0, _legend_look - delta)
	if card.visible or session.state == FishingSession.State.FIGHTING:
		return
	var legendary := GameState.db.rarity_index("legendary")
	for s in session.sim.shadows:
		if s.rarity < legendary or s.summoned or _announced.has(s.id) or s.mode == FishShadow.Mode.FLEE:
			continue
		if s.pos.distance_to(angler.pos2()) > LEGEND_NOTICE_M:
			continue
		_announced[s.id] = true
		_legend_id = s.id
		_legend_look = LEGEND_LOOK_TIME
		_say("UI_DEDE_LEGEND_NEAR")
		Sounds.play("sting")
		Sounds.haptic(30)
		return


## İlk av gölgesi, ilk atışa kadar arada bir halkayla gösterilir.
func _first_cue(delta: float) -> void:
	if GameState.save.catches > 0 or GameState.save.casts > 0 or session.state != FishingSession.State.IDLE:
		return
	_cue_clock += delta
	if _cue_clock < FIRST_CUE_EVERY:
		return
	_cue_clock = 0.0
	for s in session.sim.shadows:
		if s.scripted:
			ripples.spawn(s.pos, 1.0, 1.3, Color(1.0, 0.97, 0.75, 0.75), 0.08)


func _update_hint() -> void:
	var key := _hint_key()
	var spoken := _line_time > 0.0 and key == _line
	var speaker := _line_speaker if spoken else "dede"
	if key != _hint_shown:
		_hint_shown = key
		# Yeni bir söz: konuşan konuşur (balon, baş sallama, oyuncuya bakış). Nine'nin selamı
		# dokunuşta söylenir (_on_shop).
		if not key.is_empty() and speaker == "dede":
			elder.say()
	var args: Array = []
	if spoken:
		args = _line_args_fn.call() if _line_args_fn.is_valid() else _line_args
	hud.show_hint(key, speaker, args)


## Gösterilecek ipucu: önce Dede'nin öğüdü ya da Nine'nin sözü (onlara dokununca), sonra ilk 3
## balığa kadar oyunun durumuna göre ipucu; yeni bir teknikte ilk atışlarda o tekniğin ipuçları
## (TechniqueHints). Kart açıkken ipucu yok.
func _hint_key() -> String:
	if card.visible:
		return ""
	# Gölün Bekçisi dalıyor (ya da dalacak): bırak! Dede'nin sözünden önce.
	if session.reel != null and session.reel.diving():
		return "UI_HINT_BOSS_DIVE" if boss.fighting() else "UI_HINT_KEEPER_DIVE"
	if _line_time > 0.0:
		return _line
	var technique := session.technique.id
	if technique != "float":
		if not TechniqueHints.active(GameState.save, technique):
			return ""
		var key := TechniqueHints.key(technique, session.state)
		# Fazla iri balıkta "basılı tut" misinayı koparır.
		if key == "UI_HINT_REEL" and session.too_big > 0:
			key = "UI_HINT_TOO_BIG"
		if not key.is_empty():
			return key
		return "" if _hint_shown == _line else _hint_shown
	if GameState.save.catches >= HINT_CATCHES:
		return ""
	match session.state:
		FishingSession.State.IDLE:
			return "UI_HINT_FIRST_SHADOW" if GameState.save.catches == 0 else "UI_HINT_CAST"
		FishingSession.State.CASTING, FishingSession.State.WAITING:
			return "UI_HINT_COMING" if session.sim.approacher != null else "UI_HINT_WAIT"
		FishingSession.State.NIBBLING:
			return "UI_HINT_NIBBLE"
		FishingSession.State.BITING:
			return "UI_HINT_BITE"
		FishingSession.State.FIGHTING:
			# Fazla iri balıkta "basılı tut" misinayı koparır.
			return "UI_HINT_TOO_BIG" if session.too_big > 0 else "UI_HINT_REEL"
	# Kayıp, yakalama, geri sarma: önceki ipucu kalır (süresi biten öğüt söner).
	return "" if _hint_shown == _line else _hint_shown


# --- Dede ------------------------------------------------------------------------

## Dede iskelenin +x kenarında oturur (bacakları suya sarkar); balıkçı onun içinden geçmez.
func _seat_elder() -> void:
	var spot := GameState.db.spot(spot_id)
	var seat: Vector2 = spot["elder"]
	if Dice.is_point(seat):
		# Buz Gölü: Dede ters çevrilmiş bir kovanın üstünde oturur (çayı buzun üstünde); yanında feneri ve kızağı.
		scene.build_ice_camp(seat, spot["elder_face"], ICE_SEAT)
		elder.seat(seat, spot["elder_face"], ICE_SEAT, 0.0)
		return
	var dock := lake.dock
	var edge := Vector2(dock.end.x, dock.position.y + ELDER_ALONG)
	elder.seat(edge, Vector2(1.0, 0.0).rotated(ELDER_TURN), LakeScene.DOCK_HEIGHT + 0.04)


## Nine'nin dükkânı iskelenin kara ucunun solunda; Nine tezgâhın arkasında. Döşeme, altındaki
## zeminin en yüksek yerine oturur (eğimli kıyıda etek boşluğu örter). Balıkçı Dede'nin,
## dükkânın ve Nine'nin içinden geçmez.
func _place_shop() -> void:
	if on_ice:
		# Buz Gölü'nde dükkân yok: yalnızca Dede engel; kıyı yolu buzun üstünden de geçer.
		var only: Array[Vector3] = [elder.blocker()]
		only.append_array(scene.camp_blockers())
		angler.blockers = only
		path = ShorePath.new(lake, lake.world_rect if lake.world_band != INF else Rect2())
		var obstacles := only.duplicate()
		obstacles.append_array(scene.blockers())
		path.set_obstacles(obstacles)
		angler.can_step = func(a: Vector2, b: Vector2) -> bool: return not path.crosses_closed_gate(a, b)
		_update_gates()
		return
	var front := ShopStall.front_for(lake.dock)
	var facing := ShopStall.facing_dir()
	var side := Vector2(facing.y, -facing.x)
	var floor_y := 0.0
	for u: float in [-0.5, 0.0, 0.5]:
		for v: float in [0.0, 0.5, 1.0]:
			var p := front + side * u * ShopStall.WIDTH - facing * v * ShopStall.DEPTH
			floor_y = maxf(floor_y, scene.ground_height(p))
	shop.build(Vector3(front.x, floor_y, front.y), facing, scene.ground_height)
	nine.stand(shop.keeper_spot(), shop.facing())
	var blockers: Array[Vector3] = [elder.blocker()]
	blockers.append_array(shop.blockers())
	angler.blockers = blockers
	# Kıyı yolu: Dede, dükkân, kamp ve büyük süsler geçilmez.
	path = ShorePath.new(lake, lake.world_rect if lake.world_band != INF else Rect2())
	var obstacles := blockers.duplicate()
	obstacles.append_array(scene.blockers())
	path.set_obstacles(obstacles)
	angler.can_step = func(a: Vector2, b: Vector2) -> bool: return not path.crosses_closed_gate(a, b)
	_update_gates()


## Balık göle bırakıldı: defterde bırakılan sayısı, göl sevgisi ve sayaç. Sevginin seviyesi
## değişirse oranlar yenilenir (Nadir+ payı). Dede'nin bırakma isteğine sayılır. Biten istek rütbe atlatıp
## Dede'ye bir haber söylettiyse true.
func _release_fish(fish_id: String) -> bool:
	_after_love(WorldState.release(GameState.db, GameState.save, fish_id, on_ice))
	return _after_rank(_note_request({ "type": "release" }))


## Göl sevgisi arttı (balık bırakıldı, çöp toplandı): oranlar sevgi seviyesiyle yenilenir; seviye atladıysa
## göl güzelleşir (kare sonunda bir kez: HEPSİNİ BIRAK birkaç seviye atlatabilir), kalp ikonuyla bildirim,
## ses ve titreşim (bildirim sırası: panel ya da kart kapanınca; sırada yalnızca son seviyenin bildirimi),
## Dede'nin sözü (LOVE_LINES seviyelerinde; olta boşa dönünce: _world_line).
func _after_love(result: Dictionary) -> void:
	world_clock.refresh(GameState.save)
	var level := int(result.get("new_level", 1))
	if level <= int(result.get("old_level", 1)):
		return
	if not _love_scene_due:
		_love_scene_due = true
		_sync_love_scene.call_deferred()
	hud.toast_later(tr("UI_LOVE_UP") % level, UiKit.ACCENT, "love_up", "love", "love")
	_world_line_due = true


## Gölün görünüşü kaydın sevgi seviyesiyle (LakeScene.set_love: bitkiler, berrak su); ilk bitiş filmi görüldüyse
## en üst seviyede (filmde göl çiçek açtı; Bekçi'nin kartı açıkken değil).
func _sync_love_scene() -> void:
	_love_scene_due = false
	var rules := GameState.db.rules
	var top := LakeLove.max_level(rules)
	var bloomed := GameState.save.flags.has(Story.ENDING_FLAG)
	scene.set_love(top if bloomed else LakeLove.level(rules, GameState.save.love), top)


## Çöp çıktı (dipte balığın yanında ya da tuzakta): göl sevgisi ve sayaçlar (kovaya girmez, para vermez),
## eşyanın resmiyle bildirim, ses ve titreşim (sırada: balığın etiketi sönünce), sonra seviye atladıysa
## sevginin bildirimi; Dede her eşyanın ilk gelişinde konuşur (olta boşa dönünce: _world_line). Çöp isteği
## bitip rütbe atlatarak Dede'ye bir haber söylettiyse true (çağıranın sözü onu ezmesin).
func _find_trash(item: String) -> bool:
	var save := GameState.save
	var result := Trash.collect(GameState.db.rules, save, item)
	hud.toast_later(tr("UI_TRASH_FOUND") % [tr("ITEM_" + item), int(result["love"])], UiKit.ACCENT, "trash",
			"item:" + item)
	_after_love(result)
	if not save.flags.has(TRASH_FLAG % item):
		_world_line_due = true
	var news := _after_rank(_note_request({ "type": "trash" }))
	GameState.save_game()
	return news


## Kova panelinde BIRAK: o türün en ucuz (eşitse en küçük) balığı göle döner (göl sevgisi), su sesi ve titreşim;
## panel yenilenir (sevgi çubuğu dolar).
func _on_bucket_release(fish_id: String) -> void:
	var save := GameState.save
	if Bucket.take(save, fish_id, GameState.db).is_empty():
		return
	_release_fish(fish_id)
	GameState.save_game()
	_refresh_status()
	Sounds.play("splash")
	Sounds.haptic(15)
	bucket_panel.refresh()


## Kova panelinde HEPSİNİ BIRAK (onaylı): bütün balıklar göle döner.
func _on_bucket_release_all() -> void:
	var save := GameState.save
	if save.bucket.is_empty():
		return
	while not save.bucket.is_empty():
		var entry: Dictionary = save.bucket.pop_back()
		_release_fish(str(entry["fish"]))
	GameState.save_game()
	_refresh_status()
	Sounds.play("splash")
	Sounds.haptic(30)
	bucket_panel.refresh()


## Yeni tür (ya da rekor, nadir) kartında "Göle bırak": az önce kovaya giren balık göle döner (önce bırakmanın
## bildirimi, sonra seviye atladıysa sevginin).
func _on_card_release(fish_id: String) -> void:
	# Kartın gösterdiği balık (tuzakta en iri kerevit; kovaya ondan sonra girenler de var).
	if Bucket.take_last(GameState.save, fish_id, int(_card_info.get("size_cm", -1))).is_empty():
		return
	hud.toast_later(tr("UI_RELEASED") % tr("FISH_" + fish_id), UiKit.ACCENT, "splash", "release")
	_release_fish(fish_id)
	GameState.save_game()
	_refresh_status()


## Sol üstteki para, kova ve rütbe; harita düğmesi ilk balıktan sonra (bölgeli gölde; Buz Gölü'nde hep: dönüş haritadan).
func _refresh_status() -> void:
	var db := GameState.db
	var save := GameState.save
	hud.set_status(save.coins, save.bucket.size(), Bucket.capacity(db, save), Rank.rank(db, save),
			Rank.progress(db, save))
	hud.map_allowed = on_ice or (save.catches > 0 and db.zones_of(spot_id).size() > 1)
	hud.technique_allowed = _other_technique_open()
	# Kova artık dolu değil (balık bırakıldı, satıldı): Dede'nin "kovan doldu" sözü biter (ipucu çubuğu
	# panel kapanınca eski sözü göstermesin).
	if _line_time > 0.0 and _line in BUCKET_LINES and not Bucket.is_full(db, save):
		_line_time = 0.0
	_sync_request_badge()


## Rütbesi gelmiş ama haber verilmemiş teknik (rütbe atladı ya da eski kayıt): adı ikonuyla, Dede
## söyler, teknik düğmesi nabız gibi atar. Her teknik bir kez (flags["told_open_<teknik>"]); kamışı
## zaten alınmışsa haber verilmez. Kerevit tuzağı da (flags["told_open_trap"]; tuzağı varsa haber
## verilmez; Dede'nin sözü flags["told_trap_line"]). Haber verildiyse true.
func _announce_techniques(quiet_trap: bool = false) -> bool:
	var db := GameState.db
	var save := GameState.save
	var rank := Rank.rank(db, save)
	var told := false
	# Ana gölün teknikleri (buz tekniğini Buz Gölü'nde Dede verir).
	for t: String in db.techniques_in(db.main_spot):
		var flag := "told_open_" + t
		if t == "float" or not db.has_technique(t) or rank < db.technique_rank(t) or save.flags.has(flag):
			continue
		save.flags[flag] = true
		if Economy.technique_ready(db, save, t):
			continue
		hud.toast_later(tr("UI_TECH_OPEN") % tr("UI_TECH_" + t), UiKit.ACCENT, "", "tech_" + t)
		# Aynı anda birden çok teknik açıldıysa (rütbeler atlandı) Dede ilkini anlatır (sözler birbirini
		# ezmesin); ötekiler bildirimde, nasıl oynandıkları ilk geçişte (UI_DEDE_TECH_FIRST_).
		if not told:
			_say("UI_DEDE_TECH_OPEN_" + t)
		hud.pulse_technique()
		told = true
	# Kerevit tuzağı (rütbe 3): bildirim ve nabız hemen; Dede'nin sözü aynı anda bir bölge (quiet_trap) ya
	# da teknik açıldıysa onları ezmez, sonraki balığa kalır (_trap_line_due).
	var trap_rank := TrapSim.rank(db)
	if trap_rank > 0 and rank >= trap_rank and not save.flags.has("told_open_trap"):
		save.flags["told_open_trap"] = true
		if TrapSim.owned(db, save) == 0:
			hud.toast_later(tr("UI_TRAP_OPEN"), UiKit.ACCENT, "", "tech_trap")
			hud.pulse_technique()
			if not quiet_trap and not told:
				_say_trap_open()
			told = true
	return told


## Dede tuzağı anlatır (bir kez).
func _say_trap_open() -> void:
	GameState.save.flags["told_trap_line"] = true
	_say("UI_DEDE_TRAP_OPEN")


## Tuzak açıldı ama Dede'nin sözü başka bir habere yenildi ve tuzak hâlâ alınmadı: sıradaki balıkta söyler.
func _trap_line_due() -> bool:
	var save := GameState.save
	return save.flags.has("told_open_trap") and not save.flags.has("told_trap_line") \
			and TrapSim.owned(GameState.db, save) == 0


## Bu gölde şamandıradan başka bir teknik açıldı mı (rütbesi geldi ya da kamışı alındı): teknik düğmesi.
## Buz Gölü'nde buz tekniği (ilk kamışı bedava: hep açık).
func _other_technique_open() -> bool:
	var db := GameState.db
	var save := GameState.save
	for t: String in db.techniques_in(spot_id):
		if t != "float" and db.has_technique(t) and (Rank.rank(db, save) >= db.technique_rank(t)
				or Economy.technique_ready(db, save, t)):
			return true
	return false


## Haritadan hızlı geçiş (docs/gdd.md §10.1): ekran kararır, balıkçı bölgenin atış noktasına geçer
## (kamera hemen gelir, gölgeler yeni yerin çevresinde doğar, bölgenin adı çıkar), ekran açılır.
func _travel(target: String) -> void:
	var db := GameState.db
	var z := db.zone(spot_id, target)
	if z.is_empty() or not Zones.unlocked(db, GameState.save, z) or session.state != FishingSession.State.IDLE:
		return
	# Sandal bölgesi: sandalla şamandıraya (sandaldaysa sıradaki şamandıraya).
	if bool(z["boat"]):
		_go_boat(_buoy + 1 if in_boat else 0)
		return
	var stands: Array[Vector2] = z["stands"]
	if stands.is_empty() or fade.busy():
		return
	var stand := stands[0]
	if not in_boat and angler.pos2().distance_to(stand) < ZonePanel.AT_STAND:
		return
	_stop_for_travel()
	fade.play(func() -> void:
		_leave_boat()
		angler.place(stand)
		var k := lake.zone_index(target)
		angler.face_now(MapView.badge_anchor(lake, k) - stand)
		# Yeni yerin gölgeleri o bölgenin şans garantisiyle doğsun.
		session.set_pity_floor(_pity(target))
		session.relocate(stand)
		_follow_zone()
		_snap_camera()
		_interstitial())


## Geçişten önce: yürüme ve bekleyen atış biter, parmaklar bırakılır; geçiş sesi ve titreşim.
func _stop_for_travel() -> void:
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	Sounds.play("travel")
	Sounds.haptic(15)


## Kamera yeni yere hemen gelir (geçişte ekran karanlıkken; çayın yakın çekimi biter).
func _snap_camera() -> void:
	_tea_shot = 0.0
	camera.pitch = FollowCamera.PITCH
	camera.zoom = 1.0
	camera.snap(_focus())


## Haritadaki işaretler: Nine'nin dükkânı, Dede, iskeledeki sandal (sandaldayken sandal iğnenin
## yerinde, işareti yok), kerevit tuzakları ve Gölün Sırrı'nın şişesi.
func _map_marks() -> Array[Dictionary]:
	if on_ice:
		var only: Array[Dictionary] = [{ "kind": "dede", "pos": Vector2(elder.global_position.x, elder.global_position.z) }]
		return only
	var front := ShopStall.front_for(lake.dock)
	var stall := front - ShopStall.facing_dir() * ShopStall.DEPTH * 0.5
	var marks: Array[Dictionary] = [
		{ "kind": "shop", "pos": stall },
		{ "kind": "dede", "pos": Vector2(elder.global_position.x, elder.global_position.z) },
	]
	if not in_boat:
		var boat := scene.boat_point()
		marks.append({ "kind": "boat", "pos": Vector2(boat.x, boat.z) })
	for t in GameState.save.traps:
		marks.append({ "kind": "trap", "pos": TrapSim.position(t) })
	if bottle.visible:
		marks.append({ "kind": "bottle", "pos": bottle.spot() })
	# Dört parça tamam: Bekçi'nin yeri (derin ortanın ilk şamandırası) haritada X.
	var deep := _boat_zone()
	if GameState.save.map_pieces >= SaveData.MAX_MAP_PIECES and not deep.is_empty():
		var buoys: Array[Vector2] = deep["buoys"]
		if not buoys.is_empty():
			marks.append({ "kind": "secret_x", "pos": buoys[0] })
	return marks


## Balık kartı açık mı ya da açılmak üzere mi?
func _card_up() -> bool:
	return card.visible or _card_wait >= 0.0


## Kartsız kısa yakalama sürüyor mu (balık elde, olta QUICK_CATCH_TIME sonra kendiliğinden boşa döner)?
func _quick_catch_up() -> bool:
	return session.state == FishingSession.State.CAUGHT and _quick_catch >= 0.0 and not _card_up()


## Kısa yakalamayı beklemeden bitirir (kovaya ya da saat çipine dokunuldu: panel boştaki oltayla açılır).
func _end_quick_catch() -> void:
	if _quick_catch_up():
		_quick_catch = -1.0
		_quick_choice = false
		session.acknowledge()


## Kartsız kısa yakalamada GÖLE BIRAK: az önce kovaya giren balık elden suya atlar (sudan çıktığı yere), göle
## döner (bildirim, göl sevgisi; kartın "Göle bırak"ı gibi), olta boşa döner.
func _on_quick_release() -> void:
	if not (_quick_catch_up() and _quick_choice):
		return
	var info := session.last_catch
	var fish_id := str(info["fish"])
	var size_cm := int(info["size_cm"])
	if Bucket.take_last(GameState.save, fish_id, size_cm).is_empty():
		_end_quick_catch()
		return
	catch_fx.clear()
	fish_jump.toss(GameState.db.fish_by_id(fish_id), size_cm, _show_point(), _quick_out)
	Sounds.play("ui_tap")
	Sounds.haptic(20)
	# Etiket gitti: bildirim sırası beklemesin (önce bırakmanın haberi, sonra sevginin).
	hud.shorten_hold(0.4)
	hud.toast_later(tr("UI_RELEASED") % tr("FISH_" + fish_id), UiKit.ACCENT, "", "release")
	_release_fish(fish_id)
	GameState.save_game()
	_refresh_status()
	_end_quick_catch()


## Açık bir panel (Dialog) ya da fotoğraf modu var mı? Varken oyun donar.
func _panel_open() -> bool:
	if photo != null and photo.visible:
		return true
	for node in get_tree().get_nodes_in_group("modal"):
		if node is Dialog and (node as Dialog).visible:
			return true
	return false


## Dede (ya da Nine) bir söz söyler: ipucu çubuğunda, konuşanın yüzüyle (söz değişince
## _update_hint Dede'yi konuşturur). args: biçimli sözün değerleri (tr(key) % args).
func _say(key: String, speaker: String = "dede", args: Array = []) -> void:
	_line = key
	_line_time = LINE_TIME
	_line_speaker = speaker
	_line_args = args
	_line_args_fn = Callable()
	Sounds.play("hint")


## Fazla iri balık kaçtı: Dede eksik takımı adıyla söyler: Nine'den alınacak, sende olup takılacak
## ya da Nine'nin onu hangi rütbede sattığı. Takım isteyen balıkta (Gölün Bekçisi) istediği takım da
## (Economy.gear_for_fish). Adlar her gösterişte o anki dilde kurulur.
func _advise_gear(stars: int, fish_id: String = "") -> void:
	var advice := Economy.gear_for_fish(GameState.db, GameState.save, fish_id, stars, session.technique.id) \
			if not fish_id.is_empty() else Economy.gear_for_stars(GameState.db, GameState.save, stars, session.technique.id)
	var buy: Array[String] = advice["buy"]
	var equip: Array[String] = advice["equip"]
	if buy.is_empty() and equip.is_empty():
		return
	if int(advice["rank"]) > 0:
		_say("UI_DEDE_TOO_BIG_RANK", "dede", [int(advice["rank"])])
	elif equip.is_empty():
		_say("UI_DEDE_TOO_BIG_BUY")
		_line_args_fn = func() -> Array: return [_gear_list(buy)]
	elif buy.is_empty():
		_say("UI_DEDE_TOO_BIG_EQUIP")
		_line_args_fn = func() -> Array: return [_gear_list(equip)]
	else:
		_say("UI_DEDE_TOO_BIG_BOTH")
		_line_args_fn = func() -> Array: return [_gear_list(buy), _gear_list(equip)]
	_line_time = ADVICE_TIME


## Takım adları cümlenin ortasında: ilk harf küçük ("cam elyafı kamış ve naylon misina").
func _gear_list(ids: Array[String]) -> String:
	var names: Array[String] = []
	for id in ids:
		var gear_name := tr("GEAR_" + id)
		names.append(gear_name.left(1).to_lower() + gear_name.substr(1))
	if names.size() == 1:
		return names[0]
	# Üç ve üstü: "a, b ve c" (son ikisi UI_LIST_AND ile).
	var head := ", ".join(PackedStringArray(names.slice(0, names.size() - 2)))
	var tail: String = tr("UI_LIST_AND") % [names[-2], names[-1]]
	return tail if head.is_empty() else head + ", " + tail


## Dünyadaki bir hedefe dokunuldu (InputRouter.hit_targets).
func _on_target(id: String) -> void:
	match id:
		"dede":
			_on_talk()
		"shop":
			_on_shop()
		"aquarium":
			_on_aquarium()
		"cat":
			_on_cat()
		"angler":
			_on_angler()
		"boat":
			_on_boat()
		"trap":
			_on_trap_tapped(_trap_tap)
		"bottle":
			_on_bottle_tapped()


## Sandala dokunuldu: sandal alındıysa binilir (derin ortanın ilk şamandırası); yoksa Dede söyler
## (rütbe yetiyorsa Nine'nin sandal sattığını).
func _on_boat() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or in_boat:
		return
	var db := GameState.db
	var deep := _boat_zone()
	if not deep.is_empty() and Zones.unlocked(db, GameState.save, deep):
		_go_boat(0)
		return
	var ready := not deep.is_empty() and Rank.rank(db, GameState.save) >= int(deep["rank"])
	_say("UI_DEDE_BOAT_SHOP" if ready else "UI_DEDE_BOAT")
	Sounds.haptic(10)


# --- Kerevit tuzakları --------------------------------------------------------------

## Tuzakların dolması şimdiye getirilir (gerçek saat; oyun kapalıyken de dolar) ve işaretler kayda
## uyar; akvaryumun bağış kutusu da (_sync_aquarium).
func _refresh_traps() -> void:
	var save := GameState.save
	TrapSim.update_all(GameState.db.rules, save, GameState.clock.now_unix())
	# Tuzaklar ana gölde: Buz Gölü'ndeyken de dolar, işaretleri yok.
	if not on_ice:
		traps.sync(save, GameState.db.rules)
	_sync_aquarium()


# --- Akvaryum (Dalga 5) -------------------------------------------------------------

## Akvaryumun bağış kutusu şimdiye getirilir (gerçek saat; oyun kapalıyken de dolar, üst sınırda durur) ve
## dükkânın yanındaki büyük tankta en değerli balıklar gerçek boylarında görünür (ağı yalnızca balıklar ya da boyları
## değişince yeniden kurulur).
func _sync_aquarium() -> void:
	var db := GameState.db
	var save := GameState.save
	Aquarium.update(db, save, GameState.clock.now_unix())
	if on_ice:
		return
	var tank := Aquarium.fish(db, save)
	# Sıra kararlı (değer, eşitse kimlik): her saniye aynı dizi, ağ boşuna yeniden kurulmaz.
	tank.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["value"]) != int(b["value"]):
			return int(a["value"]) > int(b["value"])
		return str(a["fish"]) < str(b["fish"]))
	var shown: Array[Dictionary] = []
	for f in tank:
		shown.append({ "def": db.fish_by_id(str(f["fish"])), "size_cm": int(f["size_cm"]) })
	shop.set_tank(shown)


# --- Balıkçı ve dolap (Dalga 5) -----------------------------------------------------

## Balıkçıya dokunuldu (olta boşta): dolap.
func _on_angler() -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	Sounds.haptic(10)
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	# Dolabı kendisi buldu: Dede'nin dolap sözü gerekmez.
	GameState.save.flags[OUTFIT_TOLD_FLAG] = true
	wardrobe_panel.open_wardrobe()


## Balıkçı seçildi (yeni oyunun seçim ekranı ya da dolap): gövde hemen değişir, kayda; yeni oyunda açılış filmi
## başlar.
func _on_character_chosen(kind: String) -> void:
	var save := GameState.save
	save.character = kind
	save.flags[CHOSE_FLAG] = true
	angler.set_body(kind)
	GameState.save_game()
	if _choosing:
		_choosing = false
		_play_intro()


# --- Fotoğraf modu (Dalga 5) ---------------------------------------------------------

## Fotoğraf modu: Ayarlar'dan (olta boşken) ya da balık kartından (kart gizlenir, tutulan balık balıkçının önünde
## durur, balıkçı sevinir). Oyun donar, arayüz gizli; kamera fotoğraf modunun.
func _open_photo(from_card: bool) -> void:
	if photo.visible or _film != null:
		return
	if from_card:
		if not card.visible or _card_info.is_empty():
			return
		card.visible = false
		var fish_id := str(_card_info.get("fish", ""))
		var def := GameState.db.fish_by_id(fish_id)
		if not def.is_empty() and fish_id != Secret.KEEPER_ID:
			catch_fx.show_catch(def, int(_card_info.get("size_cm", 30)), tr("FISH_" + fish_id), Color.WHITE, _show_point,
					false)
			catch_fx.held = true
			angler.cheer()
			# Kupa fotoğrafı: balıkçı kameraya döner, balık önünde; çıkınca eski yönüne.
			_photo_facing = angler.facing
			angler.face_now(Vector2(sin(FollowCamera.YAW), cos(FollowCamera.YAW)))
	elif session.state != FishingSession.State.IDLE:
		return
	_photo_from_card = from_card
	# Donuk karede yürüyüş sürmesin, çıkınca bekleyen atış patlamasın.
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	hud.visible = false
	# Karttan: kamera balıkçıya yaklaşır (tutulan balık fotoğrafta seçilsin).
	photo.open_photo(camera, PHOTO_CARD_ZOOM if from_card else 0.0)


func _on_photo_closed() -> void:
	hud.visible = true
	if _photo_from_card:
		_photo_from_card = false
		catch_fx.held = false
		catch_fx.clear()
		card.visible = true
		if _photo_facing != Vector2.ZERO:
			angler.face_now(_photo_facing)
			_photo_facing = Vector2.ZERO


# --- Kıyafetler (Dalga 5) -----------------------------------------------------------

## Giyilen kıyafetler balıkçıda (şapka, yelek, olta kaplaması); dipte sehpadaki kamış _sync_technique'te.
func _sync_outfit() -> void:
	angler.set_outfit(Outfits.look(GameState.db, GameState.save))
	_sync_technique()
	_sync_supporter()


## Bir ürün verildi (Purchases.purchased: satın alma, GERİ YÜKLE ya da açılıştaki sessiz yükleme): süsler hemen,
## teşekkür bildirimi; oyuncu kendisi satın aldıysa Dede de teşekkür eder. Yeni kıyafetler her saniyeki denetimle
## duyurulur (_check_outfits: "Dolapta 3 yeni kıyafet!").
func _on_purchased(product: String) -> void:
	if product != StoreRules.SUPPORTER:
		return
	_sync_supporter()
	hud.toast_later(tr("UI_SUPPORTER_THANKS"), UiKit.SUCCESS, "coins", "love", "supporter")
	if Purchases.job == "buy":
		_say("UI_DEDE_SUPPORTER")


## Destekçi Paketi'nin dünyadaki süsleri (StoreRules; oturumun başında ve satın alma, geri yükleme ya da seçenek
## değişince): Tekir'in fuları, sandalın boyası. İkisi de çizim eklemez (gölgelendirici ve malzeme).
func _sync_supporter() -> void:
	if GameState.save == null:
		return
	cat.set_scarf(StoreRules.cat_scarf(GameState.save))
	scene.set_boat_paint(StoreRules.boat_paint(GameState.save))


## Dolapta açık bir kıyafete dokunuldu: giyilir (balıkçı hemen değişir), kayda.
func _on_outfit_chosen(id: String) -> void:
	if Outfits.equip(GameState.db, GameState.save, id):
		_sync_outfit()
		GameState.save_game()


## Yeni açılan kıyafetler (her saniye ve Tekir'in hediyesinde; olta boşken, film yokken): bir kez duyurulur.
## Tek kıyafette adıyla (Tekir'in hediyesinde onun sözüyle), birkaçında sayısıyla; sırada tek kıyafet bildirimi
## (anahtar "outfit"). İlk yeni kıyafette Dede dolabı söyler (_world_line).
func _check_outfits() -> void:
	if session.state != FishingSession.State.IDLE or _film != null:
		return
	var db := GameState.db
	var save := GameState.save
	var fresh := Outfits.fresh(db, save)
	if fresh.is_empty():
		return
	Outfits.announce(save, fresh)
	var text: String
	var icon := "wardrobe"
	if fresh.size() == 1:
		var name := tr("OUTFIT_" + fresh[0])
		var gift := str(db.outfits.item(fresh[0])["unlock"]) == "cat"
		text = (tr("UI_OUTFIT_GIFT") if gift else tr("UI_OUTFIT_NEW")) % name
		if gift:
			icon = "gift"
	else:
		text = tr("UI_OUTFIT_NEW_MANY") % fresh.size()
	hud.toast_later(text, UiKit.SUCCESS, "equip", icon, "outfit")
	if not save.flags.has(OUTFIT_TOLD_FLAG):
		_world_line_due = true
	GameState.save_game()


# --- Tekir (Dalga 5) ---------------------------------------------------------------

## Kedinin evi: iskelenin kara ucunun sağında, çimende (Nine'nin dükkânının karşı yanı; yürünebilen en yakın yer).
func _cat_home() -> Vector2:
	var land := Vector2(lake.dock.get_center().x, lake.dock.end.y)
	var home := land + CAT_HOME
	return path.nearest_open(home) if path != null else home


## Kedinin gideceği yer: balıkçı iskele koyunda ve karadaysa ekranda yanı (kendine yakın yan, biraz kameraya doğru),
## değilse evi.
func _cat_target() -> Vector2:
	if in_boat or zone_id != _cat_zone or _cat_zone.is_empty():
		return _cat_home()
	var right3 := camera.global_transform.basis.x
	var right := Vector2(right3.x, right3.z).normalized()
	var toward := Vector2(-right.y, right.x)
	var at := angler.pos2()
	if (cat.pos2() - at).dot(right) < 0.0:
		right = -right
	var p := at + right * CAT_SIDE + toward * CAT_TOWARD
	var open := path.nearest_open(p)
	return open if Dice.is_point(open) else _cat_home()


## Oturumun başında kedi hemen yerinde (balıkçının yanında ya da evinde), balıkçıya bakar.
func _place_cat() -> void:
	if on_ice:
		return
	var target := _cat_target()
	cat.place(target, angler.pos2() - target)
	_cat_was_hungry = CatRules.wants_food(GameState.db, GameState.save)


## Her kare: kedinin hedefi ve açlığı. İlk açlıkta Dede söyler (olta boşa dönünce: _world_line).
func _update_cat() -> void:
	if on_ice:
		return
	var look := angler.pos2() if not in_boat and zone_id == _cat_zone else _cat_home() + Vector2(0.0, 1.0)
	cat.go_to(_cat_target(), look)
	var hungry := CatRules.wants_food(GameState.db, GameState.save)
	# Filmde (açılış, bitiş, HİKÂYE) balıklı balon çıkmaz: arayüz ve sözler de gizli.
	cat.hungry = hungry and _film == null
	if hungry and not _cat_was_hungry and not GameState.save.flags.has(CAT_HUNGRY_FLAG):
		_world_line_due = true
	_cat_was_hungry = hungry


## Tekir'e dokunuldu (olta boşta): açsa kovadaki en ucuz balığı yer (kova boşsa bekler: miyavlar, Dede
## söyler); tokken mırlar. Her sesin görseli (balon, sıçrayış) ve titreşimi var.
func _on_cat() -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	var db := GameState.db
	var save := GameState.save
	if CatRules.wants_food(db, save):
		var fed := CatRules.feed(db, save)
		if not fed.is_empty():
			cat.eat()
			Sounds.play("cat_eat")
			Sounds.haptic(25)
			# Testçi: "beslemenin bir dönüşü olmalı": dönüşü hediye, kaç besleme kaldığı her seferinde yazar (hediye bu
			# beslemeyle geldiyse onun bildirimi; hediyeler bittiyse yalnızca yediği).
			var left := CatRules.feeds_to_gift(db, save)
			if str(fed["gift_id"]).is_empty() and left > 0:
				hud.toast(tr("UI_CAT_ATE_NEXT") % left, UiKit.ACCENT, "gift")
			else:
				hud.toast(tr("UI_CAT_ATE") % tr("FISH_" + str(fed["fish"])), UiKit.ACCENT, "fish:" + str(fed["fish"]))
			_cat_was_hungry = false
			if not save.flags.has(CAT_FED_FLAG):
				save.flags[CAT_FED_FLAG] = true
				_say("UI_DEDE_CAT_FED")
			# Tekir'in hediyesi (her beşinci beslemede sıradaki kıyafet): yemenin bildiriminden sonra.
			if not str(fed["gift_id"]).is_empty():
				_check_outfits()
			GameState.save_game()
			_refresh_status()
			return
		# Kova boş: kedi aç bekler (ceza yok).
		cat.bubble.pop(SpeechBubble.Kind.FISH, Cat.HUNGRY_HOLD)
		Sounds.play("meow")
		Sounds.haptic(12)
		_say("UI_DEDE_CAT_EMPTY")
		return
	cat.purr()
	Sounds.play("purr")
	Sounds.haptic(35)
	if not save.flags.has(CAT_HELLO_FLAG):
		save.flags[CAT_HELLO_FLAG] = true
		GameState.save_game()
		# Hediyeleri bitmiş (eski kayıt, hep beslenmiş) Tekir'de hediye vaat edilmez.
		_say("UI_DEDE_CAT_HELLO_DONE" if CatRules.gifts_done(db, save) else "UI_DEDE_CAT_HELLO")


## Tezgâhtaki akvaryuma dokunuldu (olta boşta): Akvaryum paneli (her türün en irisi, bağış kutusu, TOPLA).
func _on_aquarium() -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	Sounds.haptic(10)
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	_sync_aquarium()
	# Tankı kendisi bulan oyuncuya Nine sonradan "tanka dokun" demez (balık varken: Nine'nin sözü de öyle).
	if not Aquarium.fish(GameState.db, GameState.save).is_empty():
		GameState.save.flags[AQUARIUM_FLAG] = true
	aquarium_panel.open()


## Bağış kutusu toplanır (dükkân tezgâhta açılınca kendiliğinden, Akvaryum panelinde TOPLA): para, ses,
## titreşim. Döner: toplanan para.
func _collect_aquarium() -> int:
	var coins := Aquarium.collect(GameState.db, GameState.save, GameState.clock.now_unix())
	if coins > 0:
		GameState.save_game()
		Sounds.play("coins")
		Sounds.haptic(25)
		_refresh_status()
	return coins


## Takım çantasında "Tuzak bırak": balıkçının yakınındaki sığ suya (baktığı yöne en yakın uygun yer)
## atılır; içeriği o an belli olur (TrapSim.place). Uygun yer yoksa nedeni bildirilir.
func _place_trap() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or traps.is_flying():
		return
	var db := GameState.db
	var save := GameState.save
	var at := angler.pos2()
	var p := TrapSim.spot_near(db, save, spot_id, zone_id, at, angler.facing)
	if not Dice.is_point(p):
		# Nedeni: tuzak yok, hepsi kurulu, bölge, öteki tuzağa çok yakın, çok derin ya da sığ su yok.
		var why := TrapSim.why_not(db, save, spot_id, zone_id, at, angler.facing)
		hud.toast(tr(why if not why.is_empty() else "UI_TRAP_NO_SPOT"), UiKit.ACCENT, "tech_trap")
		Sounds.play("error")
		Sounds.haptic(30)
		return
	_trap_moved = false
	_throw_trap(p)


## Tuzak p'ye atılır (bırakma ve taşıma): atış hareketi, içerik o an belli olur (TrapSim.place), tuzak uçar.
func _throw_trap(p: Vector2) -> void:
	var db := GameState.db
	var save := GameState.save
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	angler.face(p - angler.pos2())
	angler.play_cast()
	var trap := TrapSim.place(db, save, spot_id, zone_id, p, GameState.clock.now_unix())
	GameState.save_game()
	traps.sync(save, db.rules)
	traps.throw(int(trap["id"]), angler.hand_point())
	Sounds.play("cast")
	Sounds.haptic(10)


## Atılan tuzak suya düştü: halka, ses, titreşim ve bildirim; ilk tuzakta Dede nasıl olduğunu söyler.
func _on_trap_landed(at: Vector2) -> void:
	ripples.spawn(at, 1.0, 0.8)
	Sounds.play("trap_place")
	Sounds.haptic(30)
	if _trap_moved:
		hud.toast(tr("UI_TRAP_MOVED"), UiKit.SUCCESS, "tech_trap")
	else:
		hud.toast(tr("UI_TRAP_PLACED") % roundi(GameState.db.rules.trap_fill_s / 60.0), UiKit.SUCCESS, "tech_trap")
	_trap_moved = false
	if not GameState.save.flags.has("told_trap_first"):
		GameState.save.flags["told_trap_first"] = true
		_say("UI_DEDE_TRAP_FIRST")


## Bir tuzağa dokunuldu (kıyıdayken): yakınsa paneli açılır (TOPLA ya da BEKLE, KALDIR; testçi: "kurulan tuzak
## geri alınmıyor"); uzaktaysa balıkçı kıyı yolundan yürür, varınca açılır.
func _on_trap_tapped(id: int) -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	_forget_pickups()
	var index := TrapSim.find(GameState.save, id)
	if index < 0:
		return
	var p := TrapSim.position(GameState.save.traps[index])
	_pending_cast = Dice.NO_POINT
	Sounds.haptic(10)
	if angler.pos2().distance_to(p) <= TRAP_REACH:
		angler.stop()
		_open_trap(id)
		return
	_pending_trap = id
	_walk_route(p)


## Tuzağın paneli: balıkçı tuzağa döner, panel açılır.
func _open_trap(id: int) -> void:
	var index := TrapSim.find(GameState.save, id)
	if index < 0:
		return
	angler.face(TrapSim.position(GameState.save.traps[index]) - angler.pos2())
	input.release_all()
	trap_panel.open_trap(id)


## Yürüyüş bitti: bekleyen tuzağa yetişildiyse paneli açılır.
func _check_pending_trap() -> void:
	if _pending_trap < 0 or angler.is_walking() or session.state != FishingSession.State.IDLE:
		return
	var id := _pending_trap
	_forget_pickups()
	var index := TrapSim.find(GameState.save, id)
	if index >= 0 and angler.pos2().distance_to(TrapSim.position(GameState.save.traps[index])) <= TRAP_REACH + 0.5:
		_open_trap(id)


## Tuzak toplanır (panelin TOPLA'sı, KALDIR ve taşıma): içindeki kerevitler kovaya (sığmayan tuzakta bekler),
## deftere ve rütbe puanına (şans garantisi ilerlemez); tuzak yeniden kurulur. En irisi elde gösterilir, yeni türse
## kartı açılır. Boşsa bir şey olmaz; kova doluysa Dede Nine'yi söyler.
func _collect_trap(id: int) -> void:
	var db := GameState.db
	var save := GameState.save
	var rules := db.rules
	var index := TrapSim.find(save, id)
	if index < 0:
		return
	var trap := save.traps[index]
	var now := GameState.clock.now_unix()
	TrapSim.update(rules, trap, now)
	var p := TrapSim.position(trap)
	angler.face(p - angler.pos2())
	if TrapSim.ready(rules, trap) <= 0:
		return
	if Bucket.is_full(db, save):
		hud.toast(tr("UI_TRAP_BUCKET_FULL"), UiKit.ACCENT, "tech_trap")
		_say("UI_DEDE_BUCKET")
		Sounds.play("error")
		Sounds.haptic(30)
		return
	var result := TrapSim.collect(db, save, spot_id, index, now)
	var items: Array = result["items"]
	if items.is_empty():
		return
	_refresh_status()
	_refresh_traps()
	traps.bounce(id)
	ripples.spawn(p, 0.9, 0.7)
	Sounds.play("trap_collect")
	Sounds.haptic(40)
	var best: Dictionary = items[0]
	for item: Dictionary in items:
		if int(item["size_cm"]) > int(best["size_cm"]):
			best = item
	var fish_id := str(best["fish"])
	var def := db.fish_by_id(fish_id)
	var rarity := int(def["rarity"])
	var fresh := bool(result["new_species"])
	catch_fx.show_catch(def, int(best["size_cm"]), "%s ×%d" % [tr("FISH_" + fish_id), items.size()],
			UiKit.rarity_color(db, rarity), _show_point, false, func() -> Vector3: return angler.global_position,
			UiKit.rarity_icon(db, rarity))
	if fresh:
		angler.cheer()
		elder.cheer()
	else:
		angler.show_fish()
		elder.approve()
	Sounds.find(rarity)
	hud.hold_toasts(CatchFx.HOLD_TIME)
	# Dede'nin istekleri: tuzaktan gelen her kerevit tuzak isteğine, türün ve boyun isteğine sayılır.
	var paid := {}
	for item: Dictionary in items:
		paid = _join_ranks(paid, _note_request({ "type": "trap", "fish": str(item["fish"]),
				"size_cm": int(item["size_cm"]), "count": 1 }))
	var news := _after_rank(_join_ranks(result["ranked"], paid))
	# Kerevitler ve isteklerin ilerlemesi birlikte kayda.
	GameState.save_game()
	# Tuzakta çöp: kerevitlerle birlikte çıkar (içerikle zarlandı: TrapSim).
	var trash := str(result.get("trash", ""))
	if not trash.is_empty():
		news = _find_trash(trash) or news
	var left := int(result["left"])
	if left > 0:
		hud.toast_later(tr("UI_TRAP_LEFT") % left, UiKit.ACCENT, "", "tech_trap")
	if (left > 0 or Bucket.is_full(db, save)) and not news:
		_say("UI_DEDE_BUCKET")
	if fresh:
		_card_info = { "fish": fish_id, "rarity": rarity, "size_cm": int(best["size_cm"]), "stars": int(best["stars"]) }
		# Tuzaktan gelen kerevit kovada (sığmayan tuzakta bekler): kartın "Göle bırak"ı onu bırakır.
		_card_outcome = { "new_species": true, "kept": true }
		_card_wait = CARD_DELAY


## Tuzak kaldırıldı (panelden): içinde kerevit varsa önce toplanır (kova hepsini almıyorsa kaldırılmaz: kayıp
## yok), sonra tuzak takım çantasına döner.
func _on_trap_remove(id: int) -> void:
	var save := GameState.save
	if not _empty_trap(id):
		return
	var index := TrapSim.find(save, id)
	if index < 0:
		return
	var p := TrapSim.position(save.traps[index])
	TrapSim.remove(save, index)
	GameState.save_game()
	_refresh_traps()
	ripples.spawn(p, 0.8, 0.6)
	Sounds.play("trap_collect")
	Sounds.haptic(20)
	hud.toast(tr("UI_TRAP_REMOVED"), UiKit.TEXT, "tech_trap")


## Kaldırmadan ya da taşımadan önce: girmiş kerevitler kovaya. Kova hepsini almıyorsa false (tuzak yerinde kalır,
## kerevit kaybolmaz; Dede Nine'yi söyler).
func _empty_trap(id: int) -> bool:
	var db := GameState.db
	var save := GameState.save
	var index := TrapSim.find(save, id)
	if index < 0:
		return false
	TrapSim.update(db.rules, save.traps[index], GameState.clock.now_unix())
	var ready := TrapSim.ready(db.rules, save.traps[index])
	if ready <= 0:
		return true
	if Bucket.capacity(db, save) - save.bucket.size() < ready:
		hud.toast(tr("UI_TRAP_REMOVE_FULL"), UiKit.ACCENT, "tech_trap")
		_say("UI_DEDE_BUCKET")
		Sounds.play("error")
		Sounds.haptic(30)
		return false
	_collect_trap(id)
	index = TrapSim.find(save, id)
	return index >= 0 and TrapSim.ready(db.rules, save.traps[index]) <= 0


## Takım çantasında "Buraya taşı" (bütün tuzaklar kuruluyken; testçi: "üçünü sazlığa kurdum, kayalığa kuramadım"):
## en eski tuzak (ilk kurulan) buraya gelir; içindeki kerevitler önce kovaya (kova yetmezse taşınmaz). Yer, eski
## tuzak çekilmiş gibi aranır (yakındaysa yerine yenisi kurulabilir); yer yoksa nedeni bildirilir.
func _move_trap() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or traps.is_flying():
		Sounds.play("error")
		Sounds.haptic(30)
		return
	var db := GameState.db
	var save := GameState.save
	if save.traps.is_empty():
		return
	var old: Dictionary = save.traps[0]
	var id := int(old["id"])
	var at := angler.pos2()
	save.traps.remove_at(0)
	var p := TrapSim.spot_near(db, save, spot_id, zone_id, at, angler.facing)
	var why := "" if Dice.is_point(p) else TrapSim.why_not(db, save, spot_id, zone_id, at, angler.facing)
	save.traps.insert(0, old)
	if not Dice.is_point(p):
		hud.toast(tr(why if not why.is_empty() else "UI_TRAP_NO_SPOT"), UiKit.ACCENT, "tech_trap")
		Sounds.play("error")
		Sounds.haptic(30)
		return
	if not _empty_trap(id):
		return
	var index := TrapSim.find(save, id)
	if index >= 0:
		var was := TrapSim.position(save.traps[index])
		TrapSim.remove(save, index)
		ripples.spawn(was, 0.8, 0.6)
	_trap_moved = true
	_throw_trap(p)


## Bekleyen toplamalar unutulur (yürüme, atış, geçiş, panel): uzaktaki tuzak ve şişe.
func _forget_pickups() -> void:
	_pending_trap = -1
	_pending_bottle = false
	_drill_target = Dice.NO_POINT
	_drop_target = Dice.NO_POINT
	_cancel_drill()


## Buz: süren delme yarıda kalır (balıkçı yürüdü, panel açıldı, geçiş, odak kaybı): delik açılmaz, burgu kalkar, ses
## susar, olta ele döner. Delmiyorsa bir şey yapmaz.
func _cancel_drill() -> void:
	if _drilling <= 0.0:
		return
	_drilling = 0.0
	_drill_hole = Dice.NO_POINT
	ice_drill.stop()
	Sounds.set_loop("drill", false)


# --- Gölün Sırrı: şişe ve mektup ----------------------------------------------------

## Şişe kayda uyar (Secret.bottle_due): sıradaki mektubun şişesi bölgesinin suyunda belirir; yoksa (mektup
## okundu, rütbe ya da balık eksik, bölge kapalı) gizlenir. Yeni belirince bildirim (bölgenin adıyla) ve Dede'nin
## sözü sıraya (bir kez; _world_line).
func _sync_bottle() -> void:
	var db := GameState.db
	var save := GameState.save
	if on_ice or not Secret.bottle_due(db, save, spot_id):
		if bottle.visible and not bottle.is_picking():
			bottle.hide_bottle()
		return
	var zone := Secret.bottle_zone(save)
	var p := Secret.bottle_point(db, spot_id, zone)
	if not Dice.is_point(p) or bottle.is_picking():
		return
	if bottle.visible and bottle.spot().distance_to(p) < 0.01:
		return
	bottle.show_at(p)
	if not save.flags.has(BOTTLE_FLAG % (save.letters + 1)):
		hud.toast_later(tr("UI_BOTTLE_SEEN") % tr("ZONE_" + zone), UiKit.ACCENT, "", "bottle", "bottle")
		_world_line_due = true


## Şişeye dokunuldu (olta boşken): yakındaysa alınır. Uzaktaysa kıyıda balıkçı kıyı yolundan yürür, varınca
## alır; şişe başka sudaysa oraya geçilir (ekran kararır): derin ortadakine sandal ilk şamandıraya gider (karadan
## da: şişe ancak sandal alınınca çıkar), sandaldan kıyıdakine sandaldan inilip bölgenin atış noktasına geçilir.
## Şişe geçişten sonra alınır.
func _on_bottle_tapped() -> void:
	if session.state != FishingSession.State.IDLE or _card_up() or not bottle.visible:
		return
	var p := bottle.spot()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	Sounds.haptic(10)
	if angler.pos2().distance_to(p) <= BOTTLE_REACH:
		angler.stop()
		_take_bottle()
		return
	var bottle_zone := Secret.bottle_zone(GameState.save)
	var deep := bool(GameState.db.zone(spot_id, bottle_zone).get("boat", false))
	if deep or in_boat:
		# Geçiş bekleyen toplamaları unutur: şişe geçişten sonra beklenir.
		if deep:
			_go_boat(0)
		else:
			_travel(bottle_zone)
		_pending_bottle = true
		return
	_pending_bottle = true
	_walk_route(p)


## Yürüyüş (ya da sandalın geçişi) bitti: şişeye yetişildiyse alınır.
func _check_pending_bottle() -> void:
	if not _pending_bottle or angler.is_walking() or fade.busy() or session.state != FishingSession.State.IDLE:
		return
	_pending_bottle = false
	if bottle.visible and angler.pos2().distance_to(bottle.spot()) <= BOTTLE_REACH + 0.5:
		_take_bottle()


## Şişe alınır: balıkçı ona döner, şişe sudan kalkar (ses, titreşim, halka); mektup okunur (Secret.read_letter:
## sıradaki şişe bundan sonraki balıklarla) ve paneli açılır. Panel kapanınca Dede konuşur (_on_letter_closed).
func _take_bottle() -> void:
	var p := bottle.spot()
	var n := Secret.read_letter(GameState.db, GameState.save, spot_id)
	if n == 0:
		bottle.hide_bottle()
		return
	GameState.save_game()
	angler.face(p - angler.pos2())
	angler.show_fish()
	bottle.pick_up()
	Sounds.play("bottle")
	Sounds.haptic(30)
	input.release_all()
	_letter_read = n
	letter_panel.open_letter(n)


## Mektubun paneli kapandı: şişeden yeni çıktıysa Dede'nin sözü (mektuba göre); sıradaki altın istek gelebilir
## (üçüncü mektuptan sonra), sıradaki şişe bekler.
func _on_letter_closed() -> void:
	var n := _letter_read
	_letter_read = 0
	if n <= 0:
		return
	_say("UI_DEDE_LETTER_%d" % n)
	_line_time = ADVICE_TIME
	_refill_requests()
	_sync_bottle()


## Gölün sandal bölgesi (derin orta; yoksa boş).
func _boat_zone() -> Dictionary:
	for z in GameState.db.zones_of(spot_id):
		if bool(z["boat"]):
			return z
	return {}


## Sandalla bir şamandıraya (ekran kararır): sandal şamandıranın yanına gider, balıkçı içinde
## (yürünmez), gölgeler yalnızca derin ortada doğar; "Kıyıya dön" düğmesi çıkar. İlk açılışta Dede
## uyarır.
func _go_boat(buoy: int) -> void:
	var zone := _boat_zone()
	if zone.is_empty() or fade.busy() or session.state != FishingSession.State.IDLE:
		return
	var buoys: Array[Vector2] = zone["buoys"]
	if buoys.is_empty():
		return
	var index := posmod(buoy, buoys.size())
	var first := not GameState.save.flags.has("visited_" + str(zone["id"]))
	_stop_for_travel()
	fade.play(func() -> void:
		_moor(zone, index)
		_snap_camera()
		if first:
			_say("UI_DEDE_BOAT_DEEP")
		_interstitial())


## Sandal şamandıranın yanına bağlanır, balıkçı içinde (kararmanın ya da filmin altında): gölgeler derin ortada
## doğar, "Kıyıya dön" düğmesi çıkar.
func _moor(zone: Dictionary, index: int) -> void:
	var buoys: Array[Vector2] = zone["buoys"]
	var at := scene.moor_boat(buoys[index])
	in_boat = true
	_buoy = index
	angler.place(at)
	angler.face_now(buoys[index] - at)
	session.set_access(Zones.open_ids(GameState.db, GameState.save, spot_id, true))
	session.set_pity_floor(_pity(str(zone["id"])))
	session.relocate(at)
	hud.set_boat(true)
	_follow_zone()


## Bitiş filminin başı: balıkçı sandalla haritanın X'inde (Bekçi'yi tutan zaten orada; BİTİŞ tekrarında ve
## açılışta film oraya götürür, sessizce: bölgenin adı filmin altında kalırdı).
func _moor_at_x() -> void:
	var zone := _boat_zone()
	if zone.is_empty() or Secret.KEEPER_BUOY >= (zone["buoys"] as Array).size():
		return
	if not (in_boat and _buoy == Secret.KEEPER_BUOY):
		zone_id = ""
		_zone_known = false
		_moor(zone, Secret.KEEPER_BUOY)


## Sandaldan iner (sandal iskeleye döner, gölgeler yine kıyı bölgelerinde doğar). Kararmanın içinde.
func _leave_boat() -> void:
	if not in_boat:
		return
	in_boat = false
	_buoy = -1
	scene.dock_boat()
	session.set_access(Zones.open_ids(GameState.db, GameState.save, spot_id))
	hud.set_boat(false)


## "Kıyıya dön": iskele koyunun atış noktasına (ekran kararır).
func _return_to_shore() -> void:
	var start: Dictionary = Zones.at(GameState.db, spot_id, GameState.db.spot(spot_id)["start"])
	_travel(str(start.get("id", "")))


## Dede'ye dokunuldu: sıradaki öğüdü ipucu çubuğunda söyler (balon, baş sallama); rütbesi gelmiş
## bir hikâye bölümü varsa önce onu.
func _on_talk() -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	# Rütbesi gelmiş bir hikâye bölümü varsa önce o (bir kez), sonra öğütler.
	if _tell_story():
		Sounds.haptic(10)
		return
	var tips := Elder.tips(GameState.db, GameState.save, on_ice)
	_tip_index = _tip_index % tips.size() + 1
	_say(tips[_tip_index - 1], "dede", Elder.tip_args(GameState.db, tips[_tip_index - 1]))
	Sounds.haptic(10)


## Rehber o sayfada açılır (bir panelin "?"si ya da ayarlardaki "Nasıl oynanır?"). Buzda ayarların ve Takım
## Çantası'nın "?"si Buz Gölü'nün sayfasını açar (ana gölün ilk sayfası ve teknikleri orada işe yaramaz).
func _open_guide(page: String) -> void:
	input.release_all()
	if on_ice and page in ["basics", "techniques", "tackle"] and GuidePages.page_index("ice") >= 0:
		page = "ice"
	guide_panel.open_guide(page)


## Nine'ye ya da dükkânına dokunuldu: Nine selam verir (balon, baş sallama, tezgâha uzanma) ve
## dükkân açılır (kova doluysa Kova sekmesi). Olta suda değilken açılır: oturum zaten boşta. Göl sevgisi 6'ya
## geldiyse Nine önce altın hamuru verir (Gölün Sırrı; bir kez: bildirim, Nine'nin sözü dükkânın başlığında).
func _on_shop() -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	if on_ice:
		_sled_shop("", "")
		return
	nine.greet()
	Sounds.haptic(10)
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	var dough := Secret.give_dough(GameState.db, GameState.save)
	if dough:
		GameState.save_game()
		hud.toast_later(tr("UI_DOUGH_GIVEN"), UiKit.ACCENT, "buy", "item:golden_dough", "dough")
		Sounds.haptic(30)
	# Akvaryum: tezgâha gelince bağış kutusu kendiliğinden toplanır; Nine söyler (ilk seferde tanka dokunmayı).
	# Altın hamurun sözü önce: o zaman kutunun parası bildirimle.
	var coins := _collect_aquarium()
	var line := ""
	var args: Array = []
	if dough:
		line = "UI_NINE_DOUGH"
		if coins > 0:
			hud.toast_later(tr("UI_AQUARIUM_GOT") % UiKit.format_int(coins), UiKit.ACCENT, "", "donation_box", "aquarium")
	elif not bool(GameState.save.flags.get(AQUARIUM_FLAG, false)) \
			and not Aquarium.fish(GameState.db, GameState.save).is_empty():
		line = "UI_NINE_AQUARIUM"
		GameState.save.flags[AQUARIUM_FLAG] = true
		GameState.save_game()
		if coins > 0:
			hud.toast_later(tr("UI_AQUARIUM_GOT") % UiKit.format_int(coins), UiKit.ACCENT, "", "donation_box", "aquarium")
	elif coins > 0:
		line = "UI_NINE_AQUARIUM_COINS"
		args = [UiKit.format_int(coins)]
	shop_panel.open_shop("", "", false, line, args)


## Buz Gölü'nde dükkân Dede'nin kızağıyla (Nine'nin kulübesi yok; docs/gdd.md §10.10): göl değişmeden açılır,
## satış da yapılır; Nine'nin karşılaması kızağı anar.
func _sled_shop(tab: String, look: String) -> void:
	if session.state != FishingSession.State.IDLE or _card_up():
		return
	Sounds.haptic(10)
	angler.stop()
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	shop_panel.open_shop(tab, look, false, "UI_NINE_SLED")


## Haritadan öteki göle (Buz Gölü ↔ ana göl; docs/gdd.md §10.10): ekran kararır, kayıtta kaldığı göl değişir, sahne
## baştan kurulur (yeni göl, yeni oturum), yeni sahne karanlıktan açılır (GameState.arriving).
func _travel_lake(target: String) -> void:
	var db := GameState.db
	if target == spot_id or session.state != FishingSession.State.IDLE or _card_up() or fade.busy() \
			or not IceLake.enabled() or not IceLake.is_open(db, GameState.save, target):
		return
	_stop_for_travel()
	fade.play(func() -> void:
		GameState.save.place = "" if target == db.main_spot else target
		GameState.save_game()
		_reload_lake())


## Sahne baştan kurulur (göl değişti ya da kaydın gölü artık bu değil: kayıt sıfırlandı, paket silindi).
func _reload_lake() -> void:
	GameState.arriving = true
	get_tree().reload_current_scene.call_deferred()


## Dükkân kapandı: tezgâhta açıldıysa Nine uğurlar (ipucu çubuğunda, sırayla uğurlama ve öğüt
## sözleri); takım çantasından uzaktan açıldıysa Nine yanında değil, susar.
func _on_shop_closed() -> void:
	var sold := _sold_here
	_sold_here = false
	# Uzaktan (takım çantası) ya da Buz Gölü'nde Dede'nin kızağıyla açıldı: Nine yanında değil, susar.
	if shop_panel.is_remote() or on_ice:
		return
	_nine_index = _nine_index % Nine.LINE_COUNT + 1
	_say(Nine.LINE_KEY % _nine_index, "nine")
	# Satıştan sonra geçiş reklamı (Kazı'nın yüzeye çıkışı gibi; Ersin, 27 Kasım 2026): dükkân kapanınca ekran kararır,
	# reklam karanlıkta. SAT'la uzaktan gelince reklam yolda çıkmıştır (_go_sell): 8 dakika dolmadan yine yok.
	if sold and Ads.interstitial_due() and not fade.busy():
		fade.play(func() -> void: _interstitial())


## Takım değişti (dükkânda satın alma ya da kuşanma; bir tekniğin ilk kamışı o tekniği ele verir):
## oturumun takımı ve oranları yenilenir (teknik değiştiyse gölgeler yeniden doğar).
func _on_gear_changed() -> void:
	var gear := _gear()
	_technique_pity(gear.technique)
	session.set_gear(gear)
	_refresh_status()


## Takım çantasında bir teknik seçildi (olta boşta; panel kapanınca gölgeler yeni tekniğin oranıyla
## doğmuş olur).
func _on_technique_selected(technique: String) -> void:
	if session.state != FishingSession.State.IDLE or not Economy.technique_ready(GameState.db, GameState.save, technique):
		return
	_hold("")
	GameState.save.technique = technique
	GameState.save_game()
	var gear := _gear()
	_technique_pity(gear.technique)
	session.set_gear(gear)
	hud.toast(tr("UI_TECH_" + technique), UiKit.TEXT, "tech_" + technique)


## Şans garantisi elindeki tekniğe göre (o teknikle gelebilen kademeler): teknik değişmeden önce
## verilir, gölgeler bu garantiyle yeniden doğar.
func _technique_pity(technique: String) -> void:
	session.set_pity_floor(_pity(zone_id, Techniques.resolve(technique)))


## Elindeki tekniğin kuşanılmış takımı (teknik hazır değilse şamandıranınki).
func _gear() -> GearStats:
	return Economy.gear_for(GameState.db, GameState.save, GameState.save.technique)


## Kova satıldı: para göstergesi ve Nine'nin sevinci.
func _on_sold(_coins: int) -> void:
	_refresh_status()
	nine.cheer()
	_sold_here = true


## Dede ve Nine'nin yüzleri (ipucu çubuğu, kart, dükkân) Ersin'in portrelerinden, sözün ifadesiyle
## (Moods). Portre yoksa yedek yüz modelden çekilir (birkaç kare sürer).
func _load_faces() -> void:
	if ItemArt.portrait("dede_smile") == null:
		var dede_face := await ElderBody.portrait(self, 192)
		if dede_face != null:
			hud.set_portrait(dede_face)
			card.dede_face = dede_face
	if ItemArt.portrait("nine_smile") == null:
		var nine_face := await NineBody.portrait(self, 192)
		if nine_face != null:
			hud.set_portrait(nine_face, "nine")
			shop_panel.set_face(nine_face)


# --- Reklamlar (A2) ---------------------------------------------------------------

## Reklamlar (Ersin'in kararı 4 Kasım 2026; kurallar AdRules, yükleme ve gösterme Ads): ilk sakin anda (olta boşken,
## kart, seçim ekranı, film ve kararma yokken: yeni oyunda açılış filminden hemen sonra; Apple ATT'yi oyunun başında
## arıyor) bir kez "Reklamlar hakkında" kartı, sonra Ads.start (onay, SDK,
## yükleme; kartı önceki oturumda görene hemen); kaçan balığın ve Dede'nin isteğinin teklif kartı. Satışın ve akvaryum
## kutusunun teklifi kendi panellerinde.
func _tend_ads(delta: float) -> void:
	if _ad_rescue_wait >= 0.0:
		_ad_rescue_wait -= delta
		if _ad_rescue_wait < 0.0:
			_offer_rescue()
	_ads_clock += delta
	if _ads_clock < ADS_EVERY:
		return
	_ads_clock = 0.0
	# Reklamlar başlamadan biten isteğin teklifi birikmez (sonradan eski istekler için kart çıkmasın).
	if not Ads.started:
		_ad_request_coins = 0
	if not _ads_calm():
		return
	if not Ads.started:
		if not Ads.available():
			return
		if not AdRules.notice_seen(AdRules.state(GameState.save.settings)):
			# İlk kez: oyunun ilk sakin anında kart (ısınma beklenmez); kapanınca reklamlar başlar.
			if Ads.needs_notice() and not _ad_notice_shown:
				_ad_notice_shown = true
				ad_notice.open_notice()
			return
		Ads.start()
		return
	# Oyuncu istatistikleri (1.2.2): "Reklamlar hakkında" kartını eski sürümde görmüş oyuncu satırı bir kez görür
	# (görmeden rapor gitmez).
	if Stats.needs_notice() and not _stats_notice_shown:
		_stats_notice_shown = true
		ad_notice.open_stats()
		return
	if _ad_request_coins > 0:
		var coins := _ad_request_coins
		_ad_request_coins = 0
		if Ads.offer_ok(AdRules.REQUEST):
			_ad_offer_coins = coins
			# Kart kapanınca saklanan bir atış ya da yürüyüş kendiliğinden başlamasın.
			_pending_cast = Dice.NO_POINT
			_forget_pickups()
			input.release_all()
			ad_offer.offer(AdRules.REQUEST, "UI_AD_REQUEST_TITLE",
					func() -> String: return tr("UI_AD_REQUEST_TEXT") % UiKit.format_int(coins),
					func() -> String: return tr("UI_AD_DOUBLE") % UiKit.format_int(coins), "requests")


## Teklif ve bildirim kartı için sakin bir an mı: olta boş, kart, kısa yakalama, film, kararma ve yürüyüş yok (panel
## açıkken _process buraya gelmez).
func _ads_calm() -> bool:
	return session.state == FishingSession.State.IDLE and not _card_up() and _quick_catch < 0.0 and _film == null \
			and not fade.busy() and not _choosing and not angler.is_walking() and not keeper.present() \
			and boss.present().is_empty() and _drilling <= 0.0


## "Reklamlar hakkında" kartı kapandı: ilk kez açıldıysa (Ayarlar'dan bilgi olarak değil) reklamlar başlar (AB'de
## Google'ın onay penceresi, iPhone'da izleme izni).
func _on_ad_notice_closed() -> void:
	if ad_notice.info:
		return
	Ads.accept_notice()
	Ads.start()


## Kaçan balık reklamla kurtarılmaya değer mi (AdRules.rescue_worth_offer: Nadir+, hikâyenin balığı değil, takımın
## taşıyabildiği) ve teklif şimdi yapılabilir mi (reklam yüklü, günlük sınır).
func _rescue_worth() -> bool:
	var info := session.last_lost
	if info.is_empty():
		return false
	return AdRules.rescue_worth_offer(int(info["rarity"]), GameState.db.rarity_index("rare"),
			bool(info.get("story", false)), int(info.get("too_big", 0))) and Ads.offer_ok(AdRules.RESCUE)


## Kaçan balığın teklif kartı (RESCUE_DELAY sonra): balığın resmi, nadirliği ve adı. Kart açıkken oyun donar (olta
## kaçışın beklemesinde kalır); bekleyen atış unutulur.
func _offer_rescue() -> void:
	var info := session.last_lost
	if info.is_empty() or not session.state in [FishingSession.State.LOST, FishingSession.State.IDLE] \
			or _card_up() or _film != null or fade.busy() or _panel_open() or not _rescue_worth():
		return
	var fish_id := str(info["fish"])
	_pending_cast = Dice.NO_POINT
	_forget_pickups()
	input.release_all()
	angler.stop()
	ad_offer.offer(AdRules.RESCUE, "UI_AD_RESCUE_TITLE",
			func() -> String: return tr("UI_AD_RESCUE_TEXT") % tr("FISH_" + fish_id),
			func() -> String: return tr("UI_AD_RESCUE"), "fish:" + fish_id, int(info["rarity"]))


## Teklif kartının reklamı sonuna kadar izlendi: kaçan balık tutulmuş sayılır (FishingSession.rescue: olağan
## yakalayış, catch olayı) ya da isteğin parası bir kez daha.
func _on_ad_rewarded(place: String) -> void:
	match place:
		AdRules.RESCUE:
			if session.rescue():
				Sounds.haptic(40)
		AdRules.REQUEST:
			var coins := _ad_offer_coins
			_ad_offer_coins = 0
			Ads.reward_coins(coins)


## Akvaryumun reklamı izlendi (AdRules.AQUARIUM): kutu toplanır, aynı para bir kez daha (Ads.reward_coins).
func _on_aquarium_ad() -> void:
	var coins := _collect_aquarium()
	Ads.reward_coins(coins)
	aquarium_panel.refresh()


## Ödüllü reklamın parası verildi (Ads.reward_coins): bildirim (panel açıksa kapanınca) ve göstergeler.
func _on_ad_coins(amount: int) -> void:
	hud.toast_later(tr("UI_AD_REWARD") % UiKit.format_int(amount), UiKit.ACCENT, "coins", "coin")
	_refresh_status()


## Ödüllü reklam yarıda kaldı: ödül yok (dükkânda Nine söyler).
func _on_ad_missed(place: String) -> void:
	if place != AdRules.SELL:
		hud.toast_later(tr("UI_AD_NO_REWARD"), UiKit.BAD, "error")


## Geçiş reklamı (AdRules: ilk 20 dakikadan sonra, en çok 8 dakikada bir; yalnızca oyuncunun başlattığı geçişte):
## harita geçişinde, sandalla, çayda, SAT'la Nine'ye giderken ve satıştan sonra dükkân kapanınca, ekran karanlıkken.
## Reklam açıkken oyun durur (kararma da: reklamdan sonra açılır).
func _interstitial() -> void:
	if Ads.interstitial_due():
		Ads.show_interstitial()


# --- Arayüz ----------------------------------------------------------------------

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.perf = bool(GameState.setting("perf", false))
	card = FishCard.new()
	layer.add_child(card)
	card.closed.connect(func() -> void:
		session.acknowledge()
		# Gölün Bekçisi'nin kartı kapandı: ilk seferde bitiş filmi.
		if _ending_due:
			_ending_due = false
			_play_ending())
	card.release_requested.connect(_on_card_release)
	settings_panel = SettingsPanel.new()
	layer.add_child(settings_panel)
	settings_panel.rank_up_requested.connect(_debug_rank_up)
	settings_panel.time_requested.connect(_debug_time)
	settings_panel.weather_requested.connect(_debug_weather)
	settings_panel.love_requested.connect(_debug_love)
	settings_panel.finish_request_requested.connect(_debug_finish_request)
	settings_panel.secret_requested.connect(_debug_secret)
	settings_panel.story_requested.connect(_replay_story)
	settings_panel.ending_requested.connect(_replay_ending)
	shop_panel = ShopPanel.new()
	layer.add_child(shop_panel)
	shop_panel.spot_id = spot_id
	shop_panel.gear_changed.connect(_on_gear_changed)
	shop_panel.sold.connect(_on_sold)
	shop_panel.closed.connect(_on_shop_closed)
	shop_panel.visibility_changed.connect(_sync_music)
	book_panel = BookPanel.new()
	book_panel.spot_id = spot_id
	layer.add_child(book_panel)
	# Defterin Gölün Sırrı görünüşünde okunan mektup yeniden açılır (Dede konuşmaz).
	book_panel.letter_requested.connect(func(n: int) -> void: letter_panel.open_letter(n))
	map_panel = MapPanel.new()
	map_panel.spot_id = spot_id
	layer.add_child(map_panel)
	# Bölge kartı haritanın üstünde (ondan sonra eklenir); GİT haritayı da kapatır.
	zone_panel = ZonePanel.new()
	zone_panel.spot_id = spot_id
	layer.add_child(zone_panel)
	map_panel.zone_requested.connect(func(id: String) -> void: zone_panel.open_zone(id, id == zone_id, in_boat, angler.pos2()))
	map_panel.lake_requested.connect(func(target: String) -> void:
		map_panel.close_panel()
		_travel_lake(target))
	zone_panel.travel_requested.connect(func(id: String) -> void:
		map_panel.close_panel()
		_travel(id))
	technique_panel = TechniquePanel.new()
	technique_panel.spot_id = spot_id
	layer.add_child(technique_panel)
	technique_panel.technique_selected.connect(_on_technique_selected)
	technique_panel.shop_requested.connect(func(technique: String) -> void:
		var far := in_boat or angler.global_position.distance_to(nine.global_position) > SHOP_NEAR
		if on_ice:
			_sled_shop("extra" if technique == "trap" else "rod", GameState.save.technique if technique == "trap" else technique)
			return
		# Tuzak Ekstra sekmesinde (bakılan teknik elindeki).
		if technique == "trap":
			shop_panel.open_shop("extra", GameState.save.technique, far)
		else:
			shop_panel.open_shop("rod", technique, far))
	technique_panel.trap_requested.connect(_place_trap)
	technique_panel.trap_move_requested.connect(_move_trap)
	# Takım paneli çantanın üstünde; kapanınca çanta yeni takımı gösterir.
	loadout_panel = LoadoutPanel.new()
	layer.add_child(loadout_panel)
	technique_panel.loadout_requested.connect(loadout_panel.open_loadout)
	loadout_panel.gear_changed.connect(_on_gear_changed)
	loadout_panel.closed.connect(func() -> void:
		if technique_panel.visible:
			technique_panel.refresh())
	loadout_panel.shop_requested.connect(func(technique: String) -> void:
		technique_panel.close_panel()
		if on_ice:
			_sled_shop("rod", technique)
			return
		var far := in_boat or angler.global_position.distance_to(nine.global_position) > SHOP_NEAR
		shop_panel.open_shop("rod", technique, far))
	trap_panel = TrapPanel.new()
	layer.add_child(trap_panel)
	trap_panel.remove_requested.connect(_on_trap_remove)
	trap_panel.collect_requested.connect(_collect_trap)
	wardrobe_panel = WardrobePanel.new()
	layer.add_child(wardrobe_panel)
	wardrobe_panel.chosen.connect(_on_character_chosen)
	wardrobe_panel.outfit_chosen.connect(_on_outfit_chosen)
	aquarium_panel = AquariumPanel.new()
	layer.add_child(aquarium_panel)
	aquarium_panel.collect_requested.connect(func() -> void:
		_collect_aquarium()
		aquarium_panel.refresh())
	day_panel = DayPanel.new()
	layer.add_child(day_panel)
	day_panel.tea_requested.connect(_on_tea)
	day_panel.reroll_requested.connect(_on_reroll)
	tasks_panel = TasksPanel.new()
	tasks_panel.spot_id = spot_id
	layer.add_child(tasks_panel)
	tasks_panel.reroll_requested.connect(_on_reroll)
	# Bugün panelinin özet satırındaki GÖREVLER.
	day_panel.tasks_requested.connect(func() -> void:
		day_panel.close_panel()
		tasks_panel.open()
		_mark_requests_seen()
		_mark_steps_viewed())
	bucket_panel = BucketPanel.new()
	layer.add_child(bucket_panel)
	bucket_panel.release_requested.connect(_on_bucket_release)
	bucket_panel.release_all_requested.connect(_on_bucket_release_all)
	bucket_panel.sell_requested.connect(_go_sell)
	# Mektup defterin üstünde (defterden yeniden okunur).
	letter_panel = LetterPanel.new()
	layer.add_child(letter_panel)
	letter_panel.closed.connect(_on_letter_closed)
	# Reklamlar: teklif kartı, "Reklamlar hakkında" (Ayarlar'dan bilgi olarak da: ayarların üstünde) ve lisanslar
	# (onun üstünde).
	ad_offer = AdOfferPanel.new()
	layer.add_child(ad_offer)
	ad_offer.rewarded.connect(_on_ad_rewarded)
	ad_notice = AdNoticePanel.new()
	layer.add_child(ad_notice)
	ad_notice.closed.connect(_on_ad_notice_closed)
	license_panel = LicensePanel.new()
	layer.add_child(license_panel)
	ad_notice.licenses_requested.connect(license_panel.open)
	# Destekçi Paketi: dükkânın Ekstra sekmesindeki karttan (dükkânın üstünde).
	supporter_panel = SupporterPanel.new()
	layer.add_child(supporter_panel)
	shop_panel.supporter_requested.connect(supporter_panel.open_supporter)
	# Haritada paketsizin Buz Gölü düğmesi: yalnızca bilgi (paketin paneli; ısrar yok).
	map_panel.supporter_requested.connect(supporter_panel.open_supporter)
	supporter_panel.options_changed.connect(_sync_supporter)
	Purchases.purchased.connect(_on_purchased)
	settings_panel.privacy_requested.connect(ad_notice.open_info)
	aquarium_panel.ad_rewarded.connect(_on_aquarium_ad)
	# Tanktaki balığın şeridinde DEFTER: akvaryum kapanır, defter o türün sayfasında; defter kapanınca akvaryum döner.
	aquarium_panel.book_requested.connect(func(id: String) -> void:
		aquarium_panel.close_panel()
		_book_from_aquarium = true
		book_panel.open_book(id))
	book_panel.closed.connect(func() -> void:
		if _book_from_aquarium:
			_book_from_aquarium = false
			aquarium_panel.open())
	Ads.coins_rewarded.connect(_on_ad_coins)
	Ads.reward_missed.connect(_on_ad_missed)
	# Rehber en son: açıldığı panelin (ayarlar, çanta, dükkân) üstünde çizilir; kapanınca o açık kalır.
	guide_panel = GuidePanel.new()
	layer.add_child(guide_panel)
	settings_panel.help_requested.connect(_open_guide)
	technique_panel.help_requested.connect(_open_guide)
	shop_panel.help_requested.connect(_open_guide)
	# Açılış filminin örtüsü panellerin de üstünde (kararmanın altında).
	story_panel = StoryPanel.new()
	layer.add_child(story_panel)
	story_panel.line_started.connect(func(index: int) -> void:
		if _film != null:
			_film.shot(index))
	story_panel.finished.connect(_end_intro)
	# Jenerik (bitiş filminden sonra) filmin örtüsünün üstünde.
	credits_panel = CreditsPanel.new()
	layer.add_child(credits_panel)
	credits_panel.finished.connect(_on_credits_finished)
	photo = PhotoMode.new()
	layer.add_child(photo)
	photo.closed.connect(_on_photo_closed)
	settings_panel.photo_requested.connect(func() -> void: _open_photo(false))
	card.photo_requested.connect(func() -> void: _open_photo(true))
	var top := CanvasLayer.new()
	top.layer = 20
	add_child(top)
	fade = Fade.new()
	top.add_child(fade)
	hud.book_pressed.connect(func() -> void:
		# Balık eldeyken (kısa yakalama): önce biter, balık kovada (panel açıkken seçim donup boş ele kalmasın).
		_end_quick_catch()
		input.release_all()
		book_panel.open_book())
	hud.shore_pressed.connect(func() -> void:
		if session.state == FishingSession.State.IDLE and not _card_up():
			_return_to_shore())
	hud.map_pressed.connect(func() -> void:
		_end_quick_catch()
		if session.state != FishingSession.State.IDLE or _card_up():
			return
		input.release_all()
		angler.stop()
		_pending_cast = Dice.NO_POINT
		_forget_pickups()
		map_panel.open_map(angler.pos2(), zone_id, _map_marks()))
	hud.release_pressed.connect(_on_quick_release)
	hud.bucket_pressed.connect(func() -> void:
		_end_quick_catch()
		if session.state != FishingSession.State.IDLE or _card_up() or _film != null:
			return
		input.release_all()
		angler.stop()
		_pending_cast = Dice.NO_POINT
		_forget_pickups()
		bucket_panel.open())
	hud.world_pressed.connect(func() -> void:
		_end_quick_catch()
		if session.state != FishingSession.State.IDLE or _card_up() or _film != null:
			return
		input.release_all()
		angler.stop()
		_pending_cast = Dice.NO_POINT
		_forget_pickups()
		# İstek kartları Görevler panelinde: Bugün paneli rozeti söndürmez (yalnızca özet satırı).
		day_panel.open())
	hud.tasks_pressed.connect(func() -> void:
		_end_quick_catch()
		if session.state != FishingSession.State.IDLE or _card_up() or _film != null:
			return
		input.release_all()
		angler.stop()
		_pending_cast = Dice.NO_POINT
		_forget_pickups()
		tasks_panel.open()
		_mark_requests_seen()
		_mark_steps_viewed())
	hud.technique_pressed.connect(func() -> void:
		if session.state != FishingSession.State.IDLE or _card_up():
			return
		input.release_all()
		angler.stop()
		_pending_cast = Dice.NO_POINT
		_forget_pickups()
		technique_panel.open())
	hud.settings_pressed.connect(func() -> void:
		_end_quick_catch()
		input.release_all()
		session.release()
		_stop_loops()
		_cancel_drill()
		# Hikâye yalnızca olta boşken yeniden izlenir (film iskelede baştan oynar).
		settings_panel.story_ready = session.state == FishingSession.State.IDLE and not _card_up() and _film == null
		settings_panel.photo_ready = settings_panel.story_ready and not fade.busy()
		settings_panel.open())
	hud.action_down.connect(func() -> void: input.pointer(InputRouter.BUTTON_POINTER, true))
	hud.action_up.connect(func() -> void: input.pointer(InputRouter.BUTTON_POINTER, false))
