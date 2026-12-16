import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_kosesi/duzen/sayfalama.dart';
import 'package:okuma_kosesi/veri/modeller.dart';

void main() {
  final uzun = List.generate(120, (i) => 'kelime$i').join(' ');
  final h = Hikaye(gun: 1, sinif: 2, baslik: 'Deneme', kaynak: 'Ezop', kelime: 400, bloklar: [
    ResimBlogu('a'),
    ParagrafBlogu('Kısa bir giriş.'),
    ParagrafBlogu(uzun),
    ResimBlogu('b'),
    ParagrafBlogu('İkinci sahne.'),
  ]);

  SayfaOlcusu olcu(double yuk, {bool resimUstte = true}) => SayfaOlcusu(
        genislik: 400,
        yukseklik: yuk,
        metin: const TextStyle(fontSize: 20, height: 1.5),
        baslik: const TextStyle(fontSize: 26),
        kaynak: const TextStyle(fontSize: 14),
        resimUstte: resimUstte,
      );

  test('büyük ekranda sahne başına bir sayfa', () {
    final e = ekranSayfalari(h, h.sayfalar(), olcu(20000));
    expect(e.length, 2);
    expect(e.first.baslik, isTrue);
  });

  test('küçük ekranda uzun paragraf bölünür, kelime kaybolmaz, sırası bozulmaz', () {
    final e = ekranSayfalari(h, h.sayfalar(), olcu(700));
    expect(e.length, greaterThan(3));
    final birlesik = e.where((s) => s.mantiksal == 0).expand((s) => s.parcalar).map((p) => p.metin).join(' ');
    expect(birlesik.split(RegExp(r'\s+')), ['Kısa', 'bir', 'giriş.', ...uzun.split(' ')]);
    // Resim yalnız sahnenin ilk sayfasında üstte; başlık yalnız ilk sayfada.
    expect(e.where((s) => s.resimUstte).length, 2);
    expect(e.where((s) => s.baslik).length, 1);
    expect(e.last.mantiksal, 1);
  });

  test('hiçbir sayfa metin alanını taşmaz', () {
    const yuk = 700.0;
    final o = olcu(yuk);
    for (final s in ekranSayfalari(h, h.sayfalar(), o)) {
      var top = SayfaOlcusu.ustKenar + SayfaOlcusu.altKenar;
      if (s.baslik) top += 60;
      if (s.resimUstte) top += o.sutun * 2 / 3 + SayfaOlcusu.resimAltBosluk;
      for (final p in s.parcalar) {
        final tp = TextPainter(text: TextSpan(text: p.metin, style: o.metin), textDirection: TextDirection.ltr)
          ..layout(maxWidth: o.sutun);
        top += tp.height + SayfaOlcusu.paragrafArasi;
      }
      expect(top, lessThanOrEqualTo(yuk + SayfaOlcusu.paragrafArasi + 60));
    }
  });
}
