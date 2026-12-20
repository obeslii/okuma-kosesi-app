import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../duzen/katlanabilir.dart';
import '../duzen/sayfalama.dart';
import '../durum/profil.dart';
import '../kapsam.dart';
import '../tema.dart';
import '../veri/modeller.dart';

/// Bir günün hikâyesi, sayfa sayfa. Her sayfa bir resim ve ona ait paragraflardır.
/// Seslendirme gelene kadar "Dinle" düğmesi gizli: mağazada "yakında" gösteren
/// düğme yer tutucu sayılıp reddedilebilir (App Store 2.2).
const sesHazir = false;

class OkumaEkrani extends StatefulWidget {
  const OkumaEkrani({super.key, required this.gun});

  final int gun;

  @override
  State<OkumaEkrani> createState() => _OkumaEkraniState();
}

class _OkumaEkraniState extends State<OkumaEkrani> {
  Future<Hikaye?>? _yukleme;

  @override
  Widget build(BuildContext context) {
    final kap = Kapsam.of(context);
    return FutureBuilder<Hikaye?>(
      future: _yukleme ??= kap.depo.hikaye(widget.gun, kap.profil.sinif!),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final h = snap.data;
        if (h == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('Bu hikâye bu sınıf için henüz yok.')));
        }
        return Okuyucu(hikaye: h);
      },
    );
  }
}

class Okuyucu extends StatefulWidget {
  const Okuyucu({super.key, required this.hikaye});

  final Hikaye hikaye;

  @override
  State<Okuyucu> createState() => _OkuyucuState();
}

class _OkuyucuState extends State<Okuyucu> {
  late final List<Sayfa> _sahneler = widget.hikaye.sayfalar();
  List<EkranSayfasi> _ekranlar = const [];
  String? _olcuAnahtari;
  int _sayfa = 0;
  SayfaOlcusu? _olcu;
  double _yazi = 20;

  /// Kalınan sahne; ekran ölçüsü/yazı boyu değişince sayfa buna göre yeniden bulunur.
  int? _sahne;
  PageController? _kontrolcu;

  /// Alt çubuğun içerik yüksekliği (güvenli alan hariç); kısa ekranda küçülür.
  static double _altYukseklik(bool kisa) => kisa ? 58.0 : 76.0;

  /// Kısa ekran: Flip kapak ekranı, yatay telefon, masa duruşunun alt yarısı.
  static bool _kisaMi(double yukseklik) => yukseklik < 600;

  Hikaye get h => widget.hikaye;
  bool get _son => _sayfa >= _ekranlar.length - 1;

  @override
  void dispose() {
    _kontrolcu?.dispose();
    super.dispose();
  }

  /// Metin alanının ölçüsü değiştiyse sayfaları yeniden böler, kalınan sahneyi korur.
  void _hazirla(String tur, double genislik, double yukseklik, double yazi, bool resimUstte) {
    final olcek = MediaQuery.textScalerOf(context);
    // Dar ekranda (Flip/Fold kapak) satıra en az ~4-5 kelime sığsın diye yazı boyu sınırlanır.
    final sutun = math.min(genislik, SayfaOlcusu.enFazlaGenislik) - 2 * SayfaOlcusu.yatayKenar;
    yazi = math.min(yazi, math.max(16.0, sutun / 12));
    final anahtar = '$tur|${genislik.round()}|${yukseklik.round()}|$yazi|${olcek.scale(10)}';
    if (anahtar == _olcuAnahtari) return;
    _olcuAnahtari = anahtar;
    _yazi = yazi;
    final satir = h.sinif == 1 ? 1.7 : 1.55;
    _olcu = SayfaOlcusu(
      genislik: genislik,
      yukseklik: yukseklik,
      metin: _metinStili(yazi, satir),
      baslik: _baslikStili(yazi),
      kaynak: _kaynakStili,
      resimUstte: resimUstte,
      olcek: olcek,
    );
    _ekranlar = ekranSayfalari(h, _sahneler, _olcu!);
    _sahne ??= Kapsam.of(context).profil.kaldigiSayfa(h.gun).clamp(0, _sahneler.length - 1);
    final bul = _ekranlar.indexWhere((e) => e.mantiksal >= _sahne!);
    _sayfa = bul < 0 ? _ekranlar.length - 1 : bul;
    final eski = _kontrolcu;
    _kontrolcu = PageController(initialPage: _sayfa);
    if (eski != null) WidgetsBinding.instance.addPostFrameCallback((_) => eski.dispose());
  }

