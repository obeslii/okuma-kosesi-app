import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Çocuğun sınıfı, okuma ayarları ve ilerlemesi; yalnız cihazda saklanır (veri toplanmaz).
class Profil extends ChangeNotifier {
  Profil(this._tercih, {DateTime Function()? saat}) : _saat = saat ?? DateTime.now {
    _sinif = _tercih?.getInt('sinif');
    _yaziCarpani = _tercih?.getDouble('yazi_carpani') ?? 1.0;
    _okunanlar.addAll((_tercih?.getStringList('okunanlar') ?? const []));
    _okumaGunleri.addAll(_tercih?.getStringList('okuma_gunleri') ?? const []);
    _kayitlilar.addAll((_tercih?.getStringList('kayitlilar') ?? const []).map(int.tryParse).whereType<int>());
  }

  /// Saklama olmadan (testler için).
  Profil.bellek({DateTime Function()? saat}) : this(null, saat: saat);

  static Future<Profil> yukle() async => Profil(await SharedPreferences.getInstance());

  final SharedPreferences? _tercih;
  final DateTime Function() _saat;

  int? _sinif;
  late double _yaziCarpani;
  final Set<String> _okunanlar = {};
  final Set<String> _okumaGunleri = {};
  final Map<String, int> _bellekSayfa = {};

  /// Kaydedilen (yer imi konan) günler; sınıftan bağımsız, eklenme sırasıyla.
  final List<int> _kayitlilar = [];

  /// Seçilmemişse null: ilk açılışta sınıf seçimi gösterilir.
  int? get sinif => _sinif;
  double get yaziCarpani => _yaziCarpani;

  set sinif(int? v) {
    _sinif = v;
    if (v == null) {
      _tercih?.remove('sinif');
    } else {
      _tercih?.setInt('sinif', v);
    }
    notifyListeners();
  }

  set yaziCarpani(double v) {
    _yaziCarpani = v.clamp(0.8, 1.6);
    _tercih?.setDouble('yazi_carpani', _yaziCarpani);
    notifyListeners();
  }

  /// Sınıfa göre temel yazı boyutu; 1. sınıfta büyük harf boyu.
  double yaziBoyutu([int? s]) {
    const temel = {1: 26.0, 2: 22.0, 3: 20.0, 4: 19.0};
    return (temel[s ?? _sinif] ?? 21) * _yaziCarpani;
  }

  // --- ilerleme ---

  String _anahtar(int gun, [int? s]) => '${s ?? _sinif}-$gun';

  bool okundu(int gun, [int? s]) => _okunanlar.contains(_anahtar(gun, s));

  int okunanSayisi([int? s]) {
    final on = '${s ?? _sinif}-';
    return _okunanlar.where((k) => k.startsWith(on)).length;
  }

  int kaldigiSayfa(int gun) => _tercih?.getInt('sayfa_${_anahtar(gun)}') ?? _bellekSayfa[_anahtar(gun)] ?? 0;

  void sayfaKaydet(int gun, int sayfa) {
    _bellekSayfa[_anahtar(gun)] = sayfa;
    _tercih?.setInt('sayfa_${_anahtar(gun)}', sayfa);
  }

  /// Hikâye bitti: okunanlara ve bugünün okuma kaydına eklenir.
  void bitir(int gun) {
    _okunanlar.add(_anahtar(gun));
    _okumaGunleri.add(gunAnahtari(_saat()));
    sayfaKaydet(gun, 0);
    _tercih?.setStringList('okunanlar', _okunanlar.toList()..sort());
    _tercih?.setStringList('okuma_gunleri', _okumaGunleri.toList()..sort());
    notifyListeners();
  }

  Set<String> get okumaGunleri => Set.unmodifiable(_okumaGunleri);

  bool bugunOkudu() => _okumaGunleri.contains(gunAnahtari(_saat()));

  /// Art arda okunan gün sayısı; bugün okunmadıysa dünden geriye sayılır (seri bozulmaz).
  int seri() {
    var g = DateTime(_saat().year, _saat().month, _saat().day);
    if (!_okumaGunleri.contains(gunAnahtari(g))) g = g.subtract(const Duration(days: 1));
    var n = 0;
    while (_okumaGunleri.contains(gunAnahtari(g))) {
      n++;
      g = DateTime(g.year, g.month, g.day - 1);
    }
    return n;
  }

  DateTime get simdi => _saat();

  // --- kaydedilenler ---

  List<int> get kayitlilar => List.unmodifiable(_kayitlilar.reversed);

  bool kayitli(int gun) => _kayitlilar.contains(gun);

  /// Kaydı açar/kapatır; yeni durumu döndürür.
  bool kayitDegistir(int gun) {
    final yeni = !_kayitlilar.remove(gun);
    if (yeni) _kayitlilar.add(gun);
    _tercih?.setStringList('kayitlilar', [for (final g in _kayitlilar) '$g']);
    notifyListeners();
    return yeni;
  }

  /// Ebeveyn bölümünden: bütün ilerleme ve kayıtlar silinir (sınıf ve yazı boyu kalır).
  Future<void> ilerlemeyiSifirla() async {
    _okunanlar.clear();
    _okumaGunleri.clear();
    _kayitlilar.clear();
    _bellekSayfa.clear();
    final t = _tercih;
    if (t != null) {
      for (final k in t.getKeys().where((k) => k.startsWith('sayfa_')).toList()) {
        await t.remove(k);
      }
      await t.remove('okunanlar');
      await t.remove('okuma_gunleri');
      await t.remove('kayitlilar');
    }
    notifyListeners();
  }
}

String gunAnahtari(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
