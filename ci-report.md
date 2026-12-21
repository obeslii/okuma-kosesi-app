# CI Raporu

- Commit: `599284f358ac5868b87a9689f8eb32384ea2f42f`
- Dal: `main`
- Koşum: 3 (50803283901)
- Zaman (UTC): 2026-12-21 12:44:27
- Flutter: 3.47.8

## Özet

| Adım | Sonuç |
| --- | --- |
| pub get | BAŞARILI |
| analyze | BAŞARILI |
| test | BAŞARILI |

## Commit mesajı

```
OK-010: Codemagic Android tetigi android-v* (iOS v* ile ayri)

```

## flutter pub get

```
Resolving dependencies...
Downloading packages...
  flutter_lints 5.0.0 (6.0.0 available)
  jni 1.2.1 (1.3.0 available)
  jni_util 1.0.0 (1.0.1 available)
  lints 5.1.1 (6.1.0 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  meta 1.18.3 (1.19.0 available)
  path_provider_linux 2.2.2 (2.2.3 available)
  path_provider_windows 2.3.0 (2.3.1 available)
  shared_preferences_foundation 2.5.7 (2.6.2 available)
  test_api 0.7.12 (0.7.16 available)
  vector_math 2.4.0 (2.4.4 available)
Got dependencies!
11 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```

## flutter analyze

```
Resolving dependencies...
Downloading packages...
  flutter_lints 5.0.0 (6.0.0 available)
  jni 1.2.1 (1.3.0 available)
  jni_util 1.0.0 (1.0.1 available)
  lints 5.1.1 (6.1.0 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  meta 1.18.3 (1.19.0 available)
  path_provider_linux 2.2.2 (2.2.3 available)
  path_provider_windows 2.3.0 (2.3.1 available)
  shared_preferences_foundation 2.5.7 (2.6.2 available)
  test_api 0.7.12 (0.7.16 available)
  vector_math 2.4.0 (2.4.4 available)
Got dependencies!
11 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
Analyzing okuma-kosesi-app...                                   
No issues found! (ran in 5.8s)
```

## flutter test

```
Resolving dependencies...
Downloading packages...
  flutter_lints 5.0.0 (6.0.0 available)
  jni 1.2.1 (1.3.0 available)
  jni_util 1.0.0 (1.0.1 available)
  lints 5.1.1 (6.1.0 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  meta 1.18.3 (1.19.0 available)
  path_provider_linux 2.2.2 (2.2.3 available)
  path_provider_windows 2.3.0 (2.3.1 available)
  shared_preferences_foundation 2.5.7 (2.6.2 available)
  test_api 0.7.12 (0.7.16 available)
  vector_math 2.4.0 (2.4.4 available)
Got dependencies!
11 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
00:00 +0: loading /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart
00:00 +0: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/magaza_kilit_test.dart: Android: paket adı, minSdk ≥ 24, hedef API 36, release imzası anahtardan
00:00 +1: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/magaza_kilit_test.dart: Android: ana manifestte hiçbir izin yok (internet dahil)
00:00 +2: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/magaza_kilit_test.dart: iOS: Bundle ID Android ile aynı, iOS 15 alt sınırı her yapılandırmada, şifreleme beyanı
00:00 +3: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/magaza_kilit_test.dart: iOS simgelerinde alfa kanalı yok (App Store reddi)
00:00 +4: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/magaza_kilit_test.dart: sürüm 1.0.0 ve bağımlılık yalnız shared_preferences
00:00 +5: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: arama biçimi Türkçe küçük harf ve şapkasız, uzunluk korunur
00:00 +6: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: alıntı kelime sınırında kesilir
00:00 +7: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: depo başlıkta ve metinde arar, başlık önce gelir
00:00 +8: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: kaydetme aç/kapa; en son kaydedilen başta; sıfırlama hepsini siler
00:00 +9: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: okurken kaydedilen hikâye Kaydettiklerim’de görünür; arama hikâyeyi bulur
00:00 +10: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: okurken kaydedilen hikâye Kaydettiklerim’de görünür; arama hikâyeyi bulur
00:00 +11: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: okurken kaydedilen hikâye Kaydettiklerim’de görünür; arama hikâyeyi bulur
00:00 +12: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/arama_kayit_test.dart: okurken kaydedilen hikâye Kaydettiklerim’de görünür; arama hikâyeyi bulur
00:01 +13: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: ilk açılışta sınıf seçilir, kitaplık açılır
00:01 +14: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: ilk açılışta sınıf seçilir, kitaplık açılır
00:01 +15: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +16: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +17: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +18: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +19: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +20: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +21: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/duman_test.dart: hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir
00:02 +22: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: duzenBul telefon dikey: tek
00:02 +23: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: duzenBul tablet ya da yatay telefon: kitap
00:02 +24: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: duzenBul açık katlanabilir, dikey katlama çizgisi: kitap ve ayıraç
00:02 +25: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: duzenBul dikey menteşe (Surface Duo gibi): kitap
00:02 +26: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: duzenBul yarım açık yatay katlama (masa duruşu): masa
00:02 +27: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: duzenBul düz açık yatay katlama masa sayılmaz
00:02 +28: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: açık katlanabilirde resim ve metin katlama çizgisinin iki yanında
00:03 +29: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: masa duruşunda resim üstte, metin katlamanın altında
00:03 +30: /home/runner/work/okuma-kosesi-app/okuma-kosesi-app/test/katlanabilir_test.dart: katlanabilir açılınca okunan sayfa korunur
00:03 +31: All tests passed!
```
