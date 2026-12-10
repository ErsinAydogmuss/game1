# iPhone'da çalıştırma: Mac'teki Claude Code için görev

> **Ersin için:** iPhone'u Mac'e kabloyla bağla. Mac'te Terminal'i aç, `claude` yaz, sonra şu üç yoldan birini seç:
>
> 1. **En kolayı, indirmeden.** Şunu söyle: "github.com/ErsinAydogmuss/game1 reposunun `claude/festive-shannon-yycmwu` dalındaki `docs/iphone-kurulum.md` dosyasını oku ve uygula. iPhone'um kabloyla bağlı."
> 2. **Dosyayı Mac'e indirdiysen.** Şunu söyle: "İndirilenler klasöründeki `iphone-kurulum.md` dosyasını oku ve uygula. iPhone'um kabloyla bağlı." Dosyayı Terminal penceresine sürüklersen yolu kendiliğinden yazılır. Telefona indirdiysen 1. yol daha kolay.
> 3. **Ya da** bu dosyanın tamamını kopyalayıp Claude'a yapıştır.
>
> Claude gerisini kendisi yapar. Senden yalnızca telefonda dokunmaları, gerekirse Xcode'da Apple ID girişini ve Mac şifresini ister. Kazı bu Mac'e kurulduysa adımların çoğu hızlı geçer.

---

## Bağlam

- **Proje:** Olta: Gölün Sırrı, Godot 4.7.2 ile yapılan 3D, yatay ekranlı, rahat bir mobil balıkçılık oyunu.
  Repo: `https://github.com/ErsinAydogmuss/game1`, dal: `claude/festive-shannon-yycmwu`.
- **Kullanıcı:** Ersin. Kazı'dan sonraki oyununu yapıyor ve kodu Claude'a yazdırıyor. Türkçe ve sade konuş; teknik terimleri ilk geçtiğinde kısaca açıkla.
- **Cihaz:** iPhone 14, Mac'e kabloyla bağlı. Ersin'in ücretli Apple Developer hesabı (Kazı'yı App Store'a gönderdiği
  hesap, Team ID `3D9ZPVPY5L`): telefona kurulan sürüm bir yıl açılır (ücretsiz hesaptaki 7 gün sınırı yok).
