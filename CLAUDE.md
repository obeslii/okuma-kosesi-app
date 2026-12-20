# CLAUDE.md — Okuma Köşesi

Bu dosya, projede çalışacak Claude oturumları için kalıcı hafızadır. Kod yazmaya
başlamadan önce oku; burada yazılı kararları gerekçesiz değiştirme. Bir tuzağa
düştüğünde gerekçesiyle buraya ekle.

Ortak kurallar: `D:\Claude\Eren_Claude\_standart\GELISTIRME_STANDARDI.md` — bu dosya
yalnız o standarttan **farklı** veya bu projeye **özgü** olanı yazar.

**Proje:** `okuma_kosesi` — 1–4. sınıf için her gün bir resimli hikâye (aynı hikâye dört sınıf sürümünde). Flutter 3.47.8.
**Konum:** `D:\Claude\Eren_Claude\OkumaKosesi\app` (içerik kaynağı bir üst klasörde: `metinler\`, `gorseller\`, `araclar\`)
**Depo:** henüz yok (yerel git) — `github.com/obeslii/okuma-kosesi-app` (private) açılacak
**Paket adı / Bundle ID:** `com.kapimacerasi.okuma_kosesi` (kalıcı, değiştirilemez)
**Sürüm:** 0.1.0 · geliştirme

---

## 1. Ürün ilkeleri

- Ücretsiz, reklamsız, çevrimdışı, veri toplamaz; Android izni yok. İlerleme yalnız cihazda (`shared_preferences`).
- Resimli Klasikler'den **ayrı** uygulama.
- İçerik 1–4. sınıf; aynı hikâyenin sınıfa göre sürümleri. 1. sınıfta **hece yöntemi yok** (okulda kalktı); iri yazı, kısa cümle.
- Sayfa = bir resim + o resme ait paragraflar. Resim henüz üretilmediyse "Resim hazırlanıyor" kartı (uygulama eksik resimle de çalışır).
- **Katlanabilir telefonlar birinci sınıf hedef** (bkz. §2 düzen).
- Seslendirme sonra: önceden üretilmiş ses + kelime zamanlaması (1. sınıfta "birlikte oku", 2–4'te okuduktan sonra dinle). Şimdilik "Dinle" düğmesi "yakında" der.

## 2. Mimari

**Durum yönetimi:** `ChangeNotifier` (`Profil`) + `InheritedWidget` (`Kapsam`); paket yok.
**Bağımlılıklar:** `shared_preferences` (ilerleme). Ağ erişimi getiren paket yasak.

### Dosya haritası

- `lib/veri/modeller.dart` — `Katalog`, `GunOzeti`, `Hikaye`, `Blok` (`ResimBlogu`/`ParagrafBlogu`), `Hikaye.sayfalar()`
- `lib/veri/depo.dart` — `assets/icerik/katalog.json` + `sinifN.json` okur
- `lib/durum/profil.dart` — sınıf, yazı çarpanı, okunanlar (`sinif-gun`), kaldığı sayfa, okuma günleri, seri
- `lib/duzen/katlanabilir.dart` — `duzenBul()` ve `IkiBolme`
- `lib/ekranlar/` — `sinif_secimi`, `ana_sayfa` (kitaplık), `okuma`, `takvim`

### Katlanabilir düzen (`duzenBul`)

- `MediaQuery.displayFeatures` içindeki `hinge`/`fold` okunur.
- **Dikey çizgi** (açık Galaxy Fold/Pixel Fold iç ekranı, Surface Duo) → `kitap`: resim solda, metin sağda; bölmeler çizginin tam iki yanında (`IkiBolme`), içerik çizginin üstüne gelmez.
- **Yatay çizgi + yarım açık** (masa duruşu, Flip/Fold yatay) → `masa`: resim üst yarıda, metin ve düğmeler alt yarıda.
- Çizgi yoksa: genişlik ≥ 840 ya da (≥ 600 ve yatay) → `kitap`; değilse `tek`.
- Düzen değişince (cihaz açıldı/kapandı) okunan sayfa korunur: `PageController` düzen türü değişince `_sayfa` ile yeniden kurulur. Testi: `katlanabilir_test.dart`.
- Manifest `configChanges` Flutter varsayılanı (screenSize|smallestScreenSize|screenLayout…) — etkinlik yeniden başlamaz.

### İçerik hattı

`python3 araclar/icerik_derle.py` (OkumaKosesi klasöründen; cihaz VM'inde PIL var):
`metinler/haftaN-sinifG.md` → `app/assets/icerik/{katalog,sinif1..4}.json`; `gorseller/haftaN/*.png` → `app/assets/gorsel/<ad>.webp` (1024 px, WebP q66 ≈ 130 KB).
Eksik resimler `araclar/eksik_gorseller.txt`. JSON'lar elle düzenlenmez.

## 3. Android / yayın

- Henüz imza yok (debug). `android/gradle.properties`: `kotlin.incremental=false` (Windows köprüsü, §14).

## 5. Bu projede öğrenilen çalışma pratikleri

- Testte sahte `AssetBundle`, `AssetManifest.bin` için boş StandardMessageCodec haritası döndürmeli; yoksa `Image.asset` `errorBuilder`'a düşmeden hata fırlatır.
- `Material`'a `shape` ile birlikte `borderRadius` verilmez (assert).
- Ekran görüntüsü testi (`--tags screenshot`) her testte yeni `PlatformAssetBundle` kullanır; `rootBundle` önbelleği önceki testin sahte saat bölgesinde takılıyor.
