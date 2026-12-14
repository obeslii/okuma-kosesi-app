import 'dart:convert';

import 'package:flutter/services.dart';

/// Testlerde assets yerine kullanılan küçük içerik: 2 gün, 2. sınıf.
class OrnekPaket extends CachingAssetBundle {
  static final _dosyalar = <String, String>{
    'assets/icerik/katalog.json': jsonEncode({
      'surum': 1,
      'siniflar': [2],
      'haftalar': [
        {
          'no': 1,
          'gunler': [
            {'no': 1, 'baslik': 'Tavşan ile Kaplumbağa', 'kaynak': 'Ezop', 'kapak': 'g1-a', 'siniflar': [2]},
            {
              'no': 2,
              'baslik': 'Altın Kaz (1. Bölüm)',
              'kaynak': 'Grimm',
              'kapak': null,
              'siniflar': [2],
              'seri': {'ad': 'Altın Kaz', 'bolum': 1, 'toplam': 3},
            },
          ],
        },
      ],
    }),
    'assets/icerik/sinif2.json': jsonEncode({
      'sinif': 2,
      'gunler': {
        '1': {
          'baslik': 'Tavşan ile Kaplumbağa',
          'kaynak': 'Ezop',
          'kelime': 9,
          'bloklar': [
            {'t': 'r', 'ad': 'g1-a'},
            {'t': 'p', 'm': 'Birinci sayfa.'},
            {'t': 'r', 'ad': 'g1-b', 'yok': true},
            {'t': 'p', 'm': 'İkinci sayfa.'},
            {'t': 'p', 'm': 'Yarın devam edecek.', 'i': true},
          ],
        },
        '2': {
          'baslik': 'Altın Kaz (1. Bölüm)',
          'kaynak': 'Grimm',
          'kelime': 3,
          'bloklar': [
            {'t': 'p', 'm': 'Açılış paragrafı.'},
            {'t': 'r', 'ad': 'g2-a'},
            {'t': 'p', 'm': 'Kaz parlıyordu.'},
          ],
        },
      },
    }),
  };

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') return const StandardMessageCodec().encodeMessage(<String, Object>{})!;
    final s = _dosyalar[key];
    if (s == null) throw StateError('yok: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(s)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final s = _dosyalar[key];
    if (s == null) throw StateError('yok: $key');
    return s;
  }
}
