# Mac'teki Claude için görev: Buz Gölü görsellerini Gemini'de ürettir (Parti 6)

> **Durum (8 Aralık 2026): bitti.** İki sayfa geldi (`bea1a45`), bulut oturumu kesip oyuna bağladı: sürüm 1.2.1.
> Sıradaki iş `docs/magaza/mac-yayin-gorevi.md` "Şimdiki durum" (1.2.1). Bu görevi yeniden yapma.

Ersin bu dosyayı sana verdiyse, Chrome'la (Claude in Chrome) Gemini'de iki görsel ürettir ve oyunun deposuna yükle.
Görsellerin promptları ve kesilen adları `docs/gorsel-istekleri.md` "Parti 6 — Buz Gölü" bölümünde. Görselleri oyuna
bulut oturumu bağlar; sen yalnızca üretip yüklersin.

**Önce:** 1.2.0'ın yayın görevi (`docs/magaza/mac-yayin-gorevi.md`) sürüyorsa önce onu bitir. Bu iş ona dokunmaz.

## 0. Hazırlık

```bash
cd <game1 klonu>
git fetch origin claude/festive-shannon-yycmwu && git checkout claude/festive-shannon-yycmwu && git pull --ff-only
grep -n "Parti 6 — Buz Gölü" docs/gorsel-istekleri.md   # bölüm var mı
```

Stil resimleri (Gemini'ye eklenecek), klonda:

| Sayfa | Eklenecek resimler |
|---|---|
| ikisi de | `docs/img/stil_sayfasi.jpg` |
| `gear_ice` | `assets/icons/gear/rod_spin_light.png`, `assets/icons/gear/lure_spoon.png` |
| `ice_icons` | `assets/icons/ui/tech_fly.png`, `assets/icons/zones/zone_reeds.png` |

## 1. Gemini'de üret (her sayfa için ayrı sohbet)

1. Chrome'da yeni sekmede `gemini.google.com`'u aç. Ersin'in hesabı açık olmalı; giriş ekranı çıkarsa dur ve
   Ersin'e sor (parolayı sen yazma).
2. Yeni sohbet. Görsel üretimi seçiliyse (ör. "Görsel oluştur" / görüntü aracı) onu kullan.
3. Stil resimlerini ekle (ataç ya da "+" → dosya yükle). Chrome'dan dosya ekleyemiyorsan Ersin'den yalnızca bu adımı
   yapmasını iste: hangi üç resmi ekleyeceğini yaz, eklediğini söyleyince devam et.
4. `docs/gorsel-istekleri.md`'deki promptu **olduğu gibi** yapıştır ve gönder.
5. Sonucu denetle:
   - 3 sütun × 2 satır, 6 ayrı nesne, birbirine değmiyor;
   - arka plan düz macenta (#FF00FF), dama deseni yok;
   - yazı, harf, sayı yok;
   - yatay (geniş) resim;
   - nesneler promptun sırasıyla (soldan sağa, üst sıra sonra alt sıra) ve tarife uyuyor (ör. 1. sayfada üç kamışın
     renkleri: açık mavi, beyaz-kırmızı, siyah-altın).
6. Bir şey yanlışsa aynı sohbette düzelttir, gerekirse iki üç deneme:
   - "Same image, but no text, 3 columns and 2 rows, wide landscape"
   - "Make the background solid flat magenta #FF00FF"
   - "Keep everything the same, only redraw the <nesne>"
7. Beğendiğin resmi tam boyutta indir (indirme düğmesi; önizlemenin ekran görüntüsünü alma).

Gemini görsel üretmeyi reddederse ya da günlük sınır dolduysa dur ve Ersin'e söyle; başka siteye geçme.

## 2. Depoya koy

İndirilen dosyaları şu adlarla kopyala (uzantı indirilenin uzantısı: png, jpg ya da webp):

```bash
cp ~/Downloads/<gear indirilen> assets/incoming/gear_ice.png
cp ~/Downloads/<icons indirilen> assets/incoming/ice_icons.png
file assets/incoming/gear_ice.* assets/incoming/ice_icons.*   # gerçekten resim mi, boyu yatay mı
git add assets/incoming/gear_ice.* assets/incoming/ice_icons.*
git commit -m "Parti 6 görselleri (Buz Gölü, Gemini): gear_ice, ice_icons"
git push origin claude/festive-shannon-yycmwu
```

Push reddedilirse `git pull --no-rebase` sonra yine push; zorla push (`--force`) yapma.

## 3. Ersin'e bildir

Ersin'e iki resmi göster ve şunu yazmasını söyle: bulut oturumuna "görselleri yükledim". Oradaki Claude keser, oyuna
bağlar ve 1.2.1'i hazırlar.
