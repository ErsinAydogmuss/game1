# Oyuncu istatistikleri (1.2.2): Supabase kurulumu ve okunması

Ersin'in kararı (9 Aralık 2026): Kazı'daki gibi. Oyun her oyuncu için Supabase'te **tek satırlık** bir istatistik tutar
ve birkaç dakikada bir günceller. Bu, CLAUDE.md'nin eski "kendi analitiğimiz yok" kuralının yerine geçer.

- Satırı oyuncunun rastgele numarası tanır: oyunun ilk açılışta ürettiği `player_id`, 128 bit.
- İsim, e-posta, telefon numarası, reklam kimliği ve konum gönderilmez.
- Oyuncu Ayarlar → **Gizlilik** kartındaki **Oyun istatistikleri** satırından kapatabilir. Aynı satırda oyuncu numarasının
  ilk 8 hanesi yazar.
- İlk "Reklamlar hakkında" kartında da aynı satır var (KVKK aydınlatması).
- Oyuncu satırı görmeden rapor gitmez: yeni oyuncu ilk "Reklamlar hakkında" kartında görür; kartı eski sürümde
  görmüş oyuncuya 1.2.2'de bir kez yalnızca istatistik için aynı kart (ANLADIM'lı) açılır.
- Kapalıyken sayaçlar da işlemez: yeniden açınca kapalı geçen süre gitmez.
- Gizlilik politikasının 4a. maddesi bunu anlatır.

**Proje:** Olta, Kazı'nın Supabase projesine (`kazi`, Frankfurt) yazar; Ersin'in seçimi. Kendi tablosu `public.olta_players`,
tek işlevi `report_olta`, görünümleri `reports.olta_oyuncular` ve `reports.olta_ozet`. Kazı'nın tablosuna dokunmaz. Açık
anahtar Kazı'nınkiyle aynıdır.

## Satırda ne var

- **Oyun:** açılış sayısı, toplam oyun dakikası; platform (Android / iOS), sürüm, dil; ilk açılış ve son görülme zamanı.
- **Reklam:**
  - izlenen ödüllü reklamlar ve gösterilen geçiş reklamları,
  - Destekçi Paketi (satın alınan ürünler).
- **İlerleme:**
  - rütbe, para, tutulan balık,
  - defterdeki türler (ana göl ve Buz Gölü ayrı),
  - bölge canavarları (n/6) ve Ak Sakal,
  - göl sevgisi, biten istekler, göle bırakılanlar.
