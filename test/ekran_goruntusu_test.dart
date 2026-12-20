// Gerçek içerikle ekran görüntüsü (telefon, açık katlanabilir, masa duruşu).
// Yalnız elle: flutter test --tags screenshot --update-goldens test/ekran_goruntusu_test.dart
@Tags(['screenshot'])
library;

import 'dart:io';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/durum/profil.dart';
import 'package:okuma_kosesi/ekranlar/ana_sayfa.dart';
import 'package:okuma_kosesi/ekranlar/okuma.dart';
import 'package:okuma_kosesi/kapsam.dart';
import 'package:okuma_kosesi/tema.dart';
import 'package:okuma_kosesi/veri/depo.dart';

Future<void> yaziTipleri() async {
  final y = FontLoader('Nunito');
  for (final a in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
    y.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Nunito-$a.ttf').readAsBytesSync())));
  }
  await y.load();
  // Simgeler ve emoji kutu görünmesin diye (mağaza görüntüleri): SDK'nın Material
  // simge yazı tipi ve Windows emoji yazı tipi, varsa.
  final kok = Platform.environment['FLUTTER_ROOT'];
  final simge = File('$kok/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (kok != null && simge.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(simge.readAsBytesSync())))).load();
  }
  final emoji = File('C:/Windows/Fonts/seguiemj.ttf');
  if (emoji.existsSync()) {
    await (FontLoader('Noto Color Emoji')..addFont(Future.value(ByteData.sublistView(emoji.readAsBytesSync())))).load();
  }
}

Future<void> resimleriYukle(WidgetTester t) async {
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      await precacheImage(w.image, e);
    }
  });
  await t.pumpAndSettle();
}

Future<void> ciz(WidgetTester t, Size boyut, List<DisplayFeature> f, Widget ekran, {double oran = 2}) async {
  t.view.physicalSize = boyut * oran;
  t.view.devicePixelRatio = oran;
  addTearDown(t.view.reset);
  final p = Profil.bellek(saat: () => DateTime(2026, 12, 14, 19))..sinif = 2;
  p.bitir(1);
  p.bitir(2);
  for (final g in [7, 3, 12, 25]) {
    p.kayitDegistir(g);
  }
  await t.pumpWidget(Kapsam(
    depo: Depo(paket: PlatformAssetBundle()),
    profil: p,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      home: Builder(
        builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(displayFeatures: f), child: ekran),
      ),
    ),
  ));
  for (var i = 0; i < 40 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump();
  }
  await t.pumpAndSettle();
  await resimleriYukle(t);
}

void main() {
  setUpAll(yaziTipleri);

  const telefon = Size(412, 915);
  const acik = Size(884, 1104);
  const katlama = [
    DisplayFeature(bounds: Rect.fromLTWH(442, 0, 0, 1104), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureFlat),
  ];
  const masa = [
    DisplayFeature(bounds: Rect.fromLTWH(0, 552, 884, 0), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureHalfOpened),
  ];
  final yatayAcik = Size(acik.height, acik.width);

  testWidgets('telefon kitaplık', (t) async {
    await ciz(t, telefon, const [], const AnaSayfa());
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/telefon_kitaplik.png'));
  });

  testWidgets('telefon okuma', (t) async {
    await ciz(t, telefon, const [], const OkumaEkrani(gun: 3));
    await t.tap(find.byTooltip('Sonraki sayfa'));
    await t.pumpAndSettle();
    await resimleriYukle(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/telefon_okuma.png'));
  });

  testWidgets('açık katlanabilir kitaplık', (t) async {
    await ciz(t, acik, katlama, const AnaSayfa());
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/katlanabilir_kitaplik.png'));
  });

  testWidgets('açık katlanabilir okuma', (t) async {
    await ciz(t, acik, katlama, const OkumaEkrani(gun: 3));
    await t.tap(find.byTooltip('Sonraki sayfa'));
    await t.pumpAndSettle();
    await resimleriYukle(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/katlanabilir_okuma.png'));
  });

  testWidgets('masa duruşu okuma', (t) async {
    await ciz(t, acik, masa, const OkumaEkrani(gun: 3));
    await t.tap(find.byTooltip('Sonraki sayfa'));
    await t.pumpAndSettle();
    await resimleriYukle(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/masa_okuma.png'));
  });

  testWidgets('yatay katlanabilir okuma', (t) async {
    await ciz(t, yatayAcik, const [], const OkumaEkrani(gun: 3));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/yatay_okuma.png'));
  });

  // Katlanabilir çeşitleri (mantıksal dp): Flip kapak (kısa), Flip açık (uzun), Flip masa,
  // Fold kapak (uzun-dar), Fold iç (kareye yakın, dikey katlama), Fold iç yatay masa, yatay telefon.
  final cihazlar = <String, (Size, List<DisplayFeature>)>{
    'flip_kapak': (const Size(340, 360), const []),
    'flip_acik': (const Size(412, 1004), const []),
    'flip_masa': (const Size(412, 1004), const [
      DisplayFeature(bounds: Rect.fromLTWH(0, 490, 412, 0), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureHalfOpened),
    ]),
    'fold_kapak': (const Size(369, 905), const []),
    'fold_ic': (const Size(707, 823), const [
      DisplayFeature(bounds: Rect.fromLTWH(353, 0, 0, 823), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureFlat),
    ]),
    'fold_ic_masa': (const Size(823, 707), const [
      DisplayFeature(bounds: Rect.fromLTWH(0, 353, 823, 0), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureHalfOpened),
    ]),
    'yatay_telefon': (const Size(915, 412), const []),
  };
  for (final c in cihazlar.entries) {
    testWidgets('cihaz ${c.key} kitaplık', (t) async {
      await ciz(t, c.value.$1, c.value.$2, const AnaSayfa());
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/cihaz_${c.key}_kitaplik.png'));
    });
    for (final sayfa in [0, 1, 2]) {
      testWidgets('cihaz ${c.key} okuma $sayfa', (t) async {
        await ciz(t, c.value.$1, c.value.$2, const OkumaEkrani(gun: 3));
        for (var i = 0; i < sayfa; i++) {
          await t.tap(find.byTooltip('Sonraki sayfa'));
          await t.pumpAndSettle();
        }
        await resimleriYukle(t);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('ekran/cihaz_${c.key}_okuma$sayfa.png'));
      });
    }
  }
}
