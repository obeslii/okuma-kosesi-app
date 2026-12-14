import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/duzen/katlanabilir.dart';
import 'package:okuma_kosesi/durum/profil.dart';
import 'package:okuma_kosesi/ekranlar/okuma.dart';
import 'package:okuma_kosesi/kapsam.dart';
import 'package:okuma_kosesi/tema.dart';
import 'package:okuma_kosesi/veri/depo.dart';

import 'ornek_veri.dart';

MediaQueryData mq(Size s, [List<DisplayFeature> f = const []]) => MediaQueryData(size: s, displayFeatures: f);

void main() {
  group('duzenBul', () {
    test('telefon dikey: tek', () {
      expect(duzenBul(mq(const Size(400, 860))).tur, DuzenTuru.tek);
    });

    test('tablet ya da yatay telefon: kitap', () {
      expect(duzenBul(mq(const Size(1000, 700))).tur, DuzenTuru.kitap);
      expect(duzenBul(mq(const Size(860, 400))).tur, DuzenTuru.kitap);
    });

    test('açık katlanabilir, dikey katlama çizgisi: kitap ve ayıraç', () {
      final d = duzenBul(mq(const Size(840, 900), const [
        DisplayFeature(
            bounds: Rect.fromLTWH(420, 0, 0, 900), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureFlat),
      ]));
      expect(d.tur, DuzenTuru.kitap);
      expect(d.ayirac!.left, 420);
    });

    test('dikey menteşe (Surface Duo gibi): kitap', () {
      final d = duzenBul(mq(const Size(1114, 720), const [
        DisplayFeature(
            bounds: Rect.fromLTWH(540, 0, 34, 720), type: DisplayFeatureType.hinge, state: DisplayFeatureState.unknown),
      ]));
      expect(d.tur, DuzenTuru.kitap);
    });

    test('yarım açık yatay katlama (masa duruşu): masa', () {
      final d = duzenBul(mq(const Size(700, 840), const [
        DisplayFeature(
            bounds: Rect.fromLTWH(0, 420, 700, 0), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureHalfOpened),
      ]));
      expect(d.tur, DuzenTuru.masa);
    });

    test('düz açık yatay katlama masa sayılmaz', () {
      final d = duzenBul(mq(const Size(700, 840), const [
        DisplayFeature(
            bounds: Rect.fromLTWH(0, 420, 700, 0), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureFlat),
      ]));
      expect(d.tur, DuzenTuru.tek);
    });
  });

  Future<void> okumaAc(WidgetTester t, Size boyut, List<DisplayFeature> f) async {
    t.view.physicalSize = boyut;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final depo = Depo(paket: OrnekPaket());
    final p = Profil.bellek()..sinif = 2;
    final h = (await depo.hikaye(1, 2))!;
    await t.pumpWidget(Kapsam(
      depo: depo,
      profil: p,
      child: DefaultAssetBundle(
        bundle: OrnekPaket(),
        child: MaterialApp(
          theme: uygulamaTemasi(),
          home: Builder(
            builder: (c) => MediaQuery(
              data: MediaQuery.of(c).copyWith(displayFeatures: f),
              child: Okuyucu(hikaye: h),
            ),
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('açık katlanabilirde resim ve metin katlama çizgisinin iki yanında', (t) async {
    await okumaAc(t, const Size(840, 900), const [
      DisplayFeature(bounds: Rect.fromLTWH(420, 0, 0, 900), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureFlat),
    ]);
    final metin = t.getTopLeft(find.text('Birinci sayfa.'));
    final resim = t.getTopLeft(find.byType(ResimKutusu));
    expect(resim.dx, lessThan(420));
    expect(metin.dx, greaterThanOrEqualTo(420));
    expect(t.takeException(), isNull);
  });

  testWidgets('masa duruşunda resim üstte, metin katlamanın altında', (t) async {
    await okumaAc(t, const Size(700, 840), const [
      DisplayFeature(bounds: Rect.fromLTWH(0, 420, 700, 0), type: DisplayFeatureType.fold, state: DisplayFeatureState.postureHalfOpened),
    ]);
    expect(t.getBottomLeft(find.byType(ResimKutusu)).dy, lessThanOrEqualTo(420));
    expect(t.getTopLeft(find.text('Birinci sayfa.')).dy, greaterThanOrEqualTo(420));
    expect(find.text('Bitirdim'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('katlanabilir açılınca okunan sayfa korunur', (t) async {
    await okumaAc(t, const Size(400, 860), const []);
    await t.tap(find.byTooltip('Sonraki sayfa'));
    await t.pumpAndSettle();
    expect(find.text('İkinci sayfa.'), findsOneWidget);

    t.view.physicalSize = const Size(840, 900);
    await t.pumpAndSettle();
    expect(find.text('İkinci sayfa.'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
