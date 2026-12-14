import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/durum/profil.dart';
import 'package:okuma_kosesi/veri/depo.dart';
import 'package:okuma_kosesi/veri/modeller.dart';

import 'ornek_veri.dart';

void main() {
  test('resimden önceki paragraflar açılış sayfası olur', () async {
    final h = (await Depo(paket: OrnekPaket()).hikaye(2, 2))!;
    final s = h.sayfalar();
    expect(s.length, 2);
    expect(s[0].resim, isNull);
    expect(s[0].paragraflar.single.metin, 'Açılış paragrafı.');
    expect(s[1].resim!.ad, 'g2-a');
  });

  test('eksik resim işaretlenir, italik paragraf okunur', () async {
    final h = (await Depo(paket: OrnekPaket()).hikaye(1, 2))!;
    final s = h.sayfalar();
    expect(s[1].resim!.hazir, isFalse);
    expect(s[1].paragraflar.last.italik, isTrue);
  });

  test('katalog serisi', () async {
    final k = await Depo(paket: OrnekPaket()).katalog();
    final g = k.gun(2)!;
    expect(g.kisaBaslik, 'Altın Kaz');
    expect(g.bolumMetni, '1. bölüm · 3 bölüm');
  });

  test('seri: bugün okunmadıysa dünden sayılır, boşlukta kırılır', () {
    var simdi = DateTime(2026, 12, 10, 9);
    final p = Profil.bellek(saat: () => simdi)..sinif = 2;
    p.bitir(1);
    simdi = DateTime(2026, 12, 11, 21);
    p.bitir(2);
    simdi = DateTime(2026, 12, 12, 8);
    expect(p.seri(), 2);
    expect(p.bugunOkudu(), isFalse);
    simdi = DateTime(2026, 12, 14, 8);
    expect(p.seri(), 0);
  });

  test('ilerleme sınıfa göre ayrı tutulur', () {
    final p = Profil.bellek()..sinif = 2;
    p.bitir(5);
    p.sinif = 3;
    expect(p.okundu(5), isFalse);
    expect(p.okunanSayisi(2), 1);
  });

  test('ResimBlogu yolu', () {
    expect(ResimBlogu('gun01-1-x').yol, 'assets/gorsel/gun01-1-x.webp');
  });
}
