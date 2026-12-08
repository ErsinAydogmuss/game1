# Yol Haritası

Yarı zamanlı çalışma (iş arasında) ve kodun Claude tarafından yazılması varsayıldı. Süreler tahmin; önemli olan sıra. Her adım ayrı commit; adım bitince kısa bir "telefonda dene" listesi gelir.

## Faz 0: Kurulum

- [x] Saha araştırması ve fikir seçimi (Olta: Gölün Sırrı).
- [x] Godot projesi, testler ve iPhone dışa aktarma ayarı (1. hafta, adım 2).
- [ ] Mac'teki Claude Code ile telefona ilk yükleme: [`iphone-kurulum.md`](iphone-kurulum.md).
  - **Not:** ücretsiz Apple hesabıyla aynı anda en fazla 3 uygulama yüklenebilir; Kazı da bunlardan biri.
- [ ] **Apple Developer** (99 $/yıl) ve **Google Play Console** (25 $): dış testçilerden önce.

## Faz 1: Prototip

### H1: Çekirdek his ve stil

Plan: suya dokun ve at → gölge yaklaşır, dürter, ısırır → VUR → gerilimli çekme → balık elde ve kartta.

- [x] Karar kaydı.
- [x] Kısa tasarım belgesi ([`gdd.md`](gdd.md)), bu yol haritası, görsel istekleri ([`gorsel-istekleri.md`](gorsel-istekleri.md)).
- [x] Proje iskeleti: Kazı'nın test koşucusu, kayıt, arayüz parçaları ve ses motoru; yer tutucu göl; iPhone ayarı. (Bot altyapısı 4. adımda.)
- [x] Çekirdek mantık ve testler: `ContentDB`, `LakeShape`, `ShadowSim`, `BiteRules`, `ReelModel`, `FishTable`, `FishingSession`, `Records`, `SaveData`. Denge raporu: `tools/reel_report.gd`.
- [x] Gri kutu oynanış.
  - [x] Göl şeklinden su ve kumsal, yer tutucu balıkçı ve şamandıra, misina ve gölgeler.
  - [x] Dokunma kontrolleri, HUD, gerilim çubuğu, Dede'nin ipucu çubuğu, balık kartı.
  - [x] Sesler (`tools/make_sounds.py`) ve titreşim; `controls` ve `first` bot senaryoları.
  - [ ] **1. telefon denemesi** (Ersin).
- [x] Göl görselleri:
  - arazi ve kumsal;
  - su (derinlik rengi, dalga, parıltı, köpük);
  - gölge ve halkalar;
  - iskele, sallanan sazlık, KayKit ağaçları, kayalar, tepeler ve küçük bir kamp.
- [x] Balıkçı (kız; KayKit Rogue), olta, misina, şamandıra; 5 balığın 3D modeli; elde balık ve kart.
- [x] Ek işler (vakit kalırsa):
  - [x] iskelede oturan Dede (bakar, konuşur, sevinir; dokununca öğüt verir);
  - [x] `hero` ve `fish` senaryoları;
  - [x] kısa video (35 sn, `video` senaryosu).
- [x] README, CREDITS, kod incelemesi (3 ayrı inceleme: çekirdek, akış ve arayüz, 3B; bulgular düzeltildi), "telefonda dene" listesi.

### Ersin'in ilk geri bildirimi

"Oyun mantığını beğendim, temel olarak güzel." İstekler: daha büyük göl, dükkân ve ekipman, balıklarda nadirlik, çeşitli teknikler, daha profesyonel görseller, Claude'un önerileri. Araştırma ve iki tur sorudan sonra H2 "Büyük Göl" planı çıktı. Tasarım: [`gdd.md`](gdd.md) §10.

### H2: "Büyük Göl" ← şu an buradayız

- **Her adım:** ayrı commit.
- **Her dalganın sonunda:** inceleme, video, "telefonda dene" listesi, sürüm artışı.
- **Görseller ve 3D paketler:** gelene kadar kodla çizilen yedekler kullanılır; iş beklemez.

**Dalga 0 — Hazırlık**

- [x] Tasarım belgeleri (gdd §10, bu yol haritası).
- [x] Görsel istekleri Parti 1–2 ([`gorsel-istekleri.md`](gorsel-istekleri.md)); 9 dilimli çerçeve desteği (`UiKit.framed`).
- [x] Mac'te CC0 3D paket indirme görevi ([`mac-indirme.md`](mac-indirme.md)).

**Dalga 1 — Dükkân, takım, para, nadirlik, defter → v0.2**

- [x] İçerik v2: 6 nadirlik kademesi ve simgeleri, takım verisi (`data/gear.json`), rütbe (`data/progression.json`), oyunun gölü `big_lake` (testlerin gölü `home_lake` sabit).
- [x] Takımın çekişmeye etkisi (`GearStats`): menzil, güç, sarma, fren, misina, iğne, şamandıra, kepçe; en iyi takım korkulukları.
- [x] Para, kova, rütbe, oranlar ve şans garantisi (`Economy`, `Bucket`, `Rank`, `CatchOdds`); kayıt v2 ve göç testi.
- [x] HUD'da para, kova ve rütbe.
- [x] Nine ve dükkân binası: KayKit Mage'den Nine (yazma, önlük, gözlük), kodla ahşap dükkân; dokununca selam.
- [x] Dükkân paneli (sekmeler, kartlar, al ve tak, rütbe kilidi), kova ve satış; `shop` bot senaryosu. Takım çantası teknik düğmesiyle Dalga 3'te.
- [x] Nadirliğin gölgede ve kartta görünmesi: simgeli rozetler, gölgede pırıltı / ışıltı / iz, efsanevi gölgede Dede'nin uyarısı ve ezgi, yakalamada 2B etiket, kartta Dede'nin sözü; gri tonlama denetimi (`rarity` senaryosu).
- [x] Balık Defteri: sayfalı 6×2 ızgara (siluet ve nadirlik simgesi), rekor ve sayılar, ipuçları (sevdiği yem, görülme sıklığı), takımla gerçek oranlar ve şans garantisi sayaçları; HUD'da defter düğmesi. (Kaydırmalı metin mektuplarla Dalga 4'te.)
- [x] Denge botu (`SessionSim`; süreler gerçek oturumdan `tools/session_timing.gd` ile) ve korkuluk testleri (`test_session_sim.gd`); ekonomi raporu (gdd §10.4); oran kataloğu ([`balik-katalogu.md`](balik-katalogu.md)); yemler kendi türünü belirgin çağırır, kartta gerçek şans; `shop` senaryosu.
- [x] Kapanış: inceleme (10 bulgu düzeltildi), tanıtım videosu (Nine, dükkân, defter, nadir ve destansı balık), telefonda dene listesi. **v0.2.**

**Ara sürüm v0.2.1 — Ersin'in görselleri ve 3D paketler**

Ersin Parti 1–2 görsellerini (19 sayfa) ve Mac'te indirdiği CC0 3D paketleri yükledi; hepsi Dalga 2'den önce bağlandı.

