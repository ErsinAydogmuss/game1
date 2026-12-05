# Instagram Reels: videolar ve paylaşım metinleri (Aralık 2026)

Oyun yayında. Bu altı video oyunu tanıtmak için kurgulandı. Her biri bir merak cümlesiyle açılıyor ve aynı son kartla
bitiyor: "GOOGLE PLAY VE APP STORE'DA · ŞİMDİ YAYINDA! · ÜCRETSİZ İNDİR!". Bütün görüntüler oyunun içinden; botun
oynadığı kaydı `tools/reels_ad.py` keser. Kayıt ve kurgu `CLAUDE.md`'nin Reels bölümünde (`--reels-set=v10`), kesimler
`tools/reels_edl.json`'da (`p1_sir` … `p5_yuva`, `tanitim`).

Her video için üç dosya var:

- `olta_reels_<ad>.mp4`: müzikli (oyunun sesleri, ortam sesi ve kendi müziğimiz). Doğrudan paylaşılabilir.
- `olta_reels_<ad>_muziksiz.mp4`: yalnızca oyunun sesleri. Instagram'ın popüler bir şarkısını eklemek istersen bunu yükle
  (popüler ses keşfete düşmeyi kolaylaştırır). Şarkının sesini kısık tut ki oyunun sesleri (şapırtı, makara) duyulsun.
- `olta_reels_<ad>_kapak.jpg`: kapak. Paylaşırken "Kapağı düzenle" → "Film rulosundan ekle" ile seç. Profil
  ızgarasında 3:4 kırpılır; yazı ortada olduğu için kesilmez.

## Paylaşım sırası ve zamanı

1. `tanitim`: "Yayında!" duyurusu. Paylaştıktan sonra profilde **sabitle** (üç nokta → Profile sabitle).
2. `p1_sir`: en güçlü merak kancası.
3. `p2_altin`: kısa ve tatmin edici bir av (16 sn); tekrar izlenmeye en yatkın olan.
4. `p3_canavar`: yeni özellik, bölge canavarları.
5. `p5_yuva`: rahat, sevimli taraf (Tekir, akvaryum, kıyafet, fotoğraf).
6. `p4_gece`: gece ve fırtınanın efsaneleri.

- Haftada 2–3 video yeter; her gün paylaşmak bir öncekinin erişimini kesebilir.
- Saat: akşam 19.00–21.30 arası (Türkiye saati) en çok izlenen dilim.
- İlk bir saat önemli: gelen yorumlara hemen cevap ver (Instagram etkileşimi böyle ölçüyor). Her metnin sonunda bir
  soru var; yorumu kolaylaştırır.
- Biyografide mağaza bağlantısı olsun (Instagram açıklamada bağlantıya izin vermiyor). İki mağaza için tek bağlantı
  gerekirse Instagram'ın "Bağlantı ekle" alanına ikisini ayrı ayrı ekleyebilirsin.
- Hashtag'leri metnin sonuna koy (5–8 tane yeter; fazlası işe yaramıyor). Aynı listeyi her videoda tekrarlama; aşağıdaki
  listeler biraz farklı.
- Konum ekleme, müzik eklediysen sanatçıyı etiketleme gibi şeyler isteğe bağlı.

## 1. Tanıtım (`olta_reels_tanitim.mp4`, ~49 sn)

> Olta: Gölün Sırrı yayında! 🎣
>
> Dede'nin göl köyünde bir yaz… 4 teknik, 6 bölge, 19 balık türü. Gece ve fırtınanın efsaneleri, her bölgenin canavarı,
> Tekir, akvaryumun ve gölün derinlerinde bekleyen bir sır.
>
> Her yaşa hitap eden, rahat bir balıkçılık macerası. Google Play ve App Store'da ücretsiz, bağlantı profilde!
>
> İlk tuttuğun balık ne olacak? Yorumlara yaz 👇
>
> #oltagölünsırrı #olta #balıktutma #mobiloyun #indieoyun #türkoyunu #cozygame #yenioyun

## 2. Gölün sırrı (`olta_reels_p1_sir.mp4`, ~25 sn)

