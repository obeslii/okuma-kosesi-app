// Gerçek içerikle ekran görüntüsü (telefon, açık katlanabilir, masa duruşu).
// Yalnız elle: flutter test --tags ekran --update-goldens test/ekran_goruntusu_test.dart
@Tags(['ekran'])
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

Future<void> ciz(WidgetTester t, Size boyut, List<DisplayFeature> f, Widget ekran) async {
  t.view.physicalSize = boyut * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final p = Profil.bellek(saat: () => DateTime(2026, 12, 14, 19))..sinif = 2;
  p.bitir(1);
  p.bitir(2);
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
}