- [x] Görseller kesildi: arayüz, takım, portreler, uygulama ikonu ve logo (`process_images.gd`; mor nesneli sayfalarda yalnızca kenar temizliği).
- [x] Çerçeveler ve düğmeler: panel, kart, sekme, kurdele, hap, balon; basılı ve pasif düğmeler; yazı süse binmez.
- [x] Nadirlik rozetleri (görselden) ve çerçeveleri (balık kartı, defter ayrıntısı); gri tonlamada şekliyle ayrılır.
- [x] İkonlar ve takım resimleri: dükkân sekmeleri, HEPSİNİ SAT kesesi, "kova dolu" bildirimi göle dönen balıkla.
- [x] Dede ve Nine'nin yüzleri sözle değişir (gülümser, anlatır, şaşırır).
- [x] Uygulama ikonu (zıplayan koi), açılış ekranında logo, ayarlarda logo.
- [x] Göl kenarı hedef ekrana yaklaştı: KayKit orman paketinden ağaçlar, korular, çalılar, çimen ve yosunlu kayalar; kodla nilüfer ve çiçekler; Kenney kampı ve iskeleye bağlı sandal (dokununca Dede konuşur). Çizim 180 → 160.
- [x] Kapanış: inceleme (5 bulgu ve küçük öneriler düzeltildi: ipucu çubuğuna sığmayan söz, uzak koruların yerleşmemesi, dükkân panelinin sekmeden sekmeye büyümesi, sandala yutulan atış dokunuşu, balık kartının fazla küçülmesi), tanıtım videosu, telefonda dene listesi. **v0.2.1.**

**Dalga 2 — Büyük göl → v0.3**

