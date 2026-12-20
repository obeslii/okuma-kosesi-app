import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/durum/profil.dart';
import 'package:okuma_kosesi/veri/depo.dart';

import 'duman_test.dart' show uygulama;
import 'ornek_veri.dart';

void main() {
  test('arama biçimi Türkçe küçük harf ve şapkasız, uzunluk korunur', () {
    expect(aramaBicimi('IŞIK İnce Kâğıt'), 'ışık ince kağıt');
    expect(aramaBicimi('IŞIK İnce Kâğıt').length, 'IŞIK İnce Kâğıt'.length);
  });

  test('alıntı kelime sınırında kesilir', () {
    const m = 'Bir varmış bir yokmuş, ormanın derinliklerinde altın tüylü bir kaz yaşarmış ve herkes onu severmiş.';
    final i = aramaBicimi(m).indexOf('kaz');
    final a = alinti(m, i, 3, pay: 15);
    expect(a, contains('kaz'));
    expect(a.startsWith('…'), isTrue);
  });

  test('depo başlıkta ve metinde arar, başlık önce gelir', () async {
    final d = Depo(paket: OrnekPaket());
    final baslik = await d.ara('tavşan', 2);
    expect(baslik.single.gun.no, 1);
    expect(baslik.single.alinti, isNull);
    final metin = await d.ara('PARLIYOR', 2);
    expect(metin.single.gun.no, 2);
    expect(metin.single.alinti, contains('parlıyordu'));
    expect(await d.ara('k', 2), isEmpty);
    expect(await d.ara('zürafa', 2), isEmpty);
  });

  test('kaydetme aç/kapa; en son kaydedilen başta; sıfırlama hepsini siler', () async {
    final p = Profil.bellek(saat: () => DateTime(2026, 12, 20))..sinif = 2;
    expect(p.kayitDegistir(1), isTrue);
    expect(p.kayitDegistir(2), isTrue);
    expect(p.kayitlilar, [2, 1]);
    expect(p.kayitDegistir(1), isFalse);
    expect(p.kayitlilar, [2]);
    p.bitir(2);
    await p.ilerlemeyiSifirla();
    expect(p.kayitlilar, isEmpty);
    expect(p.okundu(2), isFalse);
    expect(p.sinif, 2);
  });

  testWidgets('okurken kaydedilen hikâye Kaydettiklerim’de görünür; arama hikâyeyi bulur', (t) async {
    final p = Profil.bellek(saat: () => DateTime(2026, 12, 20, 18))..sinif = 2;
    await t.pumpWidget(uygulama(p));
    await t.pumpAndSettle();

    await t.tap(find.text('Okumaya başla'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Kaydet'));
    await t.pumpAndSettle();
    expect(p.kayitli(1), isTrue);
    expect(find.byTooltip('Kaydedildi'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    expect(find.text('Kaydettiklerim'), findsOneWidget);
    await t.ensureVisible(find.text('Kaydettiklerim'));
    await t.tap(find.text('Kaydettiklerim'));
    await t.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Tavşan ile Kaplumbağa'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await t.tap(find.byTooltip('Hikâye ara'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'kaz');
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(find.text('Altın Kaz'), findsOneWidget);
  });

  testWidgets('ebeveyn bölümü yanlış cevapta sıfırlamaz', (t) async {
    final p = Profil.bellek(saat: () => DateTime(2026, 12, 20, 18))..sinif = 2;
    p.bitir(1);
    await t.pumpWidget(uygulama(p));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Menü'));
    await t.pumpAndSettle();
    await t.tap(find.text('Ebeveynler için'));
    await t.pumpAndSettle();
    await t.tap(find.text('Okuma ilerlemesini sıfırla'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '1');
    await t.tap(find.text('Sıfırla'));
    await t.pumpAndSettle();
    expect(find.text('Yanlış, yeniden dene'), findsOneWidget);
    expect(p.okundu(1), isTrue);
  });
}
