# Balık Kataloğu

> Bu dosya `tools/fish_catalog.gd` ile veriden üretilir; elle düzenleme. Veri: `data/fish.json`,
> `data/rarities.json`, `data/spots.json`, `data/gear.json`. Oranlar oyunun gölge doğururken kullandığı
> işlevlerden (`CatchOdds`) okunur. Bölge tabloları koşulsuzdur (vakit, hava ve göl sevgisi yok sayılır; belli
> vakitte gelen türler yok); Balık Defteri gölün o anki koşuluyla gösterir (Vakit ve hava bölümündeki gibi).

- **Değer** = türün değeri × boy çarpanı (türün en küçük boyu 0,6, en büyüğü 1,6; tamsayı para). Değeri
  0 olan balık satılmaz: koruma altındaki mersin, gece efsaneleri (Ay Turnası, Kocabaş) ve Masalsı Gölün
  Bekçisi. Kovaya girmezler: tutulur, göle bırakılır; rütbe puanı ve göl sevgisi verirler.
- **Rütbe puanı** = nadirliğin puanı × (1 + yıldız başına 0,25). Bırakılan balık da puan verir.
- Bir gölgenin türü ve boyu doğduğu anda belirlenir (gizli ama değişmez); gölgenin boyu balığın
  boyunu ele verir, nadirlik ipucu (pırıltı, ışıltı, dalga izi) kademesini.

## Nadirlikler

| Kademe | Simge | Renk | Tutmadan önce gölgede | Rütbe puanı (1★–5★) | Bırakınca göl sevgisi | Şans garantisi |
|---|---|---|---|---|---|---|
| Sıradan | ● | `b8c2cc` | — | 5–10 | 1 | — |
| Güzel | ▲ | `5fd86a` | — | 10–20 | 2 | — |
| Nadir | ◆ | `3f8fff` | arada bir baştan kuyruğa pırıltı | 25–50 | 5 | 40 av |
| Destansı | ★ | `b764ff` | kenarında nabız gibi ışıltı, kabarcık | 60–120 | 12 | 150 av |
| Efsanevi | ✦ | `ffc426` | parlayan kenar ve göbek, dalga izi; Dede uyarır | 150–300 | 40 | 400 av |
| Masalsı | ✪ | `2fe0d0` | Gölün Bekçisi (hikâye) | 500–1000 | 100 | — |

## Boy ve yıldız

Boy yüzdeliği = u^1,6 (u tekdüze zar): balıkların çoğu küçük, büyükler seyrek. Yıldız boy yüzdeliğinden
gelir; 5★ türün en iri %10'u.

| Yıldız | Boy yüzdeliği | Şans |
|---|---|---|
| ★ | 0–20 | %36,5 |
| ★★ | 20–45 | %24,1 |
| ★★★ | 45–70 | %19,3 |
| ★★★★ | 70–90 | %13,6 |
| ★★★★★ | 90–100 | %6,4 |

Ortalama boy çarpanı 0,99: ortalama bir balık türünün değerinin yaklaşık bu katına satılır.

İleri bölgede balık iri gelir: boy yüzdeliği bölgenin tabanından aşağı inmez (yüzdelik = taban + (1 − taban) × zar;
bölgelerin başlığında). Yemin, yapay yemin ya da sineğin en az 1,5 kat çektiği tür de iri gelir: taban (çekim − 1) × %15,
en çok %30 (bölgenin tabanıyla birleşir). Tablolardaki ortalama değer ve puan bunu sayar (yapı 4).

## İri balık ve takım

İri türlerin (sazan, turna, yayın, kadife, sudak, altın sazan, mersin balığı, aynalı sazan, dere alabalığı, ay turnası, kocabaş, gelincik balığı, göl alası, kristal balık) boyu çekişini artırır. Bir iri balığı ancak yıldızını taşıyan kamış ve
misina rahat tutar; ikisinin küçüğü işler. Takım taşımıyorsa balık fazla iridir: takılınca "Çok iri!"
çıkar, sakinken de gerilim kırmızıya çeker, bırakınca balık hızla uzaklaşır. Misina koparsa ya da balık
kaçarsa Dede eksik takımı söyler. Öteki türler her boyda bambu oltayla tutulur.

| Takım | Fiyat | Rütbe | Taşır |
|---|---|---|---|
| Bambu kamış | başlangıç | 1 | ★★★ |
| Cam elyafı kamış | 300 | 2 | ★★★★ |
| Karbon kamış | 2000 | 5 | ★★★★★ |
| Hafif spin kamışı | 150 | 2 | ★★★ |
| Orta spin kamışı | 1100 | 4 | ★★★★ |
| Ağır spin kamışı | 3000 | 8 | ★★★★★ |
| Dip kamışı | 500 | 4 | ★★★★ |
| Uzun dip kamışı | 1800 | 6 | ★★★★★ |
| Usta dip kamışı | 4500 | 10 | ★★★★★ |
| Sinek kamışı | 1500 | 7 | ★★★ |
| Uzun sinek kamışı | 4000 | 9 | ★★★★ |
| Usta sinek kamışı | 9000 | 12 | ★★★★★ |
| Kısa buz oltası | başlangıç | 5 | ★★★ |
| Buz kamışı | 2000 | 7 | ★★★★ |
| Usta buz kamışı | 6000 | 10 | ★★★★★ |
| İnce misina | başlangıç | 1 | ★★★ |
| Naylon misina | 120 | 1 | ★★★★ |
| Florokarbon misina | 500 | 3 | ★★★★ |
| Örgü misina | 1800 | 6 | ★★★★★ |
| Usta florokarbon | 2500 | 7 | ★★★★★ |
| Altın örgü | 9000 | 12 | ★★★★★ |

## Şans garantisi

- **Nadir ve üstü:** 40 av boyunca gelmezse yakında doğan sıradaki gölge en az Nadir olur.
- **Destansı ve üstü:** 150 av boyunca gelmezse yakında doğan sıradaki gölge en az Destansı olur.
- **Efsanevi ve üstü:** 400 av boyunca gelmezse yakında doğan sıradaki gölge en az Efsanevi olur.
- Garanti balığı değil gölgeyi verir: tutmak yine oyuncunun becerisi. Sayaç ancak o kademe ya da
  üstü tutulunca sıfırlanır; aynı anda yalnızca bir garanti gölgesi olur. Türü, takımın çekebileceği
  türler arasından kendi oranlarıyla seçilir; boyu ve yolu ayrı zarlardan geldiği için kaymaz.
- Gölde türü olmayan kademe garanti edilmez ve sayacı alttaki garantileri kilitlemez.
- Sayaçlar Balık Defteri'nde görünür. Hiçbir şans ya da oran gerçek parayla satılmaz; yemler
  yalnızca oynayarak kazanılan parayla alınır.

## Teknikler

Bir gölgenin türü bölgenin doğma ağırlığı × yemin (yapay yemin, sineğin) çekimi × türün teknik
yatkınlığıyla seçilir. Yatkınlığı olmayan tür o teknikle hiç gelmez; şamandırada Dalga 3 öncesi
türlerin hepsi 1 (şamandıranın oranları değişmedi). Teknik bölgede avlanılmıyorsa (sinek yalnızca
akıntılı bölgede) orada o teknikle gölge doğmaz. Balık takıldıktan sonraki çekişme her teknikte aynı.

| Teknik | Açıldığı rütbe | İlk kamış | Avlanıldığı bölgeler |
|---|---|---|---|
| Şamandıra | 1 | Bambu kamış (başlangıç) | hepsi |
| Spin | 2 | Hafif spin kamışı (150 para) | hepsi |
| Dip | 4 | Dip kamışı (500 para) | hepsi |
| Sinek | 7 | Sinek kamışı (1500 para) | Dere Ağzı |
| Buz | 5 | Kısa buz oltası (başlangıç) | Buz Gölü (Destekçi Paketi) |
| Kerevit tuzağı | 3 | Kerevit tuzağı (150 para) | Sazlık, Kayalık Burun |

Türlerin teknik yatkınlığı (çarpan; boş: o teknikle gelmez) ve tuzağa girdiği bölgeler:

