// Mağaza ekran görüntüleri (_standart §11): gerçek içerikle, aynı örnek kayıttan.
// Yalnız elle: flutter test --tags screenshot --update-goldens test/magaza_goruntusu_test.dart
// Çıktı: store/goruntu/<cihaz>_<n>.png (iPhone 6.9" 1320x2868, iPad 13" 2064x2752, Android 1080x1920 (Play: en çok 2:1))
@Tags(['screenshot'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/ekranlar/ana_sayfa.dart';
import 'package:okuma_kosesi/ekranlar/arama.dart';
import 'package:okuma_kosesi/ekranlar/kaydedilenler.dart';
import 'package:okuma_kosesi/ekranlar/okuma.dart';
import 'package:okuma_kosesi/ekranlar/sinif_secimi.dart';

import 'ekran_goruntusu_test.dart' show ciz, resimleriYukle, yaziTipleri;

void main() {
  setUpAll(yaziTipleri);

  // (ad, mantıksal boyut, piksel oranı)
  const cihazlar = [
    ('iphone', Size(440, 956), 3.0),
    ('ipad', Size(1032, 1376), 2.0),
    ('android', Size(411.43, 731.43), 2.625),
  ];

  for (final (ad, boyut, oran) in cihazlar) {
    Future<void> goruntu(WidgetTester t, Widget ekran, String dosya, {Future<void> Function()? sonra}) async {
      await ciz(t, boyut, const [], ekran, oran: oran);
      if (sonra != null) await sonra();
      await resimleriYukle(t);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../store/goruntu/${ad}_$dosya.png'));
    }

    testWidgets('$ad 1 kitaplık', (t) => goruntu(t, const AnaSayfa(), '1_kitaplik'));
    testWidgets('$ad 2 okuma', (t) => goruntu(t, const OkumaEkrani(gun: 3), '2_okuma'));
    testWidgets('$ad 3 okuma devam', (t) => goruntu(t, const OkumaEkrani(gun: 5), '3_okuma_devam', sonra: () async {
          await t.tap(find.byTooltip('Sonraki sayfa'));
          await t.pumpAndSettle();
        }));
    testWidgets('$ad 4 arama', (t) => goruntu(t, const AramaEkrani(), '4_arama', sonra: () async {
          await t.enterText(find.byType(TextField), 'tilki');
          await t.pump(const Duration(milliseconds: 300));
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 800)));
          await t.pumpAndSettle();
        }));
    testWidgets('$ad 5 kaydettiklerim', (t) => goruntu(t, const KaydedilenlerEkrani(), '5_kaydettiklerim'));
    testWidgets('$ad 6 sınıf seçimi', (t) => goruntu(t, const SinifSecimi(ayarlardan: true), '6_sinif'));
  }
}
