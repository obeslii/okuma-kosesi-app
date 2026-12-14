// Okuma Köşesi veri modelleri. Kaynak: assets/icerik/katalog.json ve sinifN.json
// (../araclar/icerik_derle.py üretir).

/// Kitaplıktaki bir günün özeti (sınıftan bağımsız).
class GunOzeti {
  GunOzeti({
    required this.no,
    required this.hafta,
    required this.baslik,
    required this.kaynak,
    required this.kapak,
    required this.siniflar,
    this.seriAdi,
    this.seriBolum,
    this.seriToplam,
  });

  factory GunOzeti.json(int hafta, Map<String, dynamic> j) {
    final seri = j['seri'] as Map<String, dynamic>?;
    return GunOzeti(
      no: j['no'] as int,
      hafta: hafta,
      baslik: j['baslik'] as String,
      kaynak: (j['kaynak'] ?? '') as String,
      kapak: j['kapak'] as String?,
      siniflar: List<int>.from(j['siniflar'] as List? ?? const [1, 2, 3, 4]),
      seriAdi: seri?['ad'] as String?,
      seriBolum: seri?['bolum'] as int?,
      seriToplam: seri?['toplam'] as int?,
    );
  }

  final int no;
  final int hafta;
  final String baslik;
  final String kaynak;
  final String? kapak;
  final List<int> siniflar;
  final String? seriAdi;
  final int? seriBolum;
  final int? seriToplam;

  /// Kartta gösterilen kısa ad: seri ise "Altın Kaz", altında "1. bölüm / 3".
  String get kisaBaslik => seriAdi ?? baslik;
  String? get bolumMetni => seriBolum == null ? null : '$seriBolum. bölüm · $seriToplam bölüm';
}

class Hafta {
  Hafta(this.no, this.gunler);
  final int no;
  final List<GunOzeti> gunler;
}

class Katalog {
  Katalog(this.siniflar, this.haftalar);

  factory Katalog.json(Map<String, dynamic> j) => Katalog(
        List<int>.from(j['siniflar'] as List),
        [
          for (final h in j['haftalar'] as List)
            Hafta(
              (h as Map<String, dynamic>)['no'] as int,
              [for (final g in h['gunler'] as List) GunOzeti.json(h['no'] as int, Map<String, dynamic>.from(g as Map))],
            ),
        ],
      );

  final List<int> siniflar;
  final List<Hafta> haftalar;

  List<GunOzeti> get gunler => [for (final h in haftalar) ...h.gunler];

  GunOzeti? gun(int no) {
    for (final g in gunler) {
      if (g.no == no) return g;
    }
    return null;
  }
}

/// Hikâyenin bir parçası: resim ya da paragraf.
sealed class Blok {}

class ResimBlogu extends Blok {
  ResimBlogu(this.ad, {this.hazir = true});
  final String ad;

  /// Resim henüz üretilmediyse false: yerine "hazırlanıyor" kartı çizilir.
  final bool hazir;
  String get yol => 'assets/gorsel/$ad.webp';
}

class ParagrafBlogu extends Blok {
  ParagrafBlogu(this.metin, {this.italik = false});
  final String metin;
  final bool italik;
}

/// Okuma ekranında bir sayfa: üstte (ya da yanda) bir resim, altında o resme ait paragraflar.
class Sayfa {
  Sayfa(this.resim, this.paragraflar);
  final ResimBlogu? resim;
  final List<ParagrafBlogu> paragraflar;
}

/// Bir sınıf için bir günün tam metni.
class Hikaye {
  Hikaye({required this.gun, required this.sinif, required this.baslik, required this.kaynak, required this.kelime, required this.bloklar});

  factory Hikaye.json(int gun, int sinif, Map<String, dynamic> j) => Hikaye(
        gun: gun,
        sinif: sinif,
        baslik: j['baslik'] as String,
        kaynak: (j['kaynak'] ?? '') as String,
        kelime: (j['kelime'] ?? 0) as int,
        bloklar: [
          for (final b in j['bloklar'] as List)
            if ((b as Map)['t'] == 'r')
              ResimBlogu(b['ad'] as String, hazir: b['yok'] != true)
            else
              ParagrafBlogu(b['m'] as String, italik: b['i'] == true),
        ],
      );

  final int gun;
  final int sinif;
  final String baslik;
  final String kaynak;
  final int kelime;
  final List<Blok> bloklar;

  /// Blokları sayfalara böler: her resim yeni sayfa açar; ilk resimden önceki paragraflar
  /// resimsiz bir açılış sayfası olur.
  List<Sayfa> sayfalar() {
    final sonuc = <Sayfa>[];
    ResimBlogu? resim;
    var paragraflar = <ParagrafBlogu>[];
    var basladi = false;
    void bitir() {
      if (basladi && (resim != null || paragraflar.isNotEmpty)) sonuc.add(Sayfa(resim, paragraflar));
    }

    for (final b in bloklar) {
      switch (b) {
        case ResimBlogu():
          bitir();
          resim = b;
          paragraflar = [];
          basladi = true;
        case ParagrafBlogu():
          basladi = true;
          paragraflar.add(b);
      }
    }
    bitir();
    return sonuc;
  }

  /// Yaklaşık okuma süresi (dakika): sınıfa göre dakikada okunan kelime.
  int sureDk() {
    const hiz = {1: 45, 2: 65, 3: 85, 4: 100};
    return (kelime / (hiz[sinif] ?? 70)).ceil().clamp(1, 60);
  }
}