| Tür | Nadirlik | Şamandıra | Spin | Dip | Sinek | Buz | Tuzak |
|---|---|---|---|---|---|---|---|
| Kızılkanat | Sıradan | ×1 |  | ×0,3 | ×0,3 |  |  |
| Sazan | Güzel | ×1 |  | ×1 |  |  |  |
| Levrek | Güzel | ×1 | ×1 | ×0,2 |  |  |  |
| Turna | Nadir | ×1 | ×1,4 | ×0,2 |  |  |  |
| Yayın | Destansı | ×1 | ×0,1 | ×1,5 |  |  |  |
| Gümüş Balığı | Sıradan | ×1 |  |  | ×0,2 |  |  |
| Çapak | Sıradan | ×1 |  | ×0,5 |  |  |  |
| Tatlısu Kefali | Sıradan | ×1 | ×0,7 | ×0,5 | ×0,5 |  |  |
| Kadife | Güzel | ×1 |  | ×1 |  |  |  |
| Sudak | Nadir | ×1 | ×2 | ×0,3 |  |  |  |
| Altın Sazan | Destansı | ×1 |  | ×0,8 |  |  |  |
| Mersin Balığı | Efsanevi | ×1 |  | ×1,5 |  |  |  |
| Aynalı Sazan | Nadir |  |  | ×1 |  |  |  |
| Alabalık | Nadir |  | ×0,6 |  | ×1 |  |  |
| Dere Alabalığı | Destansı |  | ×0,4 |  | ×1 |  |  |
| Kerevit | Sıradan |  |  | ×0,5 |  |  | Sazlık, Kayalık Burun |
| Ay Turnası | Efsanevi | ×1 | ×1,4 | ×0,2 |  |  |  |
| Kocabaş | Efsanevi | ×0,5 |  | ×1,5 |  |  |  |
| Gölün Bekçisi | Masalsı |  |  | ×1 |  |  |  |
| İskele Reisi | Efsanevi | ×1 |  |  |  |  |  |
| Nilüfer Sultanı | Efsanevi |  | ×1 |  |  |  |  |
| Saz Ağası | Efsanevi |  |  | ×1 |  |  |  |
| Kaya Dişi | Efsanevi |  | ×1 |  |  |  |  |
| Dere Hayaleti | Efsanevi |  |  |  | ×1 |  |  |
| Derin Bey | Efsanevi |  |  | ×1 |  |  |  |
| Ripus | Sıradan |  |  |  |  | ×1 |  |
| Kutup Alabalığı | Güzel |  |  |  |  | ×1 |  |
| Gelincik Balığı | Nadir |  |  |  |  | ×1 |  |
| Göl Alası | Destansı |  |  |  |  | ×1 |  |
| Kristal Balık | Efsanevi |  |  |  |  | ×1 |  |
| Ak Sakal | Efsanevi |  |  |  |  | ×1 |  |

## Vakit ve hava

- Bir oyun günü 24 dakika: sabah, öğle, akşam, gece 6'şar dakika. Saat yalnızca oynarken akar (oyuncu
  yokken, panel açıkken durur); Dede'yle çay sonraki vakte geçirir.
- Her oyun günün havası önceden belli (bugün ve yarın gösterilir): açık %55, bulutlu %20, yağmurlu %15, sisli %10. İlk gün açık. Sisli günde sis
  yalnızca sabah ve gece, öğle ve akşam bulutlu. Yağmurlu gece fırtınadır.
- Yağmurda gölgeler takımı 1,3 kat uzaktan fark eder, 1,25 kat hızlı yaklaşır.
- Türün oranı vaktin ve havanın çarpanıyla değişir (aşağıda; yazılmayan 1). Vakit çarpanlarının ortalaması
  her türde 1 (`test_content_db` denetler): vakit balığın ne zaman geldiğini değiştirir, kazancı değil.

| Tür | Sabah | Öğle | Akşam | Gece | Hava |
|---|---|---|---|---|---|
| Kızılkanat | 1 | 1,3 | 1 | 0,7 | yağmurlu 0,8 |
| Sazan | 1,3 | 0,7 | 0,9 | 1,1 | bulutlu 1,2 |
| Levrek | 1,2 | 1 | 1,2 | 0,6 | bulutlu 1,2 |
| Turna | 1,2 | 0,8 | 1,3 | 0,7 | bulutlu 1,3, yağmurlu 1,2 |
| Yayın | 0,8 | 0,6 | 1 | 1,6 | yağmurlu 1,4 |
| Gümüş Balığı | 1,3 | 1 | 1,1 | 0,6 |  |
| Çapak | 0,9 | 0,7 | 1,2 | 1,2 | bulutlu 1,2 |
| Tatlısu Kefali | 1,2 | 0,8 | 1,2 | 0,8 | yağmurlu 1,4 |
| Kadife | 1,5 | 0,7 | 1,1 | 0,7 | bulutlu 1,2, yağmurlu 1,3 |
| Sudak | 0,9 | 0,6 | 1,1 | 1,4 | bulutlu 1,3, yağmurlu 1,2, sisli 1,5 |
| Altın Sazan | 0,9 | 1,5 | 0,9 | 0,7 | bulutlu 0,8, yağmurlu 0,7 |
| Mersin Balığı | 1,1 | 0,8 | 0,9 | 1,2 | sisli 1,3 |
| Aynalı Sazan | 1,2 | 0,8 | 0,9 | 1,1 |  |
| Alabalık | 1,3 | 0,7 | 1,3 | 0,7 | bulutlu 1,2, yağmurlu 1,4 |
| Dere Alabalığı | 1,4 | 0,7 | 1,2 | 0,7 | yağmurlu 1,5 |
| Kerevit | 0,8 | 0,6 | 1 | 1,6 |  |
| Ay Turnası | — | — | — | ✓ | bulutlu 0,8, yağmurlu 0,6 |
| Kocabaş | — | — | — | ✓ | yalnızca yağmurlu |
| Gölün Bekçisi | — | — | — | ✓ | yalnızca sisli |
| İskele Reisi | 1 | 1 | 1 | 1 |  |
| Nilüfer Sultanı | 1 | 1 | 1 | 1 |  |
| Saz Ağası | 1 | 1 | 1 | 1 |  |
| Kaya Dişi | 1 | 1 | 1 | 1 |  |
| Dere Hayaleti | 1 | 1 | 1 | 1 |  |
| Derin Bey | 1 | 1 | 1 | 1 |  |
| Ripus | 1,1 | 1,2 | 1 | 0,7 |  |
| Kutup Alabalığı | 1,3 | 0,9 | 1,2 | 0,6 | bulutlu 1,2 |
| Gelincik Balığı | 0,6 | 0,5 | 0,9 | 2 | sisli 1,3 |
| Göl Alası | 1,2 | 0,8 | 1,2 | 0,8 | bulutlu 1,2, sisli 1,2 |
| Kristal Balık | 1,2 | 0,8 | 1 | 1 | sisli 1,5 |
| Ak Sakal | 1 | 1 | 1 | 1 |  |

### İskele Koyu, şamandıra: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Kızılkanat | %22,9 | %35,4 | %24,2 | %21,8 | %32,1 | %29,7 | %22,9 |
| Gümüş Balığı | %16 | %14,6 | %14,3 | %10,1 | %13,3 | %15,4 | %16 |
| Çapak | %7,9 | %7,3 | %11,2 | %14,4 | %8 | %7,7 | %7,9 |
| Sazan | %22,9 | %14,6 | %16,8 | %26,4 | %16 | %15,4 | %22,9 |
| Levrek | %19 | %18,8 | %20,1 | %12,9 | %20,5 | %19,8 | %19 |
| Turna | %8,5 | %6,7 | %9,7 | %6,7 | %7,9 | %8,4 | %8,5 |
| Yayın | %2,8 | %2,5 | %3,7 | %7,7 | %2,3 | %3,7 | %2,8 |

### Sazlık, şamandıra: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Kızılkanat | %22,4 | %38,9 | %26,9 | %25,3 | %35,5 | %31,7 | %22,4 |
| Gümüş Balığı | %14,6 | %15 | %14,8 | %10,8 | %13,6 | %15,3 | %14,6 |
| Sazan | %25 | %17,9 | %20,7 | %34,1 | %19,6 | %18,3 | %25 |
| Kadife | %26,4 | %16,5 | %23,2 | %19,9 | %18 | %21,8 | %26,4 |
| Levrek | %6,7 | %7,5 | %8,1 | %5,4 | %8,2 | %7,6 | %6,7 |
| Turna | %4,8 | %4,3 | %6,2 | %4,5 | %5,1 | %5,2 | %4,8 |

