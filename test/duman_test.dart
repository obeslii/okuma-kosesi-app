import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/durum/profil.dart';
import 'package:okuma_kosesi/main.dart';
import 'package:okuma_kosesi/veri/depo.dart';

import 'ornek_veri.dart';

Widget uygulama(Profil p) => DefaultAssetBundle(
      bundle: OrnekPaket(),
      child: OkumaKosesiUygulamasi(depo: Depo(paket: OrnekPaket()), profil: p),
    );

void main() {
  testWidgets('ilk açılışta sınıf seçilir, kitaplık açılır', (t) async {
    final p = Profil.bellek();
    await t.pumpWidget(uygulama(p));
    await t.pumpAndSettle();
    expect(find.text('Kaçıncı sınıftasın?'), findsOneWidget);

    await t.tap(find.text('2. sınıf'));
    await t.pumpAndSettle();
    expect(p.sinif, 2);
    expect(find.text('Bugünün hikâyesi'), findsOneWidget);
    expect(find.text('Okumaya başla'), findsOneWidget);
    expect(find.text('Altın Kaz'), findsOneWidget);
  });

  testWidgets('hikâye sayfa sayfa okunur, bitince okundu ve seri işlenir', (t) async {
    final p = Profil.bellek(saat: () => DateTime(2026, 12, 14, 20));
    p.sinif = 2;
    await t.pumpWidget(uygulama(p));
    await t.pumpAndSettle();

    await t.tap(find.text('Okumaya başla'));
    await t.pumpAndSettle();
    expect(find.text('Birinci sayfa.'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await t.tap(find.byTooltip('Sonraki sayfa'));
    await t.pumpAndSettle();
    expect(find.text('İkinci sayfa.'), findsOneWidget);
    expect(find.text('Resim hazırlanıyor'), findsOneWidget);
    expect(p.kaldigiSayfa(1), 1);

    await t.tap(find.text('Bitirdim'));
    await t.pumpAndSettle();
    expect(find.text('Harika okudun!'), findsOneWidget);
    await t.tap(find.text('Kitaplığa dön'));
    await t.pumpAndSettle();

    expect(p.okundu(1), isTrue);
    expect(p.seri(), 1);
    expect(find.text('Bugünkü okumanı yaptın, aferin! 🌟'), findsOneWidget);
  });
}