- **Hazır olanlar:** Repoda `iPhone` adlı bir dışa aktarma ayarı var (`export_presets.cfg`):
  - Paket kimliği (bundle id) `com.juiloot.olta` (mağazadaki kimlik; reklamlarla geldi). Eskisi
    `com.ersinaydogmuss.olta` idi: telefondaki eski Olta ayrı bir uygulama olarak kalır, kaydı yenisine taşınmaz.
    Kullanıcıya söyle; isterse eskisini silsin.
  - Godot yalnızca Xcode projesi üretir: `export/olta.xcodeproj`.
  - `export/` klasörü git dışında ve `.gdignore`'lu, yani Godot onu taramaz.
  - Team ID ayarda yazılı (`3D9ZPVPY5L`, Kazı'nınkiyle aynı takım).
  - Reklamlar (AdMob eklentisi, `addons/admob/`): debug derleme Google'ın **deneme reklamlarını** gösterir. Xcode,
    eklentinin eklediği Swift paketlerini (GoogleMobileAds, GoogleUserMessagingPlatform) ilk derlemede kendisi
    indirir (internet gerekir).
- Repodaki `CLAUDE.md` proje kurallarını anlatır; repo klasörüne geçince oku. Bu görevde kod yazmıyorsun: kodu bulut oturumundaki Claude yazıyor. Senin işin kurulum ve oyunu telefona yüklemek.

## Görev

Oyunu kullanıcının iPhone'unda aç. Yapabildiğin her şeyi komut satırından yap. Kullanıcıdan yalnızca senin yapamayacağın şeyleri iste: Xcode'da Apple ID ile giriş, telefonda dokunmalar, `sudo` şifresi. Bir adım başarısız olursa hatayı oku, sondaki **Sorun giderme** tablosuna bak, düzelt ve devam et.

## Kurallar

- Oyun kodunu değiştirme.
- `git commit` ve `git push` yapma. Repodaki dosyaları değiştirme.
- `sudo` gereken komutları kullanıcıya **ayrı bir Terminal penceresinde** çalıştırt; şifreyi sen giremezsin.
- Büyük indirmelerden önce kullanıcıya haber ver: Xcode birkaç GB, Godot şablonları 1,3 GB.
- Her adımdan sonra kullanıcıya bir iki cümleyle ne olduğunu söyle.

## Kazı bu Mac'e kurulduysa (kısa yol)

Kullanıcı ilk oyunu Kazı'yı (`ErsinAydogmuss/game`) büyük olasılıkla bu Mac'ten telefonuna yükledi. O zaman o sırada kurulanlar duruyordur:

- **1, 3, 4 ve 7. adımlar:** yalnızca baştaki denetim komutlarını çalıştır. Hazır çıkarsa adımı atla.
- **Team ID:** Olta'nın ayarında yazılı ve Kazı'nınkiyle aynı (`3D9ZPVPY5L`). Kazı bu Mac'ten imzalandıysa Xcode'daki
  hesap ve sertifika hazırdır: 6. adımdaki denetim yeter.
- **Betik:** `~/kazi-iphone.sh` varsa Olta için `~/olta-iphone.sh`'ı ona bakarak yaz (bkz. "Sonraki güncellemeler"). Repo yolu ve paket kimliği farklı.
- **Kazı telefonda kalabilir:** ücretli hesapta uygulama sınırı yok.

## Adımlar

### 1. Ön koşullar

```bash
sw_vers                  # macOS sürümü
xcodebuild -version      # Xcode kurulu mu?
xcode-select -p          # /Applications/Xcode.app/Contents/Developer olmalı
xcodebuild -license check
```

- **Xcode yoksa** kullanıcı App Store'dan kursun. "Bu Mac'te kurulamaz" derse önce macOS güncellemesi gerekir; kullanıcıya söyle.
- **`xcode-select -p` CommandLineTools gösteriyorsa** kullanıcı şunu çalıştırsın:
  `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
- **Lisans onaylı değilse** kullanıcı şunları çalıştırsın:
  `sudo xcodebuild -license accept` ve `sudo xcodebuild -runFirstLaunch`
- Kullanıcı Xcode'u bir kez açsın. Ek bileşen kurmayı önerirse kursun.

### 2. Repo

Repo Mac'te var mı bak (`mdfind -name project.godot`) ya da kullanıcıya sor. Klonlarken GitHub girişi istenirse kullanıcı GitHub Desktop'tan ya da `gh auth login` ile giriş yapsın.

```bash
# Yoksa:
git clone https://github.com/ErsinAydogmuss/game1.git ~/game1 && cd ~/game1
# Varsa repo klasöründe:
git status               # yerel değişiklik varsa üzerine yazma, kullanıcıya sor
git fetch origin
git checkout claude/festive-shannon-yycmwu
git pull
```

### 3. Godot 4.7.2

```bash
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
"$GODOT" --version       # 4.7.2.stable... olmalı
```

Godot yoksa ya da sürümü farklıysa indir ve doğrula. Başka sürüm kuruluysa üzerine yazma: yeni `Godot.app`'i başka bir yere koy ve `GODOT` değişkenini ona göre ayarla.

```bash
mkdir -p ~/Downloads/godot-4.7.2 && cd ~/Downloads/godot-4.7.2
curl -sSLO https://github.com/godotengine/godot/releases/download/4.7.2-stable/SHA512-SUMS.txt
curl -SLO https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_macos.universal.zip
grep ' Godot_v4.7.2-stable_macos.universal.zip$' SHA512-SUMS.txt | shasum -a 512 -c -
unzip -q Godot_v4.7.2-stable_macos.universal.zip      # Godot.app çıkar
```

### 4. iOS dışa aktarma şablonu

```bash
TPL="$HOME/Library/Application Support/Godot/export_templates/4.7.2.stable"
ls "$TPL/ios.zip" && echo "şablon hazır, bu adımı atla"
```

Şablon yoksa indir (1,3 GB). Pakette yalnızca `ios.zip` (200 MB) ve `version.txt` gerekli; diğerlerini çıkarma.

```bash
cd ~/Downloads/godot-4.7.2      # SHA512-SUMS.txt yoksa 3. adımdaki ilk curl satırıyla indir
curl -SLO -C - https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz
grep ' Godot_v4.7.2-stable_export_templates.tpz$' SHA512-SUMS.txt | shasum -a 512 -c -
mkdir -p "$TPL"
unzip -j -o Godot_v4.7.2-stable_export_templates.tpz templates/ios.zip templates/version.txt -d "$TPL"
```

İş bitince `.tpz` dosyası silinebilir (kullanıcıya sor).

### 5. İçe aktar ve test et

Bunları repo klasöründe çalıştır:

```bash
"$GODOT" --headless --path . --import      # ilk seferde strings.*.translation hataları normal
"$GODOT" --headless --path . --import      # ikincisi hatasız olmalı
"$GODOT" --headless --path . -s res://tests/run_tests.gd   # çıkış kodu 0: tüm testler geçti
```

İstersen oyunu önce Mac'te aç; kullanıcı da görsün: `"$GODOT" --path .`. Bu bir pencere açar ve kapanana kadar bekler, o yüzden arka planda çalıştır.

### 6. Team ID ve sertifika

Team ID ayarda yazılı (`application/app_store_team_id="3D9ZPVPY5L"`). Bu Mac'te o takımın sertifikası var mı:

```bash
grep app_store_team_id export_presets.cfg
security find-certificate -a -c "Apple Development" -p | openssl x509 -noout -subject
```

- Çıktıda `OU=3D9ZPVPY5L` görünmeli (sertifika adındaki parantez içindeki kod Team ID **değildir**).
- Görünmüyorsa ya da "could not be found" derse kullanıcı şunları yapsın:
  1. Xcode → **Settings → Accounts → +** ile Kazı'yı gönderdiği Apple ID'siyle giriş yapsın (takım: `3D9ZPVPY5L`).
  2. Hesabı seçip **Manage Certificates… → + → Apple Development**'a tıklasın.
  Sonra komutu tekrar çalıştır. `export_presets.cfg`'ye dokunma.

### 7. Telefonu hazırla (kullanıcı yapar)

1. Telefon kabloyla bağlı ve kilidi açık olsun. **"Bu Bilgisayara Güvenilsin mi?"** sorusunda **Güven**'e dokunup telefon şifresini girsin.
2. **Ayarlar → Gizlilik ve Güvenlik → Geliştirici Modu** → aç. Telefon yeniden başlar; açılınca **Aç** onayını versin.
   Seçenek görünmüyorsa telefon Xcode açıkken bağlansın. Xcode'da **Window → Devices and Simulators** ekranını açmak da işe yarar.

Denetle. Beklenen satır şöyle olmalı: `<telefon adı> paired enabled wired`.

```bash
xcrun devicectl list devices -j - -q | python3 -c 'import json,sys
for d in json.load(sys.stdin)["result"]["devices"]:
    c, p = d["connectionProperties"], d["deviceProperties"]
    print(p["name"], c.get("pairingState"), p.get("developerModeStatus"), c.get("transportType"))'
```

İlk bağlantıda Xcode telefonu geliştirmeye hazırlar ("Preparing…"). Bu birkaç dakika sürebilir, bekle.

### 8. Xcode projesini üret

```bash
"$GODOT" --headless --path . --export-debug "iPhone" "$PWD/export/olta.ipa"
ls export/olta.xcodeproj
```

Performans ölçmek için `--export-release` kullan: debug butonları görünmez, oyun daha hızlı çalışır. 9. adımdaki derleme yine `Debug` kalır.

### 9. Derle

```bash
xcodebuild -project export/olta.xcodeproj -scheme olta -showdestinations
```

iPhone'un satırındaki `id:` değeri cihazın UDID'sidir. Telefon "Ineligible destinations" altında görünüyorsa yanındaki hatayı oku ve 7. adıma dön.

```bash
UDID="BURAYA_IPHONE_ID"   # -showdestinations çıktısındaki iPhone satırının id: değeri
xcodebuild -project export/olta.xcodeproj -scheme olta -configuration Debug \
  -destination "platform=iOS,id=$UDID" -derivedDataPath export/DerivedData \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration build
```

- Sonunda `** BUILD SUCCEEDED **` görünmeli.
- **Telefona kabloyla kurarken `-configuration Debug` kullan.** Godot, Release yapılandırmasına "Apple Distribution"
  imzası yazar (App Store'a gönderim içindir: Archive, `docs/reklam-mac.md`). Debug yapılandırması "Apple Development"
  kullanır.

### 10. Telefona yükle ve aç

```bash
APP=export/DerivedData/Build/Products/Debug-iphoneos/olta.app   # yoksa: find export/DerivedData -name '*.app' -path '*iphoneos*'
xcrun devicectl device install app -d "$UDID" "$APP"
xcrun devicectl device process launch --terminate-existing -d "$UDID" com.juiloot.olta
```

İlk açılışta "güvenilmeyen geliştirici" ya da "not been explicitly trusted" hatası çıkabilir. Kullanıcı iPhone'da **Ayarlar → Genel → VPN ve Aygıt Yönetimi** → Apple ID'si → **Güven**'e dokunsun, sonra açma komutunu tekrar çalıştır.

### 11. Geri bildirim

Oyun açılınca kullanıcıdan şunlara bakmasını iste (v0.3: büyük göl; v0.3.1: berrak görüntü ve iri balık; v0.4: teknikler, 13–19; v0.4.1: Ersin'in telefon geri bildirimi, 20–26; v0.5: canlı dünya ve Gölün Sırrı, 27–36; v0.6: yuva ve kişilik, 37–44). Eski kayıt kendiliğinden yeni biçime geçer: v2'den v3'e rütbe ve rütbe çubuğundaki ilerleme aynı kalır, yalnızca rütbe puanının sayısı yeni (daha uzun) rütbe eğrisine taşınır; v3'ten v4'e şamandıra takımı aynen kalır, makara ve misina bütün tekniklerde ortak olur; v4'ten v5'e oyun saati sabahtan başlar, Dede'nin istekleri hemen gelir (rütbe 2'den sonra), ilk şişe 15 balık sonra suya düşer (rütbe 3'ten sonra); v5'ten v6'ya balıkçı kız kalır (seçim ekranı çıkmaz, dolaptan değişir), akvaryumun bağış kutusu ilk açılışta saymaya başlar, Tekir 8 balık sonra acıkır, açılmış kıyafetler bir kez duyurulur. Para, kova, takım ve defter aynen kalır.

1. Önce iPhone'un sessiz anahtarını kapat (yoksa oyunun hiç sesi çıkmaz).
2. Rütben güncellemeden önceki gibi mi? (Sayı değişebilir; rütbe ve çubuk aynı kalmalı.)
3. **Göl büyüdü** (eskisinin ~3,7 katı). İskeleden karaya in, kıyı boyunca bir yere dokun: balıkçı sudan geçmeden kıyı yolundan dolaşıyor mu? Kilitli bir bölgenin çitine gelince duruyor ve Dede ne zaman geçileceğini söylüyor mu?
4. **Harita:** ilk balıktan sonra sağ üstte harita düğmesi çıkar. Haritada bölge rozetleri, kilitler, "Yeni!" ve "Buradasın" iğnesi var mı? Açık bir bölgeye dokun: ekran kararıp oraya geçiyor mu? Harita çentiğe takılmadan ekrana sığıyor mu?
5. **Yeni bölge:** rütbe 3'te nilüferli koy açılır (5'te kayalık burun, 7'de dere ağzı). Bildirim çıkıyor, Dede söylüyor, harita düğmesi atıyor mu?
6. **Bölgelerin görünüşü:** sazlıkta sık kamış, nilüferli koyda nilüfer tarlası, kayalık burunda iri kayalar ve yosunlu taş, dere ağzında akan su, derin ortada şamandıralar. Kıyıya gelen dalga çizgileri, toprak yol ve ıslak kum güzel mi?
7. **Yeni türler** (7 tür, toplam 12): gümüş balığı iskele koyunda ve sazlıkta, çapak iskele koyunda ve derin ortada, kadife sazlıkta, altın sazan nilüferli koyda, tatlısu kefali kayalık burunda ve dere ağzında, sudak kayalık burunda ve derin ortada, mersin derin ortada. Defter bulunduğun bölgenin oranlarını gösteriyor mu?
8. **Sandal:** rütbe 9'da Nine'nin Ekstra sekmesinde (3.500 para). İskeledeki sandala dokun: derin ortada sandaldasın; sol alttaki "Kıyıya dön" iskeleye getirir. Mersin tutulunca kartında "Göle bırak" çıkıyor mu? "Kıyıya dön" düğmesi çentiğe takılmadan tam görünüyor mu?
9. **Hepsini hızlıca görmek için** aşağıdaki "12. Telefonda hız ölçümü" bölümündeki **HEPSİNİ AÇ**'ı kullan (kaydı değiştirir; istersen sonra **Kaydı sıfırla**). Normal oyunda nilüferli koy ≈ 10. dakikada açılır; derin ortaya (rütbe 9 ve sandal) ≈ 2 saatte varılır.
10. Takılma, ısınma ya da pil çabuk bitmesi var mı? Sonra "12. Telefonda hız ölçümü" bölümündeki ölçümü yap.
11. **v0.3.1: renkler berrak mı?** Eskiden görüntü sisli gibiydi; şimdi su daha koyu mavi, çimen ve iskele daha canlı olmalı. Olta sudayken de puslu görünmemeli.
12. **v0.3.1: iri balık takım ister.**
    - İskele koyunda bambu oltayla 4–5 yıldızlı iri sazan, turna ya da yayın takılınca "Çok iri!" çıkıyor mu?
    - O balıkta gerilim sakinken bile kırmızıya çıkıp misina kopuyor mu? Ardından Dede neyi alman gerektiğini söylüyor mu?
    - Nine'nin kamış ve misina kartlarında "İri balık" yıldızları var mı? Cam elyafı kamış ve naylon misinayı alınca 4 yıldızlılar tutuluyor mu?
13. **v0.4: Takım Çantası.** Rütbe 2'de sol altta teknik düğmesi çıkar ("Yeni teknik: Spin!", Dede, düğme nabız gibi atar). Dokun: şamandıra, spin, dip, sinek karoları ve altta kerevit tuzağı. Kilitli teknikte rütbesi, kamışı yoksa NİNE'DE (dükkân o tekniğin kamışlarında açılır). Panel ve düğmeler çentiğe takılmadan sığıyor mu? Hızlı denemek için "12. Telefonda hız ölçümü"ndeki **HEPSİNİ AÇ** her tekniğin ilk kamışını ve bir tuzak verir.
14. **v0.4: Spin.** Bir gölgenin ötesine at, **basılı tut:** yem gelir; **bırak:** durur ve batar. Yırtıcı peşine düşünce (halka, "Peşinde biri var!") dur-kalk yap: o an basılıysan balık kendiliğinden takılır, bırakmışsan "VUR!" çıkar. Dur-kalk ritmi parmakta rahat mı? Sazlıkta yemi bekletince takılıyor mu (geri sarma)?
15. **v0.4: Dip** (rütbe 4). Suya dokun: kurşun uzağa uçar, olta yanındaki sehpaya konur. Zil tek tük çalarken dokunma (balık kokluyor); durmadan çalınca ve misina akınca ekranın her yerine dokun. Kamera kurşunu da gösteriyor mu, balıkçı ipucu çubuğunun arkasında kalıyor mu? Sazlıkta aynalı sazan geliyor mu?
16. **v0.4: Sinek** (rütbe 7, yalnızca dere ağzında). Akıntıya at: sinek süzülür, alabalık altına gelir; **halka çıkınca hemen dokun.** Halkadan önce dokunursan balık kaçar. Alabalık çekişirken sudan sıçrıyor mu? Dere ağzından çıkınca şamandıraya dönüp geri gelince sinek yine elinde mi? Dere ağzı dışındayken uygulamayı kapatıp açınca da?
17. **v0.4: Kerevit tuzağı** (rütbe 3). Nine'den tuzak al (Ekstra), sazlıkta ya da kayalık burunda Takım Çantası'ndan **Tuzak bırak**. Turuncu şamandıra ve "0/4" rozeti çıkıyor mu? Oyunu kapat, 20–40 dakika sonra aç: rozet 1/4 ya da 2/4 mü? Şamandıraya dokun: kerevitler kovaya, elde kerevit. Boş tuzağa dokununca bekle ya da kaldır paneli. Dipte olta sudayken ekranın her yeri eylemdir: yakındaki tuzağa dokunmak tuzağı değil oltayı sarar. Bu kafa karıştırıyor mu?
18. **v0.4: Defter ve Dede.** Defter iki sayfa (16 tür). Tutulmamış kerevitte "Tuzağa girer: Sazlık, Kayalık Burun", alabalıkta "Sevdiği sinek" yazıyor mu? Oranların başlığında elindeki teknik yazıyor mu? Rütbe 4'ten sonra sazlıkta şamandırayla bir balık tutunca Dede bir kez "Dip dene!" diyor mu? Dede'ye dokununca açtığın tekniklerin öğütleri de geliyor mu?
19. **v0.4: Denge.** Spinle iskelede ve nilüferli koyda, dipte derin ortada, sinekle dere ağzında para şamandıradan çabuk geliyor mu? Bir tekniğin sıkıcı ya da çok zor geldiği yer var mı?
20. **v0.4.1: Hikâye.** Kayıtta balık olduğu için film kendiliğinden açılmaz: Ayarlar'ın başlığındaki **HİKÂYE**'ye dokun. Ekran kararır, iskelede ~50 sn'lik film oynar (Nine, Dede, sazlık, derin orta, Gölün Bekçisi'nin dev gölgesi, Dede'nin ilk oltası). Dokununca sonraki söz geliyor mu, sağ üstteki ATLA hemen bitiriyor mu? Yazılar okunacak kadar ekranda kalıyor mu? Yeni oyunda (**Kaydı sıfırla**) film kendiliğinden açılır, bitince "Gölgeyi gördün mü?" ipucu çıkar; uygulamayı kapatıp açınca film yeniden oynamaz.
21. **v0.4.1: Hikâyenin devamı.** **RÜTBE +1** ile 3, 6, 10, 15 ve 20'ye çık: sonraki balıkta ya da Dede'ye dokununca Dede hikâyeyi bir adım sürdürüyor mu (her biri bir kez)?
22. **v0.4.1: Yürüme halkası** (sol altta). Halkaya basıp sürükle: o yöne yürür; az itersen yavaş; bırakınca durur. Halkanın dışına dokunmak eskisi gibi çalışıyor mu (yürü, at, Nine, Dede, sandal)? Olta sudayken ve sandalda halka yok. Bir parmak halkadayken öbürüyle suya dokununca atıyor mu?
23. **v0.4.1: Kova dolunca SAT.** Kova dolunca eylem düğmesi yeşil SAT olur, Dede söyler. Suya dokun: atılmamalı. SAT'a bas: ekran kararır, tezgâhtasın, dükkân Kova sekmesinde. Sandaldayken SAT: önce kıyı, sonra tezgâh.
24. **v0.4.1: Kumdaki gölge.** Sazlıkta kıyıdan iri bir balık çek: son metrelerde balık, gölgesi, şamandıra ve halkalar suyun kenarında kalıyor mu, kuma taşmıyor mu?
25. **v0.4.1: Kamışlar.** Dükkândan farklı kamışlar al ve tak: her kamış dükkân resmindeki gibi mi (bambu boğumlu, karbon siyah ve altın, sinekte uzun mantar sap)? Makara rengi taktığın makaradan mı? Dipte sehpadaki kamış senin dip kamışın mı?
26. **v0.4.1: Deneme düğmeleri** (12. adımdaki ölçüm açıkken): **+1.000** ve **+10.000** para sol üstte görünüyor mu? **RÜTBE +1**'den sonra ayarları kapatınca rütbe bildirimi, açılan yer ya da teknik ve Dede'nin sözü geliyor mu?
27. **v0.5: Saat ve hava.** Üst ortada saat çipi var: vaktin ikonu ve saat ("06:24"), hava açık değilse havanın ikonu. Saat yalnızca oynarken akar; 6 dakikada bir vakit değişir (sabah, öğle, akşam, gece) ve bildirim çıkar.
    - Ayarlar açıkken saat duruyor mu? Uygulamayı kapatıp açınca kaldığı yerden devam ediyor mu?
    - Akşam turuncu, gece ay ışığı: gölgeler gece de okunuyor mu?
    - Yağmurda damlalar ve su halkaları; yağmurlu gecede yumuşak şimşek ve gök gürültüsü. Sisli havada uzak kıyı puslu, balıkçının önü açık mı?
    - Her vaktin kendi müziği, dükkânda vals, gece cırcır böcekleri var mı?
28. **v0.5: "Bugün" paneli ve çay.** Çipe dokun: vakit, bugünün ve yarının havası, Dede'yle çay, göl sevgisi, Dede'nin istekleri. Panel çentiğe takılmadan, küçülmeden sığıyor mu? **ÇAY İÇ:** ekran kararır, sonraki vakit gelir; Dede yakındaysa kamera ona yaklaşır. Balık tutmadan ikinci çay içilmiyor mu ("Önce bir balık tut")?
29. **v0.5: Gece ve fener.** İlk gece Nine fener hediye eder (bildirim, Dede): balıkçının çevresi aydınlık mı? Kamp ateşi, fener direği ve dükkân yanıyor, ateşböcekleri uçuyor mu? Gece nilüferli koyda defterde Ay Turnası çıkıyor mu? Yağmurlu gecede derin ortada dipte Kocabaş gelebiliyor mu?
30. **v0.5: Tut-bırak ve göl sevgisi.** Sol üstteki kovaya dokun: Kova paneli (tür başına BIRAK, HEPSİNİ BIRAK iki dokunuşla, SAT). Yeni tür kartında da "Göle bırak" var.
    - Bırakınca para gelmez, göl sevgisi artar. Seviye atlayınca kalpli bildirim çıkıyor, Dede konuşuyor mu?
    - Sevgi arttıkça çiçekler ve çiçekli nilüferler çoğalıyor, su berraklaşıyor mu? 3. seviyeden sonra gündüz kelebekler var mı?
    - Defterin başlığında sevginin Nadir+ payı yazıyor mu?
31. **v0.5: Çöp.** Dipte arada balığın yanında çizme, teneke, plastik şişe ya da paslı anahtar çıkar; tuzaktan da. Resmiyle bildirim, sevgi ve Dede'nin ilk sözü geliyor mu? Çöp kovaya girmemeli.
32. **v0.5: Dede'nin istekleri** (rütbe 2'den sonra). Çipin köşesinde kırmızı rozet çıkar, Dede "saate dokun" der.
    - "Bugün" panelinde 3 istek var mı, yazıları anlaşılır mı?
    - Bir isteği bitir: "İstek tamam!", para, rütbe puanı ve sevgi geliyor, Dede "aferin" diyor mu?
    - Değiştir düğmesi günde bir kez çalışıyor mu?
    - Yeni günde (VAKİT + ile geceden sabaha) boş yuvalar doluyor mu?
33. **v0.5: Şişeler ve mektuplar** (rütbe 3'ten sonra). Sazlıkta suda parlayan bir şişe belirir (bildirim, haritada işaret, Dede). Dokun: balıkçı gidip alır, genç Nine'nin mektubu açılır.
    - Mektup kaydırmadan okunuyor mu?
    - Defterin altında "Gölün Sırrı" düğmesi var mı, mektuplar yeniden okunuyor mu?
    - Altı mektup var, her bölgeden bir; sonuncusu sandalla derin ortada. Hikâye hoşuna gitti mi?
34. **v0.5: Altın istekler ve harita.** 3. mektuptan sonra Dede'nin altın isteği gelir ("Bugün" panelinde altın şerit); bitince haritanın bir parçası.
    - Defterde 2×2 yapboz doluyor mu?
    - Dört parça tamamsa haritada X çıkıyor mu?
    - Göl sevgisi 6'da Nine'ye uğra: altın hamuru veriyor mu? Takım Çantası'nın dip karosunda rozeti var mı?
35. **v0.5: Final: Gölün Bekçisi.** Hepsi tamam olunca Dede "Bu gece sis basacak" der; Bekçi bırakılana kadar her gece sisli.
    - Gece haritada Derin Orta'ya dokun: sandal X'e gider. Dip kamışıyla at.
    - Bekçi belirince zil çalınca VUR. "BIRAK! Bekçi dalıyor!" çıkınca parmağını kaldır: iki dalış var. Kaçarsa 25 sn sonra geri geliyor mu?
    - Tutunca kart ve "Göle bırak": bitiş filmi (şafak, göl çiçek açar, Dede ve Nine sevinir) ve jenerik.
    - Çekişme zor mu, uzun mu? Film ve jenerik hoş mu? Sonra Ayarlar'daki **BİTİŞ** filmi yeniden oynatıyor mu?
36. **v0.5: Hızlı deneme yolu.** Normal oyunda final ≈ 2,5–3,5 saatte gelir. Hızlı görmek için 12. adımdaki ölçümü aç ve ikinci satırdaki düğmeleri kullan:
    - **HEPSİNİ AÇ** (sandal ve dip kamışı için);
    - **SIR +:** sıradaki şişe hemen suya düşer (rütbesi yoksa verilir), dokunup al. Altın istek varken SIR + onu bitirir ve parçayı verir;
    - **SEVGİ +50** dört kez (seviye 6), sonra Nine;
    - **VAKİT +** ile gece.

    Deneme düğmeleri kaydı değiştirir; bitince istersen **Kaydı sıfırla**.
37. **v0.6: Karakter seçimi.** Yeni oyunda (**Kaydı sıfırla**) filmden önce "Balıkçını seç" ekranı çıkar: kız ya da oğlan balıkçı. Kartlar ve düğmeler çentiğe takılmadan sığıyor mu? Oğlanı seç: film onunla oynuyor, hediyede oltayı o alıyor mu? Uygulamayı kapatıp açınca seçim kalıyor mu? Eski kayıtla açınca bu ekran çıkmamalı (balıkçı kız kalır).
38. **v0.6: Dolap.** Balıkçına dokun (olta boşken): dolap açılır.
    - **Balıkçı** sekmesinde öbür balıkçıyı seç: gövde hemen değişiyor, panel açık kalıyor mu?
    - **Şapka**, **Yelek**, **Olta** sekmeleri: kilitli karoya dokununca altta şartı ve ilerlemesi yazıyor mu ("Rütbe 7 (3/7)")? Açık karoya dokununca hemen giyiliyor mu?
    - Oğlanda şapkanın altından saç taşıyor mu? Yeleğin rengi gövdede doğru yerde mi (kızda tunik, oğlanda yağmurluk)?
39. **v0.6: Yeni kıyafetler.** Rütbe 2'de kırmızı yelek, 3'te kırmızı şapka, 4'te kırmızı kamış kaplaması; defterdeki tür sayısı, Dede'nin istekleri, göl sevgisi ve Gölün Bekçisi de kıyafet açar. Açılınca bildirim ("Yeni kıyafet"), ilk seferde Dede dolabı söyler; dolapta "Yeni!" ve sekmede kırmızı sayı. Hızlı denemek için **RÜTBE +1**.
40. **v0.6: Tekir.** İskele koyunda balıkçının yanında yürüyen tekir kedi. Dokun: mırlar (kalp).
    - 8 balıkta bir acıkır (balıklı balon, Dede). Dokununca kovadaki en ucuz balığı yer (bildirim); kova boşsa bekler.
    - Her 5 beslemede bir kıyafet getirir: beş hediye, ilki hasır şapka.
    - Başka bölgede ya da sandaldayken iskelenin yanındaki evine gidip oturuyor mu? Dönünce yine peşinden geliyor mu?
    - Kedi balıkçının önüne geçip onu örtüyor mu, takılıyor mu?
41. **v0.6: Akvaryum.** Nine'nin tezgâhında küçük bir cam tank: tuttuğun türlerin en değerli beşi içinde. Tanka dokun: Akvaryum paneli (her türün en irisi yüzer, "10/15 tür", saatlik bağış, kutu, TOPLA).
    - Oyunu kapat, 1–2 saat sonra aç: kutuda para birikmiş mi? En çok 2 saatlik birikir.
    - Nine'ye dokununca dükkân açılır ve kutu kendiliğinden toplanır. Tanka hiç dokunmadıysan Nine bir kez tanka dokunmayı söylüyor mu? Sonra ziyaretçilerin bıraktığı parayı mı söylüyor?
    - Panel açıkken balıklar akıcı yüzüyor mu?
42. **v0.6: Fotoğraf modu.** Ayarlar'ın başlığındaki kamera düğmesi (olta boşken):
    - Arayüz gizlenir. Sürükleyince kamera dönüyor ve eğiliyor mu? **+** ve **-** ile yakınlaşıp uzaklaşıyor mu?
    - Çerçeveyi seç (yok, ahşap, polaroid, çiçekli, eski kâğıt), deklanşöre bas: flaş, ses, "Fotoğraf kaydedildi!".
    - Fotoğraf Dosyalar uygulamasında mı (13. bölüm)? Düğmeler fotoğrafa girmemiş mi? Çıkınca kamera yerine oturuyor mu?
    - Balık kartındaki kamera düğmesi: balıkçı kameraya dönüp balığı gösteriyor, kamera yakın; çıkınca kart geri geliyor mu?
43. **v0.6: Rehber.** Ayarlar → **Nasıl oynanır?**: 11. sayfa "Yuva" (akvaryum, Tekir, dolap, fotoğraf). Sığıyor mu, anlaşılır mı?
44. **v0.6: Hız.** 12. adımdaki ölçümle iskelede Tekir ve kıyafetle FPS ve çizim sayısı; dolap ve akvaryum paneli açıkken FPS (fotoğraf modunda arayüz gizli: ölçüm yazısı görünmez; akıcı mı, gözle bak). Bulutta iskelede 142–145 çizim (Tekir +1, kıyafetle 145; yağmurda Dede konuşurken en çok 150); telefonda çok farklıysa not et.
45. **v0.6 sonrası: Ersin'in görselleri (Parti 5a–5b).** Bunlara bak, bozuk ya da tuhaf duranı not et:
    - **Saat çipi ve "Bugün" paneli:** vaktin ve havanın ikonları senin çizimlerin mi, net mi? Paneldeki çay, sevgi ve istek ikonları da. Boy isteğinde cetvel ikonu çıkıyor mu?
    - **Mektup:** kâğıdın köşesinde leke, altta balık çizimi var mı? İmza balığın üstüne binmiyor mu? Başlıkta genç Nine ya da genç Dede'nin portresi var mı?
    - **Defterin Gölün Sırrı sayfası:** harita parçaları senin haritandan mı? Altın hamur ve harita parçası resimleri de. Bekçi bırakılınca notun yanında Bekçi'nin pulu çıkıyor mu?
    - **Fotoğraf çerçeveleri (ahşap, polaroid, nilüferli, eski kâğıt):** köşe süsleri ekrana sığıyor mu? Logo süse binmiyor mu? Kaydedilen fotoğrafta da öyle mi?
    - **Tekir acıkınca:** balonda mama kabı görünüyor mu?
    - **Akvaryum paneli:** arka plan senin resmin mi? Balıklar önünde rahat seçiliyor mu?
    - **Balıkçı portreleri:** yeni oyunda (**Kaydı sıfırla**) "Balıkçını seç" ekranının kartlarında senin portrelerin var mı? Dolabın Balıkçı sekmesinin ikonunda da seçili balıkçının portresi çıkmalı.
    - **Gölün Bekçisi:** göle çıkınca bildirimde kuşbakışı resmi, kartta ve defterde Bekçi'nin resmi görünüyor mu?
    - **Jenerik:** arkada bitiş resmi var mı, yazılar okunuyor mu? Genç Nine ve Dede ile zıplayan Bekçi de görünüyor mu?

46. **Reklamlar: "Reklamlar hakkında".** Yeni oyunda (**Kaydı sıfırla**) balıkçını seçip açılış filmini izleyince (ya da
    ATLA'ya basınca) hemen, bir kez "Reklamlar hakkında" kartı çıkar (yapı 5'ten beri; önce 3. balıktan sonraydı). **ANLADIM**'dan sonra iPhone'un izleme izni sorulur (AdMob'da IDFA açıklama mesajı
    yayındaysa önce Google'ın açıklaması). Seçim fark etmez: reklamlar yine gelir, yalnızca kişiselleştirilmez. Kart bir
    daha çıkmamalı.
47. **Reklamlar: dört teklif.** Debug derlemede Google'ın **deneme reklamları** ("Test Ad") oynar; reklamı sonuna kadar
    izleyip kapatınca ödül gelir. **Kendi reklamına dokunma** (deneme reklamı güvenli, gerçeği değil).
    - Nine'de kovayı sat: boş kovanın altında **Reklam izle: 2 katı**. İzleyince satış kadar para daha; 30 dakika
      dolmadan ikinci satışta teklif yok.
    - Akvaryum panelinde (kutuda en az 40 para varken) alt satırda **Reklam izle: 2 katı**.
    - Dede'nin bir isteği bitince olta boşa dönünce **İstek tamam** kartı (2 katı).
    - Nadir ya da daha üstü bir balık çekişmede kaçınca (misina koptu ya da kaçtı) **Kaçan balık** kartı: reklamdan sonra
      balık tutulmuş sayılıyor mu (kart, kova, defter)? Sıradan balıkta kart çıkmamalı.
    - Reklam açıkken oyun duruyor mu, ses kısılıyor mu? Reklamı yarıda kapatınca "Ödül için reklamı sonuna kadar izle".
48. **Reklamlar: geçiş reklamı.** 20 dakika oynadıktan sonra haritayla başka bölgeye geçerken, sandalla açılırken ya da
    Dede'yle çay içerken ekran kararınca kısa bir reklam; 8 dakika dolmadan (ödüllü reklamdan sonra da) bir daha gelmemeli.
    Sık mı geldi, rahatsız etti mi? Not et.
49. **Ayarlar → Gizlilik.** Dil satırındaki **GİZLİLİK**: kart; **Gizlilik politikası** sayfayı açıyor mu (sayfa
    yayınlanmadıysa açılmaz, sorun değil); **Lisanslar** listesi kayıyor mu, bir lisansın adına dokununca tam metni
    açılıyor mu? AB'de değilsen **Reklam seçimleri** düğmesi görünmez (normal).
50. **Performans: Grafik ayarı.** Ayarlar'da yeni **Grafik** satırı: Düşük / Orta / Yüksek (iPhone'da Yüksek seçili
    gelir). Ses ve Müzik artık tek satırda; panel kaydırmadan, küçülmeden sığıyor mu? **Düşük**'e al: gölgeler gider,
    görüntü biraz yumuşar, oyun akıcı mı? **Orta**'yı dene, sonra **Yüksek**'e dön. Seçim uygulama kapanıp açılınca kalıyor mu?
51. **Performans: ilk açılış ve ilk anlar.** Yeni yüklenmiş oyunda açılış logosu bir an daha uzun kalabilir (gölgelendiriciler
    ısınıyor; sonraki açılışlarda kısa). Sonra ilk balıkta, ilk gecede, ilk yağmurda, dolabı ve haritayı ilk açışta bir an
    takılma var mı? Eskiden bu anlarda olabiliyordu; şimdi olmamalı.
52. **Performans: uzun oyun.** 20–30 dakika durmadan oyna (bölge değiştir, sat, çekiş). Telefon ısınıyor mu, oyun yavaşlıyor
    ya da takılıyor mu, kapanıyor mu? 12. adımdaki ölçümle çekişmede FPS'e bak (60'a yakın olmalı).
53. **Performans: sesler ve kayıt.** İlk çalan seslerde ve vakit değişince (müzik geçişi) takılma var mı? Bir balık tutup
    uygulamayı hemen kapat (arka plana at, sonra kapat), yeniden aç: balık kayıtta mı?
54. **Testçi düzeltmeleri: çitler.** Sazlığın solundaki (dere ağzının) ve kayalık burnun kapalı çitine yürü: balıkçı
    çitin tahtasının önünde durmalı, içinden geçmemeli. Yürüme halkasıyla çite çapraz yürü: takılmadan çit boyunca kaymalı.
55. **Testçi düzeltmeleri: fotoğraf modu.** Aşağı sürükle: kamera balıkçının omzu hizasına kadar iner, göl ve ufuk görünür.
56. **Testçi düzeltmeleri: vakit ve çay.** Saate dokun: Şimdi kartında "Vakit kendiliğinden akar: bir gün 24 dk", çay
    kartında "Beklemek istemezsen: …". Rehberin "Göl yaşıyor" sayfası da aynısını söylüyor mu?
57. **Testçi düzeltmeleri: elde "Göle bırak".** Bilinen bir balık tut (kart açılmayan, ör. levrek): balık elde dururken
    sağda yeşil **KOVAYA** ve üstünde mavi **GÖLE BIRAK**. GÖLE BIRAK: balık elden suya atlar, "… göle döndü".
    KOVAYA ya da suya dokunmak: balık kovada, olta hemen boşta. Hiç dokunmazsan ~2 sn sonra kovada kalır.
58. **Testçi düzeltmeleri: Takım paneli.** Takım Çantası'nda elindeki tekniğin **TAKIM** düğmesi (ya da başka tekniğin
    karosuna dokun): kamış, iğne, şamandıra, yem, makara, misina; sahip olduğun takımlar. Başkasına dokun: takılır
    (yeşil kenar), olta görünüşü değişiyor mu? **NİNE'DE**: dükkân açılır. Panel küçülmeden sığıyor mu?
59. **Testçi düzeltmeleri: Görevler.** Sağ üstte, haritanın solunda parşömen: **Görevler**. Yeni oyunda (**Kaydı
    sıfırla**) "İlk adımlar" (ilk balık, satış, takım, yeni yer, rütbe 2); her biri bitince "Görev tamam" ve
    parşömende kırmızı rozet. Rütbe 2'de Dede'nin istekleri de burada (değiştir düğmesiyle). Sığıyor mu, anlaşılır mı?
60. **Testçi düzeltmeleri 2: ikinci tuzak.** Nine'den ikinci tuzağı al: kartta "Aynı anda iki tuzak kurarsın", Nine
    "Artık 2 tuzağın var! Yenisini de çantandan bırak." Takım Çantası'nda tuzak satırı "1/2 kurulu", TUZAK BIRAK.
61. **Testçi düzeltmeleri 2: Tekir.** Dokun (ilk kez): Dede "Beslersen hediye getirir!". Acıkınca besle: "Afiyet olsun!
    4 besleme sonra Tekir'den hediye!". Dolapta Tekir'in kıyafetlerinde "Tekir'i 5 kez besle (1/5)".
62. **Testçi düzeltmeleri 2: çekişme.** Balık çırpınırken ("!" ve titreşim) basılı tutmaya devam et: misina eskisinden
    çabuk kopmalı (küçük balıkta da). Uyarıda bırakıp sonra yine basınca her balık gelmeli.
63. **Testçi düzeltmeleri 2: 5 istek.** Rütbe 2'den sonra Görevler'de beş istek (3 + 2), panel sığıyor mu? Saate dokun:
    Bugün panelinde yalnızca "Sürüyor: 5/5" ve GÖREVLER düğmesi. Eski kayıtta yeni iki istek ertesi oyun günü gelir.
64. **Tek mod (Kolay çekme kalktı).** Ayarlar'da Kolay çekme satırı yok; panel küçülmeden sığıyor mu? Eski kayıtta
    Kolay açıktıysa da çekişme artık Normal: çırpınırken basılı tutunca misina kopar. Yeni oyunda (Kaydı sıfırla)
    ilk balık yine kopmaz, kaçmaz (öğretici). Rehberin ilk sayfası: "Yeşilde sar, kırmızıda bırak."
65. **Bölge kartı.** Haritada bir bölgeye dokun: haritanın üstünde o bölgenin balıkları açılır (en sık gelen
    önce; oranı, nadirliği; tutmadığın balık siluet ve "???"). Üstte elindeki teknik ve şimdiki vakit. GİT'e bas:
    oraya geçersin. Nilüferli koyda gündüz Ay Turnası soluk ve "Gece gelir"; dere ağzında şamandırayla alabalık
    "Sinek ile". Kilitli bölgede GİT yerine nedeni yazar. Kart küçülmeden sığıyor mu, yazılar okunuyor mu?
66. **Testçi düzeltmeleri 3: tuzak paneli.** Kurulu bir tuzağa dokun (yakında ya da uzakta): her zaman küçük panel
    açılır: "Tuzakta 2 kerevit var." ya da sıradaki kerevitin süresi; **TOPLA** (boşsa BEKLE) ve **KALDIR**. Kerevitli
    tuzağı KALDIR: kerevitler kovaya, tuzak çantaya. Tuzak balıkçının hemen önündeyken ona dokunmak dolabı açmamalı.
67. **Testçi düzeltmeleri 3: 6 tuzak ve taşıma.** Nine'de dördüncü (rütbe 6), beşinci (8), altıncı (10) tuzak.
    Bütün tuzakların sazlıktayken kayalık burunda Takım Çantası: tuzak satırı **BURAYA TAŞI**; basınca en eski tuzak
    kalkar (kerevitleri kovaya), buraya uçar: "Tuzak buraya taşındı".
68. **Testçi düzeltmeleri 3: ileri bölge.** Haritada nilüferli koy, kayalık burun, dere ağzı ve derin ortanın kartında
    hap: "Balıklar ×1,5 değerli · daha iri". Dere ağzında ya da derin ortada tutup sat: aynı tür iskeledekinden pahalı
    mı (Kova paneli ve dükkân)? Orada zayıf takımla iri sazan, turna, yayın daha sık kopuyor mu?
69. **Testçi düzeltmeleri 3: yem.** Dükkânın Yem sekmesinde kartlarda "Sazan %23 → %47 · iri". Mısırla sazan, boiliyle
    yayın tut: balıklar solucanla tutulandan iri mi (boy, yıldız)? Yazılar kartta sığıyor mu?
70. **Testçi düzeltmeleri 3: Bekçi.** Final gecesi X'te orta takımla (ör. ikinci dip kamışı, örgü misina): Bekçi
    belirince Dede "bu takım onu taşımaz: en iyi dip takımı lazım", çekişmede misina kopar, Dede eksikleri söyler
    (usta dip kamışı, altın makara, altın örgü). En iyi takımla tutulur. Ayarlar'daki deneme düğmeleriyle (HEPSİNİ AÇ,
    +10.000, SIR +) hızlıca denenebilir.
71. **Testçi düzeltmeleri 3: büyük akvaryum.** Nine'nin önüne gel: dükkânın solunda, yolun öte yanında ahşap dolabın
    üstünde büyük tank; içinde en değerli balıkların gerçek boylarında (yayın tankın çoğunu kaplar), rafta kırmızı
    bağış kutusu. Tanka ya da kutuya dokun: Akvaryum paneli. Tankın içinden yürünemiyor mu? Yeni tür ya da daha iri
    bir balık tutunca tanktaki balık değişiyor mu, o an takılma var mı?
72. **Testçi düzeltmeleri 3: balığa dokun.** Akvaryum panelinde bir balığa dokun: kamera ona yaklaşır ve yüzdükçe
    izler; altta şerit: resmi, adı, nadirliği, en büyük boyu ve yıldızı, kaç tane tuttuğun, saatte kaç para getirdiği.
    DEFTER: defter o balığın sayfasında açılır, kapatınca akvaryum geri gelir. Boşluğa ya da ✕'e dokun: geri çekilir.
73. **Testçi düzeltmeleri 4: etkili teknik.** Haritada bir bölgeye dokun: kartın altında "Etkili teknik: Dip · balık
    ×1,2 değerli, daha iri" (iskele koyunda yalnızca "Etkili teknik: Şamandıra"). Sazlıkta dip ile, nilüferli koyda
    spin ile tutulan balık Kova panelinde şamandırayla tutulandan pahalı mı? Dede o bölgede başka teknikle tutunca
    "Sazlıkta dip dene evlat: balık iri ve değerli gelir!" diyor mu?
74. **Testçi düzeltmeleri 4: bölge canavarı kartta.** Bölge kartında "Canavar: İskele Reisi · gerekli: Karbon kamış"
    (eksik takım adıyla; üçten fazlası "5 takım eksik (Nine'de)"), takım tamsa "takım hazır: Şamandıra ile at!",
    tutunca "yenildi!". Kart küçülmeden sığıyor mu?
75. **Testçi düzeltmeleri 4: İskele Reisi.** Rütbe 6'da karbon kamış, parlak şamandıra, büyük iğne, güçlü makara ve örgü
    misinayla iskelede şamandırayla at (Ayarlar'daki deneme düğmeleri: HEPSİNİ AÇ, +10.000): birkaç atışta bir
    "Bölge canavarı: İskele Reisi!", altın halkalar, Dede "İşte o!". Dürter, ısırır, VUR. Dalmadan önce "BIRAK!
    Canavar dalıyor!": bırakmazsan misina kopar, Dede "geri gelir", 20 sn sonra yine gelir. Tutunca elde, Efsanevi
    kart, "+700 para · Canavarlar 1/6". Bir daha çıkmıyor mu?
76. **Testçi düzeltmeleri 4: öteki canavarlar.** Nilüfer Sultanı (nilüferli koy, spin), Saz Ağası (sazlık, dip), Kaya
    Dişi (kayalık burun, spin), Dere Hayaleti (dere ağzı, sinek), Derin Bey (derin orta, sandalla dip): her biri
    yalnızca o teknikle ve kartta yazan takımla çıkıyor mu? Eksik takımla hiç çıkmıyor mu?
77. **Testçi düzeltmeleri 4: final.** Defterin Gölün Sırrı görünüşünde altta "Canavarlar 2/6" ve altı resim
    (tutmadıkların siluet). Dördüncü harita parçasında Dede "Ama önce her bölgenin canavarını yen"; altısı tutulmadan
    final gecesi gelmiyor mu? Deneme için SIR + mektuplar bitince sıradaki canavarı tutulmuş sayar.

78. **Reklamlar Kazı gibi: satışta geçiş reklamı.** Önce 20 dakika oyna (ilk 20 dakikada geçiş reklamı yok; deneme
    düğmeleri bu süreyi kısaltmaz). Kova dolunca başka bir bölgedeyken SAT'a bas: ekran kararır, karanlıkta
    "DENEME REKLAMI" (geçiş), kapatınca dükkân. Sat, dükkânı kapat: ikinci reklam çıkmıyor mu?
79. **Reklamlar Kazı gibi: iskelede satış.** 8 dakika sonra iskelede Nine'nin yanında sat ve dükkânı kapat: ekran
    kararır, geçiş reklamı. Satmadan açıp kapatınca reklam çıkmıyor mu? Reklam bitince oyun kaldığı yerden sürüyor mu?
80. **Reklamlar Kazı gibi: satışta 2 katı.** Satıştan sonra "Reklam izle: 2 katı" 10 dakikada bir geliyor mu (önce
    30)? 10 dakika dolmadan ikinci satışta teklif yok mu?

81. **Destekçi Paketi: dükkândaki kart.** Nine'nin dükkânında Ekstra sekmesinin sonunda "Destekçi Paketi" kartı var mı?
    Kartın düğmesi fiyat ya da BAK yazıyor. Dokununca Destekçi paneli açılıyor mu, küçülmeden sığıyor mu? Ürün
    mağazada henüz yokken (ya da internet kapalıyken) düğme "YİNE DENE", altında "Mağazaya bağlanılamadı" yazmalı:
    fiyatsız satın alma düğmesi hiç çıkmamalı. Hiçbir yerde kendiliğinden açılan "satın al" penceresi yok mu?
82. **Destekçi Paketi: deneme düğmesi.** Ayarlar'da ölçümü aç (sürüm yazısına 5 dokunuş): deneme düğmelerinde
    DESTEKÇİ. Basınca "Teşekkürler! Destekçi Paketi senin." ve Dede "Sağ ol evlat! Yeni şapkan dolapta." Dolapta
    kaptan şapkası, altın yelek ve altın olta açılıyor mu (önce kilitliydi, yanında "Destekçi Paketi")? Giyince
    yelek ve olta parlıyor mu?
83. **Destekçi Paketi: süsler.** Paket varken Tekir'in boynunda fular, iskeledeki sandal boyalı mı? Destekçi
    panelinde "Fular: Açık" ve "Boya: Açık" düğmeleriyle kapatıp açınca hemen değişiyor mu? Fotoğraf modunda altın
    çerçeve var mı (paketsizken yok)?
84. **Destekçi Paketi: reklamsız.** Paket varken 20 dakikadan sonra haritayla bölge değiştir ve SAT'la uzaktan sat:
    geçiş reklamı hiç çıkmıyor mu? Satıştan sonra "Reklam izle: 2 katı" teklifi yine geliyor mu (ödüllü reklamlar
    isteğe bağlı kalır)? Deneme düğmesi PAKETSİZ'e basınca kıyafet varsayılana dönüyor, süsler kalkıyor mu?
85. **Destekçi Paketi: gerçek satın alma (yalnızca TestFlight'ta, ürün mağazada onaylandıktan sonra).** Kart fiyatı
    "99,99 TL" yazıyor mu? SATIN AL → Apple'ın penceresi (TestFlight'ta ücretsiz, "Sandbox" yazar) → teşekkür. Oyunu
    silip yeniden kur: paket kendiliğinden dönüyor mu? Dönmezse GERİ YÜKLE. Vazgeç'e basınca "Satın alma yapılmadı."

86. **Buz Gölü (1.2.0): paketsiz.** Rütbe 5'ten sonra haritanın başlığında BUZ GÖLÜ düğmesi var mı? Paketsizken basınca
    altında "Buz Gölü Destekçi Paketi'nde…" ve Destekçi paneli açılıyor mu? Panelin ilk karosu "Buz Gölü: donmuş dağ
    gölü (rütbe 5)", altı karo küçülmeden sığıyor mu? Dükkânın kartında "Buz Gölü, yeni süsler, geçiş reklamı yok".
87. **Buz Gölü: geçiş.** Deneme düğmeleri: DESTEKÇİ, gerekirse RÜTBE +1 ile rütbe 5. Haritada BUZ GÖLÜ → ekran
    kararıyor, karlı dağ gölü açılıyor mu? Dede ters kovanın üstünde, yanında fener ve kızak; Nine, dükkân, Tekir ve
    sandal yok. Dede'nin hediyesi (el burgusu ve buz kamışı) ve eylem düğmesinde DELİK AÇ.
88. **Buz Gölü: delik.** Buza dokun: balıkçı yürüyüp burguyla deliyor mu (dönen burgu, kırıntı, ses, titreşim)? Kıyıya
    yakın sığ yerde "buz çok kalın" mı? Dördüncü delikte en eskisi donuyor mu (bildirim)? Delerken olta elde değil.
89. **Buz Gölü: jig ve sonar.** Delik açılınca yem iniyor mu? Solda sonar: yemin derinliği, gelen balık. Basılı tut:
    yem kalkıyor, bırak: iniyor. Balık dürtünce elini çek, ısırınca VUR (sonar kırmızı). Çekişme dikey: balık deliğin
    altından geliyor mu? Uzun basış yemi eve getiriyor mu?
90. **Buz Gölü: satış ve takım.** Kova dolunca SAT: Dede'nin kızağı (Nine'nin sözü "Dede'nin kızağı geldi!"), satış
    oluyor mu? Dükkânın Kamış sekmesinde buz kamışları, JİG sekmesinde jig'ler (balans yemi rütbe 5'te, 400). Takım Çantası'nda
    buz tekniği.
91. **Buz Gölü: türler ve defter.** Ripus, kutup alabalığı, gelincik balığı, göl alası, kristal balık: ilk tutuluşta
    kart, "Göle bırak". Defter buzda "Buz Gölü n / 6" sayfasında açılıyor mu, altta KÖY GÖLÜ? Haritada buzun bölge
    kartında Ak Sakal ve gereken takım. Buz balıkları satışta ana gölün ucuzları kadar mı (ripus ~9, göl alası ~100)?
92. **Buz Gölü: Ak Sakal.** En iyi buz takımıyla (deneme: RÜTBE +1 ile rütbe 10, iki kez +10.000 para; SAT ya da
    takım çantasının NİNE'DE'siyle kızaktaki dükkândan usta buz kamışı, ışıltılı jig, usta makarası, usta florokarbon)
    birkaç atışta beliriyor mu (bildirim, Dede)? İki dalışta basılı tutunca kopuyor, bırakınca kaçıyor
    mu; tutunca Efsanevi kart ve +2500?
93. **Buz Gölü: görünüş ve hız.** VAKİT + ve HAVA ile sabah, öğle, akşam, gece; karlı gün (kar taneleri, karın sesi),
    gece fenerin ışığı. FPS yazısı (ölçüm açık) ana göldeki kadar mı? Telefon ısınıyor mu?
94. **Buz Gölü: rehber ve dönüş.** Buzdayken Ayarlar → "Nasıl oynanır?" Buz Gölü sayfasında açılıyor mu (12 sekme,
    küçülmeden)? Haritada KÖY GÖLÜ → iskele, Nine, Tekir yerinde mi? Uygulamayı buzdayken kapatıp aç: buzda açılıyor
    mu? PAKETSİZ'e basınca ana gölde açılıyor mu?

95. **Buz Gölü'nün görselleri (1.2.1): dükkân.** Buzda SAT ya da takım çantasının NİNE'DE'si: Kamış sekmesinde üç buz
    kamışı kendi resmiyle (mavi, beyaz-kırmızı, siyah-altın), JİG sekmesinin ikonu balans yemi, üç jig'in resmi
    (kurşun kafa, yeşil balans, ışıltılı jig). Takım Çantası'nda buz karosunun ikonu buz deliğinin başındaki kamış mı?
96. **Buz Gölü'nün görselleri: düğmeler.** Eylem düğmesi DELİK AÇ'ta burgu, yem delikteyken OYNAT'ta dönen jig, yem
    eldeyken İNDİR'de deliğe inen jig ikonu var mı? Sol alttaki teknik düğmesi buzun ikonu mu? İkonlar düğmeye
    sığıyor, kenarlarında mor leke yok mu?
97. **Buz Gölü'nün görselleri: harita ve rehber.** Haritada buzun rozeti (karlı göl, buz deliği) ve Dede'nin kızağı
    (balık kasası ve fener) var mı, rozete binmiyor mu? Destekçi panelinin ilk karosu da bu rozetle mi? Rehberin
    Buz Gölü sayfasında burgu ve kızak resimleri.
98. **Oyun istatistikleri (1.2.1, yapı 10).** Ayarlar → GİZLİLİK: kartta "Oyun istatistikleri · Oyuncu no: …" satırı,
    açıklaması ve AÇIK düğmesi var mı, kart küçülmeden sığıyor mu? Bir iki dakika oyna, uygulamayı arka plana al:
    Supabase → Table Editor → şema `reports` → `olta_oyuncular`'da bu oyuncu numarasıyla bir satır çıkıyor mu (rütbe,
    tür, dakika doğru mu)? KAPALI'ya bas, birkaç dakika oyna: satırın `son_gorulme`'si değişmemeli. Yeniden AÇIK.

Gözlemleri kısa bir liste hâlinde yaz. Kullanıcı bu listeyi kodu yazan Claude oturumuna iletecek.

### 12. Telefonda hız ölçümü

Büyük göl telefonda akıcı mı, bunu ölçmek için. Kullanıcıyla birlikte yap ve değerleri tabloya yaz.

1. Telefonu prize tak ya da şarjı yüksek tut. **Düşük Güç Modu** kapalı olsun: açıkken telefon kendini yavaşlatır.
2. Oyunda **Ayarlar**'ı (dişli) aç. Dil satırının altındaki sürüm yazısına ("Olta: Gölün Sırrı · v…") arka arkaya **5 kez** dokun. Yazının sonuna "ölçüm açık" eklenir. Sol üstte "60 FPS · 140 çizim · 244k üçgen" gibi bir yazı belirir. Kapatmak için yine 5 dokunuş.
3. Ölçüm açıkken debug derlemede üç geliştirici satırı da görünür. Üstteki satırda dört deneme düğmesi var:
   - **HEPSİNİ AÇ:** rütbe 9 olur; sandal, spin, dip ve sinek kamışları ve bir tuzak verilir; para ve defter değişmez.
   - **+1.000** ve **+10.000:** para eklenir (sol üstte görünür).
   - **RÜTBE +1:** bir sonraki rütbe. Ayarları kapatınca rütbe bildirimi, açılan bölge ya da teknik gelir, Dede söyler. En yüksek rütbede düğme soluk.

   İkinci satır canlı dünya için (v0.5):
   - **VAKİT +:** sonraki vakit.
   - **HAVA:** bugünün havası sıradakine geçer.
   - **SEVGİ +50:** göl sevgisi.
   - **İSTEK BİTİR:** Dede'nin ilk bitmemiş isteği biter ve öder.
   - **SIR +:** altın istek varsa biter, yoksa sıradaki şişe suya düşer.

   Alttaki satır **Kaydı sıfırla**. Deneme düğmeleri kaydı değiştirir: istersen denemeden sonra **Kaydı sıfırla** ile baştan başla.
4. Haritadan sırayla her bölgeye geç: iskele koyu, sazlık, nilüferli koy, kayalık burun, dere ağzı. Sonra haritada **Derin Orta**'ya dokun: sandalla derin ortaya açılırsın. Her yerde 10 saniye bekle ve sol üstteki üç sayıyı yaz.
5. Bir balık tut. Çekişme sırasında FPS'e bak: en çok iş o anda yapılır.

| Yer | FPS | Çizim | Üçgen (k) |
|---|---|---|---|
| İskele koyu | | | |
| Sazlık | | | |
| Nilüferli koy | | | |
| Kayalık burun | | | |
| Dere ağzı | | | |
| Derin orta (sandal) | | | |
| Çekişme anında | | | |
| Akvaryum paneli açık (v0.6) | | | |
| Dolap açık (v0.6) | | | |

- **Hedef:** her yerde 60 FPS, en az 50.
- **Bulutta ölçülen çizim sayısı** (`tour` botu, ölçüm yazısı açıkken; v0.6): iskelede 143 (Tekir yanında), öteki yerlerde 90–116, sandalda 97. Kıyafetle iskelede 145. Vakit, hava ve Dede'nin sözüyle iskelede en çok 150 (sabah yağmurda, Tekir'le); suda şişe varken +1 (halkasıyla +2). Telefondaki sayı bundan çok farklıysa not et.
- FPS 50'nin altındaysa şunları da yaz: hangi yerde düştüğü, telefonun ısınıp ısınmadığı, ilk açılışta mı yoksa sürekli mi olduğu.

İstersen bir de `--export-release` ile kur (8. adım) ve açık bölgelerde ölç. Release derlemede deneme düğmeleri (HEPSİNİ AÇ, para, RÜTBE +1) yoktur; sayılar debug'dan biraz daha iyi çıkar.

### 13. Fotoğraflar nerede (v0.6)

Oyundaki fotoğraf modunda (Ayarlar'daki kamera düğmesi ya da balık kartındaki kamera) çekilen fotoğraflar telefonda
**Dosyalar** uygulamasında: **Bu iPhone'da → Olta → photos** (`olta_<tarih>.png`). Paylaşmak ya da Fotoğraflar'a
kaydetmek için dosyaya basılı tut → **Paylaş** → **Görüntüyü Kaydet**.

- Bunun için dışa aktarma ayarında `user_data/accessible_from_files_app=true` açık (`export_presets.cfg`). Ayar
  Xcode projesine işlenir: proje 8. adımda yeniden üretilmeli (eski projeyle derlersen klasör görünmez).
- Aynı klasörde oyunun kaydı da durur (`save.json`): silinirse oyun baştan başlar. Kullanıcıya söyle.

## Sonraki güncellemeler (kısa yol)

Bulut oturumu yeni kod gönderdiğinde repo klasöründe:

```bash
git pull --autostash
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-debug "iPhone" "$PWD/export/olta.ipa"
# sonra 9. adımdaki xcodebuild ve 10. adımdaki iki devicectl komutu (aynı UDID)
```

Ücretli hesapla kurulan uygulama bir yıl açılır; yeni kod gelince 8–10. adımları tekrarla.
İstersen bu komutları repo dışında `~/olta-iphone.sh` betiğine yazmayı kullanıcıya öner; böylece tek komutla yeniden yükleyebilir.

## Sorun giderme

| Hata | Çözüm |
|---|---|
| `tool 'xcodebuild' requires Xcode` | Kullanıcı: `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` |
| `No export template found ... ios.zip` | 4. adım |
| `App Store Team ID not specified` | 6. adım |
| `No Account for Team` / `No signing certificate` | Xcode → Settings → Accounts'ta Apple ID ekli mi? Team ID `OU=` değeri mi? |
| `Failed to register bundle identifier` / `is not available` | `com.juiloot.olta` Ersin'in takımında kayıtlı olmalı: developer.apple.com → Certificates, Identifiers & Profiles → Identifiers (App Store Connect'te uygulama açılınca da kaydedilir). Xcode'da doğru takımın hesabı seçili mi? |
| `Developer Mode disabled` / telefon "Ineligible" | 7. adım |
| `iOS xx.x is not installed` | `xcodebuild -downloadPlatform iOS` |
| `device is busy` / `Preparing` | Birkaç dakika bekle, tekrar dene |
| `No such module 'GoogleMobileAds'` / paket hatası | Xcode → File → Packages → Resolve Package Versions (internet); sonra 9. adım. |
| `not been explicitly trusted` / "güvenilmeyen geliştirici" | 10. adımdaki Güven adımı |
| `Unexpected files found in the export destination directory` | `export/olta.xcodeproj` ve `export/olta` klasörlerini sil, 8. adımı tekrarla |
| `devicectl` UDID'yi tanımıyor | `xcrun devicectl list devices` çıktısındaki Identifier'ı `-d` ile kullan |
| Oyunda hiç ses yok | Kullanıcı iPhone'un sol yanındaki sessiz anahtarını kapatsın (turuncu görünmesin) ve sesi açsın. Godot iOS'ta sesi "Ambient" kipinde açar: telefon sessizdeyken oyun da sessizdir (çoğu oyun gibi). Oyunda Ayarlar → Ses efektleri / Müzik açık olmalı. |

**Komut satırı inatla olmuyorsa:** `open export/olta.xcodeproj` ile projeyi aç → **Signing & Capabilities → Team**'den Ersin'in takımını (`3D9ZPVPY5L`) seç → üstten iPhone'u seç → **▶ Run**.

**Telefonda hiç olmuyorsa:** Oyunu Mac'te aç: `"$GODOT" --path .`

## Bitince kullanıcıya rapor ver

- Ne kuruldu: Godot, şablon, Team ID.
- Oyun telefonda açıldı mı?
- Karşılaşılan sorunlar ve nasıl çözüldükleri.
- Bir dahaki sefere yeniden yüklemek için ne yapması gerektiği.