  void _sayfaDegisti(int i) {
    setState(() => _sayfa = i);
    _sahne = _ekranlar[i].mantiksal;
    Kapsam.of(context).profil.sayfaKaydet(h.gun, _sahne!);
  }

  void _git(int fark) {
    final hedef = (_sayfa + fark).clamp(0, _ekranlar.length - 1);
    _kontrolcu?.animateToPage(hedef, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  Future<void> _bitir() async {
    final p = Kapsam.of(context).profil;
    p.bitir(h.gun);
    final seri = p.seri();
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Text('🎉', style: TextStyle(fontSize: 56)),
        title: const Text('Harika okudun!', textAlign: TextAlign.center),
        content: Text(
          seri > 1 ? '$seri gündür her gün okuyorsun.\nBöyle devam!' : 'Bugünkü hikâyeni bitirdin.\nYarın yeni bir hikâye seni bekliyor!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Kitaplığa dön')),
        ],
        actionsAlignment: MainAxisAlignment.center,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  void _kaydet() {
    final yeni = Kapsam.of(context).profil.kayitDegistir(h.gun);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(yeni ? 'Kaydettiklerim’e eklendi 🔖' : 'Kaydettiklerim’den çıkarıldı'),
        duration: const Duration(seconds: 2),
      ));
  }

  Widget _kayitDugmesi(Profil p) => IconButton(
        tooltip: p.kayitli(h.gun) ? 'Kaydedildi' : 'Kaydet',
        icon: Icon(p.kayitli(h.gun) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: p.kayitli(h.gun) ? Renk.vurgu : null),
        onPressed: _kaydet,
      );

  void _sesBilgisi() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Sesli okuma yakında geliyor 🎧')));
  }

  void _yaziAyari() {
    final p = Kapsam.of(context).profil;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => ListenableBuilder(
        listenable: p,
        builder: (c, _) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Yazı boyu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Row(
                children: [
                  const Text('A', style: TextStyle(fontSize: 16)),
                  Expanded(
                    child: Slider(
                      value: p.yaziCarpani,
                      min: 0.8,
                      max: 1.6,
                      divisions: 8,
                      onChanged: (v) => p.yaziCarpani = v,
                    ),
                  ),
                  const Text('A', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                ],
              ),
              Text('Bir varmış, bir yokmuş…', style: TextStyle(fontSize: p.yaziBoyutu(), height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _alt(bool kisa) => SizedBox(
        height: _altYukseklik(kisa) + MediaQuery.paddingOf(context).bottom,
        child: _AltCubuk(
          kisa: kisa,
          sayfa: _sayfa,
          toplam: _ekranlar.length,
          onceki: _sayfa == 0 ? null : () => _git(-1),
          sonraki: _son ? null : () => _git(1),
          bitir: _son ? _bitir : null,
        ),
      );

  Widget _sayfalar(Key key, Widget Function(EkranSayfasi s) sayfa) => PageView.builder(
        key: key,
        controller: _kontrolcu,
        itemCount: _ekranlar.length,
        onPageChanged: _sayfaDegisti,
        itemBuilder: (c, i) => sayfa(_ekranlar[i]),
      );

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final duzen = duzenBul(MediaQuery.of(context));
    final ekranH = MediaQuery.sizeOf(context).height;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final yazi = p.yaziBoyutu(h.sinif);

        if (duzen.tur == DuzenTuru.masa) {
          final a = duzen.ayirac!;
          return Scaffold(
            body: LayoutBuilder(builder: (context, c) {
              final altYari = c.maxHeight - a.bottom;
              final kisa = _kisaMi(altYari + 180);
              final metinH = altYari - _altYukseklik(kisa) - MediaQuery.paddingOf(context).bottom;
              _hazirla('masa', c.maxWidth, metinH, yazi, false);
              final simdiki = _ekranlar[_sayfa];
              return Column(
                children: [
                  SizedBox(
                    height: a.top,
                    child: SafeArea(
                      bottom: false,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(56, 8, 56, 8),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: KeyedSubtree(
                                  key: ValueKey(simdiki.mantiksal),
                                  child: simdiki.resim == null
                                      ? _BaslikKarti(hikaye: h)
                                      : ResimKutusu(resim: simdiki.resim!, sigdir: true),
                                ),
                              ),
                            ),
                          ),
                          Positioned(left: 4, top: 4, child: BackButton(onPressed: () => Navigator.of(context).maybePop())),
                          Positioned(
                            right: 4,
                            top: 4,
                            child: Column(children: [
                              _kayitDugmesi(p),
                              if (sesHazir) IconButton(tooltip: 'Dinle', icon: const Icon(Icons.headphones_rounded), onPressed: _sesBilgisi),
                              IconButton(tooltip: 'Yazı boyu', icon: const Icon(Icons.format_size_rounded), onPressed: _yaziAyari),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: a.height, child: const ColoredBox(color: Renk.cizgi)),
                  Expanded(
                    child: _sayfalar(ValueKey('masa$_olcuAnahtari'),
                        (s) => _SayfaMetni(hikaye: h, sayfa: s, yazi: _yazi, olcu: _olcu!, resimGoster: false)),
                  ),
                  _alt(kisa),
                ],
              );
            }),
          );
        }

        final kitap = duzen.tur == DuzenTuru.kitap;
        final kisa = _kisaMi(ekranH);
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: kisa ? 44 : null,
            titleTextStyle: kisa ? Theme.of(context).appBarTheme.titleTextStyle?.copyWith(fontSize: 16) : null,
            title: Text(h.baslik, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              _kayitDugmesi(p),
              if (sesHazir) IconButton(tooltip: 'Dinle', icon: const Icon(Icons.headphones_rounded), onPressed: _sesBilgisi),
              IconButton(tooltip: 'Yazı boyu', icon: const Icon(Icons.format_size_rounded), onPressed: _yaziAyari),
            ],
          ),
          body: LayoutBuilder(builder: (context, c) {
            final metinH = c.maxHeight - _altYukseklik(kisa) - MediaQuery.paddingOf(context).bottom;
            if (kitap) {
              final a = duzen.ayirac;
              final sagW = a != null ? c.maxWidth - a.right : c.maxWidth * (1 - 0.48) - 1;
              _hazirla('kitap', sagW, metinH, yazi, false);
            } else {
              _hazirla('tek', c.maxWidth, metinH, yazi, true);
            }
            return Column(
              children: [
                Expanded(
                  child: _sayfalar(ValueKey('${duzen.tur}$_olcuAnahtari'), (s) {
                    if (!kitap) return _SayfaMetni(hikaye: h, sayfa: s, yazi: _yazi, olcu: _olcu!, resimGoster: true);
                    return IkiBolme(
                      duzen: duzen,
                      sol: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: s.resim == null ? _BaslikKarti(hikaye: h) : ResimKutusu(resim: s.resim!, sigdir: true),
                        ),
                      ),
                      sag: _SayfaMetni(hikaye: h, sayfa: s, yazi: _yazi, olcu: _olcu!, resimGoster: false),
                    );
                  }),
                ),
                _alt(kisa),
              ],
            );
          }),
        );
      },
    );
  }
}