> Dede onu ömründe yalnızca bir kez gördü… 🌫️
>
> Sazlıkta bir şişe buluyorsun. İçinde yıllar önce yazılmış bir mektup var. Mektuplar seni dört parçalık bir haritaya,
> haritadaki X de sisli bir gecede gölün en derin yerine götürüyor. Orada seni Gölün Bekçisi bekliyor.
>
> Sence Bekçi kimin için yüzeye çıkıyor? 👇
>
> 🎣 Olta: Gölün Sırrı, Google Play ve App Store'da ücretsiz. Bağlantı profilde.
>
> #oltagölünsırrı #gizem #balıktutma #mobiloyun #indieoyun #hikayeoyunu #cozygame

## 3. Parlayan gölge (`olta_reels_p2_altin.mp4`, ~17 sn)

> Bu gölge neden parlıyor? ✨
>
> Olta'da balığı sudaki gölgesinden tanırsın; parlayan gölge nadir bir balık demek. Şamandıra oynarken sabret, dalınca
> VUR, çırpınınca bırak. Yoksa misina kopar!
>
> Destansı altın sazanı ilk denemede tutabilir miydin? 🐟
>
> 🎣 Olta: Gölün Sırrı, ücretsiz. Bağlantı profilde.
>
> #oltagölünsırrı #balıkavı #sazan #balıktutma #mobiloyun #indieoyun #oyun

## 4. Bölge canavarı (`olta_reels_p3_canavar.mp4`, ~22 sn)

> İskelenin altında çocuk boyunda bir sazan yaşıyor… 👑
>
> Gölün her bölgesinin bir canavarı var ve hiçbiri kolay pes etmiyor. Dalınca bırak, yükselince çek. Onu yenmek için
> o bölgenin tekniği ve en iyi takım şart.
>
> 6 bölge, 6 canavar. Kaçını yenebilirsin? 💪
>
> 🎣 Olta: Gölün Sırrı, Google Play ve App Store'da ücretsiz. Bağlantı profilde.
>
> #oltagölünsırrı #balıkçılık #boss #mobiloyun #indieoyun #türkoyunu #balıktutma

## 5. Yuva (`olta_reels_p5_yuva.mp4`, ~25 sn)

> Balık tutmanın en huzurlu hâli 🐱
>
> Dede ve Nine'nin göl köyünde bir yaz. Tekir'i sev, akvaryumunu kur, balıkçını giydir, en güzel avının fotoğrafını çek.
> Acele yok, ceza yok; sen ve göl.
>
> Ama derinlerde bir sır var… 👀
>
> Bu oyunu kime oynatırdın? Etiketle!
>
> 🎣 Olta: Gölün Sırrı, ücretsiz. Bağlantı profilde.
>
> #oltagölünsırrı #cozygame #rahatlatıcıoyun #kedi #mobiloyun #indieoyun #balıktutma

## 6. Gece (`olta_reels_p4_gece.mp4`, ~25 sn)

> Güneş batınca göl değişiyor… 🌙
>
> Olta'da günün her saati başka. Gece karanlıkta parlayan bir gölge belirir: Ay Turnası. Fırtına kopunca da dipten
> Kocabaş yükselir. İkisi de yalnızca kendi vaktinde çıkar.
>
> Sen hangisini tutardın: Ay Turnası mı, Kocabaş mı? 🌧️⚡
>
> 🎣 Olta: Gölün Sırrı, Google Play ve App Store'da ücretsiz. Bağlantı profilde.
>
> #oltagölünsırrı #gecebalıkçılığı #balıktutma #mobiloyun #indieoyun #cozygame #fırtına

## Yorumlara hazır cevaplar

- "Hangi telefonda çalışıyor?" → "iPhone ve Android'de var, ikisinde de ücretsiz 🎣 Bağlantı profilde."
- "İnternetsiz oynanır mı?" → Cevap vermeden önce telefonda dene (uçak modunda aç, balık tut).
- "Parayla mı?" → "Ücretsiz. Reklam izlemek her zaman senin seçimin, parayla şans satılmıyor."
- "Bekçi tutuluyor mu?" → "Söylemeyelim, sürpriz kalsın 😄 Mektupları topla, haritayı tamamla."