- [x] Göl verisi v2: havzalar (her birinin derinliği ve kıyı eğimi) ve bölgeler, yürünebilen dünya; testler için sabit küçük göl (bit bit eskisi gibi, altın test); kıyı ızgarası 3,5 kat hızlı ve önbellekli; kuşbakışı önizleme aracı.
- [x] Gölgeler bölgelere göre doğar: balıkçının çevresinde ve yalnızca avlandığı bölgede (inceleme düzeltmesi: defterin ve dükkânın gösterdiği oran gerçek oran); türü bölgeden; yürüyünce peşinden gelir; şans garantisi bulunulan bölgede.
- [x] Kıyı yolu ve dünya sınırı: dokunulan yere sudan geçmeden, kısa yönden; kilitli bölgenin çitinde durur, Dede söyler; ormanın kenarı yürünmez (büyük gölde U biçimi).
- [x] Göl sahnesi ve bölge süsleri: büyük göl oyunun gölü; her bölgenin kendi süsleri (sık kamış, nilüfer tarlası, iri kayalar, dere), çitler ve tabelalar, şamandıralar; bölgeye girince adı; su rengi metreye göre; çizim iskelede 164 → 142.
- [x] Harita ve hızlı geçiş: gölün verisinden kodla çizilen harita (bölge rozetleri, kilitler, "Yeni!", Buradasın, çitler, şamandıralar); açık bölgeye dokun → ekran kararır, oraya geçilir; yeni bölge açılınca bildirim, Dede ve nabız; `map` bot senaryosu.
- [x] Sandal: dükkânın Ekstra sekmesinde (kovalar tek kartta); iskeledeki sandala ya da haritada derin ortaya dokun → ekran kararır, şamandıranın yanında sandaldasın; yürüme yok, dokunuş atış; gölgeler yalnızca derin ortada, sandalın altına girmez; sıradaki şamandıra; "Kıyıya dön"; `boat` bot senaryosu.
- [x] Bölge balıkları: 7 yeni tür (gümüş balığı, çapak, tatlısu kefali, kadife, sudak, altın sazan, mersin), her biri kendi bölgesinde ve kodla kendi görünüşünde (mersinde sivri burun, plakalar, bıyık; altın sazanda koi lekeleri; kadifede kırmızı göz); kendi çekişi ve sevdiği yem; mersin koruma altında: kovaya girmez, kartta Dede'nin sözüyle göle bırakılır. Defter 12 tür, tek sayfa.
- [x] Denge: denge botu bölge bölge oynar (yeni bölgeyi merak eder, sonra tutmadığı türü, sonra kazancı arar; sandala biriktirir); rütbe eğrisi uzadı (rütbe 3 / 5 / 7 / 9 ≈ 10 / 24 / 46 / 75. dakika; eski kayıtta rütbe korunur, kayıt v3), sandal 3.500 para (≈ 2 saatte); dere ağzı kayalık burundan az kazandırmasın diye turna ve yayın arttı.
- [x] Su ve zemin: kıyıya gelen dalga çizgileri, derede akıntı; çimen öbekleri, orman zemini, gölü dolaşan toprak yol, ıslak kum, kayalık burunda yosunlu taş (kodla; Ersin'in zemin karoları gelince onlarla).
- [x] Telefonda hız ölçümü: ayarlarda sürüm yazısına 5 dokunuş (sol üstte FPS, çizim, üçgen), geliştirme sürümünde "Bütün bölgeleri aç", `tour` bot senaryosu, kurulum belgesinde ölçüm adımları (`iphone-kurulum.md` 12. adım). Telefondaki sayılar Ersin'den gelecek.
- [x] Kapanış: üç inceleme ajanı (çekirdek, sunum, araçlar ve belgeler). Düzeltilen bulgular: gölgeler gösterilen oranın bölgesinde doğmuyordu, kapalı çitten düz yürüyüşle geçilebiliyordu, dükkânın arkasındaki çayırın bölgesi yoktu, derin ortanın uzak kıyı şeridi başka bölgelere sayılıyordu, sandalın dibindeki gölge takılıyordu, harita ve ayarlar telefonda küçülüyordu; küçük öneriler de yapıldı. Tanıtım videosu (turna, yeni bölge, Nine, harita, altın sazan, sandal, mersin), telefonda dene listesi. **v0.3.**

**Ara sürüm v0.3.1 — Parti 3–4 görselleri ve telefondaki geri bildirim**

- [x] Parti 3 görselleri oyunda: zemin dokuları (çimen, kum, toprak yol, yosunlu taş), bölge rozetleri (harita ve bildirimler), harita kâğıdı ve çıkartmaları (sazlık, nilüfer, kayalar, ağaçlar, sandal, dükkân), harita ikonları (iğne, kilit, pusula, şamandıra, çit tabelası) ve "Kıyıya dön" düğmesinde çapa.
- [x] Parti 4 görselleri (teknikler) kesildi; Dalga 3'te oyuna girdi.
- [x] Sis: oyun alanı berrak. Üstel sis yerine 35 m'de başlayan derinlik sisi, bloom yok, doygunluk ayarı kalktı (Ersin: "telefonda sisli").
- [x] İri balık takım ister (Ersin: "iskelede takım almadan bütün balıkları tutabiliyorum"):
  - İri türlerin boyu çekişini artırır.
  - Kamış ve misinanın taşıması var: bambu 3★, cam elyafı ve naylon 4★, karbon ve örgü 5★.
  - Taşımayı aşan balıkta "Çok iri!" bildirimi çıkar; sakinken de kırmızıya çeker, koparır. Ardından Dede eksik takımı adıyla söyler.
  - Dükkân kartında "İri balık" yıldızları var.
  - Kolay modda iri balık yalnızca yavaş gelir (Kolay çekme 18 Kasım 2026'da kaldırıldı: tek mod).
  - Bkz. `docs/gdd.md` §5.
- [ ] Telefonda deneme ve hız ölçümü: Ersin'in sorun listesi.

**Dalga 3 — Teknikler → v0.4 ✅** (5 kişilik test kaldı)

- [x] Teknik soyutlaması: ısırmaya kadarki kısım tekniğin (`Technique`, şamandıra `FloatTechnique`); gölgeler tekniğin profilini okur (`TechniqueRules`). Şamandıra bit bit aynı (altın test).
- [x] Takım çantasının temeli: makara ve misina her teknikte ortak, her tekniğin kendi yuvaları; türlerin teknik yatkınlığı (şamandırada oranlar ve katalog aynı); kayıt v4 (elindeki teknik, kerevit tuzakları).
- [x] Spin (rütbe 2): basılı tut, yem gelir; bırak, batar. Yırtıcı oynayan yemin peşine düşer, dur-kalk ritmiyle saldırır (basılıysa kendiliğinden takılır, değilse VUR). Otlu yerde bekleyen yem takılır. 3 spin kamışı, 6 yapay yem. Takım Çantası (sol alttaki teknik düğmesi), dükkânın başlığında teknik düğmeleri, Dede'nin spin sözleri ve ilk atış ipuçları; `technique` bot senaryosu; denge botu spini kullanır (spin takımı 4–10. dakikada).
- [x] Dip (rütbe 4): dokunduğun yöne uzağa atar, olta balıkçının yanındaki sehpada; balık yemin çevresine toplanır (yem sepetiyle daha çabuk). Zil tek tük = kokluyor, dokunma; zil durmadan = VUR. Kamera kurşunu da gösterecek kadar uzaklaşır. 3 dip kamışı, kurşun ve yem sepeti, aynalı sazan (sazlık ve derin orta, yalnızca dip). Dede'nin dip sözleri ve ilk atış ipuçları; `technique` senaryosunda dip bölümü; dip takımı 19–33. dakikada.
- [x] Sinek (rütbe 7, yalnızca dere ağzında): sinek akıntıyla sürüklenir; alabalık altına gelir, halka çıkınca VUR (0,5 sn); halkadan önce dokunmak kaçırır; durgun suya düşen sinek döner, Dede akıntıyı söyler. Alabalık (Nadir) ve dere alabalığı (Destansı, iri) çekişirken sudan sıçrar. 3 sinek kamışı, 3 sinek. Dere ağzından çıkınca şamandıraya dönülür; Dede'nin sinek sözleri ve ilk atış ipuçları; `technique` senaryosunda sinek bölümü; sinek kamışı 64–88. dakikada.
- [x] Kerevit tuzağı (rütbe 3): Takım Çantası'nın altındaki satırdan sazlığa ya da kayalık buruna bırakılır; gerçek saatle, oyun kapalıyken de 20 dakikada bir kerevit, en çok 4; içi kurulunca belli, saat geri alınınca kayıp ya da kazanç yok. Suda turuncu şamandıra ve "2/4" rozeti; dokununca toplanır (uzaktaysa balıkçı yürür), boşsa bekle ya da kaldır. Kerevit (Sıradan; kodla 3B modeli, defterde Ersin'in resmi), 3 tuzak (Ekstra sekmesi), haritada tuzaklar, sesler, Dede'nin ve Nine'nin sözleri; `trap` bot senaryosu ve `technique` senaryosunda tuzak bölümü; denge botu tuzak kurar ve toplar (ilk tuzak 10–17. dakikada); gerçek v4 kayıt örneği.
- [x] Teknik balıkları: aynalı sazan (dip), alabalık ve dere alabalığı (sinek, az da spin), kerevit (tuzak, az da dip); şamandırayla gelmezler (şamandıranın oranları değişmedi).
- [x] Defter ve katalog: 16 tür iki sayfada; oranlar elindeki teknikle (başlıkta tekniğin adı); tutulmamış türün ipucu en sevdiği yemi, yapay yemi ya da sineği, tuzağını ("Tuzağa girer: Sazlık, Kayalık Burun") ve tekniğini söyler. Katalogda tekniklerin yatkınlık tablosu, her bölgede her teknikle oranlar ve tuzak tablosu; çekişme raporu tekniklere açıldı (`--technique=`).
- [x] Dede'nin teknik ipuçları: bölgenin önerisi (sazlıkta ve derin ortada dip, nilüferli koyda ve kayalıkta spin, dere ağzında sinek; orada başka teknikle tutana bir kez) ve Dede'ye dokununca açılmış tekniklerin öğütleri.
- [x] Denge: Dede'nin önerdiği teknik o bölgede şamandıradan az kazandırmaz (test); dip yayının tekniği ve daha çabuk (balık yeme çabuk toplanır, kamışlar güçlü), spin nilüferli koyda ve kayalıkta öne çıkar; kerevit 10 para, tuzaklar ucuzladı; bot büyük kovayı erken alır (43–54. dk); bütün takım 13,5–13,9 saatte (hedef 8–15).
- [x] Kapanış: üç inceleme ajanı (çekirdek, sunum, araçlar ve belgeler) ve düzeltmeleri; tanıtım videosu; telefon boyutunda README görüntüleri; iskelede en çok 150 çizim (`tour`); sürüm 0.4.
- [ ] **5 kişiye oynat** (aşağıdaki sorular). Devam ya da vazgeç burada verilir; Dalga 4–5 beklemez.

**Ara sürüm v0.4.1 — Ersin'in telefon geri bildirimi**

Ersin oyunu telefonda oynadı, altı şey istedi; her birinde önerilen seçeneği seçti. Her madde ayrı commit.

- [x] Deneme düğmeleri (Ayarlar'da sürüm yazısına 5 dokunuş, geliştirme sürümünde): HEPSİNİ AÇ, +1.000 ve
  +10.000 para, RÜTBE +1 (gerçek rütbe atlama akışıyla; bildirimler panel kapanınca çıkar).
- [x] Kumdaki gölge (Ersin: "kuma kadar gölgelik çıkıyor"): çekişmede balık suyun kenarında durur; gölge ve
  halkalar kıyıda söner.
- [x] Kova dolunca SAT (Ersin: "kova doluyken balık tutmaya izin vermeyelim"): dolu kovada atılmaz; eylem düğmesi
  yeşil SAT olur, basınca Nine'nin tezgâhına gidilir (sandaldaysan önce kıyıya), dükkân Kova sekmesinde açılır.
- [x] Kamış ve makara görünüşü (Ersin: "oltaları geliştirsek bile görünümü hep aynı"): her kamış dükkândaki
  resmi gibi (bambu boğumlu, karbon siyah ve altın, sinekte uzun mantar sap), makara kuşanılan makaranın renginde;
  dipteki sehpada da kuşanılan kamış. Olta 8 çizimden 4'e indi.
- [x] Yürüme halkası (Ersin: "solda yürüme mekanizması"): sol altta sabit joystick, yalnızca halkada başlayan
  dokunuşu alır; dokunarak yürüme de kaldı.
- [x] Hikâye (Ersin: "oyunun başlangıcında bir hikâyesi yok"): yeni oyunda ~50 sn'lik açılış filmi (Nine ve Dede
  gölün öyküsünü anlatır, Gölün Bekçisi'nin dev gölgesi geçer, Dede ilk oltasını verir); Ayarlar'da HİKÂYE ile
  yeniden izlenir; rütbe 3, 6, 10, 15 ve 20'de Dede hikâyeyi sürdürür.
- [x] Kapanış: inceleme ajanı (düzeltilenler: soluk yürüme halkasına basmak oyuna geçip geri sarılırken arkaya
  atış kuyruklayabiliyordu; filmde Dede'nin efsane uyarısı ve bildirimler gizli arayüzde kayboluyordu; film
  botu en geniş çekimi ölçmüyordu; denge botu satıştan sonra dolan kovada atabiliyordu; eski belge satırları),
  bütün KONTROL botları telefon oranında ve çentik payıyla (controls, first, story, shop, map, boat, technique,
  trap, fly, rods, guide, tour: iskele 141 çizim), belgeler, sürüm 0.4.1.
- [ ] Ersin telefonda dener ([`iphone-kurulum.md`](iphone-kurulum.md) 20–26).

**Dalga 4 — Canlı dünya → v0.5**

Ersin'in seçimleri (hepsi önerilen): balık kovadan ve yeni tür kartından göle bırakılır; istekler ve Dede'yle çay üstteki saat çipinin "Bugün" panelinde; final rütbe 12–14 civarında; Ay Turnası ve Kocabaş mersin gibi göle bırakılır.

- [x] Parti 5a görsel promptları ([`gorsel-istekleri.md`](gorsel-istekleri.md)): Ersin görselleri üretirken kod yazılır.
- [x] Oyun saati ve hava: 24 dakikalık gün (4 vakit), her günün tohumlu havası, vakit ve havaya göre oranlar (defter ve dükkânda da), yağmurda balık çabuk gelir, Ay Turnası (gece) ve Kocabaş (yağmurlu gece), üst ortada saat çipi, kayıt v5 (dalganın bütün alanları), geliştirme düğmeleri VAKİT +, HAVA, SEVGİ +50, `world` botu.
- [x] Vakit ışığı, gece, yağmur, sis; Dede'yle çay; vakit müziği: akşam, ay ışığı, yağmur, sis, bulut gölgeleri, fırtınada şimşek ve gök gürültüsü, Nine'nin feneri ve lambalar, ateşböcekleri; saat çipine dokununca "Bugün" paneli (bugünün ve yarının havası, Dede'yle çay), Dede'nin vakte ve havaya ilk sözleri; dört vaktin müziği ve dükkânın valsi, gece ve yağmur sesleri.
- [x] Tut-bırak, göl sevgisi, çöp toplama: sol üstteki kovaya dokununca Kova paneli (BIRAK, HEPSİNİ BIRAK, SAT), yeni tür kartında "Göle bırak", göl sevgisinin seviyeleri (kalpli bildirim, Dede, "Bugün" panelinde sevgi kartı), dipte ve tuzakta çöp (çizme, teneke, plastik şişe, paslı anahtar), göl güzelleşir (çiçekler, çiçekli nilüferler, berrak su, gündüz kelebekler), denge botu bırakır ve çöp toplar (sevgi 6'sı rütbe 12–14 olurken), `release` botu; saat çipinin dokunma kutusu artık altındaki suya yapılan atışı yutmuyor.
- [x] Dede'nin istekleri: rütbe 2'de açılır; her oyun günü boş yuvalar dolar (3 istek: tür, boy, teknik, bölge, vakit, nadir, yağmur, bırakma, çöp, tuzak), süre sınırı yok, günde bir ücretsiz değiştirme; "Bugün" panelinde istek kartları, saat çipinde rozet; biten istek para, rütbe puanı ve göl sevgisi verir, Dede "aferin" der; rehberin 9. sayfası "Göl yaşıyor" (rehber 10 sayfa); denge botu istekleri yapar (saatte ~4 istek, kazancın ~%7'si), `requests` botu.
- [x] Gölün Sırrı: mektuplar ve harita parçaları. Rütbe 3'ten sonra her bölgeden bir şişe (sırayla, aralarında 15 balık; sonuncusu sandalla derin ortada): dokununca balıkçı gidip alır, genç Nine ile Dede'nin mektubu açılır (6 mektup, mektup kâğıdında), Dede yazanı tanır. Dede'nin dört altın isteği ayrı yuvada (akşam nilüferli koyda turna, gece 3 balık, 5 balık bırak, gece derin ortada diple yayın): her biri haritanın bir parçası. Defterde "Gölün Sırrı" sekmesi (mektuplar, 2×2 harita yapbozu, altın hamur); dört parça tamamsa haritada X. Göl sevgisi 6'da Nine altın hamur verir. Denge botu da oynar: final hazır 151–188. dakikada (rütbe 13–14). `secret` botu; geliştirme düğmesi SIR +.
- [x] Gölün Sırrı: final, Gölün Bekçisi, bitiş sahnesi. Final hazır olunca Bekçi bırakılana kadar her gece sisli; gece sandalla haritanın X'ine (derin ortanın ilk şamandırası) gidip dibe atınca Gölün Bekçisi belirir (o gece X'te yem onun), iki dalışında BIRAK; kaçarsa 25 sn sonra döner. Tutulunca elde gösterilmez: Masalsı kart, "Göle bırak", bitiş filmi (Bekçi sandalın çevresinde döner ve dalar, şafak, göl çiçek açar, Dede ve Nine sevinir) ve jenerik. Oyun sonrası: Ayarlar'da BİTİŞ, rütbe 20'nin yeni sözü, kendiliğinden gelen sisli gecelerde Bekçi yine çıkar. Denge botu da oynar: Bekçi 152–209. dakikada. `keeper` botu.
- [x] Kapanış (v0.5): üç inceleme ajanı (çekirdek, sunum, araçlar ve belgeler; düzeltilenler: şafaktan sonra bırakılan
  Bekçi'nin günü gecenin günü, bilinmeyen istek türü kayıttan düşer, denge botunda şafaktan sonra Bekçi gelmez, saat
  arka plandan dönünce sıçramaz, bozuk kayıtta açılış hatası, bot denetimleri sıkılaştı), bütün KONTROL botları telefon
  oranında ve çentik payıyla, hepsi TAMAM (controls, first, story, shop, map, boat, technique, trap, fly, rods, tour:
  iskele 142 çizim, guide, rarity, world, release, requests, secret, keeper; yazısı çok olanlar İngilizce de: story,
  guide, world, release, requests, secret, keeper), dışa aktarma paketi, `save_v5.json` örneği ve okuma testi,
  tanıtım videosu (akşam isteği, çay, fenerli gece, yağmur, şişe, Bekçi'nin gölgesi), iki Reels videosu ("Gece başka
  bir göl", "Gölün Sırrı"), telefon boyutunda README görüntüleri, belgeler; sürüm 0.5.
- [ ] Ersin telefonda dener ([`iphone-kurulum.md`](iphone-kurulum.md) 27–36).

**Dalga 5 — Yuva ve kişilik → v0.6**

Ersin'in seçimleri (hepsi önerilen): akvaryuma her türün en irisi kendiliğinden girer; ziyaretçi kutusu para verir, en
çok 2 saatlik; Tekir'i beslemek kıyafet ve süs getirir; kıyafetler balıkçına dokununca açılan dolaptan.

- [x] 0. Parti 5b görsel promptları (`docs/gorsel-istekleri.md`: ev ikonları, fotoğraf çerçeveleri, akvaryumun arka planı).
- [x] 1. Akvaryum ve kayıt v6: tezgâhta tank (dükkânın ağında, çizim eklemez), Akvaryum paneli (canlı tank), bağış
  kutusu (gerçek saatle, en çok 2 saatlik), dükkânda kendiliğinden toplama, denge botu, `aquarium` botu. Kayıt v6
  dalganın bütün alanlarını tek göçle ekler (akvaryum, Tekir, kıyafet, balıkçı).
- [x] 2. Tekir (kedi): Quaternius kedisi gri tekir deseniyle (tek çizim), iskele koyunda balıkçının yanında yürür,
  başka bölgede evine döner, dokununca mırlar, 8 balıkta bir acıkır ve kovadaki en ucuz balığı yer; sesler (miyav,
  mırlama, yeme); saat çipinde vakit ve hava ikonu tek çizim (kediye yer açar); `cat` botu. Hediyeleri 4. adımda.
- [x] 3. Karakter seçimi ve erkek balıkçı: KayKit Knight sarı yağmurlukla (kızınkiyle aynı iskelet, duruşlar ve
  çizim), yeni oyunda filmden önce seçim ekranı (canlı önizlemeler), balıkçına dokununca dolap (seçim hemen değişir),
  `character` botu.
- [x] 4. Kıyafetler: 8 şapka (kodla, tek ağ), 7 yelek rengi (gövdenin malzemesinde), 5 olta kaplaması; rütbe, defter,
  istek, göl sevgisi, Bekçi ve Tekir'in beş hediyesiyle açılır (geriye dönük); dolabın Şapka, Yelek, Olta sekmeleri
  (canlı önizleme, karolar, kilitlide şart ve ilerleme, yeni rozeti); yeni kıyafet bildirimi ve Dede; `outfits` botu.
- [x] 5. Fotoğraf modu: Ayarlar'dan ve balık kartından; arayüz ve dünyadaki yazılar gizli, oyun donuk; sürükle-döndür,
  yakınlaştırma, çerçeveler (yok, ahşap, polaroid, çiçek; kapanışta eski kâğıt) ve logo; deklanşör PNG'yi `user://photos`'a yazar (iPhone'da
  Dosyalar → Olta → photos); `photo` botu.
- [x] 6. Kapanış (v0.6): üç inceleme ajanı (çekirdek, sunum, araçlar ve belgeler; düzeltilenler: v0.5'te hiç
  oynamamış kayıt da balıkçısını seçer, Nine tanka kendisi dokunmuş oyuncuya "tanka dokun" demez, yelek adları
  "Mavi yelek" gibi, Tekir'in hediyesinde hediye ikonu, rehberde Tekir'in sayıları veriden, jenerikte Quaternius,
  botlarda Tekir tok, bot ve test denetimleri sıkılaştı), karttan fotoğrafta balıkçı kameraya döner, eski kâğıt
  çerçevesi, rehberin 11. sayfası "Yuva", `save_v6.json` örneği ve okuma testi, bütün KONTROL botları telefon
  oranında ve çentik payıyla (yazısı çok olanlar İngilizce de; 30 koşu, hepsi TAMAM), dışa aktarma paketi, tanıtım videosu (seçim ekranı,
  oğlan balıkçı, karttan fotoğraf, Tekir'in hediyesi, dolap, akvaryum, akşam fotoğrafı), README görüntüleri,
  belgeler; sürüm 0.6.
- [x] Parti 5a–5b görselleri oyunda (v0.6'dan sonra): saat çipi ve Bugün paneli ikonları (çipte tek atlas, tek çizim),
  mektup kâğıdı ve genç Nine ile Dede, sırrın haritası, hikâye eşyaları (ışıltı saydam: `despill: glow`), Bekçi'nin
  kartı, bildirimi ve defteri, jenerikte bitiş resmi, fotoğraf çerçeveleri, akvaryumun arka planı, Tekir'in mama
  kabı, seçim ekranında ve dolapta balıkçı portreleri, README'de tanıtım görseli; etkilenen botlar TAMAM.
- [ ] Ersin telefonda dener ([`iphone-kurulum.md`](iphone-kurulum.md) 37–49: v0.6, görseller, reklamlar) ve hızı ölçer.

**5 kişilik test** (Kazı'nın 5 kişilik testiyle birlikte yapılabilir). Sorular:

- İlk 30 saniyede ne yapacaklarını anladılar mı?
- Gölgeleri gördüler mi? Gölgenin önüne atmayı kendiliğinden buldular mı?
- VUR anı adil mi? Erken dokunup kaçırdılar mı?
- Çekişme zevkli mi, zor mu? (Kolay çekme yok: tek mod; zorlanan olursa VUR penceresi ve kopma süresi ayarlanır.)
- Dükkânda ne alacaklarını anladılar mı? Yeni teknikleri denediler mi?
- "Bir atış daha" dediler mi? Ertesi gün oyunu kendiliğinden açtılar mı?
- Kazı'ya benziyor mu, farklı mı geldi?

**Devam ya da vazgeç:** 5 kişiden en az 3'ü "bir atış daha" diyor ve ertesi gün açıyorsa devam. Değilse sorun bulunur; düzeltilir ya da ikinci fikre (Pofuduk Adası) geçilir.

## Faz 2: Dikey dilim

Tekne, Gölün Sırrı, kostümler ve akvaryum H2'ye taşındı.

- [ ] Köy ve köylüler.
- [ ] İkinci su (nehir).
- [ ] Sonar (Kazı'daki dedektör gibi).
- [ ] Kıyı süsleri ve tarifler: bulunan tarif türü garanti eder.

## Reklamlar ve mağaza (sürüyor; 4 Kasım 2026)

Ersin Olta'yı da Kazı gibi App Store ve Google Play'e çıkarıyor. Kararları: hedef kitle 13 yaş ve üstü (yaş sorusu
yok), ödüllü reklam + seyrek geçiş reklamı, ödüllü reklamın dört yeri. Yerler ve kurallar: [`gdd.md`](gdd.md) §11.
Ersin'in yapacakları (AdMob, mağazalar): [`reklam-kurulum.md`](reklam-kurulum.md).

- [x] A1 Altyapı: Poing Studios'un AdMob eklentisi, `AdRules`, `Ads` (sahte sağlayıcıyla), iPhone ve Android dışa
  aktarma ayarları (`com.juiloot.olta`, AAB, izinler, izleme izninin açıklaması).
- [x] A2 Teklifler: satışta 2 katı, kaçan Nadir+ balığı kurtar, Dede'nin isteği 2 katı, akvaryum kutusu 2 katı; geçiş
  reklamı (harita, sandal, çay); "Reklamlar hakkında" kartı; Ayarlar'da Gizlilik ve Lisanslar; `ads` botu.
- [x] A3 Denge: reklam izleyen oyuncu saatte +%17–30 para (ilk sınırlarla +%56'ydı; satış 30 dakikada bir ve günde 4,
  istek ve akvaryum günde 3); ilerleme aynı. Denge botu `SessionSim.ads`, `economy_report --ads`, korkuluk.
- [x] A4 Yayın: gizlilik politikası (`gizlilik-sayfasi/`), mağaza metinleri, beyanlar ve inceleme notu
  (`magaza/`), Play'in ikonu ve öne çıkan görseli (`magaza/gorsel/`), mağaza ekran görüntüleri (`store` botu,
  `magaza/ekran/`: iPhone 6,9", iPad 13", Play; Türkçe ve İngilizce), Mac'te derleme görevi (`reklam-mac.md`,
  `tools/check_aab.py`), sürüm 1.0.0 (Android sürüm kodu 1, iPhone yapı numarası 1). Ekran kaydını Ersin çeker
  (`magaza/yayin.md`).
- [ ] A5 Gerçek AdMob kimlikleri (Ersin gönderince) ve son denetim.
- [x] A6 Reklamlar Kazı gibi (27 Kasım 2026, Ersin: "çok az reklam çıkıyor"): geçiş reklamı satışa gidişte de (SAT'la
  Nine'ye giderken, iskelede satıştan sonra dükkân kapanınca; önceden bir bölgede durup satan hiç görmüyordu), satışta
  2 katı günde 8 ve 10 dakikada bir. Reklamlı oyuncu saatte +%48–69 (ortalama +%55); saatte ~3 geçiş, ~8 ödüllü
  reklam. iPhone yapı 6, Android yapı 7.

## Destekçi Paketi ve Buz Gölü (sürüyor; 8 Aralık 2026)

Ersin: "bu oyuna para ile satılabilecek bir şey eklemek istiyorum, 100 TL'ye yeni bir harita mı bir özellik mi?"
Araştırma ve seçenekler sohbette; Ersin'in kararları:

- **Tek ürün: Destekçi Paketi**, Türkiye'de 99,99 TL (öteki ülkelerde kendi kademesi, ör. 2,99–3,99 $), tek seferlik
  (iade edilmeyen, "non-consumable"), GERİ YÜKLE düğmesiyle.
- **İçinde:** geçiş reklamları kalkar (ödüllü reklamlar isteğe bağlı kalır: ödülleri oyun parası, oyun parası
  gerçek parayla satılmaz); balıkçı takımı (kaptan şapkası, altın yelek, altın olta kaplaması), Tekir'e fular, sandal
  boyası, altın fotoğraf çerçevesi; sonra **Buz Gölü** (paketin içinde: erken alanlar da alır).
- **Buz Gölü:** donmuş göl; buzda yürüyüp delik açarak avlanma (yeni teknik), buzun altında gölgeler, kar; rütbe 5'ten
  sonra oynanır. Kazancı ana gölün o anki bölgesini geçmez (yoksa oyun parası satılmış olur: `test_economy`
  denetleyecek); türleri defterde ayrı sayfada (ana gölün 19 türü ve finali paketsiz tamamlanır).
- **iPhone'da en düşük iOS 17** (satın alma eklentisinin şartı; önce 15): iPhone 8 ve X bugünkü sürümde kalır.

Adımlar (her biri ayrı commit; sonunda inceleme ajanı):

- [x] D1 Satın alma altyapısı: OpenIAP'in `godot-iap` eklentisi (MIT; iPhone'da StoreKit 2, Android'de Play
  Billing), `Purchases` katmanı (masaüstünde ve botta sahte sağlayıcı, Kazı'nın `Ads`'i gibi), ürün kimlikleri
  `data/store.json`, sahiplik kayıtta; açılışta mağaza sessizce geri yükler (yeniden kurulan oyunda paket döner).
  Ödenen paket oyunda hiç geri alınmaz: mağazanın bir an boş cevap vermesi paketi silmesin. iPhone'da en düşük
  iOS 17 (eklentinin StoreKit 2 parçası). Lisanslar sayfasında eklenti ve Google Play Billing. `test_store` ✅
- [x] D2 Paketin süsleri ve reklamsız: kıyafetlerde yeni şart "destekçi" (sona eklenir): kaptan şapkası, altın yelek
  (parıltılı, pullu), altın kaplama; dolap 5 sütun (şapkalar 9). Tekir'in fuları (kedinin gölgelendiricisinde) ve
  sandalın boyası (lacivert gövde, krem iç; paletin boyalı kopyası): ikisi de çizim eklemez, destekçi açıp kapatabilir
  (seçenekler D3'te Destekçi sekmesinde). Altın fotoğraf çerçevesi yalnızca destekçide. Destekçiye geçiş reklamı yok
  (yüklenmez de); ödüllü reklamlar isteğe bağlı kalır.
- [x] D3 Nine'nin dükkânında Destekçi Paketi: dükkânda yeni sekmeye yer yok, Ekstra sekmesinin sonunda paketin kartı
  (mağazanın fiyatı; alındıysa SENDE) → Destekçi paneli: içindekiler (ikonlarıyla; Buz Gölü B'de eklenir: henüz
  olmayan bir şey vaat edilmez), not, SATIN AL · fiyat (fiyat gelmediyse YİNE DENE: fiyatsız satın alma düğmesi yok),
  GERİ YÜKLE, durum satırı (vazgeçildi, ödeme bekliyor, tamamlanmadı, mağazaya bağlanılamadı, geri yüklendi, bulunamadı);
  paket alındıysa teşekkür ve süslerin düğmeleri (fular, boya). Satın alınca bildirim "Teşekkürler!", Dede'nin sözü
  (yalnızca oyuncu kendisi satın aldıysa) ve "Dolapta 3 yeni kıyafet!". Dolapta paketsizin karosu kilitli ("Destekçi
  Paketi'nde"). Ayarlar'ın geliştirme düğmesi DESTEKÇİ / PAKETSİZ. Dede ve Nine ısrar etmez, geri sayım yok.
  `supporter` botu ✅
- [x] D4 Mağaza: Ersin'in işleri (App Store Connect: Ücretli Uygulamalar Sözleşmesi, banka ve vergi bilgisi, ürün;
  Google Play: ödeme profili, ürün), beyanlar ("uygulama içi satın alma var"), gizlilik sayfası, Mac görevi, sürüm
  notları, yeni yapı; inceleme ajanı. Sürüm 1.1.0, iPhone yapı 7, Android yapı 8 (en düşük iOS 17: iPhone 8 ve X
  1.0.0'da kalır). Ersin'in işleri ve mağaza adımları `docs/magaza/yayin.md` "Destekçi Paketi", Mac'teki Claude'un
  görevi `docs/magaza/mac-yayin-gorevi.md` "Şimdiki durum", ürünün metinleri ve sürüm notları
  `docs/magaza/magaza-metinleri.md`, Apple'ın inceleme görüntüsü `docs/magaza/iap/`, gizlilik sayfası 1.1 (§5
  satın alma), `tools/check_aab.py` BILLING iznini denetler; telefon denemesi 81–85. ✅ (Ersin'in sözleşme, banka ve
  vergi işleri ile Mac'teki gönderim bekliyor)

**Buz Gölü (B; sürüm 1.2.0, 1.1.0 yayına çıktıktan sonra).** Ersin'in seçimleri (8 Aralık 2026, hepsi "(Önerilen)"):
ayrı dağ gölü, delik aç ve oynat, yalnızca Dede, 5 tür ve 1 canavar. Tasarım `gdd.md` §10.10. Ersin'in
seçmedikleri: Nine'nin kulübesi ve Tekir buzda yok, bu yüzden satış Dede'nin kızağıyla (dükkân uzaktan açılır,
satış da yapılır) ve buz takımı Nine'nin dükkânında. Her adım ayrı commit ve push, sonunda "telefonda dene" listesi:

- [x] B1 Göl değiştirme ve dağ gölünün iskeleti: `spots.json`'da ikinci oynanan göl `ice_lake` (iki havza, buz:
  `frozen`, üstünde yürünür, dokununca oraya yürünür; dünya küçük; 5 tür `fish.json`'da), `ContentDB` birden çok gölü
  yükler (bölge kimlikleri göller arasında eşsiz, gölün rütbesi ve paketi `rank`, `supporter`; ana göl baştan açık ve
  donmamış), kayıt v10 (kaldığı göl `place`, Buz Gölü'nün şans garantisi `ice_pity`; örneği
  `tests/fixtures/save_v10.json`), `IceLake` (kimler girer, açılışta hangi göl), main seçili gölü kurar (geçiş:
  kararmanın arkasında sahne yeniden kurulur, `GameState.arriving`, `Fade.cover`), ana göle ait olanlar (Nine, dükkân,
  akvaryum, Tekir, sandal, kamp, tuzak, şişe, Bekçi, film) buzda kurulmaz; haritanın başlığında "BUZ GÖLÜ" düğmesi
  (paketsiz: paketin paneli, rütbe 4: not, rütbe 5: geçer) ve buzda "KÖY GÖLÜ"; Dede ters kovanın üstünde, gece feneri;
  SAT → Dede'nin kızağı (Nine'nin dükkânı yerinde açılır, satışlı); akvaryum yalnızca ana gölün türleri. Geçici
  görünüş: düz beyaz buz, atış yok (Dede "önce delik"). `ice` botunun ilk bölümü (18 KONTROL); HEPSİNİ AÇ buzun
  rütbesini de verir (paketi DESTEKÇİ düğmesi). Sürüm 1.2.0'a kadar yalnızca geliştirme sürümünde (`olta/ice_lake`).
- [x] B2 Kar ve buz: buzun gölgelendiricisi `ice.gdshader` (derinliğe göre sığda beyazımsı, derinde berrak koyu mavi;
  çatlaklar iki katlı hücre ağı, kırağı, donmuş kabarcıklar, rüzgârın uzattığı kar öbekleri (kar yağarken artar),
  güneşte pırıltı; buzun altındaki gölgeler mavi `ShadowLayer.UNDER_ICE`), karlı zemin (`ground.gdshader` `snow`: kar
  dalgacıkları, ormanın gölgesi, çiğnenmiş yol, kıyıda buzlu kenar; Ersin'in karoları gelince onlarla), kayalarda,
  ağaçlarda ve çalılarda kar (`moss.gdshader` `snow`: yukarı bakan yüzler beyaz, yosun yok), uzakta karlı dağlar (tek
  ağ, doruğu kar çizgisinin üstünde), kar yağışı (yağmurlu gün; `AmbientParticles` "snow", tek çizim), soğuk ışık
  (`DayLook.icy`), Dede'nin feneri (gece ışık havuzu) ve kızağı, haritada donmuş göl (`map.gdshader` `frozen`), saat
  çipinde ve panellerde kar ikonu (`SkyIcons` "weather_snow", kodla), Dede'nin buzdaki hava sözleri, ortam sesi
  rüzgâr ve buzun çıtırtısı (`ice`), kar yağarken `snow`; ısındırma rafında kar; `ice` botunda görünüşler (7 görünüş,
  ÖLÇÜ satırları, gölge karşıtlığı ≥0,25, en çok 106 çizim), `test_ice_look`.
- [x] B3 Buz tekniği: çekirdek (B3a) `IceTechnique` (yem yalnızca yanındaki deliğe iner; basılıyken kalkar, bırakınca
  dibin üstüne süzülür; uzun basış eve getirir; gölge yalnızca oynayan yemi her yönden fark eder, dürter, ısırır: VUR;
  çekişme dikey: uzaklık yemin derinliği, kaçma sınırı derinlik + 2 m) ve `IceHoles` (en çok 3, dördüncüsü en eskisini
  dondurur; derin su ve kıyıdan uzak; kayda yazılmaz), takım (3 buz kamışı: ilki Dede'nin hediyesi, 3 jig), dükkânda
  buz sekmeleri ve Takım Çantası'nda buz karosu (yalnızca buzdayken), göl değişince teknik hatırlanır
  (`Economy.fallback_technique`), rehber ve defter yalnızca ana gölün teknikleri, `test_ice_technique`. Sunum (B3b):
  buza dokun → yürü ve burguyla del (`IceDrill`: döner, gömülür, kırıntı; burgunun sesi `drill`; titreşim), sığ buzda
  "buz çok kalın", delikler tek ağ (`IceHoleMarkers`), jig (`Bobber` "jig"; oynarken delikte parıltı), sonar
  (`Hud.IceSonar`: derinlik, dip, gelen balık, ısırınca kırmızı), eylem düğmesi DELİK AÇ / İNDİR / OYNAT, halkalar
  yalnızca deliklerde, Dede'nin hediyesi ve buz öğütleri, ilk 3 atışın ipuçları; yem dibe hızlı süzülür (dibin üstünde
  oynatma: çekişme ~2 sn). Ölçüm: `session_timing.gd -- --technique=ice --spot=ice_lake` (yürüyüp delen bot) →
  `sim.json` `techniques.ice`, `reel_report.gd -- --technique=ice` (dikey kaçma sınırı). `ice` botu: delik, oynatma,
  balık, dikey çekişme, dördüncü delik (`--part=jig` yalnızca bu bölüm; 110 çizim). Rehberde Buz Gölü sayfası B5'e
  kaldı (sekme satırına 12. sayfa sığmıyor).
- [x] B4 Türler ve canavar: 5 tür (Ripus, Kutup Alabalığı, Gelincik Balığı, Göl Alası, Kristal Balık; kodla
  biçimleri `FishMesh`, gelincikte çene bıyığı) ve Ak Sakal (iki dalış, en az 4 m derinden; en iyi buz takımı; %35 zar;
  ödül 2500), oranlar ve kendi şans garantisi (`ice_pity`), defterde "Buz Gölü n / 6" sayfası (KÖY GÖLÜ / BUZ GÖLÜ
  düğmesi), bölge kartında Ak Sakal, akvaryum, kıyafetler ve istekler buz türlerini almaz, buzda bırakmak sevgi
  vermez; katalog (`fish_catalog.gd`: Buz Gölü bölümü). Çekişme: hep basılı tutan başlangıç takımıyla ripus dışında
  çoğunu koparır, en iyi buz takımıyla da gelincik, göl alası ve kristal balıkta %62–78 (`test_reel_model`
  `test_ice_gear_keeps_skill_relevant`; Ak Sakal `test_bosses`). `ice` botu `_ice_species` (`--part=species`): kart,
  bırakma, bölge kartı, defter, Ak Sakal; `fish` botu `--fish=ripus,arctic_char,…`.
- [x] B5 Denge ve yayın: `test_economy` (buzun dakikada parası ve rütbe puanı ana gölün aynı rütbedeki en iyi
  bölgesini geçmez; denge botu buzda oynar: `SessionSim` `sim.json` `techniques.ice`), `ice` botu tam (geçiş, delik,
  oynatma, çekişme, kızakla satış, canavar, dönüş, çizim ≤150, TR ve EN), rehberde Buz Gölü sayfası (sekmeler iki
  satır ya da buzda ayrı rehber), Destekçi panelinin içindekilerine Buz Gölü, mağazanın ürün metni, sürüm 1.2.0
  (iPhone yapı 8, Android 9), telefon denemesi, mağaza görüntüsü (isteğe bağlı), inceleme ajanı.
  - [x] B5a denge: buz balıkları ×1,35 değerli (Ersin'in seçimi "(Önerilen)"; ripus 9, kutup alabalığı 22, gelincik
    46, göl alası 108); `test_economy` `test_ice_lake_pays_less_than_the_main_lake` (her rütbede, üç takım
    kademesinde, her jig: buzun dakikada parası ve rütbe puanı kıyının en iyi bölgesinin altında); denge botu buzda
    (`SessionSim.ice_from_rank`: paketi alır, buza geçer, kızakla satar, buz takımı alır, Ak Sakal'ı kovalar; istek,
    sevgi, Tekir, akvaryum, tuzak yok), `test_session_sim` `test_ice_lake_bot_earns_less`, `economy_report --ice`:
    ilk saatte buz ana gölün parasının %60–71'i, 10 saatte %34–40 (docs/gdd.md §10.10).
  - [x] B5b rehber ve paket: rehberin 12. sayfası Buz Gölü (`GuidePages.pages()`: yalnızca yapıda Buz Gölü varken;
    dört karo, kilit "ice": Destekçi hapı, sonra rütbe 5; sekmeler sıkıştı: 12 sekme ve İLERİ eski satırdan dar;
    buzda "?" bu sayfayı açar), Destekçi panelinin ilk karosu Buz Gölü (altı karo eski genişlikte), giriş ve dükkân
    kartının yazısı, mağazanın ürün metni (iki mağaza, 1.2.0); `test_guide` `test_ice_page`,
    `test_supporter_contents_list_the_ice_lake`, `guide` ve `supporter` botları.
  - [x] B5c yayın: `ice` botu tam (geçiş, delik, oynatma, çekişme, türler, Ak Sakal, görünüşler, kızakla satış, dönüş,
    paket silinince ana göl; TR ve EN; çizim en çok 119), yayın sürümünde Buz Gölü açık (project.godot `[olta]`
    `ice_lake=true`, `test_release_build_has_the_ice_lake`), sürüm 1.2.0 (iPhone yapı 8, Android 9), sürüm notları,
    Apple'ın ürün inceleme görüntüsü (Buz Gölü karosuyla), inceleme notu, Mac görevi "Şimdiki durum", telefon denemesi
    86–94, inceleme ajanı. Mağazanın ekran görüntülerine Buz Gölü eklenmedi (isteğe bağlıydı; Ersin isterse `store`
    botuna bir buz çekimi).
- [x] **1.2.1: Parti 6 görselleri** (8 Aralık 2026; Ersin Mac'teki Claude'a Gemini'de ürettirdi,
  `docs/gorsel-gemini-gorevi.md`). İki sayfa: buz kamışları ve jig'ler (`gear_ice`: dükkânın kartları, Takım paneli,
  JİG sekmesinin ikonu), buzun ikonları (`ice_icons`: teknik ikonu, eylem düğmesinin DELİK AÇ / OYNAT / İNDİR'i,
  Buz Gölü'nün rozeti, haritada Dede'nin kızağı, rehberin karoları). Kesim aracında tam yollu ad (bir sayfa üç
  klasöre). Sürüm 1.2.1, iPhone yapı 9, Android 10; sürüm notu; Mac görevi "Şimdiki durum"; telefon denemesi 95–97.
  Karlı zemin karoları ve haritadaki kartın resmi istenmedi (kodla çizilen kar ve buz yeterli görüldü).

## Faz 3: Ücretsiz oyun katmanı

- [ ] Doğrudan satış: kostüm ve görünüş süsleri; gerçek para fiyatı her zaman görünür (Destekçi Paketi: yukarıda).
- [x] Ödüllü reklam (isteğe bağlı) ve seyrek geçiş reklamı: yukarıda (A1–A2).
- [ ] Reklamsız / destekçi paketi; süresi dolmayan sezon kartı.
- [ ] ~~Karma kitle kurulumu~~: Ersin 13 yaş ve üstünü seçti (Kazı gibi). Play bir gün "çocuklara hitap ediyor" derse
  karma kitleye dönülür (`Ads.CHILD_DIRECTED`).
- [ ] Google kapalı testi (12 kişi × 14 gün) + TestFlight. Kendi analitiğimiz yok (mağazaların istatistikleri yeter).

## Faz 4: Soft launch

- [ ] Birkaç ülkede yayın.
- [ ] Ölçütler: 1. gün dönüş ≥ %35, 7. gün ≥ %10, çökmesiz oturum ≥ %99,5.
- [ ] Ölç → düzelt → tekrar ölç.

## Faz 5: Online ve LiveOps

- [ ] Hesap ve bulut kayıt.
- [ ] Arkadaşın akvaryumunu gezme, hediye, köyün ortak hedefi.
- [ ] Sezonlar: yeni türler ve süsler (sezon bitince kaybolmaz, sonra geri gelir).
