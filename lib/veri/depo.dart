import 'dart:convert';

import 'package:flutter/services.dart';

import 'modeller.dart';

/// İçerik kaynağı. Uygulamada assets'ten okur; testte sahte bir paket verilebilir.
class Depo {
  Depo({AssetBundle? paket}) : _paket = paket ?? rootBundle;

  final AssetBundle _paket;
  Katalog? _katalog;
  final Map<int, Map<String, dynamic>> _siniflar = {};

  Future<Katalog> katalog() async {
    return _katalog ??=
        Katalog.json(jsonDecode(await _paket.loadString('assets/icerik/katalog.json')) as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _sinif(int sinif) async =>
      _siniflar[sinif] ??= (jsonDecode(await _paket.loadString('assets/icerik/sinif$sinif.json'))
          as Map<String, dynamic>)['gunler'] as Map<String, dynamic>;

  /// Başlıkta, kaynakta ve hikâye metninde arar (büyük/küçük harf ve şapka duyarsız).
  /// Başlık eşleşmeleri önce gelir; metin eşleşmesinde kısa bir alıntı döner.
  Future<List<AramaSonucu>> ara(String sorgu, int sinif) async {
    final q = aramaBicimi(sorgu.trim());
    if (q.length < 2) return const [];
    final k = await katalog();
    final metinler = await _sinif(sinif);
    final baslikta = <AramaSonucu>[];
    final metinde = <AramaSonucu>[];
    for (final g in k.gunler.where((g) => g.siniflar.contains(sinif))) {
      if (aramaBicimi('${g.baslik} ${g.kisaBaslik} ${g.kaynak}').contains(q)) {
        baslikta.add(AramaSonucu(g, null));
        continue;
      }
      final j = metinler['${g.no}'] as Map?;
      if (j == null) continue;
      for (final b in j['bloklar'] as List) {
        final m = (b as Map)['m'] as String?;
        if (m == null) continue;
        final i = aramaBicimi(m).indexOf(q);
        if (i >= 0) {
          metinde.add(AramaSonucu(g, alinti(m, i, q.length)));
          break;
        }
      }
    }
    return [...baslikta, ...metinde];
  }

  Future<Hikaye?> hikaye(int gun, int sinif) async {
    final s = await _sinif(sinif);
    final j = s['$gun'];
    if (j == null) return null;
    return Hikaye.json(gun, sinif, Map<String, dynamic>.from(j as Map));
  }
}

class AramaSonucu {
  const AramaSonucu(this.gun, this.alinti);
  final GunOzeti gun;

  /// Metinde bulunduysa eşleşmenin çevresi; başlıkta bulunduysa null.
  final String? alinti;
}

/// Türkçe kurallarıyla küçük harf; şapkalar atılır (kâğıt = kağıt). Uzunluk korunur.
String aramaBicimi(String s) {
  const harita = {'I': 'ı', 'İ': 'i', 'Â': 'a', 'â': 'a', 'Î': 'i', 'î': 'i', 'Û': 'u', 'û': 'u'};
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    b.write(harita[c] ?? c.toLowerCase());
  }
  return b.toString();
}

/// Eşleşmenin çevresinden kelime sınırına oturan kısa alıntı.
String alinti(String metin, int i, int uzunluk, {int pay = 40}) {
  var bas = (i - pay).clamp(0, metin.length);
  var son = (i + uzunluk + pay).clamp(0, metin.length);
  if (bas > 0) {
    final b = metin.indexOf(' ', bas);
    if (b >= 0 && b < i) bas = b + 1;
  }
  if (son < metin.length) {
    final b = metin.lastIndexOf(' ', son);
    if (b > i + uzunluk) son = b;
  }
  return '${bas > 0 ? '…' : ''}${metin.substring(bas, son)}${son < metin.length ? '…' : ''}';
}