### Sazlık, dip: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Kızılkanat | %9 | %19,1 | %11,7 | %8,5 | %17 | %14,6 | %9 |
| Sazan | %33,5 | %29,3 | %30 | %38,4 | %31,4 | %28 | %33,5 |
| Kadife | %35,5 | %26,9 | %33,6 | %22,4 | %28,7 | %33,4 | %35,5 |
| Levrek | %1,8 | %2,4 | %2,3 | %1,2 | %2,6 | %2,3 | %1,8 |
| Turna | %1,3 | %1,4 | %1,8 | %1 | %1,6 | %1,6 | %1,3 |
| Aynalı Sazan | %15,5 | %16,7 | %15 | %19,2 | %14,9 | %16 | %15,5 |
| Kerevit | %3,4 | %4,2 | %5,6 | %9,3 | %3,7 | %4 | %3,4 |

### Nilüferli Koy, şamandıra: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Turna | %22,7 | %18 | %26,3 | %19,5 | %20,8 | %22,7 | %22,7 |
| Levrek | %26,9 | %26,5 | %28,7 | %19,7 | %28,4 | %27,9 | %26,9 |
| Sazan | %26,9 | %17,1 | %19,9 | %33,4 | %18,3 | %18 | %26,9 |
| Kızılkanat | %18,9 | %29,2 | %20,2 | %19,5 | %26 | %24,6 | %18,9 |
| Altın Sazan | %4,6 | %9,2 | %5 | %5,3 | %6,5 | %6,8 | %4,6 |
| Ay Turnası | — | — | — | %2,5 | — | — | — |

### Nilüferli Koy, spin: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Turna | %54,2 | %48,7 | %56,2 | %54 | %50,7 | %53,2 | %54,2 |
| Levrek | %45,8 | %51,3 | %43,8 | %39 | %49,3 | %46,8 | %45,8 |
| Ay Turnası | — | — | — | %7 | — | — | — |

### Kayalık Burun, şamandıra: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | %32,5 | %27,8 | %31 | %27,6 | %24,7 | %34,2 | %30,5 |
| Levrek | %30,3 | %32,5 | %28,9 | %19,4 | %34,6 | %28,5 | %28,5 |
| Sudak | %13 | %11,1 | %15,1 | %25,8 | %12,9 | %11,7 | %18,3 |
| Kızılkanat | %9 | %15,1 | %8,6 | %8,1 | %13,4 | %10,6 | %8,5 |
| Turna | %10,8 | %9,3 | %11,2 | %8,1 | %10,7 | %9,8 | %10,2 |
| Yayın | %4,3 | %4,2 | %5,2 | %11,1 | %3,7 | %5,1 | %4,1 |

### Kayalık Burun, spin: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | %24 | %22,2 | %22,3 | %18,8 | %18,6 | %26,6 | %21,1 |
| Levrek | %32 | %37,1 | %29,8 | %18,8 | %37,2 | %31,6 | %28,2 |
| Sudak | %27,5 | %25,4 | %31,2 | %50,2 | %27,6 | %26 | %36,2 |
| Turna | %16 | %14,8 | %16,1 | %11 | %16,1 | %15,2 | %14,1 |
| Yayın | %0,46 | %0,48 | %0,53 | %1,1 | %0,40 | %0,57 | %0,40 |

### Dere Ağzı, şamandıra: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | %37,6 | %33 | %36,3 | %36,5 | %29,5 | %39,4 | %37,6 |
| Turna | %27,2 | %23,8 | %28,4 | %23,1 | %27,7 | %24,4 | %27,2 |
| Levrek | %20,9 | %22,9 | %20,2 | %15,2 | %24,6 | %19,5 | %20,9 |
| Kızılkanat | %8,7 | %14,9 | %8,4 | %8,9 | %13,3 | %10,2 | %8,7 |
| Yayın | %5,6 | %5,5 | %6,7 | %16,2 | %4,9 | %6,6 | %5,6 |

### Dere Ağzı, sinek: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | %31,2 | %34,2 | %31,6 | %35,7 | %31,1 | %35,4 | %31,2 |
| Kızılkanat | %4,3 | %9,3 | %4,4 | %5,2 | %8,4 | %5,5 | %4,3 |
| Alabalık | %56,4 | %49,9 | %57 | %52,1 | %54,4 | %51,7 | %56,4 |
| Dere Alabalığı | %8,1 | %6,7 | %7 | %6,9 | %6 | %7,4 | %8,1 |

### Derin Orta, şamandıra: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Yayın | %17,1 | %18,5 | %20,2 | %30,2 | %15,6 | %23,1 | %16 |
| Sazan | %25,2 | %19,7 | %16,5 | %18,9 | %19,9 | %17,5 | %23,6 |
| Çapak | %16,6 | %18,7 | %20,9 | %19,5 | %18,9 | %16,6 | %15,6 |
| Sudak | %12,2 | %11,8 | %14,1 | %16,8 | %12,9 | %12,6 | %17,2 |
| Turna | %14 | %13,5 | %14,3 | %7,2 | %14,8 | %14,4 | %13,1 |
| Levrek | %13,4 | %16,2 | %12,7 | %5,9 | %16,4 | %14,4 | %12,6 |
| Mersin Balığı | %1,6 | %1,7 | %1,2 | %1,5 | %1,4 | %1,5 | %2 |
| Kocabaş | — | — | — | — | — | — | — |

Fırtınalı gecede (yağmurlu gece) Kocabaş: %2,2.

### Derin Orta, dip: vakte göre (açık hava) ve havaya göre (öğle)

| Tür | Sabah | Öğle | Akşam | Gece | Bulutlu | Yağmurlu | Sisli (sabah) |
|---|---|---|---|---|---|---|---|
| Yayın | %33 | %36,8 | %41,1 | %50,6 | %33,2 | %44,3 | %31,9 |
| Sazan | %32,5 | %26 | %22,4 | %21,1 | %28,1 | %22,4 | %31,4 |
| Çapak | %10,7 | %12,4 | %14,2 | %10,9 | %13,4 | %10,6 | %10,3 |
| Sudak | %4,7 | %4,7 | %5,8 | %5,6 | %5,5 | %4,8 | %6,9 |
| Turna | %3,6 | %3,6 | %3,9 | %1,6 | %4,2 | %3,7 | %3,5 |
| Levrek | %3,4 | %4,3 | %3,4 | %1,3 | %4,6 | %3,7 | %3,3 |
| Mersin Balığı | %3,1 | %3,3 | %2,5 | %2,6 | %3 | %2,9 | %3,9 |
| Aynalı Sazan | %9 | %8,9 | %6,7 | %6,3 | %8 | %7,7 | %8,7 |
| Kocabaş | — | — | — | — | — | — | — |

Fırtınalı gecede (yağmurlu gece) Kocabaş: %6,6.

## Göl sevgisi ve çöp

Göl sevgisi hiç azalmaz. Kaynakları: göle bırakılan balık (kademenin sevgisi: Nadirlikler tablosu), toplanan
çöp ve Dede'nin istekleri. Her seviye Nadir ve üstü kademelerin ağırlığını artırır (sonra oranlar yeniden
normalleştirilir; defterdeki oranlar bu payla). Göl de güzelleşir: daha çok çiçek ve nilüfer, daha berrak su,
3. seviyeden sonra gündüz kelebekler.

| Seviye | Toplam sevgi | Nadir+ ağırlığı |
|---|---|---|
| 1 | 0 | ×1 |
| 2 | 12 | ×1,04 |
| 3 | 30 | ×1,08 |
| 4 | 60 | ×1,12 |
| 5 | 110 | ×1,16 |
| 6 | 180 | ×1,2 |
| 7 | 270 | ×1,24 |
| 8 | 380 | ×1,28 |
| 9 | 520 | ×1,32 |
| 10 | 700 | ×1,36 |

**Çöp:** dipte tutulan balığın yanında %5, tuzakta kerevit başına %5 (içerik yenilenirken yeni kerevit
sayısıyla: boş tuzak dolunca %20). Ne çıkacağı önceden belli: balıkta gölgenin zarı, tuzakta içerik kurulurken.
Kovaya girmez, satılmaz; toplanınca göl sevgisi verir.

| Eşya | Pay | Göl sevgisi |
|---|---|---|
| Eski çizme | %35 | 3 |
| Teneke kutu | %35 | 3 |
| Plastik şişe | %25 | 3 |
| Paslı anahtar | %5 | 5 |

## Köy Gölü (oyunun gölü, `big_lake`)