- **Gölün Sırrı:** mektuplar, harita parçaları, altın hamur, Gölün Bekçisi, bitiş filmi.
- **Nerede:**
  - şu anki göl (Buz Gölü'ne giren görünür),
  - elindeki teknik ve kamışı alınmış teknikler,
  - gidilen bölgeler,
  - balıkçı (kız / oğlan).

## Nasıl çalışıyor

- **Oyunun tarafı:**
  - `scripts/autoload/stats.gd` (`Stats`) gönderir.
  - `scripts/core/stats_rules.gd` (`StatsRules`, saf) raporu kurar. İlerlemeyi kayıttan türetir (`progress`); ayrı sayaç
    yok.
  - Ayar `data/stats.json`.
  - Sayaçlar (açılış, süre, reklam) kaydın ayarlarında, `"player_stats"` anahtarında. Kaydın `"stats"`i oyunun kendi
    sayaçlarıdır.
- **Sunucunun tarafı:** `tools/supabase/olta_stats.sql`.
- **Gönderim zamanı:**
  - açılıştan 20 sn sonra, oynarken 5 dakikada bir, oyun arka plana geçince;
  - rütbe, göl, mektup, harita parçası, Bekçi ya da yeni tür değişince ve satın alınca (iki rapor arası en az 30 sn).
- **İnternet yoksa** sonra gönderilir: sayaçlar telefonda birikir, sunucu yalnızca büyüyeni yazar. Para son rapordaki
  gibi olur (harcanınca azalır).
- **Kayıt sıfırlanınca** (geliştirme düğmesi) oyuncu numarası, sayaçlar ve kapalılık yeni kayda geçer
  (`StatsRules.carry`).
- **Deneme ve botlar:** geliştirme sürümünün (Mac'te F5, debug derleme) satırları "deneme" işaretli. Botta ve ekransız
  çalışmada hiç gönderilmez. `ads` botu deneme kipinde (`Stats.use_fake`) satırı ve kapatmayı denetler.
- **Rapora yeni alan eklemek:**
  - `StatsRules.FIELDS`, `report` ve testi,
  - SQL'in tablosu, işlevi ve görünümü (`test_stats_rules` SQL'in her alanı okuduğuna bakar),
  - gizlilik politikası 4a (TR ve EN),
  - Veri güvenliği ve App Privacy (aşağıda §5).

## 1. Supabase'te kurulum (bir kez)

Proje zaten var (Kazı). Yalnızca Olta'nın SQL'i çalıştırılır:

1. supabase.com → `kazi` projesi → **SQL Editor** → New query.
2. Depodaki `tools/supabase/olta_stats.sql`'in tamamını yapıştır → **Run**. "Success" görmelisin.
3. SQL'i yeniden çalıştırmak güvenli: tablo ve veriler kalır.
4. Sonda "pg_cron yok" notu çıkarsa: **Integrations → Cron** → Enable, sonra SQL'i bir kez daha çalıştır. Bu iş, 24 ay
   açılmayan oyuncuları her gece 03:27'de siler. İşin adı `olta-eski-oyuncular`; Kazı'nınki `kazi-eski-oyuncular`.
5. **Secret key**'e (`sb_secret_...`, eskiden "service_role") ve veritabanı parolasına dokunma. Onları hiçbir yere yazma,
   Claude'a verme. Oyunun içinde yalnızca publishable key var.

SQL, Mac'teki yerel PostgreSQL'de (`anon` rolüyle) denendi:
- rapor yazılır, bozuk rapor sessizce atlanır;
- geç gelen eski rapor sayaçları küçültmez;
- `anon` tabloyu ve görünümleri okuyamaz.

## 2. Çalıştığını görmek

1. Oyunu Mac'te pencereyle aç (F5 ya da `godot --path .`), 20-30 saniye bekle.
2. Supabase → **Table Editor** → üstten şema **reports** → **olta_oyuncular**.
3. Bir satır görmelisin; Mac'ten açtıysan "deneme" sütunu `true` olur.
4. Komut satırından deneme (adres ve anahtar `data/stats.json`'dan). Rapor 204 dönmeli; tabloyu okumak 401 ya da 404
   dönmeli:

```bash
URL=$(python3 -c "import json;print(json.load(open('data/stats.json'))['url'])"); KEY=$(python3 -c "import json;print(json.load(open('data/stats.json'))['key'])")
curl -s -o /dev/null -w "%{http_code}\n" -X POST "$URL/rest/v1/rpc/report_olta" -H "apikey: $KEY" -H "Content-Type: application/json" -d '{"p":{"id":"00000000-0000-4000-8000-000000000000","platform":"test","debug":true}}'
curl -s -o /dev/null -w "%{http_code}\n" "$URL/rest/v1/olta_players?select=*" -H "apikey: $KEY"
```

Denemenin satırı SQL Editor'de silinir:
`delete from public.olta_players where id = '00000000-0000-4000-8000-000000000000';`

## 3. Tabloyu okumak

- **reports.olta_oyuncular** (Türkçe sütunlar, en son görülen en üstte):
  - oyuncu, ilk_acilis, son_gorulme, platform, surum, acilis, dakika;
  - odullu_reklam, gecis_reklami, toplam_reklam;
  - rutbe, para, tutulan, tur, buz_tur, canavar, ak_sakal;
  - mektup, harita_parcasi, altin_hamur, bekci, bitis;
  - gol_sevgisi, istek, birakilan, gol, teknik, teknikler, bolgeler, balikci;
  - destekci (satın alımlar oyunun iç adıyla gelir: `supporter`), dil, deneme.
- **reports.olta_ozet** (deneme satırları hariç):
  - oyuncu sayısı, son 24 saatte ve son 7 günde görülenler;
  - ortalama dakika ve rütbe, toplam reklam;
  - destekçi, Buz Gölü'ne giren, altı canavarı tutan, Bekçi'yi tutan;
  - Android ve iPhone.
- Ham tablo **public.olta_players**'ta.

**Hazır sorgular** (SQL Editor'e yapıştır, Run):

```sql
-- Oyuncular hangi rütbede bırakıyor
select rutbe, count(*) as oyuncu from reports.olta_oyuncular where not deneme group by 1 order by 1;

-- Gölün Sırrı'nda nereye kadar geliyorlar
select mektup, count(*) from reports.olta_oyuncular where not deneme group by 1 order by 1;

-- Hangi teknikler açılmış (oyuncu sayısı)
select t as teknik, count(*) from reports.olta_oyuncular, unnest(teknikler) t where not deneme group by 1 order by 2 desc;

-- Destekçilerle ötekilerin ortalama dakikası, rütbesi ve reklamı
select destekci, count(*), round(avg(dakika), 1) as ort_dakika, round(avg(rutbe), 1) as ort_rutbe,
  round(avg(toplam_reklam), 1) as ort_reklam
from reports.olta_oyuncular where not deneme group by 1;

-- Bir günlük yeni oyuncular
select date(ilk_acilis) as gun, count(*) from reports.olta_oyuncular where not deneme group by 1 order by 1 desc;
```

## 4. Oyuncu verisinin silinmesini isterse

Oyuncu Ayarlar → Gizlilik → Oyun istatistikleri satırındaki numarayı (8 hane, ör. `65E6856C`) e-postayla gönderir. SQL
Editor'de:

```sql
delete from public.olta_players where id::text like lower('65E6856C') || '%';
```

Gizlilik politikası "en geç 30 gün içinde" diyor. Oyuncu istatistiği açık bırakırsa sonraki rapor satırı aynı numarayla
yeniden açar: cevapta "silindi; yeniden gönderilmesin istersen Ayarlar → Gizlilik → Oyun istatistikleri'ni kapat" yaz
(politikanın 9. maddesi de bunu söyler).

## 5. Yayından önce

- **Gizlilik politikası:**
  - `docs/gizlilik-sayfasi/index.html` güncellendi (yeni 4a. madde; 2., 3., 5., 6., 9. maddeler; yürürlük 10 Aralık 2026).
  - Dosya `olta-gizlilik` deposuna kopyalanır; sürüm mağazaya çıkmadan önce yayında olmalı.
- **Google Play → Uygulama içeriği → Veri güvenliği** (AdMob ve satın alma beyanına eklenir):

| Veri türü | Toplanıyor | Paylaşılıyor | İsteğe bağlı mı | Amaç |
|---|---|---|---|---|
| Uygulama etkinliği → Uygulama etkileşimleri (oyun süresi, rütbe, türler, izlenen reklam sayısı) | Evet | Evet (yalnızca AdMob'un kendi topladığı; bizimki paylaşılmaz) | Bizim istatistiğimiz evet (Ayarlar'dan kapatılır); AdMob'unki hayır | Analiz (ve AdMob için Reklam, Dolandırıcılığı önleme) |
| Finansal bilgiler → Satın alma geçmişi (yalnızca Destekçi Paketi'nin alındığı) | Evet | Hayır | Bizim istatistiğimiz evet | Uygulama işlevleri, Analiz |
| Cihaz veya diğer kimlikler (oyunun ürettiği rastgele oyuncu numarası; AdMob'un reklam kimliği) | Evet | Evet (yalnızca AdMob'unki) | Bizimki evet | Analiz (ve AdMob için Reklam) |

  - Veriler aktarılırken şifreleniyor: **Evet**.
  - Kullanıcı verinin silinmesini isteyebilir mi: **Evet**. Oyuncu numarasıyla e-posta; silme yukarıdaki §4.
- **App Store Connect → App Privacy** (mevcut beyana eklenir):
  - **Kullanım verileri → Ürün etkileşimi:** zaten var (AdMob). Amaca **Analiz** eklenir; bizim tarafımız kullanıcıya
    bağlı değil.
  - **Satın alımlar → Satın alma geçmişi:** zaten var (1.1.0); amaca **Analiz** eklenir; kullanıcıya bağlı değil; izleme
    için değil.
  - **Tanımlayıcılar → Kullanıcı kimliği:** oyunun ürettiği rastgele oyuncu numarası; Analiz; kullanıcıya bağlı değil
    (isim, hesap ya da iletişim bilgisiyle eşleşmiyor); izleme için değil.
  - İzleme izni (ATT) penceresi bu istatistik için gerekmez: reklam kimliği kullanılmıyor, veri başka şirketlerin
    verisiyle birleştirilmiyor.
- **Mağaza notu:** 1.2.2'nin notunda istatistik satırı (`docs/magaza/magaza-metinleri.md`).

## 6. Ücretsiz planın sınırları

- **Veritabanı:** 500 MB, Kazı ile ortak. Satır başına ~1 KB; yüz binlerce oyuncuya yeter.
- **Uyku:** bir hafta hiç istek gelmezse proje uykuya geçer; iki oyun oynandıkça uyumaz.
- **Tek yazma yolu:** tabloya yalnızca `report_olta` işleviyle yazılır.
  - Sayılar ve listeler sınırlanır: bozuk ya da aşırı büyük rapor atlanır ya da kırpılır.
  - Açık anahtarı bilen biri sahte satır ekleyebilir. Bu bir oyun istatistiği için kabul edilebilir: şüpheli satırlar
    (çok yüksek sayılar) sorguda ayıklanır.
