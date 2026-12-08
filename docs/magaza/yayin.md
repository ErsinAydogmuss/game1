# Yayın: Google Play ve App Store beyanları, inceleme notu

Olta: Gölün Sırrı'nın mağaza sürümü (1.0.0) için Ersin'in iki konsolda dolduracakları. Kazı'da işe yarayanlar örnek
alındı (Kazı'nın reposunda `docs/android-yayin.md` §9, App Store'un "Information Needed" (2.1) cevabı). Metinler:
[`magaza-metinleri.md`](magaza-metinleri.md). AdMob ve gizlilik sayfası: [`../reklam-kurulum.md`](../reklam-kurulum.md).
Derleme: [`../reklam-mac.md`](../reklam-mac.md).

## Künye

| | |
|---|---|
| Ad | Olta: Gölün Sırrı (İngilizcesi: Olta: Secret of the Lake) |
| Paket kimliği | `com.juiloot.olta` (iki mağazada da) |
| Sürüm | 1.1.0 (Destekçi Paketi), iOS yapı numarası 7, Android sürüm kodu 8 (her yeni yüklemede +1; 1.0.0 yayında) |
| Kategori | Oyun → Simülasyon (Play: Simülasyon; App Store: Games → Simulation, ikinci: Casual) |
| Hedef kitle | 13 yaş ve üstü (Kazı gibi; çocuk kategorisi değil) |
| Gizlilik politikası | `https://ersinaydogmuss.github.io/olta-gizlilik/` (kaynağı `docs/gizlilik-sayfasi/index.html`) |
| Web sitesi | `https://ersinaydogmuss.github.io` (app-ads.txt orada) |
| İletişim e-postası | `ersincodes@gmail.com` (Kazı'nınki) |
| Geliştirici adı | Play'de **Juiloot** yazılabilir (Play Console → Ayarlar → Geliştirici hesabı). App Store'da kişisel hesapta kimlikteki ad soyad görünür; "Juiloot" için hesabın şirkete (Organization: Ltd. ya da A.Ş., D-U-N-S numarası) çevrilmesi gerekir. |

## Gizlilik sayfası (ilk iş)

1. GitHub'da herkese açık `olta-gizlilik` deposunu aç (Kazı'nın `kazi-gizlilik`'i gibi).
2. Bu repodaki `docs/gizlilik-sayfasi/index.html` dosyasını o deponun köküne `index.html` olarak yükle (GitHub'da
   **Add file → Upload files**). İstersen bana depoyu açtığını söyle; ben yüklerim.
3. **Settings → Pages → Branch: main** → Save. Birkaç dakika sonra `https://ersinaydogmuss.github.io/olta-gizlilik/`
   açılır. Oyunun içindeki "Gizlilik politikası" düğmesi bu adresi açar.

## Google Play Console

### Uygulama içeriği beyanları

- **Gizlilik politikası:** yukarıdaki adres.
- **Reklamlar:** "Evet, uygulamam reklam içeriyor". Mağaza sayfasında "Reklam içerir" etiketi çıkar.
- **Uygulama erişimi:** "Tüm işlevler özel erişim gerekmeden kullanılabilir" (hesap ya da giriş yok).
- **Reklam kimliği:** "Evet"; amaç **Reklam veya pazarlama** (ve Analiz). `AD_ID` iznini reklam SDK'sı ekler.
- **İçerik derecelendirmesi** (IARC anketi): şiddet yok, korku yok (Gölün Bekçisi dost bir efsane), kumar yok (parayla
  şans satılmaz; oranlar ve şans garantisi görünür), kullanıcılar arası iletişim yok, konum paylaşımı yok, dijital satın
  alma **var** (1.1.0'dan beri: Destekçi Paketi, tek seferlik; rastgele ürün ya da şans satılmaz). Sonuç büyük olasılıkla PEGI 3 / USK 0 / ESRB Everyone.
- **Hedef kitle ve içerik:** yaş grupları **13–15, 16–17, 18 ve üstü** (13 yaş altı seçilmez: Aileler politikası ve
  çocuğa yönelik reklam gelirdi; o zaman `Ads.CHILD_DIRECTED = true` gerekir). "Uygulama çocukların ilgisini çekebilir mi"
  sorusuna dürüst cevap: oyun her yaşa hitap eden rahat bir oyun; Play "çocuklara hitap ediyor" derse karma kitleye
  dönülür (`CLAUDE.md`, Gelir kuralları 2).
- **Veri güvenliği** (Google'ın AdMob tablosuna göre; oyunun kendisi bir şey toplamaz):

  | Veri türü | Toplanıyor | Paylaşılıyor | Amaç |
  |---|---|---|---|
  | Konum → Yaklaşık konum (IP adresinden) | Evet | Evet (Google) | Reklam, Analiz, Dolandırıcılığı önleme |
  | Uygulama etkinliği → Uygulama etkileşimleri | Evet | Evet | Reklam, Analiz, Dolandırıcılığı önleme |
  | Uygulama bilgileri ve performansı → Teşhis | Evet | Evet | Analiz, Dolandırıcılığı önleme |
  | Cihaz veya diğer kimlikler → Reklam kimliği, uygulama grubu kimliği | Evet | Evet | Reklam, Analiz, Dolandırıcılığı önleme |

  - Veriler aktarılırken şifreleniyor: **Evet**.
  - Kullanıcı verinin silinmesini isteyebilir mi: **Hayır** (sunucu ve hesap yok; reklam kimliği telefonun ayarlarından).
  - Toplama isteğe bağlı mı: **Hayır** (reklamlar için gerekli); AB'de onay penceresi ve Ayarlar → Gizlilik → Reklam
    seçimleri ayrıca var.
  - Fotoğraflar: oyun fotoğraf çeker ama cihazdan çıkmaz (toplanmaz, paylaşılmaz): beyan edilmez.
- **Haber uygulaması, sağlık, finans, devlet:** hayır.

### Mağaza girişi

- Metinler `magaza-metinleri.md`; İngilizcesi çeviri olarak.
- Görseller (`docs/magaza/gorsel/`): 512×512 ikon `play_ikon_512.png` (uygulama ikonun), 1024×500 öne çıkan görsel
  `play_one_cikan_1024x500.png` (tanıtım görselin ve logon). Ekran görüntüleri: `docs/magaza/ekran/tr/play/` (sekiz
  tane, 1920×1080; aşağıda, "Ekran görüntüleri").
- **Kategori:** Oyun → Simülasyon; etiketler: Balıkçılık, Rahat, Tek oyunculu.

### Sürümler

1. **Dahili test** → AAB (`reklam-mac.md`) → test kullanıcıları.
2. **Kapalı test:** kişisel hesap 13 Kasım 2023'ten sonra açıldıysa üretimden önce en az 12 test kullanıcısı 14 gün
   kapalı testte olmalı. Kazı'da nasıl geçildiyse aynısı.
3. **Üretim:** Play Console'un ana sayfası eksikleri listeler.

## App Store Connect

### Uygulamayı aç

**Uygulamalar → + → Yeni Uygulama:** platform iOS, ad **Olta: Gölün Sırrı**, birincil dil Türkçe, paket kimliği
`com.juiloot.olta` (listede yoksa önce developer.apple.com → Identifiers'ta kaydet), SKU `olta`, kullanıcı erişimi tam.

### App Privacy (Uygulama Gizliliği)

**Veri topluyor musunuz: Evet** (AdMob). Seçilecekler:

| Veri türü | Bağlantılı mı (kimliğe) | İzleme için mi | Amaç |
|---|---|---|---|
| Konum → Yaklaşık konum | Hayır | Evet | Üçüncü taraf reklamı, Analiz |
| Tanımlayıcılar → Cihaz kimliği (IDFA) | Hayır | Evet | Üçüncü taraf reklamı, Analiz |
| Kullanım verileri → Ürün etkileşimi | Hayır | Evet | Üçüncü taraf reklamı, Analiz |
| Kullanım verileri → Reklam verileri | Hayır | Evet | Üçüncü taraf reklamı |
| Teşhis → Çökme verileri, Performans verileri | Hayır | Hayır | Analiz |

"İzleme" (tracking): kullanıcı izin verirse reklam kimliği (IDFA) başka şirketlerin uygulamalarıyla ilişkilendirilir:
**Evet**. Oyun izni Google'ın UMP'si üzerinden Apple'ın ATT penceresiyle ister (`NSUserTrackingUsageDescription`).

### Yaş derecelendirmesi

Anket: çizgi film şiddeti yok, korku yok, kumar ve şans oyunu yok (ödüllü reklam ve şans garantisi kumar değil; parayla
şans satılmaz), sınırsız web erişimi yok, kullanıcı içeriği yok. Sonuç büyük olasılıkla **4+**; hedef kitle 13+
olduğundan **Kids kategorisi seçilmez**.

**Reklam (Capabilities → Advertising): Evet.** Oyunda reklam var; Apple 1.0.0 (5)'i 24 Kasım 2026'da 2.3.6 (Accurate
Metadata) ile bunun "Hayır" olduğu için geri çevirdi. "Evet" yapınca sonuç yine 4+.

### Fiyat ve bulunabilirlik

Ücretsiz (1.1.0'dan beri uygulama içi satın almayla: aşağıda "Destekçi Paketi"); bütün ülkeler (ya da Kazı'daki gibi).

### İnceleme notu (App Review Information → Notes)

Kazı'nın ilk gönderiminde Apple 2.1 "Information Needed" demişti; not ve kısa bir ekran kaydıyla geçti. Olta için
şunu yapıştır (İngilizce; inceleyiciler İngilizce okur):

```
Olta: Secret of the Lake is a single-player, offline-friendly fishing game. There is no account, login or chat.

In-app purchase (new in 1.1.0): one optional non-consumable, the Supporter Pack (com.juiloot.olta.supporter). Where:
tap Nana, the shopkeeper at her stall next to the pier → Extras tab → last card "Supporter Pack" → a panel with the
contents, the price, BUY and RESTORE. The pack removes interstitial ads and unlocks cosmetics only: a captain's hat,
golden vest and golden rod (Wardrobe: tap your angler), a scarf for Tekir the cat and boat paint (switches in the
same panel) and a golden frame in photo mode. It gives no coins, no luck and no gameplay advantage; everything else
unlocks by playing. Rewarded ads stay optional, because their rewards are in-game coins and coins are never sold for
real money. RESTORE restores the pack on another device or after reinstalling.

How to play: tap the water in front of a fish shadow to cast, wait while the float bobs, tap STRIKE when it sinks,
then hold to reel (release when the line turns red). The first fish is scripted, so the reviewer can learn it in
under a minute. Settings (gear icon, top right) has a "How to play" guide.

App Tracking Transparency: the ATT prompt appears at the start of the game, before any
ad request. The Google Mobile Ads SDK is not started and no ad is requested before the player answers it. After a
fresh install (about 20 seconds):
1. "Choose your angler": tap Choose.
2. The intro story starts: tap Skip (top right), or let it play.
3. An "About ads" card appears right away: tap "Got it".
4. Google's message about tracking appears: tap "Continue".
5. The iOS App Tracking Transparency prompt appears (NSUserTrackingUsageDescription). Ads start only after it.
In the EEA a Google UMP consent form may be shown around step 4. The prompt is not shown again on later launches
(the system remembers the answer).

Ads: the game shows Google AdMob ads. Rewarded ads are always optional: "Watch an ad: double
it" after selling fish at Nana's shop, in the aquarium panel and after Dede's request is done, and "Watch an ad:
bring it back" when a rare fish escapes. A short interstitial ad may appear at most once every 8 minutes, never in
the first 20 minutes, only during a screen fade when the player travels with the map, goes to sell or leaves the shop
after a sale, or drinks tea; never for players who own the Supporter Pack. Ad content is
limited to PG. Privacy: Settings → Privacy (privacy policy, ad choices, licenses).

The game does not collect personal data itself; game progress and photos taken in photo mode stay on the device
(photos are visible in the Files app).

A screen recording from a physical iPhone (fresh install, tracking permission reset) showing these steps, the
ATT prompt and the flow after it is attached.
```

### Ekran kaydı

Apple 1.0.0 (4)'ü bu yüzden geri çevirdi (22 Kasım 2026, 2.1 Information Needed: iPad'de ATT penceresini
bulamadılar; fiziksel cihazda, temiz kurulumdan ekran kaydı istediler). Yapı 5'ten beri kart ve izin penceresi oyunun
başında (açılış filminden hemen sonra; Kazı 0.14.1 gibi). Kaydın başında izin sıfırlanmış olmalı:

- Oyunu telefondan **sil**, TestFlight'tan yeniden kur (temiz kurulum: oyun ATT'yi yeniden sorar).
- **Ayarlar → Gizlilik ve Güvenlik → İzleme → "Uygulamaların İzleme İsteğinde Bulunmasına İzin Ver"** açık olsun
  (kapalıysa pencere hiç çıkmaz).

iPhone'da **Denetim Merkezi → Ekran Kaydı** (yoksa Ayarlar → Denetim Merkezi'nden ekle), oyunu aç, 2–3 dakika:

1. Açılış: "Balıkçını seç", film (ATLA).
2. Hemen "Reklamlar hakkında" kartı → ANLADIM → Google'ın izleme açıklaması (Devam) → iOS'un izleme izni penceresi
   (izin ver ya da verme; ikisi de olur).
3. 3 balık tut (ilki senaryolu), Nine'de sat → **Reklam izle: 2 katı** → reklam (deneme reklamı ya da gerçek, dokunmadan) → para.
4. Ayarlar → GİZLİLİK → kart, Lisanslar.

Kaydı App Review Information'daki **Attachment** alanına yükle (ya da inceleyici isterse Resolution Center'dan gönder).