- Aynı anda en çok 4 gölge; tutulan ya da kaçanın yerine birkaç saniyede yenisi doğar.
- Hiç balık tutmamış oyuncunun ilk balığı senaryoludur: Kızılkanat, dürtmesiz, kaçmaz.
- Göl bölgelere ayrılır: gölge balıkçının çevresinde doğar, türü doğduğu yerin bölgesinden gelir.
  Oranlar bölgenindir (Balık Defteri ve dükkân bulunulan bölgeninkini gösterir). Şans garantisi
  balıkçının bölgesinde doğar; sayaç yalnızca o bölgede gelebilen kademeler için ilerler.
- Aşağıdaki tablolar vakitten ve havadan bağımsızdır (koşulsuz). Yalnızca belli vakitte gelen tür
  (Ay Turnası, Kocabaş) kendi vaktindeki oranıyla yazılır (ör. "gece %2"). Vakte ve havaya göre
  oranlar: "Vakit ve hava" bölümü.

### İskele Koyu (`dock_cove`; başta açık)

#### Şamandıra

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kızılkanat | Rudd | Sıradan | 15–30 | 3–8 | 0,5 |  | %26 | %18,4 | %18,5 | %18,6 | %16,9 | %21,7 |
| Gümüş Balığı | Silverside | Sıradan | 8–18 | 2–6 | 0,4 |  | %14 | %19,9 | %10 | %10 | %9,1 | %11,7 |
| Çapak | Bream | Sıradan | 25–60 | 4–10 | 0,7 |  | %10 | %7,1 | %14,2 | %7,1 | %11,7 | %8,3 |
| Sazan | Carp | Güzel | 30–80 | 7–19 | 0,75 | ✓ | %20 | %14,2 | %25,6 | %42,9 | %39 | %16,7 |
| Levrek | Perch | Güzel | 20–45 | 7–19 | 0,75 |  | %18 | %31,9 | %23,1 | %12,9 | %11,7 | %15 |
| Turna | Pike | Nadir | 50–120 | 21–56 | 1,05 | ✓ | %8 | %5,7 | %5,7 | %5,7 | %5,2 | %16,7 |
| Yayın | Wels Catfish | Destansı | 100–250 | 72–192 | 1,5 | ✓ | %4 | %2,8 | %2,8 | %2,9 | %6,5 | %10 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %50 | %38 | %8 | %4 | 14,38 | 13,93 |
| Kurtçuk | 30 / 20 | %45,4 | %46,1 | %5,7 | %2,8 | 13,46 | 13,51 |
| Ekmek hamuru | 30 / 20 | %42,7 | %48,7 | %5,7 | %2,8 | 13,75 | 13,53 |
| Mısır | 40 / 20 | %35,7 | %55,7 | %5,7 | %2,9 | 14,6 | 14,4 |
| Boili | 60 / 10 | %37,7 | %50,6 | %5,2 | %6,5 | 19,31 | 17,12 |
| Karides | 100 / 10 | %41,7 | %31,7 | %16,7 | %10 | 26,32 | 21,85 |

#### Spin (rütbe 2)

Bir gölgenin o tür olma şansı, kuşanılan yapay yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kaşık | Döner kaşık | Silikon yem | Maket balık | Su üstü yemi | Altın kaşık |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Levrek | Perch | Güzel | 20–45 | 7–19 | 0,75 |  | %66,9 | %75,6 | %68,5 | %41,8 | %46,7 | %38,6 |
| Turna | Pike | Nadir | 50–120 | 21–56 | 1,05 | ✓ | %32 | %23,5 | %30,4 | %57,2 | %52,3 | %60 |
| Yayın | Wels Catfish | Destansı | 100–250 | 72–192 | 1,5 | ✓ | %1,1 | %0,84 | %1,1 | %0,93 | %1 | %1,4 |

Yapay yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Yapay yem | Fiyat (para) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Kaşık | başlangıç | %0 | %66,9 | %32 | %1,1 | 20,24 | 20,13 |
| Döner kaşık | 120 (rütbe 2) | %0 | %75,6 | %23,5 | %0,84 | 18,84 | 18,83 |
| Silikon yem | 300 (rütbe 3) | %0 | %68,5 | %30,4 | %1,1 | 19,83 | 19,78 |
| Maket balık | 700 (rütbe 5) | %0 | %41,8 | %57,2 | %0,93 | 27,89 | 26,5 |
| Su üstü yemi | 1000 (rütbe 6) | %0 | %46,7 | %52,3 | %1 | 26,02 | 24,85 |
| Altın kaşık | 2500 (rütbe 10) | %0 | %38,6 | %60 | %1,4 | 29,78 | 28,01 |

#### Dip (rütbe 4)

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kızılkanat | Rudd | Sıradan | 15–30 | 3–8 | 0,5 |  | %17,7 | %15,8 | %11,5 | %9,3 | %8 | %13,4 |
| Çapak | Bream | Sıradan | 25–60 | 4–10 | 0,7 |  | %11,4 | %10,1 | %14,7 | %6 | %9,3 | %8,6 |
| Sazan | Carp | Güzel | 30–80 | 7–19 | 0,75 | ✓ | %45,5 | %40,5 | %53 | %71,4 | %61,9 | %34,2 |
| Levrek | Perch | Güzel | 20–45 | 7–19 | 0,75 |  | %8,2 | %18,2 | %9,5 | %4,3 | %3,7 | %6,2 |
| Turna | Pike | Nadir | 50–120 | 21–56 | 1,05 | ✓ | %3,6 | %3,2 | %2,4 | %1,9 | %1,6 | %6,8 |
| Yayın | Wels Catfish | Destansı | 100–250 | 72–192 | 1,5 | ✓ | %13,6 | %12,1 | %8,8 | %7,1 | %15,5 | %30,8 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %29,1 | %53,6 | %3,6 | %13,6 | 25,24 | 20,86 |
| Kurtçuk | 30 / 20 | %25,9 | %58,7 | %3,2 | %12,1 | 24,08 | 20,25 |
| Ekmek hamuru | 30 / 20 | %26,2 | %62,6 | %2,4 | %8,8 | 20,75 | 18,02 |
| Mısır | 40 / 20 | %15,2 | %75,7 | %1,9 | %7,1 | 20,44 | 18,34 |
| Boili | 60 / 10 | %17,3 | %65,6 | %1,6 | %15,5 | 31,52 | 24,91 |
| Karides | 100 / 10 | %21,9 | %40,4 | %6,8 | %30,8 | 51,88 | 36,92 |

### Sazlık (`reeds`; başta açık)

Dede'nin önerisi: dip ("Sazlıkta dip dene evlat: balık iri ve değerli gelir!").

#### Şamandıra

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kızılkanat | Rudd | Sıradan | 15–30 | 3–8 | 0,5 |  | %28 | %22,5 | %22,4 | %15,5 | %18,9 | %26 |
| Gümüş Balığı | Silverside | Sıradan | 8–18 | 2–6 | 0,4 |  | %14 | %22,5 | %11,2 | %7,7 | %9,5 | %13 |
| Sazan | Carp | Güzel | 30–80 | 7–19 | 0,75 | ✓ | %24 | %19,3 | %34,6 | %39,8 | %48,6 | %22,3 |
| Kadife | Tench | Güzel | 25–55 | 8–22 | 0,7 | ✓ | %22 | %17,7 | %17,6 | %30,4 | %14,9 | %20,5 |
| Levrek | Perch | Güzel | 20–45 | 7–19 | 0,75 |  | %7 | %14,1 | %10,1 | %3,9 | %4,7 | %6,5 |
| Turna | Pike | Nadir | 50–120 | 21–56 | 1,05 | ✓ | %5 | %4 | %4 | %2,8 | %3,4 | %11,6 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %42 | %53 | %5 | 10,32 | 11,22 |
| Kurtçuk | 30 / 20 | %45 | %51 | %4 | 10,05 | 11,1 |
| Ekmek hamuru | 30 / 20 | %33,7 | %62,3 | %4 | 11,03 | 11,84 |
| Mısır | 40 / 20 | %23,2 | %74 | %2,8 | 12,85 | 13,12 |
| Boili | 60 / 10 | %28,4 | %68,2 | %3,4 | 11,89 | 12,63 |
| Karides | 100 / 10 | %39,1 | %49,3 | %11,6 | 12,56 | 13,14 |

#### Spin (rütbe 2)

Bir gölgenin o tür olma şansı, kuşanılan yapay yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kaşık | Döner kaşık | Silikon yem | Maket balık | Su üstü yemi | Altın kaşık |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Levrek | Perch | Güzel | 20–45 | 7–19 | 0,75 |  | %56,5 | %66,7 | %58,3 | %31,2 | %35,7 | %28,6 |
| Turna | Pike | Nadir | 50–120 | 21–56 | 1,05 | ✓ | %43,5 | %33,3 | %41,7 | %68,8 | %64,3 | %71,4 |