TextStyle _metinStili(double yazi, double satir) => TextStyle(
      fontFamily: yaziTipi,
      fontSize: yazi,
      height: satir,
      color: Renk.murekkep,
      fontWeight: FontWeight.w600,
    );

TextStyle _baslikStili(double yazi) =>
    TextStyle(fontFamily: yaziTipi, fontSize: yazi + 6, fontWeight: FontWeight.w800, height: 1.2, color: Renk.murekkep);

const _kaynakStili = TextStyle(fontFamily: yaziTipi, fontSize: 14, color: Renk.ikincil);

/// Bir ekran sayfası: ekrana sığacak şekilde önceden bölünmüş metin (dar ekranda resim üstte).
class _SayfaMetni extends StatelessWidget {
  const _SayfaMetni({required this.hikaye, required this.sayfa, required this.yazi, required this.olcu, required this.resimGoster});

  final Hikaye hikaye;
  final EkranSayfasi sayfa;
  final double yazi;
  final SayfaOlcusu olcu;
  final bool resimGoster;

  @override
  Widget build(BuildContext context) {
    final satir = hikaye.sinif == 1 ? 1.7 : 1.55;
    final stil = _metinStili(yazi, satir);
    if (sayfa.tamResim) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Center(child: ResimKutusu(resim: sayfa.resim!, sigdir: true)),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SayfaOlcusu.enFazlaGenislik),
        // Ölçüm tutmazsa (ör. sistem yazı ayarı) metin kaybolmasın diye kaydırma yedek olarak durur.
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              SayfaOlcusu.yatayKenar, SayfaOlcusu.ustKenar, SayfaOlcusu.yatayKenar, SayfaOlcusu.altKenar),
          children: [
            if (sayfa.baslik) ...[
              Text(hikaye.baslik, style: _baslikStili(yazi)),
              if (hikaye.kaynak.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: SayfaOlcusu.kaynakUstBosluk),
                  child: Text(hikaye.kaynak, style: _kaynakStili),
                ),
              const SizedBox(height: SayfaOlcusu.baslikAltBosluk),
            ],
            if (resimGoster && sayfa.resimUstte) ...[
              SizedBox(
                height: olcu.resimYuksekligi,
                child: olcu.resimYuksekligi >= olcu.sutun * 2 / 3 - 0.5
                    ? ResimKutusu(resim: sayfa.resim!)
                    : Center(child: ResimKutusu(resim: sayfa.resim!, sigdir: true)),
              ),
              const SizedBox(height: SayfaOlcusu.resimAltBosluk),
            ],
            for (final p in sayfa.parcalar)
              Padding(
                padding: const EdgeInsets.only(bottom: SayfaOlcusu.paragrafArasi),
                child: Text(p.metin, style: p.italik ? stil.copyWith(fontStyle: FontStyle.italic) : stil),
              ),
          ],
        ),
      ),
    );
  }
}