### Ekran görüntüleri

Hazır: [`ekran/`](ekran/). Görüntüleri bulut oturumunun `store` botu çekti: oyunun kendi ekranı ve arayüzü, üstüne yazı
eklenmedi. Her klasörde sekiz görüntü var, mağazaya numara sırasıyla yükle:

1. İskele: yayının iri gölgesi, Dede "Büyük gölge, büyük balık demek."
2. Yayınla çekişme: gerilim çubuğu.
3. Nilüferli koyda tutulan Destansı altın sazanın kartı.
4. Harita: altı bölge.
5. Fenerli gece: ateşböcekleri.
6. Gölün Bekçisi: sisli gece, sandalla X'te.
7. Akvaryum.
8. Nine'nin dükkânı.

| Klasör | Boyut (yatay) | Nereye |
|---|---|---|
| `ekran/tr/iphone/`, `ekran/en/iphone/` | 2868×1320 | App Store → iPhone 6,9 inç (Apple öteki iPhone boyutlarını bundan küçültür) |
| `ekran/tr/ipad/`, `ekran/en/ipad/` | 2752×2064 | App Store → iPad 13 inç. Oyun iPad'de de çalıştığı için bu set gerekli |
| `ekran/tr/play/`, `ekran/en/play/` | 1920×1080 | Google Play → Telefon. İstersen aynılarını 7 ve 10 inç tablete de yükle |