Yapay yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Yapay yem | Fiyat (para) | Sıradan | Güzel | Nadir | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|
| Kaşık | başlangıç | %0 | %56,5 | %43,5 | 21,6 | 21,64 |
| Döner kaşık | 120 (rütbe 2) | %0 | %66,7 | %33,3 | 20,05 | 20,14 |
| Silikon yem | 300 (rütbe 3) | %0 | %58,3 | %41,7 | 21,19 | 21,28 |
| Maket balık | 700 (rütbe 5) | %0 | %31,2 | %68,8 | 29,93 | 28,46 |
| Su üstü yemi | 1000 (rütbe 6) | %0 | %35,7 | %64,3 | 27,92 | 26,71 |
| Altın kaşık | 2500 (rütbe 10) | %0 | %28,6 | %71,4 | 31,35 | 29,72 |

#### Dip (rütbe 4)

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kızılkanat | Rudd | Sıradan | 15–30 | 3–8 | 0,5 |  | %11,5 | %11,2 | %9 | %5,5 | %7 | %11,3 |
| Sazan | Carp | Güzel | 30–80 | 7–19 | 0,75 | ✓ | %33 | %32 | %46,4 | %46,8 | %59,6 | %32,3 |
| Kadife | Tench | Güzel | 25–55 | 8–22 | 0,7 | ✓ | %30,2 | %29,4 | %23,6 | %35,8 | %18,2 | %29,6 |
| Levrek | Perch | Güzel | 20–45 | 7–19 | 0,75 |  | %1,9 | %4,7 | %2,7 | %0,91 | %1,2 | %1,9 |
| Turna | Pike | Nadir | 50–120 | 21–56 | 1,05 | ✓ | %1,4 | %1,3 | %1,1 | %0,65 | %0,83 | %3,4 |
| Aynalı Sazan | Mirror Carp | Nadir | 40–95 | 20–54 | 0,85 | ✓ | %16,5 | %16 | %12,9 | %7,8 | %9,9 | %16,2 |
| Kerevit | Crayfish | Sıradan | 6–14 | 6–16 | 0,3 |  | %5,5 | %5,3 | %4,3 | %2,6 | %3,3 | %5,4 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %17 | %65,1 | %17,9 | 15,38 | 15,43 |
| Kurtçuk | 30 / 20 | %16,6 | %66,1 | %17,4 | 15,36 | 15,43 |
| Ekmek hamuru | 30 / 20 | %13,3 | %72,7 | %14 | 15,06 | 15,19 |
| Mısır | 40 / 20 | %8,1 | %83,5 | %8,5 | 15,68 | 15,44 |
| Boili | 60 / 10 | %10,3 | %79 | %10,8 | 15,29 | 15,49 |
| Karides | 100 / 10 | %16,7 | %63,8 | %19,5 | 15,92 | 15,9 |

#### Kerevit tuzağı (rütbe 3)

Gerçek saatle 20 dakikada bir tuzağa bir tür girer, en çok 4 birikir; içindekiler tuzak kurulunca
belli olur. Tuzaktan gelen balık şans garantisi sayaçlarını ilerletmez.

| Tür | Nadirlik | Şans | Değer (para) | Ortalama değer |
|---|---|---|---|---|
| Kerevit | Sıradan | %100 | 6–16 | 9,93 |

### Nilüferli Koy (`lily_cove`; rütbe 3)

Balıklar ×1 değerli, iri gelir: boy yüzdeliği en az %10 (1★ %25,3, 2★ %30,1, 3★ %22,2, 4★ %15,3, 5★ %7,1). Tablolardaki boy, değer ve ortalama değer bölgenin.

Dede'nin önerisi: spin ("Nilüferlerde spin dene evlat: turna iri ve değerli gelir!").

#### Şamandıra

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Turna | Pike | Nadir | 57–120 | 25–56 | 1,05 | ✓ | %22 | %15,8 | %15,7 | %14,6 | %14 | %41,4 |
| Levrek | Perch | Güzel | 23–45 | 9–19 | 0,75 |  | %26 | %46,8 | %33,4 | %17,2 | %16,6 | %19,5 |
| Sazan | Carp | Güzel | 35–80 | 8–19 | 0,75 | ✓ | %24 | %17,3 | %30,9 | %47,7 | %45,9 | %18 |
| Kızılkanat | Rudd | Sıradan | 17–30 | 4–8 | 0,5 |  | %22 | %15,8 | %15,7 | %14,6 | %14 | %16,5 |
| Altın Sazan | Golden Carp | Destansı | 45–85 | 78–176 | 0,9 | ✓ | %6 | %4,3 | %4,3 | %6 | %9,6 | %4,5 |
| Ay Turnası | Moon Pike | Efsanevi | 95–140 | satılmaz (bırakılır) | 1,25 | ✓ | gece %2,5 | gece %2 | gece %1,8 | gece %1,5 | gece %1,4 | gece %2 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %22 | %50 | %22 | %6 | 22,39 | 20,61 |
| Kurtçuk | 30 / 20 | %15,8 | %64 | %15,8 | %4,3 | 20,3 | 19,19 |
| Ekmek hamuru | 30 / 20 | %15,7 | %64,3 | %15,7 | %4,3 | 20,09 | 19,11 |
| Mısır | 40 / 20 | %14,6 | %64,9 | %14,6 | %6 | 22,33 | 20,54 |
| Boili | 60 / 10 | %14 | %62,4 | %14 | %9,6 | 26,92 | 23,48 |
| Karides | 100 / 10 | %16,5 | %37,6 | %41,4 | %4,5 | 27,68 | 25,24 |

#### Spin (rütbe 2)

Bir gölgenin o tür olma şansı, kuşanılan yapay yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kaşık | Döner kaşık | Silikon yem | Maket balık | Su üstü yemi | Altın kaşık |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Turna | Pike | Nadir | 57–120 | 25–56 | 1,05 | ✓ | %47,7 | %37,2 | %45,8 | %72,3 | %68,1 | %74,8 |
| Levrek | Perch | Güzel | 23–45 | 9–19 | 0,75 |  | %52,3 | %62,8 | %54,2 | %27,7 | %31,9 | %25,2 |
| Ay Turnası | Moon Pike | Efsanevi | 95–140 | satılmaz (bırakılır) | 1,25 | ✓ | gece %6,3 | gece %5 | gece %6,1 | gece %4,3 | gece %4,9 | gece %3,9 |

Yapay yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Yapay yem | Fiyat (para) | Sıradan | Güzel | Nadir | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|
| Kaşık | başlangıç | %0 | %52,3 | %47,7 | 23,99 | 23,27 |
| Döner kaşık | 120 (rütbe 2) | %0 | %62,8 | %37,2 | 22,07 | 21,71 |
| Silikon yem | 300 (rütbe 3) | %0 | %54,2 | %45,8 | 23,55 | 22,89 |
| Maket balık | 700 (rütbe 5) | %0 | %27,7 | %72,3 | 32,37 | 30,29 |
| Su üstü yemi | 1000 (rütbe 6) | %0 | %31,9 | %68,1 | 30,42 | 28,99 |
| Altın kaşık | 2500 (rütbe 10) | %0 | %25,2 | %74,8 | 33,71 | 31,18 |

#### Dip (rütbe 4)

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Turna | Pike | Nadir | 57–120 | 25–56 | 1,05 | ✓ | %9,8 | %8,3 | %6,4 | %4,6 | %4,4 | %21,3 |
| Levrek | Perch | Güzel | 23–45 | 9–19 | 0,75 |  | %11,6 | %24,6 | %13,7 | %5,5 | %5,2 | %10,1 |
| Sazan | Carp | Güzel | 35–80 | 8–19 | 0,75 | ✓ | %53,3 | %45,5 | %63,2 | %75,5 | %71,9 | %46,5 |
| Kızılkanat | Rudd | Sıradan | 17–30 | 4–8 | 0,5 |  | %14,7 | %12,5 | %9,7 | %6,9 | %6,6 | %12,8 |
| Altın Sazan | Golden Carp | Destansı | 45–85 | 78–176 | 0,9 | ✓ | %10,7 | %9,1 | %7 | %7,5 | %12 | %9,3 |
| Ay Turnası | Moon Pike | Efsanevi | 95–140 | satılmaz (bırakılır) | 1,25 | ✓ | gece %0,98 | gece %0,88 | gece %0,62 | gece %0,42 | gece %0,40 | gece %0,88 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %14,7 | %64,9 | %9,8 | %10,7 | 24,77 | 21,82 |
| Kurtçuk | 30 / 20 | %12,5 | %70,1 | %8,3 | %9,1 | 23,32 | 20,9 |
| Ekmek hamuru | 30 / 20 | %9,7 | %76,9 | %6,4 | %7 | 21,22 | 19,62 |
| Mısır | 40 / 20 | %6,9 | %80,9 | %4,6 | %7,5 | 22,75 | 20,62 |
| Boili | 60 / 10 | %6,6 | %77 | %4,4 | %12 | 28,48 | 24,31 |
| Karides | 100 / 10 | %12,8 | %56,6 | %21,3 | %9,3 | 27,2 | 24,05 |