/// Resimsiz açılış sayfasının geniş ekrandaki sol yüzü.
class _BaslikKarti extends StatelessWidget {
  const _BaslikKarti({required this.hikaye});
  final Hikaye hikaye;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_stories_rounded, size: 72, color: Renk.vurgu),
          const SizedBox(height: 12),
          Text(hikaye.baslik, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${hikaye.gun}. gün · yaklaşık ${hikaye.sureDk()} dakika',
              style: const TextStyle(fontSize: 15, color: Renk.ikincil)),
        ],
      );
}

/// Sahne resmi; dokununca büyütülür. Resim henüz üretilmediyse yer tutucu.
class ResimKutusu extends StatelessWidget {
  const ResimKutusu({super.key, required this.resim, this.sigdir = false});

  final ResimBlogu resim;

  /// Geniş ekranda bölmeye sığdırılır (kırpılmaz).
  final bool sigdir;

  @override
  Widget build(BuildContext context) {
    const yerTutucu = _ResimHazirlaniyor();
    final img = resim.hazir
        ? Image.asset(resim.yol, fit: BoxFit.cover, errorBuilder: (_, _, _) => yerTutucu)
        : yerTutucu;
    final kutu = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(aspectRatio: 3 / 2, child: img),
    );
    return GestureDetector(
      onTap: resim.hazir
          ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _ResimBuyut(resim: resim)))
          : null,
      child: sigdir ? FittedBox(fit: BoxFit.contain, child: SizedBox(width: 600, child: kutu)) : kutu,
    );
  }
}

class _ResimHazirlaniyor extends StatelessWidget {
  const _ResimHazirlaniyor();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: Renk.vurguAcik,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.brush_rounded, size: 48, color: Renk.vurgu),
              SizedBox(height: 8),
              Text('Resim hazırlanıyor', style: TextStyle(fontSize: 16, color: Renk.ikincil, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class _ResimBuyut extends StatelessWidget {
  const _ResimBuyut({required this.resim});
  final ResimBlogu resim;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: InteractiveViewer(maxScale: 4, child: Center(child: Image.asset(resim.yol))),
      );
}

class _AltCubuk extends StatelessWidget {
  const _AltCubuk({required this.sayfa, required this.toplam, this.kisa = false, this.onceki, this.sonraki, this.bitir});

  final bool kisa;
  final int sayfa;
  final int toplam;
  final VoidCallback? onceki;
  final VoidCallback? sonraki;
  final VoidCallback? bitir;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Önceki sayfa',
              iconSize: kisa ? 24 : 30,
              visualDensity: kisa ? VisualDensity.compact : null,
              onPressed: onceki,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${sayfa + 1} / $toplam', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (sayfa + 1) / toplam,
                      minHeight: 6,
                      color: Renk.vurgu,
                      backgroundColor: Renk.cizgi,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (bitir != null)
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Renk.yesil),
                onPressed: bitir,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Bitirdim'),
              )
            else
              IconButton.filled(
                tooltip: 'Sonraki sayfa',
                iconSize: kisa ? 24 : 30,
                visualDensity: kisa ? VisualDensity.compact : null,
                onPressed: sonraki,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
