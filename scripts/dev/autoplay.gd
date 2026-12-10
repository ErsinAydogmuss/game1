extends Node
## Geliştirici aracı (yalnızca debug): kayda dokunmadan botla oynar, ekran görüntüsü alır ve
## çıkar. Bot gerçek bir telefon gibi dokunma olayları gönderir (Input.parse_input_event).
## Ekran gerektirir (headless çalışmaz); --fixed-fps ile oyun zamanı sabit akar:
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 \
##     --audio-driver Dummy --resolution 1280x720 --fixed-fps 30 -- --autoplay --scenario=controls \
##     [--shots=/mutlak/yol] [--locale=tr] [--safe-inset=130]
## Senaryolar:
##   controls: kontrollerin denemesi; KONTROL satırları TAMAM olmalı (Dede'ye dokun konuşsun,
##     Nine'ye dokun selam versin, sandala dokun Dede konuşsun (atış yok), yürü, kıyı yolundan dolaş,
##     Dede'nin yanından ve dükkânın önünden geç, yürüme halkası (sürükle → yürür, az itince yavaş,
##     bırakınca durur, dokunmak yürütmez, dışı oyuna geçer, defter açıkken çalışmaz, olta sudayken yok),
##     at, geri sar, gölgeyi korkut, gölgeyi çek, erken
##     dokunuş, ekranın her yeri VUR, basılı tut tut, kart açıkken atış yok, patlamada bırakmazsa
##     kopar, 8 sn'de yeni balık, düğme boyu ve güvenli alan).
##   first: ilk açılış; senaryolu ilk balık (ekran görüntüleri; 45 sn denetimi).
##   hero: balıkçı, Dede ve Nine yakın çekim (kamerayı bot sürer): Dede konuşur, ikisi, dükkân,
##     Nine selam verir, atış, bekleme, çekme, balığı gösterme, Dede sevinir.
##   fish: bütün türler elde ve kartlarıyla, sonra ayarlar paneli (görsel denetim; kurallar işlemez);
##     --fish=<kimlik> yalnızca o tür.
##   shop: Nine'nin dükkânı (KONTROL satırları): dokununca açılır, para yetmezse ve rütbe tutmazsa
##     satın alınmaz, satın al ve kuşan, yem al, kova dolunca Dede uyarır, doluyken atılmaz (eylem
##     düğmesi SAT): iskelede dükkân hemen açılır, sazlıktan ekran kararıp tezgâha gelinir; hepsini
##     sat, son yem bitince solucana döner; sekme görüntüleri.
##   rarity: nadirlik ipuçları (görsel denetim): her nadirlikten bir gölge yan yana (pırıltı, ışıltı,
##     kabarcık), sonra her nadirliğin rozeti; gri tonlamalı kopyayla renk körü denetimi yapılır.
##   map: harita ve hızlı geçiş (KONTROL satırları): ilk balıktan önce harita düğmesi yok; rütbe
##     atlayınca yeni bölge açılır (bildirim, Dede, nabız); haritaya dokun → açılır; ayarların
##     geliştirme düğmeleri (+1.000, +10.000 para, RÜTBE +1 iki kez: panel açıkken bildirim yok,
##     kapanınca rütbe ve kayalık burun); her açık bölgenin rozetine dokun → ekran kararır, balıkçı
##     oraya geçer, gölgeler gelir; kilitli bölgeye geçilmez; en yüksek rütbede RÜTBE +1 pasif.
##   boat: sandal (KONTROL satırları): sandal yokken Dede Nine'yi söyler; Nine'den sandalı al; iskeledeki
##     sandala dokun → ekran kararır, derin ortada sandaldasın; yürünmez, dokunuş atıştır; yayını tut;
##     haritadan sıradaki şamandıra; "Kıyıya dön" → iskele; sandalda kova dolunca SAT → kıyı, dükkân.
##   technique: teknikler (KONTROL satırları; telefon oranında ve --safe-inset=130 ile): rütbe 2'den
##     önce teknik düğmesi yok; rütbe atlayınca spin açılır (bildirim, Dede, nabız); teknik düğmesi →
##     Takım Çantası (spin "Nine'de") → dükkân spin kamışlarında; ilk spin kamışı → spin ele geçer,
##     gölgeler yırtıcı, Dede nasıl oynandığını söyler; spinde basılı tut → yem gelir, yırtıcı peşine
##     düşer, dur-kalk → saldırır (basılıyken kendiliğinden takılır, bırakılmışken VUR); sazlıkta
##     bekleyen yem takılır; çantadan şamandıraya dönülür. Dip: rütbe 4'te açılır, dip kamışı, uzağa
##     atış ve sehpa, zil tek tük (koklama) ve durmadan (koşu), koklarken dokunmak kaçırır, aynalı sazan.
##     Spin ile dip arasında tuzak bölümü (aşağıda trap), sonra sinek ve sandalda dip.
##   fly: yalnızca technique'in sinek bölümü (rütbe 6'nın kaydından; hızlı deneme).
##   trap: kerevit tuzağı (KONTROL satırları; telefon oranında ve --safe-inset=130 ile): rütbe 3'te açılır,
##     çantada tuzak satırı → Nine'nin Ekstra sekmesi, ilk tuzak; iskelede kurulmaz; sazlıkta "Tuzak bırak"
##     (uçar, sığ suya düşer); boş tuzağa dokun → panel; saat ileri alınır → rozet, dokun → kovaya ve
##     yeni tür kartı; üst sınır; kova dolunca kalanı tuzakta; saat geri alınınca kayıp yok; uzaktaki
##     tuzağa dokununca balıkçı yürür ve toplar; haritada tuzak; boş tuzak kaldırılır.
##   tour: gezi (hız ölçümü): ayarlarda "Bölgeleri ve teknikleri aç" (geliştirme düğmesi) ve sürüm yazısına 5
##     dokunuş (ölçüm açılır: sol üstte FPS, çizim, üçgen); sonra her bölgenin atış noktasına ve
##     sandalla derin ortaya geçer; her yerde ÇİZİM satırı (çizim ve üçgen sayısı) ve ekran görüntüsü;
##     KONTROL: her yerde en çok TOUR_DRAWS çizim.
##   video: v0.6 tanıtımı, yuva ve kişilik (--write-movie ile kaydedilir): yeni oyunda "Balıkçını seç" (oğlan),
##     film başlar ve atlanır; dönen bir oyuncunun kaydı: yeni türün kartından fotoğraf (polaroid), Tekir mırlar,
##     acıkır, yer ve hasır şapka getirir; dolapta kıyafetler; tezgâhta akvaryum ve TOPLA; akşam Ayarlar'dan
##     fotoğraf modu (kamera döner, çiçekli çerçeve).
##   reels: Instagram Reels reklamının çekimi (--write-movie ile; tools/reels_ad.py dikey videoyu kurgular):
##     rütbe 9'un oyuncusu. İskelede Nine ve Dede yakın çekim, uzaklaşan geniş çekim; nilüferli koyda
##     altın sazan, kayalık burunda spinle turna, sazlıkta dolu tuzak ve dipte aynalı sazan, dere ağzında
##     sinekle alabalık, haritadan sandalla derin ortaya, efsanevi mersin (Dede haber verir) ve "Göle
##     bırak", defter. Kamerayı bot yönetir (aksiyon ortadaki kare kırpmada kalır); önemli anlar
##     günlüğe "REELS MARK <kare> <çekim>.<olay>" diye yazılır. --reels-only=gold,legend: yalnızca o çekimler.
##     --reels-set=v05 (Dalga 4'ün iki videosu, "gece" ve "sir" kesimleri): akşamdan geceye iskele (saat hızla
##     akar), fenerli gece, nilüferli koyda Ay Turnası, fırtınalı gecede derin ortada Kocabaş; sisli gecede sazlıkta
##     şişe ve mektup, defterde haritanın dört parçası ve X, haritada X, X'te sandalın yanından geçen dev gölge,
##     Gölün Bekçisi belirir, dalar ve misinayı koparır (tutulmaz).
##   rods: kamışlar ve makaralar (görsel denetim; KONTROL satırları): dükkândaki kamışlar teknik teknik
##     adlarıyla yan yana, makaralar yakından (çıkrık ve sinek makarası); elde kuşanılan kamış ve
##     makara, dipte sehpadaki kuşanılan dip kamışı (zil ucunda).
##   guide: "Nasıl oynanır?" rehberi (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN):
##     rütbe 3'ün oyuncusu. Ayarlar "Nasıl oynanır?" düğmesiyle küçülmeden sığar; düğme → rehber ilk
##     sayfada, ayarların üstünde. İLERİ ile baştan sona her sayfa: küçülmeden sığar, düğmeler büyük ve
##     güvenli alanda, panelin boyu aynı, karolar düzenin boyunda, metin, başlık ve alttaki satır karoya
##     sığar; ekran görüntüsü. Son sayfada İLERİ pasif; sekmeye dokununca o sayfa; kilitli teknik ve
##     bölgede rütbe hapı; rehber kapanınca ayarlar açık. Takım Çantası'nda "?" → Teknikler sayfası,
##     rehber kapanınca çanta açık. Dükkân: çantadan uzaktan açılan dükkânın Kamış sekmesinde ve
##     tezgâhtaki dükkânın Kamış, Ekstra, Takım ve Kova sekmelerinde "?" o sekmenin sayfası; rehber
##     kapanınca dükkân açık, Nine veda etmez (dükkân kapanınca uğurlar; uzaktan açılmışsa susar).
##     Dede'ye dokundukça öğütler; sonuncusu rehberi söyler.
##   world: canlı dünya (KONTROL satırları; telefon oranında ve --safe-inset=130 ile): saat akar (öteki
##     senaryolarda donuk: eski görüntüler sabah ışığında). Saat çipi üst ortada, haplara ve sağ üstteki
##     düğmelere binmez, sabahı gösterir; saat oyun akarken ilerler, ayarlar açıkken durur; geliştirme
##     düğmeleri: VAKİT + (öğle, sonra akşam ve gece: bildirim panel kapanınca, yalnızca sonuncusu), HAVA
##     (bugünün havası, çipte ikonu); Ay Turnası gündüz yok, gece nilüferli koyda defterde oranıyla; iskelede
##     gece ve havanın ikonuyla en çok TOUR_DRAWS çizim.
##   release: tut-bırak ve göl sevgisi (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN):
##     dolu kovaya dokun → Kova paneli küçülmeden sığar; BIRAK (en küçüğü, sevgi, para aynı), HEPSİNİ BIRAK
##     (önce "Emin misin?"), seviye bildirimi ve Dede; yeni tür kartında "Göle bırak"; olta sudayken kovaya
##     dokunmak oyuna geçer; dipte çöp (bildirim, sevgi, Dede); paneldeki SAT Nine'nin Kova sekmesine götürür.
##   story: açılış filmi ve hikâyenin devamı (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN):
##     yeni oyunda film (arayüz gizli, ATLA güvenli alanda, sözler, Bekçi'nin dev gölgesi, hediye), Ayarlar'da HİKÂYE,
##     rütbe 3'te Dede'nin hikâyesi (ayrıntı: CLAUDE.md).
##   film: açılış filminin videosu (dokunuşsuz, kendi hızında; Movie Maker ile).
##   tasks: Görevler (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN): sağ üstte Görevler düğmesi
##     (rütbe 1'de de), panel küçülmeden sığar (ilk adımlar, istekler kilitli); rütbe 2'yi getiren balıkla "Görev tamam",
##     rozet; panelde istekler ve değiştir; iskelede rozetle çizim sınırı.
##   requests: Dede'nin istekleri (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN): rütbe 2'de
##     istekler, rozet, Dede; Bugün paneli; biten istek; bırakma isteği (zar getirmediyse bot bir yuvayı çevirir);
##     değiştir; yeni gün; yağmur isteği; rehberin "Göl yaşıyor" sayfası.
##   secret: Gölün Sırrı (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN): şişeler ve mektuplar
##     (yürüyerek, sandaldan), defterin Gölün Sırrı görünüşü, altın istekler ve harita parçaları, altın hamur, X.
##   keeper: Gölün Bekçisi ve final (KONTROL satırları; telefon oranında ve --safe-inset=130 ile; TR ve EN): final
##     hazır kayıt (6 mektup, 4 parça, altın hamur; rütbe 13, dip kamışı ve sandal). Dede "bu gece sis basacak";
##     Bugün panelinde gecenin sisi; X'te gündüz Dede "gece gelir"; gece sisli, fırtına yok; X'te şamandırayla Dede
##     "dip kamışı"; dipte at → Bekçi belirir (bildirim, Dede, müziği), takıma o gelir, koklarken dokunmak onu
##     kaçırmaz, koşuda VUR. İlk çekişmede dalışta basılı tutulur: misina kopar, Dede "geri gelecek", 25 sn sonra
##     yine gelir ("geri geldi"); ikinci çekişmede dalış uyarısında ipucu BIRAK, iki dalış, tutulur → elde
##     gösterilmez, Masalsı kart ("Göle bırak"); kart kapanınca bitiş filmi (5 çekim; şafakta balıkçı iskelede,
##     saat sabah; göl çiçek açar), jenerik (ATLA). Sonra: final gecesi bitti, defterde Bekçi, Ayarlar'da BİTİŞ
##     (yeniden izlenir, saat değişmez), kendiliğinden sisli gecede X'te Bekçi yine gelir (Dede "yine göründü").
##     Her çekimde ÇİZİM ≤ TOUR_DRAWS.
##   aquarium: akvaryum (Dalga 5). Boş tank: tezgâhta balık yok, tanka dokun → panel küçülmeden sığar, "Tank boş",
##     TOPLA pasif; deftere türler girince tezgâhın tankında en değerli 5 balık, iskelede ÇİZİM ≤ TOUR_DRAWS; tanka
##     dokun → panelde her satılan türün en irisi yüzer (mersin yok), 3 saat sonra kutu üst sınırda ("doldu"), TOPLA
##     → para, kutu boş; Nine'ye dokun → dükkân açılır (akvaryum değil), kutu kendiliğinden toplanır; tanka dokunmuş
##     oyuncuya Nine bıraktıkları parayı söyler, tanka hiç dokunmamışa bir kez tanka dokunmayı; telefon oranında,
##     --safe-inset=130, TR ve EN.
##   cat: Tekir (Dalga 5). Oturum başında balıkçının yanında; balıkçı karada yürüyünce peşinden gelir; dokun → mırlar
##     (kalpli balon, Dede tanıştırır, balıkçı yürümez); yeterince balık tutulunca acıkır (balıklı balon, Dede söyler);
##     kova boşken dokun → yemez (Dede söyler); kovada üç balık → en ucuzunu yer (bildirim, Dede); balıkçı başka
##     bölgeye geçince evine döner, iskeleye dönünce yine gelir; sandala binince evine; iskelede ÇİZİM ≤ TOUR_DRAWS
##     (temiz, ve yağmurda Dede konuşurken); telefon oranında, --safe-inset=130, TR ve EN.
##   character: karakter seçimi ve dolap (Dalga 5). Yeni oyunda filmden önce "Balıkçını seç" (kapatma yok, küçülmeden
##     sığar, düğmeler ≥122 ve güvenli alanda; film henüz yok); oğlanı seç → kayıtta, gövde oğlan, film başlar (ATLA);
##     balıkçıya dokun → dolap (oğlan seçili), kıza geç → gövde hemen değişir, panel açık; iskelede iki görünüşte de
##     ÇİZİM ≤ TOUR_DRAWS; telefon oranında, --safe-inset=130, TR ve EN.
##   outfits: kıyafetler (Dalga 5). Rütbe 3'e gelince iki yeni kıyafet bir kez duyurulur (bildirim), Dede dolabı
##     söyler; balıkçıya dokun → dolap yeni kıyafetin sekmesinde (Şapka; karoda "Yeni!", Yelek'te rozet), küçülmeden
##     sığar, düğmeler ≥122 ve güvenli alanda; kilitli karo şartını yazar, giyilmez; kırmızı şapka ve yelek giyilir
##     (kayıt, gövdenin şapkası, malzemede yeleğin rengi); sekmede rozet söner; panelin boyu sekmelerde aynı; Olta
##     sekmesi; iskelede kıyafetle ÇİZİM ≤ TOUR_DRAWS; Tekir'in beşinci beslemesi hasır şapka getirir (bildirim);
##     oğlana geçince kıyafet aynen; telefon oranında, --safe-inset=130, TR ve EN.
##   photo: fotoğraf modu (Dalga 5). Ayarlar'ın kamera düğmesi → fotoğraf modu (arayüz gizli, oyun donuk, dünyadaki
##     2B yazılar görüntüye girmez, düğmeler ≥122 ve güvenli alanda); sürükle → kamera döner ve eğilir; yakınlaştır;
##     polaroid ve eski kâğıt çerçeve; deklanşör → user://photos'ta PNG, boyu görüntünün boyu, düğmeler fotoğrafa girmez; çıkışta
##     kamera eski açısında, arayüz geri; balık kartının kamera düğmesi → kart gizli, balık elde; çıkınca kart geri;
##     telefon oranında, --safe-inset=130, TR ve EN.
##   supporter: Destekçi Paketi (D3; sahte mağaza; telefon oranında ve --safe-inset=130 ile): paketsiz dolapta kaptan
##     şapkası kilitli, fotoğrafta altın çerçeve yok, geçiş reklamının sırası gelmiş; Nine'nin Ekstra sekmesinde
##     paketin kartı (fiyatıyla) → Destekçi paneli (içindekiler, SATIN AL · fiyat, GERİ YÜKLE; sığar); vazgeçme, ödeme
##     bekliyor, hata, mağaza yok (YİNE DENE), boşa GERİ YÜKLE; SATIN AL → paket, fular, boya, Dede, geçiş reklamı yok;
##     süslerin düğmeleri; dükkân kapanınca teşekkür ve üç kıyafetin duyurusu; iskelede çizim (fular ve boya çizim
##     eklemez); dolapta paketin kıyafetleri giyilir; altın çerçeve; geliştirme düğmesiyle paket silinince eski hâl.
##   ice: Buz Gölü (B1; Destekçi Paketi, docs/gdd.md §10.10; telefon oranında ve --safe-inset=130 ile). Göl değişince
##     sahne baştan kurulur: bot köke taşınır (AutoplayBot), yeni sahneye bağlanır. Paketsiz haritanın göl düğmesi
##     Destekçi panelini açar (göl aynı); paketli rütbe 4'te rütbeyi söyler (geçilmez); rütbe 5'te GİT: ekran kararır,
##     buzda açılır (kayıtta), Dede kovanın üstünde, Nine, dükkân ve Tekir yok, çizim ≤150; buza dokununca yürünür
##     (atış yok), AT'ta Dede "yakında"; kova dolunca SAT → Dede'nin kızağı (dükkân yerinde, Kova sekmesi, satış);
##     haritada Köy Gölü düğmesiyle dönüş; yine buza, paket silinince ana gölde açılır.
##   ads: reklamlar (A2; sahte sağlayıcı "reward", sonra "fail"). Isınmadan önce kart yok; 3. balıktan sonra
##     "Reklamlar hakkında" kartı (küçülmeden sığar, politika ve ANLADIM), ANLADIM → reklamlar başlar; satıştan sonra
##     Kova sekmesinde "Reklam izle: 2 katı" (reklam açıkken oyun durur, ses kısılır; para bir kez daha, Nine söyler;
##     bekleme süresinde yine teklif yok); akvaryumun kutusunda 2 katı (panel küçülmeden sığar); Dede'nin isteği
##     bitince olta boşken teklif kartı (2 katı); kaçan Nadir turna: 0,5 sn sonra teklif kartı (resmi, nadirliği,
##     adı), reklamla tutulur (kart, kova, defter); Sıradan balık kaçınca teklif yok; reklam yarıda kalınca ödül yok
##     (bildirim); geçiş reklamı ilk 20 dakikada yok, sonra harita geçişinde ekran karanlıkken, 8 dakika dolmadan yine
##     yok, çayda da; Ayarlar'da Dil satırında GİZLİLİK (panel küçülmeden sığar) → kart bilgi olarak (politika, reklam
##     seçimleri, lisanslar), LİSANSLAR → Godot'nun lisansı, yazı tipleri, kitaplıklar, Google'ın şartları, tam metin;
##     telefon oranında, --safe-inset=130, TR ve EN.
##   store: mağaza ekran görüntüleri (A4; docs/magaza/yayin.md). Orta oyundan bir kayıt (rütbe 10, on üç tür,
##     tekniklerin takımı, sandal, göl sevgisi en üstte); oyunun kamerası ve arayüzüyle sekiz sahne: store_1 iskele
##     (olta boşta, yayının iri gölgesi önde, Dede "büyük gölge"), store_2 yayınla çekişme, store_3 nilüferli koyda
##     tutulan altın sazanın kartı, store_4 harita, store_5 fenerli gece, store_6 Gölün Bekçisi (final gecesi, sisli
##     X, dip; adaylar a, b, c), store_7 akvaryum, store_8 Nine'nin dükkânı (Makara). Boyutu pencere verir: iPhone 6,9"
##     2868×1320 (--safe-inset=130), iPad 13" 2752×2064, Play 1920×1080.
##   perf: telefonda kasma, takılma ve bellek ölçümü (docs/performans-notlari.md; Kazı'nın perf senaryosu). --fixed-fps
##     olmadan çalıştır (kare süresi gerçek saatle ölçülür: Godot'nun delta'sı tek karelik takılmaları gizler). Rütbe en
##     yüksek, bütün bölgeler, sandal, tekniklerin kamışları. Sonuçlar "PERF" satırları; 16,7 ms'yi ve son 30 karenin
##     2,5 katını aşan kareler "PERF_KARE" (o anki olayla). Bölümler (--part=):
##       (yok) yerler: iskele, çekişme (misina suda), her bölgenin atış noktası, sandal, gece, yağmur, dükkân, defter,
##         akvaryum, dolap, harita: her biri 90 kare (kare süreleri, çizim sahne + gölge + arayüz, üçgen).
##       cold: ilk kez olanlar (ilk balık ve kartı, kedi, paneller, fotoğraf modu, her bölge, sandal, teknikler, vakitler,
##         havalar, göl sevgisi): her olayın "PERF_SAAT" satırı (tools/shader_compiles.py derlemeleri onunla eşler) ve
##         en uzun karesi "PERF_OLAY".
##       soak: --seconds= (varsayılan 900) gerçek saniye durmadan oyna: bölgeden bölgeye, her bölgede balık, satış, vakit
##         akar ve atlanır, hava döner, paneller; her PERF_LOG sn "PERF_BELLEK" (statik bellek, nesne, düğüm, sahipsiz
##         düğüm, kaynak, doku, tampon): sızıntı varsa tur tur artar.
##       idle: 100 sn iskelede boşta (saat akar): arada gelen işler kare kaçırtıyor mu.
##       resize: pencere boyu 120 kez değişir (reklamdan, başka uygulamadan dönüş gibi); bellek artmamalı.
##     --graphics=low|medium|high: grafik kalitesi (GraphicsRules; ölçek ancak büyük pencerede: --resolution 2400x1080).
##     Ekran kartı nesneleri: tools/gl_count.c (LD_PRELOAD); gölgelendirici derlemeleri: tools/shader_compiles.py.
## Bot dünyayı hazırlar (gölgeleri yerleştirir, türünü seçer); oyun kuralları aynen işler.

const WORLD_SEED := 4242
const HZ := FishingRules.HZ
## Gezide bir bakıştaki çizim sınırı (telefon hedefi; CLAUDE.md "Çizim sayısı").
const TOUR_DRAWS := 150
## Balık gölgesinin suya en düşük parlaklık karşıtlığı (1 − gölge / su; world senaryosu, her vakit ve havada).
const LOOK_CONTRAST := 0.25

var main: Node
var _shots_dir: String = ""
var _scenario: String = "controls"
var _locale: String = ""
var _inset: float = 0.0
## fish senaryosunda yalnızca bu tür (--fish=<kimlik>; boşsa hepsi).
var _only_fish: String = ""
var _overlay: Control
var _finger_pos: Dictionary = {}
var _results: Array[String] = []
## Bir kez alınan ekran görüntüleri (_shot_once).
var _taken: Dictionary = {}
## Son çekişmede balık sudan sıçradı mı (_reel_like_player).
var _seen_jump: bool = false
## Çekişmede balık (şamandıra, gölge) karaya ya da iskeleye çıktı mı (_reel_like_player; çağıran sıfırlar).
var _fight_on_land: bool = false
## true iken dokunuşların izi çizilmez (yakın çekimde Dede'ye dokunmak, son kartın arka planı).
var _hide_fingers: bool = false
## _shadow_at öteki gölgeleri buraya bırakır (sıra, konulan balığın yeri → nokta); geçersizse iskelenin
## çevresindeki sabit yerlere.
var _park_fn: Callable = Callable()

## Reels: çekimler sırasıyla (--reels-only= ile bir kısmı), yakın çekimlerin eğimi (yüzler görünsün)
## ve efsanevi çekişmede bırakma gecikmesi (kare; geç bırakan oyuncu: gerilim kırmızıya çıkar, "BIRAK!").
## Çırpınma 0,5 sn'lik uyarıyla başlar (ReelModel WARN): 24 kare patlamanın 0,3 sn'sinde bırakır,
## gerilim yarım saniye kırmızıda kalır (kopma sayacı yarıya gelir, sonraki patlamaya kadar söner).
const REELS_TAKES: Array[String] = ["dock", "gold", "spin", "reeds", "fly", "legend", "book"]
const REELS_CLOSE_PITCH := deg_to_rad(42.0)
const REELS_LEGEND_REACTION := 24
## Defterde önceden olan türler [tür, boy, yıldız]: bot onlardan küçüğünü tutar (rekor kartı açılmaz);
## altın sazan ve mersin yeni tür, yayın ve dere alabalığı silüet kalır.
const REELS_RECORDS := [["rudd", 27, 3], ["carp", 66, 4], ["perch", 38, 3], ["silverside", 15, 3], ["bream", 48, 3],
		["tench", 44, 3], ["chub", 41, 3], ["crayfish", 14, 3], ["pike", 98, 4], ["mirror_carp", 80, 4],
		["trout", 50, 4], ["zander", 70, 3]]
## Rütbe 9'un takımı: iri balık (4★ altın sazan ve mersin) kopmasın; tekniklerin kamışları, tuzak, büyük
## file (kova dolmasın), sandal.
const REELS_GEAR := ["rod_float_carbon", "line_braid", "reel_pro", "hook_large", "bobber_bright", "rod_spin_heavy",
		"lure_crank", "rod_carp_2", "feeder", "rod_fly_2", "fly_streamer", "trap_1", "keepnet_big", "boat", "net"]
## Reels v0.5 (Dalga 4; --reels-set=v05; kurgu listesinde "gece" ve "sir" kesimleri): akşamdan geceye iskele,
## fenerli gece, nilüferli koyda Ay Turnası, fırtınada derin ortada Kocabaş; sisli gecede sazlıkta şişe ve mektup,
## defterde haritanın parçaları ve X, haritada X, X'te sandalın yanından geçen dev gölge, Gölün Bekçisi (tutulmaz).
const REELS_V05_TAKES: Array[String] = ["dusk", "lantern", "moon", "storm", "bottle", "pieces", "xmap", "fog",
		"keeper"]
## Reels v1.0 (mağaza öncesi tanıtım filmi, --reels-set=v10; kurgu listesinde "tanitim" kesimi): v0.4'ün ve v0.5'in
## seçilmiş çekimleri (iskelede Nine ve Dede, altın sazan, spin, sinek, harita ve mersin; gün batımı, Ay Turnası,
## fırtına, şişe, haritanın parçaları, X, dev gölge, Gölün Bekçisi) ve Dalga 5'in yuvası: Tekir (mırlar, acıkır, yer),
## akvaryum, balık kartından fotoğraf (polaroid), dolap (oğlan balıkçı, şapka, yelek); yapı 5'in bölge canavarı (iskele
## koyunda İskele Reisi: belirir, iki dalış, tutulur, Efsanevi kart). Gündüz çekimleri sabah; gün batımı öğleden geceye.
const REELS_V10_TAKES: Array[String] = ["dock", "gold", "spin", "fly", "legend", "cat", "aquarium", "photo", "wardrobe",
		"boss", "dusk", "moon", "storm", "bottle", "pieces", "xmap", "fog", "keeper"]
## Gün batımı: öğlenin saniyesinden (ışık sabit) başlar, saat karede REELS_DUSK_STEP oyun saniyesi ilerler (vaktin son
## dakikası DayLook'un karışımı: 30 fps'te ~1,3 sn; LakeScene LOOK_RATE ile kayar): öğleden akşama, akşamın sabit
## kısmı atlanır, akşamdan geceye. Gecenin saniyesi: v0.5'in gece çekimleri (vaktin son dakikasından uzak).
const REELS_DUSK_FROM := 290
const REELS_DUSK_STEP := 1.5
const REELS_NIGHT_AT := 40
## Efsanevilerin boy yüzdeliği (4★; takım taşır), Ay Turnası'nın ve Bekçi'nin çekişmesinde bırakma gecikmesi (kare:
## sık çırpınan Ay Turnası 24 karede misinayı koparıyordu; Bekçi'de dalıştan önce kopmasın), dev gölgenin geçişi
## (kare) ve sandala uzaklığı (m).
## Mağaza görüntülerinin defteri (rütbe 10): on üç tür; yayın ve altın sazan yok (tutulunca kartı "yeni tür").
const STORE_RECORDS := [["rudd", 27, 3], ["carp", 66, 4], ["perch", 38, 3], ["silverside", 15, 3], ["bream", 48, 3],
		["tench", 44, 3], ["chub", 41, 3], ["crayfish", 14, 3], ["pike", 98, 4], ["mirror_carp", 80, 4],
		["trout", 50, 4], ["zander", 70, 3], ["brook_trout", 33, 3]]
## Mağazanın iskele sahnesindeki yayının boyu (ppm): iri gölge.
const STORE_WELS := 700000
## Nilüferli koyda tutulan altın sazanın boyu (ppm): rütbe 9'un takımı taşır.
const STORE_GOLD := 800000
const REELS_LEGEND_PERCENTILE := 750000
const REELS_MOON_REACTION := 12
const REELS_KEEPER_REACTION := 10
## Dipte koşunun kırpma denetimi kaç kare sonra (kameranın kesmesinden sonra).
const REELS_STAND_AIM_DELAY := 3
const REELS_GHOST_FRAMES := 150
const REELS_GHOST_SIDE := 1.9
var _reels_only: PackedStringArray = PackedStringArray()
## Çekim takımı: "v04" (45 ve 15 sn'lik kesimler), "v05" (REELS_V05_TAKES) ya da "v10" (REELS_V10_TAKES).
var _reels_set: String = "v04"
## Reels'te parmağın yeri: kırpmanın içinde, sağ altta (aksiyonu örtmez).
var _finger := Vector2(260, 520)
## Kamera yönetmeni: her kare istenen çerçeve ({point, zoom, pitch}); geçersizse oyunun kamerası.
var _cam_shot: Callable = Callable()
var _shot_rate: float = 2.5
## Çekimin kurulduğundan ve oturumun son durum değişikliğinden beri geçen süre (sn).
var _shot_t: float = 0.0
var _state_t: float = 0.0
## İşaretlerin öneki (çekimin adı), izlenen olayların son hâli, işaret sayıları ve bildirimler.
var _mark_tag: String = "setup"
var _watch: Dictionary = {}
var _marks: Dictionary = {}
var _toasts: Array[String] = []
## _shadow_at'in son yerleştirdiği balık: reels'te takıma yalnızca o gelir (öteki gölge fark ederse
## geri çekilir; dipte uzağa atılan kurşunun yanında bekleyen gölge 20 sn yolu kapatıyordu).
var _placed: FishShadow = null
## _shadow_at'in koyduğu gölgenin seed'i (≥ 0 ise; release: dipte çöp zarı tutan gölge). Türü, boyu ve yolu
## doğarken zarlandı: yalnızca çöp değişir.
var _shadow_seed: int = -1
var _no_bites: bool = false
## Botun kayıtlarında açılış filmi görülmüş sayılır (oynasaydı dokunuşları yutardı); first ve story
## senaryoları filmi ister.
var _intro: bool = false
## world senaryosunda yalnızca bu bölüm (--world-part=looks: vakit × hava görünüşleri; boşsa hepsi).
var _world_part: String = ""
## perf senaryosu: bölüm (--part=), soak'un süresi (--seconds=, gerçek saniye), ölçülen karelerin süresi (ms; _perf_on
## iken, gerçek saatle), sıradaki olayın adı (PERF_KARE satırında). ice senaryosunda --part=looks: yalnızca Buz Gölü'nün
## görünüşleri.
var _perf_part: String = ""
var _perf_seconds: float = PERF_SOAK_SECONDS
var _perf_frames := PackedFloat32Array()
var _perf_on: bool = false
var _perf_tick: int = 0
var _perf_label: String = ""


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			_shots_dir = arg.get_slice("=", 1)
		elif arg.begins_with("--scenario="):
			_scenario = arg.get_slice("=", 1)
		elif arg.begins_with("--locale="):
			_locale = arg.get_slice("=", 1)
		elif arg.begins_with("--safe-inset="):
			_inset = float(arg.get_slice("=", 1))
		elif arg.begins_with("--fish="):
			_only_fish = arg.get_slice("=", 1)
		elif arg.begins_with("--reels-only="):
			_reels_only = arg.get_slice("=", 1).split(",", false)
		elif arg.begins_with("--reels-set="):
			_reels_set = arg.get_slice("=", 1)
		elif arg.begins_with("--world-part="):
			_world_part = arg.get_slice("=", 1)
		elif arg.begins_with("--part="):
			_perf_part = arg.get_slice("=", 1)
		elif arg.begins_with("--seconds="):
			_perf_seconds = arg.get_slice("=", 1).to_float()
		elif arg.begins_with("--graphics="):
			# Grafik kalitesi (GraphicsRules): low, medium ya da high; ölçek ancak büyük pencerede görünür
			# (ör. --resolution 2400x1080). Senaryoların kaydı ayarları kopyalar (_use_save).
			GameState.save.settings["graphics"] = arg.get_slice("=", 1)
	# Kamera yönetmeni ve olay günlüğü yalnızca reels'te, kare süreleri perf'te (_process).
	set_process(_scenario == "reels" or _scenario == "perf")
	if not _shots_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots_dir)
	GameState.persist = false
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_overlay = load("res://scripts/dev/video_overlay.gd").new()
	layer.add_child(_overlay)
	if _inset > 0.0:
		# Yatay iPhone: çentik solda ya da sağda, ev çubuğu altta.
		UiKit.debug_insets = Vector4(_inset, 0.0, _inset, _inset * 0.45)
		_hud().call("_apply_safe_area")
	# Gölgelendirici ısındırması (ShaderWarmup) bitsin: senaryolar perdenin altında başlamasın (bu ortamda birkaç sn).
	while main.get_node_or_null("ShaderWarmup") != null:
		await get_tree().process_frame
	match _scenario:
		"first":
			_play_first.call_deferred()
		"hero":
			_play_hero.call_deferred()
		"fish":
			_play_fish.call_deferred()
		"video":
			_play_video.call_deferred()
		"shop":
			_play_shop.call_deferred()
		"rarity":
			_play_rarity.call_deferred()
		"map":
			_play_map.call_deferred()
		"boat":
			_play_boat.call_deferred()
		"tour":
			_play_tour.call_deferred()
		"technique":
			_play_technique.call_deferred()
		"fly":
			_play_fly_only.call_deferred()
		"trap":
			_play_trap_only.call_deferred()
		"reels":
			_play_reels.call_deferred()
		"guide":
			_play_guide.call_deferred()
		"rods":
			_play_rods.call_deferred()
		"story":
			_play_story.call_deferred()
		"film":
			_play_film.call_deferred()
		"world":
			_play_world.call_deferred()
		"release":
			_play_release.call_deferred()
		"requests":
			_play_requests.call_deferred()
		"tasks":
			_play_tasks.call_deferred()
		"secret":
			_play_secret.call_deferred()
		"keeper":
			_play_keeper.call_deferred()
		"boss":
			_play_boss.call_deferred()
		"aquarium":
			_play_aquarium.call_deferred()
		"cat":
			_play_cat.call_deferred()
		"character":
			_play_character.call_deferred()
		"outfits":
			_play_outfits.call_deferred()
		"photo":
			_play_photo.call_deferred()
		"ads":
			_play_ads.call_deferred()
		"supporter":
			_play_supporter.call_deferred()
		"ice":
			_play_ice.call_deferred()
		"store":
			_play_store.call_deferred()
		"perf":
			_play_perf.call_deferred()
		_:
			_play_controls.call_deferred()


# --- Senaryolar ------------------------------------------------------------------

func _play_controls() -> void:
	_use_save(1)
	await _wait(1.0)
	await _shot("01_basla")
	var angler := _angler()
	var lake := _session().lake
	# 0) Dede'ye dokun: konuşmalı (öğüt ipucu çubuğunda, balon); balıkçı yürümemeli.
	var elder := _elder()
	await _tap(_screen(elder.head_point()))
	await _wait_frames(2)
	_check("Dede'ye dokun → konuşur", str(main.get("_hint_shown")) == Elder.TIP_KEY % 1
			and elder.bubble.is_showing() and not angler.is_walking())
	# 0b) Nine'ye dokun: selam verir ve dükkân açılır; balıkçı yürümez. Kapatınca Nine uğurlar
	# (sözü ipucu çubuğunda Nine'nin yüzüyle).
	var nine := _nine()
	var shop: ShopPanel = main.get("shop_panel")
	await _tap(_screen(nine.head_point()))
	await _wait_frames(3)
	var opened := shop.visible and nine.bubble.is_showing() and not angler.is_walking()
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("Nine'ye dokun → dükkân açılır, kapanınca uğurlar", opened and not shop.visible
			and str(main.get("_hint_shown")) == Nine.LINE_KEY % 1 and _hud().hint_speaker() == "nine")
	# 0c) Defter düğmesi: Balık Defteri açılır; kapat düğmesiyle kapanır.
	var book: BookPanel = main.get("book_panel")
	await _tap(_hud().book_button.get_global_rect().get_center())
	await _wait_frames(3)
	var book_open := book.visible
	await _tap(book.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("defter düğmesi → defter açılır", book_open and not book.visible and not angler.is_walking())
	# 0c') Android'in Geri tuşu (bildirim bütün ağaca yayılır, SceneTree'nin yaptığı gibi): defteri kapatır; panel
	# yokken bir şey olmaz (oyun kapanmaz: project.godot quit_on_go_back = false).
	await _tap(_hud().book_button.get_global_rect().get_center())
	await _wait_frames(3)
	book_open = book.visible
	get_tree().root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_frames(3)
	var book_closed := not book.visible
	get_tree().root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_frames(3)
	_check("Geri tuşu → defter kapanır; panel yokken bir şey olmaz", book_open and book_closed
			and not ProjectSettings.get_setting("application/config/quit_on_go_back", true)
			and _session().state == FishingSession.State.IDLE)
	# 0d) Sandala dokun: Dede sandaldan söz eder; olta atılmaz, balıkçı yürümez.
	var scene: LakeScene = main.get("scene")
	await _tap(_screen(scene.boat_point()))
	await _wait_frames(3)
	_check("sandala dokun → Dede konuşur, atış yok", str(main.get("_hint_shown")) == "UI_DEDE_BOAT"
			and _session().state == FishingSession.State.IDLE and not angler.is_walking())
	# 1) Suyun öbür yanındaki karaya dokun: düz yol suyun üstünden geçer; balıkçı kıyı yolundan
	# dolaşıp varmalı, yolda hiç suya basmamalı.
	var across := Vector2(5.0, 7.0)
	var wet: Array[bool] = [false]
	await _tap_world(across)
	await _wait_until(func() -> bool:
		wet[0] = wet[0] or not lake.is_walkable(angler.pos2())
		return not angler.is_walking(), 12.0)
	_check("karşı kıyıya dokun → kıyı yolundan dolaşır (suya basmaz)", not wet[0] and angler.pos2().distance_to(across) < 0.4)
	# 2) Karaya (iskelenin kara ucuna) dokun: oraya yürümeli.
	var land := Vector2(0.0, 7.8)
	await _tap_world(land)
	await _wait_until(func() -> bool: return not angler.is_walking(), 8.0)
	_check("karaya dokun → yürür", angler.pos2().distance_to(land) < 0.4)
	# 2b) Dede'nin ötesindeki bir yere yürü: içinden geçmeden yanından kayıp varmalı.
	var block := elder.blocker()
	var center := Vector2(block.x, block.y)
	var nearest: Array[float] = [INF]
	var far_end := Vector2(0.6, 3.8)
	await _tap_world(far_end)
	await _wait_until(func() -> bool:
		nearest[0] = minf(nearest[0], angler.pos2().distance_to(center))
		return not angler.is_walking(), 8.0)
	_check("Dede'nin yanından geçer (en yakın %.2f m)" % nearest[0],
			nearest[0] >= block.z + Angler.BODY - 0.03 and angler.pos2().distance_to(far_end) < 0.4)
	# 2c) İskelenin kara ucundan dükkânın önünden geçip ötesine yürü: dükkânın (olta sehpası dahil)
	# içine girmemeli, sehpanın yanından kayıp varmalı.
	await _tap_world(land)
	await _wait_until(func() -> bool: return not angler.is_walking(), 8.0)
	var shop_blocks: Array[Vector3] = (main.get("shop") as ShopStall).blockers()
	var gap: Array[float] = [INF]
	var past_shop := Vector2(-3.0, 11.3)
	await _tap_world(past_shop)
	await _wait_until(func() -> bool:
		for b in shop_blocks:
			gap[0] = minf(gap[0], angler.pos2().distance_to(Vector2(b.x, b.y)) - b.z - Angler.BODY)
		return not angler.is_walking(), 8.0)
	_check("dükkânın içinden geçmez (pay %.2f m, hedefe %.2f m)" % [gap[0], angler.pos2().distance_to(past_shop)],
			gap[0] > -0.05 and angler.pos2().distance_to(past_shop) < 0.6)
	# İskeleye kara ucundan dön (düz yol kıyıya çıkar).
	await _tap_world(land)
	await _wait_until(func() -> bool: return not angler.is_walking(), 8.0)
	# 2d) Kilitli bölgeye (nilüferli koy, rütbe 3) yürü: balıkçı çitin önünde durur, Dede söyler.
	# Doğudaki hedef ekranda AT düğmesinin altına düşmesin diye balıkçı önce çitin yakınına konur.
	var gate_ok := (main.get("path") as ShorePath).gate_closed("lily_cove_0")
	angler.place(Vector2(7.0, 6.0))
	(main.get("camera") as FollowCamera).snap(main.call("_focus"))
	await _wait_frames(4)
	await _tap_world(Vector2(11.5, 3.0))
	await _wait_until(func() -> bool: return not angler.is_walking(), 8.0)
	_check("kilitli bölgenin çitinde durur, Dede söyler (%s, %s)" % [angler.pos2(), main.get("_hint_shown")],
			gate_ok and angler.pos2().x < 9.6 and str(main.get("_hint_shown")) == "UI_DEDE_GATE")
	angler.place(land)
	(main.get("camera") as FollowCamera).snap(main.call("_focus"))
	await _wait_frames(4)
	await _check_joystick()
	await _tap_world(Vector2(0.0, 4.0))
	await _wait_until(func() -> bool: return not angler.is_walking(), 8.0)
	# 3) Suya dokun: atmalı. Olta sudayken yürüme halkası yok.
	await _tap_world(Vector2(0.0, 0.0))
	_check("suya dokun → atar", _state() == FishingSession.State.CASTING)
	await _wait_state(FishingSession.State.WAITING, 3.0)
	_check("olta sudayken yürüme halkası yok", not _hud().joystick.visible)
	await _shot("02_atis")
	# 4) Beklerken dokun: geri sarmalı.
	await _tap(Vector2(400, 380))
	_check("beklerken dokun → geri sarar", _state() == FishingSession.State.RETRIEVING)
	await _wait_state(FishingSession.State.IDLE, 2.0)
	# 5) Gölgenin üstüne at: korkup kaçmalı.
	var target := _shadow_at(Vector2(1.5, -1.0), Vector2(0, 1), "")
	await _tap_world(target.pos)
	await _wait_state(FishingSession.State.WAITING, 3.0)
	await _wait_frames(2)
	_check("gölgenin üstüne atış → kaçar", target.mode == FishShadow.Mode.FLEE)
	await _tap(Vector2(400, 380))
	await _wait_state(FishingSession.State.IDLE, 2.0)
	# 6) Gölgenin önüne at: fark edip yaklaşmalı.
	var fish := _shadow_at(Vector2(-1.0, -3.2), Vector2(0, 1), "")
	await _tap_world(Vector2(-1.0, -1.0))
	await _wait_state(FishingSession.State.WAITING, 3.0)
	await _wait_until(func() -> bool: return fish.mode == FishShadow.Mode.APPROACH, 2.0)
	_check("gölgenin önüne atış → yaklaşır", fish.mode == FishShadow.Mode.APPROACH)
	await _wait(1.2)
	await _shot("03_yaklasiyor")
	# 7) Dürtmede dokun: "Erken davrandın", balık kaçar.
	await _wait_state(FishingSession.State.NIBBLING, 12.0)
	await _tap(Vector2(400, 380))
	_check("dürtmede dokunuş → erken", _state() == FishingSession.State.LOST and _session().last_loss == "early")
	await _wait(0.3)
	await _shot("04_erken")
	await _wait_state(FishingSession.State.IDLE, 3.0)
	# 8) Isırmada ekranın her yeri VUR; basılı tutunca tutulur (Kızılkanat).
	var rudd := _shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd")
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	await _shot("05_isirdi")
	_touch(1, Vector2(260, 520), true)
	await _wait_frames(1)
	_check("ısırmada ekranın her yeri → çekişme", _state() == FishingSession.State.FIGHTING)
	await _wait(1.5)
	await _shot("06_cekisme")
	await _finish_fight(Vector2(260, 520), 25.0)
	_check("basılı tut → yakalanır", _state() == FishingSession.State.CAUGHT and str(_session().last_catch.get("fish", "")) == rudd.fish_id)
	await _wait(0.9)
	await _shot("07_kart")
	# 9) Kart açıkken suya dokun: atış olmamalı (dokunuş kartı kapatır); kart düğmeyle de kapanır.
	var card: FishCard = main.get("card")
	_check("yeni tür kartı açılır", card.visible)
	await _tap_world(Vector2(0.0, 0.0))
	_check("kart açıkken atış olmaz", _state() != FishingSession.State.CASTING and _state() != FishingSession.State.WAITING)
	# Kart en kısa açık kalma süresinden önce düğmeyle de kapanmaz (görülmeden kapanmasın).
	await _wait(FishCard.MIN_OPEN)
	# Kart ekrana sığmak için küçülür (fit_scale): açıldıktan sonra HARİKA düğmesi yine en az 122 birim.
	var ok_side := 0.0
	if card.visible and card.ok_button != null:
		var ok_rect := card.ok_button.get_global_rect()
		ok_side = minf(ok_rect.size.x, ok_rect.size.y)
	_check("kartın düğmesi büyük (%.0f birim)" % ok_side, ok_side >= 121.5)
	if card.visible and card.ok_button != null:
		await _tap(card.ok_button.get_global_rect().get_center())
	await _wait_state(FishingSession.State.IDLE, 2.0)
	_check("kart kapanınca yeni atış", _state() == FishingSession.State.IDLE)
	# 10) Patlamada bırakmazsa misina kopar (2★ Yayın: bambu olta taşır; hep basılı).
	var wels := _shadow_at(Vector2(-0.5, -3.2), Vector2(0, 1), "wels", 300000)
	await _tap_world(Vector2(-0.5, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	# Dokunuş olayı bir sonraki karede işlenir.
	await _wait_frames(2)
	var hooked := _state() == FishingSession.State.FIGHTING
	await _wait_until(func() -> bool: return _state() != FishingSession.State.FIGHTING, 20.0)
	await _shot("08_koptu")
	_touch(1, Vector2(260, 520), false)
	_check("patlamada bırakmazsa → kopar", hooked and _session().last_loss == "snapped")
	# 11) Kaçan balığın yerine 8 sn içinde yenisi gelir.
	var gone := await _wait_until(func() -> bool: return _session().sim.find(wels.id) == null, 4.0)
	var gone_at := _session().steps
	await _wait_until(func() -> bool: return _session().sim.shadows.size() >= 4, 10.0)
	var waited := float(_session().steps - gone_at) / HZ
	_check("8 sn içinde yeni balık (%.1f sn)" % waited, gone and _session().sim.shadows.size() >= 4 and waited <= 8.0)
	# 12) Çok iri balık (rütbe 2, bambu olta ve ince misina 3★ taşır): 4★ yayın takılınca "Çok iri!";
	# sakinken de kırmızıya çeker, basılı tutan koparır; Dede eksik takımı adıyla söyler (Nine'de var).
	var db := GameState.db
	GameState.save.xp = maxi(GameState.save.xp, db.rank_xp[1])
	GameState.changed.emit()
	_shadow_at(Vector2(0.5, -3.2), Vector2(0, 1), "wels", 800000)
	await _tap_world(Vector2(0.5, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _wait_frames(2)
	var toast: Label = _hud().get("_toast")
	var warned := _state() == FishingSession.State.FIGHTING and _session().too_big == 4 \
			and toast.is_visible_in_tree() and toast.text == UiKit.upper(tr("UI_TOO_BIG"))
	await _wait(0.6)
	var red_calm := _session().reel != null and _session().reel.in_red and _session().reel.phase == ReelModel.Phase.CALM
	await _shot("09_cok_iri")
	await _wait_until(func() -> bool: return _state() != FishingSession.State.FIGHTING, 10.0)
	_touch(1, Vector2(260, 520), false)
	var told := await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_TOO_BIG_BUY", 3.0)
	var hint: Label = _hud().get("_hint_label")
	var names := hint.text.contains(tr("GEAR_rod_float_glass").to_lower()) and hint.text.contains(tr("GEAR_line_mono").to_lower())
	_check("çok iri balık: \"Çok iri!\", sakinken de kırmızı, kopar, Dede takımı söyler (%s)" % hint.text,
			warned and red_calm and _session().last_loss == "snapped" and told and names)
	await _wait(0.4)
	await _shot("10_dede_takim")
	# 13) Rütbe 2'de (spin açık) sol altta teknik düğmesi; düğmeler yeterince büyük ve güvenli alanda.
	await _wait_state(FishingSession.State.IDLE, 3.0)
	_check("rütbe 2'de teknik düğmesi görünür", _hud().technique_button.visible)
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


func _play_first() -> void:
	# Yeni oyun: önce açılış filmi (ATLA ile geçilir; filmin kendisi story senaryosunda), sonra
	# senaryolu ilk balık.
	_intro = true
	_use_save(0)
	var story: StoryPanel = main.get("story_panel")
	await _wait(1.5)
	_check("ilk açılışta film oynar, arayüz gizli", story.visible and not _hud().visible)
	await _shot("00_film")
	await _tap(story.skip_button.get_global_rect().get_center())
	await _wait_frames(2)
	_check("ATLA filmi bitirir: arayüz geri, film görüldü", not story.visible and _hud().visible
			and main.get("_film") == null and GameState.save.flags.has(Story.SEEN_FLAG))
	var session := _session()
	await _wait(1.5)
	await _shot("01_ilk_acilis")
	var first := session.sim.shadows[0]
	var start := session.steps
	await _tap_world(first.pos + Vector2(-0.4, 1.4))
	await _wait_state(FishingSession.State.WAITING, 3.0)
	await _wait(1.0)
	await _shot("02_ilk_gelir")
	await _wait_state(FishingSession.State.BITING, 30.0)
	await _shot("03_ilk_isirdi")
	_touch(1, Vector2(260, 520), true)
	await _wait(1.0)
	await _shot("04_ilk_cekisme")
	await _finish_fight(Vector2(260, 520), 25.0)
	var seconds := float(session.steps - start) / HZ + 1.5
	_check("ilk balık 45 sn içinde (%.1f sn)" % seconds, _state() == FishingSession.State.CAUGHT and seconds <= 45.0)
	await _wait(0.9)
	await _shot("05_ilk_kart")
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Açılış filmi (docs/gdd.md §10.5): yeni oyunda oynar (arayüz gizli, oltası elinde değil, ATLA
## güvenli alanda), ilk söz Nine'nin, dokununca sonraki söz (olta atılmaz), söz kendiliğinden de
## ilerler, her söz en çok iki satır, Bekçi'nin dev gölgesi derin ortada ekranda geçer, hediyede olta
## elde, sonunda arayüz ve ilk ipucu geri; kayıt değişince film temiz durur. Her çekimin çizim sayısı
## (≤150). Sonra Ayarlar'da HİKÂYE (sazlıktan: film iskelede baştan, ATLA, balık sayısı aynı; olta
## sudayken pasif) ve rütbe bölümleri (rütbe 3'te Dede'ye dokun: ilk bölüm; yine dokun: öğüt). Telefon
## oranında ve --safe-inset=130 ile, TR ve EN.
func _play_story() -> void:
	_intro = true
	_use_save(0)
	var story: StoryPanel = main.get("story_panel")
	var hud := _hud()
	var view := get_viewport().get_visible_rect().size
	var center := view * Vector2(0.5, 0.42)
	await _wait(0.6)
	_check("yeni oyunda film oynar, arayüz gizli", story.visible and not hud.visible and main.get("_film") != null)
	_check("oltası henüz elinde değil", not _angler().rod.visible)
	_check_panel_buttons(story, "ATLA düğmesi")
	var worst := { "draws": 0, "shot": "" }
	await _story_draws(worst, "opening")
	await _shot("01_logo")
	await _wait_until(func() -> bool: return story.index() == 0, StoryPanel.LOGO_TIME + 1.0)
	await _wait(StoryFilm.MOVE_TIME)
	var face: TextureRect = story.get("_face")
	_check("ilk söz Nine'nin, yüzüyle (%s)" % _story_text(story), story.index() == 0
			and str(Story.LINES[0][1]) == "nine" and face.visible)
	await _story_draws(worst, "nine")
	await _shot("02_nine")
	var lines_ok := true
	var notes := PackedStringArray()
	# Dokununca sonraki söz; olta atılmaz.
	await _tap(center)
	await _wait_frames(2)
	_check("dokununca sonraki söz, olta atılmaz", story.index() == 1 and _state() == FishingSession.State.IDLE
			and GameState.save.casts == 0 and not _angler().is_walking())
	await _wait(StoryFilm.MOVE_TIME)
	await _story_draws(worst, "lake")
	await _shot("03_gol")
	# Söz kendiliğinden de ilerler.
	var auto := await _wait_until(func() -> bool: return story.index() == 2, Story.LINE_MIN + 8.0)
	_check("söz kendiliğinden ilerler", auto)
	for i in range(2, Story.LINES.size()):
		if i > 2:
			await _tap(center)
			await _wait_until(func() -> bool: return story.index() == i, 2.0)
		var kind := str(Story.LINES[i][2])
		var text: Label = story.get("_text")
		if text.get_line_count() > 2:
			lines_ok = false
			notes.append("%s %d satır" % [Story.LINES[i][0], text.get_line_count()])
		await _wait(StoryFilm.MOVE_TIME)
		await _story_draws(worst, kind)
		if kind == "keeper":
			# Dev gölge belirdikten sonra: derin suda ve ekranda.
			await _wait(1.0)
			var film: StoryFilm = main.get("_film")
			var ghost := film.ghost_point() if film != null else Vector3.INF
			var camera: Camera3D = main.get("camera")
			var depth := _session().lake.depth_at(Vector2(ghost.x, ghost.z)) if ghost != Vector3.INF else 0.0
			var shown := ghost != Vector3.INF and not camera.is_position_behind(ghost) \
					and Rect2(Vector2.ZERO, view).grow(-40.0).has_point(camera.unproject_position(ghost))
			_check("Bekçi'nin dev gölgesi derin ortada, ekranda (%.1f m)" % depth, shown and depth >= Story.KEEPER_DEPTH)
		if kind == "gift":
			await _wait(0.5)
			var gift: Control = story.get("_gift")
			_check("hediyede olta elde, rozet ekranda", _angler().rod.visible and gift.visible
					and Rect2(Vector2.ZERO, view).encloses(gift.get_global_rect()))
		await _shot("%02d_%s" % [i + 2, kind])
	_check("her söz en çok iki satır%s" % ("" if lines_ok else ": " + ", ".join(notes)), lines_ok)
	_check("filmde ≤150 çizim (en çok %d, %s)" % [worst["draws"], worst["shot"]], int(worst["draws"]) <= 150)
	# Son söz kendiliğinden biter: arayüz, ilk ipucu, kamera oyunun açısında.
	var done := await _wait_until(func() -> bool: return not story.visible, Story.LINE_MIN + 8.0)
	await _wait(1.2)
	_check("film biter: arayüz geri, film görüldü, ilk ipucu", done and hud.visible and main.get("_film") == null
			and GameState.save.flags.has(Story.SEEN_FLAG) and str(main.get("_hint_shown")) == "UI_HINT_FIRST_SHADOW")
	var camera: FollowCamera = main.get("camera")
	await _wait(1.0)
	_check("kamera oyunun açısına döner (%.2f, %.0f°)" % [camera.zoom, rad_to_deg(camera.pitch)],
			absf(camera.zoom - 1.0) < 0.05 and absf(camera.pitch - FollowCamera.PITCH) < deg_to_rad(2.0))
	_check_buttons()
	await _shot("10_sonra")
	# Kayıt değişince (ayarlarda sıfırlama, bot) film yarıda temiz durur.
	_use_save(0)
	await _wait_until(func() -> bool: return story.index() == 0, StoryPanel.LOGO_TIME + 1.0)
	# Bekçi'ye kadar dokunarak (yeni söz TAP_GUARD dolmadan dokunuşla geçmez).
	for i in 5:
		await _wait(StoryPanel.TAP_GUARD + 0.15)
		await _tap(center)
	await _wait(1.0)
	var mid_ghost := (main.get("_film") as StoryFilm).ghost_point() if main.get("_film") != null else Vector3.INF
	_intro = false
	_use_save(1)
	await _wait_frames(3)
	var shadows: Node = main.get("shadows")
	_check("kayıt değişince film temiz durur: arayüz, olta, dev gölge, kamera", mid_ghost != Vector3.INF
			and not story.visible and hud.visible and main.get("_film") == null and _angler().rod.visible
			and shadows.find_child("Keeper", false, false) == null and absf(camera.zoom - 1.0) < 0.01)
	await _shot("11_durdu")
	await _story_replay(story)
	await _story_chapters()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Ayarlar'da HİKÂYE: sazlıktan açılır, film iskelenin başında baştan oynar, ATLA'dan sonra iskeledesin
## ve balık sayısı aynı; olta sudayken düğme pasif.
func _story_replay(story: StoryPanel) -> void:
	var hud := _hud()
	var fade: Fade = main.get("fade")
	var settings: SettingsPanel = main.get("settings_panel")
	var start: Vector2 = GameState.db.spot(GameState.db.main_spot)["start"]
	main.call("_travel", "reeds")
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	await _wait(0.5)
	var catches := GameState.save.catches
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.4)
	var replay := settings.find_child("Story", true, false) as Button
	_check("ayarlarda HİKÂYE, panel küçülmeden sığar (%.2f)" % settings.fit_scale(), replay != null
			and not replay.disabled and replay.text == UiKit.upper(tr("UI_STORY_REPLAY")) and settings.fit_scale() > 0.999)
	_check_panel_buttons(settings, "ayarların düğmeleri")
	await _shot("12_ayarlar")
	if replay == null:
		return
	await _tap_control(replay)
	var played := await _wait_until(func() -> bool: return story.visible and not fade.busy(), 5.0)
	_check("HİKÂYE: film baştan, balıkçı iskelenin başında (%.1f m)" % _angler().pos2().distance_to(start),
			played and not settings.visible and main.get("_film") != null and _angler().pos2().distance_to(start) < 0.3)
	await _wait(1.0)
	await _shot("13_yeniden")
	await _tap(story.skip_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("ATLA: iskeledesin, arayüz geri, balık sayısı aynı", not story.visible and hud.visible
			and GameState.save.catches == catches and _angler().pos2().distance_to(start) < 0.3)
	# Olta sudayken HİKÂYE pasif (film iskelede, olta boşken oynar).
	await _wait(0.6)
	await _tap_control(hud.action_button)
	await _wait_until(func() -> bool: return _session().line_out(), 3.0)
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.3)
	replay = settings.find_child("Story", true, false) as Button
	_check("olta sudayken HİKÂYE pasif", _session().line_out() and replay != null and replay.disabled)
	settings.close_panel()
	await _wait(0.3)


## Hikâyenin devamı: rütbe 3'te Dede'ye dokununca ilk bölüm (bir kez), yine dokununca öğüt.
func _story_chapters() -> void:
	_use_save(1)
	GameState.save.xp = GameState.db.rank_xp[2]
	GameState.changed.emit()
	await _wait(1.0)
	await _tap(_screen(_elder().head_point()))
	await _wait_frames(3)
	_check("rütbe 3'te Dede'ye dokun: hikâyenin ilk bölümü", str(main.get("_hint_shown")) == "UI_DEDE_STORY_3"
			and GameState.save.flags.has(Story.TOLD_FLAG % 3))
	await _shot("14_bolum")
	await _wait(0.5)
	await _tap(_screen(_elder().head_point()))
	await _wait_frames(3)
	_check("yine dokun: öğüt, bölüm yinelenmez (%s)" % str(main.get("_hint_shown")),
			str(main.get("_hint_shown")).begins_with("UI_DEDE_TIP_"))


## Açılış filminin videosu (Movie Maker ile): yeni oyunda film kendi hızında baştan sona oynar (dokunuş
## yok), bitince ilk ipucuyla birkaç saniye; sonra çıkılır.
func _play_film() -> void:
	_intro = true
	_use_save(0)
	var story: StoryPanel = main.get("story_panel")
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not story.visible, 120.0)
	await _wait(3.5)
	_quit()


## Filmdeki sözün yazısı (günlük için).
func _story_text(story: StoryPanel) -> String:
	return (story.get("_text") as Label).text


## Filmin bu çekiminin çizim sayısı; en kötüsü worst'te.
func _story_draws(worst: Dictionary, shot: String) -> void:
	var m := await _measure_draws()
	print("ÇİZİM film %s: %d çizim, %d üçgen" % [shot, m["draws"], m["primitives"]])
	if int(m["draws"]) > int(worst["draws"]):
		worst["draws"] = m["draws"]
		worst["shot"] = shot


## Yakın çekim: balıkçı ve Dede. Kamerayı bot sürer (main.bot_camera).
func _play_hero() -> void:
	_use_save(1)
	main.set("bot_camera", true)
	var angler := _angler()
	var elder := _elder()
	await _wait(1.2)
	_frame_on(elder.head_point() + Vector3(0.0, -0.3, 0.0), 0.3)
	await _wait_frames(2)
	await _tap(_screen(elder.head_point()))
	await _wait(0.5)
	await _shot("01_dede_konusur")
	_frame_on(angler.global_position.lerp(elder.global_position, 0.5) + Vector3(0.0, 0.6, 0.0), 0.42)
	await _wait(0.3)
	await _shot("02_balikci_ve_dede")
	# Nine ve dükkânı: önce dükkânın tamamı, sonra Nine'ye dokun (selam) ve yakın çekim.
	var nine := _nine()
	_frame_on(nine.head_point() + Vector3(0.5, -0.5, 0.4), 0.55)
	await _wait(0.3)
	await _shot("02b_dukkan")
	_frame_on(nine.head_point() + Vector3(0.0, -0.3, 0.0), 0.3)
	await _wait_frames(2)
	# Dokunmak dükkânı açar (shop senaryosu); burada yalnızca selam.
	nine.greet()
	await _wait(0.6)
	await _shot("02c_nine_selam")
	# Atış normal görünümde (dokunulan su ekranda olsun), sonra yakına.
	_frame_on(angler.global_position + Vector3(0.0, 0.6, 0.0), 1.0)
	await _wait_frames(2)
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd")
	await _tap_world(Vector2(1.0, -1.0))
	var near := angler.global_position + Vector3(0.0, 0.8, 0.0)
	_frame_on(near, 0.36)
	await _wait(0.15)
	await _shot("03_atis")
	await _wait_state(FishingSession.State.WAITING, 3.0)
	await _wait(0.6)
	await _shot("04_bekleme")
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _wait(1.4)
	await _shot("05_cekme")
	await _finish_fight(Vector2(260, 520), 25.0)
	# Kart açılmadan (CARD_DELAY) önce: elde balık, sonra sevinen Dede.
	await _wait(0.4)
	_frame_on(main.call("_show_point"), 0.34)
	await _wait_frames(2)
	await _shot("06_gosterme")
	_frame_on(elder.head_point() + Vector3(0.0, -0.25, 0.0), 0.34)
	await _wait_frames(2)
	await _shot("07_dede_sevinir")
	_quit()


## Nine'nin dükkânı: Nine'ye dokun → dükkân açılır; parası yetmeyince satın alınmaz; satın al →
## kuşanılır ve oturumun takımı değişir; eskisini yeniden kuşan; rütbe kilidi; yem al ve tak; kova
## dolunca Dede uyarır; doluyken atılmaz, SAT Nine'ye götürür; hepsini sat → para; kapatınca Nine
## uğurlar. Her sekmenin ekran görüntüsü.
func _play_shop() -> void:
	_use_save(3)
	var db := GameState.db
	var save := GameState.save
	var angler := _angler()
	var nine := _nine()
	var shop: ShopPanel = main.get("shop_panel")
	await _wait(1.5)
	# 1) Nine'ye dokun: dükkân açılır (kova boş: Kamış sekmesi).
	await _tap(_screen(nine.head_point()))
	await _wait_frames(3)
	_check("Nine'ye dokun → dükkân açılır", shop.visible and nine.bubble.is_showing() and not angler.is_walking()
			and shop.current_tab() == "rod")
	await _wait(0.4)
	await _shot("01_kamis")
	# 2) Para yetmezken satın alma olmaz; Nine söyler.
	await _tap_control(shop.find_child("Tab_reel", true, false))
	await _wait_frames(2)
	await _shot("02_makara")
	var smooth := "reel_smooth"
	await _tap_card(shop, smooth, -1)
	_check("parası yetmeyince satın alınmaz", save.coins == 0 and not Economy.owns(db, save, smooth)
			and str(shop.get("_line_key")) == "UI_NINE_NO_COINS")
	# 3) Para ver (bot); satın al → kuşanılır, oturumun takımı değişir.
	save.coins = 1000
	shop.refresh()
	await _wait_frames(2)
	await _tap_card(shop, smooth, -1)
	await _wait_frames(2)
	_check("satın al → kuşanılır", Economy.owns(db, save, smooth) and Economy.equipped(db, save, "reel") == smooth
			and save.coins == 1000 - int(db.gear_item(smooth)["price"])
			and is_equal_approx(_session().gear.reel_speed, float(db.gear_item(smooth)["reel_speed"])))
	await _wait(0.3)
	await _shot("03_satin_alindi")
	# 4) Eski makarayı yeniden kuşan.
	await _tap_card(shop, "reel_basic", 0)
	await _wait_frames(2)
	_check("kuşan → eski makara takılır", Economy.equipped(db, save, "reel") == "reel_basic"
			and is_equal_approx(_session().gear.reel_speed, float(db.gear_item("reel_basic")["reel_speed"])))
	# 5) Rütbe kilidi: cam kamış rütbe 2 ister.
	await _tap_control(shop.find_child("Tab_rod", true, false))
	await _wait_frames(2)
	var coins := save.coins
	await _tap_card(shop, "rod_float_glass", -1)
	_check("rütbe kilidi → satın alınmaz", save.coins == coins and not Economy.owns(db, save, "rod_float_glass")
			and str(shop.get("_line_key")) == "UI_NINE_RANK")
	await _wait(0.3)
	await _shot("04_kamis_kilit")
	# 6) Yem: kurtçuk al (20 adet) ve tak; oturumun yem çekimi değişir.
	await _tap_control(shop.find_child("Tab_bait", true, false))
	await _wait_frames(2)
	await _tap_card(shop, "bait_maggot", -1)
	await _wait_frames(2)
	_check("yem al → takılır", int(save.baits.get("bait_maggot", 0)) == 20 and Economy.equipped(db, save, "bait") == "bait_maggot"
			and _session().gear.attraction("perch") > 1.0)
	await _wait(0.3)
	await _shot("05_yem")
	_check_panel_buttons(shop, "dükkân düğmeleri")
	for tab in ["line", "tackle", "extra"]:
		await _tap_control(shop.find_child("Tab_" + tab, true, false))
		await _wait(0.3)
		await _shot("06_%s" % tab)
	# 5b) Başlıktaki teknik düğmesi: spinin kamışları ve yapay yemleri görünür; rütbesi yetmiyorsa
	# Nine söyler (kilitli teknik de görünür).
	await _tap_control(shop.find_child("Tab_rod", true, false))
	await _tap_control(shop.find_child("Tech_spin", true, false))
	await _wait_frames(2)
	_check("teknik düğmesi → spinin kamışları, rütbe kilidi", shop.technique == "spin"
			and shop.find_child("Card_rod_spin_light", true, false) != null
			and shop.find_child("Card_rod_bamboo", true, false) == null and str(shop.get("_line_key")) == "UI_NINE_RANK")
	await _tap_control(shop.find_child("Tab_tackle", true, false))
	await _wait_frames(2)
	_check("spinde iğne sekmesi yapay yem", shop.find_child("Card_lure_spoon", true, false) != null
			and shop.find_child("Card_hook_small", true, false) == null)
	await _wait(0.3)
	await _shot("06_spin_yapay_yem")
	# Kartlar ShopPanel.CARD boyunu aşmaz; panel sekmeden sekmeye ve teknikten tekniğe büyüyüp küçülmez.
	var biggest := Vector2.ZERO
	var heights: Array[float] = []
	var dialog: Control = shop.get("_panel")
	for look: String in ContentDB.TECHNIQUES:
		if not db.has_technique(look):
			continue
		await _tap_control(shop.find_child("Tech_" + look, true, false))
		for tab in ["rod", "reel", "line", "tackle", "bait", "extra", "sell"]:
			await _tap_control(shop.find_child("Tab_" + tab, true, false))
			await _wait_frames(3)
			for node in shop.find_children("Card_*", "PanelContainer", true, false):
				biggest = biggest.max((node as Control).get_combined_minimum_size())
			heights.append(dialog.size.y)
	await _tap_control(shop.find_child("Tech_float", true, false))
	_check("kartlar CARD boyunda (en büyüğü %dx%d), panel boyu sabit (%d-%d)" % [int(biggest.x), int(biggest.y),
			int(heights.min()), int(heights.max())], biggest.x <= ShopPanel.CARD.x + 0.5
			and biggest.y <= ShopPanel.CARD.y + 0.5 and float(heights.max()) - float(heights.min()) < 1.0)
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("kapanınca Nine uğurlar", not shop.visible and _hud().hint_speaker() == "nine")
	# 7) Kovada bir yer kala bir balık tut: kova dolar, Dede uyarır. Kızılkanat önceden büyük bir
	# rekorla defterde: yeni tür ya da rekor kartı açılmasın.
	Records.add(save.records, "rudd", 999, 3, 0)
	var fill: Array[String] = ["rudd", "carp", "perch"]
	for i in Bucket.capacity(db, save) - 1:
		Bucket.add(db, save, fill[i % fill.size()], 20 + i * 3, 1)
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd")
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _finish_fight(Vector2(260, 520), 25.0)
	await _wait_frames(3)
	_check("kova dolunca Dede uyarır", Bucket.is_full(db, save) and str(main.get("_hint_shown")) == "UI_DEDE_BUCKET")
	await _wait(0.3)
	await _shot("07a_kova_doldu")
	await _wait_state(FishingSession.State.IDLE, 5.0)
	# 7b) Kova doluyken atılmaz: eylem düğmesi yeşil SAT; suya dokunmak atmaz (balıkçı yürümez), Dede
	# SAT'ı söyler.
	var hud := _hud()
	var before := _angler().pos2()
	_check("kova dolu → eylem düğmesi yeşil SAT", str(hud.get("_action_kind")) == "sell"
			and hud.action_button.color == UiKit.SUCCESS)
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_frames(4)
	_check("kova doluyken suya dokun → atılmaz, Dede SAT'ı söyler", _state() == FishingSession.State.IDLE
			and str(main.get("_hint_shown")) == "UI_DEDE_BUCKET_CAST" and _angler().pos2().distance_to(before) < 0.05
			and not _angler().is_walking())
	await _wait(0.3)
	await _shot("07b_kova_dolu_sat")
	# 8) İskelede SAT: Nine yakında, dükkân hemen Kova sekmesinde açılır (kararmadan).
	var fade: Fade = main.get("fade")
	await _tap_control(hud.action_button)
	await _wait_frames(3)
	_check("iskelede SAT → dükkân hemen Kova sekmesinde (kararmadan)", shop.visible and shop.current_tab() == "sell"
			and not fade.busy())
	shop.close_panel()
	await _wait(0.4)
	# 8b) Sazlıktan SAT: ekran kararır, balıkçı tezgâhın önüne Nine'ye dönük gelir, dükkân Kova sekmesinde.
	await _travel_to("reeds")
	await _tap_control(hud.action_button)
	var dark := await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return shop.visible, 6.0)
	await _wait(0.4)
	var at := _angler().pos2()
	var nine_at := Vector2(nine.global_position.x, nine.global_position.z)
	await _shot("07_kova_dolu")
	var value := Economy.bucket_value(db, save)
	coins = save.coins
	_check("sazlıktan SAT → ekran kararır, tezgâhın önünde (%.1f m), Kova sekmesi açık" % at.distance_to(nine_at),
			dark and shop.visible and shop.current_tab() == "sell" and value > 0 and at.distance_to(nine_at) < 3.0
			and _angler().facing.dot((nine_at - at).normalized()) > 0.9 and str(main.get("zone_id")) == "dock_cove")
	await _tap_control(shop.find_child("SellAll", true, false))
	await _wait_frames(3)
	_check("hepsini sat → para", save.bucket.is_empty() and save.coins == coins + value
			and str(shop.get("_line_key")) == "UI_NINE_SOLD")
	await _wait(0.4)
	await _shot("08_satildi")
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("satınca eylem düğmesi yine AT", str(hud.get("_action_kind")) == "cast")
	await _travel_to("dock_cove")
	# 9) Son yem balık takılınca biter: oturum solucana döner (yeni gölgeler solucanın oranlarıyla,
	# defterdeki gibi); olta dönünce Dede söyler.
	save.baits["bait_maggot"] = 1
	Economy.equip(db, save, "bait_maggot")
	main.call("_on_gear_changed")
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd")
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _wait_state(FishingSession.State.FIGHTING, 3.0)
	await _wait_frames(2)
	var reverted := Economy.equipped(db, save, "bait") == "bait_worm" \
			and is_equal_approx(_session().gear.attraction("perch"), 1.0)
	await _finish_fight(Vector2(260, 520), 25.0)
	await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_BAIT_OUT", 10.0)
	_check("son yem biter → solucana döner, Dede söyler", reverted
			and str(main.get("_hint_shown")) == "UI_DEDE_BAIT_OUT")
	await _wait(0.3)
	await _shot("09_yem_bitti")
	_check_buttons()
	await _check_loadout()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Takım Çantası'nda takım (testçi: "misina, kamış, yem çantada değişmiyor; Nine'ye gitmek gerekiyor"): elindeki
## tekniğin TAKIM düğmesi Takım panelini açar (küçülmeden sığar, düğmeler büyük ve güvenli alanda; yuvalar: kamış,
## iğne, şamandıra, yem, makara, misina); sahip olunan başka makaraya dokun → takılır, oturumun takımı değişir;
## öteki tekniğin karosuna dokunmak da açar; NİNE'DE dükkânı o tekniğin Kamış sekmesinde açar.
func _check_loadout() -> void:
	var db := GameState.db
	var save := GameState.save
	var bag: TechniquePanel = main.get("technique_panel")
	var loadout: LoadoutPanel = main.get("loadout_panel")
	var shop: ShopPanel = main.get("shop_panel")
	# Çanta (teknik düğmesi rütbe 2'de görünür: bot doğrudan açar).
	bag.open()
	await _wait(0.4)
	await _tap_control(bag.find_child("Button_float", true, false) as Control)
	await _wait(0.4)
	var slots := PackedStringArray()
	for slot in LoadoutPanel.slots_of(db, "float"):
		if loadout.find_child("Slot_" + slot, true, false) != null:
			slots.append(slot)
	_check("çantada elindeki tekniğin TAKIM düğmesi → Takım paneli küçülmeden sığar (%.2f; %s)" % [loadout.fit_scale(),
			",".join(slots)], loadout.visible and loadout.technique == "float" and loadout.fit_scale() >= 0.999
			and _panel_inside(loadout) and slots.size() == 6)
	_check_panel_buttons(loadout, "Takım panelinin düğmeleri")
	await _shot("10_takim")
	var before := Economy.equipped(db, save, "reel")
	var other := ""
	for id in LoadoutPanel.owned_for(db, save, "float", "reel"):
		if id != before:
			other = id
	var reel_before := _session().gear.reel_speed
	await _tap_control(loadout.find_child("Item_" + other, true, false) as Control)
	await _wait_frames(3)
	_check("Takım panelinde sahip olunan öteki makaraya dokun → takılır, oturumun takımı değişir (%s → %s)" % [before, other],
			not other.is_empty() and Economy.equipped(db, save, "reel") == other
			and not is_equal_approx(_session().gear.reel_speed, reel_before))
	await _tap_control(loadout.find_child("Item_" + before, true, false) as Control)
	await _wait_frames(3)
	# Bütün makaralar sende (6): hepsi görünür, panelin içinde, en az 122 (kaydırma yok).
	for g in db.gear_in("reel"):
		if not str(g["id"]) in save.owned and int(g["price"]) > 0:
			save.owned.append(str(g["id"]))
	loadout.refresh()
	await _wait_frames(3)
	var box := loadout.panel_rect()
	var shown := 0
	var small := false
	for g in db.gear_in("reel"):
		var tile := loadout.find_child("Item_" + str(g["id"]), true, false) as Control
		if tile != null and tile.is_visible_in_tree() and box.encloses(tile.get_global_rect()):
			shown += 1
			small = small or minf(tile.get_global_rect().size.x, tile.get_global_rect().size.y) < 121.5
	_check("bütün makaralar sende: %d/%d karo görünür ve panelin içinde, en az 122; panel küçülmeden sığar (%.2f)" % [
			shown, db.gear_in("reel").size(), loadout.fit_scale()], shown == db.gear_in("reel").size() and not small
			and loadout.fit_scale() >= 0.999)
	await _shot("10b_takim_makaralar")
	loadout.close_panel()
	await _wait(0.3)
	# Öteki tekniğin karosuna dokun (kamışı varsa): onun Takım paneli.
	save.owned.append("rod_spin_light")
	bag.refresh()
	await _wait_frames(2)
	var tile := bag.find_child("Tile_spin", true, false) as Control
	if tile != null:
		var r := tile.get_global_rect()
		await _tap(Vector2(r.get_center().x, r.position.y + 90.0))
		await _wait(0.4)
	_check("öteki tekniğin karosuna dokun → onun Takım paneli", loadout.visible and loadout.technique == "spin"
			and loadout.find_child("Slot_lure", true, false) != null and bag.visible)
	await _tap_control(loadout.find_child("Shop", true, false) as Control)
	await _wait(0.4)
	_check("Takım panelinde NİNE'DE → dükkân o tekniğin Kamış sekmesinde", shop.visible and shop.current_tab() == "rod"
			and shop.technique == "spin" and not loadout.visible and not bag.visible)
	shop.close_panel()
	await _wait(0.3)


## Bir paneldeki bütün düğmeler en az 122 birim ve güvenli alanın içinde mi? (Telefon oranında
## çalıştır: 16:9 ve çentik payıyla panel ekrana sığmak için küçülür.)
func _check_panel_buttons(panel: Control, label: String) -> void:
	var view := get_viewport().get_visible_rect()
	var inset := UiKit.safe_insets(panel)
	var safe := Rect2(view.position + Vector2(inset.x, inset.y), view.size - Vector2(inset.x + inset.z, inset.y + inset.w))
	var notes := PackedStringArray()
	var count := 0
	for node in panel.find_children("*", "BaseButton", true, false):
		var b := node as BaseButton
		if not b.is_visible_in_tree():
			continue
		count += 1
		var r := b.get_global_rect()
		if minf(r.size.x, r.size.y) < 121.5:
			notes.append("%s küçük %s" % [b.name, str(r.size)])
		if not safe.encloses(r):
			notes.append("%s güvenli alan dışında" % b.name)
	_check("%s büyük ve güvenli alanda (%d düğme)%s" % [label, count, "" if notes.is_empty() else ": " + ", ".join(notes)],
			notes.is_empty() and count > 0)


## Nadirlik ipuçları: her nadirlikten bir gölge iskelenin önünde yan yana; birkaç anda görüntü
## (Nadir'in pırıltısı aralıklı). Sonra kartları nadirlik rozetleriyle.
func _play_rarity() -> void:
	_use_save(3)
	main.set("bot_camera", true)
	var db := GameState.db
	var sim := _session().sim
	await _wait(1.0)
	var kinds: Array[String] = ["rudd", "carp", "pike", "wels"]
	for i in mini(kinds.size(), sim.shadows.size()):
		var s := sim.shadows[i]
		var def := db.fish_by_id(kinds[i])
		s.fish_id = kinds[i]
		s.fish_index = db.fish_index(kinds[i])
		s.rarity = int(def["rarity"])
		s.percentile = 700000
		s.length = FishTable.shadow_length(def, s.percentile)
		s.pos = Vector2(-2.4 + i * 1.6, 0.6)
		s.heading = Vector2(1, 0)
		s.mode = FishShadow.Mode.PAUSE
		s.timer = 1_000_000
	_frame_on(Vector3(0.0, 0.0, 0.8), 0.55, deg_to_rad(62.0))
	for k in 4:
		await _wait(0.65)
		await _shot("0%d_golgeler" % (k + 1))
	var card: FishCard = main.get("card")
	for r in db.rarities.size():
		var rarity := r
		var fish_id := ""
		for f in db.fish:
			if int(f["rarity"]) == rarity:
				fish_id = str(f["id"])
		if fish_id.is_empty():
			continue
		var def := db.fish_by_id(fish_id)
		card.show_catch(db, {"fish": fish_id, "size_cm": FishTable.size_cm(def, 800000), "stars": 3, "rarity": rarity},
				{"new_species": true})
		await _wait(0.5)
		await _shot("1%d_kart_%s" % [rarity, db.rarity_id(rarity)])
		card.close_card()
		await _wait(0.1)
	# Balık Defteri: iki tür tutulmuş (kızılkanat, turna), öbürleri siluet; tutulan ve tutulmayan
	# bir türün ayrıntısı.
	var save := GameState.save
	Records.add(save.records, "rudd", 27, 3, 0)
	Records.add(save.records, "pike", 96, 4, 0)
	Records.add(save.records, "pike", 81, 2, 0)
	Records.release(save.records, "pike")
	save.pity["rare"] = 31
	save.pity["epic"] = 140
	var book: BookPanel = main.get("book_panel")
	book.open_book("pike")
	await _wait(0.4)
	await _shot("20_defter_turna")
	book.open_book("wels")
	await _wait(0.4)
	await _shot("21_defter_yayin_siluet")
	# 19 tür iki sayfada (Dalga 3 ve 4; 19. Gölün Bekçisi); ikinci sayfada teknik ve gece türleri. Kerevitin ipucu tuzağı, alabalığınki
	# sineği söyler; oranların başlığında elindeki tekniğin adı.
	var pages := 0
	for node in book.find_children("*", "Button", true, false):
		if (node as Button).text.is_valid_int():
			pages += 1
	var count := BookPanel.species(db, str(main.get("spot_id"))).size()
	_check("defterde %d tür, %d sayfa" % [count, pages], count == db.fish.size() and pages == 2)
	book.open_book("crayfish")
	await _wait(0.4)
	await _shot("22_defter_kerevit")
	var crayfish_text := _texts_in(book)
	_check("kerevitin ipucu tuzağı söyler, oranlarda teknik", crayfish_text.contains(tr("UI_BOOK_HINT_TRAP").split("%")[0])
			and crayfish_text.contains(tr("UI_TECH_" + save.technique)))
	book.open_book("trout")
	await _wait(0.4)
	await _shot("23_defter_alabalik")
	var trout_text := _texts_in(book)
	_check("alabalığın ipucu sineği söyler", trout_text.contains(tr("UI_BOOK_FLY_HINT").split("%")[0])
			and trout_text.contains(tr("UI_TECH_fly")))
	_check("defter ekrana ve güvenli alana sığar (%.2f, %s)" % [book.fit_scale(), book.panel_rect()],
			book.fit_scale() > 0.75 and _panel_inside(book))
	book.close_panel()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Panelin kutusu (ölçekli) güvenli alanın içinde mi (en çok 1 birim taşma)?
func _panel_inside(panel: Dialog) -> bool:
	var view := get_viewport().get_visible_rect()
	var inset := UiKit.safe_insets(_hud())
	var safe := Rect2(view.position + Vector2(inset.x, inset.y),
			view.size - Vector2(inset.x + inset.z, inset.y + inset.w))
	return safe.grow(1.0).encloses(panel.panel_rect())


## Bir düğümün altındaki bütün yazılar (Label), satır satır.
static func _texts_in(root: Node) -> String:
	var lines := PackedStringArray()
	for node in root.find_children("*", "Label", true, false):
		if (node as Label).is_visible_in_tree():
			lines.append((node as Label).text)
	return "\n".join(lines)


## Harita ve hızlı geçiş. Kayıt rütbe 3'ün bir puan altında başlar: tutulan balık rütbe atlatır,
## nilüferli koy açılır. Sonra rütbe 7: beş bölgeye geçilir; derin orta sandal ister.
func _play_map() -> void:
	_use_save(0)
	await _wait(1.0)
	var hud := _hud()
	_check("ilk balıktan önce harita düğmesi yok", not hud.map_button.visible)
	_use_save(3)
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	save.xp = db.rank_xp[2] - 1
	Records.add(save.records, "rudd", 999, 3, 0)
	GameState.changed.emit()
	await _wait(1.0)
	_check("ilk balıktan sonra harita düğmesi var", hud.map_button.visible)
	# Rütbe atlatan balık: nilüferli koy açılır.
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd")
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _finish_fight(Vector2(260, 520), 25.0)
	await _wait_frames(2)
	var pulsing := float(hud.get("_map_pulse")) > 0.0
	await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_ZONE_OPEN", 6.0)
	var lily := Zones.unlocked(db, save, db.zone(spot, "lily_cove"))
	_check("rütbe 3: nilüferli koy açılır, Dede söyler, harita düğmesi atar", lily and pulsing
			and str(main.get("_hint_shown")) == "UI_DEDE_ZONE_OPEN")
	await _wait(1.0)
	await _shot("01_bolge_acildi")
	await _wait_state(FishingSession.State.IDLE, 4.0)
	# Rütbe 3'te harita: kayalık burun, dere ağzı ve derin orta kilitli (çitleri ve tabelaları).
	var panel: MapPanel = main.get("map_panel")
	var fade: Fade = main.get("fade")
	await _tap_control(hud.map_button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	_check("harita düğmesine dokun → harita açılır", panel.visible)
	await _wait(0.3)
	_check("harita paneli küçülmeden sığar (%.2f; kapatma düğmesi %.0f)" % [panel.fit_scale(),
			panel.close_button.get_global_rect().size.y], panel.fit_scale() > 0.999
			and panel.close_button.get_global_rect().size.y >= 121.5)
	await _wait(0.5)
	await _shot("02_harita")
	_check_map_badges(panel)
	panel.close_panel()
	await _wait(0.3)
	await _check_debug_buttons()
	await _check_gate_walk()
	# Rütbe 7: kayalık burun ve dere ağzı da açık (oturumun erişimi ve çitler).
	save.xp = db.rank_xp[6]
	_session().set_access(Zones.open_ids(db, save, spot))
	main.call("_update_gates")
	GameState.changed.emit()
	var index := 3
	var reach := _session().range_m() + db.rules.reach_extra
	for zone_id: String in ["reeds", "lily_cove", "rocky_point", "stream_mouth", "dock_cove"]:
		if not panel.visible:
			await _tap_control(hud.map_button)
			await _wait_until(func() -> bool: return panel.visible, 2.0)
			await _wait(0.3)
		var badge := panel.view.badge(zone_id)
		if badge == null:
			_results.append("rozet yok: " + zone_id)
			continue
		if index == 3:
			await _check_zone_card(panel, zone_id)
		await _tap_zone(panel, zone_id)
		var dark := await _wait_until(func() -> bool: return fade.busy(), 1.0)
		var arrived := await _wait_until(func() -> bool: return str(main.get("zone_id")) == zone_id and not fade.busy(), 4.0)
		var stand: Vector2 = (db.zone(spot, zone_id)["stands"] as Array)[0]
		var near := 0
		for sh in _session().sim.shadows:
			if sh.mode != FishShadow.Mode.FLEE and sh.pos.distance_to(stand) <= reach + 0.5:
				near += 1
		_check("%s rozeti → bölge kartı → GİT: ekran kararır, oraya geçilir (%d gölge yakında)" % [zone_id, near],
				dark and arrived and _angler().pos2().distance_to(stand) < 0.3 and near >= 2)
		await _wait(0.6)
		await _shot("%02d_%s" % [index, zone_id])
		index += 1
	# Kilitli: derin orta (rütbe 9 ve sandal); kartında balıkları ve nedeni (Zones.lock_reason), GİT yok; geçilmez.
	await _tap_control(hud.map_button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(0.3)
	var before := _angler().pos2()
	var went := await _tap_zone(panel, "deep_water", 0.6)
	var zone_card: ZonePanel = main.get("zone_panel")
	var locked := zone_card.find_child("Locked", true, false)
	var reason := Zones.lock_reason(db, save, db.zone(spot, "deep_water"))
	var why_key := str(reason.get("key", "?"))
	var why := tr(why_key) % int(reason["rank"]) if why_key == "UI_ZONE_LOCKED_RANK" else tr(why_key)
	_check("kilitli bölgenin kartında balıkları ve nedeni, GİT yok; geçilmez", not went and zone_card.visible
			and locked != null and _texts_in(locked).contains(why) and not fade.busy()
			and _angler().pos2() == before and str(main.get("zone_id")) == "dock_cove"
			and zone_card.find_child("Fish_sturgeon", true, false) != null)
	await _shot("%02d_kilitli" % index)
	zone_card.close_panel()
	await _wait(0.3)
	_check("bölge kartı kapanınca harita açık kalır", panel.visible)
	panel.close_panel()
	await _wait(0.3)
	# En yüksek rütbede RÜTBE +1 pasif.
	save.xp = db.rank_xp[db.max_rank() - 1]
	save.settings["perf"] = true
	GameState.changed.emit()
	var settings: SettingsPanel = main.get("settings_panel")
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.3)
	var top := settings.find_child("DebugRankUp", true, false) as Button
	_check("en yüksek rütbede RÜTBE +1 pasif", top != null and top.disabled)
	settings.close_panel()
	save.settings["perf"] = false
	GameState.changed.emit()
	await _wait(0.3)
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Ayarların geliştirme düğmeleri (geliştirme sürümü, ölçüm açıkken): +1.000 ve +10.000 para; RÜTBE +1
## iki kez rütbe 3'ten 5'e. Panel açıkken bildirim çıkmaz (karartmanın altında kalmasın); kapanınca
## rütbe ve kayalık burun bildirimi, Dede söyler, harita düğmesi atar.
## Rütbe 3'te dere ağzının kapalı çiti (sazlığın solu; testçi: "çitin içinden geçiliyor, takılıyor"): çitin güneyinden
## halkayla kuzeye yürüyen balıkçı tahtanın önünde durur (çizgiyi geçmez, gövdesi tahtaya girmez); çapraz yürüyünce
## çit boyunca kayar. Çitin tahtası oyunun çizgisinin üstünde (modelin kayıklığı düzeltildi).
## Kartsız kısa yakalamada (testçi: "her balıkta göle bırak ya da kovaya sorsun") eylem düğmesi KOVAYA, üstünde
## GÖLE BIRAK (büyük, güvenli alanda): GÖLE BIRAK → balık elden suya atlar, kovadan çıkar, sevgi, bildirim; KOVAYA →
## kovada kalır; dokunulmazsa balık elde göründükçe bekler, sonra kovada kalır.
func _check_quick_choice() -> void:
	var save := GameState.save
	var hud := _hud()
	var toast: Label = hud.get("_toast")
	for choice: String in ["release", "keep", "none"]:
		await _wait_state(FishingSession.State.IDLE, 3.0)
		var count := save.bucket.size()
		var love := save.love
		_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd", 5)
		await _tap_world(Vector2(1.0, -1.0))
		await _wait_state(FishingSession.State.BITING, 20.0)
		_touch(1, Vector2(260, 520), true)
		await _finish_fight(Vector2(260, 520), 25.0)
		await _wait_frames(3)
		var button := hud.release_button
		var shown := button.is_visible_in_tree() and str(hud.get("_action_kind")) == "keep" \
				and save.bucket.size() == count + 1
		match choice:
			"release":
				var r := button.get_global_rect()
				# Çıkar çıkmaz (çekişmedeki dokunuşun devamı gibi) basmak bırakmaz: kısa koruma (Hud.RELEASE_GUARD).
				await _tap_control(button)
				await _wait_frames(2)
				_check("GÖLE BIRAK çıkar çıkmaz basılınca bırakmaz (balık kovada, seçim sürüyor)",
						save.bucket.size() == count + 1 and button.is_visible_in_tree()
						and _state() == FishingSession.State.CAUGHT)
				await _wait(Hud.RELEASE_GUARD)
				await _shot("06b_elde_secim")
				_check_buttons()
				await _tap_control(button)
				await _wait_frames(2)
				var tossed := (main.get("fish_jump") as FishJump).is_jumping()
				var freed := UiKit.upper(tr("UI_RELEASED") % tr("FISH_rudd"))
				var said := await _wait_until(func() -> bool: return toast.is_visible_in_tree() and toast.text == freed, 3.0)
				_check("kartsız yakalamada KOVAYA ve GÖLE BIRAK (%.0f birim) → balık suya atlar, kovadan çıkar, sevgi +1, \"%s\"" % [
						minf(r.size.x, r.size.y), freed], shown and minf(r.size.x, r.size.y) >= 121.5 and tossed and said
						and save.bucket.size() == count and save.love > love and _state() == FishingSession.State.IDLE
						and not button.is_visible_in_tree())
			"keep":
				await _tap_control(hud.action_button)
				await _wait_frames(2)
				_check("kartsız yakalamada KOVAYA → balık kovada, olta hemen boşta", shown
						and save.bucket.size() == count + 1 and save.love == love and _state() == FishingSession.State.IDLE
						and not button.is_visible_in_tree())
			"none":
				await _wait(1.6)
				var waiting := button.is_visible_in_tree() and _state() == FishingSession.State.CAUGHT
				await _wait_state(FishingSession.State.IDLE, 2.0)
				_check("kartsız yakalamada dokunulmazsa seçim balık elde göründükçe bekler, sonra kovada kalır", shown
						and waiting and save.bucket.size() == count + 1 and save.love == love and not button.is_visible_in_tree())


func _check_gate_walk() -> void:
	var db := GameState.db
	var spot := str(main.get("spot_id"))
	var gate: PackedVector2Array = (db.zone(spot, "stream_mouth")["gates"] as Array)[0]
	var line_z := gate[0].y
	var angler := _angler()
	var lake := _session().lake
	var start := Vector2.INF
	for x in [-27.5, -27.0, -28.0, -26.5, -28.5, -26.0, -29.0, -25.5]:
		var p := Vector2(x, line_z + 1.6)
		if lake.is_walkable(p) and lake.is_walkable(Vector2(x - 1.5, line_z + 1.0)):
			start = p
			break
	if not start.is_finite():
		_check("çitin önünde yürünecek yer bulundu", false)
		return
	angler.place(start)
	(main.get("camera") as FollowCamera).snap(main.call("_focus"))
	await _wait_frames(3)
	for i in 60:
		angler.step_dir(Vector2(0, -1), 1.0 / 30.0)
		await get_tree().process_frame
	var stopped := angler.pos2()
	var x_before := stopped.x
	await _wait(0.4)
	await _shot("02b_cit")
	for i in 30:
		angler.step_dir(Vector2(-0.7, -0.7), 1.0 / 30.0)
		await get_tree().process_frame
	# Çapraz gelişte pay yürünen yönde ölçülür: çite dik uzaklık ~0,28 m (gövde 0,22).
	var slid := angler.pos2()
	var box := ModelLibrary.bounds("fence")
	_check("kapalı çite yürüyen durur: çizgiyi geçmez, tahtanın %.2f m önünde (durdu z %.2f, çizgi %.2f); çapraz yürüyünce çit boyunca kayar (%.2f m, z %.2f; çitin modeli %.2f m)" % [
			stopped.y - line_z, stopped.y, line_z, x_before - slid.x, slid.y, box.size.x],
			stopped.y > line_z + 0.3 and stopped.y < line_z + 0.6 and slid.y > line_z + 0.25 and x_before - slid.x > 0.4
			and box.size.x > 0.0)


func _check_debug_buttons() -> void:
	var db := GameState.db
	var save := GameState.save
	var hud := _hud()
	var settings: SettingsPanel = main.get("settings_panel")
	save.settings["perf"] = true
	GameState.changed.emit()
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.4)
	var coins := save.coins
	for amount: int in SettingsPanel.DEBUG_COINS:
		await _tap_control(settings.find_child("DebugCoins%d" % amount, true, false))
		await _wait_frames(2)
	_check("+1.000 ve +10.000: para %d → %d (sol üstte)" % [coins, save.coins], save.coins == coins + 11000
			and (hud.get("_coins") as Label).text == UiKit.format_int(save.coins))
	var rank := Rank.rank(db, save)
	for i in 2:
		await _tap_control(settings.find_child("DebugRankUp", true, false))
		await _wait_frames(2)
	await _wait(1.0)
	var toast_box: Control = hud.get("_toast_box")
	_check("RÜTBE +1 iki kez: rütbe %d → %d; panel açıkken bildirim yok" % [rank, Rank.rank(db, save)],
			Rank.rank(db, save) == rank + 2 and settings.visible and not toast_box.visible)
	await _shot("02b_gelistirici")
	settings.close_panel()
	await _wait_frames(3)
	var said := str(main.get("_hint_shown"))
	var pulsing := float(hud.get("_map_pulse")) > 0.0
	var title := tr("RANK_" + db.rank_title(rank + 1))
	var ranked := await _wait_toast(UiKit.upper(tr("UI_RANK_UP") % [rank + 1, title]), 4.0)
	var opened := await _wait_toast(UiKit.upper(tr("UI_ZONE_OPENED") % tr("ZONE_rocky_point")), 10.0)
	_check("panel kapanınca rütbe ve kayalık burun bildirimi, Dede söyler, harita düğmesi atar (%s, %s, %s, %s)" % [
			ranked, opened, said, pulsing], ranked and opened and said == "UI_DEDE_ZONE_OPEN" and pulsing
			and Zones.unlocked(db, save, db.zone(str(main.get("spot_id")), "rocky_point")))
	save.settings["perf"] = false
	GameState.changed.emit()
	await _wait(0.3)


## Sandal: rütbe 9, parası var ama sandalı yok.
func _play_boat() -> void:
	_use_save(3)
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	save.xp = db.rank_xp[8]
	save.coins = 6000
	Records.add(save.records, "wels", 999, 3, 0)
	_session().set_access(Zones.open_ids(db, save, spot))
	main.call("_update_gates")
	GameState.changed.emit()
	await _wait(1.0)
	var scene: LakeScene = main.get("scene")
	var fade: Fade = main.get("fade")
	var hud := _hud()
	# 1) Sandal yokken sandala dokun: Dede, Nine'nin sandal sattığını söyler; binilmez.
	await _tap(_screen(scene.boat_point()))
	await _wait_frames(3)
	_check("sandal yokken sandala dokun → Dede Nine'yi söyler", str(main.get("_hint_shown")) == "UI_DEDE_BOAT_SHOP"
			and not bool(main.get("in_boat")))
	# 2) Nine'den sandalı al (Ekstra sekmesi: kepçe, sandal, sıradaki kova).
	var shop: ShopPanel = main.get("shop_panel")
	await _tap(_screen(_nine().head_point()))
	await _wait_until(func() -> bool: return shop.visible, 2.0)
	await _tap_control(shop.find_child("Tab_extra", true, false))
	await _wait(0.4)
	await _shot("01_ekstra")
	await _tap_card(shop, "boat", -1)
	await _wait_frames(2)
	_check("Nine'den sandal alınır", Economy.owns(db, save, Zones.BOAT) and save.coins == 6000 - int(db.gear_item("boat")["price"]))
	shop.close_panel()
	await _wait(0.8)
	# 3) Sandala dokun: ekran kararır, balıkçı derin ortada, ilk şamandıranın yanında sandalda.
	await _tap(_screen(scene.boat_point()))
	var dark := await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return bool(main.get("in_boat")) and not fade.busy(), 4.0)
	var buoys: Array = db.zone(spot, "deep_water")["buoys"]
	var at := _angler().pos2()
	_check("sandala dokun → ekran kararır, derin ortada sandaldasın (yürüme halkası yok)", dark and bool(main.get("in_boat"))
			and str(main.get("zone_id")) == "deep_water" and at.distance_to(buoys[0]) < 3.5 and hud.shore_button.visible
			and scene.boat_away() and not hud.joystick.visible)
	await _wait(0.8)
	await _shot("02_sandalda")
	var deep := _session().lake.zone_index("deep_water")
	var only_deep := true
	for sh in _session().sim.shadows:
		only_deep = only_deep and sh.zone == deep
	_check("sandaldayken gölgeler derin ortada", only_deep and _session().sim.shadows.size() > 0)
	# 4) Sandalda yürünmez: suya dokunmak atıştır, balıkçı yerinden oynamaz.
	# 3★ yayın: başlangıç takımı taşır (fazla iri olsa kopardı).
	_shadow_at(at + Vector2(0.0, -7.0), Vector2(0, 1), "wels", 600000)
	await _tap_world(at + Vector2(0.0, -5.0))
	await _wait_frames(3)
	_check("sandalda suya dokun → atış (yürüme yok)", _state() in [FishingSession.State.CASTING, FishingSession.State.WAITING]
			and _angler().pos2().distance_to(at) < 0.05)
	# 5) Yayını tut (bırakmayı bilen oyuncu gibi).
	await _wait_state(FishingSession.State.BITING, 25.0)
	await _shot("03_isirdi")
	await _reel_like_player(8, 60.0)
	_check("sandaldan yayın tutulur", _state() == FishingSession.State.CAUGHT
			and str(_session().last_catch.get("fish", "")) == "wels")
	await _wait(1.2)
	await _shot("04_tuttu")
	# Destansı balığın kartı: düğmeyle kapanır.
	var card: FishCard = main.get("card")
	await _wait_until(func() -> bool: return card.visible, 3.0)
	await _wait(FishCard.MIN_OPEN + 0.2)
	if card.visible and card.ok_button != null:
		await _tap(card.ok_button.get_global_rect().get_center())
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE, 6.0)
	await _wait(0.5)
	# 6) Haritadan derin ortaya dokun: sıradaki şamandıra.
	var panel: MapPanel = main.get("map_panel")
	await _tap_control(hud.map_button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(0.4)
	await _shot("05_harita")
	var next := await _tap_zone(panel, "deep_water")
	_check("sandalda derin ortanın kartında SIRADAKİ ŞAMANDIRA", next)
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	_check("haritadan derin orta → kart → sıradaki şamandıra", bool(main.get("in_boat"))
			and _angler().pos2().distance_to(buoys[1]) < 3.5)
	await _wait(0.5)
	await _shot("06_ikinci_samandira")
	_check_buttons()
	# 7) Kıyıya dön: iskele koyunun atış noktası, sandal iskelede.
	await _tap_control(hud.shore_button)
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy() and not bool(main.get("in_boat")), 4.0)
	var stand: Vector2 = (db.zone(spot, "dock_cove")["stands"] as Array)[0]
	_check("Kıyıya dön → iskele, sandal yerinde", not bool(main.get("in_boat")) and _angler().pos2().distance_to(stand) < 0.3
			and not scene.boat_away() and not hud.shore_button.visible and str(main.get("zone_id")) == "dock_cove")
	await _wait(0.5)
	await _shot("07_kiyida")
	# 8) Sandalda kova dolar: SAT → ekran kararır, kıyıya inilir, tezgâhın önünde dükkân Kova sekmesinde.
	await _tap(_screen(scene.boat_point()))
	await _wait_until(func() -> bool: return bool(main.get("in_boat")) and not fade.busy(), 5.0)
	while not Bucket.is_full(db, save):
		save.bucket.append({ "fish": "bream", "size_cm": 30, "stars": 1 })
	GameState.changed.emit()
	await _wait_frames(3)
	_check("sandalda kova dolu → eylem düğmesi SAT", bool(main.get("in_boat")) and str(hud.get("_action_kind")) == "sell")
	await _tap_control(hud.action_button)
	var sold_dark := await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return shop.visible, 6.0)
	await _wait(0.4)
	var nine_at := Vector2(_nine().global_position.x, _nine().global_position.z)
	_check("sandalda SAT → kıyıya inilir, tezgâhta dükkân Kova sekmesinde", sold_dark and not bool(main.get("in_boat"))
			and not scene.boat_away() and shop.visible and shop.current_tab() == "sell"
			and _angler().pos2().distance_to(nine_at) < 3.0)
	await _shot("08_sandaldan_sat")
	shop.close_panel()
	await _wait(0.3)
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Teknikler: rütbe 2'de spin açılır, takım çantası, ilk spin kamışı, dur-kalk saldırısı (iki yolu da),
## sazlıkta takılan yem, şamandıraya dönüş.
func _play_technique() -> void:
	_use_save(5)
	_roomy_bucket()
	var db := GameState.db
	var save := GameState.save
	var hud := _hud()
	var shop: ShopPanel = main.get("shop_panel")
	var bag: TechniquePanel = main.get("technique_panel")
	var bobber: Bobber = main.get("bobber")
	# Kızılkanat önceden büyük bir rekorla defterde: yeni tür ya da rekor kartı açılmasın.
	Records.add(save.records, "rudd", 999, 3, 0)
	save.xp = db.rank_xp[1] - 1
	GameState.changed.emit()
	await _wait(1.5)
	# 1) Rütbe 2'den önce teknik düğmesi yok.
	_check("rütbe 2'den önce teknik düğmesi yok", not hud.technique_button.visible)
	# 2) Bir balık rütbe atlatır: spin açılır (bildirim tekniğin ikonuyla, Dede söyler, düğme nabız gibi atar).
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd")
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _finish_fight(Vector2(260, 520), 25.0)
	await _wait_frames(3)
	var told := str(main.get("_hint_shown")) == "UI_DEDE_TECH_OPEN_spin"
	var toasted := await _wait_toast(UiKit.upper(tr("UI_TECH_OPEN") % tr("UI_TECH_spin")), 8.0)
	_check("rütbe 2: spin açılır (bildirim, Dede, nabız)", told and toasted and hud.technique_button.visible
			and float(hud.get("_tech_pulse")) > 0.0 and (hud.get("_toast_icon") as GameIcon).kind == "tech_spin")
	await _shot("01_spin_acildi")
	await _wait_state(FishingSession.State.IDLE, 5.0)
	# 3) Teknik düğmesi → Takım Çantası: spin "Nine'de".
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.4)
	_check("teknik düğmesi → takım çantası (spin Nine'de)", bag.visible and TechniquePanel.state_of(db, save, "spin") == "shop"
			and bag.find_child("Button_spin", true, false) != null)
	await _shot("02_canta")
	_check_panel_buttons(bag, "takım çantası düğmeleri")
	# 4) "Nine'de" → dükkân spin kamışlarında.
	await _tap_control(bag.find_child("Button_spin", true, false))
	await _wait_frames(3)
	await _wait(0.4)
	_check("Nine'de → dükkân spin kamışlarında", not bag.visible and shop.visible and shop.technique == "spin"
			and shop.current_tab() == "rod" and shop.find_child("Card_rod_spin_light", true, false) != null)
	await _shot("03_dukkan_spin")
	# 5) İlk spin kamışı: spin ele geçer, gölgeler yeniden doğar (yalnızca spinle gelen türler).
	save.coins = 500
	shop.refresh()
	await _wait_frames(2)
	await _tap_card(shop, "rod_spin_light", -1)
	await _wait_frames(3)
	var predators := not _session().sim.shadows.is_empty()
	for s in _session().sim.shadows:
		predators = predators and db.affinity(s.fish_id, "spin") > 0.0
	_check("ilk spin kamışı → spin elde, gölgeler yırtıcı", Economy.owns(db, save, "rod_spin_light")
			and save.technique == "spin" and _session().technique.id == "spin" and predators)
	await _wait(0.3)
	await _shot("04_spin_kamisi")
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(4)
	_check("spin elde: kamış, yem, düğme ve Dede'nin sözü", _angler().rod.style == "spin"
			and _angler().rod.gear_id == "rod_spin_light" and bobber.kind == "lure"
			and (hud.technique_button.get("_icon") as GameIcon).kind == "tech_spin"
			and str(main.get("_hint_shown")) == "UI_DEDE_TECH_FIRST_spin")
	await _wait(0.5)
	await _shot("05_spin_elde")
	# 6) Spinde atışlar: basılı tut → yem gelir; yırtıcı peşine düşer; dur-kalk → saldırır. Saldırı
	# basılıyken olduysa balık kendiliğinden takılır, bırakılmışken VUR anı açılır. İki yol da görülene
	# kadar (en çok 6 atış).
	var seen := { "auto": false, "tap": false }
	var first := {}
	for i in 6:
		var out := await _spin_cast(Vector2(0.5, -2.5), Vector2(0.5, -5.0))
		if i == 0:
			first = out
		if bool(out["caught"]) and seen.has(str(out["strike"])):
			seen[str(out["strike"])] = true
		if bool(seen["auto"]) and bool(seen["tap"]):
			break
	_check("spin: basılı tut → yem gelir (%.1f m), olta sudayken teknik düğmesi gizli" % float(first.get("moved", 0.0)),
			float(first.get("moved", 0.0)) > 0.3 and bool(first.get("hidden", false)))
	_check("spin: yırtıcı oynayan yemin peşine düşer, Dede yol gösterir", bool(first.get("followed", false))
			and bool(first.get("reel_hint", false)) and bool(first.get("follow_hint", false)))
	_check("spin: dur-kalk → basılıyken kendiliğinden takılır, tutulur", bool(seen["auto"]))
	_check("spin: dur-kalk → bırakılmışken VUR, dokununca takılır, tutulur", bool(seen["tap"]))
	_check("spin: iskelede yem çekilirken (iz halkaları) en çok %d çizim (%d)" % [TOUR_DRAWS, int(first.get("draws", 0))],
			int(first.get("draws", 0)) > 0 and int(first.get("draws", 0)) <= TOUR_DRAWS)
	# 7) Sazlıkta bekleyen yem otlara takılır: bildirim, Dede söyler, geri sarma uzun sürer.
	await _travel_to("reeds")
	await _tap_control(hud.action_button)
	await _wait_state(FishingSession.State.WAITING, 3.0)
	var snagged := await _wait_state(FishingSession.State.RETRIEVING, 6.0)
	var long_pull := _session().timer > _session().rules.retrieve_steps
	await _wait_frames(2)
	_check("sazlıkta bekleyen yem takılır (bildirim, Dede, uzun geri sarma)", snagged and long_pull
			and str(main.get("_hint_shown")) == "UI_DEDE_SNAG"
			and (hud.get("_toast") as Label).text == UiKit.upper(tr("UI_SNAGGED")))
	await _shot("10_takildi")
	await _wait_state(FishingSession.State.IDLE, 4.0)
	# 8) Çantadan şamandıraya dön: kamış, takım ve düğme şamandıranın.
	await _travel_to("dock_cove")
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.4)
	_check("takım çantasında spin elinde, şamandıra seçilebilir", bag.visible
			and TechniquePanel.state_of(db, save, "spin") == "active" and TechniquePanel.state_of(db, save, "float") == "ready")
	await _shot("11_canta_spin")
	await _tap_control(bag.find_child("Button_float", true, false))
	await _wait_frames(4)
	_check("şamandıraya dönülür (kamış, takım, düğme)", not bag.visible and save.technique == "float"
			and _session().technique.id == "float" and _angler().rod.style == "float" and bobber.kind == "float"
			and (hud.technique_button.get("_icon") as GameIcon).kind == "tech_float")
	await _wait(0.4)
	await _shot("12_samandira")
	await _play_trap()
	await _travel_to("dock_cove")
	await _play_bottom()
	await _play_fly()
	await _play_boat_bottom()
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Dip (rütbe 4): rütbe gelince haber verilir; çantadan Nine'ye, dip kamışı; uzağa atış, olta sehpada;
## zil tek tük (koklama), sonra durmadan (koşu): VUR, olta ele alınır; koklarken dokunmak kaçırır;
## sazlıkta aynalı sazan.
func _play_bottom() -> void:
	var db := GameState.db
	var save := GameState.save
	var hud := _hud()
	var shop: ShopPanel = main.get("shop_panel")
	var bag: TechniquePanel = main.get("technique_panel")
	var stand: RodStand = main.get("stand")
	save.xp = maxi(save.xp, db.rank_xp[3])
	GameState.changed.emit()
	await _wait_frames(3)
	var told := str(main.get("_hint_shown")) == "UI_DEDE_TECH_OPEN_bottom"
	var toasted := await _wait_toast(UiKit.upper(tr("UI_TECH_OPEN") % tr("UI_TECH_bottom")), 6.0)
	_check("rütbe 4: dip açılır (bildirim, Dede, nabız)", told and toasted and float(hud.get("_tech_pulse")) > 0.0)
	await _shot("13_dip_acildi")
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.3)
	_check("takım çantasında dip Nine'de", bag.visible and TechniquePanel.state_of(db, save, "bottom") == "shop")
	await _tap_control(bag.find_child("Button_bottom", true, false))
	await _wait_frames(3)
	save.coins = maxi(save.coins, 900)
	shop.refresh()
	await _wait_frames(2)
	_check("dükkân dip kamışlarında", shop.visible and shop.technique == "bottom"
			and shop.find_child("Card_rod_carp_1", true, false) != null)
	await _tap_card(shop, "rod_carp_1", -1)
	await _wait_frames(3)
	await _tap_control(shop.find_child("Tab_tackle", true, false))
	await _wait(0.3)
	await _shot("14_dukkan_kursun")
	_check("dipte iğne sekmesi kurşun (kurşun ve yem sepeti)", shop.find_child("Card_sinker", true, false) != null
			and shop.find_child("Card_feeder", true, false) != null)
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(4)
	_check("dip elde: kamış, düğme, Dede'nin sözü", _session().technique.id == "bottom" and _angler().rod.style == "bottom"
			and _angler().rod.gear_id == "rod_carp_1"
			and (hud.technique_button.get("_icon") as GameIcon).kind == "tech_bottom"
			and str(main.get("_hint_shown")) == "UI_DEDE_TECH_FIRST_bottom")
	# Uzağa atış: olta sehpaya konur; bir balık takımın yanına gelir, koklar (zil tek tük), koşar.
	var caught := await _bottom_cast(true)
	_check("dip: uzağa atar (%.1f m), olta sehpada, misina sehpadan" % float(caught["reach"]),
			float(caught["reach"]) >= 8.0 and bool(caught["on_stand"]) and bool(caught["line_from_stand"]))
	_check("dip: iskelede sehpayla en çok %d çizim (%d)" % [TOUR_DRAWS, int(caught["draws"])],
			int(caught["draws"]) > 0 and int(caught["draws"]) <= TOUR_DRAWS)
	_check("dip: zil tek tük çalar (koklama), dokunulmaz", bool(caught["sniffed"]))
	_check("dip: zil durmadan (koşu) → VUR → olta ele alınır, tutulur", bool(caught["ran"]) and bool(caught["picked_up"])
			and bool(caught["caught"]))
	# Koklarken dokunmak balığı kaçırır.
	var early := await _bottom_cast(false)
	_check("dip: koklarken dokunmak kaçırır", bool(early["early"]))
	# Sazlıkta aynalı sazan (yalnızca dip). Balıkçı kumda: çekişmede balık kuma çekilmez, suyun
	# kenarında durur (Ersin: "kuma kadar gölgelik çıkıyor").
	await _travel_to("reeds")
	_fight_on_land = false
	var mirror := await _bottom_cast(true, "mirror_carp")
	_check("sazlıkta dipte aynalı sazan (botun koyduğu gölge) tutulur", bool(mirror["caught"])
			and str(_session().last_catch.get("fish", "")) == "mirror_carp")
	_check("sazlıkta çekişmede balık kumda değil, suyun kenarında durur (%.1f m)" % _session().fight_near,
			not _fight_on_land and _session().fight_near > 0.5 and _taken.has("26c_son_metreler_reeds"))
	await _shot_once("18_aynali_sazan")
	var card: FishCard = main.get("card")
	if card.visible:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 5.0)
	_check("dip bitince sehpa kalkar", not stand.visible and not _angler().rod_on_stand)


## Sandalda dip (rütbe 9; sinekten sonra, rütbe atlayışı sineği erken açmasın): çantadan dip seçilir,
## sandal alınır, binilir; sehpa teknenin içinde, küpeştede (suyun üstünde).
func _play_boat_bottom() -> void:
	var db := GameState.db
	var save := GameState.save
	var hud := _hud()
	var bag: TechniquePanel = main.get("technique_panel")
	var stand: RodStand = main.get("stand")
	var fade: Fade = main.get("fade")
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.3)
	await _tap_control(bag.find_child("Button_bottom", true, false))
	await _wait_frames(4)
	_check("çantadan dip seçilir", not bag.visible and _session().technique.id == "bottom")
	save.xp = maxi(save.xp, db.rank_xp[8])
	save.coins = maxi(save.coins, int(db.gear_item(Zones.BOAT)["price"]))
	Economy.buy(db, save, Zones.BOAT)
	GameState.changed.emit()
	await _wait_frames(3)
	main.call("_go_boat", 0)
	await _wait_until(func() -> bool: return bool(main.get("in_boat")) and not fade.busy(), 5.0)
	await _wait(0.5)
	await _tap_control(hud.action_button)
	var cast_out := await _wait_state(FishingSession.State.WAITING, 3.0)
	await _wait(1.0)
	# Sandalın tabanı su hizasında (LakeScene.BOAT_Y + BOAT_FLOOR): sehpa balıkçıyla aynı tabanda.
	var on_board := Vector2(stand.global_position.x, stand.global_position.z).distance_to(_angler().pos2())
	var floor_gap := absf(stand.global_position.y - _angler().global_position.y)
	_check("sandalda dip: sehpa teknede (yanda %.2f m, tabandan %.2f m)" % [on_board, floor_gap],
			cast_out and stand.visible and on_board < 0.45 and floor_gap < 0.06)
	await _shot("19_sandalda_dip")
	await _tap(Vector2(260, 520))
	await _wait_state(FishingSession.State.IDLE, 5.0)


## Yalnızca sinek bölümü (hızlı deneme): rütbe 6'nın kaydı; spin ve dipin haberi verilmiş (açılışta
## Dede sineği söylesin).
func _play_fly_only() -> void:
	_use_save(5)
	_roomy_bucket()
	var db := GameState.db
	var save := GameState.save
	Records.add(save.records, "rudd", 999, 3, 0)
	for t: String in ["spin", "bottom"]:
		save.flags["told_open_" + t] = true
	save.xp = db.rank_xp[5]
	GameState.changed.emit()
	await _wait(1.5)
	await _play_fly()
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Yalnızca tuzak bölümü (rütbe 2'nin kaydından; hızlı deneme).
func _play_trap_only() -> void:
	_use_save(5)
	_roomy_bucket()
	var db := GameState.db
	var save := GameState.save
	Records.add(save.records, "rudd", 999, 3, 0)
	save.flags["told_open_spin"] = true
	save.xp = db.rank_xp[1]
	GameState.changed.emit()
	await _wait(1.5)
	await _play_trap()
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Kerevit tuzağı (rütbe 3): rütbe gelince haber; çantada tuzak satırı "Nine'de" → dükkânın Ekstra
## sekmesi, ilk tuzak alınır (Nine nasıl bırakılacağını söyler); iskele koyunda kurulmaz; sazlıkta
## "Tuzak bırak": tuzak uçar, sığ suya düşer (Dede anlatır); boş tuzağa dokun → panel (bekle); saat
## ileri alınır → rozet 2/4, dokun → kerevitler kovaya, yeni tür kartı; uzun süre sonra en çok 4; kova
## dolunca kalanı tuzakta bekler; saat geri alınınca bir şey kaybolmaz; uzaktaki tuzağa dokununca
## balıkçı yürür ve toplar; haritada tuzak; boş tuzak kaldırılır. Saat bot süresince sabit (fixed_unix).
func _play_trap() -> void:
	var db := GameState.db
	var save := GameState.save
	var rules := db.rules
	var hud := _hud()
	var spot := str(main.get("spot_id"))
	var shop: ShopPanel = main.get("shop_panel")
	var bag: TechniquePanel = main.get("technique_panel")
	var traps: TrapMarkers = main.get("traps")
	var trap_panel: TrapPanel = main.get("trap_panel")
	var card: FishCard = main.get("card")
	var clock := GameState.clock
	var t0 := clock.now_unix()
	clock.fixed_unix = t0
	await _travel_to("dock_cove")
	# 1) Rütbe 3: tuzak açılır (bildirim, Dede, nabız).
	save.xp = maxi(save.xp, db.rank_xp[2])
	GameState.changed.emit()
	await _wait_frames(3)
	var told := str(main.get("_hint_shown")) == "UI_DEDE_TRAP_OPEN"
	var toasted := await _wait_toast(UiKit.upper(tr("UI_TRAP_OPEN")), 8.0)
	_check("rütbe 3: tuzak açılır (bildirim, Dede, nabız)", told and toasted and float(hud.get("_tech_pulse")) > 0.0)
	await _shot("40_tuzak_acildi")
	# 2) Çantada tuzak satırı "Nine'de" → dükkânın Ekstra sekmesi; ilk tuzak alınır.
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.4)
	_check("çantada tuzak satırı (Nine'de)", bag.visible and bag.find_child("TrapRow", true, false) != null
			and TechniquePanel.trap_state(db, save) == "shop" and bag.find_child("Button_trap", true, false) != null)
	_check("çanta tuzak satırıyla küçülmeden sığar (%.2f)" % bag.fit_scale(), bag.fit_scale() > 0.999)
	await _shot("41_canta_tuzak")
	_check_panel_buttons(bag, "çanta düğmeleri (tuzak satırıyla)")
	await _tap_control(bag.find_child("Button_trap", true, false))
	await _wait_frames(3)
	await _wait(0.4)
	_check("Nine'de → dükkân Ekstra sekmesinde ilk tuzak", not bag.visible and shop.visible
			and shop.current_tab() == "extra" and shop.find_child("Card_trap_1", true, false) != null)
	save.coins = maxi(save.coins, 600)
	shop.refresh()
	await _wait_frames(2)
	await _tap_card(shop, "trap_1", -1)
	await _wait_frames(3)
	_check("ilk tuzak alınır (Nine nasıl bırakılacağını söyler)", Economy.owns(db, save, "trap_1")
			and str(shop.get("_line_key")) == "UI_NINE_TRAP")
	await _shot("42_dukkan_tuzak")
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(4)
	# 3) İskele koyunda tuzak kurulmaz.
	_check("iskele koyunda tuzak satırı: Sazlık, kayalık", TechniquePanel.trap_state(db, save, spot,
			str(main.get("zone_id"))) == "zone")
	# 4) Sazlıkta "Tuzak bırak": tuzak uçar ve balıkçının yakınındaki sığ suya düşer; Dede anlatır.
	await _travel_to("reeds")
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.4)
	_check("sazlıkta tuzak satırı: Tuzak bırak", bag.visible
			and TechniquePanel.trap_state(db, save, spot, str(main.get("zone_id"))) == "place")
	await _tap_control(bag.find_child("Button_trap", true, false))
	await _wait_frames(2)
	var flying := traps.is_flying()
	await _wait_until(func() -> bool: return not traps.is_flying(), 3.0)
	await _wait_frames(3)
	var id := int(save.traps[0]["id"]) if save.traps.size() == 1 else -1
	var near := id >= 0 and TrapSim.position(save.traps[0]).distance_to(_angler().pos2()) <= rules.trap_near.y + 0.1
	var placed_toast := await _wait_toast(UiKit.upper(tr("UI_TRAP_PLACED") % roundi(rules.trap_fill_s / 60.0)), 3.0)
	_check("tuzak uçar, yakındaki sığ suya düşer (Dede anlatır)", flying and near and traps.has_mark(id) and placed_toast
			and str(main.get("_hint_shown")) == "UI_DEDE_TRAP_FIRST")
	await _wait(0.6)
	await _shot("43_tuzak_kuruldu")
	# 5) Boş tuzağa dokun: panel (sıradaki kerevit ne zaman), Bekle.
	await _tap(_screen(traps.mark_point(id)))
	await _wait_frames(3)
	_check("boş tuzağa dokun → panel (yazılar oyunun dilinde)", trap_panel.visible and trap_panel.trap_id == id
			and (trap_panel.find_child("Button_wait", true, false) as Button).text == UiKit.upper(tr("UI_TRAP_WAIT")))
	await _wait(0.4)
	_check_panel_buttons(trap_panel, "boş tuzak paneli düğmeleri")
	await _shot("44_bos_tuzak")
	await _tap_control(trap_panel.find_child("Button_wait", true, false))
	await _wait_frames(3)
	# 6) Saat ilerler (oyun kapalıyken gibi): rozet 2/4; dokun → kerevitler kovaya, yeni tür kartı.
	var bucket := save.bucket.size()
	clock.fixed_unix = t0 + 2 * rules.trap_fill_s + 30
	await _wait(1.3)
	_check("saat ilerleyince rozet 2/%d" % rules.trap_max, traps.shown_count(id) == 2)
	await _shot("45_tuzak_2")
	await _tap(_screen(traps.mark_point(id)))
	await _wait_frames(3)
	var collect_button := trap_panel.find_child("Button_collect", true, false) as Button
	_check("kerevitli tuzağa dokun → panel: \"Tuzakta 2 kerevit\", TOPLA ve KALDIR", trap_panel.visible
			and collect_button != null and _texts_in(trap_panel).contains(tr("UI_TRAP_HAS") % 2)
			and trap_panel.find_child("Button_remove", true, false) != null)
	await _shot("45b_tuzak_paneli")
	if collect_button != null:
		await _tap_control(collect_button)
	await _wait_frames(3)
	var got := save.bucket.size() - bucket
	await _wait(0.8)
	await _shot("46_kerevit_elde")
	await _wait_until(func() -> bool: return card.visible, 3.0)
	_check("dokun → 2 kerevit kovaya, yeni tür kartı, rozet 0", got == 2 and save.records.has("crayfish") and card.visible
			and traps.shown_count(id) == 0)
	await _wait(FishCard.MIN_OPEN + 0.2)
	await _shot("47_kerevit_karti")
	if card.visible and card.ok_button != null:
		await _tap(card.ok_button.get_global_rect().get_center())
	await _wait_until(func() -> bool: return not card.visible, 3.0)
	await _wait(0.5)
	# 7) Uzun süre sonra en çok trap_max (üst sınır); kova dolunca kalanı tuzakta bekler.
	clock.fixed_unix = t0 + 50 * rules.trap_fill_s
	await _wait(1.3)
	_check("uzun süre sonra en çok %d (üst sınır)" % rules.trap_max, traps.shown_count(id) == rules.trap_max)
	await _shot("48_tuzak_dolu")
	while Bucket.capacity(db, save) - save.bucket.size() > 1:
		save.bucket.append({ "fish": "rudd", "size_cm": 20, "stars": 1 })
	await _tap_trap_button(trap_panel, id, "Button_collect")
	# Kartsız toplama: kerevit elde (kodla kurulan model, sırtı kameraya dönük).
	await _wait(0.5)
	await _shot("48b_kerevit_elde")
	var left_toast := await _wait_toast(UiKit.upper(tr("UI_TRAP_LEFT") % (rules.trap_max - 1)), 5.0)
	_check("kova dolunca kalanı tuzakta bekler", Bucket.is_full(db, save) and traps.shown_count(id) == rules.trap_max - 1
			and left_toast)
	# 8) Saat geri alınınca bir şey kaybolmaz.
	clock.fixed_unix = t0
	await _wait(1.3)
	_check("saat geri alınınca kerevit kaybolmaz", traps.shown_count(id) == rules.trap_max - 1)
	# 9) Uzaktaki tuzağa dokun: balıkçı kıyı yolundan yürür, varınca toplar.
	save.bucket.clear()
	GameState.changed.emit()
	var trap_at := TrapSim.position(save.traps[0])
	var lake := _session().lake
	var reach := float((main.get_script() as Script).get_script_constant_map().get("TRAP_REACH", 5.0))
	var away := Dice.NO_POINT
	for k in 24:
		var p := _angler().pos2() + Vector2.from_angle(TAU * k / 24.0) * 7.5
		if lake.in_world(p) and lake.shore_distance(p) < -0.8 and p.distance_to(trap_at) > reach + 2.0 \
				and str(Zones.at(db, spot, p).get("id", "")) == "reeds":
			away = p
			break
	if Dice.is_point(away):
		_angler().place(away)
		main.call("_snap_camera")
		await _wait(0.5)
		await _tap(_screen(traps.mark_point(id)))
		var walked := await _wait_until(func() -> bool: return trap_panel.visible, 15.0)
		var near_trap := _angler().pos2().distance_to(trap_at) <= reach + 0.6
		var collect := trap_panel.find_child("Button_collect", true, false) as Button
		if collect != null:
			await _tap_control(collect)
		var took := await _wait_until(func() -> bool: return save.bucket.size() >= rules.trap_max - 1, 3.0)
		_check("uzaktaki tuzağa dokun → balıkçı yürür, panel açılır, TOPLA", walked and near_trap and took)
	else:
		_check("uzaktaki tuzağa dokun: uzak yer bulunamadı", false)
	await _wait(2.5)
	# 10) Haritada tuzak işareti.
	var map_panel: MapPanel = main.get("map_panel")
	await _tap_control(hud.map_button)
	await _wait_until(func() -> bool: return map_panel.visible, 2.0)
	await _wait(0.4)
	var marks := 0
	for node in map_panel.find_children("*", "GameIcon", true, false):
		if (node as GameIcon).kind == "trap":
			marks += 1
	_check("haritada tuzak işareti", marks == save.traps.size())
	await _shot("49_harita_tuzak")
	map_panel.close_panel()
	await _wait(0.3)
	# 11) Boş tuzak kaldırılır: çantaya döner.
	await _tap(_screen(traps.mark_point(id)))
	await _wait_frames(3)
	if trap_panel.visible:
		await _wait(0.3)
		await _tap_control(trap_panel.find_child("Button_remove", true, false))
		await _wait_frames(3)
	_check("boş tuzak kaldırılır (çantaya döner)", save.traps.is_empty() and not traps.has_mark(id)
			and TrapSim.spare(db, save) == 1)
	await _check_trap_move(bag, trap_panel, traps)
	# Sonraki bölümler boş kovayla ve gerçek saatle başlar.
	clock.fixed_unix = -1
	save.bucket.clear()
	GameState.changed.emit()
	await _wait_frames(2)


## Tuzağa dokunur, panel açılınca düğmesine (Button_collect, Button_remove, Button_wait) basar.
func _tap_trap_button(trap_panel: TrapPanel, id: int, button: String) -> void:
	var traps: TrapMarkers = main.get("traps")
	await _tap(_screen(traps.mark_point(id)))
	await _wait_until(func() -> bool: return trap_panel.visible, 3.0)
	await _wait(0.3)
	var b := trap_panel.find_child(button, true, false) as Button
	if b == null:
		_results.append("tuzak panelinde düğme yok: " + button)
		return
	await _tap_control(b)
	await _wait_frames(3)


## Testçi: "üçünü sazlığa kurdum, kayalığa kuramadım, kurulan geri alınmıyor". Altı tuzak satılır (dükkânda
## sırayla, sonuncusu altıncı). Sazlıkta bütün tuzaklar kuruluyken kayalık burunda çantada BURAYA TAŞI: en eski
## tuzak oraya gelir, içindeki kerevitler kovaya. Kerevitli tuzak panelden KALDIR: önce kovaya, sonra çantaya.
func _check_trap_move(bag: TechniquePanel, trap_panel: TrapPanel, traps: TrapMarkers) -> void:
	var db := GameState.db
	var save := GameState.save
	var rules := db.rules
	var clock := GameState.clock
	var spot := str(main.get("spot_id"))
	var hud := _hud()
	var ids: Array[String] = []
	for g in db.gear_in("trap"):
		ids.append(str(g["id"]))
	_check("dükkânda altı tuzak (%d)" % ids.size(), ids.size() == 6)
	# Bir tuzak sazlıkta (öteki tuzaklar alınmamış: hepsi kurulu); saat ilerler, içine iki kerevit girer.
	save.xp = maxi(save.xp, db.rank_xp[4])
	GameState.changed.emit()
	await _travel_to("reeds")
	await _tap_control(hud.technique_button)
	await _wait_until(func() -> bool: return bag.visible, 2.0)
	await _wait(0.3)
	await _tap_control(bag.find_child("Button_trap", true, false))
	await _wait_until(func() -> bool: return not save.traps.is_empty() and not traps.is_flying(), 4.0)
	await _wait(0.6)
	var old_id := int(save.traps[0]["id"]) if save.traps.size() == 1 else -1
	clock.fixed_unix = int(save.traps[0]["last_unix"]) + 2 * rules.trap_fill_s + 30 if old_id >= 0 else clock.now_unix()
	await _wait(1.3)
	# Kayalık burunda: çantada BURAYA TAŞI.
	await _travel_to("rocky_point")
	await _tap_control(hud.technique_button)
	await _wait_until(func() -> bool: return bag.visible, 2.0)
	await _wait(0.4)
	var state := TechniquePanel.trap_state(db, save, spot, str(main.get("zone_id")))
	var button := bag.find_child("Button_trap", true, false) as Button
	_check("hepsi kuruluyken kayalık burunda çantada BURAYA TAŞI", state == "move" and button != null
			and button.text == UiKit.upper(tr("UI_BAG_TRAP_MOVE")))
	await _shot("49b_canta_tasi")
	var bucket := save.bucket.size()
	if button != null:
		await _tap_control(button)
	var moved_now := func() -> bool: return save.traps.size() == 1 and int(save.traps[0]["id"]) != old_id and not traps.is_flying()
	var moved := await _wait_until(moved_now, 5.0)
	var toast := await _wait_toast(UiKit.upper(tr("UI_TRAP_MOVED")), 4.0)
	_check("BURAYA TAŞI → en eski tuzak kayalık buruna gelir, 2 kerevit kovaya (bildirim)", moved and toast
			and str(save.traps[0]["zone"]) == "rocky_point" and save.bucket.size() - bucket == 2
			and not traps.has_mark(old_id))
	await _wait(0.6)
	await _shot("49c_tasindi")
	await _close_card(main.get("card"))
	await _wait(0.5)
	# Kerevitli tuzak panelden KALDIR: önce kovaya, sonra çantaya.
	var trap_id := int(save.traps[0]["id"])
	clock.fixed_unix = int(save.traps[0]["last_unix"]) + rules.trap_fill_s + 30
	await _wait(1.3)
	bucket = save.bucket.size()
	await _tap_trap_button(trap_panel, trap_id, "Button_remove")
	await _wait(0.5)
	_check("kerevitli tuzak KALDIR: kerevit kovaya, tuzak çantaya", save.traps.is_empty()
			and save.bucket.size() - bucket == 1 and TrapSim.spare(db, save) == 1)
	await _close_card(main.get("card"))


## Sinek (rütbe 7): rütbe gelince haber; iskelede çantadan Nine'ye, sinek kamışı alınır ama ele
## geçmez (Nine dere ağzını söyler), Sinek sekmesi; çantada "Dere ağzında"; dere ağzında sinek
## seçilir; akıntıya atış: sinek sürüklenir, alabalık altına gelir, halka çıkınca VUR, çırpınırken
## sudan sıçrar, tutulur; halkadan önce dokunmak kaçırır; durgun suda sinek kendiliğinden döner (Dede
## söyler); dere ağzından çıkınca şamandıraya dönülür (bildirim).
func _play_fly() -> void:
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	var hud := _hud()
	var shop: ShopPanel = main.get("shop_panel")
	var bag: TechniquePanel = main.get("technique_panel")
	var bobber: Bobber = main.get("bobber")
	await _travel_to("dock_cove")
	save.xp = maxi(save.xp, db.rank_xp[6])
	GameState.changed.emit()
	await _wait_frames(3)
	var told := str(main.get("_hint_shown")) == "UI_DEDE_TECH_OPEN_fly"
	var toasted := await _wait_toast(UiKit.upper(tr("UI_TECH_OPEN") % tr("UI_TECH_fly")), 6.0)
	_check("rütbe 7: sinek açılır (bildirim, Dede, nabız)", told and toasted and float(hud.get("_tech_pulse")) > 0.0)
	await _shot("20_sinek_acildi")
	# İskelede: çantada sinek Nine'de; sinek kamışı alınır ama ele geçmez.
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.3)
	var at_nine := bag.visible and TechniquePanel.state_of(db, save, "fly", spot, "dock_cove") == "shop"
	await _tap_control(bag.find_child("Button_fly", true, false))
	await _wait_frames(3)
	save.coins = maxi(save.coins, 2000)
	shop.refresh()
	await _wait_frames(2)
	_check("çantada sinek Nine'de → dükkân sinek kamışlarında", at_nine and shop.visible and shop.technique == "fly"
			and shop.current_tab() == "rod" and shop.find_child("Card_rod_fly_1", true, false) != null)
	var before := save.technique
	await _tap_card(shop, "rod_fly_1", -1)
	await _wait_frames(3)
	_check("iskelede sinek kamışı: teknik ele geçmez, Nine dere ağzını söyler", Economy.owns(db, save, "rod_fly_1")
			and save.technique == before and _session().technique.id == before
			and str(shop.get("_line_key")) == "UI_NINE_FLY_ZONE")
	await _tap_control(shop.find_child("Tab_tackle", true, false))
	await _wait(0.3)
	_check("sinekte iğne sekmesi Sinek (kuru sinek, nimf, streamer)", shop.find_child("Card_fly_dry", true, false) != null
			and shop.find_child("Card_fly_nymph", true, false) != null
			and shop.find_child("Card_fly_streamer", true, false) != null)
	await _shot("21_dukkan_sinek")
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait_frames(4)
	# Çantada sinek "Dere ağzında": seçilmez.
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.3)
	var where := bag.find_child("Button_fly", true, false) as Button
	var where_ok := where != null and where.text == UiKit.upper(tr("UI_TECH_fly_WHERE"))
	if where != null:
		await _tap_control(where)
		await _wait_frames(3)
	_check("iskelede çantada sinek \"Dere ağzında\", seçilmez", where_ok and bag.visible and save.technique == before)
	await _shot("22_canta_dere_agzinda")
	await _tap(bag.close_button.get_global_rect().get_center())
	await _wait_frames(4)
	# Dere ağzında sinek seçilir: kamış, sinek, düğme ve Dede'nin sözü.
	await _travel_to("stream_mouth")
	await _tap_control(hud.technique_button)
	await _wait_frames(3)
	await _wait(0.3)
	var ready := TechniquePanel.state_of(db, save, "fly", spot, "stream_mouth") == "ready"
	await _tap_control(bag.find_child("Button_fly", true, false))
	await _wait_frames(4)
	_check("dere ağzında sinek seçilir: kamış, sinek, düğme, Dede'nin sözü", ready and not bag.visible
			and save.technique == "fly" and _session().technique.id == "fly" and _angler().rod.style == "fly"
			and _angler().rod.gear_id == "rod_fly_1"
			and bobber.kind == "fly" and (hud.technique_button.get("_icon") as GameIcon).kind == "tech_fly"
			and str(main.get("_hint_shown")) == "UI_DEDE_TECH_FIRST_fly")
	await _wait(0.5)
	await _shot("23_sinek_elde")
	# Akıntıya atış: sinek sürüklenir, alabalık altına gelir, halka çıkınca VUR; çırpınırken sıçrar.
	var out := await _fly_cast("trout", true)
	_check("sinek: akıntıyla sürüklenir (%.1f m), misina sineğe uzanır, Dede halkayı bekletir" % float(out["drift"]),
			float(out["drift"]) > 0.5 and bool(out["line"]) and bool(out["drift_hint"]))
	_check("sinek: alabalık altına gelir, halka çıkar, VUR'la takılır", bool(out["under"]) and bool(out["rise"])
			and bool(out["hooked"]))
	_check("sinek: alabalık çırpınırken sudan sıçrar, tutulur", bool(out["jumped"]) and bool(out["caught"]))
	var early := await _fly_cast("trout", false)
	_check("sinek: halkadan önce dokunmak kaçırır", bool(early["early"]))
	var still := await _fly_cast("", false)
	_check("sinek: durgun suda kendiliğinden döner, Dede akıntıyı söyler", bool(still["came_back"])
			and str(main.get("_hint_shown")) == "UI_DEDE_FLY_STILL")
	# Dere ağzından çıkınca şamandıraya dönülür (bölgenin adından sonra bildirim).
	main.call("_travel", "dock_cove")
	var switched := await _wait_toast(UiKit.upper(tr("UI_TECH_FLY_ONLY")), 8.0)
	_check("dere ağzından çıkınca şamandıraya dönülür (bildirim, kamış, takım)", switched and save.technique == "float"
			and _session().technique.id == "float" and _angler().rod.style == "float" and bobber.kind == "float")
	await _shot("27_samandiraya_dondu")
	await _wait_until(func() -> bool: return not (main.get("fade") as Fade).busy(), 4.0)


## Sinekte bir atış: atış noktasından akıntının güçlü olduğu suya (fish_id boşsa durgun suya) atar.
## fish_id verilirse o türden bir gölge sineğin akıntı aşağısında ona bakar (ötekiler uzakta).
## strike: halka çıkınca VUR'a dokunur ve bir oyuncu gibi çekişir; değilse balık sineğin altına
## gelince dokunur (erken). Balık yoksa sinek kendiliğinden dönene kadar bekler. Her an bir kez
## görüntülenir. at: dokunulan yer (ekranın her yeri eylem); verilmezse sol kenar, çekişmede eylem düğmesi.
func _fly_cast(fish_id: String, strike: bool, at: Vector2 = Vector2.INF) -> Dictionary:
	var out := { "drift": 0.0, "drift_hint": false, "line": false, "under": false, "rise": false, "hooked": false,
			"jumped": false, "caught": false, "early": false, "came_back": false }
	var finger := at if at.is_finite() else Vector2(260, 520)
	var session := _session()
	var card: FishCard = main.get("card")
	var target := _fly_target(session, not fish_id.is_empty())
	if not target.is_finite():
		_results.append("sinek: atılacak su bulunamadı")
		return out
	if fish_id.is_empty():
		for s in session.sim.shadows:
			s.pos = target + Vector2(30.0, 30.0)
			s.mode = FishShadow.Mode.PAUSE
			s.timer = 1_000_000
	else:
		var down := session.lake.flow_at(target).normalized()
		_shadow_at(target + down * 2.0, -down, fish_id, 300000)
	_seen_jump = false
	await _tap_world(target)
	if not await _wait_state(FishingSession.State.WAITING, 3.0):
		return out
	var landed := session.bobber
	await _wait_frames(8)
	out["drift_hint"] = str(main.get("_hint_shown")) == "UI_HINT_FLY_DRIFT"
	var line: FishingLine = main.get("line")
	out["line"] = line.visible and line.to.distance_to(_angler().rod_tip()) > 2.0
	await _shot_once("24_sinek_akintida")
	if fish_id.is_empty():
		# Durgun suda sinek kımıldamaz: kısa bir süre sonra kendiliğinden döner.
		out["came_back"] = await _wait_state(FishingSession.State.RETRIEVING, 4.0)
		await _wait_frames(3)
		await _wait_state(FishingSession.State.IDLE, 4.0)
		return out
	out["under"] = await _wait_state(FishingSession.State.NIBBLING, 8.0)
	out["drift"] = session.bobber.distance_to(landed)
	if not out["under"]:
		return out
	await _wait_frames(2)
	await _shot_once("25_altinda_alabalik")
	if not strike:
		await _tap(finger)
		await _wait_frames(2)
		out["early"] = _state() == FishingSession.State.LOST and session.last_loss == "early"
		await _wait_state(FishingSession.State.IDLE, 4.0)
		return out
	out["rise"] = await _wait_state(FishingSession.State.BITING, 4.0) and str(main.get("_hint_shown")) == "UI_HINT_FLY_RISE"
	if _state() != FishingSession.State.BITING:
		return out
	await _shot_once("26_halka")
	_touch(1, finger, true)
	await _wait_frames(2)
	out["hooked"] = _state() == FishingSession.State.FIGHTING
	_touch(1, finger, false)
	await _wait_frames(1)
	if _state() == FishingSession.State.FIGHTING:
		await _reel_like_player(6, 40.0, at)
	out["jumped"] = _seen_jump
	out["caught"] = _state() == FishingSession.State.CAUGHT
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE or card.visible, 4.0)
	if card.visible:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 5.0)
	return out


## Sinek için hedef: atış noktasından menzilde, akıntının güçlü olduğu su (akıntı yukarısına bakan
## yönlerden; akıntı aşağısında 2 m de su, balık oraya konur) ya da (flowing false) durgun su.
## Bulunamazsa sonsuz.
func _fly_target(session: FishingSession, flowing: bool) -> Vector2:
	var lake := session.lake
	var up := -lake.strongest_flow().normalized()
	var reach := session.range_m() - 0.5
	for k in 24:
		var dir := up.rotated(deg_to_rad(15.0 * ((k + 1) >> 1)) * (1.0 if k % 2 == 1 else -1.0))
		for d: float in [6.0, 5.0, 7.0, 4.0, 8.0]:
			if d > reach:
				continue
			var p := session.angler + dir * d
			# Arayüzün altındaki noktaya dokunulmaz: atış kısalmasın, yön biraz döner.
			if _under_hud(p):
				break
			if not lake.is_water(p) or lake.shore_distance(p) < 0.8:
				continue
			var flow := lake.flow_at(p)
			if flowing and flow.length() > 0.6 and lake.is_water(p + flow.normalized() * 2.0) \
					and lake.flow_at(p + flow.normalized() * 2.0).length() > 0.3:
				return p
			if not flowing and flow.length() < 0.02:
				return p
	return Vector2.INF


## Göldeki nokta ekranda arayüzün bir düğmesinin (saat çipi, kova, harita...) altında mı: bot düğmeye değil
## suya dokunsun (oyuncu da düğmenin altındaki suya dokunamaz; Dalga 4'ten beri saat çipi bir düğme).
## Şişeye gerçek dokunuşla (ekrandaysa ve bir düğmenin altında değilse: InputRouter'ın "bottle" hedefi); değilse
## main'in işlevi doğrudan (günlüğe yazar: sandaldan uzak kıyıdaki şişe ekranın dışında).
func _tap_bottle(bottle: BottleMarker) -> void:
	var at := _screen(bottle.point())
	if get_viewport().get_visible_rect().grow(-24.0).has_point(at) and not _under_hud(bottle.spot()):
		print("şişeye dokunuldu (%d, %d)" % [roundi(at.x), roundi(at.y)])
		await _tap(at)
		return
	print("şişe ekranın dışında (%d, %d): main'e doğrudan" % [roundi(at.x), roundi(at.y)])
	main.call("_on_bottle_tapped")


func _under_hud(p: Vector2) -> bool:
	var screen := _screen(Vector3(p.x, 0.0, p.y))
	for b: TouchButton in _hud().buttons():
		if b.is_visible_in_tree() and b.hit_rect().grow(12.0).has_point(screen):
			return true
	return false


## Haritadan geçer (main._travel) ve kararmanın bitmesini bekler.
func _travel_to(zone: String) -> void:
	var fade: Fade = main.get("fade")
	main.call("_travel", zone)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	await _wait(0.4)


## Dipte bir atış: balıkçının baktığı yöne atar (takım menzilin sonuna düşer); bir balığı (fish_id)
## takımla balıkçının arasına koyar; koklamada dokunmaz (strike false ise ilk koklamada dokunur:
## erken), koşuda (tap_delay kare sonra) VUR'a dokunur ve bir oyuncu gibi çekişir. at: dokunulan yer;
## verilmezse sol kenar, çekişmede eylem düğmesi.
func _bottom_cast(strike: bool, fish_id: String = "carp", at: Vector2 = Vector2.INF, tap_delay: int = 6) -> Dictionary:
	var out := { "reach": 0.0, "on_stand": false, "line_from_stand": false, "sniffed": false, "ran": false,
			"picked_up": false, "caught": false, "early": false, "draws": 0 }
	var finger := at if at.is_finite() else Vector2(260, 520)
	var stand: RodStand = main.get("stand")
	var card: FishCard = main.get("card")
	var fish := _shadow_at(_angler().pos2() + _angler().facing * 3.0, Vector2(0, 1), fish_id, 300000)
	await _tap_control(_hud().action_button)
	if not await _wait_state(FishingSession.State.WAITING, 3.0):
		return out
	await _wait_frames(3)
	var session := _session()
	out["reach"] = session.angler.distance_to(session.bobber)
	out["on_stand"] = stand.visible and _angler().rod_on_stand
	var line: FishingLine = main.get("line")
	out["line_from_stand"] = (line.from_point.call() as Vector3).distance_to(stand.tip_point()) < 0.01
	out["draws"] = int((await _measure_draws())["draws"])
	if fish != null:
		var toward := (session.angler - session.bobber).normalized()
		fish.pos = session.bobber + toward * 2.0
		# Kurşuna dönük: tam ters bakan gölge dönemez (yönün karışımı aynı doğruda kalır), uzaklaşırdı.
		fish.heading = -toward
		fish.mode = FishShadow.Mode.PAUSE
		fish.timer = 1_000_000
	await _shot_once("15_dip_sehpa")
	if not _taken.has("15b_sehpa_yakin"):
		# Sehpa, kamış ve zil yakından (bir kez): kamerayı bot sürer, sonra main'e bırakır.
		main.set("bot_camera", true)
		_frame_on(stand.global_position + Vector3(0.0, 0.45, 0.0), 0.32, deg_to_rad(40.0))
		await _wait_frames(3)
		await _shot_once("15b_sehpa_yakin")
		main.set("bot_camera", false)
	if not await _wait_state(FishingSession.State.NIBBLING, 25.0):
		return out
	# İlk koklama: zil çınlar, kamışın ucu seğirir (sehpanın seğirmesi olayın görünen izi).
	out["sniffed"] = await _wait_until(func() -> bool: return float(stand.get("_twitch")) > 0.0, 4.0)
	await _wait_frames(2)
	await _shot_once("16_koklama")
	if not strike:
		await _tap(finger)
		await _wait_frames(2)
		out["early"] = _state() == FishingSession.State.LOST and _session().last_loss == "early"
		await _wait_state(FishingSession.State.IDLE, 4.0)
		return out
	if not await _wait_state(FishingSession.State.BITING, 12.0):
		return out
	await _wait_frames(tap_delay)
	out["ran"] = stand.get("_running") == true
	await _shot_once("17_kosu")
	_touch(1, finger, true)
	await _wait_frames(3)
	out["picked_up"] = _state() == FishingSession.State.FIGHTING and not _angler().rod_on_stand
	_touch(1, finger, false)
	await _wait_frames(1)
	if _state() == FishingSession.State.FIGHTING:
		await _reel_like_player(6, 40.0, at)
	out["caught"] = _state() == FishingSession.State.CAUGHT
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE or card.visible, 4.0)
	if card.visible and fish_id != "mirror_carp":
		await _close_card(card)
	if fish_id != "mirror_carp":
		await _wait_state(FishingSession.State.IDLE, 5.0)
	return out


## Spinde bir atış: bir levreği (fish_id) p'ye (balıkçıdan uzağa bakan) koyar, ötesine atar, basılı tutup yemi
## getirir (yem balığın önünden gelir); balık peşine düşünce dur-kalk yapar (evreler kuraldaki en kısa
## evreden uzun). Saldırı anında basılıysa balık kendiliğinden takılır ("auto"), değilse VUR'a dokunur
## ("tap"); sonra bir oyuncu gibi çekişir. Her an bir kez görüntülenir. heading: balığın baktığı yön
## (atışın yönü); at: dokunulan yer (verilmezse sol kenar, çekişmede eylem düğmesi).
func _spin_cast(p: Vector2, cast_to: Vector2, fish_id: String = "perch", heading: Vector2 = Vector2(0, -1),
		at: Vector2 = Vector2.INF) -> Dictionary:
	var out := { "moved": 0.0, "hidden": false, "followed": false, "reel_hint": false, "follow_hint": false,
			"strike": "", "caught": false, "draws": 0 }
	var finger := at if at.is_finite() else Vector2(260, 520)
	var card: FishCard = main.get("card")
	_shadow_at(p, heading, fish_id, 300000)
	await _tap_world(cast_to)
	if not await _wait_state(FishingSession.State.WAITING, 3.0):
		return out
	await _wait_frames(2)
	out["hidden"] = not _hud().technique_button.visible
	out["reel_hint"] = str(main.get("_hint_shown")) == "UI_HINT_SPIN_REEL"
	var start := _session().bobber
	_touch(1, finger, true)
	var hold := true
	await _wait_frames(12)
	await _shot_once("06_yem_geliyor")
	# Yem çekilirken arkasında iz halkaları (her biri bir çizim): iskelede de sınırın altında kalmalı.
	out["draws"] = int((await _measure_draws(8))["draws"])
	await _wait_until(func() -> bool: return _state() != FishingSession.State.WAITING, 6.0)
	out["moved"] = _session().bobber.distance_to(start)
	out["followed"] = _state() == FishingSession.State.FOLLOWING
	await _wait_frames(2)
	out["follow_hint"] = str(main.get("_hint_shown")) == "UI_HINT_SPIN_FOLLOW"
	# Dur-kalk: 14 karede (30 fps'te ~0,47 sn) bir bırak ya da bas.
	var frames := 0
	while _state() == FishingSession.State.FOLLOWING:
		await get_tree().process_frame
		frames += 1
		if frames == 20:
			await _shot_once("07_pesinde")
		if frames % 14 == 0:
			hold = not hold
			_touch(1, finger, hold)
	await _wait_frames(1)
	if _state() == FishingSession.State.BITING:
		await _shot_once("08_vur")
		out["strike"] = "tap"
		_touch(1, finger, true)
		hold = true
		await _wait_frames(2)
	elif _state() == FishingSession.State.FIGHTING:
		out["strike"] = "auto"
	if hold:
		_touch(1, finger, false)
		await _wait_frames(1)
	if _state() == FishingSession.State.FIGHTING:
		await _shot_once("09_cekisme")
		await _reel_like_player(6, 25.0, at)
	elif _state() == FishingSession.State.WAITING:
		# Saldırı olmadı (balık vazgeçti): yem sonuna kadar getirilir.
		_touch(1, finger, true)
		await _wait_until(func() -> bool: return _state() != FishingSession.State.WAITING, 10.0)
		_touch(1, finger, false)
	out["caught"] = _state() == FishingSession.State.CAUGHT
	# Kart (yeni tür, rekor) açıldıysa kapanır; olta boşa döner.
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE or card.visible, 4.0)
	if card.visible:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 5.0)
	return out


## Ortadaki bildirim bu yazıyla görünene kadar bekler.
func _wait_toast(text: String, timeout: float) -> bool:
	var toast: Label = _hud().get("_toast")
	return await _wait_until(func() -> bool: return toast.is_visible_in_tree() and toast.text == text, timeout)


## Bu adla ilk kez görüntü alınıyorsa alır (tekrarlanan atışlarda bir kez).
func _shot_once(shot_name: String) -> void:
	if _taken.has(shot_name):
		return
	_taken[shot_name] = true
	await _shot(shot_name)


## Gezi: ayarlardan bütün bölgeler açılır ve ölçüm açılır (gerçek dokunuşlarla); her bölgenin atış
## noktası, sonra sandalla derin orta. Her yerde çizim ve üçgen sayısı (ÇİZİM satırları) ve ekran
## görüntüsü.
func _play_tour() -> void:
	_use_save(3)
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	Records.add(save.records, "rudd", 999, 3, 0)
	GameState.changed.emit()
	await _wait(1.0)
	var hud := _hud()
	var settings: SettingsPanel = main.get("settings_panel")
	# Ölçüm kapalı başlar (yüklenen kayıtta açık kalmış olabilir: 5 dokunuş onu kapatırdı).
	save.settings["perf"] = false
	GameState.changed.emit()
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.4)
	_check("ayarlar paneli küçülmeden sığar (%.2f)" % settings.fit_scale(), settings.fit_scale() > 0.999)
	print("AYARLAR ölçek %.3f" % settings.fit_scale())
	await _shot("00a_ayarlar")
	# Sürüm yazısına arka arkaya 5 dokunuş: ölçüm açılır; geliştirme satırları görünür.
	var version: Label = null
	for node in settings.find_children("*", "Label", true, false):
		if (node as Label).text.begins_with(tr("UI_GAME_TITLE")):
			version = node as Label
	if version != null:
		for i in SettingsPanel.PERF_TAPS:
			await _tap_control(version)
			await _wait(0.15)
	await _wait(0.3)
	# Geliştirme düğmesi: rütbe en yüksek bölgeninki, sandal (çitler açılır, erişim yenilenir).
	var unlock := _button_with_text(settings, UiKit.upper(tr("UI_DEBUG_UNLOCK_GO")))
	# Dokunuştan sonra panel satırlarını yeniden kurar (düğme silinir): bulunduğu önceden yazılır.
	var found := unlock != null
	if found:
		await _tap_control(unlock)
		await _wait_frames(3)
	var all_open := true
	for z in db.zones_of(spot):
		all_open = all_open and Zones.unlocked(db, save, z)
	_check("ölçüm açıkken \"Hepsini aç\" → rütbe %d ve sandal, bütün bölgeler açık" % Rank.rank(db, save),
			found and all_open and Economy.owns(db, save, Zones.BOAT) and int(main.get("_access_rank")) == Rank.rank(db, save))
	_check("ölçüm açıkken ayarlar (geliştirme satırlarıyla) ekrana ve güvenli alana sığar (%.2f, %s)" % [
			settings.fit_scale(), settings.panel_rect()], _panel_inside(settings))
	await _shot("00_ayarlar")
	settings.close_panel()
	await _wait(1.0)
	var fps: Label = hud.get("_fps")
	_check("sürüm yazısına 5 dokunuş → ölçüm açık (sol üstte FPS, çizim, üçgen)", bool(GameState.setting("perf", false))
			and fps.visible and fps.text.count("·") == 2)
	var fade: Fade = main.get("fade")
	var worst := 0
	var where := ""
	var index := 1
	for z in db.zones_of(spot):
		var id := str(z["id"])
		main.call("_travel", id)
		await _wait_until(func() -> bool: return fade.busy(), 1.0)
		var arrived := await _wait_until(func() -> bool: return not fade.busy() and str(main.get("zone_id")) == id, 5.0)
		if not arrived:
			_check("%s bölgesine geçilir" % id, false)
			continue
		await _wait(1.5)
		var info := await _measure_draws()
		print("ÇİZİM %-13s %3d çizim, %6d üçgen%s" % [id, info["draws"], info["primitives"],
				" (sandalda)" if bool(main.get("in_boat")) else ""])
		if int(info["draws"]) > worst:
			worst = int(info["draws"])
			where = id
		await _shot("%02d_%s" % [index, id])
		index += 1
	_check("her yerde en çok %d çizim (en çok %d: %s)" % [TOUR_DRAWS, worst, where], worst <= TOUR_DRAWS and worst > 0)
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Canlı dünya (Dalga 4): rütbe 3'ün oyuncusu, saat akar. Saat çipi, saatin akışı ve durması, geliştirme
## düğmeleriyle vakit ve hava, Ay Turnası'nın gece oranı, iskelede çizim sayısı.
func _play_world() -> void:
	if _world_part == "looks":
		_use_save(3)
		await _wait(1.0)
		await _world_looks()
		_finish_checks()
		return
	_use_save(3)
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	var clock: WorldClock = main.get("world_clock")
	clock.frozen = false
	save.xp = db.rank_xp[2]
	Records.add(save.records, "rudd", 999, 3, 0)
	_session().set_access(Zones.open_ids(db, save, spot))
	main.call("_update_gates")
	GameState.changed.emit()
	await _wait(1.0)
	var hud := _hud()
	var chip := hud.world_chip()
	_check("saat çipi sabahı gösterir (%s, %s)" % [hud.world_text(), ",".join(hud.world_icons())],
			chip.is_visible_in_tree() and hud.world_text().begins_with("06:")
			and hud.world_icons() == PackedStringArray(["phase_morning"]))
	_check("sabah müziği ve göl sesi çalar (%s, %s)" % [Sounds.music_name(), Sounds.ambience_name()],
			Sounds.music_name() == "morning" and Sounds.ambience_name() == "lake")
	var right := hud.settings_button.get_global_rect().merge(hud.book_button.get_global_rect())
	if hud.map_button.visible:
		right = right.merge(hud.map_button.get_global_rect())
	var pills := (hud.get("_status") as Control).get_global_rect()
	# Dokunma kutusu (ekranın üst kenarından hapın altına, en az 122) haplara ve düğmelere binmez.
	var box := hud.world_button.hit_rect()
	_check("saat çipi haplara ve sağ üstteki düğmelere binmez (çipin dokunma kutusu %s, haplar %s, düğmeler %s)" % [
			box, pills, right], not box.intersects(pills) and not box.intersects(right) and box.encloses(chip.get_global_rect()))
	await _shot("01_sabah")
	var day_odds := BookPanel.odds(db, save, spot, "lily_cove")
	var start := save.clock_s
	await _wait(3.0)
	var moved := save.clock_s - start
	_check("saat oyun akarken ilerler (3 sn → %d oyun dakikası; çipte %s)" % [moved, hud.world_text()],
			moved >= 2 and moved <= 4 and hud.world_text() == DayClock.clock_text(rules, save.clock_s))
	# Ayarlar açıkken saat durur; geliştirme düğmeleri (ölçüm açıkken) vakti ve havayı değiştirir.
	var settings: SettingsPanel = main.get("settings_panel")
	var toast_box: Control = hud.get("_toast_box")
	save.settings["perf"] = true
	GameState.changed.emit()
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	var held := save.clock_s
	await _wait(2.0)
	_check("ayarlar açıkken saat durur (%d → %d)" % [held, save.clock_s], save.clock_s == held)
	await _tap_control(settings.find_child("DebugTime", true, false))
	await _wait_frames(3)
	_check("VAKİT + → öğle, çipte %s; panel açıkken bildirim yok; öğle müziği (%s)" % [hud.world_text(), Sounds.music_name()],
			DayClock.phase(rules, save.clock_s) == "noon" and hud.world_text() == "12:00"
			and hud.world_icons()[0] == "phase_noon" and not toast_box.visible and Sounds.music_name() == "noon")
	await _shot("02_gelistirici")
	settings.close_panel()
	var noon := await _wait_toast(UiKit.upper(tr("UI_PHASE_NOW_noon")), 4.0)
	_check("panel kapanınca \"%s\" bildirimi" % tr("UI_PHASE_NOW_noon"), noon)
	await _shot("03_ogle")
	await _wait_until(func() -> bool: return not toast_box.visible, 4.0)
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	for i in 2:
		await _tap_control(settings.find_child("DebugTime", true, false))
		await _wait_frames(3)
	settings.close_panel()
	# Panel kapanınca çıkan bildirimler izlenir: akşamınki gecenin yerine geçti (yalnızca sonuncusu), ilk
	# gece Nine fener verir (bildirim ve Dede'nin sözü).
	var toast: Label = hud.get("_toast")
	var seen := {}
	var lines := {}
	var watch := func() -> bool:
		if toast.is_visible_in_tree():
			seen[toast.text] = true
		lines[str(main.get("_line"))] = true
		return false
	await _wait_until(watch, 6.0)
	var night := seen.has(UiKit.upper(tr("UI_PHASE_NOW_night")))
	var only_last := night and not seen.has(UiKit.upper(tr("UI_PHASE_NOW_evening")))
	_check("VAKİT + iki kez → gece (çipte %s); yalnızca \"%s\" bildirimi" % [hud.world_text(), tr("UI_PHASE_NOW_night")],
			night and only_last and DayClock.phase(rules, save.clock_s) == "night"
			and hud.world_icons()[0] == "phase_night" and hud.world_text().begins_with("00:"))
	_check("ilk gece Nine fener verir (bildirim, Dede'nin sözü, kayıtta)", seen.has(UiKit.upper(tr("UI_LANTERN_GIFT")))
			and lines.has("UI_DEDE_LANTERN") and bool(save.flags.get(main.get("LANTERN_FLAG"), false)))
	_check("gece müziği ve gece sesi (cırcır böceği) çalar (%s, %s)" % [Sounds.music_name(), Sounds.ambience_name()],
			Sounds.music_name() == "night" and Sounds.ambience_name() == "night")
	# Gece nilüferli koy: Ay Turnası gelir (gündüz gelmez); defterde oranı ve "yalnızca gece".
	var fade: Fade = main.get("fade")
	main.call("_travel", "lily_cove")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy() and str(main.get("zone_id")) == "lily_cove", 5.0)
	await _wait(1.0)
	var night_odds := BookPanel.odds(db, save, spot, "lily_cove")
	_check("Ay Turnası nilüferli koyda gündüz gelmez, gece gelir (%s → %s)" % [
			UiKit.format_percent(int(day_odds.get("moon_pike", 0))), UiKit.format_percent(int(night_odds.get("moon_pike", 0)))],
			int(day_odds.get("moon_pike", 0)) == 0 and int(night_odds.get("moon_pike", 0)) > 0)
	var book: BookPanel = main.get("book_panel")
	await _tap_control(hud.book_button)
	await _wait_until(func() -> bool: return book.visible, 2.0)
	book.open_book("moon_pike")
	await _wait(0.5)
	var text := _texts_in(book)
	_check("gece defterde Ay Turnası: oranı, \"yalnızca gece\" ve şimdiki koşul",
			text.contains(tr("UI_BOOK_CHANCE") % UiKit.format_percent(int(night_odds.get("moon_pike", 0))))
			and text.contains(tr("UI_BOOK_HINT_ONLY_night"))
			and text.contains(tr("UI_BOOK_NOW") % [tr("PHASE_night"), tr("WEATHER_clear")]))
	_check("defter ekrana ve güvenli alana sığar (%.2f, %s)" % [book.fit_scale(), book.panel_rect()],
			book.fit_scale() > 0.75 and _panel_inside(book))
	await _shot("04_defter_ay_turnasi")
	book.close_panel()
	await _wait(0.3)
	# HAVA: bugünün havası sıradakine; çipte havanın ikonu.
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	var before := Weather.at(rules, save)
	await _tap_control(settings.find_child("DebugWeather", true, false))
	await _wait_frames(3)
	var weather := Weather.at(rules, save)
	settings.close_panel()
	await _wait(0.5)
	var want := "weather_storm" if Weather.stormy(weather, "night") else "weather_" + weather
	var icons := hud.world_icons()
	_check("HAVA → bugünün havası %s → %s, çipte %s" % [before, weather, ",".join(icons)], weather != before
			and (icons.size() == 1 if weather == "clear" else icons.size() == 2 and icons[1] == want))
	# İskele (en çok çizim): gece, havanın ikonu, ölçüm açık.
	main.call("_travel", "dock_cove")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy() and str(main.get("zone_id")) == "dock_cove", 5.0)
	await _wait(1.5)
	var info := await _measure_draws()
	print("ÇİZİM %-13s %3d çizim, %6d üçgen (gece, %s)" % ["dock_cove", info["draws"], info["primitives"], weather])
	_check("iskelede saat çipi ve havanın ikonuyla en çok %d çizim (%d)" % [TOUR_DRAWS, info["draws"]],
			int(info["draws"]) <= TOUR_DRAWS and int(info["draws"]) > 0)
	await _shot("05_iskele_gece")
	await _world_tea()
	save.settings["perf"] = false
	GameState.changed.emit()
	await _wait(0.3)
	_check_buttons()
	await _world_looks()
	await _world_storm()
	_finish_checks()


## Fırtına (yağmurlu gece; saat donuk, oyun zamanı hızlı: Engine.time_scale): şimşekler en az
## STORM_GAP.x arayla (yanıp sönme yok), her şimşeği uzak gök gürültüsü izler, ortam sesi yağmur.
func _world_storm() -> void:
	var rules := GameState.db.rules
	var save := GameState.save
	var clock: WorldClock = main.get("world_clock")
	var scene: LakeScene = main.get("scene")
	clock.frozen = true
	var day := 9
	save.clock_s = day * DayClock.day_s(rules) + 3 * rules.phase_s + (rules.phase_s >> 1)
	save.flags[Weather.DEBUG_DAY] = day
	save.flags[Weather.DEBUG_KIND] = "rain"
	clock.refresh(save)
	scene.set_look(DayLook.at(rules, save), true)
	var flashes: Array[float] = main.get("storm_log")
	flashes.clear()
	main.set("thunder_count", 0)
	Engine.time_scale = 8.0
	var waited := 0
	while flashes.size() < 3 and waited < 1500:
		await get_tree().process_frame
		waited += 1
	# Son şimşeğin gök gürültüsü (en çok THUNDER_DELAY.y sonra).
	await _wait_frames(30)
	Engine.time_scale = 1.0
	var gaps := PackedStringArray()
	var shortest := 999.0
	for i in range(1, flashes.size()):
		gaps.append("%.1f" % (flashes[i] - flashes[i - 1]))
		shortest = minf(shortest, flashes[i] - flashes[i - 1])
	var gap_min := float((main.get("STORM_GAP") as Vector2).x)
	var thunders := int(main.get("thunder_count"))
	_check("fırtınada şimşekler en az %.0f sn arayla (%s sn), her birini gök gürültüsü izler (%d/%d), ortam sesi %s" % [
			gap_min, ", ".join(gaps), thunders, flashes.size(), Sounds.ambience_name()],
			flashes.size() >= 3 and shortest >= gap_min - 0.01 and thunders == flashes.size()
			and Sounds.ambience_name() == "rain")
	await _shot("40_firtina")


## "Bugün" paneli (gece, iskelede): çipe dokun → panel (vakit, saat, yarının havası; küçülmeden sığar,
## açıkken saat durur), ÇAY İÇ → kararma, sonraki vakit (gece → yeni günün sabahı), bildirim, Dede'nin
## sözü, Dede yakındaysa kamera ona yaklaşır; balık tutmadan ikinci çay pasif ("Önce bir balık tut").
func _world_tea() -> void:
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var hud := _hud()
	var fade: Fade = main.get("fade")
	var day_panel: DayPanel = main.get("day_panel")
	var toast: Label = hud.get("_toast")
	var tomorrow := Weather.forecast(rules, save, 2)[1]
	var today := DayClock.day(rules, save.clock_s)
	await _tap_control(hud.world_button)
	await _wait_until(func() -> bool: return day_panel.visible, 2.0)
	await _wait(0.5)
	var text := _texts_in(day_panel)
	_check("çipe dokun → Bugün paneli: gece, saat, yarının havası (%s)" % tr("WEATHER_" + tomorrow),
			day_panel.visible and text.contains(UiKit.upper(tr("PHASE_night")))
			and text.contains(DayClock.clock_text(rules, save.clock_s)) and text.contains(tr("WEATHER_" + tomorrow)))
	_check("Bugün paneli telefonda küçülmeden sığar (%.2f, %s)" % [day_panel.fit_scale(), day_panel.panel_rect()],
			day_panel.fit_scale() >= 0.999 and _panel_inside(day_panel))
	var held := save.clock_s
	await _wait(1.0)
	_check("Bugün paneli açıkken saat durur (%d → %d)" % [held, save.clock_s], save.clock_s == held)
	await _shot("06_bugun")
	var tea := day_panel.tea_button()
	_check("çay içilebilir (son çaydan beri balık var)", tea != null and not tea.disabled)
	if tea == null:
		day_panel.close_panel()
		return
	var angler: Angler = main.get("angler")
	var elder: Elder = main.get("elder")
	# main'in kuralı: kıyıda ve Dede'ye yatayda TEA_NEAR'dan yakın.
	var to_elder := Vector2(elder.global_position.x - angler.global_position.x, elder.global_position.z - angler.global_position.z)
	var near := not bool(main.get("in_boat")) and to_elder.length() <= float(main.get("TEA_NEAR"))
	var catches := save.catches
	var seen := {}
	var lines := {}
	var closest := [99.0]
	var watch := func() -> bool:
		if toast.is_visible_in_tree():
			seen[toast.text] = true
		lines[str(main.get("_line"))] = true
		return false
	await _tap_control(tea)
	await _wait_until(func() -> bool:
		watch.call()
		return fade.busy(), 1.0)
	await _wait_until(func() -> bool:
		watch.call()
		return not fade.busy(), 4.0)
	var landed := save.clock_s
	var shot_left := float(main.get("_tea_shot"))
	var camera: FollowCamera = main.get("camera")
	closest[0] = Vector2(camera.target.x - elder.global_position.x, camera.target.z - elder.global_position.z).length()
	await _shot("07_cay")
	await _wait_until(watch, 2.5)
	_check("ÇAY → gece biter, %d. günün sabahı; \"%s\" bildirimi; son çay kayıtta" % [today + 2, tr("UI_PHASE_NOW_morning")],
			DayClock.phase(rules, landed) == "morning" and DayClock.day(rules, landed) == today + 1
			and landed - (today + 1) * DayClock.day_s(rules) <= 1 and save.tea_at == catches
			and seen.has(UiKit.upper(tr("UI_PHASE_NOW_morning"))))
	# Çaydan önceki söz (havanın) sayılmaz: çayın sözü ancak çaydan sonra söylenir.
	_check("çaydan sonra Dede konuşur (UI_DEDE_TEA)", lines.has("UI_DEDE_TEA"))
	if near:
		_check("Dede yakında: kamera ona yaklaşır (%.1f sn, Dede'ye %.1f m)" % [shot_left, closest[0]],
				shot_left > 0.5 and closest[0] < 2.5)
	else:
		_check("Dede uzakta (%.1f m): yakın çekim yok" % to_elder.length(), shot_left <= 0.0)
	await _tap_control(hud.world_button)
	await _wait_until(func() -> bool: return day_panel.visible, 2.0)
	await _wait(0.4)
	tea = day_panel.tea_button()
	var note := day_panel.find_child("TeaNote", true, false) as Label
	_check("balık tutmadan ikinci çay yok: düğme pasif, \"%s\"" % tr("UI_TEA_WAIT"),
			tea != null and tea.disabled and note != null and note.text == tr("UI_TEA_WAIT"))
	await _shot("08_cay_bekler")
	day_panel.close_panel()
	await _wait(0.4)
	# Dükkân açıkken Nine'nin valsi, kapanınca vaktin müziği.
	var shop: ShopPanel = main.get("shop_panel")
	main.call("_on_shop")
	await _wait_until(func() -> bool: return shop.visible, 2.0)
	var in_shop := Sounds.music_name()
	shop.close_panel()
	await _wait(0.3)
	_check("dükkânda Nine'nin valsi (%s), kapanınca sabah müziği (%s)" % [in_shop, Sounds.music_name()],
			in_shop == "shop" and Sounds.music_name() == "morning")


## İskelede her vakit × açık, yağmur ve sis (sisli günün öğle ve akşamı bulutlu): ekran görüntüsü, çizim
## sayısı ve ÖLÇÜ satırları (doygunluk, en koyu %5'in parlaklığı, gölgenin suya karşıtlığı). Saat donuk,
## görünüş hemen (geçişsiz). Gölge karşıtlığı her görünüşte (gece de) en az LOOK_CONTRAST.
func _world_looks() -> void:
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var clock: WorldClock = main.get("world_clock")
	var scene: LakeScene = main.get("scene")
	var fade: Fade = main.get("fade")
	clock.frozen = true
	if str(main.get("zone_id")) != "dock_cove":
		main.call("_travel", "dock_cove")
		await _wait_until(func() -> bool: return fade.busy(), 1.0)
		await _wait_until(func() -> bool: return not fade.busy(), 5.0)
	save.settings["perf"] = true
	# Nine'nin feneri (ilk gece hediyesi) var: gece balıkçının çevresinde ışık havuzu.
	save.flags[main.get("LANTERN_FLAG")] = true
	GameState.changed.emit()
	var day := 3
	var wrong_amb: PackedStringArray = []
	var worst_contrast := 1.0
	var worst_at := ""
	var worst_draws := 0
	var index := 10
	for weather: String in ["clear", "rain", "fog"]:
		for i in DayClock.PHASES.size():
			var phase := DayClock.PHASES[i]
			save.clock_s = day * DayClock.day_s(rules) + i * rules.phase_s + (rules.phase_s >> 1)
			save.flags[Weather.DEBUG_DAY] = day
			save.flags[Weather.DEBUG_KIND] = weather
			clock.refresh(save)
			main.call("_sync_world_chip")
			scene.set_look(DayLook.at(rules, save), true)
			var at := Vector2(1.0, -3.2)
			_shadow_at(at, Vector2(0, 1), "carp", 900000)
			await _wait(0.8)
			scene.set_look(DayLook.at(rules, save), true)
			var draws := await _measure_draws()
			await RenderingServer.frame_post_draw
			var image := get_viewport().get_texture().get_image()
			var stats := _image_stats(image)
			var contrast := _shadow_contrast(image, at, at + Vector2(1.6, 0.0))
			var shown := Weather.at(rules, save)
			var label := "%s/%s" % [phase, shown]
			var want_amb := "rain" if shown == "rain" else ("night" if phase == "night" else "lake")
			if Sounds.ambience_name() != want_amb:
				wrong_amb.append("%s: %s" % [label, Sounds.ambience_name()])
			print("ÖLÇÜ %-14s doygunluk %.3f, en koyu %%5 %.3f, ortalama %.3f, gölge karşıtlığı %.2f, %d çizim" % [label,
					stats["saturation"], stats["dark5"], stats["mean"], contrast, draws["draws"]])
			if contrast < worst_contrast:
				worst_contrast = contrast
				worst_at = label
			worst_draws = maxi(worst_draws, int(draws["draws"]))
			await _shot("%d_%s_%s" % [index, phase, shown])
			index += 1
		day += 1
	_check("her vakit ve havada gölge suda seçilir (en düşük karşıtlık %.2f: %s; en az %.2f)" % [worst_contrast, worst_at,
			LOOK_CONTRAST], worst_contrast >= LOOK_CONTRAST)
	_check("her vakit ve havada iskelede en çok %d çizim (%d)" % [TOUR_DRAWS, worst_draws], worst_draws <= TOUR_DRAWS)
	_check("ortam sesi görünüşle: yağmurda yağmur, gece cırcır böceği, gündüz göl%s" % (
			"" if wrong_amb.is_empty() else ": " + ", ".join(wrong_amb)), wrong_amb.is_empty())
	save.settings["perf"] = false
	GameState.changed.emit()


## Görüntünün ölçüleri (küçültülmüş kopyasından): ortalama doygunluk, en koyu %5'in ve bütününün ortalama
## parlaklığı (0..1).
static func _image_stats(image: Image) -> Dictionary:
	var small := image.duplicate() as Image
	small.resize(maxi(1, image.get_width() >> 2), maxi(1, image.get_height() >> 2), Image.INTERPOLATE_BILINEAR)
	var lum := PackedFloat32Array()
	var saturation := 0.0
	for y in small.get_height():
		for x in small.get_width():
			var c := small.get_pixel(x, y)
			lum.append(0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b)
			saturation += c.s
	lum.sort()
	var count := lum.size()
	var dark := 0.0
	var dark_n := maxi(1, int(count / 20.0))
	for i in dark_n:
		dark += lum[i]
	var mean := 0.0
	for v in lum:
		mean += v
	return { "saturation": saturation / count, "dark5": dark / dark_n, "mean": mean / count }


## Gölgenin ortasıyla yanındaki suyun parlaklık karşıtlığı: 1 − gölge / su (0: seçilmez).
## Noktalar görüntünün piksellerine çevrilir (görüntü pencerenin boyunda, _screen tuvalin biriminde).
func _shadow_contrast(image: Image, shadow: Vector2, water: Vector2) -> float:
	var scale := Vector2(image.get_size()) / get_viewport().get_visible_rect().size
	var a := _patch_lum(image, _screen(Vector3(shadow.x, 0.0, shadow.y)) * scale)
	var b := _patch_lum(image, _screen(Vector3(water.x, 0.0, water.y)) * scale)
	return 1.0 - a / maxf(b, 0.001)


static func _patch_lum(image: Image, at: Vector2) -> float:
	var sum := 0.0
	var n := 0
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var x := clampi(int(at.x) + dx, 0, image.get_width() - 1)
			var y := clampi(int(at.y) + dy, 0, image.get_height() - 1)
			var c := image.get_pixel(x, y)
			sum += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			n += 1
	return sum / n


## Görevler (testçi: "oyuna görevler eklenebilir"; KONTROL satırları; telefon oranında, --safe-inset=130, TR ve EN):
## sağ üstte Görevler düğmesi (rütbe 1'de de; büyük ve güvenli alanda); panel küçülmeden sığar: ilk adımlar (5 kart,
## "1/5"), Dede'nin istekleri kilitli ("Rütbe 2'de"). Rütbe 2'yi getiren balıkla "Görev tamam: Rütbe 2'ye çık",
## Görevler'de rozet; iskelede rozetle en çok TOUR_DRAWS çizim; panel açılınca ilk adımların yalnızca bitmemişleri
## ("2/5"), istek kartları, rozet söner; değiştir düğmesi panelden de çalışır.
func _play_tasks() -> void:
	_use_save(1)
	_roomy_bucket()
	var db := GameState.db
	var save := GameState.save
	var hud := _hud()
	var panel: TasksPanel = main.get("tasks_panel")
	var toast: Label = hud.get("_toast")
	# Kartsız yakalamalar: bütün türler bilinir, rekor kırılmaz.
	for f in db.fish:
		Records.add(save.records, str(f["id"]), 999, 3, 0)
	save.xp = db.rank_xp[db.requests.unlock_rank - 1] - 1
	GameState.changed.emit()
	await _wait(1.0)
	# 1) Rütbe 1: Görevler düğmesi; panelde ilk adımlar ve kilitli istekler.
	var button := hud.tasks_button
	_check("rütbe 1'de sağ üstte Görevler düğmesi, rozet yok", button.is_visible_in_tree() and not hud.tasks_badge)
	_check_buttons()
	await _tap_control(button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(0.5)
	var steps := panel.find_children("Step_*", "", true, false)
	var count := panel.find_child("StepsCount", true, false) as Label
	var locked := panel.find_child("RequestsLocked", true, false) as Control
	_check("Görevler paneli küçülmeden sığar (%.2f): ilk adımlar (%d, %s), istekler kilitli" % [panel.fit_scale(),
			steps.size(), count.text if count != null else "-"], panel.visible and panel.fit_scale() >= 0.999
			and _panel_inside(panel) and steps.size() == FirstSteps.STEPS.size() and count != null
			and count.text == "1/%d" % FirstSteps.STEPS.size() and locked != null and locked.is_visible_in_tree())
	_check_panel_buttons(panel, "Görevler panelinin düğmeleri")
	await _shot("01_gorevler_rutbe1")
	panel.close_panel()
	await _wait(0.4)
	# 2) Rütbe 2'yi getiren balık: "Görev tamam", rozet; iskelede çizim sınırı.
	var caught := await _catch_at_dock("rudd", 300_000)
	var done_text := UiKit.upper(tr("UI_STEP_DONE") % tr("UI_STEP_RANK"))
	var said := await _wait_until(func() -> bool: return toast.is_visible_in_tree() and toast.text == done_text, 25.0)
	_check("rütbe 2'yi getiren balıkla \"%s\", Görevler'de rozet" % done_text, caught and said and hud.tasks_badge
			and save.requests.size() == db.requests.slots)
	await _shot("02_gorev_tamam")
	var hint: Control = hud.get("_hint")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree() and not hint.visible, 25.0)
	await _wait(0.5)
	var draws := int((await _measure_draws())["draws"])
	print("ÇİZİM Görevler rozeti: %d" % draws)
	_check("Görevler'in rozetiyle iskelede en çok %d çizim (%d)" % [TOUR_DRAWS, draws], hud.tasks_badge
			and draws > 0 and draws <= TOUR_DRAWS)
	# 3) Panel: rütbe adımı yıldızlı, istek kartları; açılınca rozet söner.
	await _tap_control(button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(0.5)
	var count_now := panel.find_child("StepsCount", true, false) as Label
	var open_steps := panel.find_children("Step_*", "", true, false).size()
	var cards := 0
	for slot in db.requests.slots:
		var card := panel.find_child("Request%d" % slot, true, false) as Control
		if card != null and card.is_visible_in_tree():
			cards += 1
	_check("panelde ilk adımların yalnızca bitmemişleri (%d, %s), %d istek kartı, küçülmeden sığar (%.2f), rozet söner" % [
			open_steps, count_now.text if count_now != null else "-", cards, panel.fit_scale()],
			panel.find_child("Step_rank", true, false) == null and count_now != null
			and count_now.text == "2/%d" % FirstSteps.STEPS.size() and open_steps == FirstSteps.STEPS.size() - 2
			and cards == db.requests.slots and panel.fit_scale() >= 0.999 and _panel_inside(panel)
			and not hud.tasks_badge)
	_check_panel_buttons(panel, "Görevler panelinin düğmeleri (isteklerle)")
	await _shot("03_gorevler_istekler")
	# 4) Değiştir panelden de: yeni istek, not "Yarın yine".
	var first := Requests.find_slot(save, 0)
	var before := Requests.key_of(first) if not first.is_empty() else ""
	await _tap_control(panel.find_child("Reroll0", true, false) as Control)
	await _wait_frames(3)
	var after := Requests.find_slot(save, 0)
	var note := panel.find_child("RerollNote", true, false) as Label
	_check("Görevler panelinde değiştir → yeni istek, \"%s\"" % tr("UI_REQ_REROLL_USED"), not after.is_empty()
			and Requests.key_of(after) != before and note != null and note.text == tr("UI_REQ_REROLL_USED"))
	panel.close_panel()
	await _wait(0.4)
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Dede'nin istekleri (Dalga 4, 4. adım; KONTROL satırları; telefon oranında, --safe-inset=130, TR ve EN):
## rütbe 1'de yok (rozet yok, Bugün panelinde istek bölümü gizli); rütbe 2'yi getiren balıkla yuvalar dolar, çipte
## rozet (çipin köşesinde), Dede saate dokunmayı söyler, çip nabız gibi atar; iskelede çizim sınırı rozetle. Bugün
## paneli küçülmeden sığar: istek kartları (yazı en çok iki satır, ilerleme, değiştir düğmesi), açılınca rozet
## söner. Bir yakalayışla biten istek: bildirim, para, rütbe puanı ve sevgi gelir, yuva boşalır ("Yarın yeni
## istek"), Dede "aferin" der; kovadan bırakmayla biten bırakma isteği de. Değiştir bir kez: yeni istek, not
## "Yarın yine", düğmeler pasif. Yeni günde (VAKİT +) boş yuva dolar: "Sabah oldu"dan sonra "Yeni gün!", rozet.
## İSTEK BİTİR deneme düğmesi. Rütbe 3'te yağmurlu günde yağmur isteği adayı. Rehberin "Göl yaşıyor" sayfası.
func _play_requests() -> void:
	_use_save(3)
	_roomy_bucket()
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var hud := _hud()
	var day_panel: DayPanel = main.get("day_panel")
	var tasks: TasksPanel = main.get("tasks_panel")
	var toast: Label = hud.get("_toast")
	var badge: Control = hud.get("_tasks_badge")
	var spot := str(main.get("spot_id"))
	# Kartsız yakalamalar: bütün türler bilinir, rekor kırılmaz.
	for f in db.fish:
		Records.add(save.records, str(f["id"]), 999, 3, 0)
	save.xp = db.rank_xp[db.requests.unlock_rank - 1] - 1
	GameState.changed.emit()
	await _wait(1.0)
	# 1) Rütbe 1: istek yok.
	await _tap_control(hud.world_button)
	await _wait_until(func() -> bool: return day_panel.visible, 2.0)
	await _wait(0.4)
	# Rütbe 1'de Bugün panelinde isteklerin özet satırı yok (kartlar zaten Görevler panelinde).
	var box := day_panel.find_child("RequestSummary", true, false) as Control
	_check("rütbe 1'de istek yok: Görevler'de rozet yok, Bugün panelinde isteklerin özeti yok", day_panel.visible
			and save.requests.is_empty() and not hud.tasks_badge and (box == null or not box.is_visible_in_tree()))
	day_panel.close_panel()
	await _wait(0.4)
	# 2) Rütbe 2'yi getiren balık: yuvalar dolar, Görevler'de rozet (tek rozet: saat çipinde yok); Dede Görevler'i
	# söyler, Görevler nabız gibi atar.
	var caught := await _catch_at_dock("rudd", 300_000)
	await _wait_frames(2)
	_check("rütbe 2'yi getiren balıkla %d istek, Görevler'de rozet" % save.requests.size(), caught
			and Rank.rank(db, save) == db.requests.unlock_rank and save.requests.size() == db.requests.slots
			and hud.tasks_badge)
	var told := await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_REQ_FIRST", 20.0)
	var view := get_viewport().get_visible_rect()
	_check("Dede Görevler'i söyler, Görevler nabız gibi atar, rozet onun köşesinde ve ekranda (%s, %s)" % [
			main.get("_hint_shown"), badge.get_global_rect()], told and float(hud.get("_tasks_pulse")) > 0.0
			and badge.is_visible_in_tree() and badge.get_global_rect().intersects(hud.tasks_button.get_global_rect())
			and view.encloses(badge.get_global_rect()))
	await _shot("01_ilk_istekler")
	var hint: Control = hud.get("_hint")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree() and not hint.visible, 25.0)
	await _wait(0.5)
	var draws := int((await _measure_draws())["draws"])
	print("ÇİZİM istek rozeti: %d" % draws)
	_check("Görevler'in rozetiyle iskelede en çok %d çizim (%d)" % [TOUR_DRAWS, draws], badge.is_visible_in_tree()
			and draws > 0 and draws <= TOUR_DRAWS)
	# 3) Görevler paneli (beş yuva, 3 + 2): küçülmeden sığar; istek kartları (yazı en çok iki satır, ilerleme 0/N, değiştir düğmesi);
	# açılınca rozet söner.
	await _tap_control(hud.tasks_button)
	await _wait_until(func() -> bool: return tasks.visible, 2.0)
	await _wait(0.5)
	var notes := PackedStringArray()
	for slot in db.requests.slots:
		var r := Requests.find_slot(save, slot)
		var holder := tasks.find_child("Request%d" % slot, true, false) as Control
		var label := holder.find_child("Text", true, false) as Label if holder != null else null
		var progress := holder.find_child("Progress", true, false) as Label if holder != null else null
		var reroll := tasks.find_child("Reroll%d" % slot, true, false) as Button
		if r.is_empty() or label == null or progress == null or reroll == null:
			notes.append("yuva %d eksik" % slot)
			continue
		print("İSTEK %d: %s (%s), ödül %s" % [slot, label.text, progress.text, r["reward"]])
		if label.get_line_count() > 2:
			notes.append("yuva %d: %d satır" % [slot, label.get_line_count()])
		if label.text != DayPanel.text_of(db, r) or progress.text != "0/%d" % int(r["goal"]):
			notes.append("yuva %d: %s, %s" % [slot, label.text, progress.text])
		if reroll.disabled:
			notes.append("yuva %d: değiştir pasif" % slot)
	_check("Görevler panelinde %d istek: yazı en çok iki satır, ilerleme, değiştir%s" % [db.requests.slots,
			"" if notes.is_empty() else ": " + ", ".join(notes)], notes.is_empty())
	_check("Görevler paneli (5 istek) telefonda küçülmeden sığar (%.3f, %s)" % [tasks.fit_scale(), tasks.panel_rect()],
			tasks.fit_scale() >= 0.999 and _panel_inside(tasks))
	_check_panel_buttons(tasks, "Görevler panelinin düğmeleri (5 istek)")
	_check("Görevler paneli açılınca rozet söner", not hud.tasks_badge and not badge.visible)
	await _shot("02_gorevler_istekler")
	tasks.close_panel()
	await _wait(0.4)
	# 3b) Bugün paneli: istekler yalnızca özet ("Sürüyor: 5/5") ve GÖREVLER; düğme Görevler panelini açar.
	await _tap_control(hud.world_button)
	await _wait_until(func() -> bool: return day_panel.visible, 2.0)
	await _wait(0.4)
	var summary := day_panel.find_child("RequestSummary", true, false) as Label
	var go := day_panel.find_child("TasksButton", true, false) as Control
	var expected := DayPanel.summary_text(db, save)
	_check("Bugün panelinde isteklerin özeti \"%s\" ve GÖREVLER; küçülmeden sığar (%.3f)" % [expected, day_panel.fit_scale()],
			summary != null and summary.text == expected and go != null and day_panel.fit_scale() >= 0.999
			and _panel_inside(day_panel) and day_panel.find_child("Request0", true, false) == null)
	await _shot("02b_bugun_ozet")
	await _tap_control(go)
	await _wait_until(func() -> bool: return tasks.visible, 2.0)
	_check("Bugün panelindeki GÖREVLER → Görevler paneli", tasks.visible and not day_panel.visible)
	tasks.close_panel()
	await _wait(0.4)
	# 4) Bir yakalayışla biten istek: ilerleme bir eksikken istenen balık tutulur → bildirim, para, rütbe puanı ve
	# sevgi gelir, yuva boşalır, Dede "aferin" der.
	var target := _request_by_catch(db, save)
	_check("bir yakalayışla bitebilen istek var (%s)" % (Requests.key_of(target[0]) if not target.is_empty() else "-"),
			not target.is_empty())
	var done_slot := -1
	if not target.is_empty():
		var r: Dictionary = target[0]
		done_slot = int(r["slot"])
		r["progress"] = int(r["goal"]) - 1
		var reward: Dictionary = r["reward"]
		var coins := save.coins
		var xp := save.xp
		var love := save.love
		var done_text := UiKit.upper(tr("UI_REQ_DONE") % UiKit.format_int(int(reward["coins"])))
		var got := await _catch_at_dock(str(target[1]), int(target[2]))
		var said := await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_REQ_DONE", 8.0)
		var shown := await _wait_toast(done_text, 8.0)
		var icon: GameIcon = hud.get("_toast_icon")
		_check("istenen balık (%s) → \"%s\" (istek ikonu), +%d para, +%d puan, +%d sevgi, yuva boş, Dede \"aferin\"" % [
				target[1], done_text, int(reward["coins"]), int(reward["xp"]), int(reward["love"])], got and shown
				and icon.kind == "requests" and save.coins == coins + int(reward["coins"])
				and save.xp >= xp + int(reward["xp"]) and save.love == love + int(reward["love"])
				and Requests.find_slot(save, done_slot).is_empty() and said
				and int(save.stats.get("requests", 0)) == 1)
		await _shot("03_istek_tamam")
	# 4b) Bırakma isteği: ilerleme bir eksikken kovadan bir balık bırakılır; bildirim panel kapanınca.
	var release_req := {}
	for r in Requests.daily(db, save):
		if str(r["kind"]) == "release":
			release_req = r
	if release_req.is_empty():
		# Zar bırakma isteği getirmediyse bot biten isteğin dışındaki bir yuvayı bırakma isteğine çevirir (adım hep
		# sınansın; yuvası, sırası ve ödülü aynı).
		for r in Requests.daily(db, save):
			if release_req.is_empty() and int(r["slot"]) != done_slot:
				r["kind"] = "release"
				r["want"] = {}
				r["goal"] = 3
				r["progress"] = 0
				release_req = r
		print("requests: bırakma isteği botla kondu (yuva %d)" % int(release_req.get("slot", -1)))
	_check("bırakma isteği var, kovada balık var", not release_req.is_empty() and not save.bucket.is_empty())
	if not release_req.is_empty() and not save.bucket.is_empty():
		# Önceki bildirim sönsün (bırakmanınki panel kapanınca gelmeli).
		await _wait_until(func() -> bool: return not toast.is_visible_in_tree(), 8.0)
		release_req["progress"] = int(release_req["goal"]) - 1
		var bucket_panel: BucketPanel = main.get("bucket_panel")
		var coins := save.coins
		var paid := int((release_req["reward"] as Dictionary)["coins"])
		await _tap_control(hud.bucket_button)
		await _wait_until(func() -> bool: return bucket_panel.visible, 2.0)
		await _wait(0.4)
		var fish := str(save.bucket[0]["fish"])
		var release := bucket_panel.find_child("Release_" + fish, true, false) as Button
		# Panel yenilenince düğme silinir: bulunduğu dokunmadan önce.
		var found := release != null
		if found:
			await _tap_control(release)
		await _wait_frames(2)
		var held := not toast.is_visible_in_tree()
		await _tap_control(bucket_panel.close_button)
		var shown := await _wait_toast(UiKit.upper(tr("UI_REQ_DONE") % UiKit.format_int(paid)), 6.0)
		_check("bırakma isteği: kovadan bırakınca biter (+%d para), bildirim panel kapanınca" % paid,
				found and held and shown and save.coins == coins + paid
				and Requests.find_slot(save, int(release_req["slot"])).is_empty())
		if done_slot < 0:
			done_slot = int(release_req["slot"])
	# 5) Değiştir: günde bir; yuvada yeni istek (eskisi ve ekrandakiler gelmez), not "Yarın yine", düğmeler pasif;
	# biten isteğin yuvasında "Yarın yeni istek".
	await _wait_state(FishingSession.State.IDLE, 4.0)
	await _tap_control(hud.tasks_button)
	await _wait_until(func() -> bool: return tasks.visible, 2.0)
	await _wait(0.4)
	var empty_label := tasks.find_child("Request%d" % done_slot, true, false)
	empty_label = empty_label.find_child("Empty", true, false) if empty_label != null else null
	_check("biten isteğin yuvasında \"%s\"" % tr("UI_REQ_EMPTY"), empty_label is Label
			and (empty_label as Label).text == tr("UI_REQ_EMPTY"))
	var slot_r := -1
	for slot in db.requests.slots:
		if slot_r < 0 and Requests.can_reroll(db, save, slot):
			slot_r = slot
	var old := Requests.find_slot(save, slot_r).duplicate(true)
	var reroll_button := tasks.find_child("Reroll%d" % slot_r, true, false) as Button
	var can := reroll_button != null and not reroll_button.disabled
	if can:
		await _tap_control(reroll_button)
	await _wait_frames(3)
	var fresh := Requests.find_slot(save, slot_r)
	var note := tasks.find_child("RerollNote", true, false) as Label
	var all_off := true
	for slot in db.requests.slots:
		var b := tasks.find_child("Reroll%d" % slot, true, false) as Button
		all_off = all_off and (b == null or b.disabled)
	_check("değiştir: yuva %d'de yeni istek (%s → %s), \"%s\", değiştir düğmeleri pasif" % [slot_r,
			Requests.key_of(old) if not old.is_empty() else "-", Requests.key_of(fresh) if not fresh.is_empty() else "-",
			tr("UI_REQ_REROLL_USED")], can and not old.is_empty() and not fresh.is_empty()
			and int(fresh["serial"]) != int(old["serial"]) and Requests.key_of(fresh) != Requests.key_of(old)
			and note != null and note.text == tr("UI_REQ_REROLL_USED") and all_off and not hud.tasks_badge)
	await _shot("04_degistir")
	tasks.close_panel()
	await _wait(0.4)
	# 6) Yeni gün (VAKİT + sabaha kadar): boş yuva dolar; "Sabah oldu"dan sonra "Yeni gün!" bildirimi, rozet.
	var today := DayClock.day(rules, save.clock_s)
	var seen: Array[String] = []
	var watch := func() -> bool:
		if toast.is_visible_in_tree() and (seen.is_empty() or seen[seen.size() - 1] != toast.text):
			seen.append(toast.text)
		return false
	var skips := 0
	while DayClock.day(rules, save.clock_s) == today and skips < 8:
		main.call("_debug_time")
		skips += 1
		await _wait_frames(2)
		watch.call()
	var new_day := UiKit.upper(tr("UI_REQ_NEW_DAY"))
	var morning := UiKit.upper(tr("UI_PHASE_NOW_morning"))
	await _wait_until(func() -> bool:
		watch.call()
		return seen.has(new_day), 15.0)
	_check("yeni gün: %d. yuva doldu, \"%s\" \"%s\"dan sonra, rozet (%s)" % [done_slot, new_day, morning, ", ".join(seen)],
			done_slot >= 0 and not Requests.find_slot(save, done_slot).is_empty()
			and save.request_day == today + 1 and seen.has(morning) and seen.find(morning) < seen.find(new_day)
			and hud.tasks_badge)
	await _shot("05_yeni_gun")
	# 7) İSTEK BİTİR (geliştirme sürümü, ölçüm açıkken): ilk bitmemiş istek biter, gerçek akışla öder; bildirim
	# panel kapanınca.
	var settings: SettingsPanel = main.get("settings_panel")
	save.settings["perf"] = true
	GameState.changed.emit()
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.4)
	var first := {}
	for r in Requests.daily(db, save):
		if first.is_empty() and int(r["progress"]) < int(r["goal"]):
			first = r.duplicate(true)
	var finish := settings.find_child("DebugRequest", true, false) as Button
	var coins_before := save.coins
	var active := finish != null and not finish.disabled
	if active:
		await _tap_control(finish)
	await _wait_frames(3)
	var paid_coins := int((first.get("reward", {}) as Dictionary).get("coins", 0))
	settings.close_panel()
	var shown_debug := await _wait_toast(UiKit.upper(tr("UI_REQ_DONE") % UiKit.format_int(paid_coins)), 6.0)
	_check("İSTEK BİTİR: ilk bitmemiş istek (%s) biter ve öder (+%d para), bildirim panel kapanınca" % [
			Requests.key_of(first) if not first.is_empty() else "-", paid_coins], active and not first.is_empty()
			and Requests.find_slot(save, int(first["slot"])).is_empty() and save.coins == coins_before + paid_coins
			and shown_debug)
	save.settings["perf"] = false
	GameState.changed.emit()
	await _wait(0.3)
	# 8) Yağmur isteği yalnızca yağmur tahmininde: rütbe 3'te bugünün havası yağmur (HAVA) → aday.
	save.xp = maxi(save.xp, db.rank_xp[2])
	var tries := 0
	while Weather.at(rules, save) != "rain" and tries < 8:
		main.call("_debug_weather")
		tries += 1
	_check("rütbe 3'te yağmurlu günde yağmur isteği adayı", Weather.at(rules, save) == "rain"
			and Requests.candidates(db, save, spot).has("rain"))
	# 9) Rehberin "Göl yaşıyor" sayfası: karolar sığar, isteklerin kilidi açık (rütbe 2'den sonra).
	var guide: GuidePanel = main.get("guide_panel")
	main.call("_open_guide", "living")
	await _wait_until(func() -> bool: return guide.visible, 2.0)
	await _wait(0.5)
	_check_guide_tiles(guide, "living")
	_check("rehberin \"%s\" sayfası küçülmeden sığar, isteklerin kilidi açık" % tr("UI_GUIDE_LIVING"),
			guide.current_page() == "living" and guide.fit_scale() > 0.999 and not _guide_locked(guide, "requests"))
	await _shot("06_rehber")
	guide.close_panel()
	await _wait(0.3)
	_check_buttons()
	_finish_checks()


## Bir yakalayışla bitebilecek ilk istek ve onu bitirecek balık: [istek, tür, yüzdelik] (yoksa boş). İskelede
## şamandırayla: tür ve boy istekleri, iskele koyunun bölge isteği, şimdiki vaktin isteği.
func _request_by_catch(db: ContentDB, save: SaveData) -> Array:
	var zone := str(main.get("zone_id"))
	var phase := DayClock.phase(db.rules, save.clock_s)
	for r in Requests.daily(db, save):
		var want: Dictionary = r["want"]
		match str(r["kind"]):
			"species":
				return [r, str(want["fish"]), 300_000]
			"size":
				return [r, str(want["fish"]), FishTable.STAR_LIMITS[2] - 1]
			"zone":
				if str(want["zone"]) == zone:
					return [r, "rudd", 300_000]
			"phase":
				if str(want["phase"]) == phase:
					return [r, "rudd", 300_000]
	return []


## Gölün Sırrı (Dalga 4, 5. adım; KONTROL satırları; telefon oranında ve --safe-inset=130 ile, TR ve EN): rütbe 2'de
## şişe yok; rütbe 3'te sazlıkta şişe (bildirim, haritada işaret, Dede'nin sözü, iskelede ve sazlıkta ≤150 çizim);
## yakından dokununca şişe kalkar, mektup 1 açılır (kâğıda kaydırmadan sığar, panel küçülmeden ve güvenli alanda),
## kapanınca Dede yazanı tanır; uzaktaki şişeye dokununca balıkçı yürür ve alır (mektup 2, iskele koyu); mektup
## 3'ten sonra Dede'nin altın isteği (bildirim, Dede'nin haritası, Görevler panelinde altın şerit; panel küçülmeden
## sığar); akşam nilüferli koyda gerçek bir turnayla biter (harita parçası 1/4, para, Dede); derin ortanın şişesi:
## sandal başka şamandıradayken şişeye dokununca sandal ilk şamandıraya gider ve alır (mektup 6).
func _play_secret() -> void:
	_use_save(40)
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	var bottle: BottleMarker = main.get("bottle")
	var letters: LetterPanel = main.get("letter_panel")
	_roomy_bucket()
	save.xp = db.rank_xp[1]
	GameState.changed.emit()
	await _wait(1.0)
	_check("rütbe 2'de şişe yok", not bottle.visible)
	var book: BookPanel = main.get("book_panel")
	await _tap_control(_hud().book_button)
	await _wait_until(func() -> bool: return book.visible, 2.0)
	await _wait(0.4)
	var early := book.find_child("ViewButton", true, false) as Button
	_check("ilk mektuptan önce defterde Gölün Sırrı yok", book.view() == "fish"
			and (early == null or not early.is_visible_in_tree()))
	book.close_panel()
	await _wait(0.4)
	# Rütbe 3: sazlıkta şişe.
	save.xp = db.rank_xp[2]
	GameState.changed.emit()
	await _wait(0.5)
	var p := bottle.spot()
	var reeds := db.lake(spot).zone_index("reeds")
	_check("rütbe 3'te sazlıkta suda şişe", bottle.visible and Dice.is_point(p) and db.lake(spot).zone_at(p) == reeds)
	_check("bildirim: suda bir şişe var (Sazlık)", await _wait_toast(UiKit.upper(tr("UI_BOTTLE_SEEN") % tr("ZONE_reeds")), 6.0))
	var marks: Array = main.call("_map_marks")
	var marked := false
	for m: Dictionary in marks:
		marked = marked or str(m["kind"]) == "bottle"
	_check("haritada şişenin işareti", marked)
	_check("Dede şişeyi söyler", await _wait_until(func() -> bool: return str(main.get("_line")) == "UI_DEDE_BOTTLE_FIRST", 8.0))
	await _travel_to("reeds")
	await _wait(1.0)
	var draws := await _measure_draws(20)
	_check("ÇİZİM sazlıkta şişeyle: %d (≤150)" % int(draws["draws"]), int(draws["draws"]) <= 150)
	await _shot("01_sazlikta_sise")
	# Yakından dokun: şişe kalkar, mektup açılır.
	var at := _screen(bottle.point())
	_check("şişe ekranda ve düğmelerin altında değil", get_viewport().get_visible_rect().has_point(at) and not _under_hud(p))
	await _tap(at)
	_check("dokununca mektup 1 açılır", await _wait_until(func() -> bool: return letters.visible, 3.0)
			and save.letters == 1 and letters.letter == 1)
	await _wait(0.6)
	_check("mektup kâğıda kaydırmadan sığar", letters.fits_without_scroll())
	_check("mektup paneli küçülmeden ve güvenli alanda (%.2f)" % letters.fit_scale(), letters.fit_scale() > 0.999
			and _panel_inside(letters))
	await _shot("02_mektup_1")
	_check("şişe gitti", await _wait_until(func() -> bool: return not bottle.visible, 2.0))
	await _tap_control(letters.close_button)
	_check("kapanınca Dede yazanı tanır", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_LETTER_1", 3.0))
	# Defter: ilk mektuptan sonra Gölün Sırrı görünüşü (düğmesi sayfa düğmelerinin sağında).
	await _tap_control(_hud().book_button)
	await _wait_until(func() -> bool: return book.visible, 2.0)
	await _wait(0.5)
	var fish_size := book.panel_rect().size
	var view_button := book.find_child("ViewButton", true, false) as Button
	_check("defterde Gölün Sırrı düğmesi", view_button != null and view_button.is_visible_in_tree())
	if view_button != null:
		await _tap_control(view_button)
	await _wait(0.5)
	var card_1 := book.find_child("Letter1", true, false) as Button
	var card_2 := book.find_child("Letter2", true, false) as Button
	_check("Gölün Sırrı: mektup 1 okunmuş, 2 sıradaki", book.view() == "secret" and card_1 != null
			and not card_1.disabled and card_2 != null and card_2.disabled)
	# Balıkların görünüşü seçili türün ayrıntısıyla büyür (telefonda küçülerek sığar: rarity botu); sırrınki ondan
	# büyük olmamalı.
	_check("defterin sır görünüşü güvenli alanda, balıklarınkinden büyük değil (%s, %s)" % [fish_size,
			book.panel_rect().size], _panel_inside(book) and book.panel_rect().size.y <= fish_size.y + 1.0)
	await _shot("03_defter_sir")
	if card_1 != null:
		await _tap_control(card_1)
	_check("defterden mektup yeniden okunur", await _wait_until(func() -> bool:
			return letters.visible and letters.letter == 1, 2.0))
	await _tap_control(letters.close_button)
	await _wait(0.3)
	_check("defter açık kalır", book.visible)
	book.close_panel()
	await _wait(0.4)
	# Mektup 2: iskele koyunda; uzaktan dokununca balıkçı yürür ve alır.
	save.xp = db.rank_xp[3]
	save.catches += Secret.LETTER_GAP
	GameState.changed.emit()
	await _wait(0.5)
	_check("rütbe 4 ve 15 balık: iskele koyunda şişe", bottle.visible and Secret.bottle_zone(save) == "dock_cove")
	await _travel_to("dock_cove")
	await _wait(1.0)
	# İskelede (çizimin en çok olduğu yer) şişe ve arada çevresindeki halka: bir halka aralığı boyunca en çok.
	# Sınır kalıcı görünüşe bakar: geçici yazılar (bildirim, Dede'nin sözü) sönünce ölçülür (gezi botu gibi).
	var ripple_frames := int(BottleMarker.RIPPLE_EVERY * 30.0) + 10
	var busy_draws := int((await _measure_draws(ripple_frames))["draws"])
	var toast: Control = _hud().get("_toast")
	var hint: Control = _hud().get("_hint")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree() and not hint.visible, 25.0)
	await _wait(0.5)
	var dock_draws := int((await _measure_draws(ripple_frames))["draws"])
	print("ÇİZİM iskelede şişeyle: yazılarla %d, yazısız %d" % [busy_draws, dock_draws])
	_check("ÇİZİM iskelede şişe ve halkasıyla (yazılar sönünce): %d (≤%d)" % [dock_draws, TOUR_DRAWS],
			dock_draws > 0 and dock_draws <= TOUR_DRAWS)
	_angler().place(Vector2(0.0, 9.5))
	await _wait(0.8)
	var far := _angler().pos2().distance_to(bottle.spot())
	await _tap(_screen(bottle.point()))
	_check("uzaktaki şişe (%.1f m): balıkçı yürür" % far, far > 5.0 and
			await _wait_until(func() -> bool: return _angler().is_walking(), 1.5))
	_check("varınca alır: mektup 2", await _wait_until(func() -> bool: return letters.visible, 15.0) and save.letters == 2)
	await _wait(0.4)
	await _tap_control(letters.close_button)
	await _wait(0.5)
	# Mektup 3 ve ilk altın istek.
	save.xp = db.rank_xp[5]
	save.catches += Secret.LETTER_GAP
	GameState.changed.emit()
	await _travel_to("lily_cove")
	await _wait(0.5)
	await _tap(_screen(bottle.point()))
	_check("nilüferli koyda mektup 3", await _wait_until(func() -> bool: return letters.visible, 3.0) and save.letters == 3)
	await _wait(0.4)
	await _tap_control(letters.close_button)
	await _wait(0.3)
	var golden := Requests.golden(db, save)
	_check("mektup 3'ten sonra Dede'nin altın isteği (parça 1)", not golden.is_empty()
			and int((golden["reward"] as Dictionary).get("piece", 0)) == 1)
	_check("bildirim: altın istek", await _wait_toast(UiKit.upper(tr("UI_GOLDEN_NEW")), 6.0))
	_check("Dede eski haritasını anlatır", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_GOLDEN_FIRST", 12.0))
	# Altın istek Görevler panelinde (beş günlük istekle; Bugün panelinde yalnızca özet).
	var day: TasksPanel = main.get("tasks_panel")
	await _tap_control(_hud().tasks_button)
	await _wait_until(func() -> bool: return day.visible, 2.0)
	await _wait(0.6)
	_check("Görevler panelinde altın şerit", day.find_child("Golden", true, false) != null)
	_check("Görevler paneli altın şeritle küçülmeden sığar (%.2f)" % day.fit_scale(), day.fit_scale() > 0.999
			and _panel_inside(day))
	await _shot("03_altin_istek")
	day.close_panel()
	await _wait(0.5)
	# Akşam olur: nilüferli koyda bir turna tutulur.
	main.call("_debug_time")
	main.call("_debug_time")
	await _wait(1.0)
	var coins := save.coins
	var caught := await _catch_here("pike")
	_check("akşam nilüferli koyda turna tutuldu (%s)" % DayClock.phase(db.rules, save.clock_s), caught)
	_check("altın istek biter: harita parçası 1/4", save.map_pieces == 1 and Requests.golden(db, save).is_empty()
			and save.coins > coins)
	_check("bildirim: harita parçası", await _wait_toast(UiKit.upper(tr("UI_GOLDEN_DONE") % [1, SaveData.MAX_MAP_PIECES,
			UiKit.format_int(int((golden["reward"] as Dictionary)["coins"]))]), 8.0))
	_check("Dede: bir parça daha", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_GOLDEN_DONE", 10.0))
	# Altın hamur: göl sevgisi 6 → Dede "Nine'ye uğra"; Nine'ye dokununca hamur, takım çantasında dipte.
	var old_love := LakeLove.level(db.rules, save.love)
	save.love = db.rules.love_levels[Secret.DOUGH_LOVE - 1]
	main.call("_after_love", { "old_level": old_love, "new_level": Secret.DOUGH_LOVE })
	_check("göl sevgisi 6: Dede Nine'yi söyler", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_LOVE_6", 14.0))
	var shop: ShopPanel = main.get("shop_panel")
	main.call("_on_shop")
	await _wait_until(func() -> bool: return shop.visible, 2.0)
	await _wait(0.4)
	_check("Nine altın hamuru verir (dükkânda Nine'nin sözü)", Secret.has_dough(save)
			and str(shop.get("_line_key")) == "UI_NINE_DOUGH")
	await _shot("05_altin_hamur")
	shop.close_panel()
	_check("bildirim: altın hamur", await _wait_toast(UiKit.upper(tr("UI_DOUGH_GIVEN")), 6.0))
	var bag: TechniquePanel = main.get("technique_panel")
	bag.open()
	await _wait(0.5)
	_check("takım çantasında dipte altın hamur", bag.find_child("Dough", true, false) != null)
	bag.close_panel()
	await _wait(0.3)
	# Sandaldayken kıyıdaki şişeye (dere ağzı, mektup 5) dokununca sandaldan inilip dere ağzına geçilir, şişe alınır.
	save.letters = 4
	save.letter_at = save.catches - Secret.LETTER_GAP
	save.xp = db.rank_xp[9]
	if not Zones.BOAT in save.owned:
		save.owned.append(Zones.BOAT)
	GameState.changed.emit()
	await _wait(0.3)
	var fade: Fade = main.get("fade")
	main.call("_go_boat", 1)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	await _wait(0.5)
	_check("sandalda; dere ağzında şişe (mektup 5)", bool(main.get("in_boat")) and bottle.visible
			and Secret.bottle_zone(save) == "stream_mouth")
	await _tap_bottle(bottle)
	_check("sandaldan kıyıdaki şişeye: dere ağzına geçilir ve alınır (mektup 5)", await _wait_until(func() -> bool:
			return letters.visible, 8.0) and save.letters == 5 and not bool(main.get("in_boat")))
	await _wait(0.4)
	await _tap_control(letters.close_button)
	await _wait(0.5)
	# Derin ortanın şişesi: sandal üçüncü şamandırada, şişeye dokununca ilk şamandıraya gider ve alır.
	save.letters = Secret.LETTERS.size() - 1
	save.letter_at = save.catches - Secret.LETTER_GAP
	save.xp = db.rank_xp[11]
	GameState.changed.emit()
	await _wait(0.3)
	main.call("_go_boat", 2)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	await _wait(0.5)
	_check("derin ortada şişe ilk şamandıranın yanında", bottle.visible and Secret.bottle_zone(save) == "deep_water")
	await _tap_bottle(bottle)
	_check("sandal ilk şamandıraya gider ve alır: mektup 6", await _wait_until(func() -> bool:
			return letters.visible, 8.0) and save.letters == Secret.LETTERS.size() and int(main.get("_buoy")) == 0)
	await _wait(0.5)
	await _shot("04_mektup_6")
	await _tap_control(letters.close_button)
	await _wait(0.5)
	_check("mektuplar bitti: şişe yok", not bottle.visible and Secret.next_letter(save) == -1)
	# Kalan altın istekler (geliştirme düğmesi SIR +: gerçek akışla öder): dördüncü parçada harita tamam.
	_check("altıncı mektuptan sonra altın istek (parça 2)", int((Requests.golden(db, save).get("reward", {}) as Dictionary)
			.get("piece", 0)) == 2)
	for i in 3:
		main.call("_debug_secret")
		await _wait(0.3)
	_check("dört parça: harita tamam", save.map_pieces == SaveData.MAX_MAP_PIECES and Requests.golden(db, save).is_empty())
	_check("Dede: harita tamam", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_MAP_DONE", 12.0))
	var x_marked := false
	for m: Dictionary in main.call("_map_marks"):
		x_marked = x_marked or str(m["kind"]) == "secret_x"
	_check("haritada Bekçi'nin X'i", x_marked)
	var map_panel: MapPanel = main.get("map_panel")
	main.call("_return_to_shore")
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	await _wait(0.6)
	await _tap_control(_hud().map_button)
	await _wait_until(func() -> bool: return map_panel.visible, 2.0)
	await _wait(0.6)
	await _shot("06_haritada_x")
	map_panel.close_panel()
	await _wait(0.4)
	book.open_secret()
	await _wait(0.6)
	_check("defterde harita dört parça", (book.find_child("Map", true, false) as SecretMap).pieces == SaveData.MAX_MAP_PIECES)
	await _shot("07_harita_tamam")
	book.close_panel()
	# Yapı 5: final bölge canavarlarını da ister (defterde sayacı ve resimleri; SIR + sıradakini tutulmuş sayar).
	_check("canavarlar tutulmadan final yok, defterde Canavarlar 0/6", not Secret.final_ready(save)
			and Bosses.caught_count(db, save, str(main.get("spot_id"))) == 0)
	Bosses.debug_catch_all(db, save)
	_check("final hazır: 6 mektup, 4 parça, altın hamur, 6 canavar", Secret.final_ready(save))
	_finish_checks()


## Bulunduğu atış noktasında şamandırayla bir balık tutar (fish_id): gölgeyi balıkçının önüne, ona bakarak
## koyar, atar, VUR, oyuncu gibi çeker; kart açılırsa kapatır, olta boşa dönene kadar bekler. Tutulduysa true.
func _catch_here(fish_id: String, percentile: int = 300_000) -> bool:
	await _wait_state(FishingSession.State.IDLE, 4.0)
	var a := _angler().pos2()
	var f := _angler().facing.normalized()
	_shadow_at(a + f * 4.4, -f, fish_id, percentile)
	await _tap_world(a + f * 2.4)
	if not await _wait_state(FishingSession.State.BITING, 25.0):
		return false
	await _reel_like_player(6, 40.0)
	var caught := _state() == FishingSession.State.CAUGHT and str(_session().last_catch.get("fish", "")) == fish_id
	var card: FishCard = main.get("card")
	await _wait(FishCard.MIN_OPEN)
	if card.visible or float(main.get("_card_wait")) >= 0.0:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	return caught


## Gölün Bekçisi ve final (yukarıdaki keeper senaryosu).
func _play_keeper() -> void:
	_use_save(200)
	var db := GameState.db
	var save := GameState.save
	var rules := db.rules
	var fade: Fade = main.get("fade")
	var card: FishCard = main.get("card")
	var story: StoryPanel = main.get("story_panel")
	var credits: CreditsPanel = main.get("credits_panel")
	var keeper: KeeperPresenter = main.get("keeper")
	var scene: LakeScene = main.get("scene")
	var clock: WorldClock = main.get("world_clock")
	_roomy_bucket()
	save.xp = db.rank_xp[12]
	save.letters = Secret.LETTERS.size()
	save.letter_at = save.catches
	save.map_pieces = SaveData.MAX_MAP_PIECES
	save.flags[Secret.DOUGH_FLAG] = true
	Bosses.debug_catch_all(GameState.db, save)
	save.love = db.rules.love_levels[Secret.DOUGH_LOVE - 1]
	# Göl sevgisinin seviye sözleri söylenmiş (finalin sözünü beklemesin).
	for at in [2, 6, 10]:
		save.flags["told_love_%d" % at] = true
	# Bekçi en iyi dip takımını ister (fish.json fight.gear: usta dip kamışı, altın makara, altın örgü).
	for id: String in ["rod_carp_3", "sinker", "line_braid_pro", "reel_master", Zones.BOAT]:
		if not id in save.owned:
			save.owned.append(id)
	Economy.equip(db, save, "rod_carp_3", "bottom")
	Economy.equip(db, save, "sinker", "bottom")
	Economy.equip(db, save, "line_braid_pro", "bottom")
	Economy.equip(db, save, "reel_master", "bottom")
	GameState.changed.emit()
	await _wait(1.0)
	_check("final hazır: final gecesi", Secret.final_ready(save) and Secret.keeper_night(save))
	_check("Dede: bu gece sis basacak", await _wait_until(func() -> bool: return str(main.get("_line")) == "UI_DEDE_FINAL", 10.0))
	await _shot("01_final_hazir")
	var day: DayPanel = main.get("day_panel")
	await _tap_control(_hud().world_button)
	await _wait_until(func() -> bool: return day.visible, 2.0)
	await _wait(0.6)
	_check("Bugün panelinde gecenin sisi (Bekçi'nin gecesi)", _label_with_text(day, tr("UI_DAY_DETAIL_keeper")) != null)
	_check("Bugün paneli küçülmeden sığar (%.2f)" % day.fit_scale(), day.fit_scale() > 0.999 and _panel_inside(day))
	await _shot("02_bugun_final")
	day.close_panel()
	await _wait(0.4)
	# Gündüz X'te: Dede gece gelir der.
	main.call("_go_boat", Secret.KEEPER_BUOY)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	_check("sandal X'te", bool(main.get("in_boat")) and int(main.get("_buoy")) == Secret.KEEPER_BUOY)
	_check("gündüz X'te Dede: Bekçi gece gelir", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_KEEPER_WAIT", 6.0))
	# Gece: sisli, fırtına yok; şamandırayla Dede dip kamışını söyler.
	for i in 3:
		main.call("_debug_time")
		await _wait(0.4)
	var cond := clock.conditions()
	_check("gece (%s): sisli, fırtınasız" % str(cond["weather"]), str(cond["phase"]) == "night"
			and str(cond["weather"]) == "fog" and not Weather.stormy(str(cond["weather"]), "night"))
	_check("X'te şamandırayla Dede: dip kamışı", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_KEEPER_BOTTOM", 8.0))
	await _wait(1.0)
	main.call("_on_technique_selected", "bottom")
	await _wait_frames(4)
	_check("elde dip", _session().technique.id == "bottom")
	await _wait_until(func() -> bool: return float(main.get("_line_time")) <= 0.0, 8.0)
	# İlk deneme: Bekçi gelir; koklarken dokunmak onu kaçırmaz; koşuda VUR; dalışta basılı tutulur, misina kopar.
	var first := await _keeper_cast(true)
	_check("dipte at: Bekçi belirir (bildirim, Dede, müziği)", bool(first["rose"]) and bool(first["toast"])
			and bool(first["dede"]) and bool(first["music"]))
	_check("ÇİZİM Bekçi gölde, sisli gecede: %d (≤%d)" % [int(first["draws"]), TOUR_DRAWS],
			int(first["draws"]) > 0 and int(first["draws"]) <= TOUR_DRAWS)
	_check("takıma Bekçi gelir, koklar", bool(first["sniffed"]))
	_check("koklarken dokunmak Bekçi'yi kaçırmaz (irkilir)", bool(first["forgiven"]))
	_check("koşuda VUR: çekişme, dalışlı", bool(first["hooked"]) and bool(first["dives"]))
	_check("dalışta basılı tutunca misina kopar", bool(first["snapped"]))
	_check("Dede: kaçırdık, geri gelecek", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_KEEPER_LOST", 6.0))
	# Bekçi kaçtı: RETURN_TIME geçmeden gelmez; sonra yeniden atılınca gelir ("geri geldi").
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _wait(2.0)
	await _tap_world(_session().angler + Vector2(10.0, 0.0))
	await _wait_state(FishingSession.State.WAITING, 4.0)
	await _wait(KeeperPresenter.RISE_DELAY + 1.0)
	_check("kaçan Bekçi hemen gelmez", _session().summoned() == null)
	await _tap(Vector2(260, 520))
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _wait_until(func() -> bool: return float(keeper.get("_return_wait")) <= 0.0, KeeperPresenter.RETURN_TIME + 5.0)
	var love_before := save.love
	var second := await _keeper_cast(false)
	_check("%d sn sonra Bekçi yine gelir (Dede: geri geldi)" % roundi(KeeperPresenter.RETURN_TIME), bool(second["rose"])
			and bool(second["back"]))
	_check("dalış uyarısında ipucu: BIRAK! Bekçi dalıyor", bool(second["dive_hint"]))
	_check("ÇİZİM çekişmede, dalışta: %d (≤%d)" % [int(second["fight_draws"]), TOUR_DRAWS],
			int(second["fight_draws"]) > 0 and int(second["fight_draws"]) <= TOUR_DRAWS)
	_check("iki dalış, Bekçi tutulur", int(second["dive_count"]) == 2 and bool(second["caught"]))
	_check("Bekçi elde gösterilmez", not bool(second["in_hand"]))
	_check("Masalsı kart, düğmesi Göle bırak", await _wait_until(func() -> bool: return card.visible, 3.0)
			and card.ok_button != null and card.ok_button.text == UiKit.upper(tr("UI_CARD_RELEASE")))
	var mythic_love := int(db.rarity_def(db.rarity_index("mythic"))["love"])
	_check("Bekçi göle döndü: final bitti, +%d sevgi (Masalsı), defterde" % mythic_love, save.keeper == 1
			and not Secret.keeper_night(save) and save.love == love_before + mythic_love and save.records.has(Secret.KEEPER_ID))
	await _wait(0.6)
	await _shot("05_bekci_kart")
	await _close_card(card)
	# Bitiş filmi: beş çekim; her çekimde görüntü ve çizim.
	_check("kart kapanınca bitiş filmi", await _wait_until(func() -> bool:
			return story.visible and story.lines() == Story.ENDING, 3.0) and not _hud().visible)
	_check("bitişin müziği", await _wait_until(func() -> bool: return Sounds.music_name() == "ending", 4.0))
	var worst := { "draws": 0, "shot": "" }
	var morning := false
	var docked := false
	for i in Story.ENDING.size():
		var kind := str(Story.ENDING[i][2])
		await _wait_until(func() -> bool: return story.index() == i or not story.visible, 15.0)
		await _wait(StoryFilm.MOVE_TIME + 0.6)
		var draws := int((await _measure_draws(20))["draws"])
		if draws > int(worst["draws"]):
			worst = { "draws": draws, "shot": kind }
		await _shot("06_bitis_%d_%s" % [i + 1, kind])
		if kind == "dawn":
			await _wait_until(func() -> bool: return not fade.busy(), 4.0)
			morning = DayClock.phase(rules, save.clock_s) == "morning"
			docked = not bool(main.get("in_boat")) and _angler().pos2().distance_to(db.spot(str(main.get("spot_id")))["start"]) < 0.5
		elif kind == "bloom":
			_check("göl çiçek açar: sevginin en üst görünüşü", scene.love_level() == LakeLove.max_level(rules))
	_check("şafakta balıkçı iskelede, saat sabah", morning and docked)
	_check("ÇİZİM bitiş filminde: en çok %d (%s) (≤%d)" % [int(worst["draws"]), worst["shot"], TOUR_DRAWS],
			int(worst["draws"]) <= TOUR_DRAWS)
	_check("film bitince jenerik", await _wait_until(func() -> bool: return credits.visible, 15.0) and not story.visible)
	await _wait(2.5)
	await _shot("07_jenerik")
	await _wait(2.0)
	await _shot("08_jenerik_2")
	# Yazıların ortası ve sondaki resimler (Ersin'in bitiş resminin üstünde okunuyor mu: görsel denetim).
	await _wait(8.0)
	await _shot("08b_jenerik_adlar")
	await _wait(14.0)
	await _shot("08c_jenerik_resimler")
	_check("jeneriğin ATLA'sı büyük ve güvenli alanda", _inside_safe(credits.skip_button)
			and credits.skip_button.get_global_rect().size.y >= 121.5)
	await _tap_control(credits.skip_button)
	_check("ATLA: oyun geri", await _wait_until(func() -> bool: return not credits.visible and _hud().visible, 3.0))
	await _wait(1.5)
	_check("bitiş görüldü (kayıtta)", save.flags.has(Story.ENDING_FLAG))
	# Defterde Bekçi.
	var book: BookPanel = main.get("book_panel")
	book.open_book(Secret.KEEPER_ID)
	await _wait_until(func() -> bool: return book.visible, 2.0)
	await _wait(0.6)
	_check("defterde Bekçi seçili, kayıtta tutulmuş ve bırakılmış", book.selected() == Secret.KEEPER_ID
			and int((save.records.get(Secret.KEEPER_ID, {}) as Dictionary).get("count", 0)) >= 1
			and int((save.records.get(Secret.KEEPER_ID, {}) as Dictionary).get("released", 0)) >= 1)
	_check("defter güvenli alanda", _panel_inside(book))
	await _shot("09_defter_bekci")
	book.close_panel()
	await _wait(0.4)
	# Ayarlar'da BİTİŞ: yeniden izlenir, saat değişmez.
	var settings: SettingsPanel = main.get("settings_panel")
	await _tap_control(_hud().settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.5)
	var ending := settings.find_child("Ending", true, false) as Button
	_check("Ayarlar'da BİTİŞ (büyük, güvenli alanda); panel küçülmeden sığar (%.2f)" % settings.fit_scale(),
			ending != null and ending.is_visible_in_tree() and not ending.disabled and ending.get_global_rect().size.y >= 121.5
			and _inside_safe(ending) and settings.fit_scale() > 0.999)
	await _shot("10_ayarlar_bitis")
	var clock_before := save.clock_s
	if ending != null:
		await _tap_control(ending)
	_check("BİTİŞ: film baştan, sandal X'te (Bekçi onun çevresinde döner)", await _wait_until(func() -> bool:
			return story.visible and story.lines() == Story.ENDING, 5.0) and bool(main.get("in_boat"))
			and int(main.get("_buoy")) == Secret.KEEPER_BUOY)
	await _wait(1.0)
	await _tap_control(story.skip_button)
	_check("ATLA: jenerik", await _wait_until(func() -> bool: return credits.visible, 3.0))
	# Jeneriğin ATLA'sı hemen çalışmaz (filmin ATLA'sına çift dokunuş jeneriği atlamasın).
	await _tap_control(credits.skip_button)
	await _wait_frames(3)
	_check("jeneriğin ATLA'sı hemen çalışmaz", credits.visible)
	await _wait(CreditsPanel.SKIP_GUARD + 0.2)
	await _tap_control(credits.skip_button)
	await _wait_until(func() -> bool: return not credits.visible, 3.0)
	await _wait(0.5)
	_check("yeniden izlemek saati değiştirmez; ATLA'dan sonra balıkçı iskelede", save.clock_s == clock_before
			and not bool(main.get("in_boat")) and _angler().pos2().distance_to(db.spot(str(main.get("spot_id")))["start"]) < 0.5)
	# Oyun sonrası: kendiliğinden sisli bir gecede X'te Bekçi yine gelir (filmsiz).
	main.call("_debug_time")
	main.call("_debug_time")
	main.call("_debug_time")
	await _wait(0.5)
	while Weather.day_kind(rules, save, DayClock.day(rules, save.clock_s)) != "fog":
		main.call("_debug_weather")
		await _wait_frames(2)
	await _wait(0.6)
	cond = clock.conditions()
	_check("oyun sonrası sisli gece (%s, %s)" % [str(cond["phase"]), str(cond["weather"])], str(cond["phase"]) == "night"
			and str(cond["weather"]) == "fog")
	main.call("_go_boat", Secret.KEEPER_BUOY)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	await _wait(0.5)
	main.call("_on_technique_selected", "bottom")
	await _wait_frames(4)
	await _tap_world(_session().angler + Vector2(10.0, 0.0))
	await _wait_state(FishingSession.State.WAITING, 4.0)
	_check("oyun sonrası sisli gecede Bekçi yine gelir (Dede: yine göründü)", await _wait_until(func() -> bool:
			return _session().summoned() != null, 6.0) and await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_KEEPER_AGAIN", 4.0))
	await _shot("11_oyun_sonrasi")
	# Bekçi'nin kartı açıkken uygulama kapandıysa (Bekçi göle döndü, film görülmedi): açılışta bitiş filmi oynar,
	# balıkçı sandalla X'te; ATLA'da da filmin anları olur: iskelede, saat sabah, göl çiçekli, kayıtta.
	var copy := SaveData.from_dict(GameState.save.to_dict())
	copy.flags.erase(Story.ENDING_FLAG)
	copy.clock_s = DayClock.day(rules, copy.clock_s) * DayClock.day_s(rules) + 3 * rules.phase_s + 10
	GameState.use_save(copy)
	await _wait_frames(3)
	_check("Bekçi tutulmuş, film görülmemiş kayıt: açılışta bitiş filmi, sandal X'te", story.visible
			and story.lines() == Story.ENDING and bool(main.get("in_boat")) and int(main.get("_buoy")) == Secret.KEEPER_BUOY)
	await _wait(1.0)
	await _tap_control(story.skip_button)
	await _wait_until(func() -> bool: return credits.visible, 3.0)
	await _wait(0.4)
	var docked_after := not bool(main.get("in_boat")) \
			and _angler().pos2().distance_to(db.spot(str(main.get("spot_id")))["start"]) < 0.5
	_check("ATLA'da da şafak ve çiçek: iskelede, sabah, göl çiçekli, kayıtta", docked_after
			and DayClock.phase(rules, GameState.save.clock_s) == "morning"
			and scene.love_level() == LakeLove.max_level(rules) and GameState.save.flags.has(Story.ENDING_FLAG))
	await _wait(CreditsPanel.SKIP_GUARD + 0.2)
	await _tap_control(credits.skip_button)
	await _wait_until(func() -> bool: return not credits.visible, 3.0)
	_finish_checks()


## Bekçi'ye dip atışı (sandal X'te, gece sisli): doğuya atar, Bekçi belirir, koklar; ilk koklamada dokunur (bağışlanır),
## koşuda VUR; snap ise ilk dalışta basılı tutar (misina kopar), değilse oyuncu gibi çeker (uyarıda bırakır).
func _keeper_cast(snap: bool) -> Dictionary:
	var out := { "rose": false, "toast": false, "dede": false, "back": false, "music": false, "draws": 0, "sniffed": false,
			"forgiven": false, "hooked": false, "dives": false, "snapped": false, "dive_hint": false, "dive_count": 0,
			"fight_draws": 0, "caught": false, "in_hand": false }
	var finger := Vector2(260, 520)
	await _tap_world(_session().angler + Vector2(10.0, 0.0))
	if not await _wait_state(FishingSession.State.WAITING, 4.0):
		return out
	out["rose"] = await _wait_until(func() -> bool: return _session().summoned() != null, KeeperPresenter.RISE_DELAY + 3.0)
	out["toast"] = await _wait_toast(UiKit.upper(tr("UI_KEEPER_RISE")), 2.0)
	out["dede"] = await _wait_until(func() -> bool: return str(main.get("_line")) == "UI_DEDE_KEEPER_RISE", 2.0)
	out["back"] = str(main.get("_line")) == "UI_DEDE_KEEPER_BACK"
	out["music"] = await _wait_until(func() -> bool: return Sounds.music_name() == "keeper", 3.0)
	await _wait(1.2)
	await _shot_once("03_bekci_geldi")
	# Sınır kalıcı görünüşe bakar: geçici yazılar (bildirim, Dede'nin sözü) sönünce (öteki botlar gibi).
	var toast: Control = _hud().get("_toast")
	var hint: Control = _hud().get("_hint")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree() and not hint.visible, 6.0)
	out["draws"] = int((await _measure_draws(20))["draws"])
	if not await _wait_state(FishingSession.State.NIBBLING, 30.0):
		return out
	out["sniffed"] = _session().sim.approacher == _session().summoned()
	await _tap(finger)
	await _wait_frames(3)
	out["forgiven"] = _state() == FishingSession.State.NIBBLING and _session().sim.approacher != null \
			and _session().sim.approacher.summoned
	if not await _wait_state(FishingSession.State.BITING, 20.0):
		return out
	await _wait_frames(6)
	_touch(1, finger, true)
	await _wait_frames(3)
	out["hooked"] = _state() == FishingSession.State.FIGHTING
	out["dives"] = _session().reel != null and _session().reel.has_dives()
	if not bool(out["hooked"]):
		_touch(1, finger, false)
		return out
	var hold := true
	var lag := 0
	var elapsed := 0.0
	var was_diving := false
	while _state() == FishingSession.State.FIGHTING and elapsed < 120.0:
		var reel := _session().reel
		var diving := reel != null and reel.phase == ReelModel.Phase.DIVE
		if diving and not was_diving:
			out["dive_count"] = int(out["dive_count"]) + 1
			if not snap:
				await _shot_once("04_bekci_daliyor")
				out["fight_draws"] = maxi(int(out["fight_draws"]), int((await _measure_draws(5))["draws"]))
		was_diving = diving
		if reel != null and reel.diving() and str(main.get("_hint_shown")) == "UI_HINT_KEEPER_DIVE":
			out["dive_hint"] = true
		# Oyuncu gibi: çırpınma ya da dalış uyarısında 6 kare sonra bırakır; snap'te dalışta basılı tutar.
		var want := reel != null and (not reel.thrashing() or (snap and reel.diving()))
		lag = lag + 1 if want != hold else 0
		if lag >= 6:
			hold = want
			lag = 0
			_touch(1, finger, hold)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	if hold:
		_touch(1, finger, false)
	out["snapped"] = _state() == FishingSession.State.LOST and _session().last_loss == "snapped"
	out["caught"] = _state() == FishingSession.State.CAUGHT and bool(_session().last_catch.get("story", false))
	await _wait_frames(4)
	out["in_hand"] = (main.get("catch_fx") as CatchFx).is_showing()
	return out


## Bölge canavarı (yapı 5; Bosses, BossPresenter): iskele koyunda İskele Reisi (şamandıra). Bölge kartında canavar
## satırı (eksik takım, hazır, yenildi); eksik takımla atılınca canavar çıkmaz; tam takımla atışın zarı tutunca belirir
## (bildirim, Dede, altın halkalar; ≤150 çizim); dürter, ısırır, VUR; dalışta basılı tutunca misina kopar (Dede: geri
## gelir); RETURN_TIME sonra zarsız yine gelir (Dede: geri geldi); dalışta ipucu BIRAK; tutulur: elde gösterilir,
## Efsanevi kart (Göle bırak), ödül (+para, bildirim "Canavarlar 1/6"), defterde; bir daha çıkmaz; defterin Gölün Sırrı
## görünüşünde Canavarlar 1/6; telefon oranında, --safe-inset=130, TR ve EN.
func _play_boss() -> void:
	_use_save(60)
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	var card: FishCard = main.get("card")
	var map_panel: MapPanel = main.get("map_panel")
	var zone_panel: ZonePanel = main.get("zone_panel")
	var boss: BossPresenter = main.get("boss")
	_roomy_bucket()
	save.xp = db.rank_xp[6]
	save.letters = 1
	save.flags["told_love_2"] = true
	var full: Array[String] = ["rod_float_carbon", "bobber_bright", "hook_large", "reel_strong", "line_braid"]
	for id in full:
		if not id in save.owned:
			save.owned.append(id)
	# Önce eksik takım: cam elyafı kamış (canavar karbon kamış ister).
	if not "rod_float_glass" in save.owned:
		save.owned.append("rod_float_glass")
	for id in full:
		Economy.equip(db, save, id, "float")
	Economy.equip(db, save, "rod_float_glass", "float")
	GameState.changed.emit()
	main.call("_on_gear_changed")
	await _wait(1.0)
	_check("İskele koyunun canavarı İskele Reisi", db.boss_of("dock_cove") == "pier_king")
	# Bölge kartı: eksik takım adıyla.
	await _tap_control(_hud().map_button)
	await _wait_until(func() -> bool: return map_panel.visible, 2.0)
	await _wait(0.4)
	map_panel.zone_requested.emit("dock_cove")
	await _wait_until(func() -> bool: return zone_panel.visible, 2.0)
	await _wait(0.6)
	var row := zone_panel.find_child("Boss", true, false)
	_check("bölge kartında canavar: eksik takım (karbon kamış)", row != null and _label_with_text(row,
			ZonePanel.boss_text(db, save, spot, "dock_cove")) != null and ZonePanel.boss_text(db, save, spot,
			"dock_cove") == tr("UI_ZONE_BOSS_NEED") % [tr("FISH_pier_king"), tr("GEAR_rod_float_carbon")])
	_check("bölge kartı küçülmeden sığar (%.2f)" % zone_panel.fit_scale(), zone_panel.fit_scale() > 0.999
			and _panel_inside(zone_panel))
	await _shot("01_bolge_karti_eksik")
	zone_panel.close_panel()
	await _wait(0.3)
	map_panel.close_panel()
	await _wait(0.4)
	# Eksik takımla zarı tutan atış: canavar çıkmaz.
	_boss_roll_next(true)
	await _tap_world(_session().angler + Vector2(0.0, -6.0))
	await _wait_state(FishingSession.State.WAITING, 4.0)
	await _wait(BossPresenter.RISE_DELAY + 1.5)
	_check("eksik takımla canavar çıkmaz", _session().summoned() == null)
	await _tap(Vector2(260, 520))
	await _wait_state(FishingSession.State.IDLE, 6.0)
	Economy.equip(db, save, "rod_float_carbon", "float")
	GameState.changed.emit()
	# Oyunda Takım paneli takınca oturumun takımı yenilenir (main._on_gear_changed).
	main.call("_on_gear_changed")
	await _wait(0.8)
	_check("tam takımla şartlar tutar", Bosses.ready(db, save, spot, "dock_cove", "float", _session().gear))
	# Zarı tutmayan atış: canavar çıkmaz.
	_boss_roll_next(false)
	await _tap_world(_session().angler + Vector2(0.0, -6.0))
	await _wait_state(FishingSession.State.WAITING, 4.0)
	await _wait(BossPresenter.RISE_DELAY + 1.0)
	_check("zarı tutmayan atışta canavar çıkmaz", _session().summoned() == null)
	await _tap(Vector2(260, 520))
	await _wait_state(FishingSession.State.IDLE, 6.0)
	# İlk karşılaşma: belirir; dalışta basılı tutunca misina kopar.
	_boss_roll_next(true)
	var first := await _boss_cast(true)
	_check("tam takımla zarı tutan atış: İskele Reisi belirir (bildirim, Dede)", bool(first["rose"]) and bool(first["toast"])
			and bool(first["dede"]))
	_check("ÇİZİM canavar gölde, iskelede: %d (≤%d)" % [int(first["draws"]), TOUR_DRAWS],
			int(first["draws"]) > 0 and int(first["draws"]) <= TOUR_DRAWS)
	_check("dürter, ısırır, VUR: dalışlı çekişme", bool(first["hooked"]) and bool(first["dives"]))
	_check("dalışta basılı tutunca misina kopar", bool(first["snapped"]))
	_check("Dede: kaçırdık, geri gelir", await _wait_until(func() -> bool:
			return str(main.get("_line")) == "UI_DEDE_BOSS_LOST", 6.0))
	await _wait_state(FishingSession.State.IDLE, 6.0)
	_check("kaçan canavar hemen gelmez", float(boss.get("_return_wait")) > 0.0)
	await _wait_until(func() -> bool: return float(boss.get("_return_wait")) <= 0.0, BossPresenter.RETURN_TIME + 5.0)
	var coins := save.coins
	_boss_roll_next(false)
	var second := await _boss_cast(false)
	_check("%d sn sonra zarsız yine gelir (Dede: geri geldi)" % roundi(BossPresenter.RETURN_TIME), bool(second["rose"])
			and bool(second["back"]))
	_check("dalışta ipucu: BIRAK! Canavar dalıyor", bool(second["dive_hint"]))
	_check("ÇİZİM çekişmede, dalışta: %d (≤%d)" % [int(second["fight_draws"]), TOUR_DRAWS],
			int(second["fight_draws"]) > 0 and int(second["fight_draws"]) <= TOUR_DRAWS)
	_check("iki dalış, İskele Reisi tutulur, elde", int(second["dive_count"]) == 2 and bool(second["caught"])
			and bool(second["in_hand"]))
	var reward := Bosses.reward(db, "pier_king")
	_check("ödül +%d para, defterde" % reward, save.coins == coins + reward and Bosses.caught(save, "pier_king"))
	_check("Efsanevi kart, düğmesi Göle bırak", await _wait_until(func() -> bool: return card.visible, 4.0)
			and card.ok_button != null and card.ok_button.text == UiKit.upper(tr("UI_CARD_RELEASE")))
	await _wait(0.6)
	await _shot("04_reis_kart")
	await _close_card(card)
	_check("bildirim: yenildi, Canavarlar 1/6", await _wait_toast(UiKit.upper(tr("UI_BOSS_DONE") % [tr("FISH_pier_king"),
			reward, 1, Bosses.IDS.size()]), 8.0))
	await _wait_state(FishingSession.State.IDLE, 6.0)
	# Tutulan canavar bir daha çıkmaz.
	_boss_roll_next(true)
	await _tap_world(_session().angler + Vector2(0.0, -6.0))
	await _wait_state(FishingSession.State.WAITING, 4.0)
	await _wait(BossPresenter.RISE_DELAY + 1.5)
	_check("tutulan canavar bir daha çıkmaz", _session().summoned() == null)
	await _tap(Vector2(260, 520))
	await _wait_state(FishingSession.State.IDLE, 8.0)
	await _tap_control(_hud().map_button)
	await _wait_until(func() -> bool: return map_panel.visible, 2.0)
	map_panel.zone_requested.emit("dock_cove")
	await _wait_until(func() -> bool: return zone_panel.visible, 2.0)
	await _wait(0.6)
	_check("bölge kartında: yenildi", ZonePanel.boss_text(db, save, spot, "dock_cove") == tr("UI_ZONE_BOSS_DONE")
			% tr("FISH_pier_king"))
	await _shot("05_bolge_karti_yenildi")
	zone_panel.close_panel()
	await _wait(0.3)
	map_panel.close_panel()
	await _wait(0.4)
	var book: BookPanel = main.get("book_panel")
	book.open_secret()
	await _wait(0.6)
	var count := book.find_child("BossCount", true, false) as Label
	_check("defterde Canavarlar 1/6", count != null and count.text.to_lower() == (tr("UI_SECRET_BOSSES") % [1,
			Bosses.IDS.size()]).to_lower())
	_check("defter küçülmeden sığar (%.2f)" % book.fit_scale(), book.fit_scale() > 0.999 and _panel_inside(book))
	await _shot("06_defter_canavarlar")
	book.close_panel()
	_finish_checks()


## Sıradaki atışın canavar zarı (Bosses.roll; atış sayısıyla) tutsun ya da tutmasın: kaydın atış sayısı ona göre
## ayarlanır (atış olayı sayacı bir artırır).
func _boss_roll_next(hit: bool) -> void:
	var save := GameState.save
	var c := save.casts + 1
	while Bosses.roll(save, c) != hit:
		c += 1
	save.casts = c - 1


## Canavara bir atış (şamandıra): belirir, dürter, ısırır, VUR; snap: dalışta basılı tutulur (misina kopar), değilse
## oyuncu gibi bırakılır.
func _boss_cast(snap: bool) -> Dictionary:
	var out := { "rose": false, "toast": false, "dede": false, "back": false, "draws": 0, "hooked": false, "dives": false,
			"snapped": false, "dive_hint": false, "dive_count": 0, "fight_draws": 0, "caught": false, "in_hand": false }
	var finger := Vector2(260, 520)
	await _tap_world(_session().angler + Vector2(0.0, -6.0))
	if not await _wait_state(FishingSession.State.WAITING, 4.0):
		return out
	out["rose"] = await _wait_until(func() -> bool:
		return _session().summoned() != null and _session().summoned().fish_id == "pier_king", BossPresenter.RISE_DELAY + 3.0)
	out["toast"] = await _wait_toast(UiKit.upper(tr("UI_BOSS_RISE") % tr("FISH_pier_king")), 2.0)
	out["dede"] = await _wait_until(func() -> bool: return str(main.get("_line")) in ["UI_DEDE_BOSS_RISE",
			"UI_DEDE_BOSS_BACK", "UI_DEDE_BOSS_AGAIN"], 2.0)
	out["back"] = str(main.get("_line")) == "UI_DEDE_BOSS_BACK"
	await _wait(1.0)
	await _shot_once("02_reis_geldi")
	var toast: Control = _hud().get("_toast")
	var hint: Control = _hud().get("_hint")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree() and not hint.visible, 6.0)
	out["draws"] = int((await _measure_draws(20))["draws"])
	if not await _wait_state(FishingSession.State.BITING, 40.0):
		return out
	await _wait_frames(4)
	_touch(1, finger, true)
	await _wait_frames(3)
	out["hooked"] = _state() == FishingSession.State.FIGHTING
	out["dives"] = _session().reel != null and _session().reel.has_dives()
	if not bool(out["hooked"]):
		_touch(1, finger, false)
		return out
	var hold := true
	var lag := 0
	var elapsed := 0.0
	var was_diving := false
	while _state() == FishingSession.State.FIGHTING and elapsed < 120.0:
		var reel := _session().reel
		var diving := reel != null and reel.phase == ReelModel.Phase.DIVE
		if diving and not was_diving:
			out["dive_count"] = int(out["dive_count"]) + 1
			if not snap:
				await _shot_once("03_reis_daliyor")
				out["fight_draws"] = maxi(int(out["fight_draws"]), int((await _measure_draws(5))["draws"]))
		was_diving = diving
		if reel != null and reel.diving() and str(main.get("_hint_shown")) == "UI_HINT_BOSS_DIVE":
			out["dive_hint"] = true
		var want := reel != null and (not reel.thrashing() or (snap and reel.diving()))
		lag = lag + 1 if want != hold else 0
		if lag >= 6:
			hold = want
			lag = 0
			_touch(1, finger, hold)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	if hold:
		_touch(1, finger, false)
	out["snapped"] = _state() == FishingSession.State.LOST and _session().last_loss == "snapped"
	out["caught"] = _state() == FishingSession.State.CAUGHT and str(_session().last_catch.get("fish", "")) == "pier_king"
	await _wait_frames(6)
	out["in_hand"] = (main.get("catch_fx") as CatchFx).is_showing()
	return out


## Bir düğümün altında yazısı bu olan etiket (yoksa null).
static func _label_with_text(root: Node, text: String) -> Label:
	for node in root.find_children("*", "Label", true, false):
		if (node as Label).text == text:
			return node as Label
	return null


## Düğme ekranın güvenli alanının içinde mi?
func _inside_safe(control: Control) -> bool:
	var view := get_viewport().get_visible_rect()
	var inset := UiKit.safe_insets(control)
	var safe := Rect2(view.position + Vector2(inset.x, inset.y), view.size - Vector2(inset.x + inset.z, inset.y + inset.w))
	return safe.encloses(control.get_global_rect())


## İskelede şamandırayla bir balık tutar: gölgeyi koyar, atar, VUR, oyuncu gibi çeker; kart açılırsa kapatır,
## olta boşa dönene kadar bekler. Tutulduysa true.
func _catch_at_dock(fish_id: String, percentile: int = -1) -> bool:
	await _wait_state(FishingSession.State.IDLE, 4.0)
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), fish_id, percentile)
	await _tap_world(Vector2(1.0, -1.0))
	if not await _wait_state(FishingSession.State.BITING, 25.0):
		return false
	await _reel_like_player(6, 40.0)
	var caught := _state() == FishingSession.State.CAUGHT and str(_session().last_catch.get("fish", "")) == fish_id
	var card: FishCard = main.get("card")
	await _wait(FishCard.MIN_OPEN)
	if card.visible or float(main.get("_card_wait")) >= 0.0:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	return caught


## Tut-bırak ve göl sevgisi (Dalga 4, 3. adım; KONTROL satırları; telefon oranında ve --safe-inset=130 ile,
## TR ve EN): kova dolu (10'luk kova, 7 tür; eylem düğmesi SAT). Kovaya dokun → Kova paneli küçülmeden
## sığar (6 satır, nadirden sıradana, sayfa düğmesi: 7. tür ikinci sayfada, panelin boyu aynı); BIRAK → türün
## en küçüğü göle döner (sevgi +1, para aynı, defterde ve sayaçta bırakılan); HEPSİNİ BIRAK önce "Emin misin?"
## (süre geçince eski yazı), hızlı çift dokunuş saymaz, biraz sonraki ikinci dokunuşla kova boşalır; panel
## kapanınca "Göl sevgisi 2!" (kalp) ve Dede'nin sözü, SAT gider. Yeni tür kartında "Göle bırak" (büyük): balık
## kovadan çıkar, bildirim. Kartsız kısa yakalamada (balık elde) kovaya dokunmak paneli açar (olta boşa döner,
## atış saklanmaz). Olta sudayken kovaya dokunmak oyuna geçer (geri sarar). Dipte balığın yanında çöp (eski çizme: resmiyle bildirim, sevgi, kovaya girmez; Dede'nin
## ilk sözü). Göl güzelleşir: sevgi 3'te daha çok bitki ve gündüz kelebekler, en yüksek sevgide çizim sınırı
## (ekran görüntüleri: seviye 1 ve 10). Paneldeki SAT Nine'nin Kova sekmesine götürür. Düğmeler büyük ve
## güvenli alanda.
func _play_release() -> void:
	_use_save(3)
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var hud := _hud()
	var panel: BucketPanel = main.get("bucket_panel")
	var toast: Label = hud.get("_toast")
	save.owned.append("bucket_big")
	var fill := [["rudd", 16], ["rudd", 22], ["rudd", 19], ["silverside", 10], ["silverside", 14],
			["perch", 30], ["carp", 50], ["pike", 80], ["chub", 30], ["tench", 35]]
	for f: Array in fill:
		Records.add(save.records, str(f[0]), int(f[1]), 1, 0)
		Bucket.add(db, save, str(f[0]), int(f[1]), 1)
	save.love = rules.love_levels[1] - 1
	GameState.changed.emit()
	await _wait(1.0)
	var scene: LakeScene = main.get("scene")
	var plants_1 := scene.plants_triangles()
	await _shot("00_sevgi_1")
	var cap := Bucket.capacity(db, save)
	_check("kova dolu (%d/%d): eylem düğmesi SAT" % [save.bucket.size(), cap],
			save.bucket.size() == cap and str(main.call("_action_kind")) == "sell")
	var pill := (hud.get("_bucket") as Control).get_parent().get_parent() as Control
	var box := hud.bucket_button.hit_rect()
	_check("kovanın dokunma kutusu hapı kapsar, saat çipine binmez (%s, hap %s)" % [box, pill.get_global_rect()],
			box.encloses(pill.get_global_rect()) and not box.intersects(hud.world_button.hit_rect()))
	# 1) Kovaya dokun: panel açılır, telefonda küçülmeden sığar; 6 satır ve "+1 tür daha".
	await _tap_control(hud.bucket_button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(0.4)
	var rows := panel.find_children("Row_*", "PanelContainer", true, false)
	var wide := PackedStringArray()
	for row: Control in rows:
		var need := row.get_combined_minimum_size()
		if need.x > BucketPanel.ROW.x + 0.5 or need.y > BucketPanel.ROW.y + 0.5:
			wide.append("%s %.0f×%.0f" % [row.name, need.x, need.y])
	var text := _texts_in(panel)
	_check("kovaya dokun → Kova paneli küçülmeden sığar (%.3f, %s)" % [panel.fit_scale(), panel.panel_rect()],
			panel.visible and panel.fit_scale() >= 0.999 and _panel_inside(panel))
	var page_button := panel.find_child("Page", true, false) as Button
	var page_text := UiKit.upper(tr("UI_BUCKET_PAGE") % [1, 2])
	_check("panelde 6 satır, sayfa düğmesi \"%s\", %d/%d, satırlar sığar%s" % [page_text, cap, cap,
			"" if wide.is_empty() else ": " + ", ".join(wide)], rows.size() == BucketPanel.ROWS
			and page_button != null and page_button.text == page_text and text.contains("%d/%d" % [cap, cap])
			and wide.is_empty() and str(BucketPanel.rows_of(db, save)[0]["fish"]) == "pike")
	await _shot("01_kova_paneli")
	# 1b) Sayfa düğmesi: 7. tür ikinci sayfada (kendi BIRAK'ıyla), panelin boyu aynı; yine dokununca ilk sayfa.
	var size_1 := panel.panel_rect().size
	var seventh := str(BucketPanel.rows_of(db, save)[BucketPanel.ROWS]["fish"])
	if page_button != null:
		await _tap_control(page_button)
	await _wait_frames(3)
	var second := panel.find_children("Row_*", "PanelContainer", true, false).size() == 1 \
			and panel.find_child("Release_" + seventh, true, false) != null
	var size_2 := panel.panel_rect().size
	await _shot("01b_kova_sayfa_2")
	var back := panel.find_child("Page", true, false) as Button
	if back != null:
		await _tap_control(back)
	await _wait_frames(3)
	_check("sayfa düğmesi: 2. sayfada %s (BIRAK'ıyla), panelin boyu aynı (%s, %s), yine dokununca ilk sayfa" % [
			seventh, size_1, size_2], second and size_1.is_equal_approx(size_2)
			and panel.find_children("Row_*", "PanelContainer", true, false).size() == BucketPanel.ROWS)
	# 2) BIRAK: kızılkanatın en küçüğü (16 cm) göle döner; sevgi +1 (seviye 2), para aynı.
	var coins := save.coins
	var love := save.love
	# Panel yenilenince satırlar (düğmeler de) yeniden kurulur: düğme dokunmadan önce aranır.
	var release := panel.find_child("Release_rudd", true, false) as Button
	var found := release != null
	if found:
		await _tap_control(release)
	await _wait_frames(2)
	var sizes := PackedInt32Array()
	for entry: Dictionary in save.bucket:
		if str(entry["fish"]) == "rudd":
			sizes.append(int(entry["size_cm"]))
	_check("BIRAK → en küçük kızılkanat göle döner (kalan %s), sevgi +1, para aynı, defterde bırakılan" % str(sizes),
			found and sizes.size() == 2 and not 16 in sizes and save.love == love + 1 and save.coins == coins
			and int((save.records["rudd"] as Dictionary).get("released", 0)) == 1
			and int(save.stats.get("released", 0)) == 1 and LakeLove.level(rules, save.love) == 2
			and _texts_in(panel).contains("%d/%d" % [cap - 1, cap]))
	# 3) HEPSİNİ BIRAK: ilk dokunuş sorar (kova aynı), süre geçince eski yazı; hızlı çift dokunuş saymaz
	# (SURE_GUARD), biraz sonraki ikinci dokunuşla kova boşalır.
	var all := panel.find_child("ReleaseAll", true, false) as Button
	var before := save.bucket.size()
	var expect := save.love
	for entry: Dictionary in save.bucket:
		expect += int(db.rarity_def(int(db.fish_by_id(str(entry["fish"])).get("rarity", 0))).get("love", 0))
	if all != null:
		await _tap_control(all)
	var asked := all != null and all.text == UiKit.upper(tr("UI_BUCKET_SURE")) and save.bucket.size() == before
	await _shot("02_emin_misin")
	await _wait(BucketPanel.SURE_TIME + 0.3)
	_check("HEPSİNİ BIRAK önce sorar, süre geçince eski yazı (\"%s\")" % (all.text if all != null else ""),
			asked and all.text == UiKit.upper(tr("UI_BUCKET_RELEASE_ALL")) and save.bucket.size() == before)
	if all != null:
		await _tap_control(all)
		await _tap_control(all)
	await _wait_frames(2)
	var guarded := all != null and all.text == UiKit.upper(tr("UI_BUCKET_SURE")) and save.bucket.size() == before
	await _wait(BucketPanel.SURE_GUARD + 0.1)
	if all != null:
		await _tap_control(all)
	await _wait_frames(2)
	_check("hızlı çift dokunuş bırakmaz; biraz sonraki dokunuşla kova boşalır: sevgi %d → %d (beklenen %d), para aynı, " \
			% [love + 1, save.love, expect] + "panelde \"%s\"" % tr("UI_BUCKET_EMPTY"), guarded and save.bucket.is_empty()
			and save.love == expect and save.coins == coins
			and int(save.stats.get("released", 0)) == fill.size() and _texts_in(panel).contains(tr("UI_BUCKET_EMPTY"))
			and panel.find_child("ReleaseAll", true, false) == null)
	await _shot("03_kova_bos")
	# 4) Panel kapanınca: "Göl sevgisi 2!" (kalp ikonu), Dede'nin sözü; kova dolu değil, SAT gider.
	await _tap_control(panel.close_button)
	var up := UiKit.upper(tr("UI_LOVE_UP") % 2)
	var shown := await _wait_until(func() -> bool: return toast.is_visible_in_tree() and toast.text == up, 3.0)
	var icon: GameIcon = hud.get("_toast_icon")
	_check("panel kapanınca \"%s\" bildirimi (kalp)" % up, shown and icon.visible and icon.kind == "love")
	var told := await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_LOVE_2", 4.0)
	_check("Dede göl sevgisini söyler (%s), eylem düğmesi artık AT" % main.get("_hint_shown"),
			told and str(main.call("_action_kind")) != "sell")
	await _shot("04_sevgi_2")
	# 5) Yeni tür kartında "Göle bırak": çapak kovaya girer, kartın ikinci düğmesiyle göle döner.
	await _wait_state(FishingSession.State.IDLE, 2.0)
	var card: FishCard = main.get("card")
	love = save.love
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "bream")
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _finish_fight(Vector2(260, 520), 25.0)
	await _wait_until(func() -> bool: return card.visible, 3.0)
	await _wait(FishCard.MIN_OPEN)
	var side := 0.0
	if card.visible and card.release_button != null:
		var r := card.release_button.get_global_rect()
		side = minf(r.size.x, r.size.y)
	var kept := save.bucket.size() == 1 and str(save.bucket[0]["fish"]) == "bream"
	_check("yeni tür kartında \"%s\" (%.0f birim), balık kovada" % [tr("UI_CARD_RELEASE"), side],
			card.visible and side >= 121.5 and kept)
	await _shot("05_kart_birak")
	if card.visible and card.release_button != null:
		await _tap_control(card.release_button)
	var freed := UiKit.upper(tr("UI_RELEASED") % tr("FISH_bream"))
	var said := await _wait_until(func() -> bool: return toast.is_visible_in_tree() and toast.text == freed, 3.0)
	_check("\"Göle bırak\" → kart kapanır, çapak göle döner (sevgi +1), \"%s\"" % freed,
			not card.visible and save.bucket.is_empty() and save.love == love + 1 and said
			and int((save.records["bream"] as Dictionary).get("released", 0)) == 1)
	await _shot("06_birakildi")
	# 5b) Kartsız kısa yakalama (bilinen tür, rekor değil): balık eldeyken kovaya dokun → panel hemen açılır, olta
	# boşa döner, dokunuş atış olarak saklanmaz.
	await _wait_state(FishingSession.State.IDLE, 3.0)
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "rudd", 5)
	await _tap_world(Vector2(1.0, -1.0))
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _finish_fight(Vector2(260, 520), 25.0)
	await _wait_frames(3)
	var quick := float(main.get("_quick_catch")) >= 0.0 and not card.visible and _state() == FishingSession.State.CAUGHT
	await _tap_control(hud.bucket_button)
	var opened := await _wait_until(func() -> bool: return panel.visible, 1.0)
	_check("kartsız kısa yakalamada kovaya dokun → Kova paneli hemen, olta boşta, atış saklanmadı",
			quick and opened and _state() == FishingSession.State.IDLE and not Dice.is_point(main.get("_pending_cast")))
	if panel.visible:
		await _tap_control(panel.close_button)
	await _check_quick_choice()
	# 6) Saat çipinin hemen altındaki suya dokunmak oyuna geçer (atış ya da suya yürüyüş): "Bugün" paneli
	# açılmaz (dokunma kutusu aşağıya taşmaz; sinekte dere ağzının yukarısı oradaydı). Olta sudayken kovaya
	# dokunmak da oyuna geçer: panel açılmaz, olta geri sarılır.
	await _wait_state(FishingSession.State.IDLE, 3.0)
	var day_panel: DayPanel = main.get("day_panel")
	var chip_box := hud.world_button.hit_rect()
	var below := Vector2(chip_box.get_center().x, chip_box.end.y + 12.0)
	await _tap(below)
	await _wait_frames(2)
	var played := _state() != FishingSession.State.IDLE or _angler().is_walking()
	_check("saat çipinin hemen altındaki suya dokun → panel açılmaz, oyuna geçer (%s, kutu %s)" % [below, chip_box],
			not day_panel.visible and played)
	if _state() == FishingSession.State.CASTING or _state() == FishingSession.State.WAITING:
		await _wait_state(FishingSession.State.WAITING, 3.0)
		await _tap(Vector2(400, 380))
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE and not _angler().is_walking(), 8.0)
	if _angler().pos2().distance_to(Vector2(0.0, 4.0)) > 0.3:
		_angler().place(Vector2(0.0, 4.0))
		_angler().face_now(Vector2(0.0, -1.0))
		(main.get("camera") as FollowCamera).snap(main.call("_focus"))
		await _wait_frames(4)
	await _tap_world(Vector2(0.0, 0.0))
	await _wait_state(FishingSession.State.WAITING, 3.0)
	await _tap_control(hud.bucket_button)
	_check("olta sudayken kovaya dokun → panel yok, geri sarar", not panel.visible
			and _state() == FishingSession.State.RETRIEVING)
	await _wait_state(FishingSession.State.IDLE, 3.0)
	# 7) Dipte çöp: dip kamışıyla tutulan sazanın yanında eski çizme (gölgenin seed'i çöp zarını tutar);
	# eşyanın resmiyle bildirim, sevgi +3, sayaç, kovaya girmez; Dede'nin ilk sözü.
	save.xp = maxi(save.xp, db.rank_xp[3])
	if not "rod_carp_1" in save.owned:
		save.owned.append("rod_carp_1")
	save.technique = "bottom"
	GameState.changed.emit()
	main.call("_on_gear_changed")
	await _wait(1.0)
	var boot_seed := 0
	while Trash.with_catch(rules, boot_seed, "bottom") != "boot":
		boot_seed += 1
	_shadow_seed = boot_seed
	love = save.love
	var bottom := await _bottom_cast(true)
	_shadow_seed = -1
	var boot_text := UiKit.upper(tr("UI_TRASH_FOUND") % [tr("ITEM_boot"), Trash.love_of(rules, "boot")])
	var popped := await _wait_until(func() -> bool: return toast.is_visible_in_tree() and toast.text == boot_text, 8.0)
	var boots := 0
	for entry: Dictionary in save.bucket:
		if str(entry["fish"]) == "boot":
			boots += 1
	_check("dipte balığın yanında eski çizme: \"%s\" (resmiyle), sevgi +%d, kovaya girmez" % [boot_text,
			Trash.love_of(rules, "boot")], bool(bottom["caught"]) and popped and icon.kind == "item:boot"
			and save.love == love + Trash.love_of(rules, "boot") and Trash.found(save, "boot") == 1 and boots == 0)
	await _shot("07_cop")
	var talked := await _wait_until(func() -> bool: return str(main.get("_hint_shown")) == "UI_DEDE_TRASH_boot", 12.0)
	_check("Dede çizmeyi söyler (%s)" % main.get("_hint_shown"), talked)
	await _shot("08_dede_cop")
	await _wait_state(FishingSession.State.IDLE, 4.0)
	# 7b) Göl güzelleşir: sevgi 3'te bitkiler arttı (yine tek ağ), gündüz kelebekler; en yüksek sevgide daha da
	# çiçekli göl ve berrak su, iskelede çizim sınırı.
	var ambient: AmbientParticles = main.get("ambient")
	_check("göl sevgisi 3: bitkiler arttı (%d → %d üçgen), gündüz kelebekler (%s)" % [plants_1, scene.plants_triangles(),
			ambient.kind], scene.love_level() == 3 and scene.plants_triangles() > plants_1 and ambient.kind == "butterflies")
	var old_level := LakeLove.level(rules, save.love)
	save.love = rules.love_levels[rules.love_levels.size() - 1]
	main.call("_after_love", { "old_level": old_level, "new_level": LakeLove.level(rules, save.love) })
	await _wait(1.5)
	var busy_draws := int((await _measure_draws())["draws"])
	# Geçici yazılar (bildirim, Dede'nin sözleri) sönünce ölçülür (gezi botu gibi).
	var hint: Control = hud.get("_hint")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree() and not hint.visible, 25.0)
	await _wait(0.5)
	var love_draws := int((await _measure_draws())["draws"])
	print("ÇİZİM sevgi 10: yazılarla %d, yazısız %d" % [busy_draws, love_draws])
	_check("en yüksek sevgide (seviye %d, %d üçgen bitki) iskelede en çok %d çizim (%d)" % [scene.love_level(),
			scene.plants_triangles(), TOUR_DRAWS, love_draws], scene.love_level() == LakeLove.max_level(rules)
			and love_draws > 0 and love_draws <= TOUR_DRAWS)
	await _shot("08c_sevgi_10")
	# 8) Paneldeki SAT: Nine'nin tezgâhı, dükkân Kova sekmesinde.
	for cm in [18, 21, 24]:
		Records.add(save.records, "rudd", cm, 1, 0)
		Bucket.add(db, save, "rudd", cm, 1)
	GameState.changed.emit()
	await _wait_frames(2)
	await _tap_control(hud.bucket_button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(0.3)
	var shop: ShopPanel = main.get("shop_panel")
	var sell := panel.find_child("Sell", true, false) as Button
	if sell != null:
		await _tap_control(sell)
	var at_shop := await _wait_until(func() -> bool: return shop.visible, 6.0)
	_check("paneldeki SAT → Nine'nin dükkânı Kova sekmesinde (%s)" % shop.current_tab(),
			sell != null and at_shop and not panel.visible and shop.current_tab() == "sell")
	await _wait(0.4)
	await _shot("09_sat")
	shop.close_panel()
	await _wait(0.4)
	_check_buttons()
	_finish_checks()


## Kamışlar ve makaralar (görsel denetim; KONTROL satırları): dükkândaki kamışlar teknik teknik yan yana
## ve adlarıyla, suyun üstünde kameraya dönük (kuşanılan görünüş RodModel.LOOKS); makaralar yakından
## (çıkrık ve sinek makarası); sonra balıkçının elinde kuşanılan kamış ve dipte sehpadaki dip kamışı.
func _play_rods() -> void:
	_use_save(5)
	await _wait(1.0)
	var db := GameState.db
	var save := GameState.save
	var cam: FollowCamera = main.get("camera")
	main.set("bot_camera", true)
	_hide_fingers = true
	var pitch := deg_to_rad(16.0)
	var back := Vector3(sin(FollowCamera.YAW) * cos(pitch), sin(pitch), cos(FollowCamera.YAW) * cos(pitch))
	var right := Vector3(cos(FollowCamera.YAW), 0.0, -sin(FollowCamera.YAW))
	var up := back.cross(right).normalized()
	var center := Vector3(3.0, 1.6, -1.0)
	var groups := [["float", "spin"], ["bottom", "fly"]]
	var index := 1
	for pair: Array in groups:
		var shelf := Node3D.new()
		main.add_child(shelf)
		var ids: Array[String] = []
		for t: String in pair:
			for g in db.rods_of(t):
				ids.append(str(g["id"]))
		for i in ids.size():
			var id := ids[i]
			var look: Dictionary = RodModel.LOOKS[id]
			# Dükkândaki resimler gibi çapraz: kamışlar alt alta, ortaları aynı çizgide.
			var dir := (right * cos(deg_to_rad(28.0)) + up * sin(deg_to_rad(28.0))).normalized()
			var at := center + up * (0.95 - 0.38 * i) - dir * (float(look["length"]) * 0.5)
			_rod_on_shelf(shelf, str(look["technique"]), id, "reel_basic", at, dir, back, "GEAR_" + id)
		cam.pitch = pitch
		cam.zoom = 0.42
		cam.snap(center + right * 0.2 - up * 0.4)
		await _wait_frames(4)
		await _shot("%02d_kamislar_%s" % [index, "_".join(pair)])
		index += 1
		shelf.queue_free()
		await _wait_frames(2)
	# Makaralar yakından: her makara bir spin kamışında (çıkrık), iki sinek kamışında (sinek makarası).
	# Kamışlar kameradan uzağa uzanır: makaralar önde, yan yana.
	var reels := Node3D.new()
	main.add_child(reels)
	var reel_ids: Array[String] = []
	for g in db.gear_in("reel"):
		reel_ids.append(str(g["id"]))
	var away := (-back * cos(deg_to_rad(25.0)) + up * sin(deg_to_rad(25.0))).normalized()
	for i in reel_ids.size():
		var at := center + right * (-1.05 + 0.42 * i) + up * 0.12
		_rod_on_shelf(reels, "spin", "rod_spin_medium", reel_ids[i], at, away, right, "GEAR_" + reel_ids[i], true)
	var side := (right * cos(deg_to_rad(15.0)) + up * sin(deg_to_rad(15.0))).normalized()
	for i in 2:
		var at := center + right * (-0.75 + 0.75 * i) - up * 0.34
		var fly_reel: String = ["reel_smooth", "reel_master"][i]
		_rod_on_shelf(reels, "fly", ["rod_fly_1", "rod_fly_3"][i], fly_reel, at, side, back, "GEAR_" + fly_reel, true)
	cam.zoom = 0.21
	cam.snap(center - up * 0.08)
	await _wait_frames(4)
	await _shot("%02d_makaralar" % index)
	index += 1
	reels.queue_free()
	# Balıkçının elinde kuşanılan kamış ve makara: karbon kamış, altın makara.
	main.set("bot_camera", false)
	_hide_fingers = false
	for id: String in ["rod_float_carbon", "reel_master"]:
		save.owned.append(id)
		Economy.equip(db, save, id)
	main.call("_on_gear_changed")
	await _wait_frames(3)
	var rod: RodModel = _angler().rod
	_check("elde kuşanılan kamış ve makara (%s, %s)" % [rod.gear_id, rod.reel_id],
			rod.gear_id == "rod_float_carbon" and rod.reel_id == "reel_master" and rod.style == "float")
	main.set("bot_camera", true)
	_frame_on(_angler().global_position + Vector3(0.0, 1.0, 0.0), 0.3, deg_to_rad(35.0))
	await _wait_frames(4)
	await _shot("%02d_elde_karbon" % index)
	index += 1
	main.set("bot_camera", false)
	# Dip: üçüncü dip kamışı kuşanılır, sehpadaki kamış o olur (zil ucunda).
	save.xp = maxi(save.xp, db.rank_xp[9])
	for id: String in ["rod_carp_3"]:
		save.owned.append(id)
		Economy.equip(db, save, id, "bottom")
	save.technique = "bottom"
	main.call("_use_technique_gear")
	GameState.changed.emit()
	await _wait_frames(3)
	var stand: RodStand = main.get("stand")
	_check("dipte elde ve sehpada kuşanılan dip kamışı (%s, %s)" % [_angler().rod.gear_id, stand.rod.gear_id],
			_angler().rod.gear_id == "rod_carp_3" and stand.rod.gear_id == "rod_carp_3"
			and stand.find_child("Bell", true, false).get_parent() == stand.rod.tip)
	stand.place(_angler().global_position, _angler().facing, func(_p: Vector2) -> bool: return true)
	stand.show_stand(true)
	main.set("bot_camera", true)
	_frame_on(stand.global_position + Vector3(0.0, 0.45, 0.0), 0.32, deg_to_rad(40.0))
	await _wait_frames(4)
	await _shot("%02d_sehpa_karbon" % index)
	stand.show_stand(false)
	main.set("bot_camera", false)
	var draws := await _measure_draws()
	print("ÇİZİM iskelede %d çizim (kamış 4 ağ)" % int(draws["draws"]))
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Rafta bir kamış: tekniği, kimliği ve makarası; at kökü, dir ucunun yönü, toward kameraya dönük yan
## (sinek makarasının yüzü kameraya bakar). Yanında label anahtarının yazısı.
func _rod_on_shelf(parent: Node3D, technique: String, id: String, reel_id: String, at: Vector3, dir: Vector3,
		toward: Vector3, label_key: String, close: bool = false) -> void:
	var rod := RodModel.new()
	rod.style = technique
	rod.gear_id = id
	rod.reel_id = reel_id
	parent.add_child(rod)
	var z := -dir
	var x := (toward - z * toward.dot(z)).normalized()
	rod.global_transform = Transform3D(Basis(x, z.cross(x), z), at)
	var label := Label3D.new()
	label.text = tr(label_key)
	label.font_size = 36
	# Makara yakın çekiminde yazı küçük ve makaranın altında.
	label.pixel_size = 0.0011 if close else 0.0028
	label.outline_size = 10
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	parent.add_child(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if close else HORIZONTAL_ALIGNMENT_RIGHT
	label.global_position = at - Vector3(0.0, 0.14, 0.0) if close else at - dir * 0.12 - Vector3(0.0, 0.1, 0.0)


## "Nasıl oynanır?" rehberi: ayarlardan girilir, İLERİ ile baştan sona okunur (KONTROL satırları;
## senaryonun anlatımı dosyanın başında).
func _play_guide() -> void:
	_use_save(3)
	var db := GameState.db
	var save := GameState.save
	# Rütbe 3: spin ve tuzak açık; dip, sinek, kayalık burun ve derin orta kilitli.
	save.xp = db.rank_xp[2]
	GameState.changed.emit()
	await _wait(1.0)
	var hud := _hud()
	var settings: SettingsPanel = main.get("settings_panel")
	var guide: GuidePanel = main.get("guide_panel")
	await _tap_control(hud.settings_button)
	await _wait_until(func() -> bool: return settings.visible, 2.0)
	await _wait(0.4)
	_check("ayarlar \"Nasıl oynanır?\" düğmesiyle küçülmeden sığar (%.2f)" % settings.fit_scale(), settings.fit_scale() > 0.999)
	var open := settings.find_child("Guide", true, false) as Button
	_check("ayarlarda \"Nasıl oynanır?\" düğmesi", open != null and open.text == UiKit.upper(tr("UI_GUIDE_OPEN")))
	_check_panel_buttons(settings, "ayarların düğmeleri")
	await _shot("00_ayarlar")
	if open == null:
		_finish_checks()
		return
	await _tap_control(open)
	await _wait_until(func() -> bool: return guide.visible, 2.0)
	await _wait(0.5)
	_check("\"Nasıl oynanır?\" → rehber ilk sayfada, ayarların üstünde", guide.visible and settings.visible
			and guide.current_page() == "basics" and guide.get_index() > settings.get_index())
	var panel: Control = guide.get("_panel")
	var size := panel.size
	var next := guide.find_child("Next", true, false) as Button
	var pages := GuidePages.pages()
	_check("%d sayfa, Buz Gölü'nün sayfası sonda" % pages.size(), pages.size() == GuidePages.PAGES.size()
			and str(pages[pages.size() - 1]["id"]) == "ice")
	for i in pages.size():
		var id := str(pages[i]["id"])
		if i > 0:
			await _tap_control(next)
			await _wait_frames(3)
		await _wait(0.15)
		_check("%d. sayfa (%s): İLERİ ile gelir, küçülmeden sığar (%.2f), boy aynı" % [i + 1, id, guide.fit_scale()],
				guide.current_page() == id and guide.fit_scale() > 0.999 and panel.size.is_equal_approx(size))
		_check_panel_buttons(guide, "%s sayfasının düğmeleri" % id)
		_check_guide_tiles(guide, id)
		await _shot("%02d_%s" % [i + 1, id])
	_check("son sayfada İLERİ pasif", next.disabled)
	# Buz Gölü'nün sayfası: paketsizken her karo kilitli, hapında "Destekçi"; paketle rütbe 3'te rütbe 5'in hapı.
	var ice_locked := func(want: String) -> bool:
		for tile in GuidePages.tiles_of(db, "ice"):
			var node := guide.find_child("Tile_" + str(tile["id"]), true, false)
			if node == null or node.find_child("Lock", true, false) == null:
				return false
			var labels: Array[Node] = node.find_child("Lock", true, false).find_children("*", "Label", true, false)
			if labels.is_empty() or (labels[0] as Label).text != want:
				return false
		return true
	_check("Buz Gölü paketsiz: karoların hapı Destekçi", guide.current_page() == "ice"
			and ice_locked.call(UiKit.upper(tr("UI_GUIDE_SUPPORTER"))))
	StoreRules.grant(save, StoreRules.SUPPORTER)
	guide.refresh()
	await _wait_frames(3)
	_check("Buz Gölü paketle rütbe 3'te: hapı rütbe %d" % IceLake.rank_of(db),
			ice_locked.call(UiKit.upper(tr("UI_SHOP_RANK") % IceLake.rank_of(db))))
	_check_guide_tiles(guide, "ice")
	await _shot("%02d_ice_paketli" % pages.size())
	StoreRules.debug_revoke(save, StoreRules.SUPPORTER)
	guide.refresh()
	await _wait_frames(3)
	await _tap_control(guide.find_child("Page_techniques", true, false) as Control)
	await _wait_frames(3)
	_check("sekmeye dokun → Teknikler", guide.current_page() == "techniques")
	_check("rütbe 3: dip ve sinek kilitli (rütbe hapı), spin ve tuzak açık", _guide_locked(guide, "bottom")
			and _guide_locked(guide, "fly") and not _guide_locked(guide, "spin") and not _guide_locked(guide, "trap"))
	await _tap_control(guide.find_child("Page_zones", true, false) as Control)
	await _wait_frames(3)
	_check("rütbe 3: nilüferli koy açık, kayalık burun ve derin orta kilitli", not _guide_locked(guide, "lily_cove")
			and _guide_locked(guide, "rocky_point") and _guide_locked(guide, "deep_water"))
	await _tap_control(guide.close_button)
	await _wait_frames(3)
	_check("rehber kapanınca ayarlar açık", not guide.visible and settings.visible)
	settings.close_panel()
	await _wait(0.4)
	# Sazlığa geç: Nine uzakta kalsın (çantadan açılan dükkân uzaktan açılır).
	await _guide_travel("reeds")
	# Takım Çantası: "?" → Teknikler; rehber kapanınca çanta açık.
	var bag: TechniquePanel = main.get("technique_panel")
	await _tap_control(hud.technique_button)
	await _wait_until(func() -> bool: return bag.visible, 2.0)
	await _wait(0.4)
	var bag_panel: Control = bag.get("_panel")
	_check("çanta \"?\" ile küçülmeden sığar (%.3f, %s)" % [bag.fit_scale(), str(bag_panel.get_combined_minimum_size())],
			bag.visible and bag.fit_scale() > 0.999)
	_check_panel_buttons(bag, "çantanın düğmeleri")
	var bag_help := bag.find_child("Help", true, false) as Control
	if bag_help != null:
		await _tap_control(bag_help)
		await _wait_until(func() -> bool: return guide.visible, 2.0)
		await _wait(0.4)
	_check("çantada \"?\" → rehber Teknikler sayfasında, çantanın üstünde", bag_help != null and guide.visible
			and bag.visible and guide.current_page() == "techniques")
	await _shot("10_canta_rehber")
	await _tap_control(guide.close_button)
	await _wait_frames(3)
	_check("rehber kapanınca çanta açık", not guide.visible and bag.visible)
	await _shot("11_canta")
	# Uzaktan açılan dükkân (çantada spin "Nine'de"): "?" → Kamış sayfası; rehber kapanınca dükkân açık,
	# dükkân kapanınca Nine susar (yanında değil).
	var shop: ShopPanel = main.get("shop_panel")
	var line := str(main.get("_line"))
	var spin := bag.find_child("Button_spin", true, false) as Control
	if spin != null:
		await _tap_control(spin)
		await _wait_until(func() -> bool: return shop.visible, 2.0)
		await _wait(0.4)
	_check("çantada spin \"Nine'de\" → uzaktan dükkân, Kamış sekmesi", spin != null and shop.visible and shop.is_remote()
			and shop.current_tab() == "rod")
	await _guide_from_shop(shop, guide, "rod", "rods", line)
	shop.close_panel()
	await _wait_frames(3)
	_check("uzaktan dükkân kapanınca Nine susar", str(main.get("_line")) == line)
	await _wait(0.4)
	await _guide_travel("dock_cove")
	# Tezgâhtaki dükkân: Nine'ye dokun; Kamış, Ekstra ve Kova sekmelerinde "?" o sekmenin sayfası; rehber
	# kapanınca dükkân açık, Nine veda etmez (yalnızca dükkân kapanınca).
	await _tap(_screen(_nine().head_point()))
	await _wait_until(func() -> bool: return shop.visible, 2.0)
	await _wait(0.4)
	_check("dükkân \"?\" ile küçülmeden sığar (%.2f)" % shop.fit_scale(), shop.visible and not shop.is_remote()
			and shop.fit_scale() > 0.999)
	_check_panel_buttons(shop, "dükkânın düğmeleri")
	# En geniş başlık: 6 basamaklı para, teknik düğmeleri ve "?" ile dükkân küçülmeden sığar.
	var coins := save.coins
	save.coins = 999_999
	shop.refresh()
	await _wait_frames(3)
	var header := (shop.get("_icon") as Control).get_parent() as Control
	_check("999.999 parayla başlık sığar (%.0f / %.0f), dükkân küçülmez (%.3f)" % [header.get_combined_minimum_size().x,
			header.size.x, shop.fit_scale()], header.get_combined_minimum_size().x <= header.size.x + 0.5
			and shop.fit_scale() > 0.999)
	await _shot("12_dukkan_para")
	save.coins = coins
	shop.refresh()
	await _wait_frames(2)
	line = str(main.get("_line"))
	for pair: Array in [["rod", "rods"], ["extra", "extras"], ["tackle", "tackle"], ["sell", "loop"]]:
		await _tap_control(shop.find_child("Tab_" + str(pair[0]), true, false) as Control)
		await _wait_frames(3)
		await _guide_from_shop(shop, guide, str(pair[0]), str(pair[1]), line)
	shop.close_panel()
	await _wait_frames(3)
	_check("dükkân kapanınca Nine uğurlar", str(main.get("_line")).begins_with("UI_NINE_LINE_"))
	await _wait(0.4)
	# Dede'nin son genel öğüdü rehberi söyler: Dede'ye dokundukça sıradaki öğüt.
	var last := Elder.TIP_KEY % Elder.TIP_COUNT
	for i in Elder.TIP_COUNT + Elder.TECH_TIPS.size() + 1:
		if str(main.get("_hint_shown")) == last:
			break
		await _tap(_screen(_elder().head_point()))
		await _wait(0.3)
	_check("Dede'nin son öğüdü rehberi söyler", str(main.get("_hint_shown")) == last)
	await _shot("13_dede_rehber")
	_finish_checks()


## Haritadaki gibi bir bölgeye geçer (ekran kararır, balıkçı bölgenin atış noktasında).
func _guide_travel(zone: String) -> void:
	var fade: Fade = main.get("fade")
	main.call("_travel", zone)
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	var arrived := await _wait_until(func() -> bool: return not fade.busy() and str(main.get("zone_id")) == zone, 5.0)
	_check("%s bölgesine geçilir" % zone, arrived)
	await _wait(0.8)


## Dükkânın açık sekmesinde "?": rehber o sekmenin sayfasında, dükkânın üstünde açılır; kapanınca
## dükkân açık kalır ve Nine veda etmez (main'in sözü line'da kalır).
func _guide_from_shop(shop: ShopPanel, guide: GuidePanel, tab: String, page_id: String, line: String) -> void:
	var help := shop.find_child("Help", true, false) as Control
	if help == null:
		_check("dükkânda \"?\" düğmesi", false)
		return
	await _tap_control(help)
	await _wait_until(func() -> bool: return guide.visible, 2.0)
	await _wait(0.3)
	_check("dükkânda %s sekmesinde \"?\" → rehber %s sayfasında, dükkânın üstünde" % [tab, page_id], guide.visible
			and shop.visible and shop.current_tab() == tab and guide.current_page() == page_id)
	await _shot("12_dukkan_%s%s" % [tab, "_uzak" if shop.is_remote() else ""])
	await _tap_control(guide.close_button)
	await _wait_frames(3)
	_check("rehber kapanınca dükkân açık (%s), Nine veda etmez" % tab, not guide.visible and shop.visible
			and str(main.get("_line")) == line)


## Rehberin açık sayfasındaki karolar: düzenin boyunda; metin kutusuna, başlık ve alttaki satır karoya
## sığar (uzun yazı karoyu büyütmez, taşar: burada yakalanır).
func _check_guide_tiles(guide: GuidePanel, page_id: String) -> void:
	var layout := str(GuidePages.page(page_id)["layout"])
	var want := GuidePages.tile_size(layout)
	var notes := PackedStringArray()
	var tiles := guide.find_children("Tile_*", "PanelContainer", true, false)
	for node in tiles:
		var tile := node as Control
		if not tile.size.is_equal_approx(want):
			notes.append("%s boyu %s" % [tile.name, str(tile.size)])
		var holder := tile.find_child("Text", true, false) as Control
		var text := holder.get_node("Label") as Label if holder != null else null
		if text == null or text.get_combined_minimum_size().y > holder.size.y + 0.5:
			notes.append("%s metni taşıyor" % tile.name)
		var title := tile.find_child("Title", true, false) as Label
		if title != null:
			var font := title.get_theme_font("font")
			var width := font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, title.get_theme_font_size("font_size")).x
			if width > title.size.x + 0.5:
				notes.append("%s başlığı kısaldı" % tile.name)
		var footer := tile.find_child("Footer", true, false) as Control
		if footer != null and footer.get_combined_minimum_size().x > footer.size.x + 0.5:
			notes.append("%s alt satırı taşıyor" % tile.name)
	var lead: Label = guide.get("_lead")
	if lead.get_theme_font("font").get_string_size(lead.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			lead.get_theme_font_size("font_size")).x > lead.size.x + 0.5:
		notes.append("giriş tek satıra sığmıyor")
	_check("%s karoları (%d) sığar%s" % [page_id, tiles.size(), "" if notes.is_empty() else ": " + ", ".join(notes)],
			notes.is_empty() and tiles.size() == GuidePages.tiles_of(GameState.db, page_id).size())


## Rehberde karonun kilit hapı var mı?
static func _guide_locked(guide: GuidePanel, tile_id: String) -> bool:
	var tile := guide.find_child("Tile_" + tile_id, true, false)
	return tile != null and tile.find_child("Lock", true, false) != null


## KONTROL satırlarını yazar ve çıkar.
func _finish_checks() -> void:
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Bir düğümün altında yazısı bu olan düğme (yoksa null).
static func _button_with_text(root: Node, text: String) -> Button:
	for node in root.find_children("*", "Button", true, false):
		if (node as Button).text == text:
			return node as Button
	return null


## Son karelerin en yüksek çizim ve üçgen sayısı (karenin bütün çizimleri: 3B sahne ve arayüz).
func _measure_draws(frames: int = 10) -> Dictionary:
	var draws := 0
	var primitives := 0
	for i in frames:
		await get_tree().process_frame
		draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		primitives = maxi(primitives, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	return { "draws": draws, "primitives": primitives }


## Haritanın rozetleri büyük (en az 122 birim) ve güvenli alanda mı?
func _check_map_badges(panel: MapPanel) -> void:
	var view := get_viewport().get_visible_rect()
	var inset := UiKit.safe_insets(panel)
	var safe := Rect2(view.position + Vector2(inset.x, inset.y), view.size - Vector2(inset.x + inset.z, inset.y + inset.w))
	var notes := PackedStringArray()
	var count := 0
	for zone in GameState.db.zones_of(str(main.get("spot_id"))):
		var badge := panel.view.badge(str(zone["id"]))
		if badge == null:
			continue
		count += 1
		var r := badge.get_global_rect()
		if minf(r.size.x, r.size.y) < 121.5:
			notes.append("%s küçük %s" % [zone["id"], str(r.size)])
		if not safe.encloses(r):
			notes.append("%s güvenli alan dışında" % zone["id"])
	_check("harita rozetleri büyük ve güvenli alanda (%d)%s" % [count, "" if notes.is_empty() else ": " + ", ".join(notes)],
			notes.is_empty() and count > 0)


## Bir kontrolün ortasına dokunur.
func _tap_control(control: Control) -> void:
	await _tap(control.get_global_rect().get_center())


## Dükkânda bir kartın düğmesine dokunur (which: sıra; -1 sonuncusu, ör. fiyat).
func _tap_card(shop: ShopPanel, id: String, which: int) -> void:
	var card := shop.find_child("Card_" + id, true, false)
	if card == null:
		_results.append("kart yok: " + id)
		return
	var buttons := card.find_children("*", "Button", true, false)
	if buttons.is_empty():
		_results.append("kartta düğme yok: " + id)
		return
	await _tap_control(buttons[which] as Control)


## Gölün bütün balıkları (19; kerevit, Ay Turnası ve Kocabaş dahil; Gölün Bekçisi yalnızca kartıyla: oyunda elde gösterilmez):
## elde (CatchFx) ve kartı. Görsel denetim; oturum kuralları işlemez. --fish=<kimlik> yalnızca o tür.
func _play_fish() -> void:
	_use_save(1)
	main.set("bot_camera", true)
	var db := GameState.db
	var catch_fx: CatchFx = main.get("catch_fx")
	var card: FishCard = main.get("card")
	# Balık portreleri (kart resimleri) açılışta çizilir.
	await _wait(2.0)
	var show: Vector3 = main.call("_show_point")
	var index := 0
	for def in db.fish:
		index += 1
		var id := str(def["id"])
		# --fish=a,b: yalnızca bu türler.
		if not _only_fish.is_empty() and not id in _only_fish.split(","):
			continue
		var percentile := 800000
		var rarity := int(def["rarity"])
		var info := {"fish": id, "size_cm": FishTable.size_cm(def, percentile),
				"stars": FishTable.stars(percentile), "rarity": rarity}
		# Hikâyenin balığı (Gölün Bekçisi, 5 m) oyunda elde gösterilmez: yalnızca kartı. Bölge canavarları elde.
		if not bool(def.get("story", false)) or Bosses.is_boss(id):
			catch_fx.show_catch(def, int(info["size_cm"]), tr("FISH_" + id), UiKit.rarity_color(db, rarity),
					func() -> Vector3: return show, rarity >= Records.CARD_RARITY,
					func() -> Vector3: return _angler().global_position, UiKit.rarity_icon(db, rarity))
			# Oyundaki gösteri kamerası (main: SHOW_ZOOM, odak gösteri noktasının biraz altı).
			_frame_on(show + Vector3(0.0, -0.2, 0.0), float(main.get("SHOW_ZOOM")))
			await _wait(0.7)
			await _shot("%d_%s_elde" % [index, id])
		card.show_catch(db, info, {"new_species": true})
		await _wait(0.5)
		await _shot("%d_%s_kart" % [index, id])
		card.close_card()
		catch_fx.clear()
		await _wait(0.2)
	# Ayarlar paneli (düğme boyları, sığma).
	(main.get("settings_panel") as SettingsPanel).open()
	await _wait(0.5)
	await _shot("99_ayarlar")
	_quit()


## Tanıtım videosu (Dalga 5, v0.6: yuva ve kişilik). Oyun zamanı --fixed-fps ile kare kare akar; bekleyişler oyun
## zamanıyla. Yeni oyun: "Balıkçını seç" ekranında oğlan seçilir, film onunla başlar (birkaç söz, ATLA). Kararmada
## dönen bir oyuncunun kaydı (rütbe 8, 12 tür, göl sevgisi 4, Tekir dört kez beslenmiş, akvaryumun kutusu dolu):
## iskelede yeni bir tür (sudak), kartın kamerasıyla fotoğraf (balık elde, polaroid); Tekir'e dokun: mırlar, Dede
## tanıştırır; Tekir acıkır, kovadaki en ucuz balığı yer ve beşinci beslemede hasır şapka getirir; balıkçıya dokun:
## dolap (hasır şapka, mavi yelek, kırmızı kamış kaplaması; Balıkçı sekmesinde iki balıkçı da kıyafetle); tezgâhtaki tanka
## dokun: akvaryum, TOPLA; tezgâha yürür (Tekir peşinden), kıyafetle yakın çekim; akşam olur, Ayarlar'ın kamerasıyla
## fotoğraf modu: kamera döner, çiçekli çerçeve, deklanşör.
func _play_video() -> void:
	_intro = true
	_use_save(0)
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var hud := _hud()
	var fade: Fade = main.get("fade")
	var story: StoryPanel = main.get("story_panel")
	var wardrobe: WardrobePanel = main.get("wardrobe_panel")
	var card: FishCard = main.get("card")
	var photo: PhotoMode = main.get("photo")
	var settings: SettingsPanel = main.get("settings_panel")
	var aquarium: AquariumPanel = main.get("aquarium_panel")
	var shop: ShopStall = main.get("shop")
	var camera: FollowCamera = main.get("camera")
	var cat: Cat = main.get("cat")
	var angler := _angler()
	var view := get_viewport().get_visible_rect().size
	await _wait(1.6)
	# 1) Yeni oyun: "Balıkçını seç"; oğlan seçilir, film onunla başlar; birkaç söz, ATLA.
	_check("video: yeni oyunda seçim ekranı", wardrobe.visible and wardrobe.is_first())
	await _wait(2.4)
	await _shot("v1_secim")
	await _tap_control(wardrobe.find_child("Button_boy", true, false) as Control)
	await _wait_until(func() -> bool: return story.visible, 2.0)
	_check("video: oğlan seçildi, film başladı", save.character == "boy" and story.visible)
	await _wait_until(func() -> bool: return story.index() >= 1, StoryPanel.LOGO_TIME + 12.0)
	await _wait(2.4)
	await _shot("v2_film")
	await _tap(story.skip_button.get_global_rect().get_center())
	await _wait_until(func() -> bool: return main.get("_film") == null and hud.visible, 6.0)
	await _wait(1.2)
	# Kararmada dönen bir oyuncunun kaydı: oturum yeniden kurulur (rütbe, bölgeler, Tekir, akvaryum hazır).
	var now := GameState.clock.now_unix()
	GameState.clock.fixed_unix = now
	var setup := func() -> void:
		save.catches = 40
		save.xp = db.rank_xp[7]
		save.love = rules.love_levels[3]
		save.coins = 1200
		for f: Array in [["rudd", 26], ["carp", 52], ["perch", 31], ["silverside", 14], ["bream", 40], ["tench", 38],
				["pike", 80], ["chub", 34], ["wels", 150], ["golden_carp", 60], ["crayfish", 11], ["mirror_carp", 55]]:
			Records.add(save.records, str(f[0]), int(f[1]), 3, now)
		for z in db.zones_of(str(main.get("spot_id"))):
			save.flags["visited_" + str(z["id"])] = true
		for phase: String in DayClock.PHASES:
			save.flags["told_time_" + phase] = true
		for kind: String in Weather.KINDS:
			save.flags["told_weather_" + kind] = true
		for level in range(2, LakeLove.max_level(rules) + 1):
			save.flags["told_love_%d" % level] = true
		save.bucket = [{ "fish": "rudd", "size_cm": 22, "stars": 2 }, { "fish": "silverside", "size_cm": 12, "stars": 1 },
				{ "fish": "perch", "size_cm": 28, "stars": 2 }]
		# Tekir dört kez beslenmiş (beşincide hasır şapka: o şapka duyurulmamış); şimdilik tok.
		save.cat_fed = rules.cat_gift_every - 1
		save.cat_meal_at = save.catches
		save.flags.erase(Outfits.FLAG % "hat_straw")
		# Akvaryumun kutusu üç saattir doluyor: üst sınırda.
		save.aquarium_box = 0
		save.aquarium_unix = now - 3 * 3600
		_roomy_bucket()
		main.call("_start_session")
	fade.play(setup)
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy(), 6.0)
	await _wait(1.0)
	_check("video: dönen oyuncu, oğlan, Tekir yanında", save.catches >= 40 and angler.character == "boy"
			and cat.pos2().distance_to(angler.pos2()) < 2.0)
	# 2) Yeni tür (sudak): kart; kartın kamerasıyla fotoğraf (balık elde), polaroid, deklanşör.
	await _wait_state(FishingSession.State.IDLE, 4.0)
	_shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "zander", 600_000)
	await _tap_world(Vector2(1.0, -1.0))
	var bit := await _wait_state(FishingSession.State.BITING, 25.0)
	if bit:
		await _reel_like_player(6, 40.0)
	var carded := await _wait_until(func() -> bool: return card.visible, 6.0)
	_check("video: sudak tutuldu, yeni tür kartı", bit and carded)
	await _wait(2.6)
	await _shot("v3_kart")
	var card_photo := card.find_child("Photo", true, false) as Control
	if card_photo != null and card.visible:
		await _tap_control(card_photo)
	await _wait(1.6)
	_check("video: karttan fotoğraf modu, balık elde", photo.visible and not card.visible)
	# Kamera alçalır ve biraz döner: balıkçı ve balık yandan görünsün.
	var drag_from := view * Vector2(0.5, 0.32)
	_touch(0, drag_from, true)
	await _wait_frames(2)
	for i in 24:
		await _drag(0, drag_from + Vector2(-3.0 * (i + 1), 4.5 * (i + 1)))
		await _wait_frames(1)
	_touch(0, drag_from + Vector2(-72, 108), false)
	await _wait(1.2)
	await _tap_control(photo.find_child("Frame_polaroid", true, false) as Control)
	await _wait(1.6)
	await _shot("v4_polaroid")
	await _press_shutter(photo)
	_check("video: fotoğraf kaydedildi", await _wait_until(func() -> bool: return not photo.last_path.is_empty(), 5.0))
	await _wait(2.2)
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(1.0)
	await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _wait(1.0)
	# 3) Tekir: dokun → mırlar (kalp), Dede tanıştırır; kamera kediye yaklaşır (balıkçı da kadrajda).
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	await _wait(0.2)
	main.set("bot_camera", true)
	_frame_on(cat.global_position.lerp(angler.global_position, 0.3) + Vector3(0.0, 0.3, 0.0), 0.46)
	await _wait(0.7)
	await _shot("v5_tekir")
	await _wait(2.4)
	main.set("bot_camera", false)
	await _wait(1.6)
	# 4) Tekir acıkır (balıklı balon): dokun → en ucuz balığı yer; beşinci besleme: hasır şapka hediye.
	save.cat_meal_at = save.catches - rules.cat_meal_every
	await _wait_until(func() -> bool: return cat.bubble.is_showing() and cat.bubble.kind == SpeechBubble.Kind.FISH,
			5.0)
	await _wait(1.6)
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	var toast: Label = hud.get("_toast")
	var gift_text := UiKit.upper(tr("UI_OUTFIT_GIFT") % tr("OUTFIT_hat_straw"))
	var gifted := await _wait_until(func() -> bool: return toast.visible and toast.text == gift_text, 8.0)
	_check("video: Tekir yedi, hasır şapka hediye", save.cat_fed == rules.cat_gift_every and gifted)
	await _wait(1.0)
	await _shot("v6_hediye")
	await _wait(2.0)
	# 5) Balıkçıya dokun: dolap (Şapka: hasır şapka yeni); hasır şapka, mavi yelek, kırmızı kaplama; Balıkçı sekmesi.
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_until(func() -> bool: return wardrobe.visible, 2.0)
	_check("video: dolap Şapka sekmesinde", wardrobe.visible and wardrobe.current_tab() == "hat")
	await _wait(1.6)
	for pick: Array in [["hat_straw", ""], ["vest_blue", "Tab_vest"], ["rod_red", "Tab_rod"]]:
		if not str(pick[1]).is_empty():
			await _tap_control(wardrobe.find_child(str(pick[1]), true, false) as Control)
			await _wait(1.2)
		await _tap_control(wardrobe.find_child("Item_" + str(pick[0]), true, false) as Control)
		await _wait(1.6)
		if pick[0] == "hat_straw":
			await _shot("v7_dolap")
	_check("video: hasır şapka, mavi yelek, kırmızı kaplama giyildi", Outfits.equipped(db, save, "hat") == "hat_straw"
			and Outfits.equipped(db, save, "vest") == "vest_blue" and Outfits.equipped(db, save, "rod") == "rod_red")
	await _tap_control(wardrobe.find_child("Tab_angler", true, false) as Control)
	await _wait(2.6)
	await _tap(wardrobe.close_button.get_global_rect().get_center())
	await _wait(1.2)
	# 6) İskelenin başından tezgâhtaki tanka dokun: akvaryum, her türün en irisi yüzer; kutu dolu, TOPLA.
	var rect := shop.tank_screen_rect(camera)
	await _tap(rect.get_center())
	_check("video: tanka dokun → akvaryum", await _wait_until(func() -> bool: return aquarium.visible, 2.0))
	await _wait(2.8)
	await _shot("v9_akvaryum")
	var collect := aquarium.find_child("Button_collect", true, false) as Button
	var coins := save.coins
	if collect != null and not collect.disabled:
		await _tap_control(collect)
	await _wait(1.6)
	_check("video: TOPLA → para", save.coins > coins)
	await _tap(aquarium.close_button.get_global_rect().get_center())
	await _wait(1.2)
	# Tezgâha yürür, Tekir peşinden gelir.
	var stall: Vector2 = main.call("_sell_spot")
	await _tap_world(stall)
	await _wait_until(func() -> bool: return not angler.is_walking(), 14.0)
	await _wait(1.0)
	_check("video: tezgâhta, Tekir peşinden geldi", angler.pos2().distance_to(stall) < 1.2
			and cat.pos2().distance_to(angler.pos2()) < 2.0)
	# Yakın çekim: balıkçı kameraya döner; alçak kamerada hasır şapka, mavi yelek ve kırmızı kaplama.
	angler.face(Vector2(sin(FollowCamera.YAW), cos(FollowCamera.YAW)))
	await _wait(0.8)
	main.set("bot_camera", true)
	_frame_on(angler.global_position + Vector3(0.0, 0.8, 0.0), 0.34, deg_to_rad(28.0))
	await _wait(3.0)
	await _shot("v8_kiyafetli")
	main.set("bot_camera", false)
	await _wait(1.4)
	# 7) Akşam: Ayarlar'ın kamerasıyla fotoğraf modu; sürükle → kamera döner, çiçekli çerçeve, deklanşör.
	for i in 2:
		main.call("_debug_time")
		await _wait_frames(2)
	var toast_box: Control = hud.get("_toast_box")
	await _wait_until(func() -> bool: return not toast_box.visible, 8.0)
	await _wait(1.0)
	await _tap_control(hud.settings_button)
	await _wait(0.8)
	await _tap_control(settings.find_child("Photo", true, false) as Control)
	await _wait(1.0)
	_check("video: akşam, fotoğraf modu", photo.visible and DayClock.phase(rules, save.clock_s) == "evening")
	var from := view * Vector2(0.62, 0.45)
	_touch(0, from, true)
	await _wait_frames(2)
	for i in 30:
		await _drag(0, from + Vector2(-9.0 * (i + 1), 2.6 * (i + 1)))
		await _wait_frames(1)
	_touch(0, from + Vector2(-270, 78), false)
	await _wait(1.2)
	await _tap_control(photo.find_child("ZoomIn", true, false) as Control)
	await _wait(1.0)
	await _tap_control(photo.find_child("Frame_flower", true, false) as Control)
	await _wait(1.8)
	await _shot("v10_cicekli")
	var before := photo.last_path
	await _press_shutter(photo)
	_check("video: akşam fotoğrafı kaydedildi", await _wait_until(func() -> bool: return photo.last_path != before, 5.0))
	await _wait(2.4)
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(2.4)
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Tanıtım videosu: deklanşöre basar; botun parmak izi katmanı o an gizlenir (fotoğrafa girmesin: README'deki
## fotoğraf o kayıttan).
func _press_shutter(photo: PhotoMode) -> void:
	_overlay.visible = false
	await _tap_control(photo.find_child("Shutter", true, false) as Control)
	await _wait(0.5)
	_overlay.visible = true


# --- Reels: Instagram reklamının çekimi -------------------------------------------------


## Reels reklamının çekimi (kurgu: tools/reels_ad.py; CLAUDE.md "Reels videosu"). Dönen bir oyuncu
## (rütbe 9, en iyi takımın çoğu, sandal, sazlıkta dolu tuzak); her çekim bir bölgede. Kamerayı bot
## yönetir (_cam_shot): aksiyon ortadaki kare kırpmada kalır. Sözler kurguda yazıyla verilir: ipucu çubuğu
## kırpmaya sığmaz, gizlenir. Nadir balıkları bot sahneler (türü ve boyu); kurallar aynen işler.
## Günlük: REELS SYNC (kayıtta beyaz parlama; satır beyazın çizildiği karede), TAKE, MARK, CUT (kamera sıçraması, kararma),
## PANEL (panelin ekrandaki yeri), TOAST, AIM, END; kare numarası Engine.get_frames_drawn().
func _play_reels() -> void:
	if not _reels_set in ["v04", "v05", "v10"]:
		_check("reels: bilinmeyen çekim takımı %s (v04, v05, v10)" % _reels_set, false)
		for line in _results:
			print("KONTROL ", line)
		_quit()
		return
	var takes := REELS_TAKES
	if _reels_set == "v05":
		takes = REELS_V05_TAKES
		await _reels_setup_v05()
	elif _reels_set == "v10":
		takes = REELS_V10_TAKES
		await _reels_setup_v10()
	else:
		_reels_setup()
	await _wait(1.2)
	# Kurgu aracı kaydın karelerini günlükle bu parlamayla eşler: SYNC beyazın çizildiği karede yazılır.
	var view := get_viewport().get_visible_rect().size
	var flashed := Signal(_overlay, "flashed")
	_overlay.call("flash", 2)
	await flashed
	_reels_log("SYNC", "%d %d" % [int(view.x), int(view.y)])
	# Kurgu aracı --cut all'da bu takımın kesimlerini keser (kurgu listesinde "set").
	_reels_log("SET", _reels_set)
	await _wait(0.4)
	var db := GameState.db
	var save := GameState.save
	var start_rank := Rank.rank(db, save)
	for take in takes:
		if not _reels_only.is_empty() and not take in _reels_only:
			continue
		match take:
			"dock":
				await _reels_dock()
			"gold":
				await _reels_gold()
			"spin":
				await _reels_spin()
			"reeds":
				await _reels_reeds()
			"fly":
				await _reels_fly()
			"legend":
				await _reels_legend()
			"book":
				await _reels_book()
			"dusk":
				await _reels_dusk()
			"lantern":
				await _reels_lantern()
			"moon":
				await _reels_moon()
			"storm":
				await _reels_storm()
			"bottle":
				await _reels_bottle()
			"pieces":
				await _reels_pieces()
			"xmap":
				await _reels_xmap()
			"fog":
				await _reels_fog()
			"keeper":
				await _reels_keeper()
			"cat":
				await _reels_cat()
			"aquarium":
				await _reels_aquarium()
			"photo":
				await _reels_photo()
			"wardrobe":
				await _reels_wardrobe()
			"boss":
				await _reels_boss()
	_set_shot(Callable())
	_check("reels: rütbe değişmedi (%d), kova dolmadı (%d/%d)" % [Rank.rank(db, save), save.bucket.size(),
			Bucket.capacity(db, save)], Rank.rank(db, save) == start_rank and not Bucket.is_full(db, save))
	_reels_log("END", "")
	GameState.clock.fixed_unix = -1
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Reels oyuncusu: rütbe 9 (rütbe 10'a çekimdeki balıklar yetmez), defterde 12 tür, takım (REELS_GEAR),
## Dede'nin ve Nine'nin ilk kez söylenen sözleri, bölge önerileri ve tekniklerin ipuçları çoktan
## görülmüş; sazlıkta oyun kapalıyken dolmuş bir tuzak. Ortam sesi kapalı (kurguda kesintisiz eklenir).
func _reels_setup() -> void:
	_use_save(40)
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	save.coins = 2450
	save.xp = db.rank_xp[8] + 100
	save.settings["perf"] = false
	# Reklamların durumu (bildirim görüldü mü, sayaçlar, oyun süresi) makinenin eski koşularından gelmesin.
	save.settings.erase("ads")
	for f: Array in REELS_RECORDS:
		Records.add(save.records, f[0], f[1], f[2], 0)
	for id: String in REELS_GEAR:
		if not id in save.owned:
			save.owned.append(id)
		Economy.equip(db, save, id)
	for t: String in ContentDB.TECHNIQUES:
		save.flags["told_open_" + t] = true
		save.flags["told_tech_" + t] = true
		save.flags["tech_casts_" + t] = 9
	for key: String in ["told_open_trap", "told_trap_line", "told_trap_first", "told_snag", "told_fly_still"]:
		save.flags[key] = true
	for z in db.zones_of(spot):
		save.flags["visited_" + str(z["id"])] = true
		save.flags[Elder.SUGGEST_FLAG % str(z["id"])] = true
	var reeds := db.zone(spot, "reeds")
	var stand: Vector2 = (reeds["stands"] as Array)[0]
	var clock := GameState.clock
	var t0 := clock.now_unix()
	clock.fixed_unix = t0
	var at := TrapSim.spot_near(db, save, spot, "reeds", stand, Vector2(0.0, -1.0))
	if at != Dice.NO_POINT:
		TrapSim.place(db, save, spot, "reeds", at, t0 - (db.rules.trap_max + 1) * db.rules.trap_fill_s)
		TrapSim.update_all(db.rules, save, t0)
	GameState.changed.emit()
	main.call("_on_gear_changed")
	# Dipteki sehpa yakın çekimini (bir kez, kamera sıçraması) yönetmen yapar.
	_taken["15b_sehpa_yakin"] = true
	_park_fn = _reels_park_point
	_reels_quiet()


## Reels'in ortak kurulumu: ipucu çubuğu, sol üstteki durum hapları (para, kova, rütbe çubuğu) ve üst ortadaki
## saat çipi (Dalga 4) ortadaki kareye taşar, gizlenir; ortam sesi kayda girmez (kurgu kesintisiz ekler; görünüş
## değişince açılanı _process durdurur); oyunun müziği kapalı (Reels'in kendi müziği var: tools/reels_music.py);
## parmağın yeri.
func _reels_quiet() -> void:
	(_hud().get("_hint") as Control).modulate.a = 0.0
	(_hud().get("_status") as Control).modulate.a = 0.0
	_hud().world_chip().modulate.a = 0.0
	for player: AudioStreamPlayer in (Sounds.get("_ambience") as Array):
		player.stop()
	GameState.save.settings["music"] = false
	Sounds.apply_settings()
	var view := get_viewport().get_visible_rect().size
	_finger = Vector2(view.x * 0.5 + 360.0, view.y * 0.7)


## İskele: Nine tezgâhında selam verir, Dede gölün sırrını söyler (yakın çekimler, yavaşça yaklaşan
## kamera); son kartın arka planı için uzaklaşan geniş çekim (balıkçı atar, Dede şamandırayı izler).
func _reels_dock() -> void:
	var nine := _nine()
	var elder := _elder()
	var nine_at := nine.head_point() + Vector3(0.1, -0.35, 0.1)
	_set_shot(func() -> Dictionary: return _frame(nine_at, _ease(0.4, 0.31, 2.6, _shot_t), REELS_CLOSE_PITCH))
	await _reels_go("dock_cove")
	await _reels_technique("float")
	_take("dock")
	await _wait(0.8)
	nine.greet()
	_mark("nine")
	var greeted := nine.bubble.is_showing()
	await _wait(2.0)
	_check("reels: iskele: Nine selam verir", greeted)
	var elder_at := elder.head_point() + Vector3(0.0, -0.3, 0.0)
	_set_shot(func() -> Dictionary: return _frame(elder_at, _ease(0.42, 0.32, 3.0, _shot_t), REELS_CLOSE_PITCH))
	_snap_shot()
	await _wait(0.7)
	# Sıradaki öğüt gölün sırrı (UI_DEDE_TIP_5): Dede'ye gerçek bir dokunuş (iz çizilmez: yakın çekim).
	var tips := Elder.tips(GameState.db, GameState.save)
	main.set("_tip_index", tips.find(Elder.TIP_KEY % 5))
	_hide_fingers = true
	await _tap(_screen(elder.head_point()))
	_hide_fingers = false
	_mark("dede")
	_check("reels: iskele: Dede gölün sırrını söyler", str(main.get("_hint_shown")) == Elder.TIP_KEY % 5
			and elder.bubble.is_showing())
	await _wait(2.6)
	# Uzaklaşan geniş çekim: balıkçı atar; gölgeler uzakta (balık gelmez, "Kaçırdın" çıkmaz).
	var up := FollowCamera.screen_up()
	var wide := _angler().global_position.lerp(elder.global_position, 0.5) + Vector3(up.x, 0.0, up.y) * 1.5
	_set_shot(func() -> Dictionary: return _frame(wide, _ease(0.85, 1.5, 5.5, _shot_t), deg_to_rad(52.0)))
	_snap_shot()
	_mark("outro")
	_park_all()
	var spot := _reels_spot(5.0, 0.0)
	await _wait(0.8)
	_hide_fingers = true
	if not spot.is_empty():
		await _tap_world(spot[0])
	await _wait(5.2)
	if _session().line_out():
		await _tap(_finger)
	_hide_fingers = false
	await _wait_state(FishingSession.State.IDLE, 4.0)


## Nilüferli koy: Destansı altın sazan şamandıraya süzülür (yaklaşan kamera), dalar, bir vuruş sonra
## VUR, çekişme (kamera geri çekilir); elde mor ışık sütunu, kart.
func _reels_gold() -> void:
	_set_shot(func() -> Dictionary: return _game_frame(0.9))
	await _reels_go("lily_cove")
	await _reels_technique("float")
	_take("gold")
	await _wait(0.6)
	# Koy küçük: nilüfersiz su (kıyıdan 3,2 m'den uzak) dar. Şamandıra en açık yere, balık oraya en
	# nilüfersiz yoldan gelir (nilüfer gölgenin üstünde çizilir).
	var spot := _reels_spot(5.0, 0.0, 3.8)
	if spot.is_empty():
		_check("reels: nilüferli koy: atılacak su", false)
		return
	var land: Vector2 = spot[0]
	var from := _reels_open_path(land, 2.6)
	var fish := _shadow_at(from, land - from, "golden_carp", 800000)
	await _tap_world(land)
	if fish == null or not await _wait_state(FishingSession.State.WAITING, 3.0):
		_check("reels: nilüferli koy: atış", false)
		return
	_set_shot(func() -> Dictionary:
		if _state() in [FishingSession.State.WAITING, FishingSession.State.NIBBLING, FishingSession.State.BITING]:
			var b := _session().bobber
			var near := Vector3(b.x, 0.0, b.y).lerp(Vector3(fish.pos.x, 0.0, fish.pos.y), 0.3)
			return _frame(near, _ease(0.9, 0.5, 4.5, _shot_t), float(main.get("LINE_PITCH")))
		return _game_frame(0.88))
	var caught := await _reels_bite("altın sazan", 6)
	var shown := await _reels_show("altın sazan", 2.2)
	_check("reels: nilüferli koy: altın sazan tutulur, ışık sütunu ve kart", caught and shown
			and str(_session().last_catch.get("fish", "")) == "golden_carp")


## Kayalık burun: spinle turna (yem gelir, turna peşine düşer, dur-kalk, saldırı), kartı.
func _reels_spin() -> void:
	_set_shot(func() -> Dictionary: return _game_frame(0.85))
	await _reels_go("rocky_point")
	await _reels_technique("spin")
	_take("spin")
	await _wait(0.6)
	var spot := _reels_spot(5.6, 0.0)
	if spot.is_empty():
		_check("reels: kayalık burun: atılacak su", false)
		return
	var dir: Vector2 = spot[1]
	# Yem gelirken kamera yemle turnaya yakın (turna peşinde, dur-kalk, saldırı); çekişmede geri çekilir.
	_set_shot(func() -> Dictionary:
		if _state() in [FishingSession.State.WAITING, FishingSession.State.FOLLOWING, FishingSession.State.BITING]:
			var lure := _session().bobber
			return _frame(_angler().global_position.lerp(Vector3(lure.x, 0.0, lure.y), 0.62), 0.6,
					float(main.get("LINE_PITCH")))
		return _game_frame(0.82))
	var out := await _spin_cast(_session().angler + dir * 2.8, spot[0], "pike", dir, _finger)
	_check("reels: kayalık burun: spinle turna tutulur (%s)" % out["strike"], bool(out["followed"])
			and bool(out["caught"]) and str(_session().last_catch.get("fish", "")) == "pike")


## Sazlık: dolu tuzak (4/4, nabız gibi atan yeşil rozet) toplanır; dip: sehpa yakın çekim, zil tek tük
## (koklama), sonra durmadan (koşu): bir vuruş sonra VUR, aynalı sazan.
func _reels_reeds() -> void:
	var db := GameState.db
	var save := GameState.save
	var traps: TrapMarkers = main.get("traps")
	var catch_fx: CatchFx = main.get("catch_fx")
	var trap_id := int(save.traps[0]["id"]) if not save.traps.is_empty() else -1
	var at := traps.mark_point(trap_id) if trap_id >= 0 and traps.has_mark(trap_id) else Vector3.INF
	_set_shot(func() -> Dictionary:
		if catch_fx.is_showing() or not at.is_finite():
			return _game_frame(0.85)
		return _frame(_angler().global_position.lerp(at, 0.7), _ease(0.74, 0.64, 2.2, _shot_t), FollowCamera.PITCH))
	await _reels_go("reeds")
	await _reels_technique("float")
	_take("trap")
	if not at.is_finite():
		_check("reels: sazlık: dolu tuzak", false)
	else:
		var full := traps.shown_count(trap_id) == db.rules.trap_max
		await _wait(1.8)
		_aim("trap.full", at)
		_mark("tap")
		await _tap(_screen(at))
		await _wait(2.6)
		var kept := save.bucket.filter(func(b: Dictionary) -> bool: return str(b["fish"]) == "crayfish").size()
		_check("reels: sazlık: dolu tuzak (%s) toplanır, kerevit ×%d kovada" % [full, kept], full
				and kept == db.rules.trap_max)
	await _reels_technique("bottom")
	_take("dip")
	var stand: RodStand = main.get("stand")
	var card: FishCard = main.get("card")
	_set_shot(func() -> Dictionary:
		if stand.visible and _state() in [FishingSession.State.WAITING, FishingSession.State.NIBBLING,
				FishingSession.State.BITING]:
			# Sehpa, yatan kamış ve ucundaki zil (balıkçının şapkası kadrajın kenarında).
			return _frame(stand.global_position.lerp(stand.tip_point(), 0.45) + Vector3(0.0, 0.2, 0.0), 0.5,
					deg_to_rad(48.0))
		return _game_frame(0.9))
	await _wait(0.6)
	var out := await _bottom_cast(true, "mirror_carp", _finger, 15)
	_check("reels: sazlık: dipte zil tek tük, sonra durmadan; aynalı sazan tutulur", bool(out["sniffed"])
			and bool(out["ran"]) and bool(out["caught"]))
	if await _wait_until(func() -> bool: return card.visible, 3.0):
		await _wait(1.4)
		if card.visible and card.ok_button != null:
			await _tap(card.ok_button.get_global_rect().get_center())
	await _wait_state(FishingSession.State.IDLE, 5.0)


## Dere ağzı: sinek akıntıda süzülür, alabalık altına gelir, halka: VUR, sudan sıçrar; sonra şamandıra
## (sinek derin ortada avlanılmaz).
func _reels_fly() -> void:
	var bobber: Bobber = main.get("bobber")
	# Sinek ve altına gelen alabalık yakından; takılınca ilk sıçrayış da (çekişmenin ilk 1,4 sn'si) yakın.
	_set_shot(func() -> Dictionary:
		var state := _state()
		var session := _session()
		if bobber.visible and state in [FishingSession.State.WAITING, FishingSession.State.NIBBLING,
				FishingSession.State.BITING]:
			var f := session.bobber
			return _frame(_angler().global_position.lerp(Vector3(f.x, 0.0, f.y), 0.85),
					0.62 if state == FishingSession.State.WAITING else 0.52, float(main.get("LINE_PITCH")))
		if state == FishingSession.State.FIGHTING and _state_t < 1.4:
			var p := session.fight_point()
			return _frame(_angler().global_position.lerp(Vector3(p.x, 0.0, p.y), 0.75), 0.6, float(main.get("LINE_PITCH")))
		return _game_frame(0.82))
	await _reels_go("stream_mouth")
	await _reels_technique("fly")
	_take("fly")
	await _wait(0.6)
	var out := await _fly_cast("trout", true, _finger)
	# Halka (rise) Dede'nin ipucuyla denetlenir; ipuçları bu kayıtta susturuldu: halkayı işaret (fly.biting) gösterir.
	_check("reels: dere ağzı: sinekle alabalık, halka, sudan sıçrar", bool(out["under"]) and _marks.has("fly.biting")
			and bool(out["hooked"]) and bool(out["jumped"]) and bool(out["caught"]))
	await _reels_technique("float")


## Haritadan sandalla derin ortaya; efsanevi mersin: altın izli gölge şamandıraya yüzer, balıkçıya 9 m
## kalınca Dede haber verir; çekişmede geç bırakılınca kırmızı ("BIRAK!"); elde altın ışık sütunu, kart,
## "Göle bırak" ve bildirim.
func _reels_legend() -> void:
	await _reels_technique("float")
	_set_shot(func() -> Dictionary: return _game_frame(1.0))
	await _wait_state(FishingSession.State.IDLE, 5.0)
	_take("map")
	var panel: MapPanel = main.get("map_panel")
	var fade: Fade = main.get("fade")
	await _tap_control(_hud().map_button)
	if not await _wait_until(func() -> bool: return panel.visible, 2.0):
		_check("reels: harita açılır", false)
		return
	await _wait(0.4)
	_panel_log("map", panel.get("_panel"))
	_mark("open")
	await _wait(1.2)
	_mark("tap")
	await _tap_zone(panel, "deep_water")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	_take("legend")
	_check("reels: haritadan sandalla derin ortaya", bool(main.get("in_boat")))
	await _wait(1.4)
	var spot := _reels_spot(5.5, 5.1)
	if spot.is_empty():
		_check("reels: derin orta: atılacak su", false)
		return
	var land: Vector2 = spot[0]
	var dir: Vector2 = spot[1]
	_park_all()
	await _tap_world(land)
	if not await _wait_state(FishingSession.State.WAITING, 3.0):
		_check("reels: derin orta: atış", false)
		return
	await _wait(0.5)
	# Mersin balıkçıdan 10,6 m uzakta, şamandıranın ötesinde; şamandıraya yüzer, 3 m kalınca fark eder.
	var fish := _shadow_at(_session().angler + dir * 10.6, -dir, "sturgeon", 750000)
	if fish == null:
		_check("reels: derin orta: mersin", false)
		return
	fish.mode = FishShadow.Mode.WANDER
	fish.target = land
	fish.speed = 0.5
	_set_shot(func() -> Dictionary:
		if _state() in [FishingSession.State.WAITING, FishingSession.State.NIBBLING, FishingSession.State.BITING]:
			var b := _session().bobber
			var near := Vector3(b.x, 0.0, b.y).lerp(Vector3(fish.pos.x, 0.0, fish.pos.y), 0.45)
			return _frame(near, _ease(0.95, 0.62, 6.0, _shot_t), float(main.get("LINE_PITCH")))
		return _game_frame(0.85))
	var sim := _session().sim
	var noticed := await _wait_until(func() -> bool: return (main.get("_announced") as Dictionary).has(fish.id), 10.0)
	_check("reels: derin orta: efsanevi gölge, Dede haber verir", noticed
			and str(main.get("_hint_shown")) == "UI_DEDE_LEGEND_NEAR")
	await _wait_until(func() -> bool: return sim.approacher == fish, 10.0)
	var caught := await _reels_bite("mersin", REELS_LEGEND_REACTION)
	var red := int(_marks.get("legend.red", 0))
	_check("reels: derin orta: mersin tutulur (kırmızı %d kez)" % red, caught and red > 0
			and str(_session().last_catch.get("fish", "")) == "sturgeon")
	var shown := await _reels_show("mersin", 2.4)
	await _wait(1.6)
	var told := UiKit.upper(tr("UI_RELEASED") % tr("FISH_sturgeon"))
	_check("reels: mersin göle bırakılır (kart, bildirim)", shown and told in _toasts)


## Balık Defteri: ilk sayfa (12 tür), ikinci sayfa (altın sazan ve mersin, yayın ve dere alabalığı silüet).
func _reels_book() -> void:
	await _wait_state(FishingSession.State.IDLE, 5.0)
	_take("book")
	var book: BookPanel = main.get("book_panel")
	await _tap_control(_hud().book_button)
	if not await _wait_until(func() -> bool: return book.visible, 2.0):
		_check("reels: defter açılır", false)
		return
	await _wait(0.4)
	_panel_log("book", book.get("_panel"))
	_panel_log("book_grid", book.get("_grid"))
	_mark("open")
	await _wait(1.8)
	var pager: HBoxContainer = book.get("_pager")
	if pager.get_child_count() > 1:
		_mark("page2")
		await _tap_control(pager.get_child(1) as Control)
	await _wait(1.8)
	_check("reels: defter açılır, iki sayfa (%d tür)" % Records.species_count(GameState.save.records),
			pager.get_child_count() > 1)
	await _tap(book.close_button.get_global_rect().get_center())
	await _wait(0.6)


# --- Reels v0.5: Gölün Sırrı ve Gece (Dalga 4) ------------------------------------------

## Reels v0.5 oyuncusu (--reels-set=v05): reels'teki dönen oyuncu (rütbe 9, takım, sandal); defterde Ay Turnası
## ve Kocabaş yok (yeni tür kartları), göl sevgisi 6 (iki efsane bırakılınca seviye atlamaz: 180 + 2 × 40 < 270),
## Nine'nin feneri çoktan verilmiş, Dede'nin vakit, hava ve sevgi sözleri söylenmiş. Öğle; saat donuk (gün
## batımında bot ilerletir). Ortadaki kareye taşan arayüz reels'teki gibi gizli, bildirimler de (yazılar kurguda).
func _reels_setup_v05() -> void:
	_use_save(60)
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	save.coins = 2450
	save.xp = db.rank_xp[8] + 100
	save.love = rules.love_levels[Secret.DOUGH_LOVE - 1]
	for id: String in REELS_GEAR:
		if not id in save.owned:
			save.owned.append(id)
		Economy.equip(db, save, id)
	for t: String in ContentDB.TECHNIQUES:
		save.flags["told_open_" + t] = true
		save.flags["told_tech_" + t] = true
		save.flags["tech_casts_" + t] = 9
	for key: String in ["told_open_trap", "told_trap_line", "told_trap_first", "told_snag", "told_fly_still",
			str(main.get("LANTERN_FLAG")), str(main.get("LANTERN_TOLD")), "told_weather_storm"]:
		save.flags[key] = true
	for z in db.zones_of(spot):
		save.flags["visited_" + str(z["id"])] = true
		save.flags[Elder.SUGGEST_FLAG % str(z["id"])] = true
	for phase: String in DayClock.PHASES:
		save.flags["told_time_" + phase] = true
	for kind: String in Weather.KINDS:
		save.flags["told_weather_" + kind] = true
	for level in range(2, LakeLove.max_level(rules) + 1):
		save.flags["told_love_%d" % level] = true
	save.clock_s = rules.phase_s + REELS_DUSK_FROM
	main.call("_start_session")
	main.call("_on_gear_changed")
	await _wait_frames(2)
	_park_fn = _reels_park_point
	_reels_quiet()
	# Bildirimler kayıtta görünmez (hikâyeyi kurgunun yazıları anlatır); kurgu aracı onları parçalara saymaz.
	var toast_box: Control = _hud().get("_toast_box")
	(toast_box.get_parent() as Control).modulate.a = 0.0
	_reels_log("HIDE", "toasts")


## İskele, öğleden geceye: geniş çekim, kamera yavaşça yaklaşır; saat hızla akar (öğleden akşama, akşamdan geceye;
## karışımlar REELS_DUSK_STEP'le): ışık ısınır, gölgeler uzar, kararır; lambalar ve Nine'nin feneri yanar,
## ateşböcekleri çıkar.
func _reels_dusk() -> void:
	var rules := GameState.db.rules
	var save := GameState.save
	var clock: WorldClock = main.get("world_clock")
	var scene: LakeScene = main.get("scene")
	var up := FollowCamera.screen_up()
	var at := _angler().global_position.lerp(_elder().global_position, 0.35) + Vector3(up.x, 0.0, up.y) * 1.6
	_set_shot(func() -> Dictionary: return _frame(at, _ease(1.3, 0.95, 7.0, _shot_t), deg_to_rad(50.0)))
	await _reels_go("dock_cove")
	await _reels_technique("float")
	_park_all()
	# v1.0: gündüz çekimleri sabahtaydı; gün batımı öğleden başlar (çekimden önce, ışık hemen).
	if save.clock_s < rules.phase_s + REELS_DUSK_FROM:
		save.clock_s = rules.phase_s + REELS_DUSK_FROM
		clock.refresh(save)
		scene.set_look(main.call("_current_look"), true)
		await _wait(0.6)
	_take("dusk")
	_mark("start")
	await _wait(1.4)
	_mark("fall")
	var phase_s := rules.phase_s
	# Öğlenin son dakikası, akşamın son dakikası (arası sabit akşam ışığı: atlanır), gecenin başı.
	for leg: Vector2i in [Vector2i(phase_s + REELS_DUSK_FROM, 2 * phase_s), Vector2i(3 * phase_s - 60,
			3 * phase_s + REELS_NIGHT_AT)]:
		var now := float(maxi(leg.x, save.clock_s))
		while now < leg.y:
			now = minf(float(leg.y), now + REELS_DUSK_STEP)
			save.clock_s = int(now)
			clock.refresh(save)
			await get_tree().process_frame
		if leg.y == 2 * phase_s:
			_mark("evening")
	_mark("night")
	await _wait(2.4)
	var lamps := float(scene.look().get("lamps", 0.0))
	_check("reels: gün batımı: gece oldu, lambalar yanar (%.2f)" % lamps, DayClock.phase(rules, save.clock_s) == "night"
			and lamps > 0.5)


## İskele, gece: fenerin ışığında balıkçı ve Dede yakından, ateşböcekleri; balıkçı karanlık suya atar, sonra sarar.
func _reels_lantern() -> void:
	var mid := _angler().global_position.lerp(_elder().global_position, 0.5) + Vector3(0.0, 0.3, 0.0)
	_set_shot(func() -> Dictionary: return _frame(mid, _ease(0.66, 0.52, 5.0, _shot_t), deg_to_rad(44.0)))
	_snap_shot()
	_take("lantern")
	_mark("start")
	await _wait(1.6)
	_hide_fingers = true
	await _reels_cast(3.5)
	_hide_fingers = false
	await _wait(3.2)
	if _session().line_out():
		_hide_fingers = true
		await _tap(_finger)
		_hide_fingers = false
	await _wait_state(FishingSession.State.IDLE, 4.0)
	_check("reels: fenerli gece: ateşböcekleri", (main.get("ambient") as AmbientParticles).kind == "fireflies")


## Nilüferli koy, gece: Ay Turnası'nın (Efsanevi, yalnızca gece) parlayan izli gölgesi şamandıraya süzülür
## (yaklaşan kamera), dalar, VUR; çekişmede sudan sıçrar; elde altın ışık sütunu, kart ("Göle bırak").
func _reels_moon() -> void:
	# Fener yalnızca fener çekiminde yanar: 6 m'lik ışığı yakın çekimleri gündüz gibi gösterir, gecenin gizemi
	# (parlayan gölgeler, şişe, Bekçi) karanlıkta okunur. Saat donuk: vakit değişmez, fener geri verilmez.
	GameState.save.flags[str(main.get("LANTERN_FLAG"))] = false
	_set_shot(func() -> Dictionary: return _game_frame(0.9))
	await _reels_go("lily_cove")
	await _reels_technique("float")
	_take("moon")
	await _wait(0.6)
	var spot := _reels_spot(5.0, 0.0, 3.8)
	if spot.is_empty():
		_check("reels: nilüferli koy: atılacak su", false)
		return
	var land: Vector2 = spot[0]
	var from := _reels_open_path(land, 3.0)
	var fish := _shadow_at(from, land - from, "moon_pike", REELS_LEGEND_PERCENTILE)
	await _tap_world(land)
	if fish == null or not await _wait_state(FishingSession.State.WAITING, 3.0):
		_check("reels: nilüferli koy: atış", false)
		return
	_set_shot(func() -> Dictionary:
		if _state() in [FishingSession.State.WAITING, FishingSession.State.NIBBLING, FishingSession.State.BITING]:
			var b := _session().bobber
			var near := Vector3(b.x, 0.0, b.y).lerp(Vector3(fish.pos.x, 0.0, fish.pos.y), 0.35)
			return _frame(near, _ease(0.9, 0.55, 4.5, _shot_t), float(main.get("LINE_PITCH")))
		return _game_frame(0.88))
	var caught := await _reels_bite("ay turnası", REELS_MOON_REACTION)
	var shown := await _reels_show("ay turnası", 2.4)
	_check("reels: nilüferli koy, gece: Ay Turnası tutulur, sudan sıçrar (%d), ışık sütunu ve kart" % int(_marks.get(
			"moon.jump", 0)), caught and shown and _marks.has("moon.jump")
			and str(_session().last_catch.get("fish", "")) == "moon_pike")


## Derin orta, fırtınalı gece (yağmurlu gece; hava kararmada döner): şimşek, yağmur; dipte Kocabaş'ın (Efsanevi,
## yalnızca fırtınada) dev gölgesi kurşuna süzülür (şimşek), koklar (zil tek tük), koşar (zil durmadan, sehpa
## yakından): VUR, ağır çekişme; elde, kart.
func _reels_storm() -> void:
	var save := GameState.save
	var fade: Fade = main.get("fade")
	var stand: RodStand = main.get("stand")
	await _reels_technique("bottom")
	_set_shot(func() -> Dictionary: return _game_frame(1.0))
	main.call("_go_boat", 1)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return bool(main.get("in_boat")), 3.0)
	_reels_weather("rain")
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	_take("storm")
	_mark("start")
	_park_all()
	await _wait(0.4)
	await _reels_lightning()
	await _wait(1.2)
	await _reels_cast(5.0)
	if not await _wait_state(FishingSession.State.WAITING, 4.0):
		_check("reels: fırtına: dip atışı", false)
		return
	await _wait(1.0)
	var lead := _session().bobber
	# Kurşun menzilin sonunda, bölgenin suyunun kenarına yakın düşer: dev gölge kıyıdan en uzak yoldan gelir.
	var start := _reels_open_path(lead, 6.0)
	var fish := _shadow_at(start, lead - start, "kocabas", REELS_LEGEND_PERCENTILE)
	if fish == null:
		_check("reels: fırtına: Kocabaş", false)
		return
	fish.mode = FishShadow.Mode.WANDER
	fish.target = lead
	fish.speed = 0.45
	_set_shot(func() -> Dictionary:
		var state := _state()
		if state == FishingSession.State.BITING and stand.visible:
			return _frame(stand.global_position.lerp(stand.tip_point(), 0.45) + Vector3(0.0, 0.2, 0.0), 0.55,
					deg_to_rad(48.0))
		if state in [FishingSession.State.WAITING, FishingSession.State.NIBBLING]:
			var b := _session().bobber
			var near := Vector3(b.x, 0.0, b.y).lerp(Vector3(fish.pos.x, 0.0, fish.pos.y), 0.4)
			return _frame(near, _ease(1.0, 0.72, 5.0, _shot_t), float(main.get("LINE_PITCH")))
		return _game_frame(0.9))
	# Dev gölge belirdiği an kadrajda (Dede'nin efsane haberi aynı karede): kamera ona keser, sonra yavaşça yaklaşır.
	_snap_shot()
	_mark("swim")
	await _wait_until(func() -> bool: return fish.pos.distance_to(lead) < 3.2, 12.0)
	await _reels_lightning()
	if not await _wait_state(FishingSession.State.NIBBLING, 20.0):
		_check("reels: fırtına: Kocabaş koklamadı", false)
		return
	if not await _wait_state(FishingSession.State.BITING, 15.0):
		_check("reels: fırtına: Kocabaş koşmadı", false)
		return
	_snap_shot()
	await _wait_frames(24)
	_touch(1, _finger, true)
	await _wait_frames(2)
	_touch(1, _finger, false)
	await _wait_frames(1)
	if _state() == FishingSession.State.FIGHTING:
		await _reels_lightning()
		await _reel_like_player(REELS_LEGEND_REACTION, 60.0, _finger)
	var caught := _state() == FishingSession.State.CAUGHT
	var shown := caught and await _reels_show("kocabaş", 2.0)
	_check("reels: fırtına: Kocabaş koklar, koşar, tutulur (şimşek %d)" % int(_marks.get("storm.flash", 0)), caught
			and shown and str(_session().last_catch.get("fish", "")) == "kocabas" and int(_marks.get("storm.flash", 0)) >= 2)
	await _wait_state(FishingSession.State.IDLE, 5.0)


## Sazlık, sisli gece (hava kararmada döner): suda parlayan şişe (Gölün Sırrı'nın ilk mektubu); dokununca kalkar,
## mektup açılır, okunur, kapanır.
func _reels_bottle() -> void:
	var save := GameState.save
	var bottle: BottleMarker = main.get("bottle")
	var letters: LetterPanel = main.get("letter_panel")
	var fade: Fade = main.get("fade")
	await _reels_technique("float")
	# Şişe (mektup 1, sazlık) burada belirir: bildirimi gizli, Dede'nin sözü gizli çubukta.
	save.letter_at = save.catches - Secret.LETTER_GAP
	main.call("_sync_bottle")
	_set_shot(func() -> Dictionary:
		if bottle.visible and not letters.visible:
			return _frame(_angler().global_position.lerp(bottle.point(), 0.6), _ease(0.78, 0.58, 4.0, _shot_t),
					deg_to_rad(46.0))
		return _game_frame(0.85))
	main.call("_travel", "reeds")
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not bool(main.get("in_boat")), 3.0)
	_reels_weather("fog")
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	_take("bottle")
	_mark("start")
	_check("reels: sisli gece, sazlıkta şişe", bottle.visible and Weather.at(GameState.db.rules, save) == "fog")
	await _wait(2.2)
	_aim(_mark_tag + ".bottle", bottle.point())
	_mark("tap")
	await _tap_bottle(bottle)
	if not await _wait_until(func() -> bool: return letters.visible, 6.0):
		_check("reels: şişe: mektup açılmadı", false)
		return
	await _wait(0.4)
	_panel_log("letter", letters.get("_panel"))
	_mark("letter")
	await _wait(3.6)
	await _tap_control(letters.close_button)
	await _wait(1.0)
	_check("reels: şişeden mektup 1", save.letters == 1)


## Defterde Gölün Sırrı: haritanın dört parçası birer birer yerine oturur (kâğıt sesi); dördüncüsüyle X belirir.
func _reels_pieces() -> void:
	var save := GameState.save
	var book: BookPanel = main.get("book_panel")
	save.letters = maxi(save.letters, 1)
	save.map_pieces = 0
	_take("pieces")
	book.open_secret()
	if not await _wait_until(func() -> bool: return book.visible, 2.0):
		_check("reels: defter (Gölün Sırrı) açılmadı", false)
		return
	await _wait(0.5)
	var map := book.find_child("Map", true, false) as SecretMap
	_panel_log("pieces", map.get_parent().get_parent() as Control)
	_panel_log("secret_book", book.get("_panel"))
	_mark("open")
	await _wait(1.0)
	for k in range(1, SaveData.MAX_MAP_PIECES + 1):
		save.map_pieces = k
		book.refresh()
		var last := k == SaveData.MAX_MAP_PIECES
		Sounds.play("sting" if last else "paper")
		_mark("p%d" % k)
		await _wait(2.6 if last else 0.75)
	_check("reels: haritanın dört parçası, X", map.pieces == SaveData.MAX_MAP_PIECES)
	book.close_panel()
	await _wait(0.6)


## Harita: derin ortanın ilk şamandırasında X; derin ortaya dokununca sandalla X'e (kararma).
func _reels_xmap() -> void:
	var panel: MapPanel = main.get("map_panel")
	var fade: Fade = main.get("fade")
	_set_shot(func() -> Dictionary: return _game_frame(1.0))
	_take("xmap")
	await _tap_control(_hud().map_button)
	if not await _wait_until(func() -> bool: return panel.visible, 2.0):
		_check("reels: harita açılmadı", false)
		return
	await _wait(0.4)
	_panel_log("xmap", panel.get("_panel"))
	_mark("open")
	await _wait(1.6)
	_mark("tap")
	await _tap_zone(panel, "deep_water")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	_check("reels: haritadan sandalla X'e", bool(main.get("in_boat")) and int(main.get("_buoy")) == Secret.KEEPER_BUOY)


## X'te, sisli gece: final hazır (6 mektup, 4 parça, altın hamur: Bekçi'nin gecesi); dev turkuaz bir gölge sandalın
## yanından geçer ve dalar (yalnızca görünüş).
func _reels_fog() -> void:
	var save := GameState.save
	save.letters = Secret.LETTERS.size()
	save.letter_at = save.catches
	save.map_pieces = SaveData.MAX_MAP_PIECES
	save.flags[Secret.DOUGH_FLAG] = true
	Bosses.debug_catch_all(GameState.db, save)
	# Gölün Bekçisi en iyi dip takımını ister (yapı 4, fight.gear): yoksa "Çok iri!", hemen kopar, dalış görünmez.
	var db := GameState.db
	for id: String in ["rod_carp_3", "reel_master", "line_braid_pro"]:
		if not id in save.owned:
			save.owned.append(id)
		Economy.equip(db, save, id, "bottom")
	GameState.changed.emit()
	main.call("_on_gear_changed")
	(main.get("world_clock") as WorldClock).refresh(save)
	await _reels_technique("bottom")
	_check("reels: X: Bekçi'nin istediği takım kuşanıldı", ReelModel.missing_gear(
			db.fish_by_id(Secret.KEEPER_ID)["fight"], _session().gear).is_empty())
	_park_all()
	var boat := _angler().pos2()
	_set_shot(func() -> Dictionary: return _frame(Vector3(boat.x, 0.0, boat.y), _ease(1.2, 1.05, 6.0, _shot_t),
			deg_to_rad(56.0)))
	_snap_shot()
	_take("fog")
	_check("reels: X'te final gecesi: sis", Secret.keeper_night(save) and Weather.at(GameState.db.rules, save) == "fog")
	await _wait(0.8)
	_mark("ghost")
	await _reels_ghost_pass(boat, REELS_GHOST_FRAMES)
	_mark("gone")
	await _wait(1.2)


## X'te dip: Gölün Bekçisi belirir (turkuaz halkalar), kurşuna süzülür, koklar, koşar: VUR; çekişmede dalışın
## uyarısı ve dalış: bot bırakmaz, misina kopar, Bekçi kaçar (tutulmaz, bitiş görünmez: merak kalsın).
func _reels_keeper() -> void:
	_no_bites = false
	_placed = null
	_take("keeper")
	# Kamera sandalla Bekçi'nin ortasına bakar; Bekçi belirmeden önce belireceği yere (rise): dikey kırpmada
	# yükselir, sonra takıma gelir.
	var plan := {}
	_set_shot(func() -> Dictionary:
		var session := _session()
		var boat := _angler().global_position
		var keeper := session.summoned()
		if session.state == FishingSession.State.FIGHTING:
			var p := session.fight_point()
			var f := Vector3(p.x, 0.0, p.y)
			return _frame(boat.lerp(f, 0.55), clampf(boat.distance_to(f) / 8.0, 0.85, 1.6), float(main.get("LINE_PITCH")))
		var aim := Vector3(session.bobber.x, 0.0, session.bobber.y)
		if keeper != null:
			aim = Vector3(keeper.pos.x, 0.0, keeper.pos.y)
			plan.erase("rise")
		elif plan.has("rise"):
			var rise: Vector2 = plan["rise"]
			aim = Vector3(rise.x, 0.0, rise.y)
		return _frame(boat.lerp(aim, 0.5), clampf(boat.distance_to(aim) / 7.5, 1.0, 1.7), float(main.get("LINE_PITCH"))))
	await _reels_cast(5.0)
	if not await _wait_state(FishingSession.State.WAITING, 4.0):
		_check("reels: X: dip atışı", false)
		return
	# KeeperPresenter'ın çağıracağı yer (sandal ve kurşun değişmez: aynı nokta).
	var point := Secret.keeper_point(GameState.db, str(main.get("spot_id")), _session().angler, _session().bobber)
	if point != Dice.NO_POINT:
		plan["rise"] = point
	var rose := await _wait_until(func() -> bool: return _session().summoned() != null, KeeperPresenter.RISE_DELAY + 4.0)
	var sniffed := rose and await _wait_state(FishingSession.State.NIBBLING, 30.0)
	var ran := sniffed and await _wait_state(FishingSession.State.BITING, 20.0)
	if not ran:
		_check("reels: X: Bekçi belirir (%s), koklar (%s), koşar" % [rose, sniffed], false)
		return
	await _wait_frames(10)
	_touch(1, _finger, true)
	await _wait_frames(3)
	var hooked := _state() == FishingSession.State.FIGHTING
	# Oyuncu gibi çeker (çırpınmada REELS_KEEPER_REACTION kare sonra bırakır); dalışta bırakmaz: misina kopar.
	var hold := true
	var lag := 0
	var frames := 0
	while _state() == FishingSession.State.FIGHTING and frames < 3600:
		var reel := _session().reel
		var want := reel != null and (not reel.thrashing() or reel.diving())
		lag = lag + 1 if want != hold else 0
		if lag >= REELS_KEEPER_REACTION:
			hold = want
			lag = 0
			_touch(1, _finger, hold)
		await get_tree().process_frame
		frames += 1
	if hold:
		_touch(1, _finger, false)
	var snapped := _state() == FishingSession.State.LOST and _session().last_loss == "snapped"
	_check("reels: X: Gölün Bekçisi belirir, koklar, koşar, dalar (%d), misina kopar" % int(_marks.get("keeper.dive", 0)),
			hooked and snapped and _marks.has("keeper.dive_warn") and _marks.has("keeper.dive"))
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _wait(1.0)


## Reels v1.0 oyuncusu: v0.5'inki (rütbe 9, takım, sevgi altın hamurun seviyesinde, sözler söylenmiş, bildirimler
## gizli) ve v0.4'ün defteri (12 tür: altın sazan, mersin, Ay Turnası ve Kocabaş yeni tür, kartları "Yeni tür").
## Rütbe puanı rütbe 9'un başında: çekimdeki efsaneviler rütbe 10'a çıkarmasın. Saat sabahta (gündüz çekimleri
## v0.4'ün ışığında; gün batımı öğleden başlar). Akvaryumun kutusu üç saattir dolar (panelde "Kutu doldu!").
func _reels_setup_v10() -> void:
	await _reels_setup_v05()
	var db := GameState.db
	var save := GameState.save
	save.xp = db.rank_xp[8]
	for f: Array in REELS_RECORDS:
		Records.add(save.records, f[0], f[1], f[2], 0)
	# Hikâyenin rütbesi gelmiş bölümleri anlatılmış (yoksa Dede'ye dokununca öğüt yerine hikâyeyi anlatır).
	for r: int in Story.CHAPTERS:
		if r <= Rank.rank(db, save):
			save.flags[Story.TOLD_FLAG % r] = true
	save.clock_s = SaveData.create_new(0).clock_s
	save.aquarium_box = 0
	save.aquarium_unix = GameState.clock.now_unix() - 3 * 3600
	GameState.changed.emit()
	(main.get("world_clock") as WorldClock).refresh(save)
	(main.get("scene") as LakeScene).set_look(main.call("_current_look"), true)
	main.call("_sync_aquarium")
	await _wait_frames(2)


## İskele koyu, Tekir yakından: dokununca mırlar (kalpli balon, sıçrayış); acıkır (balıklı balon), dokununca kovadaki
## en ucuz balığı yer (kalp). Dede'nin sözleri gizli çubukta.
func _reels_cat() -> void:
	var rules := GameState.db.rules
	var save := GameState.save
	var cat: Cat = main.get("cat")
	await _reels_go("dock_cove")
	await _reels_technique("float")
	await _wait_state(FishingSession.State.IDLE, 5.0)
	# İskelenin ucunda Dede önde oturur, kediyi örter: balıkçı karaya, kedinin evinin önündeki çimene yürür (cat
	# senaryosunun yeri), kedi peşinden gelir.
	_set_shot(Callable())
	var home: Vector2 = main.call("_cat_home")
	await _tap_world(home + Vector2(-0.8, 1.6))
	await _wait_until(func() -> bool:
		return not _angler().is_walking() and cat.pos2().distance_to(_angler().pos2()) < 1.6 and not cat.is_walking(), 25.0)
	await _wait(0.4)
	_set_shot(func() -> Dictionary:
		var at := cat.global_position.lerp(_angler().global_position, 0.3) + Vector3(0.0, 0.3, 0.0)
		return _frame(at, _ease(0.42, 0.34, 6.0, _shot_t), REELS_CLOSE_PITCH))
	_snap_shot()
	_take("cat")
	_mark("start")
	await _wait(1.2)
	_mark("tap")
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	await _wait_frames(3)
	var purred := cat.bubble.is_showing() and cat.bubble.kind == SpeechBubble.Kind.HEART
	_mark("purr")
	await _wait(2.4)
	# Acıkma balık sayısından: son beslenme şimdi cat_meal_every balık önce.
	if save.bucket.is_empty():
		save.bucket.append({ "fish": "rudd", "size_cm": 25, "stars": 2 })
	save.cat_meal_at = save.catches - rules.cat_meal_every
	var hungry := await _wait_until(func() -> bool:
		return cat.bubble.is_showing() and cat.bubble.kind == SpeechBubble.Kind.FISH, 6.0)
	_mark("hungry")
	await _wait(1.6)
	_mark("feed")
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	await _wait_frames(3)
	var fed := save.cat_fed == 1 and not CatRules.is_hungry(rules, save)
	_mark("ate")
	await _wait(2.4)
	_check("reels: Tekir mırlar (%s), acıkır (%s), balığı yer (%s)" % [purred, hungry, fed], purred and hungry and fed)


## Tezgâhın akvaryumu: kamera tanka yaklaşır (en değerli beş balık), dokununca panel: her türün en irisi yüzer, kutu
## dolu; TOPLA.
func _reels_aquarium() -> void:
	var shop: ShopStall = main.get("shop")
	var panel: AquariumPanel = main.get("aquarium_panel")
	var camera: Camera3D = main.get("camera")
	await _wait_state(FishingSession.State.IDLE, 5.0)
	var tank := shop.tank_point()
	_set_shot(func() -> Dictionary: return _frame(tank, _ease(0.42, 0.32, 4.0, _shot_t), REELS_CLOSE_PITCH))
	_snap_shot()
	_take("aquarium")
	_mark("start")
	await _wait(1.6)
	_aim(_mark_tag + ".tank", tank)
	_mark("tap")
	await _tap(shop.tank_screen_rect(camera).get_center())
	if not await _wait_until(func() -> bool: return panel.visible, 2.0):
		_check("reels: akvaryum: panel açılmadı", false)
		return
	await _wait(0.4)
	_panel_log("aquarium", panel.get("_panel"))
	_panel_log("tank", panel.find_child("Tank", true, false) as Control)
	_mark("open")
	await _wait(3.2)
	var collect := panel.find_child("Button_collect", true, false) as Button
	var coins := GameState.save.coins
	_mark("collect")
	await _tap_control(collect)
	await _wait(1.2)
	_check("reels: akvaryum: %d balık yüzer, kutu toplanır (+%d)" % [panel.swimmer_count(), GameState.save.coins - coins],
			panel.swimmer_count() >= 5 and GameState.save.coins > coins)
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait(0.6)


## Balık kartından fotoğraf: altın sazanın kartı, kamera düğmesi; balıkçı balığı kameraya tutar, kamera yaklaşır ve
## biraz döner, polaroid çerçeve, deklanşör (flaş); çıkınca kart geri, kapanır.
func _reels_photo() -> void:
	var db := GameState.db
	var card: FishCard = main.get("card")
	var photo: PhotoMode = main.get("photo")
	var view := get_viewport().get_visible_rect().size
	await _wait_state(FishingSession.State.IDLE, 5.0)
	# Fotoğraf modu kamerayı kendisi sürer: yönetmen kapalı.
	_set_shot(Callable())
	await _wait(0.6)
	_take("photo")
	var info := { "fish": "golden_carp", "rarity": db.rarity_index("epic"), "size_cm": 78, "stars": 4 }
	main.set("_card_info", info)
	card.show_catch(db, info, { "new_species": false, "new_record": false, "kept": true })
	await _wait(1.4)
	_mark("tap")
	await _tap_control(card.find_child("Photo", true, false) as Control)
	if not await _wait_until(func() -> bool: return photo.visible, 2.0):
		_check("reels: fotoğraf modu açılmadı", false)
		return
	_mark("open")
	await _wait(1.0)
	# Sürükle: kamera yavaşça döner.
	var from := view * Vector2(0.6, 0.5)
	_touch(0, from, true)
	await _wait_frames(2)
	for i in 16:
		await _drag(0, from + Vector2(-14.0 * (i + 1), 3.0 * (i + 1)))
		await _wait_frames(2)
	_touch(0, from + Vector2(-224.0, 48.0), false)
	await _wait(0.4)
	# Kupa yakından: bir kez yakınlaştır.
	await _tap_control(photo.find_child("ZoomIn", true, false) as Control)
	await _wait(0.6)
	_mark("frame")
	await _tap_control(photo.find_child("Frame_polaroid", true, false) as Control)
	await _wait(1.4)
	_mark("shutter")
	await _tap_control(photo.find_child("Shutter", true, false) as Control)
	var saved := await _wait_until(func() -> bool: return not photo.last_path.is_empty(), 5.0)
	_mark("saved")
	await _wait(1.8)
	_check("reels: karttan fotoğraf: polaroid, kaydedildi (%s)" % photo.last_path, saved
			and photo.frame_kind() == "polaroid")
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(0.8)
	if card.visible and card.ok_button != null:
		await _tap(card.ok_button.get_global_rect().get_center())
	await _wait(0.6)


## Dolap: balıkçıya dokun; Balıkçı sekmesinde oğlan, Şapka'da kırmızı şapka, Yelek'te mavi yelek (önizleme hemen);
## kapanınca iskelede oğlan balıkçı yeni kıyafetiyle. Sonra (çekimin dışında) kız ve varsayılan kıyafet geri.
func _reels_wardrobe() -> void:
	var db := GameState.db
	var save := GameState.save
	var panel: WardrobePanel = main.get("wardrobe_panel")
	var angler := _angler()
	await _wait_state(FishingSession.State.IDLE, 5.0)
	_set_shot(func() -> Dictionary:
		return _frame(angler.global_position + Vector3(0.0, 0.6, 0.0), _ease(0.5, 0.4, 8.0, _shot_t), REELS_CLOSE_PITCH))
	_snap_shot()
	_take("wardrobe")
	_mark("start")
	await _wait(1.0)
	_mark("tap")
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	if not await _wait_until(func() -> bool: return panel.visible, 2.0):
		_check("reels: dolap açılmadı", false)
		return
	await _wait(0.3)
	_panel_log("wardrobe", panel.get("_panel"))
	_mark("open")
	await _tap_control(panel.find_child("Tab_angler", true, false) as Control)
	await _wait(0.6)
	_mark("boy")
	await _tap_control(panel.find_child("Button_boy", true, false) as Control)
	await _wait(1.4)
	await _tap_control(panel.find_child("Tab_hat", true, false) as Control)
	await _wait(0.5)
	_mark("hat")
	await _tap_control(panel.find_child("Item_hat_red", true, false) as Control)
	await _wait(1.2)
	await _tap_control(panel.find_child("Tab_vest", true, false) as Control)
	await _wait(0.5)
	_mark("vest")
	await _tap_control(panel.find_child("Item_vest_blue", true, false) as Control)
	await _wait(1.4)
	_mark("close")
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait(0.2)
	# Yeni kıyafetini göstersin: kameraya döner ve sevinir (fotoğraf modunun kupa duruşu gibi).
	var facing := angler.facing
	angler.face_now(Vector2(sin(FollowCamera.YAW), cos(FollowCamera.YAW)))
	angler.cheer()
	await _wait(0.2)
	_mark("worn")
	await _wait(2.6)
	_check("reels: dolap: oğlan balıkçı, kırmızı şapka, mavi yelek", save.character == "boy"
			and Outfits.equipped(db, save, "hat") == "hat_red" and Outfits.equipped(db, save, "vest") == "vest_blue")
	_mark("end")
	angler.face_now(facing)
	main.call("_on_character_chosen", "girl")
	main.call("_on_outfit_chosen", "hat_bucket")
	main.call("_on_outfit_chosen", "vest_yellow")
	await _wait(0.4)


## İskele koyunun canavarı İskele Reisi (yapı 5): rütbe 9'un şamandıra takımı (karbon kamış, iri iğne, parlak şamandıra,
## örgü misina, usta makara) canavarın istediğini karşılar; atışın zarı tutar (_boss_roll_next), şamandıranın yanında
## altın halkalarla belirir (kamera şamandırayla belireceği yerin arasına bakar), dürter, dalar: VUR; çekişmede iki
## dalış (oyuncu gibi bırakılır), tutulur, elde, Efsanevi kart "Göle bırak". Canavar yalnızca bu çekimde çıkar.
func _reels_boss() -> void:
	var db := GameState.db
	var save := GameState.save
	var spot := str(main.get("spot_id"))
	var boss: BossPresenter = main.get("boss")
	_set_shot(func() -> Dictionary: return _game_frame(0.9))
	await _reels_go("dock_cove")
	await _reels_technique("float")
	await _wait_state(FishingSession.State.IDLE, 5.0)
	# Öteki gölgeler uzağa; takım suya düşünce canavara ayrılır (BossPresenter: session.reserve), öteki balık yaklaşmaz.
	_park_all()
	_no_bites = false
	var ready := Bosses.ready(db, save, spot, "dock_cove", "float", _session().gear)
	if not ready:
		_check("reels: canavar: İskele Reisi'nin şartları (eksik %s)" % str(Bosses.missing(db, "pier_king",
				_session().gear)), false)
		return
	boss.enabled = true
	# Canavarın rütbe puanı sayılmaz: sonraki çekimler rütbe 9'da kalsın (efsaneviler rütbe 10'a çıkarmasın).
	var xp := save.xp
	_take("boss")
	_mark("start")
	var plan := {}
	_set_shot(func() -> Dictionary:
		var session := _session()
		var me := _angler().global_position
		if session.state == FishingSession.State.FIGHTING:
			var p := session.fight_point()
			var f := Vector3(p.x, 0.0, p.y)
			return _frame(me.lerp(f, 0.5), clampf(me.distance_to(f) / 8.0, 0.8, 1.3), float(main.get("LINE_PITCH")))
		if session.state in [FishingSession.State.WAITING, FishingSession.State.NIBBLING, FishingSession.State.BITING]:
			var b := Vector3(session.bobber.x, 0.0, session.bobber.y)
			var aim := b
			var king := session.summoned()
			if king != null:
				aim = Vector3(king.pos.x, 0.0, king.pos.y)
				plan.erase("rise")
			elif plan.has("rise"):
				var rise: Vector2 = plan["rise"]
				aim = Vector3(rise.x, 0.0, rise.y)
			return _frame(b.lerp(aim, 0.5), _ease(1.0, 0.72, 5.0, _shot_t), float(main.get("LINE_PITCH")))
		return _game_frame(0.88))
	await _wait(0.6)
	_boss_roll_next(true)
	var spot_at := _reels_spot(5.0, 0.0)
	if spot_at.is_empty():
		_check("reels: canavar: atılacak su", false)
		boss.enabled = false
		return
	await _tap_world(spot_at[0])
	if not await _wait_state(FishingSession.State.WAITING, 4.0):
		_check("reels: canavar: atış", false)
		boss.enabled = false
		return
	var point := Bosses.rise_point(db, spot, _session().angler, _session().bobber)
	if point != Dice.NO_POINT:
		plan["rise"] = point
	var rose := await _wait_until(func() -> bool:
		var king := _session().summoned()
		return king != null and king.fish_id == "pier_king", BossPresenter.RISE_DELAY + 4.0)
	var caught := rose and await _reels_bite("İskele Reisi", 6)
	var dives := int(_marks.get("boss.dive", 0))
	_check("reels: canavar: İskele Reisi belirir (%s), %d dalış, tutulur" % [rose, dives], caught and dives >= 1
			and str(_session().last_catch.get("fish", "")) == "pier_king")
	var shown := caught and await _reels_show("İskele Reisi", 2.6)
	_check("reels: canavar: elde ve Efsanevi kart", shown)
	save.xp = xp
	GameState.changed.emit()
	boss.enabled = false
	await _wait(0.6)


## Gölün Bekçisi'nin dev gölgesi sandalın yanından geçer (yalnızca görünüş, StoryFilm'in bitiş çekimi gibi: oturuma ve gölgelerin
## kuralına dokunmaz): ekranın yukarısından (uzaktan) aşağısına, sandalın REELS_GHOST_SIDE m yanından (gölge su
## yüzünün üstünde çizilir: sandalın altından geçemez); belirip söner, arkasında turkuaz iz halkaları; sandalın
## hizasında kamera sarsılır, sonunda dalar. Süre kareyle.
func _reels_ghost_pass(center: Vector2, frames: int) -> void:
	var lake := _session().lake
	var up := FollowCamera.screen_up()
	var side := up.orthogonal()
	for s: Vector2 in [side, -side]:
		if lake.is_deep(center + s * REELS_GHOST_SIDE + up * 6.0, 1.0) and lake.is_deep(center + s * REELS_GHOST_SIDE - up * 4.0, 1.0):
			side = s
			break
	var from := center + up * 7.5 + side * REELS_GHOST_SIDE
	var to := center - up * 5.5 + side * REELS_GHOST_SIDE
	var heading := (to - from).normalized()
	var layer: ShadowLayer = main.get("shadows")
	var rings: Ripples = main.get("ripples")
	var camera: FollowCamera = main.get("camera")
	var ghost := layer.make_ghost(StoryFilm.GHOST_LENGTH)
	var material := ghost.material_override as ShaderMaterial
	ghost.rotation = Vector3(0.0, atan2(-heading.x, -heading.y), 0.0)
	Sounds.play("sting")
	Sounds.haptic(40)
	var shook := false
	for f in frames:
		var t := float(f) / float(frames - 1)
		var p := from.lerp(to, t)
		ghost.position = Vector3(p.x, ShadowLayer.Y, p.y)
		var shown := smoothstep(0.0, 0.18, t) * (1.0 - smoothstep(0.82, 1.0, t))
		material.set_shader_parameter("fade", shown)
		if shown > 0.5 and f % 12 == 0:
			rings.spawn(p - heading * StoryFilm.GHOST_LENGTH * 0.5, StoryFilm.GHOST_LENGTH * 0.4, 1.5,
					Color(0.7, 1.0, 0.96, 0.6), 0.1)
		if not shook and (p - center).dot(heading) >= 0.0:
			shook = true
			camera.shake(0.22)
			Sounds.haptic(60)
			_mark("beside")
		await get_tree().process_frame
	for r: Vector3 in StoryFilm.DIVE_RINGS:
		rings.spawn(to, r.y, r.z, StoryFilm.TURQUOISE, 0.14)
	Sounds.play("dive")
	Sounds.haptic(80)
	ghost.queue_free()


## Suya atış: ekranın yukarısına doğru dist m'de bir nokta (_reels_spot: ekranda, düğmenin altında değil); yakın
## çekimde bulunamazsa eylem düğmesine (AT: balıkçının baktığı yöne).
func _reels_cast(dist: float) -> void:
	var spot := _reels_spot(dist, 0.0)
	if spot.is_empty():
		print("reels: %s: atış noktası yok (ekranda ve düğmesiz): AT" % _mark_tag)
		await _tap_control(_hud().action_button)
	else:
		await _tap_world(spot[0])


## Bugünün havası (geliştirme düğmesinin bayrakları); koşul ve görünüş hemen (kararmanın karanlığında çağrılır).
func _reels_weather(kind: String) -> void:
	var rules := GameState.db.rules
	var save := GameState.save
	save.flags[Weather.DEBUG_DAY] = DayClock.day(rules, save.clock_s)
	save.flags[Weather.DEBUG_KIND] = kind
	(main.get("world_clock") as WorldClock).refresh(save)
	(main.get("scene") as LakeScene).set_look(main.call("_current_look"), true)


## Fırtınada şimşek hemen (main'in sırası: parlama, titreşim, biraz sonra gök gürültüsü); kendiliğinden gelen
## şimşek çekim boyunca ertelenir (yalnızca botun istediği anlarda).
func _reels_lightning() -> void:
	main.set("_storm_wait", 0.0)
	await _wait_frames(2)
	main.set("_storm_wait", 1000.0)

## Şamandıra ısırması: dalınca bir vuruş (16 kare) sonra VUR, sonra bir oyuncu gibi çekişir (reaction
## kare gecikmeyle bırakır). Tutulduysa true.
func _reels_bite(label: String, reaction: int) -> bool:
	if not await _wait_state(FishingSession.State.BITING, 40.0):
		_check("reels: %s ısırmadı" % label, false)
		return false
	await _wait_frames(15)
	_touch(1, _finger, true)
	await _wait_frames(2)
	_touch(1, _finger, false)
	await _wait_frames(1)
	if _state() == FishingSession.State.FIGHTING:
		await _reel_like_player(reaction, 60.0, _finger)
	return _state() == FishingSession.State.CAUGHT


## Balık elde (ışık sütunu) ve kartı: kart hold sn açık kalır, sonra düğmesine dokunulur ("Harika!" ya
## da koruma altındaki türde "Göle bırak"; MARK <çekim>.ok). Kart açıldıysa true.
func _reels_show(label: String, hold: float) -> bool:
	var catch_fx: CatchFx = main.get("catch_fx")
	var card: FishCard = main.get("card")
	if not await _wait_until(func() -> bool: return catch_fx.is_showing(), 3.0):
		_check("reels: %s elde gösterilmedi" % label, false)
		return false
	if not await _wait_until(func() -> bool: return card.visible, 3.0):
		return false
	await _wait(hold)
	if card.visible and card.ok_button != null:
		_mark("ok")
		await _tap(card.ok_button.get_global_rect().get_center())
	await _wait_state(FishingSession.State.IDLE, 5.0)
	return true


## Haritadan geçer; geçiş olmadıysa (zaten oradaydı) kamera istenen çerçeveye hemen geçer. Kararmada
## yönetmen yeni yeri hemen çerçeveler (_direct).
func _reels_go(zone: String) -> void:
	var fade: Fade = main.get("fade")
	main.call("_travel", zone)
	await _wait_frames(2)
	if fade.busy():
		await _wait_until(func() -> bool: return not fade.busy(), 4.0)
	else:
		_snap_shot()
	await _wait(0.4)


## Elindeki teknik (Takım Çantası'ndaki seçimin yolu); kamış ve takım değişene kadar bekler.
func _reels_technique(technique: String) -> void:
	if GameState.save.technique == technique and _session().technique.id == technique:
		return
	await _wait_state(FishingSession.State.IDLE, 5.0)
	main.call("_on_technique_selected", technique)
	var bobber: Bobber = main.get("bobber")
	await _wait_until(func() -> bool:
		return _session().technique.id == technique and bobber.kind == Bobber.kind_for(technique), 2.0)
	await _wait(0.3)


## Atış noktasından suya bir hedef: ekranın yukarısına en yakın yön (±15° adımlarla; dikey kırpmada
## balıkçı ile takım alt alta), dist m önde (bulunmazsa biraz uzak ya da yakın; menzilde), kıyıdan en
## az shore m (nilüferler kıyıdan 3,2 m'ye kadar: balık altlarında görünmez) ve iskeleden uzak; ötesinde
## beyond m de öyle su (balık oraya konur); nokta ekranda ve bir düğmenin altında değil (Dalga 4: reels'te görünmez
## saat çipine dokunan bot "Bugün" panelini açık bırakıyordu). [nokta, yön] ya da bulunamazsa boş.
func _reels_spot(dist: float, beyond: float, shore: float = 1.0) -> Array:
	var session := _session()
	var lake := session.lake
	var view := get_viewport().get_visible_rect().grow(-24.0)
	for k in 24:
		var dir := FollowCamera.screen_up().rotated(deg_to_rad(15.0 * ((k + 1) >> 1)) * (1.0 if k % 2 == 1 else -1.0))
		for d: float in [dist, dist + 1.0, dist - 0.5, dist + 2.0]:
			var p := session.angler + dir * minf(d, session.range_m() - 0.5)
			var q := p + dir * beyond
			if lake.is_water(p) and lake.shore_distance(p) > shore and not lake.on_dock(p) and lake.is_deep(q, 1.0) \
					and lake.shore_distance(q) > shore and not lake.on_dock(q) \
					and view.has_point(_screen(Vector3(p.x, 0.0, p.y))) and not _under_hud(p):
				return [p, dir]
	return []


## Takıma radius m uzaktan gelen balığın başlangıcı: yolu kıyıdan en uzak kalan yön (nilüferler ve sığ
## kıyı şeridi yolun üstünde olmasın).
func _reels_open_path(to: Vector2, radius: float) -> Vector2:
	var lake := _session().lake
	var best := to + FollowCamera.screen_up() * radius
	var best_score := -INF
	for k in 36:
		var start := to + Vector2.from_angle(TAU * k / 36.0) * radius
		var score := INF
		for i in 6:
			var p := start.lerp(to, i / 5.0)
			score = minf(score, lake.shore_distance(p) if lake.is_water(p) else -1.0)
		if score > best_score:
			best_score = score
			best = start
	return best


## Öteki gölgelerin bırakıldığı yer: balıkçının çevresinde 9–14 m'de derin su; konulan balıktan ve
## takımdan uzak (fark etmez), kadrajın dışında. Çok uzağa konan gölge çekilir, yenisi yakında doğardı.
func _reels_park_point(i: int, avoid: Vector2) -> Vector2:
	var session := _session()
	var lake := session.lake
	var rig := session.bobber if session.line_out() else avoid
	for r: float in [12.0, 10.0, 14.0, 9.0]:
		for k in 16:
			var p := session.angler + Vector2.from_angle(TAU * float((k * 5 + i * 3) % 16) / 16.0) * r
			if lake.is_deep(p, 0.8) and p.distance_to(avoid) >= 7.0 and p.distance_to(rig) >= 7.0:
				return p
	return session.angler + Vector2(40.0, 40.0)


## Bütün gölgeler kenara (çekişmedeki dışında); sonraki _shadow_at'e kadar takıma balık gelmez.
func _park_all() -> void:
	_placed = null
	_no_bites = true
	var i := 0
	for s in _session().sim.shadows:
		if s.mode == FishShadow.Mode.HOOKED:
			continue
		s.pos = _reels_park_point(i, _session().angler)
		s.mode = FishShadow.Mode.PAUSE
		s.timer = 1_000_000
		i += 1


## Bot kendi _process'inde: kamera yönetmeni ve reels günlüğü (yalnızca reels'te açık).
func _process(delta: float) -> void:
	if _scenario == "perf":
		_perf_frame()
		return
	_shot_t += delta
	_state_t += delta
	_reels_watch()
	if _cam_shot.is_valid():
		_direct(delta)
	# Görünüş değişince (gece, yağmur) main yeni ortam sesini açar: kayda girmesin (kurgu ekler).
	for player: AudioStreamPlayer in (Sounds.get("_ambience") as Array):
		if player.playing:
			player.stop()


## Kamera _cam_shot'ın istediği çerçeveye gider: zoom ve eğim yumuşakça; kararma sürerken hemen (main'in
## _snap_camera'sı zoom'u 1'e çeker; yeni yer hazır çerçevelenmiş açılsın).
func _direct(delta: float) -> void:
	var camera: FollowCamera = main.get("camera")
	var want: Dictionary = _cam_shot.call()
	var point: Vector3 = want["point"]
	camera.target = point
	if (main.get("fade") as Fade).busy():
		camera.zoom = float(want["zoom"])
		camera.pitch = float(want["pitch"])
		camera.snap(point)
		return
	var k := minf(1.0, delta * _shot_rate)
	camera.zoom = lerpf(camera.zoom, float(want["zoom"]), k)
	camera.pitch = lerpf(camera.pitch, float(want["pitch"]), k)


## Yönetmenin çekimi (geçersiz Callable: kamera oyuna döner; main yumuşakça devralır).
func _set_shot(shot: Callable) -> void:
	_cam_shot = shot
	_shot_t = 0.0
	main.set("bot_camera", shot.is_valid())


## Kamera istenen çerçeveye hemen geçer (kesme: CUT).
func _snap_shot() -> void:
	if not _cam_shot.is_valid():
		return
	var camera: FollowCamera = main.get("camera")
	var want: Dictionary = _cam_shot.call()
	camera.zoom = float(want["zoom"])
	camera.pitch = float(want["pitch"])
	camera.snap(want["point"])
	_reels_log("CUT", "camera")


## Oyunun kendi çerçevesi (main._present'teki gibi: olta sudayken eğim, dipte ve sinekte uzak çerçeve,
## çekişmede ve balık elde yakınlaşma), zoom scale katı (dikey kırpma için biraz yakın).
func _game_frame(scale: float) -> Dictionary:
	var session := _session()
	var far: Vector2 = main.call("_far_frame")
	var pitch := FollowCamera.PITCH
	if far.x >= 0.0:
		pitch = float(main.call("_far_pitch"))
	elif session.line_out() or session.state == FishingSession.State.LOST:
		pitch = float(main.get("LINE_PITCH"))
	var zoom := 1.0
	if far.x >= 0.0:
		zoom = far.y
	elif session.state == FishingSession.State.FIGHTING and session.reel != null:
		zoom = float(main.get("FIGHT_ZOOM"))
	elif (main.get("catch_fx") as CatchFx).is_showing():
		zoom = float(main.get("SHOW_ZOOM"))
	return _frame(main.call("_focus"), zoom * scale, pitch)


func _frame(point: Vector3, zoom: float, pitch: float) -> Dictionary:
	return { "point": point, "zoom": zoom, "pitch": pitch }


## a'dan b'ye seconds sn'de yumuşak geçiş (t: geçen süre): yavaşça yaklaşan ya da uzaklaşan kamera.
static func _ease(a: float, b: float, seconds: float, t: float) -> float:
	return lerpf(a, b, smoothstep(0.0, seconds, t))


## Reels günlüğü: olayların karesi (MARK <çekim>.<olay>): oturumun durumu (waiting, nibbling, biting,
## fighting, caught...), balık elde (show), kart (card, card_off), çırpınma (burst), kırmızı (red),
## sıçrayış (jump), dipte koklama (sniff) ve koşu (bell_run), Dede'nin efsanevi gölge haberi (legend);
## kararma (CUT fade, fade_end) ve bildirimler (TOAST). Kırpma denetimi (AIM): ısırmada takım, dipte
## sehpa, elde balık, efsanevi gölge.
func _reels_watch() -> void:
	var session := _session()
	if session == null:
		return
	# Takıma yalnızca botun koyduğu balık gelir (son kartın geniş çekiminde hiçbiri): öteki gölge fark
	# ederse ilgisini kaybeder ve kenara çekilir.
	var sim := session.sim
	var intruder := sim.approacher
	if intruder != null and (_no_bites or (_placed != null and intruder != _placed and _placed in sim.shadows)):
		sim.lose_interest(intruder)
		intruder.pos = _reels_park_point(0, _placed.pos if _placed != null else session.angler)
		intruder.timer = 1_000_000
	var stand: RodStand = main.get("stand")
	var state := int(session.state)
	if state != int(_watch.get("state", -1)):
		_watch["state"] = state
		_state_t = 0.0
		_mark(str(FishingSession.State.find_key(state)).to_lower())
		if session.state in [FishingSession.State.BITING, FishingSession.State.FOLLOWING]:
			if session.technique.id == "bottom":
				# Sehpa birkaç kare sonra denetlenir: çekim kamerayı koşuda sehpaya kesebilir (_snap_shot).
				_watch["stand_aim"] = Engine.get_frames_drawn() + REELS_STAND_AIM_DELAY
			else:
				_aim(_mark_tag + ".rig", Vector3(session.bobber.x, 0.0, session.bobber.y))
	var stand_aim := int(_watch.get("stand_aim", -1))
	if stand_aim >= 0 and Engine.get_frames_drawn() >= stand_aim:
		_watch.erase("stand_aim")
		_aim(_mark_tag + ".stand", stand.global_position + Vector3(0.0, 0.45, 0.0))
	var reel := session.reel
	var fighting := session.state == FishingSession.State.FIGHTING and reel != null
	if _edge("show", (main.get("catch_fx") as CatchFx).is_showing()):
		_aim(_mark_tag + ".show", main.call("_show_point"))
	_edge("card", (main.get("card") as FishCard).visible, "card_off")
	_edge("burst", fighting and reel.thrashing())
	_edge("red", fighting and reel.in_red)
	_edge("jump", (main.get("fish_jump") as FishJump).is_jumping())
	_edge("sniff", stand.visible and float(stand.get("_twitch")) > 0.0)
	_edge("bell_run", stand.visible and bool(stand.get("_running")))
	# v0.5: fırtınada şimşek, Gölün Bekçisi'nin belirişi, dalışın uyarısı ve dalış.
	_edge("flash", float((main.get("scene") as LakeScene).get("_flash_age")) >= 0.0)
	var summoned := session.summoned()
	if _edge("rise", summoned != null):
		_aim(_mark_tag + ".rise", Vector3(summoned.pos.x, 0.0, summoned.pos.y))
	_edge("dive_warn", fighting and reel.phase == ReelModel.Phase.DIVE_WARN)
	_edge("dive", fighting and reel.phase == ReelModel.Phase.DIVE)
	var legends := (main.get("_announced") as Dictionary).size()
	if legends > int(_watch.get("legends", 0)):
		_mark("legend")
		var point := (main.get("shadows") as ShadowLayer).shadow_point(int(main.get("_legend_id")))
		if point.is_finite():
			_aim(_mark_tag + ".legend", point)
	_watch["legends"] = legends
	var fading := (main.get("fade") as Fade).busy()
	if fading != bool(_watch.get("fade", false)):
		_reels_log("CUT", "fade" if fading else "fade_end")
	_watch["fade"] = fading
	var hud := _hud()
	var age := float(hud.get("_toast_age"))
	var last := float(_watch.get("toast_age", -1.0))
	if age >= 0.0 and (last < 0.0 or age < last):
		var text := (hud.get("_toast") as Label).text
		_toasts.append(text)
		_reels_log("TOAST", text)
	_watch["toast_age"] = age


## Bir olayın başlangıcı (ve istenirse bitişi) işaretlenir. Başladıysa true.
func _edge(event: String, on: bool, off_event: String = "") -> bool:
	var was := bool(_watch.get(event, false))
	_watch[event] = on
	if on and not was:
		_mark(event)
		return true
	if was and not on and not off_event.is_empty():
		_mark(off_event)
	return false


func _take(take: String) -> void:
	# Çekimden önce açık kalmış bir panel (bir dokunuş yanlış düğmeye düştüyse) kapanır: sonraki çekimler de
	# bozulmasın. Kuru çekimde günlükte aranır.
	for node in get_tree().get_nodes_in_group("modal"):
		var panel := node as Dialog
		if panel != null and panel.visible:
			print("reels: %s çekiminden önce açık panel kapatıldı: %s" % [take, panel.name])
			panel.close_panel()
	_mark_tag = take
	_reels_log("TAKE", take)


## Olay işareti; --shots verildiyse o anın görüntüsü de (kuru çekimde denetim; bir önceki kare).
func _mark(event: String) -> void:
	var key := "%s.%s" % [_mark_tag, event]
	_marks[key] = int(_marks.get(key, 0)) + 1
	_reels_log("MARK", key)
	if not _shots_dir.is_empty():
		var image := get_viewport().get_texture().get_image()
		if image != null:
			image.save_jpg(_shots_dir.path_join("%05d_%s.jpg" % [Engine.get_frames_drawn(), key]), 0.85)


func _reels_log(kind: String, text: String) -> void:
	print("REELS %s %d %s" % [kind, Engine.get_frames_drawn(), text])


## Bir kontrolün ekrandaki yeri (kurguda panel kırpması).
func _panel_log(panel: String, control: Control) -> void:
	var r := control.get_global_rect()
	_reels_log("PANEL", "%s %.0f %.0f %.0f %.0f" % [panel, r.position.x, r.position.y, r.size.x, r.size.y])


## Dikey kurgu ekranın ortasındaki kareyi (yükseklik kadar genişlik) kırpar: nokta onun içinde mi?
func _aim(label: String, world: Vector3, margin: float = 70.0) -> void:
	var p := _screen(world)
	var view := get_viewport().get_visible_rect().size
	var dx := p.x - view.x * 0.5
	_reels_log("AIM", "%s %.0f %.0f" % [label, p.x, p.y])
	_check("reels: %s kırpmada (dx %.0f, y %.0f)" % [label, dx, p.y], absf(dx) <= view.y * 0.5 - margin
			and p.y >= margin and p.y <= view.y - margin)


## Harita düğmesine dokunur, bölgenin rozetine dokunur, bölge kartında GİT'e dokunur ve kararmanın bitmesini
## bekler (videoda haritanın kendisi görünsün diye _travel_to yerine).
func _map_to(panel: MapPanel, fade: Fade, zone: String) -> void:
	await _tap_control(_hud().map_button)
	await _wait_until(func() -> bool: return panel.visible, 2.0)
	await _wait(1.2)
	await _tap_zone(panel, zone)
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy(), 4.0)


## Bölge kartı (testçi: "hangi bölgede hangi balık hangi oranda"): rozete dokununca haritanın üstünde açılır,
## küçülmeden ve güvenli alanda sığar, düğmeleri büyük; bölgenin şimdi gelen her türü bir kartta oranıyla (oranlar
## ZonePanel.rows: oyunun oranı), tutulmamış tür "???"; GİT var. Kart açık kalır (çağıran GİT'e dokunur).
func _check_zone_card(panel: MapPanel, zone: String) -> void:
	var card: ZonePanel = main.get("zone_panel")
	await _tap_control(panel.view.badge(zone))
	if not await _wait_until(func() -> bool: return card.visible, 2.0):
		_check("bölge kartı açılır: " + zone, false)
		return
	await _wait(0.5)
	_check("%s rozeti → bölge kartı haritanın üstünde, küçülmeden sığar (%.2f), güvenli alanda" % [zone,
			card.fit_scale()], panel.visible and card.is_greater_than(panel) and card.fit_scale() > 0.999
			and _panel_inside(card))
	_check_panel_buttons(card, "bölge kartının düğmeleri")
	var rows := ZonePanel.rows(GameState.db, GameState.save, str(main.get("spot_id")), zone)
	var shown := 0
	var unknown := 0
	var odds_ok := true
	for row in rows:
		var fish := card.find_child("Fish_" + str(row["id"]), true, false)
		if fish == null:
			continue
		shown += 1
		var texts := _texts_in(fish)
		if texts.contains("???"):
			unknown += 1
		var odds := fish.find_child("Odds", true, false) as Label
		var want := UiKit.format_percent(int(row["ppm"])) if str(row["when"]).is_empty() else ""
		if odds == null or odds.text.is_empty() or (not want.is_empty() and odds.text != want):
			odds_ok = false
	_check("bölge kartında %d türün hepsi, oranlarıyla (%d tutulmamış: ???)" % [rows.size(), unknown],
			shown == rows.size() and shown > 0 and odds_ok)
	_check("bölge kartında GİT", card.find_child("Go", true, false) != null)
	await _shot("02b_bolge_karti")
	card.close_panel()
	await _wait(0.3)


## Açık haritada bölgenin rozetine dokunur; bölge kartı açılınca (pause sn bekleyip) GİT'e dokunur. Döner: GİT var
## mıydı (kilitli bölgede ve balıkçı kendi bölgesinin atış noktasındayken yok: kart açık kalır).
func _tap_zone(panel: MapPanel, zone: String, pause: float = 0.4) -> bool:
	var card: ZonePanel = main.get("zone_panel")
	await _tap_control(panel.view.badge(zone))
	if not await _wait_until(func() -> bool: return card.visible, 2.0):
		_results.append("bölge kartı açılmadı: " + zone)
		return false
	await _wait(pause)
	var go := card.find_child("Go", true, false) as Button
	if go == null or not go.is_visible_in_tree():
		return false
	await _tap_control(go)
	return true


## Açılan balık kartını düğmesiyle kapatır (kart açılana kadar bekler; en kısa açık kalma süresi).
func _close_card(card: FishCard) -> void:
	await _wait_until(func() -> bool: return card.visible, 3.0)
	await _wait(FishCard.MIN_OPEN + 0.2)
	if card.visible and card.ok_button != null:
		await _tap(card.ok_button.get_global_rect().get_center())


## Çekişmeyi bir oyuncu gibi oynar: eylem düğmesine (finger verilirse oraya: olta sudayken ekranın
## her yeri eylem) basar (VUR), sakinken basılı tutar, balık çırpınınca (uyarı) reaction kare sonra
## bırakır, sakinleşince yeniden basar. Sonuç gelene kadar. Balık sudan sıçrarsa (alabalıklar)
## _seen_jump olur, ilk sıçrayış görüntülenir.
## Basılı parmakla süren çekişmeyi oyuncu gibi bitirir: çırpınmanın uyarısında bırakır, sonra yine basar (misina
## kırmızıda 0,55 sn'de kopar: sürekli basılı tutan bot çapağı, levreği kaçırırdı). Tutulunca parmak kalkar.
func _finish_fight(at: Vector2, timeout: float) -> void:
	await _reel_like_player(6, timeout, at)
	await _wait_state(FishingSession.State.CAUGHT, 2.0)


func _reel_like_player(reaction: int, timeout: float, at: Vector2 = Vector2.INF) -> void:
	var finger := at if at.is_finite() else _hud().action_button.get_global_rect().get_center()
	_touch(1, finger, true)
	await _wait_frames(2)
	var hold := true
	var lag := 0
	var elapsed := 0.0
	var jump: FishJump = main.get("fish_jump")
	while _state() == FishingSession.State.FIGHTING and elapsed < timeout:
		var reel := _session().reel
		var want := reel != null and not reel.thrashing()
		lag = lag + 1 if want != hold else 0
		if lag >= reaction:
			hold = want
			lag = 0
			_touch(1, finger, hold)
		if jump.is_jumping() and not _seen_jump:
			_seen_jump = true
			await _shot_once("26b_sicrayis")
		var session := _session()
		if session.state == FishingSession.State.FIGHTING and session.reel != null:
			var p := session.fight_point()
			if not session.lake.is_water(p) or session.lake.on_dock(p):
				_fight_on_land = true
			# Kıyıdan son metreler: balık suyun kenarında durur (kumun üstüne çekilmez). Bölge başına bir kez.
			if session.fight_near > 0.5 and session.reel.distance <= session.fight_near + 0.2:
				await _shot_once("26c_son_metreler_%s" % str(main.get("zone_id")))
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	if hold:
		_touch(1, finger, false)


## Sol alttaki yürüme halkası (KONTROL satırları; balıkçı karada): sol altta ve güvenli alanda; halkaya
## dokunmak yürütmez, atmaz; sağa sürükleyince ekranın sağına yürür, az itince yavaş, bırakınca durur;
## halkanın kutusunun köşesine (halkanın dışı) dokunmak oyuna geçer; defter açıkken çalışmaz.
func _check_joystick() -> void:
	var hud := _hud()
	var stick := hud.joystick
	var angler := _angler()
	var lake := _session().lake
	angler.place(Vector2(-3.0, 11.3))
	(main.get("camera") as FollowCamera).snap(main.call("_focus"))
	await _wait_frames(4)
	var rect := stick.get_global_rect()
	var view := get_viewport().get_visible_rect()
	var inset := UiKit.safe_insets(hud)
	var safe := Rect2(view.position + Vector2(inset.x, inset.y), view.size - Vector2(inset.x + inset.z, inset.y + inset.w))
	_check("yürüme halkası sol altta, büyük, güvenli alanda (%s)" % rect, stick.visible and safe.encloses(rect)
			and rect.size.x >= 250.0 and rect.position.x < view.size.x * 0.25 and rect.end.y > view.size.y * 0.75)
	var center := rect.get_center()
	var k := rect.size.x / TouchJoystick.SIZE.x
	var start := angler.pos2()
	# Dokun ve bırak: yürümez, atılmaz.
	await _tap(center)
	await _wait_frames(4)
	_check("halkaya dokunmak yürütmez, atmaz", angler.pos2().distance_to(start) < 0.05
			and _state() == FishingSession.State.IDLE and not angler.is_walking())
	# Sağa sürükle (tam): ekranın sağına yürür; yarım itince yavaş; bırakınca durur.
	var screen_right := InputRouter.world_dir(Vector2(1, 0), FollowCamera.YAW)
	var walked: Array[float] = []
	for push: float in [1.0, 0.5]:
		var from := angler.pos2()
		_touch(3, center, true)
		await _wait_frames(2)
		_drag(3, center + Vector2(TouchJoystick.RING * k * push, 0.0))
		await _wait_frames(15)
		var moved := angler.pos2() - from
		walked.append(moved.length())
		_check("halkayı %%%d sağa it → ekranın sağına yürür (%.2f m)" % [int(push * 100), moved.length()],
				moved.length() > 0.2 and moved.normalized().dot(screen_right) > 0.85)
		_touch(3, center + Vector2(TouchJoystick.RING * k * push, 0.0), false)
		await _wait_frames(3)
		var stopped := angler.pos2()
		await _wait_frames(6)
		_check("bırakınca durur", angler.pos2().distance_to(stopped) < 0.02 and not stick.active())
	_check("az itince yavaş yürür (%.2f < %.2f m)" % [walked[1], walked[0]], walked[1] < walked[0] * 0.75)
	# Kutunun köşesi halkanın dışında: dokunuş oyuna geçer (karaysa yürür, suysa atar).
	var corner := rect.position + Vector2(14.0, 14.0) * k
	var p: Vector2 = main.call("ground_point", corner)
	var before := angler.pos2()
	await _tap(corner)
	await _wait_frames(6)
	var passed := angler.is_walking() or angler.pos2().distance_to(before) > 0.05 \
			or _state() != FishingSession.State.IDLE
	_check("halkanın dışına (kutunun köşesi) dokunmak oyuna geçer (%s)" % ("kara" if lake.is_walkable(p) else "su"),
			passed)
	await _wait_until(func() -> bool: return not angler.is_walking(), 6.0)
	if _state() != FishingSession.State.IDLE:
		await _tap(Vector2(400, 380))
		await _wait_state(FishingSession.State.IDLE, 4.0)
	# Defter açıkken halka çalışmaz.
	var book: BookPanel = main.get("book_panel")
	await _tap(hud.book_button.get_global_rect().get_center())
	await _wait_frames(3)
	var held := angler.pos2()
	_touch(3, center, true)
	await _wait_frames(2)
	_drag(3, center + Vector2(TouchJoystick.RING * k, 0.0))
	await _wait_frames(10)
	_touch(3, center + Vector2(TouchJoystick.RING * k, 0.0), false)
	await _wait_frames(2)
	_check("defter açıkken halka çalışmaz", book.visible and angler.pos2().distance_to(held) < 0.02)
	await _tap(book.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	await _shot("01b_yurume_halkasi")


## Akvaryum (Dalga 5): bkz. dosyanın başı. Saat bot süresince sabit (fixed_unix): kutu yalnızca bot saati
## ileri alınca dolar.
func _play_aquarium() -> void:
	_use_save(5)
	var db := GameState.db
	var save := GameState.save
	var clock := GameState.clock
	var start := clock.now_unix()
	clock.fixed_unix = start
	var shop: ShopStall = main.get("shop")
	var shop_panel: ShopPanel = main.get("shop_panel")
	var panel: AquariumPanel = main.get("aquarium_panel")
	var camera: Camera3D = main.get("camera")
	GameState.changed.emit()
	await _wait(1.5)
	var dock_start := _angler().pos2()
	# 1) Boş tank: dükkânın yanındaki büyük tankta balık yok; Nine'nin önüne gel, tanka dokun → panel, "Tank boş",
	# TOPLA pasif. (Yapı 4: tank büyüdü, dükkânın solunda, kıyı yolunun öte yanında: Nine'nin önünden görünür.)
	_check("boş defterde dükkânın tankı boş", shop.tank_fish_count() == 0)
	var sell_spot: Vector2 = main.call("_sell_spot")
	_angler().place(sell_spot)
	await _wait(1.2)
	var rect := shop.tank_screen_rect(camera)
	print("AKVARYUM tank ekranda %s (Nine'nin önünde)" % str(rect))
	_check("tank Nine'nin önünden ekranda ve büyük (%.0f×%.0f)" % [rect.size.x, rect.size.y],
			get_viewport().get_visible_rect().encloses(rect) and minf(rect.size.x, rect.size.y) >= 120.0)
	await _tap(rect.get_center())
	await _wait_frames(3)
	_check("tanka dokun → Akvaryum paneli (dükkân değil)", panel.visible and not shop_panel.visible)
	_check("boş tankta balık yok, yazı ve TOPLA pasif", panel.swimmer_count() == 0
			and tr("UI_AQUARIUM_EMPTY") in _texts_in(panel)
			and (panel.find_child("Button_collect", true, false) as Button).disabled)
	await _wait(0.4)
	await _shot("01_bos_tank")
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	# 2) Türler deftere girer (mersin satılmaz: tanka girmez); tezgâhın tankında en değerli beşi.
	var catches := [["rudd", 27], ["carp", 71], ["perch", 38], ["pike", 104], ["tench", 49], ["silverside", 15],
			["bream", 52], ["wels", 190], ["golden_carp", 66], ["crayfish", 12], ["sturgeon", 170]]
	for c: Array in catches:
		Records.add(save.records, str(c[0]), int(c[1]), 3, start)
	var tank := Aquarium.fish(db, save)
	await _wait(1.3)
	_check("dükkânın tankında %d balık (en çok %d)" % [shop.tank_fish_count(), ShopStall.TANK_SHOWN],
			shop.tank_fish_count() == mini(tank.size(), ShopStall.TANK_SHOWN))
	_check("mersin tanka girmez (%d tür)" % tank.size(), tank.size() == catches.size() - 1)
	var wels := 0.0
	for place in shop.tank_fish_layout():
		if str(place["id"]) == "wels":
			wels = float(place["length"])
	_check("büyük tankta yayın gerçek boyunda (%.2f m, 190 cm)" % wels, absf(wels - 1.9) < 0.01)
	_angler().place(dock_start)
	await _wait(1.2)
	var dock := await _measure_draws()
	print("ÇİZİM iskelede akvaryumla: %d çizim, %d üçgen" % [int(dock["draws"]), int(dock["primitives"])])
	_check("ÇİZİM iskelede akvaryumla: %d (≤%d)" % [int(dock["draws"]), TOUR_DRAWS], int(dock["draws"]) <= TOUR_DRAWS)
	await _shot("02_iskele")
	_angler().place(sell_spot)
	await _wait(1.2)
	await _shot("02b_nine_onu")
	main.set("bot_camera", true)
	_frame_on(shop.tank_point() + Vector3(0.0, -0.3, 0.0), 0.55)
	await _wait(0.3)
	await _shot("03_tank_yakin")
	main.set("bot_camera", false)
	await _wait(0.6)
	# 3) Panel: her türün en irisi yüzer; 3 saat sonra kutu üst sınırda.
	save.aquarium_box = 0
	save.aquarium_unix = start
	clock.fixed_unix = start + 3 * 3600
	await _tap(shop.tank_screen_rect(camera).get_center())
	await _wait(1.2)
	var cap := Aquarium.cap_coins(db, save)
	var box_label := panel.find_child("Box", true, false) as Label
	_check("panel açık ve küçülmeden sığar (ölçek %.3f)" % panel.fit_scale(), panel.visible and panel.fit_scale() > 0.999
			and _panel_inside(panel))
	_check("tankta %d balık yüzer" % panel.swimmer_count(), panel.swimmer_count() == tank.size())
	_check("tür sayısı %d/%d" % [tank.size(), Aquarium.capacity(db)],
			("%d/%d" % [tank.size(), Aquarium.capacity(db)]) in _texts_in(panel))
	_check("3 saat sonra kutu üst sınırda: %s para (%d)" % [box_label.text, cap],
			box_label.text == UiKit.format_int(cap) and tr("UI_AQUARIUM_FULL") in _texts_in(panel))
	var collect := panel.find_child("Button_collect", true, false) as Button
	var r := collect.get_global_rect()
	_check("TOPLA büyük (%.0f×%.0f)" % [r.size.x, r.size.y], minf(r.size.x, r.size.y) >= 121.5 and not collect.disabled)
	await _wait(1.0)
	await _shot("04_akvaryum")
	await _check_tank_focus(panel)
	var coins := save.coins
	await _tap_control(collect)
	await _wait_frames(3)
	_check("TOPLA → +%d para, kutu boş" % cap, save.coins == coins + cap and box_label.text == "0" and collect.disabled
			and int(save.stats.get("aquarium_coins", 0)) == cap)
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	# 4) Dükkân: Nine'ye dokun → dükkân açılır (akvaryum değil), kutu kendiliğinden toplanır; tanka dokunmuş oyuncuya
	# Nine "tanka dokun" demez, ziyaretçilerin bıraktığı parayı söyler.
	var nine := _nine()
	clock.fixed_unix = start + 3 * 3600 + 1800
	var half := Aquarium.pending(db, save, clock.fixed_unix)
	coins = save.coins
	await _tap(_screen(nine.head_point()))
	await _wait_frames(3)
	_check("Nine'ye dokun → dükkân (akvaryum değil)", shop_panel.visible and not panel.visible)
	_check("dükkânda kutu toplanır: +%d" % half, half > 0 and save.coins == coins + half and save.aquarium_box < Aquarium.UNIT)
	_check("tankı bulan oyuncuya Nine tanka dokunmayı söylemez, parayı söyler",
			str(shop_panel.get("_line_key")) == "UI_NINE_AQUARIUM_COINS")
	await _wait(0.4)
	await _shot("05_dukkan_nine")
	await _tap(shop_panel.close_button.get_global_rect().get_center())
	await _wait(1.0)
	# 5) Bir saat sonra yine: Nine bıraktıkları parayı söyler.
	clock.fixed_unix += 3600
	var hour := Aquarium.pending(db, save, clock.fixed_unix)
	coins = save.coins
	await _tap(_screen(nine.head_point()))
	await _wait_frames(3)
	_check("sonraki seferde Nine parayı söyler: +%d" % hour, hour > 0 and save.coins == coins + hour
			and str(shop_panel.get("_line_key")) == "UI_NINE_AQUARIUM_COINS"
			and (tr("UI_NINE_AQUARIUM_COINS") % UiKit.format_int(hour)) in _texts_in(shop_panel))
	await _wait(0.4)
	await _shot("06_dukkan_para")
	await _tap(shop_panel.close_button.get_global_rect().get_center())
	await _wait(0.5)
	# 6) Tanka hiç dokunmamış oyuncu (bayrak yok): Nine ilk seferde tanka dokunmayı söyler, bir kez.
	save.flags.erase("told_aquarium")
	clock.fixed_unix += 1200
	await _tap(_screen(nine.head_point()))
	await _wait_frames(3)
	_check("tanka dokunmamış oyuncuya Nine bir kez tanka dokunmayı söyler", shop_panel.visible
			and str(shop_panel.get("_line_key")) == "UI_NINE_AQUARIUM" and bool(save.flags.get("told_aquarium", false)))
	await _wait(0.4)
	await _shot("07_dukkan_ilk")
	await _tap(shop_panel.close_button.get_global_rect().get_center())
	await _wait(0.5)
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Akvaryum panelinde balığa dokun (yapı 4; testçi: "tanktaki balığa basınca ismi, özelliği ve yakınlaşma"): kamera
## yaklaşır, şeritte adı, düğmeler büyük; DEFTER → defter o türün sayfasında, kapanınca akvaryum döner; boşluğa dokununca
## geri çekilir.
func _check_tank_focus(panel: AquariumPanel) -> void:
	var tank := panel.find_child("Tank", true, false) as AquariumTank
	var book: BookPanel = main.get("book_panel")
	if tank == null or tank.swimmer_count() == 0:
		_results.append("akvaryumda balık yok: yakınlaşma denenmedi")
		return
	# En iri balık (yayın): dokunması kolay.
	var index := 0
	var ids: PackedStringArray = tank.get("_ids")
	for i in ids.size():
		if ids[i].begins_with("wels:"):
			index = i
	var fish_id := ids[index].get_slice(":", 0)
	await _tap(tank.get_global_transform_with_canvas() * tank.fish_point(index))
	await _wait(1.4)
	var strip := tank.strip()
	var name_label := strip.find_child("FishName", true, false) as Label
	_check("balığa dokun → yakınlaşır (%.1f m), şeritte adı: %s" % [tank.camera_distance(), name_label.text],
			tank.focused_index() == index and strip.visible and tank.camera_distance() < AquariumTank.CAMERA_Z - 1.5
			and name_label.text == UiKit.upper(tr("FISH_" + fish_id)))
	var book_button := strip.find_child("Button_book", true, false) as Button
	var unfocus := strip.find_child("Button_unfocus", true, false) as Control
	var small := 0
	for b: Control in [book_button, unfocus]:
		var r := b.get_global_rect()
		if minf(r.size.x, r.size.y) * panel.fit_scale() < 121.5:
			small += 1
	_check("şeridin düğmeleri büyük (DEFTER ve ✕) ve şerit tankın içinde", small == 0
			and tank.get_global_rect().encloses(strip.get_global_rect()))
	await _shot("04b_balik_yakin")
	# Balık yüzdükçe kamera izler: bir süre sonra da o balık seçili.
	await _wait(2.0)
	_check("kamera balığı izler (hâlâ seçili, yakın)", tank.focused_index() == index
			and tank.camera_distance() < AquariumTank.CAMERA_Z - 1.5)
	await _tap_control(book_button)
	await _wait(0.8)
	_check("DEFTER → defter o balığın sayfasında, akvaryum kapalı", book.visible and not panel.visible
			and str(book.get("_selected")) == fish_id)
	await _shot("04c_defter")
	await _tap(book.close_button.get_global_rect().get_center())
	await _wait(1.0)
	_check("defter kapanınca akvaryum yine açık, yakınlaşma bitti", panel.visible and not book.visible
			and tank.focused_index() < 0 and not strip.visible)
	# Yine dokun, sonra boşluğa: geri çekilir.
	await _tap(tank.get_global_transform_with_canvas() * tank.fish_point(index))
	await _wait(0.8)
	var focused := tank.focused_index() == index
	var empty := tank.get_global_transform_with_canvas() * Vector2(tank.size.x * 0.5, 30.0)
	if tank.fish_at(Vector2(tank.size.x * 0.5, 30.0)) >= 0:
		empty = tank.get_global_transform_with_canvas() * Vector2(30.0, 30.0)
	await _tap(empty)
	await _wait(1.2)
	_check("boşluğa dokun → geri çekilir (%.1f m)" % tank.camera_distance(), focused and tank.focused_index() < 0
			and not strip.visible and tank.camera_distance() > AquariumTank.CAMERA_Z - 0.3)


## Reklamlar (A2): bkz. dosyanın başı. Sahte sağlayıcı (Ads.use_fake): ekranda kısa bir "deneme reklamı" kartı.
func _play_ads() -> void:
	_use_save(2)
	_roomy_bucket()
	var db := GameState.db
	var save := GameState.save
	var clock := GameState.clock
	var start := clock.now_unix()
	clock.fixed_unix = start
	var notice: AdNoticePanel = main.get("ad_notice")
	var offer: AdOfferPanel = main.get("ad_offer")
	var shop: ShopPanel = main.get("shop_panel")
	Ads.use_fake("reward")
	# Oyuncu istatistikleri (1.2.1): botta kapalı; burada deneme kipinde açılır (raporlar gönderilmez, birikir).
	Stats.use_fake()
	# 1) "Reklamlar hakkında" kartı oyunun ilk sakin anında, ısınmadan önce de (Apple 22 Kasım 2026, 2.1: ATT
	# penceresini 3. balıktan sonra bulamadı; Kazı 0.14.1 gibi oyunun başında). Kart açılmadan reklamlar başlamaz.
	var shown := await _wait_until(func() -> bool: return notice.visible, 3.0)
	var reports_before := Stats.fake_reports.size()
	await _wait(0.4)
	_check("kart açılmadan istatistik raporu gitmez (%d rapor); kart satırı gösterince görüldü" % reports_before,
			reports_before == 0 and StatsRules.is_told(StatsRules.state(save.settings)))
	_check("\"Reklamlar hakkında\" kartı oyunun başında, ısınmadan önce (%d balık; ilk kez, reklamlar başlamadı)"
			% save.catches, shown and not notice.info and save.catches < AdRules.WARMUP_CATCHES and not Ads.started
			and tr("UI_ADS_NOTICE_BODY") in _texts_in(notice))
	_check("bildirim kartı küçülmeden sığar (ölçek %.3f)" % notice.fit_scale(), notice.fit_scale() > 0.999
			and _panel_inside(notice))
	_check("kartta politika ve ANLADIM; reklam seçimleri ve lisanslar yok", notice.policy_button.visible
			and notice.ok_button.visible and not notice.choices_button.visible and not notice.licenses_button.visible)
	_check("kartta oyun istatistiklerinin satırı: ne toplandığı, oyuncu numarası, AÇIK", notice.stats_row.visible
			and tr("UI_STATS_NOTICE") in _texts_in(notice) and Stats.short_id().length() == 8
			and (tr("UI_STATS_ID") % Stats.short_id()) in _texts_in(notice)
			and notice.stats_button.text == UiKit.upper(tr("UI_ON")))
	_check_panel_buttons(notice, "bildirim kartının düğmeleri")
	await _shot("01_bildirim")
	await _tap_control(notice.ok_button)
	await _wait_frames(3)
	_check("ANLADIM → kart kapanır, reklamlar başlar, kayıtta görüldü", not notice.visible and Ads.started
			and AdRules.notice_seen(AdRules.state(save.settings)))
	await _wait(1.0)
	_check("bildirim bir kez (yeniden açılmaz)", not notice.visible)
	# 2) Teklifler ve geçiş reklamı yine ısınmayı bekler (AdRules.WARMUP_CATCHES balık).
	_check("ısınmadan önce (%d balık) teklif yok" % save.catches, Ads.rewarded_ready()
			and not Ads.offer_ok(AdRules.SELL) and not Ads.interstitial_due())
	save.catches = AdRules.WARMUP_CATCHES
	# 3) Satış: kova Nine'de satılır → Kova sekmesinde "Reklam izle: 2 katı"; reklam açıkken oyun durur ve ses kısılır.
	for c: Array in [["carp", 60], ["perch", 34], ["tench", 45], ["bream", 50]]:
		Bucket.add(db, save, str(c[0]), int(c[1]), 2)
	GameState.changed.emit()
	await _tap(_screen(_nine().head_point()))
	await _wait_frames(4)
	var sell := shop.find_child("SellAll", true, false) as Button
	_check("Nine'ye dokun → dükkân Kova sekmesinde, HEPSİNİ SAT", shop.visible and sell != null)
	if sell != null:
		await _tap_control(sell)
	await _wait_frames(3)
	var earned := int(shop.get("_ad_sale"))
	var ad_sell := shop.ad_sell_button
	_check("satıştan sonra \"Reklam izle: 2 katı +%d\" (büyük, güvenli alanda)" % earned, earned > 0
			and ad_sell != null and ad_sell.is_visible_in_tree()
			and ad_sell.text == UiKit.upper(tr("UI_AD_DOUBLE") % UiKit.format_int(earned)))
	_check("dükkân teklifle küçülmeden sığar (ölçek %.3f)" % shop.fit_scale(), shop.fit_scale() > 0.999
			and _panel_inside(shop))
	_check_panel_buttons(shop, "dükkânın düğmeleri (teklifle)")
	await _shot("02_satis_teklif")
	var coins := save.coins
	var steps := _session().steps
	if ad_sell != null:
		await _tap_control(ad_sell)
	await _wait(0.5)
	var paused := get_tree().paused and AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Master")) and Ads.showing
	await _shot("03_deneme_reklami")
	await _wait_until(func() -> bool: return not Ads.showing, 4.0)
	await _wait_frames(3)
	_check("reklam açıkken oyun durur, ses kısılır (oturum %d adım ilerledi)" % (_session().steps - steps), paused)
	_check("reklamdan sonra satışın parası bir kez daha: +%d, teklif gider, Nine söyler" % earned,
			save.coins == coins + earned and shop.ad_sell_button == null and Ads.fake_rewarded_shown == 1
			and str(shop.get("_line_key")) == "UI_NINE_AD_SOLD" and not get_tree().paused)
	await _shot("04_satis_odul")
	# Satış beklemesi (AdRules.SELL_COOLDOWN): hemen ikinci satışta teklif yok.
	Bucket.add(db, save, "carp", 64, 2)
	Bucket.add(db, save, "tench", 47, 2)
	shop.refresh()
	sell = shop.find_child("SellAll", true, false) as Button
	if sell != null:
		await _tap_control(sell)
	await _wait_frames(3)
	_check("satış beklemesinde ikinci teklif yok", int(shop.get("_ad_sale")) > 0 and shop.ad_sell_button == null)
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait(0.6)
	# 4) Akvaryum: kutu dolu → tanka dokun → "Reklam izle: 2 katı" → kutu 2 katıyla.
	var aquarium: AquariumPanel = main.get("aquarium_panel")
	var stall: ShopStall = main.get("shop")
	for c: Array in [["rudd", 27], ["carp", 71], ["perch", 38], ["pike", 104], ["tench", 49], ["bream", 52]]:
		Records.add(save.records, str(c[0]), int(c[1]), 3, start)
	save.aquarium_box = 0
	save.aquarium_unix = start
	clock.fixed_unix = start + 3 * 3600
	var cap := Aquarium.cap_coins(db, save)
	await _wait(1.3)
	await _tap(stall.tank_screen_rect(main.get("camera")).get_center())
	await _wait(1.0)
	_check("tanka dokun → akvaryumda \"Reklam izle: 2 katı +%d\"" % cap, aquarium.visible and aquarium.ad_offered()
			and aquarium.ad_button.text == UiKit.upper(tr("UI_AD_DOUBLE") % UiKit.format_int(cap)))
	_check("akvaryum teklifle küçülmeden sığar (ölçek %.3f)" % aquarium.fit_scale(), aquarium.fit_scale() > 0.999
			and _panel_inside(aquarium))
	_check_panel_buttons(aquarium, "akvaryumun düğmeleri (teklifle)")
	await _shot("05_akvaryum_teklif")
	coins = save.coins
	await _tap_control(aquarium.ad_button)
	await _wait_until(func() -> bool: return Ads.showing, 1.0)
	await _wait_until(func() -> bool: return not Ads.showing, 4.0)
	await _wait_frames(3)
	_check("akvaryumun reklamından sonra kutu 2 katıyla: +%d" % (2 * cap), save.coins == coins + 2 * cap
			and Aquarium.pending(db, save, clock.fixed_unix) == 0 and not aquarium.ad_offered()
			and Ads.fake_rewarded_shown == 2)
	await _tap(aquarium.close_button.get_global_rect().get_center())
	await _wait(0.6)
	# 5) Dede'nin isteği biter (geliştirme düğmesinin yolu) → olta boşken teklif kartı → reklam → para bir kez daha.
	save.xp = maxi(save.xp, db.rank_xp[1])
	# Yuvalar yeni günde dolar (Requests.refill: request_day bugünden önce); saat donuk, bugün 0.
	save.request_day = -1
	main.call("_refill_requests")
	main.call("_debug_finish_request")
	var paid := int(main.get("_ad_request_coins"))
	var asked := await _wait_until(func() -> bool: return offer.visible, 3.0)
	_check("istek bitince teklif kartı: \"Reklam izle: 2 katı +%d\"" % paid, asked and paid > 0
			and offer.place == AdRules.REQUEST
			and offer.offer_button.text == UiKit.upper(tr("UI_AD_DOUBLE") % UiKit.format_int(paid)))
	_check("istek kartı küçülmeden sığar (ölçek %.3f)" % offer.fit_scale(), offer.fit_scale() > 0.999 and _panel_inside(offer))
	_check_panel_buttons(offer, "istek kartının düğmeleri")
	await _wait(0.4)
	await _shot("06_istek_teklif")
	coins = save.coins
	await _tap_control(offer.offer_button)
	await _wait_until(func() -> bool: return Ads.showing, 1.0)
	await _wait_until(func() -> bool: return not Ads.showing, 4.0)
	await _wait_frames(3)
	_check("isteğin reklamından sonra +%d, kart kapanır" % paid, save.coins == coins + paid and not offer.visible)
	await _wait(2.5)
	# 6) Kaçan Nadir turna: 0,5 sn sonra teklif kartı (resmi, nadirliği, adı) → reklam → tutulur. Balıkçı iskelenin
	# ucunda, suya dönük (controls botunun atış yeri).
	var angler := _angler()
	angler.place(Vector2(0.0, 4.0))
	angler.face_now(Vector2(0.0, -1.0))
	(main.get("camera") as FollowCamera).snap(main.call("_focus"))
	await _wait(0.5)
	var pike := _shadow_at(Vector2(1.0, -3.2), Vector2(0, 1), "pike", 150000)
	var lost := await _lose_fish(Vector2(1.0, -1.0))
	var quick := await _wait_until(func() -> bool: return offer.visible, 1.5)
	_check("Nadir turna kaçınca (%s) teklif kartı" % lost, lost == "snapped" and quick and offer.place == AdRules.RESCUE
			and (tr("UI_AD_RESCUE_TEXT") % tr("FISH_pike")) in _texts_in(offer))
	_check("kurtarma kartı küçülmeden sığar (ölçek %.3f)" % offer.fit_scale(), offer.fit_scale() > 0.999 and _panel_inside(offer))
	_check_panel_buttons(offer, "kurtarma kartının düğmeleri")
	var steps_open := _session().steps
	await _wait(0.6)
	_check("kart açıkken oyun donar (olta kaçışın beklemesinde)", _session().steps == steps_open
			and _state() == FishingSession.State.LOST)
	await _shot("07_kurtar_teklif")
	var bucket_size := save.bucket.size()
	await _tap_control(offer.offer_button)
	await _wait_until(func() -> bool: return Ads.showing, 1.0)
	await _wait_until(func() -> bool: return not Ads.showing, 4.0)
	var caught := await _wait_until(func() -> bool: return _state() == FishingSession.State.CAUGHT, 2.0)
	var card: FishCard = main.get("card")
	await _wait_until(func() -> bool: return card.visible, 3.0)
	_check("reklamla turna tutulur (kart, kova, defter; aynı gölge %d)" % pike.id, caught and card.visible
			and str(_session().last_catch.get("fish", "")) == "pike" and bool(_session().last_catch.get("rescued", false))
			and save.bucket.size() == bucket_size + 1 and int((save.records.get("pike", {}) as Dictionary).get("count", 0)) >= 2)
	await _wait(0.6)
	await _shot("08_kurtarildi")
	await _wait(FishCard.MIN_OPEN)
	if card.ok_button != null:
		await _tap(card.ok_button.get_global_rect().get_center())
	await _wait_state(FishingSession.State.IDLE, 3.0)
	await _wait(2.0)
	# 7) Sıradan balık kaçınca teklif yok.
	_shadow_at(Vector2(-1.0, -3.2), Vector2(0, 1), "rudd", 300000)
	lost = await _lose_fish(Vector2(-1.0, -1.0))
	await _wait(1.0)
	_check("Sıradan kızılkanat kaçınca (%s) teklif yok" % lost, lost == "snapped" and not offer.visible)
	await _wait_state(FishingSession.State.IDLE, 3.0)
	# 8) Reklam yarıda kalır: ödül yok, bildirim.
	Ads.use_fake("fail")
	_shadow_at(Vector2(0.0, -3.2), Vector2(0, 1), "pike", 150000)
	lost = await _lose_fish(Vector2(0.0, -1.0))
	await _wait_until(func() -> bool: return offer.visible, 1.5)
	bucket_size = save.bucket.size()
	if offer.visible:
		await _tap_control(offer.offer_button)
	await _wait_until(func() -> bool: return Ads.showing, 1.0)
	await _wait_until(func() -> bool: return not Ads.showing, 4.0)
	var toast: Label = _hud().get("_toast")
	var told := await _wait_until(func() -> bool:
		return toast.is_visible_in_tree() and toast.text == UiKit.upper(tr("UI_AD_NO_REWARD")), 3.0)
	_check("reklam yarıda kalınca ödül yok, bildirim", told and not offer.visible and save.bucket.size() == bucket_size
			and _state() != FishingSession.State.CAUGHT)
	await _shot("09_yarida")
	Ads.use_fake("reward")
	await _wait_state(FishingSession.State.IDLE, 3.0)
	await _wait(1.0)
	# 9) Geçiş reklamı: ilk 20 dakikada yok; sonra harita geçişinde ekran karanlıkken; 8 dakika dolmadan yine yok; çayda.
	var st := AdRules.state(save.settings)
	var fade: Fade = main.get("fade")
	main.call("_travel", "reeds")
	await _wait_until(func() -> bool: return not fade.busy(), 3.0)
	_check("ilk 20 dakikada geçiş reklamı yok (oyun %.0f sn)" % AdRules.play_time(st), Ads.fake_interstitials_shown == 0)
	await _wait(0.8)
	AdRules.add_play(st, AdRules.INTERSTITIAL_GRACE)
	main.call("_travel", "dock_cove")
	var dark_ad := await _wait_until(func() -> bool: return Ads.showing, 2.0)
	var dark := fade.busy() and fade.color.a > 0.99
	await _shot("10_gecis_reklami")
	await _wait_until(func() -> bool: return not Ads.showing and not fade.busy(), 5.0)
	_check("20 dakikadan sonra harita geçişinde, ekran karanlıkken geçiş reklamı", dark_ad and dark
			and Ads.fake_interstitials_shown == 1)
	await _wait(0.8)
	main.call("_travel", "reeds")
	await _wait_until(func() -> bool: return not fade.busy(), 3.0)
	_check("8 dakika dolmadan yine yok", Ads.fake_interstitials_shown == 1)
	await _wait(0.8)
	AdRules.add_play(st, AdRules.INTERSTITIAL_GAP)
	save.catches += 1
	main.call("_on_tea")
	await _wait_until(func() -> bool: return Ads.showing, 2.0)
	await _wait_until(func() -> bool: return not Ads.showing and not fade.busy(), 5.0)
	_check("çayda da (8 dakika sonra)", Ads.fake_interstitials_shown == 2)
	# Satışa gidişte (Ersin, 27 Kasım 2026; Kazı'nın yüzeye çıkışı gibi): SAT'la uzaktan Nine'ye giderken ekran
	# karanlıkken; dükkân açılır, satış ve kapanış ikinci reklam getirmez (8 dakika).
	main.call("_travel", "reeds")
	await _wait_until(func() -> bool: return not fade.busy(), 3.0)
	await _wait(0.8)
	AdRules.add_play(st, AdRules.INTERSTITIAL_GAP)
	for c: Array in [["carp", 58], ["perch", 33]]:
		Bucket.add(db, save, str(c[0]), int(c[1]), 2)
	GameState.changed.emit()
	main.call("_go_sell")
	var sell_ad := await _wait_until(func() -> bool: return Ads.showing, 2.0)
	var sell_dark := fade.busy() and fade.color.a > 0.99
	await _wait_until(func() -> bool: return not Ads.showing and not fade.busy() and shop.visible, 6.0)
	_check("SAT'la uzaktan satışa giderken, ekran karanlıkken geçiş reklamı; sonra dükkân", sell_ad and sell_dark
			and Ads.fake_interstitials_shown == 3 and shop.visible)
	sell = shop.find_child("SellAll", true, false) as Button
	if sell != null:
		await _tap_control(sell)
	await _wait_frames(3)
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait(1.2)
	_check("o satışın dükkânı kapanınca ikinci reklam yok (8 dakika)", not shop.visible and not fade.busy()
			and Ads.fake_interstitials_shown == 3)
	# İskelede Nine'nin yanında satan: satıştan sonra dükkân kapanınca ekran kararır, reklam karanlıkta.
	AdRules.add_play(st, AdRules.INTERSTITIAL_GAP)
	for c: Array in [["tench", 44], ["bream", 51]]:
		Bucket.add(db, save, str(c[0]), int(c[1]), 2)
	GameState.changed.emit()
	await _tap(_screen(_nine().head_point()))
	await _wait_frames(4)
	sell = shop.find_child("SellAll", true, false) as Button
	if sell != null:
		await _tap_control(sell)
	await _wait_frames(3)
	_check("iskelede satışta geçiş reklamı yok (dükkân açık)", shop.visible and Ads.fake_interstitials_shown == 3)
	await _tap(shop.close_button.get_global_rect().get_center())
	var close_ad := await _wait_until(func() -> bool: return Ads.showing, 2.0)
	var close_dark := fade.busy() and fade.color.a > 0.99
	await _wait_until(func() -> bool: return not Ads.showing and not fade.busy(), 5.0)
	_check("iskelede satıştan sonra dükkân kapanınca, ekran karanlıkken geçiş reklamı", close_ad and close_dark
			and Ads.fake_interstitials_shown == 4)
	# Satışsız açılıp kapanan dükkân reklam getirmez.
	AdRules.add_play(st, AdRules.INTERSTITIAL_GAP)
	await _wait(0.8)
	await _tap(_screen(_nine().head_point()))
	await _wait_frames(4)
	var opened := shop.visible
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait(1.2)
	_check("satış yapmadan kapanan dükkân reklam getirmez", opened and not shop.visible and not fade.busy()
			and Ads.fake_interstitials_shown == 4)
	main.call("_travel", "dock_cove")
	await _wait_until(func() -> bool: return not fade.busy(), 3.0)
	await _wait(1.0)
	# 10) Ayarlar: Dil satırında GİZLİLİK → kart bilgi olarak; LİSANSLAR → lisanslar.
	var settings: SettingsPanel = main.get("settings_panel")
	var license: LicensePanel = main.get("license_panel")
	Ads.fake_privacy = true
	await _tap_control(_hud().settings_button)
	await _wait_frames(3)
	var privacy := settings.find_child("Privacy", true, false) as Button
	_check("ayarlarda GİZLİLİK; panel küçülmeden sığar (ölçek %.3f)" % settings.fit_scale(), privacy != null
			and privacy.is_visible_in_tree() and settings.fit_scale() > 0.999 and _panel_inside(settings))
	_check_panel_buttons(settings, "ayarların düğmeleri")
	await _shot("11_ayarlar")
	if privacy != null:
		await _tap_control(privacy)
	await _wait_frames(3)
	_check("GİZLİLİK → kart bilgi olarak: politika, reklam seçimleri, lisanslar (ANLADIM yok)", notice.visible
			and notice.info and notice.policy_button.visible and notice.choices_button.visible
			and notice.licenses_button.visible and not notice.ok_button.visible and settings.visible)
	_check("bilgi kartı küçülmeden sığar (ölçek %.3f)" % notice.fit_scale(), notice.fit_scale() > 0.999 and _panel_inside(notice))
	_check_panel_buttons(notice, "bilgi kartının düğmeleri")
	var sent_before := Stats.fake_reports.size()
	_check("istatistik raporları gidiyor (%d rapor; alanlar tam, rütbe ve türler kayıttan)" % sent_before,
			sent_before > 0 and (Stats.fake_reports.back()["p"] as Dictionary).size() == StatsRules.FIELDS.size()
			and int((Stats.fake_reports.back()["p"] as Dictionary)["rank"]) == Rank.rank(db, save)
			and int((Stats.fake_reports.back()["p"] as Dictionary)["ads_rewarded"]) > 0)
	await _tap_control(notice.stats_button)
	await _wait_frames(3)
	_check("İSTATİSTİK KAPALI: düğme KAPALI, kayıtta kapalı", notice.stats_button.text == UiKit.upper(tr("UI_OFF"))
			and not Stats.allowed() and StatsRules.is_off(StatsRules.state(save.settings)) and notice.visible)
	Stats.request_send()
	await _wait(StatsRules.MIN_GAP + 1.0)
	_check("kapalıyken rapor gitmez", Stats.fake_reports.size() == sent_before)
	await _shot("12_gizlilik_kapali")
	await _tap_control(notice.stats_button)
	await _wait_frames(3)
	_check("yeniden AÇIK", notice.stats_button.text == UiKit.upper(tr("UI_ON")) and Stats.allowed())
	await _wait(0.4)
	await _shot("12_gizlilik")
	await _tap_control(notice.licenses_button)
	await _wait_frames(3)
	var all := license.all_text()
	_check("LİSANSLAR → Godot, yazı tipleri, kitaplıklar, Google, FreeType", license.visible
			and all.contains("Godot Engine") and all.contains("Luckiest Guy") and all.contains("Baloo 2")
			and all.contains("Poing Studios AdMob Plugin") and all.contains(tr("UI_LICENSES_GOOGLE"))
			and all.contains("The FreeType Project"))
	_check("lisanslar küçülmeden sığar (ölçek %.3f)" % license.fit_scale(), license.fit_scale() > 0.999 and _panel_inside(license))
	var expat := license.license_button("Expat")
	var before := license.all_text().length()
	if expat != null:
		# Liste uzun: düğme kaydırılıp görünür yapılır (ekranın dışındaki düğmeye dokunulmaz).
		(license.get("_scroll") as ScrollContainer).ensure_control_visible(expat)
		await _wait_frames(3)
		await _tap_control(expat)
	await _wait_frames(3)
	_check("lisansın adına dokununca tam metni açılır", expat != null and license.all_text().length() > before + 500)
	await _wait(0.4)
	await _shot("13_lisanslar")
	await _tap(license.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("lisanslar kapanınca kart açık", not license.visible and notice.visible)
	await _tap(notice.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	_check("kart kapanınca ayarlar açık, reklamlar yeniden başlamaz", not notice.visible and settings.visible)
	await _tap(settings.close_button.get_global_rect().get_center())
	await _wait(0.6)
	# 11) Kartı eski sürümde görmüş oyuncu (1.2.1): istatistik satırını görmediyse kart bir kez, ANLADIM'la açılır.
	StatsRules.state(save.settings)["told"] = false
	main.set("_stats_notice_shown", false)
	var sent_old := Stats.fake_reports.size()
	var again := await _wait_until(func() -> bool: return notice.visible, 8.0)
	await _wait(0.4)
	_check("eski oyuncuya istatistik kartı bir kez: satır, politika ve ANLADIM; lisanslar ve reklam seçimleri yok",
			again and notice.stats_intro and notice.stats_row.visible and notice.ok_button.visible
			and notice.policy_button.visible and not notice.licenses_button.visible and not notice.choices_button.visible)
	_check("istatistik kartı küçülmeden sığar (ölçek %.3f)" % notice.fit_scale(), notice.fit_scale() > 0.999
			and _panel_inside(notice))
	_check("kart görülmeden rapor gitmedi; görünce görüldü", Stats.fake_reports.size() == sent_old
			and StatsRules.is_told(StatsRules.state(save.settings)))
	await _shot("14_istatistik_karti")
	await _tap_control(notice.ok_button)
	await _wait(1.0)
	_check("ANLADIM → kart kapanır, reklamlar sürer", not notice.visible and Ads.started)
	var resumed := await _wait_until(func() -> bool: return Stats.fake_reports.size() > sent_old,
			StatsRules.MIN_GAP + 2.0)
	_check("kart görülünce raporlar yeniden gider", resumed)
	await _wait(6.0)
	_check("istatistik kartı bir kez", not notice.visible)
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Gölge atış noktasının önünde (bot koydu): atar, ısırınca basılı tutar, çekişmede misina kopar (bot makaranın
## sınırını aşar). Döner: kaçışın nedeni (session.last_loss).
func _lose_fish(cast_at: Vector2) -> String:
	await _tap_world(cast_at)
	await _wait_state(FishingSession.State.BITING, 20.0)
	_touch(1, Vector2(260, 520), true)
	await _wait_frames(2)
	if _state() == FishingSession.State.FIGHTING and _session().reel != null:
		_session().reel.over = 1_000_000
	await _wait_until(func() -> bool: return _state() != FishingSession.State.FIGHTING, 3.0)
	_touch(1, Vector2(260, 520), false)
	await _wait_frames(2)
	return _session().last_loss


## Mağaza ekran görüntüleri (A4): bkz. dosyanın başı. Çekim sırası yolun kısası: iskele (1–3), akvaryum ve dükkân
## (7–8), harita (4), gece (5), final (6).
func _play_store() -> void:
	_use_save(60)
	_hide_fingers = true
	_seen_jump = true
	# Öteki gölgeler 9–14 m öteye (takımı fark etmez; yakında yenisi doğmaz).
	_park_fn = _reels_park_point
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var hud := _hud()
	var card: FishCard = main.get("card")
	var clock: WorldClock = main.get("world_clock")
	var scene: LakeScene = main.get("scene")
	var fade: Fade = main.get("fade")
	var t0 := GameState.clock.now_unix()
	GameState.clock.fixed_unix = t0
	save.settings.erase("ads")
	save.coins = 2450
	save.xp = db.rank_xp[9] + 400
	save.love = rules.love_levels[rules.love_levels.size() - 1]
	for f: Array in STORE_RECORDS:
		Records.add(save.records, str(f[0]), int(f[1]), int(f[2]), t0)
	for id: String in REELS_GEAR:
		if not id in save.owned:
			save.owned.append(id)
		Economy.equip(db, save, id)
	_store_told(save)
	save.bucket = [{ "fish": "perch", "size_cm": 31, "stars": 2 }, { "fish": "rudd", "size_cm": 24, "stars": 2 },
			{ "fish": "carp", "size_cm": 48, "stars": 2 }]
	# Akvaryumun kutusu üç saattir doluyor: üst sınırda (dükkân açılınca Nine parayı verir).
	save.aquarium_box = 0
	save.aquarium_unix = t0 - 3 * 3600
	GameState.changed.emit()
	main.call("_on_gear_changed")
	main.call("_start_session")
	await _wait(2.0)
	var view := get_viewport().get_visible_rect().size
	print("MAĞAZA pencere %dx%d, tuval %.0fx%.0f" % [get_window().size.x, get_window().size.y, view.x, view.y])
	# 1) İskele, sabah, göl sevgisi en üstte (çiçekler, kelebekler); olta boşta (kamera oyunun açısında: Nine'nin
	# dükkânı, sandal, Dede, Tekir): yayının iri gölgesi iskelenin önünde, Dede "büyük gölge, büyük balık".
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _store_quiet()
	_shadow_at(Vector2(1.6, -3.6), Vector2(-0.4, 1.0), "wels", STORE_WELS)
	main.call("_say", "UI_DEDE_TIP_4")
	await _wait(1.4)
	await _shot("store_1_iskele")
	# 2) Yayın şamandıraya gelir: çekişme (iskele, sandal, Dede; gerilim çubuğu). Kaçarsa yeniden (en çok üç kez).
	var fought := false
	for attempt in 3:
		await _wait_state(FishingSession.State.IDLE, 6.0)
		await _store_quiet()
		if attempt > 0:
			_shadow_at(Vector2(1.6, -3.6), Vector2(-0.4, 1.0), "wels", STORE_WELS)
		await _tap_world(Vector2(1.0, -1.0))
		if not await _wait_state(FishingSession.State.BITING, 25.0):
			continue
		await _store_fight("store_2_cekisme", 60.0)
		fought = _state() == FishingSession.State.CAUGHT and str(_session().last_catch.get("fish", "")) == "wels"
		if fought:
			break
	_check("mağaza: iskelede yayın tutulur, çekişmenin görüntüsü", fought
			and FileAccess.file_exists(_shots_dir.path_join("store_2_cekisme.png")))
	if fought:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	# 3) Nilüferli koy: Destansı altın sazanın mor ışıltılı gölgesi şamandıraya süzülür; yeni tür kartı (altın balık
	# mor çerçevede). Kaçarsa yeniden (en çok üç kez).
	await _reels_go("lily_cove")
	var caught := false
	for attempt in 3:
		await _wait_state(FishingSession.State.IDLE, 6.0)
		await _store_quiet()
		var spot := _reels_spot(5.0, 0.0, 3.8)
		if spot.is_empty():
			break
		var land: Vector2 = spot[0]
		var from := _reels_open_path(land, 2.6)
		_shadow_at(from, land - from, "golden_carp", STORE_GOLD)
		await _tap_world(land)
		if not await _wait_state(FishingSession.State.BITING, 25.0):
			continue
		await _reel_like_player(6, 60.0)
		caught = _state() == FishingSession.State.CAUGHT \
				and str(_session().last_catch.get("fish", "")) == "golden_carp"
		if caught:
			break
	_check("mağaza: nilüferli koyda altın sazan tutulur", caught)
	if caught and await _wait_until(func() -> bool: return card.visible, 6.0):
		await _wait(1.8)
		await _shot("store_3_kart")
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _reels_go("dock_cove")
	# 7) Akvaryum: her türün en irisi yüzer, kutu dolu.
	var aquarium: AquariumPanel = main.get("aquarium_panel")
	await _store_quiet()
	main.call("_on_aquarium")
	if await _wait_until(func() -> bool: return aquarium.visible, 2.0):
		await _wait(3.0)
		_check("mağaza: akvaryumda %d balık" % aquarium.swimmer_count(), aquarium.swimmer_count() >= 10)
		await _shot("store_7_akvaryum")
		aquarium.close_panel()
		await _wait(0.6)
	# 8) Nine'nin dükkânı, Makara sekmesi (altı kart; Nine kutunun parasını verir).
	var shop: ShopPanel = main.get("shop_panel")
	main.call("_on_shop")
	if await _wait_until(func() -> bool: return shop.visible, 2.0):
		shop.select_tab("reel")
		await _wait(1.2)
		await _shot("store_8_dukkan")
		shop.close_panel()
		await _wait(0.6)
	# 4) Harita: altı bölge, sandal, "Buradasın" (Nine'nin vedası ipucu çubuğunda bitmiş olsun).
	var map_panel: MapPanel = main.get("map_panel")
	await _wait_until(func() -> bool: return float(main.get("_line_time")) <= 0.0, 8.0)
	await _store_quiet()
	await _tap_control(hud.map_button)
	if await _wait_until(func() -> bool: return map_panel.visible, 2.0):
		await _wait(1.0)
		await _shot("store_4_harita")
		map_panel.close_panel()
		await _wait(0.6)
	# 5) Gece iskelede (açık hava): Nine'nin feneri, lambalar, ateşböcekleri; turnanın gölgesi şamandıraya gelir,
	# Dede fenerin sözünü söyler.
	var day := 2
	save.clock_s = day * DayClock.day_s(rules) + 3 * rules.phase_s + (rules.phase_s >> 1)
	save.flags[Weather.DEBUG_DAY] = day
	save.flags[Weather.DEBUG_KIND] = "clear"
	clock.refresh(save)
	main.call("_sync_world_chip")
	scene.set_look(DayLook.at(rules, save), true)
	await _wait(2.5)
	await _store_quiet()
	_shadow_at(Vector2(1.6, -3.6), Vector2(-0.4, 1.0), "pike", 800000)
	main.call("_say", "UI_DEDE_LANTERN")
	await _wait(1.4)
	await _shot("store_5_gece")
	_check("mağaza: gece, ateşböcekleri", DayClock.phase(rules, save.clock_s) == "night"
			and (main.get("ambient") as AmbientParticles).kind == "fireflies")
	_park_all()
	# 6) Final gecesi: altı mektup, dört parça ve altın hamur (gece sisli); sandalla X'e, dipte at: Gölün Bekçisi
	# belirir (turkuaz halkalar, Dede), takıma süzülür.
	save.flags.erase(Weather.DEBUG_DAY)
	save.flags.erase(Weather.DEBUG_KIND)
	save.letters = Secret.LETTERS.size()
	save.letter_at = save.catches
	save.map_pieces = SaveData.MAX_MAP_PIECES
	save.flags[Secret.DOUGH_FLAG] = true
	Bosses.debug_catch_all(GameState.db, save)
	save.flags[str(main.get("FINAL_TOLD_FLAG"))] = true
	GameState.changed.emit()
	clock.refresh(save)
	main.call("_sync_world_chip")
	scene.set_look(DayLook.at(rules, save), true)
	_check("mağaza: final gecesi sisli (%s)" % Weather.at(rules, save), Secret.keeper_night(save)
			and Weather.at(rules, save) == "fog")
	main.call("_go_boat", Secret.KEEPER_BUOY)
	await _wait_frames(2)
	await _wait_until(func() -> bool: return not fade.busy(), 5.0)
	main.call("_on_technique_selected", "bottom")
	await _wait_frames(4)
	await _wait_until(func() -> bool: return float(main.get("_line_time")) <= 0.0, 8.0)
	await _store_quiet()
	await _tap_world(_session().angler + Vector2(10.0, 0.0))
	var rose := await _wait_state(FishingSession.State.WAITING, 4.0)
	if rose:
		rose = await _wait_until(func() -> bool: return _session().summoned() != null, KeeperPresenter.RISE_DELAY + 3.0)
	_check("mağaza: X'te dipte Gölün Bekçisi belirir", rose)
	if rose:
		await _wait(1.2)
		await _shot("store_6_bekci_a")
		await _wait(1.6)
		await _shot("store_6_bekci_b")
		await _wait_state(FishingSession.State.NIBBLING, 20.0)
		await _wait(0.6)
		await _shot("store_6_bekci_c")
	_finish_checks()


## Mağaza görüntüleri: bir kez söylenen sözler ve duyurular söylenmiş sayılır (tekniklerin açılışı ve ipuçları,
## bölgeler ve Dede'nin önerileri, vakit, hava, göl sevgisi, hikâyenin bölümleri, Nine'nin feneri ve akvaryumu):
## görüntüde beklenmedik bir söz ya da bildirim olmasın.
func _store_told(save: SaveData) -> void:
	var db := GameState.db
	for t: String in ContentDB.TECHNIQUES:
		save.flags["told_open_" + t] = true
		save.flags["told_tech_" + t] = true
		save.flags["tech_casts_" + t] = 9
	for key: String in ["told_open_trap", "told_trap_line", "told_trap_first", "told_snag", "told_fly_still",
			"told_weather_storm"]:
		save.flags[key] = true
	for z in db.zones_of(str(main.get("spot_id"))):
		save.flags["visited_" + str(z["id"])] = true
		save.flags[Elder.SUGGEST_FLAG % str(z["id"])] = true
	for phase: String in DayClock.PHASES:
		save.flags["told_time_" + phase] = true
	for kind: String in Weather.KINDS:
		save.flags["told_weather_" + kind] = true
	for level in range(2, LakeLove.max_level(db.rules) + 1):
		save.flags["told_love_%d" % level] = true
	for rank: int in Story.CHAPTERS:
		save.flags[Story.TOLD_FLAG % rank] = true
	for key: String in ["LANTERN_FLAG", "LANTERN_TOLD", "AQUARIUM_FLAG"]:
		save.flags[str(main.get(key))] = true
	# Altın hamur Nine'den alınmış (dükkânda hamurun sözü hikâyeyi önceden söylemesin; Nine kutunun parasını verir).
	save.flags[Secret.DOUGH_FLAG] = true


## Görüntüden önce bildirimler sönsün: yarım saniye boyunca bildirim görünmezse (sıradaki de çıkmadıysa) döner.
func _store_quiet(timeout: float = 8.0) -> void:
	var toast: Control = _hud().get("_toast")
	var calm := 0.0
	var elapsed := 0.0
	while elapsed < timeout and calm < 0.5:
		calm = 0.0 if toast.is_visible_in_tree() else calm + get_process_delta_time()
		await get_tree().process_frame
		elapsed += get_process_delta_time()


## Çekişmeyi _reel_like_player gibi oynar (VUR, basılı tut, çırpınınca 6 kare sonra bırak); 1,2 saniyeden sonra
## (balık henüz uzakta) gerilim sakin bir aralıktayken (basılı, çırpınma yok, sınırın %40–80'i) bir kez görüntü alır.
func _store_fight(shot_name: String, timeout: float) -> void:
	var finger := _hud().action_button.get_global_rect().get_center()
	_touch(1, finger, true)
	await _wait_frames(2)
	var hold := true
	var lag := 0
	var elapsed := 0.0
	var shot := false
	while _state() == FishingSession.State.FIGHTING and elapsed < timeout:
		var reel := _session().reel
		var want := reel != null and not reel.thrashing()
		lag = lag + 1 if want != hold else 0
		if lag >= 6:
			hold = want
			lag = 0
			_touch(1, finger, hold)
		if not shot and elapsed >= 1.2 and reel != null and hold and not reel.thrashing() \
				and reel.tension >= reel.limit * 0.4 and reel.tension <= reel.limit * 0.8:
			shot = true
			await _shot(shot_name)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	if hold:
		_touch(1, finger, false)


## Karakter seçimi ve dolap (Dalga 5): bkz. dosyanın başı.
func _play_character() -> void:
	_intro = true
	_use_save(0)
	var save := GameState.save
	var panel: WardrobePanel = main.get("wardrobe_panel")
	var story: StoryPanel = main.get("story_panel")
	var angler := _angler()
	var view := get_viewport().get_visible_rect().size
	var center := view * Vector2(0.5, 0.42)
	await _wait(1.5)
	# 1) Yeni oyun: filmden önce seçim ekranı; kapatma yok; sığar; film yok; yazılar oyunun dilinde.
	var boy_button := panel.find_child("Button_boy", true, false) as Button
	var girl_button := panel.find_child("Button_girl", true, false) as Button
	_check("yeni oyunda seçim ekranı açık, kapatma düğmesi yok, film başlamadı", panel.visible and panel.is_first()
			and not panel.close_button.visible and main.get("_film") == null and not story.visible)
	_check("seçim ekranının yazısı oyunun dilinde (%s)" % boy_button.text,
			boy_button.text == UiKit.upper(tr("UI_CHAR_PICK")))
	_check("seçim ekranı küçülmeden sığar (ölçek %.3f)" % panel.fit_scale(), panel.fit_scale() > 0.999
			and _panel_inside(panel))
	_check_panel_buttons(panel, "seçim ekranının düğmeleri")
	await _wait(1.0)
	await _shot("01_secim")
	# 2) Oğlanı seç: kayıtta, gövde oğlan, panel kapanır, film başlar; hediyede oğlan oltayı alır.
	await _tap_control(boy_button)
	await _wait(0.6)
	var body := angler.get("_body") as AnglerBody
	_check("oğlan seçilince kayıtta, gövde iskeletli oğlan, film başlar", save.character == "boy"
			and save.flags.has("chose_character") and angler.character == "boy" and angler.is_rigged()
			and body != null and body.look == "boy" and not panel.visible and main.get("_film") != null
			and story.visible)
	await _wait_until(func() -> bool: return story.index() == 0, StoryPanel.LOGO_TIME + 1.0)
	var last := Story.LINES.size() - 1
	for _i in 20:
		if not story.visible or story.index() >= last:
			break
		var at := story.index()
		await _wait(0.4)
		await _tap(center)
		await _wait_until(func() -> bool: return story.index() > at, 2.0)
	await _wait(StoryFilm.MOVE_TIME + 0.5)
	_check("filmin hediyesinde oğlan, olta elinde", story.visible and str(Story.LINES[story.index()][2]) == "gift"
			and angler.character == "boy" and angler.rod.visible)
	await _shot("02_film_hediye")
	await _tap(story.skip_button.get_global_rect().get_center())
	await _wait(3.0)
	_check("ATLA: film biter, oyun oğlanla", main.get("_film") == null and _hud().visible and angler.character == "boy")
	# İki gövde aynı anda ölçülür (aynı parçalar: kollar, gövde, baş, bacaklar).
	var boy_film := await _measure_draws()
	angler.set_body("girl")
	await _wait(0.5)
	var girl_film := await _measure_draws()
	angler.set_body("boy")
	await _wait(0.5)
	print("ÇİZİM filmden sonra: oğlan %d, kız %d" % [int(boy_film["draws"]), int(girl_film["draws"])])
	_check("oğlan kızdan çok çizmez (%d, %d)" % [int(boy_film["draws"]), int(girl_film["draws"])],
			int(boy_film["draws"]) <= int(girl_film["draws"]))
	main.set("bot_camera", true)
	_frame_on(angler.global_position + Vector3(0.0, 0.7, 0.0), 0.3)
	await _wait(0.5)
	await _shot("03_oglan_yakin")
	main.set("bot_camera", false)
	await _wait(0.6)
	# 3) Balıkçıya dokun: dolap (oğlan seçili); kıza geç: gövde hemen değişir, panel açık kalır.
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_frames(3)
	_check("balıkçıya dokun → dolap, oğlan seçili, kapatma düğmesi var", panel.visible and not panel.is_first()
			and panel.close_button.visible and boy_button.disabled and not angler.is_walking())
	_check("dolap küçülmeden sığar (ölçek %.3f)" % panel.fit_scale(), panel.fit_scale() > 0.999 and _panel_inside(panel))
	_check_panel_buttons(panel, "dolabın düğmeleri")
	await _wait(0.6)
	await _shot("04_dolap")
	await _tap_control(girl_button)
	await _wait_frames(3)
	_check("dolapta kıza geç → gövde ve kayıt kız, panel açık, kız seçili", save.character == "girl"
			and angler.character == "girl" and panel.visible and girl_button.disabled and not boy_button.disabled)
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait(2.0)
	var girl := await _measure_draws()
	_check("ÇİZİM iskelede kızla: %d (≤%d)" % [int(girl["draws"]), TOUR_DRAWS], int(girl["draws"]) <= TOUR_DRAWS)
	await _shot("05_kiz")
	# 4) Yine oğlana: dolaptan.
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_frames(3)
	await _tap_control(boy_button)
	await _wait_frames(3)
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait(2.0)
	var boy := await _measure_draws()
	print("ÇİZİM iskelede: oğlan %d, kız %d" % [int(boy["draws"]), int(girl["draws"])])
	_check("ÇİZİM iskelede oğlanla: %d (≤%d)" % [int(boy["draws"]), TOUR_DRAWS], save.character == "boy"
			and angler.character == "boy" and int(boy["draws"]) <= TOUR_DRAWS)
	# 5) Seçim kalıcı: kayıt yeniden açılınca oğlan.
	var reloaded := SaveData.from_dict(save.to_dict())
	_check("seçim kayıtla döner", reloaded.character == "boy" and reloaded.flags.has("chose_character"))
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Fotoğraf modu (Dalga 5): bkz. dosyanın başı.
func _play_photo() -> void:
	_use_save(5)
	var db := GameState.db
	var settings: SettingsPanel = main.get("settings_panel")
	var photo: PhotoMode = main.get("photo")
	var camera: FollowCamera = main.get("camera")
	var card: FishCard = main.get("card")
	var catch_fx: CatchFx = main.get("catch_fx")
	var hud := _hud()
	var view := get_viewport().get_visible_rect().size
	await _wait(1.5)
	var pitch0 := camera.pitch
	var zoom0 := camera.zoom
	# 1) Ayarlar'ın kamera düğmesi: fotoğraf modu; arayüz gizli, oyun donuk, dünyadaki yazılar görüntüye girmez.
	await _tap_control(hud.settings_button)
	await _wait_frames(3)
	var photo_button := settings.find_child("Photo", true, false) as Control
	_check("Ayarlar'da kamera düğmesi (olta boşken açık)", photo_button != null and photo_button.is_visible_in_tree()
			and not (photo_button as BaseButton).disabled)
	await _tap_control(photo_button)
	await _wait(0.6)
	var mask := get_viewport().canvas_cull_mask
	_check("fotoğraf modu açık: ayarlar kapalı, arayüz gizli, oyun donuk, dünyadaki yazılar gizli", photo.visible
			and not settings.visible and not hud.visible and bool(main.call("_panel_open"))
			and (mask & PhotoMode.WORLD_LABELS) == 0)
	_check_panel_buttons(photo, "fotoğraf modunun düğmeleri")
	await _shot("01_foto_modu")
	# 2) Sürükle: kamera döner ve eğilir.
	var from := view * Vector2(0.62, 0.45)
	_touch(0, from, true)
	await _wait_frames(2)
	for i in 12:
		await _drag(0, from + Vector2(-22.0 * (i + 1), 9.0 * (i + 1)))
		await _wait_frames(1)
	_touch(0, from + Vector2(-264, 108), false)
	await _wait(0.8)
	var target := photo.view_target()
	_check("sürükle → kamera döner (%.0f°) ve eğilir (%.0f°)" % [rad_to_deg(camera.yaw_offset), rad_to_deg(camera.pitch)],
			absf(target.x) > deg_to_rad(10.0) and absf(camera.yaw_offset - target.x) < deg_to_rad(2.0)
			and absf(target.y - pitch0) > deg_to_rad(5.0))
	# 2b) Aşağı sürükle (testçi: "biraz daha aşağı inebilsin"): kamera alçalır, eğim PITCH_MIN'de durur, yerin üstünde.
	_touch(0, from, true)
	await _wait_frames(2)
	for i in 16:
		await _drag(0, from + Vector2(0.0, 20.0 * (i + 1)))
		await _wait_frames(1)
	_touch(0, from + Vector2(0.0, 320.0), false)
	await _wait(1.0)
	var low := camera.global_position
	_check("aşağı sürükle → kamera alçalır (%.0f°; kamera yerden %.1f m)" % [rad_to_deg(camera.pitch), low.y],
			absf(photo.view_target().y - PhotoMode.PITCH_MIN) < 0.001 and camera.pitch < deg_to_rad(12.0) and low.y > 0.5)
	await _shot("01b_alcak")
	# 3) Yakınlaştır, polaroid çerçeve; sonra eski kâğıt.
	await _tap_control(photo.find_child("ZoomIn", true, false) as Control)
	await _wait(0.6)
	await _tap_control(photo.find_child("Frame_polaroid", true, false) as Control)
	await _wait(0.6)
	_check("yakınlaştır ve polaroid çerçeve (%.2f)" % camera.zoom, photo.view_target().z < zoom0 - 0.05
			and photo.frame_kind() == "polaroid")
	await _shot("02_cerceve")
	await _tap_control(photo.find_child("Frame_paper", true, false) as Control)
	await _wait(0.6)
	_check("eski kâğıt çerçeve seçilir", photo.frame_kind() == "paper")
	await _shot("02b_kagit")
	# 4) Deklanşör: user://photos'ta PNG, boyu görüntünün boyu; düğmeler fotoğrafa girmez.
	await _tap_control(photo.find_child("Shutter", true, false) as Control)
	var shot := await _wait_until(func() -> bool: return not photo.last_path.is_empty(), 5.0)
	var image := Image.load_from_file(ProjectSettings.globalize_path(photo.last_path)) if shot else null
	var window := DisplayServer.window_get_size()
	var size_ok: bool = image != null and image.get_size() == window
	_check("deklanşör → fotoğraf kaydedildi (%s, %s; pencere %s)" % [photo.last_path,
			str(image.get_size()) if image != null else "-", str(window)],
			shot and FileAccess.file_exists(photo.last_path) and size_ok and photo.last_path.begins_with(PhotoMode.PHOTO_DIR))
	if image != null and not _shots_dir.is_empty():
		image.save_png(_shots_dir.path_join("03_fotograf.png"))
	await _wait(0.4)
	await _shot("04_kaydedildi")
	# 5) Kapat: kamera eski açısında, arayüz ve dünyadaki yazılar geri.
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(0.6)
	_check("çıkış: kamera eski açısında, arayüz geri, oyun akar", not photo.visible and hud.visible
			and absf(camera.yaw_offset) < 0.001 and absf(camera.pitch - pitch0) < 0.001
			and absf(camera.zoom - zoom0) < 0.001 and (get_viewport().canvas_cull_mask & PhotoMode.WORLD_LABELS) != 0
			and not bool(main.call("_panel_open")))
	# 6) Balık kartından: kart gizlenir, balık elde; çıkınca kart geri.
	var info := { "fish": "rudd", "rarity": 0, "size_cm": 24, "stars": 2 }
	main.set("_card_info", info)
	card.show_catch(db, info, { "new_species": true, "new_record": true, "kept": true })
	await _wait(1.2)
	var card_photo := card.find_child("Photo", true, false) as Control
	_check("balık kartında kamera düğmesi", card_photo != null and card_photo.is_visible_in_tree())
	await _tap_control(card_photo)
	await _wait(0.8)
	_check("karttan fotoğraf: kart gizli, balık elde, kamera yakın (%.2f)" % photo.view_target().z, photo.visible
			and not card.visible and catch_fx.held and catch_fx.is_showing() and photo.view_target().z < 0.7)
	await _shot("05_karttan")
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(0.6)
	_check("çıkınca kart geri, balık gider", not photo.visible and card.visible and not catch_fx.held
			and not catch_fx.is_showing())
	card.close_card()
	await _wait(0.5)
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Destekçi Paketi (D3): bkz. dosyanın başı.
## Buz Gölü (B1): haritanın göl düğmesi, kilitler, göl değiştirme, buzun iskeleti, Dede'nin kızağı, dönüş.
func _play_ice() -> void:
	_to_root()
	_use_save(5)
	var db := GameState.db
	var save := GameState.save
	save.xp = db.rank_xp[IceLake.rank_of(db) - 1]
	GameState.changed.emit()
	await _wait(1.0)
	if _perf_part == "looks":
		# Yalnızca görünüşler: paketli, doğrudan buza.
		StoreRules.grant(save, StoreRules.SUPPORTER)
		var first := main
		main.call("_travel_lake", IceLake.ID)
		_check("buza geçildi", await _adopt_main(first, 15.0) and bool(main.get("on_ice")))
		await _wait(1.0)
		var onto := Vector2(2.5, 3.0)
		# Buza dokunmak delik açardı (buz tekniği): yürüyüş doğrudan.
		main.call("_walk_route", onto)
		await _wait_until(func() -> bool: return _angler().pos2().distance_to(onto) < 0.5, 8.0)
		await _wait_until(func() -> bool: return not _angler().is_walking(), 2.0)
		await _ice_looks()
		_finish_checks()
		return
	if _perf_part == "species":
		# Yalnızca buzun türleri ve Ak Sakal (B4): paketli, doğrudan buza, gölün ortasına.
		StoreRules.grant(save, StoreRules.SUPPORTER)
		var from := main
		main.call("_travel_lake", IceLake.ID)
		_check("buza geçildi", await _adopt_main(from, 15.0) and bool(main.get("on_ice")))
		await _wait(1.0)
		await _ice_to_middle()
		await _ice_species()
		_finish_checks()
		return
	if _perf_part == "jig":
		# Yalnızca buz tekniği: paketli, doğrudan buza.
		StoreRules.grant(save, StoreRules.SUPPORTER)
		var start := main
		main.call("_travel_lake", IceLake.ID)
		_check("buza geçildi", await _adopt_main(start, 15.0) and bool(main.get("on_ice")))
		await _wait(1.0)
		await _ice_jig()
		_finish_checks()
		return
	# 1) Paketsiz: haritada Buz Gölü düğmesi; dokununca not ve Destekçi paneli (ısrar yok), göl aynı.
	var map: MapPanel = main.get("map_panel")
	await _tap_control(_hud().map_button)
	await _wait_frames(4)
	var lake_button := map.find_child("Lake", true, false) as Button
	_check("haritada Buz Gölü düğmesi (%s), ≥122" % (lake_button.text if lake_button else "-"), map.visible
			and lake_button != null and lake_button.text == UiKit.upper(tr("SPOT_ice_lake"))
			and lake_button.get_global_rect().size.y >= 121.5)
	_check_map_badges(map)
	await _shot("01_harita_paketsiz")
	await _tap_control(lake_button)
	await _wait_frames(4)
	var supporter: SupporterPanel = main.get("supporter_panel")
	var note: Label = map.get("_note")
	_check("paketsiz: not paketi söyler, Destekçi paneli açılır, göl aynı", supporter.visible
			and note.text == tr("UI_ICE_LOCK_SUPPORTER") and str(main.get("spot_id")) == db.main_spot)
	await _shot("02_paket_paneli")
	await _tap(supporter.close_button.get_global_rect().get_center())
	await _wait(0.5)
	await _tap(map.close_button.get_global_rect().get_center())
	await _wait(0.5)
	# 2) Paketli, rütbe 4: düğme rütbeyi söyler, geçilmez.
	StoreRules.grant(save, StoreRules.SUPPORTER)
	save.xp = db.rank_xp[IceLake.rank_of(db) - 2]
	GameState.changed.emit()
	await _wait_frames(3)
	await _tap_control(_hud().map_button)
	await _wait_frames(4)
	await _tap_control(map.find_child("Lake", true, false) as Control)
	await _wait_frames(6)
	_check("paketli rütbe 4: not rütbeyi söyler (%s), geçilmez" % note.text, note.text == tr("UI_ICE_LOCK_RANK")
			% IceLake.rank_of(db) and not supporter.visible and map.visible and not (main.get("fade") as Fade).busy())
	await _tap(map.close_button.get_global_rect().get_center())
	await _wait(0.5)
	# 3) Rütbe 5: GİT → ekran kararır, sahne buzda baştan kurulur.
	save.xp = db.rank_xp[IceLake.rank_of(db) - 1]
	GameState.changed.emit()
	await _wait_frames(3)
	var old := main
	await _tap_control(_hud().map_button)
	await _wait_frames(4)
	await _tap_control(map.find_child("Lake", true, false) as Control)
	var moved := await _adopt_main(old, 15.0)
	var spot := db.spot(IceLake.ID)
	var elder := _elder()
	var seat: Vector2 = spot["elder"]
	_check("rütbe 5: GİT → buzda açılır, kayıtta (%s, %s)" % [str(main.get("spot_id")), save.place], moved
			and str(main.get("spot_id")) == IceLake.ID and bool(main.get("on_ice")) and save.place == IceLake.ID)
	var stall: Node3D = main.get("shop")
	var sits := elder.get("_seat") as Vector3
	_check("buzda Nine, dükkân ve Tekir yok (%s, %s, %s); Dede kovanın üstünde (%.2f m, oturak %.2f m)" % [
			_nine().visible, stall.visible, (main.get("cat") as Node3D).visible, Vector2(sits.x, sits.z).distance_to(seat),
			sits.y], not _nine().visible and not stall.visible and not (main.get("cat") as Node3D).visible
			and Vector2(sits.x, sits.z).distance_to(seat) < 0.05 and sits.y > 0.3)
	_check("buzda harita düğmesi (dönüş için)", _hud().map_button.visible)
	await _wait(1.0)
	var m := await _measure_draws()
	print("ÇİZİM buz: %d çizim, %d üçgen" % [m["draws"], m["primitives"]])
	_check("buzda çizim ≤%d (%d)" % [TOUR_DRAWS, m["draws"]], int(m["draws"]) <= TOUR_DRAWS)
	await _shot("03_buz")
	# 4) Buz tekniği (B3): delik, oynatma, sonar, dikey çekişme, dördüncü delik.
	await _ice_jig()
	await _ice_species()
	await _ice_looks()
	# 5) Kova dolu → SAT → Dede'nin kızağı: dükkân yerinde (kararmadan) Kova sekmesinde açılır, satış olur.
	save.bucket.clear()
	for i in Bucket.capacity(db, save):
		save.bucket.append({ "fish": "rudd", "size_cm": 20 + i % 8, "stars": 2 })
	GameState.changed.emit()
	await _wait_frames(3)
	var hud := _hud()
	_check("buzda kova dolu → SAT", str(hud.get("_action_kind")) == "sell")
	var shop: ShopPanel = main.get("shop_panel")
	await _tap_control(hud.action_button)
	await _wait_frames(4)
	_check("SAT → Dede'nin kızağı: dükkân yerinde, Kova sekmesi, Nine'nin kızak sözü", shop.visible
			and shop.current_tab() == "sell" and not shop.is_remote() and not (main.get("fade") as Fade).busy()
			and str(shop.get("_line_key")) == "UI_NINE_SLED")
	await _shot("05_kizak")
	var value := Economy.bucket_value(db, save)
	var coins := save.coins
	await _tap_control(shop.find_child("SellAll", true, false) as Control)
	await _wait_frames(3)
	_check("kızaktan satış → para (+%d)" % value, save.bucket.is_empty() and save.coins == coins + value and value > 0)
	await _tap(shop.close_button.get_global_rect().get_center())
	await _wait(0.5)
	# 6) Haritada Köy Gölü düğmesiyle dönüş: ana gölde, kayıtta boş, Nine yerinde.
	map = main.get("map_panel")
	await _tap_control(_hud().map_button)
	await _wait_frames(4)
	lake_button = map.find_child("Lake", true, false) as Button
	_check("buzda haritada Köy Gölü düğmesi (%s)" % (lake_button.text if lake_button else "-"), map.visible
			and lake_button != null and lake_button.text == UiKit.upper(tr("SPOT_" + db.main_spot)))
	_check_map_badges(map)
	await _shot("06_buz_harita")
	old = main
	await _tap_control(lake_button)
	moved = await _adopt_main(old, 15.0)
	_check("Köy Gölü'ne dönüş: ana gölde, kayıtta boş, Nine yerinde", moved and str(main.get("spot_id")) == db.main_spot
			and save.place == "" and _nine().visible and not bool(main.get("on_ice")))
	# 7) Yine buza; paket silinince (iade, geliştirme düğmesi) sahne ana gölde baştan kurulur.
	old = main
	map = main.get("map_panel")
	await _tap_control(_hud().map_button)
	await _wait_frames(4)
	await _tap_control(map.find_child("Lake", true, false) as Control)
	moved = await _adopt_main(old, 15.0)
	_check("yine buzda", moved and str(main.get("spot_id")) == IceLake.ID)
	old = main
	StoreRules.debug_revoke(save, StoreRules.SUPPORTER)
	GameState.changed.emit()
	moved = await _adopt_main(old, 15.0)
	_check("paket silinince ana gölde açılır", moved and str(main.get("spot_id")) == db.main_spot)
	_finish_checks()


## Buz tekniği (B3; docs/gdd.md §10.10): ilk gelişte Dede'nin hediyesi, elindeki teknik buz, DELİK AÇ; sığ buza dokunuş
## "buz kalın" (delik yok); delinebilen buza dokun → yürür ve deler (burgu, olta elde değil, kol çevirir), yem kendiliğinden
## deliğe iner; sonar ve OYNAT; basılı tutunca yem çıkar, bırakınca iner; balık oynayan yeme gelir, dürter, ısırır (sonarda
## kırmızı), VUR; çekişme dikey (balık deliğin altında, uzaklık yemin derinliği); tutulur; uzun basış yemi eve getirir;
## dördüncü delik en eskisini dondurur.
func _ice_jig() -> void:
	var save := GameState.save
	var session := _session()
	var lake := session.lake
	var holes: IceHoles = main.call("_ice_holes")
	_check("buzda hediye ve elindeki teknik buz (%s)" % session.technique.id, holes != null
			and session.technique.id == ContentDB.ICE and save.flags.has("ice_gift"))
	if holes == null:
		return
	_check("buzda eylem düğmesi DELİK AÇ (%s)" % str(_hud().get("_action_kind")), str(_hud().get("_action_kind")) == "drill")
	# Sığ buz (balıkçı kıyıda başlar): delik açılmaz, oraya yürünür.
	var shallow := Dice.NO_POINT
	for k in 36:
		var p := _angler().pos2() + Vector2.from_angle(TAU * k / 36.0) * 2.0
		if lake.is_water(p) and holes.reason(lake, p) == "shallow" and not _under_hud(p):
			shallow = p
			break
	if Dice.is_point(shallow):
		await _tap_world(shallow)
		var told := await _wait_toast(UiKit.upper(tr("UI_ICE_THICK")), 2.0)
		await _wait_until(func() -> bool: return not _angler().is_walking(), 6.0)
		_check("sığ buza dokun → buz kalın, delik yok", told and holes.points.is_empty() and float(main.get("_drilling")) <= 0.0)
	await _ice_to_middle()
	var spots := _ice_spots(lake, holes, 5)
	_check("buzda delinebilen yerler (%d)" % spots.size(), spots.size() >= 4)
	if spots.size() < 4:
		return
	await _tap_world(spots[0])
	var drilled := await _wait_until(func() -> bool: return float(main.get("_drilling")) > 0.0, 8.0)
	await _wait_frames(8)
	var drill: IceDrill = main.get("ice_drill")
	_check("buza dokun → yürür ve deler (burgu dönüyor, olta elde değil, kol çevirir, BEKLE)", drilled and drill.is_drilling()
			and _angler().rod_hidden and _angler().pose == "reel" and str(_hud().get("_action_kind")) == "wait")
	await _shot("04_burgu")
	var landed := await _wait_state(FishingSession.State.WAITING, 5.0)
	# Oynatma denetimi botun koyduğu balıktan önce: buzun altındaki öteki gölgeler kenara çekilir.
	_park_shadows()
	var marks: IceHoleMarkers = main.get("ice_marks")
	var bobber: Bobber = main.get("bobber")
	_check("delik açıldı, yem kendiliğinden indi (%d delik, %s)" % [holes.points.size(), bobber.kind], landed
			and holes.points.size() == 1 and marks.count() == 1 and bobber.kind == "jig" and not _angler().rod_hidden)
	await _wait_frames(20)
	var sonar: Control = _hud().sonar
	_check("sonar görünür; eylem düğmesi OYNAT (%s)" % str(_hud().get("_action_kind")), sonar.visible
			and str(_hud().get("_action_kind")) == "jig")
	var ice := session.technique as IceTechnique
	var finger := Vector2(560, 420)
	var before := ice.depth
	_touch(1, finger, true)
	await _wait(0.35)
	var up := ice.depth
	_touch(1, finger, false)
	await _wait(0.4)
	_check("basılı tutunca yem çıkar (%.2f → %.2f m), bırakınca iner (%.2f m)" % [before, up, ice.depth],
			up < before - 0.1 and ice.depth > up + 0.05 and _state() == FishingSession.State.WAITING)
	var m := await _measure_draws()
	print("ÇİZİM buz delikte: %d çizim" % m["draws"])
	_check("buzda yem delikteyken çizim ≤%d (%d)" % [TOUR_DRAWS, m["draws"]], int(m["draws"]) <= TOUR_DRAWS)
	# Balık: deliğin yanında, deliğe dönük; bot dur-kalk oynatır.
	_shadow_at(session.bobber + Vector2(1.6, 0.4), Vector2(-1.0, -0.25), "ripus", 400000)
	var nibbled := false
	for k in 40:
		if _state() != FishingSession.State.WAITING:
			break
		_touch(1, finger, true)
		await _wait(0.25)
		_touch(1, finger, false)
		await _wait(0.45)
	nibbled = await _wait_state(FishingSession.State.NIBBLING, 6.0)
	await _wait_frames(4)
	await _shot("04_sonar")
	_check("oynayan yeme balık gelir, dürter (sonarda balık %.2f)" % float(sonar.get("fish")), nibbled
			and float(sonar.get("fish")) > 0.9)
	var bit := await _wait_state(FishingSession.State.BITING, 12.0)
	_check("ısırır: VUR, sonarda kırmızı", bit and str(_hud().get("_action_kind")) == "hook" and bool(sonar.get("biting")))
	await _tap(finger)
	await _wait_frames(3)
	var fighting := _state() == FishingSession.State.FIGHTING
	var vertical := fighting and session.fight_point() == session.bobber and session.reel.distance <= maxf(ice.depth, ice.fight_min_m) + 0.01
	_check("VUR → çekişme dikey (balık deliğin altında, %.2f m ≤ yemin derinliği %.2f m, en az %.1f m)" % [
			session.reel.distance if fighting else -1.0, ice.depth, ice.fight_min_m], vertical and not sonar.visible)
	await _wait_frames(10)
	await _shot("04_cekisme")
	if fighting:
		await _reel_like_player(6, 30.0, finger)
	var card: FishCard = main.get("card")
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE or card.visible, 5.0)
	_check("buzda balık tutuldu (%s)" % str(session.last_catch.get("fish", "")), str(session.last_catch.get("fish", "")) == "ripus")
	if card.visible:
		await _close_card(card)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	# Üç delik daha: her biri deler, yem iner; uzun basış yemi eve getirir. Dördüncüsü en eskisini dondurur.
	var first := holes.points[0]
	var froze := false
	for n in 3:
		await _wait_until(func() -> bool: return not _catch_showing(), 4.0)
		_park_shadows()
		var next := _ice_spots(lake, holes, 1)
		if next.is_empty():
			break
		await _tap_world(next[0])
		await _wait_state(FishingSession.State.WAITING, 12.0)
		froze = froze or (_hud().get("_toast") as Label).text == UiKit.upper(tr("UI_ICE_FROZE"))
		_park_shadows()
		_touch(1, finger, true)
		await _wait(2.6)
		_touch(1, finger, false)
		await _wait_state(FishingSession.State.IDLE, 4.0)
	_check("dördüncü delik en eskisini dondurur, bildirim (%d delik, ilki %s)" % [holes.points.size(), "yok" if not first in holes.points
			else "var"], holes.points.size() == 3 and not first in holes.points and marks.count() == 3 and froze)
	_check("uzun basış yemi eve getirir (olta boşta)", _state() == FishingSession.State.IDLE)
	await _wait(0.4)
	await _shot("04_delikler")


## Gölün ortasına doğru yürür (yürüyüş doğrudan: buza dokunmak delik açardı).
func _ice_to_middle() -> void:
	var lake := _session().lake
	var middle: Vector2 = lake.basins[0]["center"] if not lake.basins.is_empty() else Vector2.ZERO
	main.call("_walk_route", middle.lerp(_angler().pos2(), 0.45))
	await _wait_until(func() -> bool: return not _angler().is_walking(), 8.0)
	await _wait(0.5)


## Buzun türleri ve Ak Sakal (B4; docs/gdd.md §10.10): yeni buz türünün kartında Göle bırak (göl sevgisi aynı: sevgi ana
## gölün; defterde bırakıldı); bölge kartında Ak Sakal'ın satırı eksik takımla; defter buzda açılır (başlık Buz Gölü,
## "n / 6", Gölün Sırrı düğmesi yok, KÖY GÖLÜ düğmesi → ana gölün sayfası, orada Gölün Sırrı ve BUZ GÖLÜ; küçülmeden
## sığar); en iyi buz takımıyla zarı tutan atışta Ak Sakal belirir (bildirim, Dede; halkalar delikte; ≤150 çizim),
## oynayan yeme gelir, ısırır, VUR, iki dalış (dalışta bırakılır, ipucu), tutulur, elde, ödül, Efsanevi kart (Göle
## bırak), bildirim sayaçsız; sevgi yine aynı; bölge kartında yenildi.
func _ice_species() -> void:
	var db := GameState.db
	var save := GameState.save
	var card: FishCard = main.get("card")
	var map_panel: MapPanel = main.get("map_panel")
	var zone_panel: ZonePanel = main.get("zone_panel")
	var book: BookPanel = main.get("book_panel")
	var boss: BossPresenter = main.get("boss")
	var finger := Vector2(560, 420)
	_roomy_bucket()
	var love := save.love
	# 1) Yeni buz türü: kartta Göle bırak.
	save.records.erase("burbot")
	var caught := await _ice_catch("burbot", 500000, finger)
	_check("buzda gelincik tutuldu", caught)
	var card_up := await _wait_until(func() -> bool: return card.visible, 5.0)
	_check("yeni buz türünün kartı, Göle bırak düğmesi", card_up and card.release_button != null
			and card.release_button.visible)
	await _wait(FishCard.MIN_OPEN + 0.3)
	await _shot("07_gelincik_kart")
	if card_up and card.release_button != null:
		await _tap(card.release_button.get_global_rect().get_center())
		await _wait(0.6)
	var kept := false
	for e: Dictionary in save.bucket:
		kept = kept or str(e["fish"]) == "burbot"
	_check("buzda bırakmak: kovada yok, defterde bırakıldı, göl sevgisi aynı (%d → %d)" % [love, save.love], not kept
			and int((save.records.get("burbot", {}) as Dictionary).get("released", 0)) >= 1 and save.love == love)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	await _wait_until(func() -> bool: return not _catch_showing(), 4.0)
	# 2) Bölge kartı: Ak Sakal'ın satırı eksik takımla.
	await _tap_control(_hud().map_button)
	await _wait_until(func() -> bool: return map_panel.visible, 2.0)
	await _wait(0.4)
	map_panel.zone_requested.emit("ice")
	await _wait_until(func() -> bool: return zone_panel.visible, 2.0)
	await _wait(0.6)
	var need := ZonePanel.boss_text(db, save, IceLake.ID, "ice")
	var row := zone_panel.find_child("Boss", true, false)
	_check("buzun bölge kartında Ak Sakal, eksik takım (%s)" % need, row != null and _label_with_text(row, need) != null
			and need.contains(tr("FISH_white_beard")) and not Bosses.caught(save, "white_beard"))
	_check("bölge kartı küçülmeden sığar (%.2f)" % zone_panel.fit_scale(), zone_panel.fit_scale() > 0.999
			and _panel_inside(zone_panel))
	await _shot("08_buz_bolge_karti")
	zone_panel.close_panel()
	await _wait(0.3)
	map_panel.close_panel()
	await _wait(0.4)
	# 3) Defter: buzda açılır, öteki gölün düğmesi; Gölün Sırrı yalnızca ana gölün sayfasında.
	var letters := save.letters
	save.letters = maxi(letters, 1)
	await _tap_control(_hud().book_button)
	await _wait_until(func() -> bool: return book.visible, 2.0)
	await _wait(0.6)
	var title := book.get("_title") as Label
	var found := 0
	for id in db.lake_species(IceLake.ID):
		found += 1 if save.records.has(id) else 0
	var count := book.find_child("Count", true, false)
	var lake_button := book.find_child("LakeButton", true, false) as Button
	_check("defter buzda açılır: %s, %d / 6, KÖY GÖLÜ düğmesi (%s), Gölün Sırrı yok" % [title.text, found,
			lake_button.text if lake_button else "-"], book.lake() == IceLake.ID
			and title.text == UiKit.upper(tr("SPOT_ice_lake")) and count != null
			and _label_with_text(count, "%d / %d" % [found, 6]) != null and lake_button != null and lake_button.visible
			and lake_button.text == UiKit.upper(tr("SPOT_" + db.main_spot)) and book.find_child("ViewButton", true, false) == null)
	# Balıkların görünüşü telefonda biraz küçülebilir (öteki botlar gibi: > 0,75); düğme tasarımda ≥122.
	_check("buzun defteri ekrana ve güvenli alana sığar (%.2f), düğme ≥122" % book.fit_scale(), book.fit_scale() > 0.75
			and _panel_inside(book) and lake_button != null and lake_button.size.y >= 121.5)
	var fish_card := book.find_child("Fish_burbot", true, false) as Control
	if fish_card != null:
		await _tap_control(fish_card)
		await _wait(0.4)
	await _shot("09_defter_buz")
	# Kartın seçimi alttaki satırı yeniden kurar (düğme yeni düğüm).
	lake_button = book.find_child("LakeButton", true, false) as Button
	if lake_button != null:
		await _tap_control(lake_button)
		await _wait(0.6)
	lake_button = book.find_child("LakeButton", true, false) as Button
	# Ana gölün oranları oraya dönünce seçilecek teknikle (buz değil: buzla ana gölde balık gelmez).
	var home := ZonePanel.technique_for(db, save, db.main_spot, "")
	_check("ana gölün sayfasında oranlar %s ile (buz değil)" % home, home != ContentDB.ICE
			and _label_with_text(book, tr("UI_BOOK_ODDS") % tr("UI_TECH_" + home)) != null)
	_check("KÖY GÖLÜ → ana gölün sayfası (%s), Gölün Sırrı ve BUZ GÖLÜ düğmeleri" % title.text, book.lake() == db.main_spot
			and title.text == UiKit.upper(tr("UI_BOOK")) and book.find_child("ViewButton", true, false) != null
			and lake_button != null and lake_button.text == UiKit.upper(tr("SPOT_ice_lake")))
	await _shot("10_defter_koy")
	book.close_panel()
	await _wait(0.4)
	save.letters = letters
	# 4) Ak Sakal: en iyi buz takımı, zarı tutan atış.
	for id: String in ["rod_ice_3", "jig_glow", "reel_pro", "line_fluoro_pro"]:
		if not id in save.owned:
			save.owned.append(id)
		Economy.equip(db, save, id, ContentDB.ICE)
	GameState.changed.emit()
	main.call("_on_gear_changed")
	await _wait(0.6)
	_check("en iyi buz takımıyla Ak Sakal'ın şartları tutar", Bosses.ready(db, save, IceLake.ID, "ice", ContentDB.ICE,
			_session().gear))
	boss.enabled = true
	var coins := save.coins
	love = save.love
	_boss_roll_next(true)
	var out := await _ice_boss(finger)
	_check("Ak Sakal belirir (bildirim, Dede), halkalar delikte", bool(out["rose"]) and bool(out["toast"])
			and bool(out["dede"]))
	_check("ÇİZİM buzda Ak Sakal gölde: %d (≤%d)" % [int(out["draws"]), TOUR_DRAWS], int(out["draws"]) > 0
			and int(out["draws"]) <= TOUR_DRAWS)
	_check("oynayan yeme gelir, ısırır, VUR: dalışlı dikey çekişme (%.1f m)" % float(out["distance"]), bool(out["hooked"])
			and bool(out["dives"]) and float(out["distance"]) >= 3.99)
	_check("dalışta ipucu: BIRAK! Canavar dalıyor", bool(out["dive_hint"]))
	_check("iki dalış, Ak Sakal tutulur, elde (%d dalış)" % int(out["dive_count"]), int(out["dive_count"]) == 2
			and bool(out["caught"]) and bool(out["in_hand"]))
	var reward := Bosses.reward(db, "white_beard")
	_check("ödül +%d para, defterde" % reward, save.coins == coins + reward and Bosses.caught(save, "white_beard"))
	_check("Efsanevi kart, düğmesi Göle bırak", await _wait_until(func() -> bool: return card.visible, 4.0)
			and card.ok_button != null and card.ok_button.text == UiKit.upper(tr("UI_CARD_RELEASE")))
	await _wait(0.6)
	await _shot("11_ak_sakal_kart")
	await _close_card(card)
	_check("bildirim: Ak Sakal yenildi (sayaçsız)", await _wait_toast(UiKit.upper(tr("UI_BOSS_DONE_ICE")
			% [tr("FISH_white_beard"), reward]), 8.0))
	_check("Ak Sakal'ı bırakmak göl sevgisi vermez (%d → %d)" % [love, save.love], save.love == love)
	await _wait_state(FishingSession.State.IDLE, 6.0)
	boss.enabled = false
	await _tap_control(_hud().map_button)
	await _wait_until(func() -> bool: return map_panel.visible, 2.0)
	map_panel.zone_requested.emit("ice")
	await _wait_until(func() -> bool: return zone_panel.visible, 2.0)
	await _wait(0.6)
	_check("buzun bölge kartında: Ak Sakal yenildi", ZonePanel.boss_text(db, save, IceLake.ID, "ice")
			== tr("UI_ZONE_BOSS_DONE") % tr("FISH_white_beard"))
	zone_panel.close_panel()
	await _wait(0.3)
	map_panel.close_panel()
	await _wait(0.4)


## Buzda bir balık: yem yanındaki deliğe iner (yoksa önüne delik açılır: AT), öteki gölgeler kenara, botun balığı
## deliğin yanında; bot dur-kalk oynatır, VUR, oyuncu gibi çeker. Tutulduysa true (kart açıksa açık kalır).
func _ice_catch(fish_id: String, percentile: int, finger: Vector2) -> bool:
	await _wait_until(func() -> bool: return not _catch_showing(), 4.0)
	await _wait_state(FishingSession.State.IDLE, 4.0)
	if not await _ice_drop():
		return false
	_park_shadows()
	_shadow_at(_session().bobber + Vector2(1.6, 0.4), Vector2(-1.0, -0.25), fish_id, percentile)
	for k in 40:
		if _state() != FishingSession.State.WAITING:
			break
		_touch(1, finger, true)
		await _wait(0.25)
		_touch(1, finger, false)
		await _wait(0.45)
	if not await _wait_state(FishingSession.State.BITING, 15.0):
		return false
	await _tap(finger)
	await _wait_frames(3)
	if _state() == FishingSession.State.FIGHTING:
		await _reel_like_player(6, 40.0, finger)
	return str(_session().last_catch.get("fish", "")) == fish_id


## Olta boşken AT: yem yanındaki deliğe iner, delik yoksa balıkçının önüne delik açılır. Yem delikteyse true.
func _ice_drop() -> bool:
	await _tap_control(_hud().action_button)
	return await _wait_state(FishingSession.State.WAITING, 14.0)


## Ak Sakal'a bir atış (buz): yem iner, zar tutmuşsa Ak Sakal belirir; bot dur-kalk oynatır, dürtmede elini çeker,
## ısırınca VUR, oyuncu gibi çeker, dalışta bırakır.
func _ice_boss(finger: Vector2) -> Dictionary:
	var out := { "rose": false, "toast": false, "dede": false, "draws": 0, "hooked": false, "dives": false,
			"distance": 0.0, "dive_hint": false, "dive_count": 0, "caught": false, "in_hand": false }
	await _wait_until(func() -> bool: return not _catch_showing(), 4.0)
	await _wait_state(FishingSession.State.IDLE, 4.0)
	_park_shadows()
	if not await _ice_drop():
		return out
	_park_shadows()
	out["rose"] = await _wait_until(func() -> bool:
		return _session().summoned() != null and _session().summoned().fish_id == "white_beard",
		BossPresenter.RISE_DELAY + 4.0)
	out["toast"] = await _wait_toast(UiKit.upper(tr("UI_BOSS_RISE") % tr("FISH_white_beard")), 2.0)
	out["dede"] = await _wait_until(func() -> bool: return str(main.get("_line")) in ["UI_DEDE_BOSS_RISE",
			"UI_DEDE_BOSS_BACK", "UI_DEDE_BOSS_AGAIN"], 2.0)
	await _wait(0.6)
	await _shot("12_ak_sakal_geldi")
	var toast: Control = _hud().get("_toast")
	await _wait_until(func() -> bool: return not toast.is_visible_in_tree(), 6.0)
	out["draws"] = int((await _measure_draws(20))["draws"])
	for k in 80:
		if _state() != FishingSession.State.WAITING:
			break
		_touch(1, finger, true)
		await _wait(0.25)
		_touch(1, finger, false)
		await _wait(0.45)
	if not await _wait_state(FishingSession.State.BITING, 20.0):
		return out
	await _wait_frames(4)
	_touch(1, finger, true)
	await _wait_frames(3)
	out["hooked"] = _state() == FishingSession.State.FIGHTING
	out["dives"] = _session().reel != null and _session().reel.has_dives()
	out["distance"] = _session().reel.distance if _session().reel != null else 0.0
	if not bool(out["hooked"]):
		_touch(1, finger, false)
		return out
	var hold := true
	var lag := 0
	var elapsed := 0.0
	var was_diving := false
	while _state() == FishingSession.State.FIGHTING and elapsed < 120.0:
		var reel := _session().reel
		var diving := reel != null and reel.phase == ReelModel.Phase.DIVE
		if diving and not was_diving:
			out["dive_count"] = int(out["dive_count"]) + 1
			await _shot_once("13_ak_sakal_daliyor")
		was_diving = diving
		if reel != null and reel.diving() and str(main.get("_hint_shown")) == "UI_HINT_BOSS_DIVE":
			out["dive_hint"] = true
		var want := reel != null and not reel.thrashing()
		lag = lag + 1 if want != hold else 0
		if lag >= 6:
			hold = want
			lag = 0
			_touch(1, finger, hold)
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	if hold:
		_touch(1, finger, false)
	out["caught"] = _state() == FishingSession.State.CAUGHT and str(_session().last_catch.get("fish", "")) == "white_beard"
	await _wait_frames(6)
	out["in_hand"] = _catch_showing()
	return out


## Buzun altındaki bütün gölgeler kenara çekilir ve uyur (yeme gelen balık ilgisini kaybeder): oynatma ve delik
## denetimlerine yabancı balık karışmasın.
func _park_shadows() -> void:
	var sim := _session().sim
	if sim.approacher != null and _state() == FishingSession.State.WAITING:
		sim.lose_interest(sim.approacher)
	var i := 0
	for s in sim.shadows:
		if s.mode == FishShadow.Mode.FLEE or s.mode == FishShadow.Mode.HOOKED or s == sim.approacher:
			continue
		s.pos = _session().angler + Vector2(12.0, 0.0).rotated(TAU * i / 7.0)
		s.mode = FishShadow.Mode.PAUSE
		s.timer = 1_000_000
		i += 1


func _catch_showing() -> bool:
	return (main.get("catch_fx") as CatchFx).is_showing()


## Balıkçının çevresinde delinebilen, ekranda ve düğmelerin altında olmayan yerler (birbirinden en az 1,8 m).
func _ice_spots(lake: LakeShape, holes: IceHoles, count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var view := get_viewport().get_visible_rect().grow(-120.0)
	for d: float in [2.5, 3.2, 2.0, 3.8]:
		for k in 24:
			var p := _angler().pos2() + Vector2.from_angle(TAU * k / 24.0) * d
			var screen := _screen(Vector3(p.x, 0.0, p.y))
			if not holes.reason(lake, p).is_empty() or _under_hud(p) or not view.has_point(screen):
				continue
			# Dede'ye ya da balıkçıya dokunmak delik açmaz (konuşur, dolap açılır).
			var camera: Camera3D = main.get("camera")
			if (main.get("elder") as Elder).hit(camera, screen) or _angler().hit(camera, screen):
				continue
			var free := true
			for q in holes.points:
				free = free and q.distance_to(p) >= holes.spacing_m + 0.3
			for q in out:
				free = free and q.distance_to(p) >= 1.8
			if free:
				out.append(p)
			if out.size() >= count:
				return out
	return out

## Buz Gölü'nün görünüşleri (B2): açık havada dört vakit, öğle bulutlu, sabah ve gece kar (yağmurlu gün), sabah sis.
## Her birinde ekran görüntüsü, ÖLÇÜ satırı (doygunluk, en koyu %5, ortalama, gölgenin buza karşıtlığı) ve çizim. Kar
## yağarken kar taneleri, karın sesi ve çipte kar ikonu (fırtına değil; şimşek yok); yağmasa parçacık yok (ateşböceği,
## kelebek yok), rüzgârın sesi. Buz ve zemin donmuş gölün gölgelendiricileriyle (görünüş değişince günlükte SHADER ERROR
## ara: headless'ta derlenmez).
func _ice_looks() -> void:
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var clock: WorldClock = main.get("world_clock")
	var scene: LakeScene = main.get("scene")
	var ambient: AmbientParticles = main.get("ambient")
	clock.frozen = true
	var ice := scene.find_child("Ice", false, false) as MeshInstance3D
	var ground := scene.find_child("Terrain", false, false) as MeshInstance3D
	var ice_mat := ice.material_override as ShaderMaterial if ice != null else null
	var ground_mat := ground.material_override as ShaderMaterial if ground != null else null
	_check("buz ve karlı zemin kendi gölgelendiricileriyle", ice_mat != null
			and ice_mat.shader.resource_path.ends_with("ice.gdshader") and ground_mat != null
			and float(ground_mat.get_shader_parameter("snow")) > 0.5)
	var thunder := int(main.get("thunder_count"))
	# Gölge berrak buzda (derin, kıyıdan uzak): balıkçının önünde (ekranın yukarısı).
	var lake := _session().lake
	var at := Vector2.INF
	for r: float in [2.6, 3.2, 3.8, 2.0, 4.5, 5.5]:
		for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]:
			var p := _angler().pos2() + Vector2(0.0, -r).rotated(a)
			var side := p + Vector2(1.6, 0.0)
			if at == Vector2.INF and lake.depth_at(p) > 1.8 and lake.shore_distance(p) > 2.5 and lake.depth_at(side) > 1.5:
				at = p
	_check("gölgenin yeri berrak buzda (%s)" % str(at), at != Vector2.INF)
	if at == Vector2.INF:
		at = _angler().pos2() + Vector2(0.0, -2.6)
	var looks := [["morning", "clear"], ["noon", "cloudy"], ["evening", "clear"], ["night", "clear"], ["morning", "rain"],
			["night", "rain"], ["morning", "fog"]]
	var day := 3
	var wrong: PackedStringArray = []
	var worst_contrast := 1.0
	var worst_at := ""
	var worst_draws := 0
	var index := 20
	for look: Array in looks:
		var phase: String = look[0]
		var weather: String = look[1]
		save.clock_s = day * DayClock.day_s(rules) + DayClock.PHASES.find(phase) * rules.phase_s + (rules.phase_s >> 1)
		save.flags[Weather.DEBUG_DAY] = day
		save.flags[Weather.DEBUG_KIND] = weather
		clock.refresh(save)
		main.call("_sync_world_chip")
		scene.set_look(main.call("_current_look"), true)
		_shadow_at(at, Vector2(0, 1), "arctic_char", 900000)
		await _wait(1.0)
		scene.set_look(main.call("_current_look"), true)
		var draws := await _measure_draws()
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		var stats := _image_stats(image)
		var contrast := _shadow_contrast(image, at, at + Vector2(1.6, 0.0))
		var shown := Weather.shown(Weather.at(rules, save), phase, true)
		var label := "%s/%s" % [phase, shown]
		var falling := weather == "rain"
		var chip: ChipSky = _hud().get("_sky")
		var want_amb := "snow" if falling else "ice"
		if Sounds.ambience_name() != want_amb:
			wrong.append("%s: ses %s" % [label, Sounds.ambience_name()])
		if ambient.kind != ("snow" if falling else ""):
			wrong.append("%s: parçacık %s" % [label, ambient.kind])
		if falling and not ("weather_snow" in chip.kinds()):
			wrong.append("%s: çip %s" % [label, ",".join(chip.kinds())])
		print("ÖLÇÜ buz %-14s doygunluk %.3f, en koyu %%5 %.3f, ortalama %.3f, gölge karşıtlığı %.2f, %d çizim" % [label,
				stats["saturation"], stats["dark5"], stats["mean"], contrast, draws["draws"]])
		if contrast < worst_contrast:
			worst_contrast = contrast
			worst_at = label
		worst_draws = maxi(worst_draws, int(draws["draws"]))
		await _shot("%d_buz_%s_%s" % [index, phase, shown])
		index += 1
		day += 1
	_check("buzda her vakit ve havada gölge seçilir (en düşük karşıtlık %.2f: %s; en az %.2f)" % [worst_contrast, worst_at,
			LOOK_CONTRAST], worst_contrast >= LOOK_CONTRAST)
	_check("buzda her vakit ve havada en çok %d çizim (%d)" % [TOUR_DRAWS, worst_draws], worst_draws <= TOUR_DRAWS)
	_check("kar yağarken kar tanesi, karın sesi ve çipte kar; yağmasa parçacık yok, rüzgâr%s" % (
			"" if wrong.is_empty() else ": " + ", ".join(wrong)), wrong.is_empty())
	_check("buzda kar gecesinde şimşek ve gök gürültüsü yok", int(main.get("thunder_count")) == thunder
			and (main.get("storm_log") as Array).is_empty())
	save.flags.erase(Weather.DEBUG_DAY)
	save.flags.erase(Weather.DEBUG_KIND)
	save.clock_s = 0
	clock.refresh(save)
	scene.set_look(main.call("_current_look"), true)


## Göl değişince (Buz Gölü) sahne baştan kurulur: bot köke taşınır (adı AutoplayBot: yeni main ikinci bot kurmaz).
func _to_root() -> void:
	if get_parent() != get_tree().root:
		name = "AutoplayBot"
		reparent(get_tree().root)


## Sahne yeniden kurulunca yeni main'e bağlanır (eskisi gidip yenisi hazır olana kadar bekler) ve botun ayarlarını ona
## da verir (saat donuk, canavar kapalı, güvenli alan); yeni sahnenin kararması açılınca döner.
func _adopt_main(old: Node, timeout: float) -> bool:
	# Eski sahne silinir: lambda onu değil kimliğini tutar (silinmiş nesneyi yakalayan lambda hata basar).
	var old_id := old.get_instance_id()
	var ok := await _wait_until(func() -> bool:
		var now := get_tree().current_scene
		return now != null and now.get_instance_id() != old_id and now.is_node_ready(), timeout)
	if not ok:
		return false
	main = get_tree().current_scene
	(main.get("boss") as BossPresenter).enabled = _scenario == "boss"
	(main.get("world_clock") as WorldClock).frozen = true
	if _inset > 0.0:
		_hud().call("_apply_safe_area")
	await _wait_until(func() -> bool: return not (main.get("fade") as Fade).busy(), 4.0)
	await _wait_frames(3)
	return true


func _play_supporter() -> void:
	_use_save(5)
	var db := GameState.db
	var save := GameState.save
	var shop: ShopPanel = main.get("shop_panel")
	var panel: SupporterPanel = main.get("supporter_panel")
	var wardrobe: WardrobePanel = main.get("wardrobe_panel")
	var settings: SettingsPanel = main.get("settings_panel")
	var photo: PhotoMode = main.get("photo")
	var scene: LakeScene = main.get("scene")
	var cat: Cat = main.get("cat")
	var angler := _angler()
	var hud := _hud()
	var toast: Label = hud.get("_toast")
	var price := Purchases.price_text(StoreRules.SUPPORTER)
	Purchases.fake_mode = "buy"
	# Geçiş reklamının kuralı: sahte reklamlar, kart görülmüş, ısınmış ve 20 dakikadan uzun oynanmış oyuncu.
	Ads.use_fake("reward")
	var st := AdRules.state(save.settings)
	AdRules.mark_notice_seen(st)
	save.catches = maxi(save.catches, AdRules.WARMUP_CATCHES)
	AdRules.add_play(st, AdRules.INTERSTITIAL_GRACE + AdRules.INTERSTITIAL_GAP + 60.0)
	await _wait_until(func() -> bool: return Ads.started, 4.0)
	await _wait(1.0)
	_check("paketsiz: geçiş reklamı sırası gelmiş (%s)" % str(Ads.interstitial_due()), Ads.started
			and Ads.interstitial_due())
	_check("paketsiz: Tekir fularsız, sandal boyasız", not cat.has_scarf() and not scene.boat_painted())
	# 1) Paketsiz: dolapta kaptan şapkası kilitli ("Destekçi Paketi'nde"), fotoğraf modunda altın çerçeve yok.
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_frames(3)
	wardrobe.select_tab("hat")
	await _wait_frames(2)
	await _tap_control(wardrobe.find_child("Item_hat_captain", true, false) as Control)
	await _wait_frames(2)
	var status := wardrobe.find_child("Status", true, false) as Label
	_check("paketsiz: kaptan şapkası kilitli (%s), giyilmez" % status.text, wardrobe.visible
			and tr("UI_OUTFIT_SUPPORTER") in status.text and Outfits.equipped(db, save, "hat") != "hat_captain")
	await _shot("01_dolap_kilitli")
	await _tap(wardrobe.close_button.get_global_rect().get_center())
	await _wait(0.6)
	await _tap_control(hud.settings_button)
	await _wait_frames(3)
	await _tap_control(settings.find_child("Photo", true, false) as Control)
	await _wait(0.6)
	var gold := photo.find_child("Frame_gold", true, false) as Control
	_check("paketsiz: fotoğraf modunda altın çerçeve yok", photo.visible and gold != null and not gold.visible
			and photo.frame_kind() != "gold")
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(0.6)
	# 2) Nine'nin dükkânı, Ekstra sekmesinin sonunda paketin kartı: mağazanın fiyatı.
	await _tap(_screen(_nine().head_point()))
	await _wait_frames(4)
	shop.select_tab(ShopPanel.SUPPORTER_TAB)
	await _wait_frames(3)
	var card := shop.find_child("Card_supporter", true, false) as Control
	var card_button := shop.find_child("Supporter", true, false) as Button
	_check("Ekstra sekmesinde Destekçi Paketi kartı, düğmede fiyat (%s)" % (card_button.text if card_button else "-"),
			shop.visible and card != null and card_button != null and card_button.text == UiKit.upper(price)
			and not price.is_empty())
	_check("kart dükkânın kartı kadar (%s ≤ %s)" % [str(card.size) if card else "-", str(ShopPanel.CARD)],
			card != null and card.size.x <= ShopPanel.CARD.x + 1.0 and card.size.y <= ShopPanel.CARD.y + 1.0)
	_check("dükkân Ekstra sekmesinde küçülmeden sığar (ölçek %.3f)" % shop.fit_scale(), shop.fit_scale() > 0.999
			and _panel_inside(shop))
	_check_panel_buttons(shop, "dükkânın düğmeleri (Ekstra)")
	await _shot("02_dukkan_kart")
	# 3) Kartın düğmesi: Destekçi paneli (içindekiler, SATIN AL · fiyat, GERİ YÜKLE); satın almaz.
	await _tap_control(card_button)
	await _wait(0.5)
	_check("kart → Destekçi paneli (satın almaz)", panel.visible and not Purchases.is_supporter()
			and Purchases.fake_purchases == 0)
	_check("panel küçülmeden sığar (ölçek %.3f)" % panel.fit_scale(), panel.fit_scale() > 0.999 and _panel_inside(panel))
	_check_panel_buttons(panel, "Destekçi panelinin düğmeleri")
	var texts := _texts_in(panel)
	var listed := true
	for c: Array in SupporterPanel.contents():
		listed = listed and SupporterPanel.content_text(GameState.db, c) in texts
	_check("panelde içindekiler, not, SATIN AL · %s, GERİ YÜKLE; süs düğmeleri yok" % price, listed
			and panel.owned_text().is_empty()
			and tr(SupporterPanel.intro_key()) in texts and tr("UI_SUPPORTER_NOTE") in texts
			and panel.buy_button.text == UiKit.upper(tr("UI_SUPPORTER_BUY") % price) and not panel.buy_button.disabled
			and panel.restore_button.visible and not panel.scarf_button.is_visible_in_tree())
	await _shot("03_panel")
	# 4) Mağazanın cevapları: vazgeçildi, ödeme bekliyor, hata, mağaza yok (fiyatsız düğme yok).
	for mode: Array in [["cancel", "UI_SUPPORTER_CANCELLED"], ["pending", "UI_SUPPORTER_PENDING"],
			["fail", "UI_SUPPORTER_ERROR"]]:
		Purchases.fake_mode = str(mode[0])
		await _tap_control(panel.buy_button)
		await _wait_frames(2)
		var waiting := panel.buy_button.disabled and panel.buy_button.text == UiKit.upper(tr("UI_SUPPORTER_WAIT"))
		await _wait_until(func() -> bool: return not Purchases.busy, 3.0)
		await _wait_frames(2)
		_check("%s → beklerken düğme pasif, sonra \"%s\", paket yok" % [mode[0], panel.status_text()], waiting
				and panel.status_text() == tr(str(mode[1])) and not Purchases.is_supporter() and not panel.buy_button.disabled)
	Purchases.fake_mode = "none"
	panel.refresh()
	await _wait_frames(2)
	var retry := panel.buy_button.text == UiKit.upper(tr("UI_SUPPORTER_RETRY")) and not price in panel.buy_button.text
	await _tap_control(panel.buy_button)
	await _wait_frames(3)
	_check("mağaza yok → YİNE DENE (fiyatsız satın alma yok), basınca \"%s\"" % panel.status_text(), retry
			and panel.status_text() == tr("UI_SUPPORTER_NO_STORE") and Purchases.fake_purchases == 0)
	await _tap_control(panel.restore_button)
	await _wait_frames(3)
	_check("mağaza yokken GERİ YÜKLE → \"%s\"" % panel.status_text(), panel.status_text() == tr("UI_SUPPORTER_NO_STORE"))
	await _shot("04_magaza_yok")
	Purchases.fake_mode = "buy"
	await _tap_control(panel.restore_button)
	await _wait_until(func() -> bool: return not Purchases.busy, 3.0)
	await _wait_frames(2)
	_check("paket yokken GERİ YÜKLE → \"%s\"" % panel.status_text(), panel.status_text() == tr("UI_SUPPORTER_NOTHING")
			and not Purchases.is_supporter())
	# 5) Satın al: paket, fular, boya; panel teşekkür eder; Dede teşekkür eder.
	await _tap_control(panel.buy_button)
	var bought := await _wait_until(func() -> bool: return Purchases.is_supporter() and not Purchases.busy, 3.0)
	await _wait_frames(3)
	_check("SATIN AL → paket senin (bir satın alma), panelde teşekkür ve SENDE", bought and Purchases.fake_purchases == 1
			and tr("UI_SUPPORTER_THANKS_INTRO") in _texts_in(panel)
			and panel.owned_text() == UiKit.upper(tr("UI_SUPPORTER_OWNED")) and not panel.buy_button.visible)
	_check("paketle Tekir'e fular, sandal boyalı, Dede teşekkür eder", cat.has_scarf() and scene.boat_painted()
			and str(main.get("_line")) == "UI_DEDE_SUPPORTER")
	_check("paketle geçiş reklamı yok", not Ads.interstitial_due())
	_check("panel paketle küçülmeden sığar (ölçek %.3f)" % panel.fit_scale(), panel.fit_scale() > 0.999 and _panel_inside(panel))
	_check_panel_buttons(panel, "Destekçi panelinin düğmeleri (paketle)")
	await _shot("05_tesekkur")
	# 6) Süslerin düğmeleri: fular ve boya kapanıp açılır (kayıtta).
	await _tap_control(panel.scarf_button)
	await _wait_frames(2)
	await _tap_control(panel.paint_button)
	await _wait_frames(2)
	var off := (not cat.has_scarf() and not scene.boat_painted() and not StoreRules.cat_scarf(save)
			and panel.scarf_button.text == UiKit.upper(tr("UI_SUPPORTER_SCARF_TOGGLE") % tr("UI_SUPPORTER_OFF")))
	await _shot("06_susler_kapali")
	await _tap_control(panel.scarf_button)
	await _wait_frames(2)
	await _tap_control(panel.paint_button)
	await _wait_frames(2)
	_check("fular ve boya düğmeleri kapatır ve açar (kayıtta)", off and cat.has_scarf() and scene.boat_painted()
			and StoreRules.boat_paint(save))
	await _tap_control(panel.restore_button)
	await _wait_until(func() -> bool: return not Purchases.busy, 3.0)
	await _wait_frames(2)
	_check("paket varken GERİ YÜKLE → \"%s\"" % panel.status_text(), panel.status_text() == tr("UI_SUPPORTER_RESTORED")
			and Purchases.fake_restores == 2)
	# 7) Kapat: dükkânın kartı SENDE; dükkân kapanınca teşekkür ve yeni kıyafetler duyurulur.
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait_frames(3)
	card_button = shop.find_child("Supporter", true, false) as Button
	_check("dükkânın kartında SENDE", card_button != null and card_button.text == UiKit.upper(tr("UI_SHOP_OWNED")))
	await _tap(shop.close_button.get_global_rect().get_center())
	var thanks := UiKit.upper(tr("UI_SUPPORTER_THANKS"))
	var thanked := await _wait_until(func() -> bool: return toast.visible and toast.text == thanks, 6.0)
	_check("teşekkür bildirimi (%s)" % toast.text, thanked)
	await _shot("07_bildirim")
	var many := UiKit.upper(tr("UI_OUTFIT_NEW_MANY") % 3)
	var announced := await _wait_until(func() -> bool: return toast.visible and toast.text == many, 10.0)
	_check("paketin üç kıyafeti duyurulur (%s)" % toast.text, announced and Outfits.is_new(save, "hat_captain")
			and Outfits.is_new(save, "vest_gold") and Outfits.is_new(save, "rod_gold"))
	await _wait_until(func() -> bool: return not toast.visible, 8.0)
	await _wait(1.0)
	# 8) İskelede çizim: fular ve boya çizim eklemez (aynı anda süssüz de ölçülür).
	var draws := await _measure_draws()
	StoreRules.set_option(save, StoreRules.SCARF, false)
	StoreRules.set_option(save, StoreRules.PAINT, false)
	main.call("_sync_supporter")
	var plain := await _measure_draws()
	StoreRules.set_option(save, StoreRules.SCARF, true)
	StoreRules.set_option(save, StoreRules.PAINT, true)
	main.call("_sync_supporter")
	print("ÇİZİM iskelede paketle: %d çizim (süssüz %d)" % [int(draws["draws"]), int(plain["draws"])])
	_check("ÇİZİM iskelede fular ve boyayla: %d (süssüz %d; ≤%d)" % [int(draws["draws"]), int(plain["draws"]), TOUR_DRAWS],
			int(draws["draws"]) <= TOUR_DRAWS and int(draws["draws"]) == int(plain["draws"]))
	main.set("bot_camera", true)
	_frame_on(cat.global_position + Vector3(0.0, 0.3, 0.0), 0.22)
	await _wait(0.6)
	await _shot("08_tekir_fular")
	_frame_on(scene.boat_point(), 0.4)
	await _wait(0.6)
	await _shot("09_sandal_boyali")
	main.set("bot_camera", false)
	await _wait(0.8)
	# 9) Dolap: kaptan şapkası, altın yelek ve altın olta açık; giyilir.
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_frames(3)
	_check("dolap yeni kıyafetin sekmesinde (Şapka; kaptan şapkasında Yeni!)", wardrobe.visible
			and wardrobe.current_tab() == "hat"
			and (wardrobe.find_child("Item_hat_captain", true, false) as Control).find_child("New", false, false) != null)
	await _tap_control(wardrobe.find_child("Item_hat_captain", true, false) as Control)
	await _wait_frames(2)
	await _tap_control(wardrobe.find_child("Tab_vest", true, false) as Control)
	await _wait_frames(2)
	await _tap_control(wardrobe.find_child("Item_vest_gold", true, false) as Control)
	await _wait_frames(2)
	await _tap_control(wardrobe.find_child("Tab_rod", true, false) as Control)
	await _wait_frames(2)
	await _tap_control(wardrobe.find_child("Item_rod_gold", true, false) as Control)
	await _wait_frames(3)
	var body := angler.get("_body") as AnglerBody
	_check("paketin kıyafetleri giyilir (kaptan şapkası, altın yelek, altın olta)",
			Outfits.equipped(db, save, "hat") == "hat_captain" and Outfits.equipped(db, save, "vest") == "vest_gold"
			and Outfits.equipped(db, save, "rod") == "rod_gold" and body != null
			and str(body.hat_look.get("id", "")) == "hat_captain")
	await _shot("10_dolap_altin")
	await _tap(wardrobe.close_button.get_global_rect().get_center())
	await _wait(1.0)
	main.set("bot_camera", true)
	_frame_on(angler.global_position + Vector3(0.0, 0.7, 0.0), 0.3)
	await _wait(0.6)
	await _shot("11_kaptan")
	main.set("bot_camera", false)
	await _wait(0.8)
	# 10) Fotoğraf modunda altın çerçeve.
	await _tap_control(hud.settings_button)
	await _wait_frames(3)
	await _tap_control(settings.find_child("Photo", true, false) as Control)
	await _wait(0.6)
	gold = photo.find_child("Frame_gold", true, false) as Control
	_check("paketle fotoğraf modunda altın çerçeve", gold != null and gold.visible)
	_check_panel_buttons(photo, "fotoğraf modunun düğmeleri (altın çerçeveyle)")
	if gold != null:
		await _tap_control(gold)
	await _wait(0.6)
	_check("altın çerçeve seçilir", photo.frame_kind() == "gold")
	await _shot("12_altin_cerceve")
	await _tap_control(photo.find_child("Close", true, false) as Control)
	await _wait(0.6)
	# 11) Kayıt gidiş-dönüş; geliştirme düğmesiyle paket silinince her şey eski hâline (kıyafetler varsayılana).
	var back := SaveData.from_dict(save.to_dict())
	_check("paket ve süsler kayıtla döner", StoreRules.is_supporter(back) and StoreRules.cat_scarf(back)
			and Outfits.equipped(db, back, "hat") == "hat_captain")
	Purchases.debug_toggle()
	await _wait_frames(3)
	_check("paket silinince: fular ve boya yok, şapka varsayılan, geçiş reklamı yine",
			not Purchases.is_supporter() and not cat.has_scarf() and not scene.boat_painted()
			and Outfits.equipped(db, save, "hat") != "hat_captain" and Ads.interstitial_due())
	Ads.use_fake("none")
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Kıyafetler (Dalga 5): bkz. dosyanın başı.
func _play_outfits() -> void:
	_use_save(5)
	var db := GameState.db
	var save := GameState.save
	var panel: WardrobePanel = main.get("wardrobe_panel")
	var cat: Cat = main.get("cat")
	var angler := _angler()
	var toast: Label = _hud().get("_toast")
	await _wait(1.0)
	# 1) Rütbe 3: kırmızı yelek (rütbe 2) ve kırmızı şapka (rütbe 3) açılır, ikisi birden sayısıyla duyurulur.
	save.xp = db.rank_xp[2]
	var many := UiKit.upper(tr("UI_OUTFIT_NEW_MANY") % 2)
	var shown := await _wait_until(func() -> bool: return toast.visible and toast.text == many, 6.0)
	_check("rütbe 3'te iki yeni kıyafet bir kez duyurulur (%s)" % toast.text, shown and Outfits.is_new(save, "hat_red")
			and Outfits.is_new(save, "vest_red") and Outfits.fresh(db, save).is_empty())
	var told := await _wait_until(func() -> bool: return str(main.get("_line")) == "UI_DEDE_OUTFIT_FIRST", 10.0)
	_check("Dede dolabı söyler", told)
	await _shot("01_bildirim")
	await _wait(1.5)
	# 2) Balıkçıya dokun: dolap yeni kıyafetin sekmesinde; karoda "Yeni!", Yelek sekmesinde rozet.
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_frames(3)
	var tiles := panel.find_child("Tiles", true, false) as Control
	var red_hat := panel.find_child("Item_hat_red", true, false) as Control
	var vest_badge := (panel.find_child("Tab_vest", true, false) as Control).find_child("Badge", false, false) as Label
	var hat_badge := (panel.find_child("Tab_hat", true, false) as Control).find_child("Badge", false, false) as Label
	var hats := db.outfits.of_slot("hat").size()
	_check("dolap Şapka sekmesinde açılır: %d şapka (destekçininki kilitli), kırmızıda Yeni!, Yelek'te rozet, Şapka'da yok"
			% hats, panel.visible and not panel.is_first() and panel.current_tab() == "hat"
			and tiles.get_child_count() == hats and red_hat != null
			and red_hat.find_child("New", false, false) != null and vest_badge.visible and vest_badge.text == "1"
			and not hat_badge.visible)
	_check("dolap küçülmeden sığar (ölçek %.3f)" % panel.fit_scale(), panel.fit_scale() > 0.999 and _panel_inside(panel))
	_check_panel_buttons(panel, "dolabın düğmeleri")
	var heights := { "hat": panel.panel_rect().size.y }
	await _wait(0.8)
	await _shot("02_sapkalar")
	# 3) Kilitli karo: şartını yazar, giyilmez.
	await _tap_control(panel.find_child("Item_hat_fly", true, false) as Control)
	await _wait_frames(2)
	var status := panel.find_child("Status", true, false) as Label
	_check("kilitli şapkaya dokun → şartı yazar (%s), giyilmez" % status.text,
			status.text == WardrobePanel.status_text(db, save, "hat_fly") and "7" in status.text
			and Outfits.equipped(db, save, "hat") == "hat_bucket")
	# 4) Kırmızı şapka: giyilir (kayıt ve balıkçının şapkası hemen).
	await _tap_control(panel.find_child("Item_hat_red", true, false) as Control)
	await _wait_frames(3)
	var body := angler.get("_body") as AnglerBody
	_check("kırmızı şapkaya dokun → giyilir (kayıt, balıkçının şapkası)", Outfits.equipped(db, save, "hat") == "hat_red"
			and str(save.outfit.get("hat", "")) == "hat_red" and body != null and str(body.hat_look.get("id", "")) == "hat_red"
			and status.text == WardrobePanel.status_text(db, save, "hat_red"))
	await _wait(0.4)
	await _shot("03_kirmizi_sapka")
	# 5) Yelek sekmesi: rozet söner; kırmızı yelek giyilir (gövdenin malzemesinde yeleğin rengi).
	await _tap_control(panel.find_child("Tab_vest", true, false) as Control)
	await _wait_frames(2)
	heights["vest"] = panel.panel_rect().size.y
	_check("Yelek sekmesi açılınca rozet söner, %d yelek" % db.outfits.of_slot("vest").size(), not vest_badge.visible
			and tiles.get_child_count() == db.outfits.of_slot("vest").size())
	await _tap_control(panel.find_child("Item_vest_red", true, false) as Control)
	await _wait_frames(3)
	var material := body.get("_material") as ShaderMaterial
	var red := Color(str(db.outfits.item("vest_red")["color"]))
	var worn: Variant = material.get_shader_parameter("vest_color") if material != null else null
	_check("kırmızı yelek giyilir (malzemede yeleğin rengi %s)" % str(worn), Outfits.equipped(db, save, "vest") == "vest_red"
			and material != null and bool(material.get_shader_parameter("vest_on")) and worn is Color
			and (worn as Color).is_equal_approx(red))
	await _wait(0.4)
	await _shot("04_yelek")
	# 6) Olta sekmesi: kaplamalar, doğal giyili; Balıkçı sekmesi; panelin boyu sekmelerde aynı.
	await _tap_control(panel.find_child("Tab_rod", true, false) as Control)
	await _wait_frames(2)
	heights["rod"] = panel.panel_rect().size.y
	_check("Olta sekmesinde %d kaplama, doğal giyili" % db.outfits.of_slot("rod").size(),
			tiles.get_child_count() == db.outfits.of_slot("rod").size()
			and status.text == WardrobePanel.status_text(db, save, "rod_plain"))
	await _shot("05_olta")
	await _tap_control(panel.find_child("Tab_angler", true, false) as Control)
	await _wait_frames(2)
	heights["angler"] = panel.panel_rect().size.y
	var steady := true
	for key: String in heights:
		steady = steady and absf(float(heights[key]) - float(heights["hat"])) < 2.0
	_check("panelin boyu sekmelerde aynı (%s)" % str(heights), steady)
	# 7) Kapat: iskelede kıyafetle çizim; yakın çekim.
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait(2.0)
	var draws := await _measure_draws()
	print("ÇİZİM iskelede kıyafetle: %d çizim" % int(draws["draws"]))
	_check("ÇİZİM iskelede kıyafetle: %d (≤%d)" % [int(draws["draws"]), TOUR_DRAWS], int(draws["draws"]) <= TOUR_DRAWS)
	main.set("bot_camera", true)
	_frame_on(angler.global_position + Vector3(0.0, 0.7, 0.0), 0.3)
	await _wait(0.5)
	await _shot("06_kiyafetli")
	main.set("bot_camera", false)
	await _wait(0.8)
	# 8) Tekir'in beşinci beslemesi: hasır şapka hediye (bildirim; dolapta yeni).
	save.cat_fed = db.rules.cat_gift_every - 1
	save.catches += db.rules.cat_meal_every
	save.bucket = [{ "fish": "rudd", "size_cm": 25, "stars": 2 }]
	await _wait(1.0)
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	var gift_text := UiKit.upper(tr("UI_OUTFIT_GIFT") % tr("OUTFIT_hat_straw"))
	var gifted := await _wait_until(func() -> bool: return toast.visible and toast.text == gift_text, 8.0)
	_check("Tekir'in beşinci beslemesi → hasır şapka hediye (%s)" % toast.text, gifted
			and save.cat_fed == db.rules.cat_gift_every and Outfits.is_new(save, "hat_straw"))
	await _shot("07_hediye")
	await _wait(1.0)
	# 9) Oğlana geç: kıyafet aynen (şapka, yelek).
	await _tap(_screen(angler.global_position + Vector3(0.0, 0.8, 0.0)))
	await _wait_frames(3)
	_check("hediyeden sonra dolap Şapka sekmesinde (hasır şapka yeni)", panel.visible and panel.current_tab() == "hat"
			and (panel.find_child("Item_hat_straw", true, false) as Control).find_child("New", false, false) != null)
	await _tap_control(panel.find_child("Tab_angler", true, false) as Control)
	await _wait_frames(2)
	await _tap_control(panel.find_child("Button_boy", true, false) as Control)
	await _wait_frames(3)
	var boy := angler.get("_body") as AnglerBody
	var boy_material := boy.get("_material") as ShaderMaterial if boy != null else null
	_check("oğlana geçince kıyafet aynen (kırmızı şapka ve yelek)", save.character == "boy" and boy != null
			and boy.look == "boy" and str(boy.hat_look.get("id", "")) == "hat_red" and boy_material != null
			and bool(boy_material.get_shader_parameter("vest_on")))
	await _tap(panel.close_button.get_global_rect().get_center())
	await _wait(1.5)
	main.set("bot_camera", true)
	_frame_on(angler.global_position + Vector3(0.0, 0.7, 0.0), 0.3)
	await _wait(0.5)
	await _shot("08_oglan_kiyafetli")
	main.set("bot_camera", false)
	# 10) Kayıt gidiş-dönüş.
	var back := SaveData.from_dict(save.to_dict())
	_check("kıyafet kayıtla döner", Outfits.equipped(db, back, "hat") == "hat_red"
			and Outfits.equipped(db, back, "vest") == "vest_red" and not Outfits.is_new(back, "hat_red"))
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


## Tekir (Dalga 5): bkz. dosyanın başı.
func _play_cat() -> void:
	_use_save(5)
	var db := GameState.db
	var rules := db.rules
	var save := GameState.save
	var cat: Cat = main.get("cat")
	var angler := _angler()
	var fade: Fade = main.get("fade")
	GameState.changed.emit()
	await _wait(1.5)
	var home: Vector2 = main.call("_cat_home")
	# 1) Oturumun başında kedi balıkçının yanında; iskelede çizim.
	var start := cat.pos2().distance_to(angler.pos2())
	_check("kedi balıkçının yanında başlar (%.2f m)" % start, start < 1.6)
	_check("kedi ekranda", get_viewport().get_visible_rect().has_point(_screen(cat.global_position)))
	var clean := await _measure_draws()
	print("ÇİZİM iskelede kediyle: %d çizim, %d üçgen" % [int(clean["draws"]), int(clean["primitives"])])
	_check("ÇİZİM iskelede kediyle: %d (≤%d)" % [int(clean["draws"]), TOUR_DRAWS], int(clean["draws"]) <= TOUR_DRAWS)
	await _shot("01_iskele")
	# 2) Balıkçı karaya yürür: kedi peşinden gelir.
	var dest := home + Vector2(-0.8, 1.6)
	await _tap_world(dest)
	await _wait_until(func() -> bool: return not angler.is_walking() and not cat.is_walking(), 12.0)
	await _wait(0.6)
	var follow := cat.pos2().distance_to(angler.pos2())
	_check("balıkçı karada yürüyünce kedi peşinden gelir (%.2f m)" % follow, follow < 1.6
			and angler.pos2().distance_to(dest) < 1.2)
	# 3) Dokun: mırlar (kalpli balon, sıçrayış), Dede tanıştırır, balıkçı yürümez.
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	await _wait_frames(3)
	_check("kediye dokun → mırlar (kalpli balon), Dede tanıştırır, balıkçı yürümez", cat.bubble.is_showing()
			and cat.bubble.kind == SpeechBubble.Kind.HEART and str(main.get("_line")) == "UI_DEDE_CAT_HELLO"
			and not angler.is_walking())
	main.set("bot_camera", true)
	_frame_on(cat.global_position + Vector3(0.0, 0.25, 0.0), 0.32)
	await _wait(0.4)
	await _shot("02_mirlar")
	main.set("bot_camera", false)
	await _wait(2.5)
	# 4) Acıkma: yeterince balık → balıklı balon, Dede ilk açlığı söyler (olta boşken, söz bitince).
	save.catches += rules.cat_meal_every
	var bubbled := await _wait_until(func() -> bool:
		return cat.bubble.is_showing() and cat.bubble.kind == SpeechBubble.Kind.FISH, 4.0)
	_check("acıkınca balıklı balon", bubbled and cat.hungry)
	var told := await _wait_until(func() -> bool: return str(main.get("_line")) == "UI_DEDE_CAT_HUNGRY", 10.0)
	_check("Dede kedinin ilk açlığını söyler", told)
	main.set("bot_camera", true)
	_frame_on(cat.global_position + Vector3(0.0, 0.25, 0.0), 0.32)
	await _wait_until(func() -> bool: return cat.bubble.is_showing(), 10.0)
	await _wait(0.3)
	await _shot("03_acikti")
	main.set("bot_camera", false)
	await _wait(0.5)
	# 5) Kova boş: dokun → yemez, aç bekler, Dede söyler.
	save.bucket.clear()
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	await _wait_frames(3)
	_check("kova boşken dokun → yemez, aç bekler, Dede söyler", CatRules.is_hungry(rules, save) and save.cat_fed == 0
			and str(main.get("_line")) == "UI_DEDE_CAT_EMPTY")
	await _wait(1.0)
	# 6) Kovada üç balık: dokun → en ucuzunu yer (çapak 25 cm, 4 para: ne en küçük ne son giren), tok, bildirim, Dede.
	save.bucket = [{ "fish": "rudd", "size_cm": 30, "stars": 2 }, { "fish": "bream", "size_cm": 25, "stars": 1 },
			{ "fish": "silverside", "size_cm": 18, "stars": 3 }]
	await _tap(_screen(cat.global_position + Vector3(0.0, 0.2, 0.0)))
	await _wait_frames(3)
	var toast: Label = _hud().get("_toast")
	var left := PackedStringArray()
	for e: Dictionary in save.bucket:
		left.append(str(e["fish"]))
	# Bildirim hediyeye kalan beslemeyi söyler (testçi: "beslemenin bir dönüşü olmalı").
	var next_gift := UiKit.upper(tr("UI_CAT_ATE_NEXT") % (rules.cat_gift_every - 1))
	_check("dokun → kovadaki en ucuz balığı yer (kalan %s), tok, Dede ve bildirim \"%s\"" % [", ".join(left), next_gift],
			save.bucket.size() == 2 and not "bream" in left and save.cat_fed == 1 and not CatRules.is_hungry(rules, save)
			and str(main.get("_line")) == "UI_DEDE_CAT_FED" and toast.text == next_gift)
	await _wait(0.3)
	await _shot("04_yedi")
	# 7) Balıkçı başka bölgede: kedi evine döner; iskeleye dönünce yine gelir.
	main.call("_travel", "reeds")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy() and str(main.get("zone_id")) == "reeds", 5.0)
	var homed := await _wait_until(func() -> bool:
		return cat.pos2().distance_to(home) < 0.4 and not cat.is_walking(), 30.0)
	_check("balıkçı sazlıkta → kedi evine döner (%.2f m)" % cat.pos2().distance_to(home), homed)
	main.call("_travel", "dock_cove")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy() and str(main.get("zone_id")) == "dock_cove", 5.0)
	var back := await _wait_until(func() -> bool:
		return cat.pos2().distance_to(angler.pos2()) < 1.6 and not cat.is_walking(), 30.0)
	_check("iskeleye dönünce kedi yine gelir (%.2f m)" % cat.pos2().distance_to(angler.pos2()), back)
	# 8) Sandal: kedi evine döner (sandal ve derin orta bot için açılır).
	save.owned.append("boat")
	save.xp = db.rank_xp[8]
	GameState.changed.emit()
	await _wait(1.0)
	main.call("_go_boat", 0)
	await _wait_until(func() -> bool: return bool(main.get("in_boat")) and not fade.busy(), 6.0)
	var boat_home := await _wait_until(func() -> bool:
		return cat.pos2().distance_to(home) < 0.4 and not cat.is_walking(), 30.0)
	_check("sandaldayken kedi evinde", bool(main.get("in_boat")) and boat_home)
	main.call("_return_to_shore")
	await _wait_until(func() -> bool: return not bool(main.get("in_boat")) and not fade.busy(), 6.0)
	await _wait_until(func() -> bool: return cat.pos2().distance_to(angler.pos2()) < 1.6 and not cat.is_walking(), 30.0)
	# 9) Çizim: iskelenin ucunda (öteki botların ölçtüğü yer) yağmurda, Dede konuşurken, kedi ekranda (en kötü kalıcı
	# görünüş); bildirimler sönünce. Kedinin payı: kedi gizliyken de ölçülür.
	main.call("_travel", "dock_cove")
	await _wait_until(func() -> bool: return fade.busy(), 1.0)
	await _wait_until(func() -> bool: return not fade.busy(), 5.0)
	await _wait_until(func() -> bool: return cat.pos2().distance_to(angler.pos2()) < 1.6 and not cat.is_walking(), 30.0)
	var clock: WorldClock = main.get("world_clock")
	var scene: LakeScene = main.get("scene")
	var day := 9
	save.clock_s = day * DayClock.day_s(rules) + (rules.phase_s >> 1)
	save.flags[Weather.DEBUG_DAY] = day
	save.flags[Weather.DEBUG_KIND] = "rain"
	clock.refresh(save)
	scene.set_look(DayLook.at(rules, save), true)
	var toast_box: Control = _hud().get("_toast_box")
	await _wait_until(func() -> bool: return not toast_box.visible, 8.0)
	await _wait(0.5)
	var plain := await _measure_draws()
	await _tap(_screen(_elder().head_point()))
	await _wait(0.8)
	var wardrobe: WardrobePanel = main.get("wardrobe_panel")
	_check("Dede'ye dokun → konuşur (dolap açılmaz): %s" % str(main.get("_line")),
			str(main.get("_line")).begins_with("UI_DEDE_") and not wardrobe.visible)
	var rain := await _measure_draws()
	cat.visible = false
	var without := await _measure_draws()
	cat.visible = true
	print("ÇİZİM iskelede yağmurda: %d; Dede konuşurken kediyle %d, kedisiz %d" % [int(plain["draws"]),
			int(rain["draws"]), int(without["draws"])])
	_check("ÇİZİM iskelede yağmurda Dede konuşurken kediyle: %d (≤%d; kedisiz %d)" % [int(rain["draws"]), TOUR_DRAWS,
			int(without["draws"])], int(rain["draws"]) <= TOUR_DRAWS
			and get_viewport().get_visible_rect().has_point(_screen(cat.global_position)))
	await _shot("05_yagmur")
	_check_buttons()
	for line in _results:
		print("KONTROL ", line)
	_quit()


func _check_buttons() -> void:
	var view := get_viewport().get_visible_rect()
	var inset := UiKit.safe_insets(_hud())
	var safe := Rect2(view.position + Vector2(inset.x, inset.y),
			view.size - Vector2(inset.x + inset.z, inset.y + inset.w))
	var hud := _hud()
	var ok := true
	var notes := PackedStringArray()
	for b: TouchButton in hud.buttons():
		if not b.visible:
			continue
		var r := b.hit_rect()
		var min_side := 280.0 if b == hud.action_button else 122.0
		if minf(r.size.x, r.size.y) < min_side - 0.5:
			ok = false
			notes.append("küçük %s" % str(r.size))
		if not safe.encloses(r):
			ok = false
			notes.append("güvenli alan dışında %s" % str(r))
	_check("düğmeler büyük ve güvenli alanda (pay %.0f)%s" % [inset.x, "" if ok else ": " + ", ".join(notes)], ok)


# --- perf: kasma, takılma ve bellek (docs/performans-notlari.md) --------------------------------------

## Yerinde ölçülen kare sayısı, soak'un varsayılan süresi (gerçek sn), bellek satırının aralığı (gerçek sn),
## pencere boyu denemesinin tur sayısı ve boyları, boşta bekleme (sn).
const PERF_SAMPLE := 90
const PERF_SOAK_SECONDS := 900.0
const PERF_LOG := 30.0
const PERF_RESIZE_ROUNDS := 120
const PERF_SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1560, 720), Vector2i(1170, 540), Vector2i(1920, 1080)]
const PERF_IDLE := 100.0
## Soak'ta sırayla tutulan türler (şamandırayla; bot türü kendisi seçer, kurallar aynen işler).
const PERF_FISH: Array[String] = ["rudd", "perch", "bream", "carp", "chub", "tench", "silverside", "pike", "zander",
		"mirror_carp", "golden_carp"]


func _play_perf() -> void:
	_use_save(200)
	var db := GameState.db
	var save := GameState.save
	# Rütbe en yüksek bölgeninki, sandal, tekniklerin ilk kamışları (Ayarlar'daki "Hepsini aç" gibi), iyi takım ve
	# büyük file (kova dolmasın diye değil: satış da ölçülür, ama arada atış SAT'a takılmasın).
	var top := 1
	for z in db.zones_of(db.main_spot):
		top = maxi(top, int(z["rank"]))
	save.xp = db.rank_xp[top - 1]
	for id: String in REELS_GEAR:
		if not id in save.owned:
			save.owned.append(id)
		Economy.equip(db, save, id)
	_roomy_bucket()
	save.technique = "float"
	GameState.changed.emit()
	await _wait_frames(2)
	print("PERF başla: %s, pencere %s, grafik %s (3D ölçeği %.2f), %s" % [
			_perf_part if not _perf_part.is_empty() else "yerler", str(DisplayServer.window_get_size()),
			GameState.graphics_level(), get_viewport().scaling_3d_scale, RenderingServer.get_video_adapter_name()])
	await _wait(2.0)
	_perf_tick = 0
	match _perf_part:
		"cold":
			await _perf_cold()
		"soak":
			await _perf_soak()
		"idle":
			await _perf_idle()
		"resize":
			await _perf_resize()
		"fight":
			await _perf_fight()
		_:
			await _perf_places()
	_perf_memory("son")
	_quit()


## Her kare (bot'un _process'i): gerçek saatle kare süresi. Son 30 karenin ortalamasının 2,5 katından ve 16,7 ms'den
## uzun kare "PERF_KARE" satırı olur (o anki olayla: takılmayı olaya bağlamak için).
func _perf_frame() -> void:
	var tick := Time.get_ticks_usec()
	if _perf_on and _perf_tick > 0:
		var ms := (tick - _perf_tick) / 1000.0
		var recent := _perf_frames.slice(maxi(0, _perf_frames.size() - 30))
		var mean := 0.0
		for v in recent:
			mean += v
		mean /= maxf(1.0, float(recent.size()))
		if recent.size() >= 10 and ms > 2.5 * mean and ms > 1000.0 / 60.0:
			print("PERF_KARE %d %s: %.1f ms (ortalama %.1f)" % [_perf_frames.size(), _perf_label, ms, mean])
		_perf_frames.append(ms)
	_perf_tick = tick


## Yerinde PERF_SAMPLE kare: kare süreleri, çizim (sahne, gölge, arayüz), nesne, üçgen.
func _perf_sample(place: String, count: int = PERF_SAMPLE) -> void:
	_perf_label = place
	_perf_frames.clear()
	_perf_on = true
	var started := Time.get_unix_time_from_system()
	var view := get_viewport()
	var draws := Vector3i.ZERO
	var objects := 0
	var primitives := 0
	for i in count:
		await get_tree().process_frame
		draws += Vector3i(view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
				view.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
				view.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		objects += view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)
		primitives += view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	_perf_on = false
	# Ekran kartı nesnelerinin sayacıyla (tools/gl_count.c, GLSAY_EVERY=1) eşlemek için: tools/gl_windows.py.
	print("PERF_ARALIK %s %.3f %.3f %d" % [place, started, Time.get_unix_time_from_system(), count])
	print("PERF %s: %s; çizim sahne %d + gölge %d + arayüz %d, nesne %d, üçgen %d" % [place, _perf_stats(_perf_frames),
			roundi(float(draws.x) / count), roundi(float(draws.y) / count), roundi(float(draws.z) / count),
			roundi(float(objects) / count), roundi(float(primitives) / count)])
	if not _shots_dir.is_empty():
		await _shot("perf_" + place)


## Kare süreleri: sayı, ortalama, ortanca, %95'lik, en uzun; 16,7 ms'yi (60 fps) aşan kare sayısı.
static func _perf_stats(values: PackedFloat32Array) -> String:
	if values.is_empty():
		return "kare yok"
	var sorted := values.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for v in values:
		total += v
		if v > 1000.0 / 60.0:
			over += 1
	var longest := PackedStringArray()
	for i in range(sorted.size() - 1, maxi(-1, sorted.size() - 6), -1):
		longest.append("%.1f" % sorted[i])
	return "%d kare, ort %.2f ms, ortanca %.2f, %%95 %.2f, en uzun %.1f ms, 16,7 ms'yi aşan %d; en uzun 5: %s" % [
			values.size(), total / values.size(), sorted[sorted.size() >> 1], sorted[floori(sorted.size() * 0.95)],
			sorted[-1], over, " ".join(longest)]


## Bellek ve nesne sayıları (PERF_BELLEK satırı): statik bellek, nesne, düğüm, sahipsiz düğüm, kaynak, doku ve tampon
## belleği. Sızıntı varsa sayılar tur tur artar.
func _perf_memory(label: String) -> void:
	print("PERF_BELLEK %s: statik %.1f MB, nesne %d, düğüm %d, sahipsiz düğüm %d, kaynak %d, doku %.1f MB, tampon %.1f MB" % [
			label, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
			int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
			Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0])


## Bir olayın ölçümü (cold): "PERF_SAAT <olay> <kare> <saat>" (shader_compiles.py eşler), olay ve settle sn sonrası
## boyunca en uzun kare "PERF_OLAY".
func _perf_event(label: String, action: Callable, settle: float = 1.5) -> void:
	_perf_label = label
	var at := _perf_frames.size()
	print("PERF_SAAT %s %d %.3f" % [label, at, Time.get_unix_time_from_system()])
	await action.call()
	await _wait(settle)
	var worst := 0.0
	for i in range(at, _perf_frames.size()):
		worst = maxf(worst, _perf_frames[i])
	print("PERF_OLAY %-18s %4d kare, en uzun kare %.1f ms" % [label, _perf_frames.size() - at, worst])


## Açık panelleri (Dialog, fotoğraf modu, kart) kapatır; olta boşa dönene kadar bekler.
func _perf_close() -> void:
	var card: FishCard = main.get("card")
	if card.visible or float(main.get("_card_wait")) >= 0.0:
		await _close_card(card)
	var photo: PhotoMode = main.get("photo")
	if photo.visible:
		photo.close_photo()
	for node in get_tree().get_nodes_in_group("modal"):
		if node is Dialog and (node as Dialog).visible:
			(node as Dialog).close_panel()
	await _wait(0.4)


## Bir panel açılır (open), açık bekler, kapanır.
func _perf_panel(open: Callable, hold: float = 1.2) -> void:
	await _wait_state(FishingSession.State.IDLE, 6.0)
	open.call()
	await _wait(hold)
	await _perf_close()


## Balıkçının önüne bir balık koyup tutar (_catch_here); tutulamazsa olta boşa döner.
func _perf_catch(fish_id: String) -> bool:
	await _perf_close()
	var caught := await _catch_here(fish_id)
	if _state() != FishingSession.State.IDLE:
		await _perf_close()
		if _state() != FishingSession.State.IDLE:
			await _tap(_hud().action_button.get_global_rect().get_center())
			await _wait_state(FishingSession.State.IDLE, 8.0)
	return caught


## Oltayı suya atar (hiçbir balık takılmasın: gölgeler uzağa), misina suda iken ölçer, geri sarar.
func _perf_line_sample() -> void:
	await _wait_state(FishingSession.State.IDLE, 4.0)
	var a := _angler().pos2()
	var f := _angler().facing.normalized()
	await _tap_world(a + f * 2.6)
	var cast := await _wait_until(func() -> bool: return _state() == FishingSession.State.WAITING, 6.0)
	print("PERF misina: olta suda %s (durum %d, misina %s)" % [cast, _state(), (main.get("line") as FishingLine).visible])
	for s in _session().sim.shadows:
		s.pos = a + f * 30.0
		s.mode = FishShadow.Mode.PAUSE
		s.timer = 1_000_000
	await _perf_sample("misina")
	await _tap(_hud().action_button.get_global_rect().get_center())
	await _wait_state(FishingSession.State.IDLE, 8.0)


func _perf_skip_phase() -> void:
	main.call("_debug_time")
	await _wait_frames(2)
	(main.get("scene") as LakeScene).set_look(main.call("_current_look"), true)


func _perf_weather() -> void:
	main.call("_debug_weather")
	await _wait_frames(2)
	(main.get("scene") as LakeScene).set_look(main.call("_current_look"), true)


## Yerler: her biri PERF_SAMPLE kare.
func _perf_places() -> void:
	var db := GameState.db
	var hud := _hud()
	await _perf_sample("iskele")
	# Dede konuşurken (konuşma balonu ekranda).
	await _tap(_screen(_elder().head_point()))
	await _wait(0.3)
	await _perf_sample("dede", 30)
	await _wait(4.0)
	await _perf_line_sample()
	# Çekişme: yakalayış kendi başına sürer (beklemeden başlar), ölçüm çekişmenin içinde (gerilim çubuğu).
	_perf_catch("carp")
	await _wait_until(func() -> bool: return _state() == FishingSession.State.FIGHTING, 30.0)
	await _perf_sample("cekisme", 30)
	await _wait_until(func() -> bool: return _state() == FishingSession.State.IDLE and not (main.get("card") as FishCard).visible, 60.0)
	await _wait(1.0)
	main.call("_on_shop")
	await _wait(0.8)
	await _perf_sample("dukkan")
	await _perf_close()
	await _tap_control(hud.book_button)
	await _wait(0.8)
	await _perf_sample("defter")
	await _perf_close()
	main.call("_on_aquarium")
	await _wait(0.8)
	await _perf_sample("akvaryum")
	await _perf_close()
	main.call("_on_angler")
	await _wait(0.8)
	await _perf_sample("dolap")
	await _perf_close()
	await _tap_control(hud.map_button)
	await _wait(0.8)
	await _perf_sample("harita")
	await _perf_close()
	for z in db.zones_of(db.main_spot):
		await _travel_to(str(z["id"]))
		await _wait(1.0)
		await _perf_sample(str(z["id"]))
	await _travel_to("dock_cove")
	await _wait(1.0)
	for i in 3:
		await _perf_skip_phase()
	await _wait(1.0)
	await _perf_sample("gece")
	await _perf_skip_phase()
	while str(Weather.at(db.rules, GameState.save)) != "rain":
		await _perf_weather()
	await _wait(1.0)
	await _perf_sample("yagmur")


## İlk kez olanlar: her olayın en uzun karesi (PERF_OLAY) ve zamanı (PERF_SAAT; derlemeler için).
func _perf_cold() -> void:
	var db := GameState.db
	var hud := _hud()
	_perf_frames.clear()
	_perf_on = true
	print("PERF_SAAT basla %.3f" % Time.get_unix_time_from_system())
	await _perf_event("ilk_balik", func() -> void: await _perf_catch("rudd"))
	await _perf_event("ikinci_balik", func() -> void: await _perf_catch("perch"))
	await _perf_event("iri_balik", func() -> void: await _perf_catch("carp"))
	await _perf_event("kedi", func() -> void: main.call("_on_cat"))
	await _perf_event("dukkan", func() -> void: await _perf_panel(func() -> void: main.call("_on_shop")))
	await _perf_event("akvaryum", func() -> void: await _perf_panel(func() -> void: main.call("_on_aquarium")))
	await _perf_event("dolap", func() -> void: await _perf_panel(func() -> void: main.call("_on_angler")))
	await _perf_event("defter", func() -> void: await _perf_panel(func() -> void: _tap_control(hud.book_button)))
	await _perf_event("harita", func() -> void: await _perf_panel(func() -> void: _tap_control(hud.map_button)))
	await _perf_event("bugun", func() -> void: await _perf_panel(func() -> void: hud.world_pressed.emit()))
	await _perf_event("ayarlar", func() -> void: await _perf_panel(func() -> void: _tap_control(hud.settings_button)))
	await _perf_event("foto", func() -> void: await _perf_panel(func() -> void: main.call("_open_photo", false)))
	await _perf_event("spin", func() -> void: await _reels_technique("spin"))
	await _perf_event("dip", func() -> void: await _reels_technique("bottom"))
	await _perf_event("samandira", func() -> void: await _reels_technique("float"))
	var fish := 0
	for z in db.zones_of(db.main_spot):
		var id := str(z["id"])
		if id == "dock_cove":
			continue
		await _perf_event("git_" + id, func() -> void: await _travel_to(id))
		await _perf_event("balik_" + id, func() -> void: await _perf_catch(PERF_FISH[(fish + 3) % PERF_FISH.size()]))
		fish += 1
		if id == "stream_mouth":
			await _perf_event("sinek", func() -> void: await _reels_technique("fly"))
			await _perf_event("samandira_" + id, func() -> void: await _reels_technique("float"))
	await _perf_event("git_iskele", func() -> void: await _travel_to("dock_cove"))
	for phase in ["ogle", "aksam", "gece", "sabah"]:
		await _perf_event(phase, func() -> void: await _perf_skip_phase(), 3.0)
	for i in 4:
		await _perf_event("hava_" + str(Weather.at(db.rules, GameState.save)), func() -> void: await _perf_weather(), 3.0)
	await _perf_event("sevgi", func() -> void: main.call("_debug_love"), 2.0)
	await _perf_event("son_balik", func() -> void: await _perf_catch("bream"))
	_perf_on = false
	print("PERF soguk: %s" % _perf_stats(_perf_frames))


## Durmadan oyna (_perf_seconds gerçek sn): bölgeden bölgeye; her bölgede iki balık; her turda vakit atlar, iki turda
## bir satış, üç turda bir hava döner, dört turda bir paneller; saat akar. Her PERF_LOG sn PERF_BELLEK.
func _perf_soak() -> void:
	var db := GameState.db
	var hud := _hud()
	(main.get("world_clock") as WorldClock).frozen = false
	var zones: Array[String] = []
	for z in db.zones_of(db.main_spot):
		zones.append(str(z["id"]))
	var start := Time.get_ticks_msec()
	var next_log := 0.0
	var rounds := 0
	var caught := 0
	var tries := 0
	_perf_frames.clear()
	_perf_on = true
	while (Time.get_ticks_msec() - start) / 1000.0 < _perf_seconds:
		var zone := zones[rounds % zones.size()]
		_perf_label = zone
		await _travel_to(zone)
		for i in 2:
			tries += 1
			if await _perf_catch(PERF_FISH[(caught + i + rounds) % PERF_FISH.size()]):
				caught += 1
			var elapsed := (Time.get_ticks_msec() - start) / 1000.0
			if elapsed >= next_log:
				_perf_memory("%.0f sn, %d tur, %d/%d balık" % [elapsed, rounds, caught, tries])
				next_log += PERF_LOG
		await _perf_skip_phase()
		if rounds % 3 == 2:
			await _perf_weather()
		if rounds % 2 == 1:
			_perf_label = "satis"
			main.call("_go_sell")
			var shop: ShopPanel = main.get("shop_panel")
			await _wait_until(func() -> bool: return shop.visible, 5.0)
			await _wait(0.5)
			var sell := shop.find_child("SellAll", true, false) as Button
			if sell != null and sell.is_visible_in_tree():
				await _tap_control(sell)
				await _wait(0.6)
			await _perf_close()
		if rounds % 4 == 3:
			_perf_label = "paneller"
			await _perf_panel(func() -> void: _tap_control(hud.book_button))
			await _perf_panel(func() -> void: _tap_control(hud.map_button))
			await _perf_panel(func() -> void: hud.world_pressed.emit())
			await _travel_to("dock_cove")
			await _perf_panel(func() -> void: main.call("_on_aquarium"))
			await _perf_panel(func() -> void: main.call("_on_angler"))
			main.call("_on_cat")
			await _wait(1.0)
		rounds += 1
	_perf_on = false
	_perf_memory("%.0f sn, %d tur, %d/%d balık" % [(Time.get_ticks_msec() - start) / 1000.0, rounds, caught, tries])
	print("PERF soak: %s" % _perf_stats(_perf_frames))


## Çekişmede ekran kartında kurulan nesnelerin kaynağı (tools/gl_windows.py ile): uzun bir çekişmede (iri yayın,
## bot çekişmeyi yumuşatır: ReelModel.gentle) her ölçüm aralığında bir parça gizlenir: arayüz, gerilim çubuğu,
## misina, balıkçı, gölgeler.
func _perf_fight() -> void:
	_perf_on = true
	# Balık takılır, sonra çekilmez (parmak yok): bot çekişmeyi yumuşatır (senaryolu ilk avınki gibi: misina
	# kopmaz, balık kaçmaz), çekişme uzun sürer.
	await _wait_state(FishingSession.State.IDLE, 4.0)
	var a := _angler().pos2()
	var f := _angler().facing.normalized()
	_shadow_at(a + f * 4.4, -f, "wels", 900_000)
	await _tap_world(a + f * 2.4)
	await _wait_state(FishingSession.State.BITING, 25.0)
	await _tap(_hud().action_button.get_global_rect().get_center())
	await _wait_until(func() -> bool: return _state() == FishingSession.State.FIGHTING, 10.0)
	var session: FishingSession = main.get("session")
	if session.reel != null:
		session.reel.gentle = true
	await _wait(2.0)
	var hud := _hud()
	var parts := {
		"tam": [],
		"arayuz_yok": [hud],
		"cubuk_yok": [hud.tension_bar],
		"misina_yok": [main.get("line")],
		"balikci_yok": [_angler()],
		"golgeler_yok": [main.get("shadows")],
		"samandira_yok": [main.get("bobber")],
	}
	for part: String in parts:
		if _state() != FishingSession.State.FIGHTING:
			print("PERF fight: çekişme bitti (%s)" % part)
			break
		for node: Node in parts[part]:
			(node as Node).set_process(false)
			if node is CanvasItem:
				(node as CanvasItem).visible = false
			elif node is Node3D:
				(node as Node3D).visible = false
		await _perf_sample(part, 20)
		for node: Node in parts[part]:
			(node as Node).set_process(true)
			if node is CanvasItem:
				(node as CanvasItem).visible = true
			elif node is Node3D:
				(node as Node3D).visible = true
	if _state() == FishingSession.State.FIGHTING:
		await _reel_like_player(6, 60.0)
	await _perf_close()


## Boşta PERF_IDLE sn iskelede (saat akar).
func _perf_idle() -> void:
	(main.get("world_clock") as WorldClock).frozen = false
	_perf_label = "bos"
	_perf_frames.clear()
	_perf_on = true
	await _wait(PERF_IDLE)
	_perf_on = false
	print("PERF bos: %s" % _perf_stats(_perf_frames))


## Pencere boyu PERF_RESIZE_ROUNDS kez değişir; her 20 turda PERF_BELLEK (tur tur artmamalı).
func _perf_resize() -> void:
	_perf_memory("0 boy değişimi")
	for i in PERF_RESIZE_ROUNDS:
		DisplayServer.window_set_size(PERF_SIZES[i % PERF_SIZES.size()])
		await _wait_frames(4)
		if (i + 1) % 20 == 0:
			_perf_memory("%d boy değişimi" % (i + 1))
	DisplayServer.window_set_size(PERF_SIZES[0])
	await _wait_frames(4)


# --- Hazırlık ----------------------------------------------------------------------

## Yakın çekim: kamerayı noktaya hemen yerleştirir (main.bot_camera açıkken).
func _frame_on(point: Vector3, zoom: float, pitch: float = FollowCamera.PITCH) -> void:
	var camera: FollowCamera = main.get("camera")
	camera.zoom = zoom
	camera.pitch = pitch
	camera.snap(point)


## Bot için kayıt: sabit seed; catches = 0 ise ilk av senaryolu.
func _use_save(catches: int) -> void:
	var save := SaveData.create_new(GameState.clock.now_unix())
	save.seed = WORLD_SEED
	save.session = 1
	save.catches = catches
	save.settings = GameState.save.settings.duplicate()
	# Makinenin ayarları botu şaşırtmasın: ölçüm kapalı (isteyen senaryo kendisi açar; ölçüm açıkken gezinin beş
	# dokunuşu ölçümü kapatırdı).
	save.settings["perf"] = false
	if not _locale.is_empty():
		save.settings["locale"] = _locale
	if not _intro:
		Story.mark_seen(save)
	# Balıkçı seçilmiş sayılır (yeni oyunun seçim ekranı yalnızca character ve video senaryolarında: film botları
	# seçim ekranına takılmasın).
	if _scenario != "character" and _scenario != "video":
		save.flags["chose_character"] = true
	# Kıyafetlerin duyurusu yalnızca outfits senaryosunda: ötekilerde her kıyafet görülmüş sayılır (yeni kıyafet
	# bildirimi ve Dede'nin dolap sözü eski denetimlerin bildirimlerini, sözlerini ve çizimini şaşırtmasın).
	if _scenario != "outfits":
		for e in GameState.db.outfits.items:
			# supporter senaryosunda paketin kıyafetleri satın alınınca duyurulur.
			if _scenario == "supporter" and str(e["unlock"]) == "supporter":
				continue
			save.flags[Outfits.FLAG % str(e["id"])] = Outfits.SEEN
		save.flags["told_outfit"] = true
	# Dede'nin istekleri yalnızca requests senaryosunda: ötekilerde yuvalar hiç dolmaz, Dede'nin istek sözü yok
	# (rütbe 2'den sonra gelen istekler sözlerin sırasını, sevgiyi ve parayı değiştirip eski denetimleri
	# şaşırtmasın).
	if not _scenario in ["requests", "tasks"]:
		save.request_day = 1 << 30
		save.flags["told_requests"] = true
	# İlk adımların (Görevler) bildirimi yalnızca tasks senaryosunda: ötekilerde her adım görülmüş, rozet yok
	# ("Görev tamam" bildirimi eski denetimlerin bildirimlerini şaşırtmasın).
	if _scenario != "tasks":
		for id in FirstSteps.STEPS:
			FirstSteps.mark_seen(save, id)
		save.flags["steps_init"] = true
		save.flags["steps_viewed"] = FirstSteps.STEPS.size()
	# Gölün Sırrı yalnızca secret senaryosunda: ötekilerde şişe hiç çıkmaz (sıradaki şişe çok uzak balıkta;
	# bildirim, Dede'nin sözü ve çizim eski denetimleri şaşırtmasın).
	if _scenario != "secret":
		save.letter_at = 1 << 30
	# Tekir yalnızca cat, outfits ve video senaryolarında acıkır: ötekilerde hep tok (balıklı balonun çizimi ve
	# Dede'nin açlık sözü eski denetimlerin çizimini ve sözlerini şaşırtmasın).
	if not _scenario in ["cat", "outfits", "video"]:
		save.cat_meal_at = 1 << 30
	# Bölge canavarları (yapı 5) yalnızca boss senaryosunda: ötekilerde tam takımla atılan bir atış canavar çağırıp
	# eski denetimleri şaşırtmasın.
	(main.get("boss") as BossPresenter).enabled = _scenario == "boss"
	# Oyun saati donuk: senaryolar sabah ve açık havada, görüntüler eskisi gibi (world saati kendisi sürer).
	(main.get("world_clock") as WorldClock).frozen = true
	GameState.use_save(save)
	GameState.apply_locale()
	GameState.changed.emit()


## Uzun senaryolarda kova dolmasın (dolu kovada atılmaz, eylem düğmesi SAT olur): en büyük file.
func _roomy_bucket() -> void:
	if not "keepnet_huge" in GameState.save.owned:
		GameState.save.owned.append("keepnet_huge")


## Canlı bir gölgeyi p'ye koyar (heading'e bakarak, uyuyan), diğerlerini uzağa park eder.
## fish_id verilirse balığın türü o olur (çekişme kontrolleri için); percentile (ppm) verilirse
## boyu da (boy, yıldız ve gölge uzunluğu yeniden hesaplanır).
func _shadow_at(p: Vector2, heading: Vector2, fish_id: String, percentile: int = -1) -> FishShadow:
	var sim := _session().sim
	var parks := [Vector2(-10, -4), Vector2(-7, -5), Vector2(5.5, -2.5), Vector2(-12, -6)]
	var chosen: FishShadow = null
	var i := 0
	for s in sim.shadows:
		if s.mode == FishShadow.Mode.FLEE or s.mode == FishShadow.Mode.HOOKED:
			continue
		if chosen == null:
			chosen = s
			continue
		s.pos = _park_fn.call(i, p) if _park_fn.is_valid() else parks[i % parks.size()]
		s.mode = FishShadow.Mode.PAUSE
		s.timer = 1_000_000
		i += 1
	if chosen == null:
		return null
	chosen.pos = p
	chosen.heading = heading.normalized()
	chosen.mode = FishShadow.Mode.PAUSE
	chosen.timer = 1_000_000
	if _shadow_seed >= 0:
		chosen.seed = _shadow_seed
	_placed = chosen
	_no_bites = false
	if percentile >= 0:
		chosen.percentile = percentile
	if not fish_id.is_empty() or percentile >= 0:
		var db := GameState.db
		if not fish_id.is_empty():
			chosen.fish_index = db.fish_index(fish_id)
			chosen.fish_id = fish_id
		var def := db.fish_def(chosen.fish_index)
		chosen.rarity = int(def["rarity"])
		chosen.size_cm = FishTable.size_cm(def, chosen.percentile)
		chosen.stars = FishTable.stars(chosen.percentile)
		chosen.length = FishTable.shadow_length(def, chosen.percentile)
	return chosen


func _session() -> FishingSession:
	return main.get("session")


func _state() -> FishingSession.State:
	return _session().state


func _angler() -> Angler:
	return main.get("angler")


func _hud() -> Hud:
	return main.get("hud")


func _elder() -> Elder:
	return main.get("elder")


func _nine() -> Nine:
	return main.get("nine")


func _check(label: String, ok: bool) -> void:
	_results.append("%s: %s" % [label, "TAMAM" if ok else "OLMADI"])


# --- Dokunma taklidi -----------------------------------------------------------------

func _screen(world: Vector3) -> Vector2:
	return (main.get("camera") as Camera3D).unproject_position(world)


## Viewport koordinatını pencere koordinatına çevirir (Input.parse_input_event pencereyi bekler).
func _to_window(p: Vector2) -> Vector2:
	return get_viewport().get_screen_transform() * p


func _touch(index: int, pos: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = index
	ev.position = _to_window(pos)
	ev.pressed = pressed
	Input.parse_input_event(ev)
	if pressed:
		_finger_pos[index] = pos
		if not _hide_fingers:
			_overlay.call("finger_down", index, pos)
	else:
		_finger_pos.erase(index)
		_overlay.call("finger_up", index)


func _tap(pos: Vector2, index: int = 0) -> void:
	_touch(index, pos, true)
	await _wait_frames(2)
	_touch(index, pos, false)
	await _wait_frames(2)


## Basılı parmağı pos'a kaydırır (sürükleme olayı).
func _drag(index: int, pos: Vector2) -> void:
	var ev := InputEventScreenDrag.new()
	ev.index = index
	ev.position = _to_window(pos)
	ev.relative = ev.position - _to_window(_finger_pos.get(index, pos))
	Input.parse_input_event(ev)
	_finger_pos[index] = pos
	if not _hide_fingers:
		_overlay.call("finger_move", index, pos)


## Göldeki bir noktaya dokunur (iskelede güverte yüksekliğinde).
func _tap_world(p: Vector2) -> void:
	var lake := _session().lake
	var y := LakeScene.DOCK_HEIGHT + 0.04 if lake.on_dock(p) else 0.0
	await _tap(_screen(Vector3(p.x, y, p.y)))


func _wait_state(state: FishingSession.State, timeout: float) -> bool:
	return await _wait_until(func() -> bool: return _state() == state, timeout)


func _quit() -> void:
	# Sesleri önce durdur: ses sunucusu çalanları bıraksın (çıkışta sızıntı uyarısı olmasın).
	Sounds.stop_all()
	await _wait_frames(6)
	get_tree().quit()


func _wait_frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _wait_until(condition: Callable, timeout: float) -> bool:
	var elapsed := 0.0
	while elapsed < timeout:
		if bool(condition.call()):
			return true
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	return bool(condition.call())


func _shot(shot_name: String) -> void:
	# Geliştirme sürümünün FPS yazısı ekran görüntüsüne girmez (ölçüm açıkken girer: gezi).
	var hud := _hud()
	var fps: Label = hud.get("_fps")
	var hide := fps != null and fps.visible and not hud.perf
	if hide:
		fps.visible = false
	await RenderingServer.frame_post_draw
	if hide:
		fps.visible = true
	if _shots_dir.is_empty():
		return
	var path := _shots_dir.path_join(shot_name + ".png")
	get_viewport().get_texture().get_image().save_png(path)
	print("ekran görüntüsü: ", path)