### Kayalık Burun (`rocky_point`; rütbe 5)

Balıklar ×1,1 değerli, iri gelir: boy yüzdeliği en az %20 (1★ %0, 2★ %48,3, 3★ %26,2, 4★ %17,4, 5★ %8). Tablolardaki boy, değer ve ortalama değer bölgenin.

Dede'nin önerisi: spin ("Kayalıkta spin dene evlat: sudak iri ve değerli gelir!").

#### Şamandıra

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 26–50 | 7–12 | 0,65 |  | %30 | %21,1 | %24,5 | %30 | %27,5 | %30,9 |
| Levrek | Perch | Güzel | 25–45 | 11–21 | 0,75 |  | %28 | %49,3 | %41,2 | %28 | %25,7 | %16 |
| Sudak | Zander | Nadir | 50–90 | 35–70 | 0,95 | ✓ | %16 | %11,3 | %13,1 | %16 | %14,7 | %22,9 |
| Kızılkanat | Rudd | Sıradan | 18–30 | 4–9 | 0,5 |  | %10 | %7 | %8,2 | %10 | %9,2 | %5,7 |
| Turna | Pike | Nadir | 64–120 | 31–62 | 1,05 | ✓ | %10 | %7 | %8,2 | %10 | %9,2 | %14,3 |
| Yayın | Wels Catfish | Destansı | 130–250 | 106–211 | 1,5 | ✓ | %6 | %4,2 | %4,9 | %6 | %13,8 | %10,3 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %40 | %28 | %26 | %6 | 28,2 | 21,45 |
| Kurtçuk | 30 / 20 | %28,2 | %49,3 | %18,3 | %4,2 | 24,85 | 19,79 |
| Ekmek hamuru | 30 / 20 | %32,7 | %41,2 | %21,2 | %4,9 | 26,01 | 20,31 |
| Mısır | 40 / 20 | %40 | %28 | %26 | %6 | 28,2 | 21,45 |
| Boili | 60 / 10 | %36,7 | %25,7 | %23,9 | %13,8 | 39,96 | 27,62 |
| Karides | 100 / 10 | %36,6 | %16 | %37,1 | %10,3 | 41,53 | 28,98 |

#### Spin (rütbe 2)

Bir gölgenin o tür olma şansı, kuşanılan yapay yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kaşık | Döner kaşık | Silikon yem | Maket balık | Su üstü yemi | Altın kaşık |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 26–50 | 7–12 | 0,65 |  | %20,2 | %24,7 | %14,5 | %16,4 | %35 | %14,1 |
| Levrek | Perch | Güzel | 25–45 | 11–21 | 0,75 |  | %35 | %41,1 | %27 | %21,8 | %21,2 | %18,8 |
| Sudak | Zander | Nadir | 50–90 | 35–70 | 0,95 | ✓ | %30,8 | %23,5 | %48,5 | %37,4 | %24,2 | %43 |
| Turna | Pike | Nadir | 64–120 | 31–62 | 1,05 | ✓ | %13,5 | %10,3 | %9,6 | %24 | %19,1 | %23,5 |
| Yayın | Wels Catfish | Destansı | 130–250 | 106–211 | 1,5 | ✓ | %0,58 | %0,44 | %0,41 | %0,47 | %0,45 | %0,64 |

Yapay yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Yapay yem | Fiyat (para) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Kaşık | başlangıç | %20,2 | %35 | %44,2 | %0,58 | 28,47 | 22,92 |
| Döner kaşık | 120 (rütbe 2) | %24,7 | %41,1 | %33,8 | %0,44 | 25,09 | 20,45 |
| Silikon yem | 300 (rütbe 3) | %14,5 | %27 | %58,1 | %0,41 | 35,46 | 26,98 |
| Maket balık | 700 (rütbe 5) | %16,4 | %21,8 | %61,4 | %0,47 | 35,16 | 27,42 |
| Su üstü yemi | 1000 (rütbe 6) | %35 | %21,2 | %43,3 | %0,45 | 27,43 | 21,8 |
| Altın kaşık | 2500 (rütbe 10) | %14,1 | %18,8 | %66,5 | %0,64 | 38,34 | 29,28 |

#### Dip (rütbe 4)

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 26–50 | 7–12 | 0,65 |  | %34,6 | %29 | %31,3 | %34,6 | %26,4 | %32,3 |
| Levrek | Perch | Güzel | 25–45 | 11–21 | 0,75 |  | %12,9 | %27 | %21,1 | %12,9 | %9,8 | %6,7 |
| Sudak | Zander | Nadir | 50–90 | 35–70 | 0,95 | ✓ | %11,1 | %9,3 | %10 | %11,1 | %8,4 | %14,4 |
| Kızılkanat | Rudd | Sıradan | 18–30 | 4–9 | 0,5 |  | %6,9 | %5,8 | %6,3 | %6,9 | %5,3 | %3,6 |
| Turna | Pike | Nadir | 64–120 | 31–62 | 1,05 | ✓ | %4,6 | %3,9 | %4,2 | %4,6 | %3,5 | %6 |
| Yayın | Wels Catfish | Destansı | 130–250 | 106–211 | 1,5 | ✓ | %20,7 | %17,4 | %18,8 | %20,7 | %39,5 | %32,3 |
| Kerevit | Crayfish | Sıradan | 8–14 | 10–18 | 0,3 |  | %9,2 | %7,7 | %8,4 | %9,2 | %7 | %4,8 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %50,7 | %12,9 | %15,7 | %20,7 | 44,22 | 29,23 |
| Kurtçuk | 30 / 20 | %42,5 | %27 | %13,1 | %17,4 | 39,78 | 27,06 |
| Ekmek hamuru | 30 / 20 | %45,9 | %21,1 | %14,2 | %18,8 | 41,6 | 27,92 |
| Mısır | 40 / 20 | %50,7 | %12,9 | %15,7 | %20,7 | 44,22 | 29,23 |
| Boili | 60 / 10 | %38,7 | %9,8 | %12 | %39,5 | 74,21 | 45,12 |
| Karides | 100 / 10 | %40,7 | %6,7 | %20,3 | %32,3 | 68,83 | 42,7 |

#### Kerevit tuzağı (rütbe 3)

Gerçek saatle 20 dakikada bir tuzağa bir tür girer, en çok 4 birikir; içindekiler tuzak kurulunca
belli olur. Tuzaktan gelen balık şans garantisi sayaçlarını ilerletmez.

| Tür | Nadirlik | Şans | Değer (para) | Ortalama değer |
|---|---|---|---|---|
| Kerevit | Sıradan | %100 | 10–18 | 12,52 |

### Dere Ağzı (`stream_mouth`; rütbe 7)

Balıklar ×1,25 değerli, iri gelir: boy yüzdeliği en az %30 (1★ %0, 2★ %38,1, 3★ %32,3, 4★ %20,3, 5★ %9,2). Tablolardaki boy, değer ve ortalama değer bölgenin.

Dede'nin önerisi: sinek ("Burada sinek dene evlat: alabalık iri ve değerli gelir!").