- `tr/` Türkçe görüntüler, `en/` İngilizce görüntüler.
  - App Store'da sağ üstteki dil menüsünden **English (U.S.)** seçince ona İngilizce seti yükle.
  - Play'de **Çevirileri yönet → English (United States)** altına İngilizce görüntüleri koy.
- iPhone setini Play'e yükleme. Play'de uzun kenar kısa kenarın en çok iki katı olabilir, 2868×1320 bunu aşıyor. Play'e
  `play/` setini yükle.
- Yeniden çekmek için: `CLAUDE.md` → `store` senaryosu.

## Destekçi Paketi (uygulama içi satın alma, 1.1.0)

Tek ürün: **Destekçi Paketi**, kimliği iki mağazada da `com.juiloot.olta.supporter` (`data/store.json`; kimlik bir kez
yayınlanınca değişmez). App Store'da **Tüketilemeyen (Non-Consumable)**, Google Play'de **tek seferlik ürün**. Türkiye'de
**99,99 TL**. Adlar ve açıklamalar: [`magaza-metinleri.md`](magaza-metinleri.md) → "Destekçi Paketi". Ürünün inceleme
görüntüsü: [`iap/`](iap/).

### Önce Ersin (sözleşme, banka, vergi)

Ücretli bir şey satmak için iki mağazada da sözleşme ve banka bilgisi şart; bunlar Ersin'in kendi kimliğiyle yapılır
(Mac'teki Claude doldurmaz, yalnızca sayfayı açar).

- **App Store Connect → İş (Business) → Anlaşmalar:** **Paid Apps** (Ücretli Uygulamalar) sözleşmesini kabul et; banka
  hesabı (IBAN, TL hesabı olabilir), vergi formu (Türkiye'de yaşayan birey için W-8BEN; sihirbaz sorar) ve iletişim
  bilgileri. Durum **Active** olana kadar ürün satışa çıkmaz (birkaç gün sürebilir).
- **App Store Small Business Program:** yıllık geliri 1 milyon doların altındaki geliştiricinin komisyonu %30 yerine
  %15. `developer.apple.com/app-store/small-business-program` → Enroll (bir kez).
- **Play Console → Ayarlar → Ödeme profili:** satıcı (merchant) hesabı ve banka bilgisi. Google'ın komisyonu ilk 1
  milyon dolarda zaten %15.
- **Türkiye'de vergi:** mağazalardan gelen para gelirdir. Uygulama geliştiricilere özel bir istisna var (Gelir Vergisi
  Kanunu 20/B: gelir özel bir banka hesabına gelir, banka stopaj keser); hangisinin uyduğunu bir muhasebeciye sor.
- Türkiye'deki satışların KDV'sini mağazalar keser ve öder; fiyat KDV dahil yazar.

### App Store Connect

1. **Uygulama → Özellikler (Features) → Uygulama İçi Satın Alma → +:** tür **Tüketilemeyen**, referans adı
   `Destekci Paketi`, ürün kimliği `com.juiloot.olta.supporter`.
2. **Fiyat:** temel ülke **Türkiye**, **99,99 TRY** (listede yoksa en yakını); öteki ülkeler Apple'ın dönüşümüyle.
   Bulunabilirlik: bütün ülkeler.
3. **Yerelleştirme:** Türkçe ve İngilizce (U.S.) görünen ad ve açıklama (`magaza-metinleri.md`).
4. **İnceleme bilgisi:** ekran görüntüsü `iap/destekci_paneli_en.jpg` (2868×1320; 1.2.0'dan beri Buz Gölü karosuyla),
   not (1.2.0): "Nana's shop → Extras tab → last card → Supporter Pack panel (BUY, RESTORE). Removes interstitial ads,
   unlocks cosmetics and Ice Lake, a second frozen lake fished through holes in the ice (Map → ICE LAKE; opens at
   rank 5, about 30–60 minutes of play). Gives no coins and no luck; rewarded ads stay optional." (1.1.0'ın notu:
   "… Removes interstitial ads, unlocks cosmetics only.")
5. **Aile Paylaşımı:** kapalı bırak; Ersin isterse açar (açılınca ailedeki herkes paketi ücretsiz kullanır; bir kez
   açılan Aile Paylaşımı geri kapatılamaz).
6. İlk ürün uygulamanın yeni sürümüyle birlikte incelenir: **1.1.0 sürüm sayfası → Uygulama İçi Satın Almalar ve
   Abonelikler** bölümünde ürünü seç, sonra sürümü gönder.
7. **App Privacy:** tabloya bir satır ekle: **Satın almalar → Satın alma geçmişi**: kimliğe bağlı **Hayır**, izleme
   **Hayır**, amaç **Uygulama İşlevselliği**. Oyun satın alma bilgisini kendisi hiçbir yere göndermez (sunucusu yok);
   Apple'ın kuralı mağazanın kendi işlediğini sayıp saymamakta net değil, beyan etmek güvenli taraf.
8. **Yaş derecelendirmesi** değişmez ("Uygulama İçi Satın Alma Sunar" etiketini App Store kendisi koyar).
9. Satın almayı **TestFlight**'ta dene: TestFlight'taki satın almalar ücretsizdir (Apple'ın deneme ortamı, sandbox).

### Google Play Console

1. Play, satın alma ürününü ancak faturalandırma iznini (`com.android.vending.BILLING`) taşıyan bir paket yüklendikten
   sonra açar: önce **AAB 8**'i dahili teste yükle (`tools/check_aab.py` izni denetler).
2. **Para kazanma → Ürünler → Tek seferlik ürünler (Uygulama içi ürünler) → Ürün oluştur:** kimlik
   `com.juiloot.olta.supporter`, ad ve açıklama (`magaza-metinleri.md`), varsayılan fiyat **99,99 TRY**, öteki ülkeler
   "Fiyatları dönüştür" ile. Durum **Etkin**.
3. **Ayarlar → Lisans testi:** `ersincodes@gmail.com`'u (ve denemek isteyenleri) ekle: onların satın almaları ücretsiz
   deneme satın alması olur.
4. **Uygulama içeriği → İçerik derecelendirmesi:** anketi yeniden aç, "dijital ürün satın alma" sorusuna **Evet**
   (rastgele ürün yok, şans yok); sonuç büyük olasılıkla değişmez.
5. **Veri güvenliği:** tabloya **Finansal bilgiler → Satın alma geçmişi**: toplanıyor **Evet**, paylaşılıyor **Hayır**,
   amaç **Uygulama işlevselliği**, isteğe bağlı değil. Google'ın rehberi "Google Play'in Faturalandırma Kitaplığı'nı
   kullanmak"ı bu türe örnek veriyor; oyun bilgiyi kendisi göndermese de beyan etmek güvenli taraf.
6. Mağaza girişindeki "Uygulama içi satın alma içerir" etiketini Play kendisi koyar.

## AdMob'u mağazaya bağla (yayından sonra)

Uygulama mağazada herkese açık olunca (Play'de üretim sürümü, App Store'da onaylı sürüm) AdMob → Uygulamalar → Olta →
Uygulama ayarları → **Uygulama mağazası ekle**. AdMob uygulamayı inceler; inceleme bitene kadar "Sınırlı reklam sunumu":
gerçek reklam az gelir.
