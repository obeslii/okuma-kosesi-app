import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../veri/modeller.dart';

/// Ekrana sığan tek bir okuma sayfası. Hikâyenin bir "sahnesi" (resim + paragraflar)
/// ekrana sığmazsa birkaç ekran sayfasına bölünür; kaydırma gerekmez.
class EkranSayfasi {
  EkranSayfasi({
    required this.mantiksal,
    required this.resim,
    required this.resimUstte,
    required this.baslik,
    required this.parcalar,
    required this.devam,
    this.tamResim = false,
  });

  /// Çok kısa ekranda resim kendi sayfasında tek başına gösterilir.
  final bool tamResim;

  /// Ait olduğu sahnenin sırası (ilerleme kaydı bununla tutulur).
  final int mantiksal;

  /// Sahnenin resmi; geniş/masa düzeninde her parçada yan/üst bölmede görünür.
  final ResimBlogu? resim;

  /// Dar düzende resim metnin üstünde çizilsin mi (yalnız sahnenin ilk parçasında).
  final bool resimUstte;

  /// Başlık ve kaynak bu sayfada mı (yalnız ilk sayfa).
  final bool baslik;

  final List<ParagrafBlogu> parcalar;

  /// Önceki sayfadan devam eden bir paragrafla mı başlıyor.
  final bool devam;
}

/// Metin alanının ölçüleri ve yazı biçimleri.
class SayfaOlcusu {
  const SayfaOlcusu({
    required this.genislik,
    required this.yukseklik,
    required this.metin,
    required this.baslik,
    required this.kaynak,
    required this.resimUstte,
    this.olcek = TextScaler.noScaling,
  });

  final double genislik;
  final double yukseklik;
  final TextStyle metin;
  final TextStyle baslik;
  final TextStyle kaynak;
  final bool resimUstte;
  final TextScaler olcek;

  static const enFazlaGenislik = 680.0;
  static const yatayKenar = 20.0;
  static const ustKenar = 8.0;
  static const altKenar = 16.0;
  static const paragrafArasi = 14.0;
  static const resimAltBosluk = 16.0;
  static const baslikAltBosluk = 14.0;
  static const kaynakUstBosluk = 4.0;

  /// Metin sütununun gerçek genişliği.
  double get sutun => math.min(genislik, enFazlaGenislik) - 2 * yatayKenar;

  /// Dar düzende metnin üstündeki resmin yüksekliği: ekranın en fazla %42'si.
  double get resimYuksekligi => math.min(sutun * 2 / 3, yukseklik * 0.42);

  /// Resim metnin üstüne sığmayacak kadar kısa ekran: resim ayrı sayfaya geçer.
  bool get resimAyriSayfa => resimUstte && resimYuksekligi < 120;

  TextStyle stil(bool italik) => italik ? metin.copyWith(fontStyle: FontStyle.italic) : metin;
}

TextPainter _diz(String m, TextStyle s, double w, TextScaler o) =>
    TextPainter(text: TextSpan(text: m, style: s), textDirection: TextDirection.ltr, textScaler: o)..layout(maxWidth: w);

double _yukseklik(String m, TextStyle s, double w, TextScaler o) {
  final tp = _diz(m, s, w, o);
  final h = tp.height;
  tp.dispose();
  return h;
}

/// Sahneleri ekrana sığan sayfalara böler. Uzun paragraflar satır sonundan bölünür.
List<EkranSayfasi> ekranSayfalari(Hikaye h, List<Sayfa> sahneler, SayfaOlcusu o) {
  final w = o.sutun;
  // Küçük bir pay: ölçüm ile çizim arasındaki yuvarlama farkları taşmasın.
  final tamH = o.yukseklik - SayfaOlcusu.ustKenar - SayfaOlcusu.altKenar - 6;
  final sonuc = <EkranSayfasi>[];

  for (var i = 0; i < sahneler.length; i++) {
    final s = sahneler[i];
    final baslikVar = i == 0;
    final resimUst = o.resimUstte && s.resim != null && !o.resimAyriSayfa;
    if (o.resimUstte && s.resim != null && o.resimAyriSayfa) {
      sonuc.add(EkranSayfasi(
          mantiksal: i, resim: s.resim, resimUstte: false, baslik: false, parcalar: const [], devam: false, tamResim: true));
    }
    var parca = <ParagrafBlogu>[];
    var ilk = true;
    var devam = false;
    var kalan = tamH;
    if (baslikVar) {
      kalan -= _yukseklik(h.baslik, o.baslik, w, o.olcek) + SayfaOlcusu.baslikAltBosluk;
      if (h.kaynak.isNotEmpty) kalan -= SayfaOlcusu.kaynakUstBosluk + _yukseklik(h.kaynak, o.kaynak, w, o.olcek);
    }
    if (resimUst) kalan -= o.resimYuksekligi + SayfaOlcusu.resimAltBosluk;

    void kapat({bool sonrakiDevam = false}) {
      sonuc.add(EkranSayfasi(
        mantiksal: i,
        resim: s.resim,
        resimUstte: resimUst && ilk,
        baslik: baslikVar && ilk,
        parcalar: parca,
        devam: devam,
      ));
      parca = [];
      ilk = false;
      devam = sonrakiDevam;
      kalan = tamH;
    }

    for (final p in s.paragraflar) {
      var metin = p.metin;
      final st = o.stil(p.italik);
      var guvenlik = 0;
      while (metin.isNotEmpty && guvenlik++ < 200) {
        final tp = _diz(metin, st, w, o.olcek);
        if (tp.height <= kalan) {
          parca.add(ParagrafBlogu(metin, italik: p.italik));
          kalan -= tp.height + SayfaOlcusu.paragrafArasi;
          tp.dispose();
          break;
        }
        final satirlar = tp.computeLineMetrics();
        var n = 0;
        for (final lm in satirlar) {
          if (lm.baseline + lm.descent <= kalan) {
            n++;
          } else {
            break;
          }
        }
        final sayfadaIcerik = parca.isNotEmpty || (ilk && (resimUst || baslikVar));
        // Sayfanın dibine tek satır sıkıştırmak yerine yeni sayfaya geç.
        if (n < 2 && sayfadaIcerik) {
          tp.dispose();
          kapat();
          continue;
        }
        if (n == 0) {
          // Boş bir sayfaya bile tek satır sığmıyor: olduğu gibi koy (sonsuz döngü olmasın).
          parca.add(ParagrafBlogu(metin, italik: p.italik));
          tp.dispose();
          kapat();
          break;
        }
        final lm = satirlar[n - 1];
        final konum = tp.getPositionForOffset(Offset(0, lm.baseline - lm.ascent / 2));
        final kes = tp.getLineBoundary(konum).end;
        tp.dispose();
        if (kes <= 0 || kes >= metin.length) {
          parca.add(ParagrafBlogu(metin, italik: p.italik));
          kalan = 0;
          break;
        }
        parca.add(ParagrafBlogu(metin.substring(0, kes).trimRight(), italik: p.italik));
        kapat(sonrakiDevam: true);
        metin = metin.substring(kes).trimLeft();
      }
    }
    if (parca.isNotEmpty || (ilk && (resimUst || baslikVar || !o.resimAyriSayfa))) kapat();
  }
  return sonuc;
}