#### Şamandıra

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 29–50 | 8–14 | 0,65 |  | %36 | %27,7 | %31 | %36 | %32,1 | %35,3 |
| Turna | Pike | Nadir | 71–120 | 40–70 | 1,05 | ✓ | %26 | %20 | %22,4 | %26 | %23,2 | %35,4 |
| Levrek | Perch | Güzel | 28–45 | 14–24 | 0,75 |  | %20 | %38,5 | %31 | %20 | %17,9 | %10,9 |
| Kızılkanat | Rudd | Sıradan | 20–30 | 6–10 | 0,5 |  | %10 | %7,7 | %8,6 | %10 | %8,9 | %5,4 |
| Yayın | Wels Catfish | Destansı | 145–250 | 135–240 | 1,5 | ✓ | %8 | %6,2 | %6,9 | %8 | %17,9 | %13,1 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %46 | %20 | %26 | %8 | 35,37 | 23,07 |
| Kurtçuk | 30 / 20 | %35,4 | %38,5 | %20 | %6,2 | 31,79 | 21,69 |
| Ekmek hamuru | 30 / 20 | %39,7 | %31 | %22,4 | %6,9 | 33,12 | 22,08 |
| Mısır | 40 / 20 | %46 | %20 | %26 | %8 | 35,37 | 23,07 |
| Boili | 60 / 10 | %41,1 | %17,9 | %23,2 | %17,9 | 52,99 | 31,62 |
| Karides | 100 / 10 | %40,7 | %10,9 | %35,4 | %13,1 | 51,17 | 31,67 |

#### Spin (rütbe 2)

Bir gölgenin o tür olma şansı, kuşanılan yapay yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kaşık | Döner kaşık | Silikon yem | Maket balık | Su üstü yemi | Altın kaşık |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 29–50 | 8–14 | 0,65 |  | %23,3 | %29,4 | %22,9 | %17,3 | %34,4 | %16 |
| Turna | Pike | Nadir | 71–120 | 40–70 | 1,05 | ✓ | %33,7 | %26,5 | %33,1 | %55 | %40,6 | %57,9 |
| Levrek | Perch | Güzel | 28–45 | 14–24 | 0,75 |  | %24,1 | %29,2 | %25,5 | %13,7 | %12,4 | %12,7 |
| Yayın | Wels Catfish | Destansı | 145–250 | 135–240 | 1,5 | ✓ | %0,74 | %0,58 | %0,73 | %0,55 | %0,50 | %0,81 |
| Alabalık | Trout | Nadir | 36–60 | 34–60 | 0,65 |  | %16,7 | %13,1 | %16,4 | %12,4 | %11,2 | %11,5 |
| Dere Alabalığı | Brook Trout | Destansı | 49–80 | 80–140 | 0,8 | ✓ | %1,5 | %1,2 | %1,5 | %1,1 | %0,99 | %1 |

Yapay yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Yapay yem | Fiyat (para) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Kaşık | başlangıç | %23,3 | %24,1 | %50,4 | %2,2 | 34,03 | 25,91 |
| Döner kaşık | 120 (rütbe 2) | %29,4 | %29,2 | %39,7 | %1,8 | 30,08 | 22,94 |
| Silikon yem | 300 (rütbe 3) | %22,9 | %25,5 | %49,5 | %2,2 | 33,73 | 25,7 |
| Maket balık | 700 (rütbe 5) | %17,3 | %13,7 | %67,3 | %1,6 | 41,67 | 30,87 |
| Su üstü yemi | 1000 (rütbe 6) | %34,4 | %12,4 | %51,8 | %1,5 | 34,4 | 25,42 |
| Altın kaşık | 2500 (rütbe 10) | %16 | %12,7 | %69,4 | %1,8 | 43,52 | 32,23 |

#### Dip (rütbe 4)

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 29–50 | 8–14 | 0,65 |  | %42,7 | %37,3 | %39,6 | %42,7 | %29,9 | %36,7 |
| Turna | Pike | Nadir | 71–120 | 40–70 | 1,05 | ✓ | %12,3 | %10,8 | %11,5 | %12,3 | %8,6 | %14,7 |
| Levrek | Perch | Güzel | 28–45 | 14–24 | 0,75 |  | %9,5 | %20,7 | %15,9 | %9,5 | %6,6 | %4,5 |
| Kızılkanat | Rudd | Sıradan | 20–30 | 6–10 | 0,5 |  | %7,1 | %6,2 | %6,6 | %7,1 | %5 | %3,4 |
| Yayın | Wels Catfish | Destansı | 145–250 | 135–240 | 1,5 | ✓ | %28,4 | %24,9 | %26,4 | %28,4 | %49,8 | %40,7 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %49,8 | %9,5 | %12,3 | %28,4 | 62,9 | 35,12 |
| Kurtçuk | 30 / 20 | %43,6 | %20,7 | %10,8 | %24,9 | 57,54 | 32,88 |
| Ekmek hamuru | 30 / 20 | %46,3 | %15,9 | %11,5 | %26,4 | 59,81 | 33,77 |
| Mısır | 40 / 20 | %49,8 | %9,5 | %12,3 | %28,4 | 62,9 | 35,12 |
| Boili | 60 / 10 | %34,9 | %6,6 | %8,6 | %49,8 | 103,84 | 55,37 |
| Karides | 100 / 10 | %40 | %4,5 | %14,7 | %40,7 | 92,58 | 49,69 |

#### Sinek (rütbe 7)

Bir gölgenin o tür olma şansı, kuşanılan sineğe göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kuru sinek | Nimf | Streamer |
|---|---|---|---|---|---|---|---|---|---|
| Tatlısu Kefali | Chub | Sıradan | 29–50 | 8–14 | 0,65 |  | %29,5 | %28,7 | %27,4 |
| Kızılkanat | Rudd | Sıradan | 20–30 | 6–10 | 0,5 |  | %4,9 | %3,2 | %4,6 |
| Alabalık | Trout | Nadir | 36–60 | 34–60 | 0,65 |  | %59 | %63,8 | %54,7 |
| Dere Alabalığı | Brook Trout | Destansı | 49–80 | 80–140 | 0,8 | ✓ | %6,6 | %4,3 | %13,4 |

Sineğe göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Sinek | Fiyat (para) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Kuru sinek | başlangıç | %34,4 | %0 | %59 | %6,6 | 36,07 | 30,26 |
| Nimf | 300 (rütbe 7) | %31,9 | %0 | %63,8 | %4,3 | 37,3 | 30,84 |
| Streamer | 900 (rütbe 8) | %31,9 | %0 | %54,7 | %13,4 | 41,82 | 35,31 |

### Derin Orta (`deep_water`; rütbe 9, yalnızca sandalla)

Balıklar ×1,4 değerli, iri gelir: boy yüzdeliği en az %40 (1★ %0, 2★ %21, 3★ %43,8, 4★ %24,4, 5★ %10,8). Tablolardaki boy, değer ve ortalama değer bölgenin.

Dede'nin önerisi: dip ("Derinde dip dene evlat: yayın iri ve değerli gelir!").

#### Şamandıra

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Yayın | Wels Catfish | Destansı | 160–250 | 168–269 | 1,5 | ✓ | %22 | %18,8 | %15,3 | %15,7 | %29,2 | %36,1 |
| Sazan | Carp | Güzel | 50–80 | 17–27 | 0,75 | ✓ | %20 | %17,1 | %25 | %42,9 | %31,9 | %10,9 |
| Çapak | Bream | Sıradan | 39–60 | 8–14 | 0,7 |  | %19 | %16,2 | %26,4 | %13,6 | %18,2 | %10,4 |
| Sudak | Zander | Nadir | 60–90 | 56–90 | 0,95 | ✓ | %14 | %11,9 | %9,7 | %10 | %7,4 | %19,1 |
| Turna | Pike | Nadir | 78–120 | 49–78 | 1,05 | ✓ | %12 | %10,2 | %8,3 | %8,6 | %6,4 | %16,4 |
| Levrek | Perch | Güzel | 30–45 | 17–27 | 0,75 |  | %11,5 | %24,5 | %14,4 | %8,2 | %6,1 | %6,3 |
| Mersin Balığı | Sturgeon | Efsanevi | 148–220 | satılmaz (bırakılır) | 1,75 | ✓ | %1,5 | %1,3 | %1 | %1,1 | %0,80 | %0,82 |
| Kocabaş | Old Bighead | Efsanevi | 272–320 | satılmaz (bırakılır) | 2,1 | ✓ | fırtınalı gece %2,2 | fırtınalı gece %2 | fırtınalı gece %1,6 | fırtınalı gece %1,6 | fırtınalı gece %1,1 | fırtınalı gece %1 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Efsanevi | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %19 | %31,5 | %26 | %22 | %1,5 | 70,82 | 40,42 |
| Kurtçuk | 30 / 20 | %16,2 | %41,6 | %22,2 | %18,8 | %1,3 | 63,79 | 36,98 |
| Ekmek hamuru | 30 / 20 | %26,4 | %39,3 | %18 | %15,3 | %1 | 54,55 | 32,09 |
| Mısır | 40 / 20 | %13,6 | %51,1 | %18,6 | %15,7 | %1,1 | 57,3 | 33,77 |
| Boili | 60 / 10 | %18,2 | %38 | %13,8 | %29,2 | %0,80 | 83,92 | 43,82 |
| Karides | 100 / 10 | %10,4 | %17,2 | %35,5 | %36,1 | %0,82 | 110,49 | 56,09 |

