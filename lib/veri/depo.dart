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

  Future<Hikaye?> hikaye(int gun, int sinif) async {
    final s = _siniflar[sinif] ??= (jsonDecode(await _paket.loadString('assets/icerik/sinif$sinif.json'))
        as Map<String, dynamic>)['gunler'] as Map<String, dynamic>;
    final j = s['$gun'];
    if (j == null) return null;
    return Hikaye.json(gun, sinif, Map<String, dynamic>.from(j as Map));
  }
}
