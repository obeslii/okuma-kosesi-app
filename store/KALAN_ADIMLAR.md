# Okuma Köşesi — mağaza durumu ve kalan adımlar

**Durum (20.12.2026):** Kod mağazaya hazır (OK-005): arama, kaydetme, ebeveyn bölümü (çarpma kapısı), simge, imza ayarı, Codemagic/CI, gizlilik sayfası, mağaza metinleri ve ekran görüntüleri depoda. Aşağıdakiler hesaplara giriş gerektirdiği için Okan'da.

Dosyalar: `store/magaza_metinleri.md`, `store/inceleme_notu.md`, `store/goruntu/` (iphone/ipad/android × 6), `store/play-simge-512.png`, `site/index.html`.

## 0. Hazırlık (bir kez)
- [ ] Simge seçimi (A–G). Seçilince: `tool/simge/simge_uret.py` içinde `SECILI` → çalıştır → `--denetle`.
- [ ] Upload keystore: `keytool -genkey -v -keystore okuma_kosesi_upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
      → `android/key.properties` (depoya girmez) + yedeği `_KEYSTORE_YEDEK/okuma_kosesi/` ve parola yöneticisi.
- [ ] Özel GitHub deposu `okuma-kosesi-app` → push. GitHub Pages yalnız `site/` için (veya ayrı herkese açık depo); URL: gizlilik politikası adresi.

## Google Play (mob.app.dev.61@gmail.com)
- [ ] Uygulama oluştur: ad "Okuma Köşesi: Günlük Hikâye", Türkçe, uygulama, ücretsiz. Paket: `com.kapimacerasi.okumakosesi`
- [ ] Mağaza listelemesi: `magaza_metinleri.md`; 512 simge; öne çıkan görsel `play-one-cikan-1024x500.png` (seçilen simgeyle yeniden üretilecek); telefon görüntüleri `goruntu/android_*`, 7"/10" tablet için `goruntu/ipad_*`
- [ ] Gizlilik politikası URL'si
- [ ] İçerik derecelendirmesi (IARC) — `inceleme_notu.md`
- [ ] Hedef kitle: 6–8 ve 9–12 → Aileler politikası; reklam yok
- [ ] Veri güvenliği: "Veri toplanmıyor / paylaşılmıyor"
- [ ] Uygulama erişimi: kısıtlama yok
- [ ] İlk AAB elle iç teste (`flutter build appbundle --release`, upload keystore ile) — sonrası Codemagic
- [ ] Servis hesabı → Codemagic `google_play` grubu
- [ ] Kapalı test: ≥ 12 testçi, 14 gün kesintisiz → üretim erişimi başvurusu

## App Store (okan.besli@gmail.com, takım 6JFJSPKZ64)
- [ ] Identifiers: Bundle ID `com.kapimacerasi.okumakosesi`
- [ ] Yeni uygulama: ad "Okuma Köşesi: Günlük Hikâye" (başkası almışsa "Okuma Köşesi – 1-4. Sınıf"), birincil dil Türkçe, SKU `okumakosesi-tr-001`
- [ ] Apple ID numarası → `codemagic.yaml` içindeki `<<APPLE_ID>>` (APP_STORE_APPLE_ID)
- [ ] App Information: alt başlık, kategori Education, **Made for Kids: 6–8**, yaş derecelendirmesi anketi (hepsi "yok"; Parental Controls: Hayır)
- [ ] Fiyat: ücretsiz, tüm ülkeler
- [ ] App Privacy → "Data Not Collected" → Publish
- [ ] DSA tüccar beyanı (hesapta varsa tamam)
- [ ] Ekran görüntüleri: `goruntu/iphone_*` (6,9") ve `goruntu/ipad_*` (13")
- [ ] Codemagic: depo bağla, `matematik_macerasi_app_store` entegrasyonu, `v1.0.0` etiketi → TestFlight
- [ ] Derlemeyi sürüme bağla, Review Notes'a `inceleme_notu.md` metni → Add for Review

## Ret riskine karşı yapılanlar
- Yalnız içerik okuma değil: arama, kaydetme, okuma takvimi/serisi, kaldığın yerden devam, yazı boyu, sınıfa göre metin (4.2 Minimum Functionality)
- Ebeveyn bölümü çarpma kapısının arkasında; dış bağlantı, reklam, analitik, satın alma yok (1.3 Kids, Families)
- İzin yok, ağ yok, `ITSAppUsesNonExemptEncryption=false`, iOS simgeleri alfasız, targetSdk 36, minSdk 24
- Tüm metinler kamu malı masalların özgün yeniden anlatımı, görseller uygulamaya özel üretildi