#### Spin (rütbe 2)

Bir gölgenin o tür olma şansı, kuşanılan yapay yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kaşık | Döner kaşık | Silikon yem | Maket balık | Su üstü yemi | Altın kaşık |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Yayın | Wels Catfish | Destansı | 160–250 | 168–269 | 1,5 | ✓ | %3,6 | %3,1 | %2,3 | %2,4 | %3,1 | %3,1 |
| Sudak | Zander | Nadir | 60–90 | 56–90 | 0,95 | ✓ | %45,2 | %40 | %63,7 | %45,3 | %38,9 | %49,5 |
| Turna | Pike | Nadir | 78–120 | 49–78 | 1,05 | ✓ | %27,1 | %24 | %17,4 | %39,9 | %42 | %37,2 |
| Levrek | Perch | Güzel | 30–45 | 17–27 | 0,75 |  | %24,1 | %32,9 | %16,6 | %12,4 | %16 | %10,2 |

Yapay yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Yapay yem | Fiyat (para) | Sıradan | Güzel | Nadir | Destansı | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|
| Kaşık | başlangıç | %0 | %24,1 | %72,3 | %3,6 | 59,75 | 34,96 |
| Döner kaşık | 120 (rütbe 2) | %0 | %32,9 | %64 | %3,1 | 55,54 | 32,99 |
| Silikon yem | 300 (rütbe 3) | %0 | %16,6 | %81,1 | %2,3 | 64,86 | 37,26 |
| Maket balık | 700 (rütbe 5) | %0 | %12,4 | %85,2 | %2,4 | 64,68 | 38,39 |
| Su üstü yemi | 1000 (rütbe 6) | %0 | %16 | %81 | %3,1 | 62,62 | 37,3 |
| Altın kaşık | 2500 (rütbe 10) | %0 | %10,2 | %86,7 | %3,1 | 68,26 | 39,83 |

#### Dip (rütbe 4)

Bir gölgenin o tür olma şansı, kuşanılan yeme göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Solucan | Kurtçuk | Ekmek hamuru | Mısır | Boili | Karides |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Yayın | Wels Catfish | Destansı | 160–250 | 168–269 | 1,5 | ✓ | %41,4 | %39,7 | %30,8 | %27,6 | %46,7 | %63,6 |
| Sazan | Carp | Güzel | 50–80 | 17–27 | 0,75 | ✓ | %25,1 | %24,1 | %33,6 | %50,1 | %33,9 | %12,9 |
| Çapak | Bream | Sıradan | 39–60 | 8–14 | 0,7 |  | %11,9 | %11,4 | %17,8 | %7,9 | %9,7 | %6,1 |
| Sudak | Zander | Nadir | 60–90 | 56–90 | 0,95 | ✓ | %5,3 | %5,1 | %3,9 | %3,5 | %2,4 | %6,8 |
| Turna | Pike | Nadir | 78–120 | 49–78 | 1,05 | ✓ | %3 | %2,9 | %2,2 | %2 | %1,4 | %3,9 |
| Levrek | Perch | Güzel | 30–45 | 17–27 | 0,75 |  | %2,9 | %6,9 | %3,9 | %1,9 | %1,3 | %1,5 |
| Mersin Balığı | Sturgeon | Efsanevi | 148–220 | satılmaz (bırakılır) | 1,75 | ✓ | %2,8 | %2,7 | %2,1 | %1,9 | %1,3 | %1,4 |
| Aynalı Sazan | Mirror Carp | Nadir | 62–95 | 48–76 | 0,85 | ✓ | %7,5 | %7,2 | %5,6 | %5 | %3,4 | %3,9 |
| Kocabaş | Old Bighead | Efsanevi | 272–320 | satılmaz (bırakılır) | 2,1 | ✓ | fırtınalı gece %6,6 | fırtınalı gece %6,5 | fırtınalı gece %5,4 | fırtınalı gece %5 | fırtınalı gece %3 | fırtınalı gece %3 |

Yeme göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı (yem bedeli düşülmeden):

| Yem | Fiyat (para / paket) | Sıradan | Güzel | Nadir | Destansı | Efsanevi | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|---|
| Solucan | bedava, sınırsız | %11,9 | %28 | %15,8 | %41,4 | %2,8 | 102,56 | 56,75 |
| Kurtçuk | 30 / 20 | %11,4 | %31 | %15,2 | %39,7 | %2,7 | 99,26 | 55,1 |
| Ekmek hamuru | 30 / 20 | %17,8 | %37,5 | %11,8 | %30,8 | %2,1 | 81,11 | 45,82 |
| Mısır | 40 / 20 | %7,9 | %52,1 | %10,5 | %27,6 | %1,9 | 76,13 | 43,51 |
| Boili | 60 / 10 | %9,7 | %35,2 | %7,1 | %46,7 | %1,3 | 116,48 | 58,63 |
| Karides | 100 / 10 | %6,1 | %14,3 | %14,5 | %63,6 | %1,4 | 156,75 | 75,83 |

## Buz Gölü (Destekçi Paketi, `ice_lake`; rütbe 5)

- Donmuş dağ gölü: yalnızca buz tekniğiyle (delik aç, jig'i oynat) avlanılır. Bütün göl tek bölge.
- Şans garantisi ayrı sayılır (kayıtta `ice_pity`): buzdaki av ana gölün sayacını ilerletmez, ana göldeki
  av buzunkini. Buzda (ya da buzun türünü) bırakmak göl sevgisi vermez: göl sevgisi ana gölün.
- Buz türleri akvaryuma, Dede'nin isteklerine ve kıyafetlerin tür sayısına girmez: paket ana gölde avantaj
  vermez. Buzun kazancı ana gölü geçmez (docs/gdd.md §10.10).

Bir gölgenin o tür olma şansı, kuşanılan jig'e göre:

| Tür | English | Nadirlik | Boy (cm) | Değer (para) | Gölge (m) | İri | Kurşun jig | Balans yemi | Işıltılı jig |
|---|---|---|---|---|---|---|---|---|---|
| Ripus | Vendace | Sıradan | 14–28 | 4–11 | 0,5 |  | %60,2 | %41,8 | %45,3 |
| Kutup Alabalığı | Arctic Char | Güzel | 25–50 | 10–26 | 0,7 |  | %23,1 | %41,8 | %22,6 |
| Gelincik Balığı | Burbot | Nadir | 30–70 | 20–54 | 0,85 | ✓ | %11,1 | %10 | %23,9 |
| Göl Alası | Lake Trout | Destansı | 50–95 | 48–128 | 1 | ✓ | %4,6 | %5,4 | %7,2 |
| Kristal Balık | Crystal Fish | Efsanevi | 35–55 | satılmaz (bırakılır) | 0,8 | ✓ | %0,93 | %0,84 | %0,91 |

Jig'e göre nadirlik oranları ve balık başına ortalama değer ile rütbe puanı:

| Jig | Fiyat (para) | Sıradan | Güzel | Nadir | Destansı | Efsanevi | Ortalama değer | Ortalama puan |
|---|---|---|---|---|---|---|---|---|
| Kurşun jig | başlangıç | %60,2 | %23,1 | %11,1 | %4,6 | %0,93 | 15,19 | 16 |
| Balans yemi | 400 (rütbe 5) | %41,8 | %41,8 | %10 | %5,4 | %0,84 | 17,74 | 17,71 |
| Işıltılı jig | 1500 (rütbe 8) | %45,3 | %22,6 | %23,9 | %7,2 | %0,91 | 21,65 | 22,05 |

**Ak Sakal** (White Beard, Efsanevi; 125–140 cm): buzun canavarı. Yalnızca en iyi buz takımıyla (Usta buz kamışı, Işıltılı jig, Usta makarası, Usta florokarbon) gelir: her atışta
%35 şansla belirir, iki kez dalar (dalarken bırak), kaçarsa 20 sn sonra zarsız döner. Ödülü 2500 para;
satılmaz, hep buzun altına bırakılır. Ana gölün altı canavarına ("Canavarlar n/6") ve finale sayılmaz.

