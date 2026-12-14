import 'package:flutter/material.dart';

import '../duzen/katlanabilir.dart';
import '../kapsam.dart';
import '../tema.dart';
import '../veri/modeller.dart';

/// Bir günün hikâyesi, sayfa sayfa. Her sayfa bir resim ve ona ait paragraflardır.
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
  late final List<Sayfa> _sayfalar = widget.hikaye.sayfalar();
  late int _sayfa;
  PageController? _kontrolcu;
  DuzenTuru? _sonTur;

  Hikaye get h => widget.hikaye;
  bool get _son => _sayfa >= _sayfalar.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_kontrolcu == null) {
      _sayfa = Kapsam.of(context).profil.kaldigiSayfa(h.gun).clamp(0, _sayfalar.length - 1);
    }
  }

  @override
  void dispose() {
    _kontrolcu?.dispose();
    super.dispose();
  }

  /// Düzen değişince (katlanabilir açıldı/kapandı) sayfa korunarak yeni denetleyici kurulur.
  PageController _denetleyici(DuzenTuru tur) {
    if (_kontrolcu == null || _sonTur != tur) {
      final eski = _kontrolcu;
      _kontrolcu = PageController(initialPage: _sayfa);
      _sonTur = tur;
      if (eski != null) WidgetsBinding.instance.addPostFrameCallback((_) => eski.dispose());
    }
    return _kontrolcu!;
  }

  void _sayfaDegisti(int i) {
    setState(() => _sayfa = i);
    Kapsam.of(context).profil.sayfaKaydet(h.gun, i);
  }

  void _git(int fark) {
    final hedef = (_sayfa + fark).clamp(0, _sayfalar.length - 1);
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

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final duzen = duzenBul(MediaQuery.of(context));
    final kontrol = _denetleyici(duzen.tur);
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) {
        final yazi = p.yaziBoyutu(h.sinif);
        final alt = _AltCubuk(
          sayfa: _sayfa,
          toplam: _sayfalar.length,
          onceki: _sayfa == 0 ? null : () => _git(-1),
          sonraki: _son ? null : () => _git(1),
          bitir: _son ? _bitir : null,
        );

        if (duzen.tur == DuzenTuru.masa) {
          final a = duzen.ayirac!;
          return Scaffold(
            body: Column(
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
                                key: ValueKey(_sayfa),
                                child: _sayfalar[_sayfa].resim == null
                                    ? _BaslikKarti(hikaye: h)
                                    : ResimKutusu(resim: _sayfalar[_sayfa].resim!, sigdir: true),
                              ),
                            ),
                          ),
                        ),
                        Positioned(left: 4, top: 4, child: BackButton(onPressed: () => Navigator.of(context).maybePop())),
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Column(children: [
                            IconButton(tooltip: 'Dinle', icon: const Icon(Icons.headphones_rounded), onPressed: _sesBilgisi),
                            IconButton(tooltip: 'Yazı boyu', icon: const Icon(Icons.format_size_rounded), onPressed: _yaziAyari),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: a.height, child: const ColoredBox(color: Renk.cizgi)),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: PageView.builder(
                          key: const ValueKey('masa'),
                          controller: kontrol,
                          itemCount: _sayfalar.length,
                          onPageChanged: _sayfaDegisti,
                          itemBuilder: (c, i) => _MetinListesi(
                            hikaye: h,
                            sayfa: _sayfalar[i],
                            ilk: i == 0,
                            yazi: yazi,
                            resimGoster: false,
                          ),
                        ),
                      ),
                      alt,
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final kitap = duzen.tur == DuzenTuru.kitap;
        return Scaffold(
          appBar: AppBar(
            title: Text(h.baslik, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(tooltip: 'Dinle', icon: const Icon(Icons.headphones_rounded), onPressed: _sesBilgisi),
              IconButton(tooltip: 'Yazı boyu', icon: const Icon(Icons.format_size_rounded), onPressed: _yaziAyari),
            ],
          ),
          body: PageView.builder(
            key: ValueKey(duzen.tur),
            controller: kontrol,
            itemCount: _sayfalar.length,
            onPageChanged: _sayfaDegisti,
            itemBuilder: (c, i) {
              final s = _sayfalar[i];
              if (!kitap) {
                return _MetinListesi(hikaye: h, sayfa: s, ilk: i == 0, yazi: yazi, resimGoster: true);
              }
              return IkiBolme(
                duzen: duzen,
                sol: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: s.resim == null ? _BaslikKarti(hikaye: h) : ResimKutusu(resim: s.resim!, sigdir: true),
                  ),
                ),
                sag: _MetinListesi(hikaye: h, sayfa: s, ilk: i == 0, yazi: yazi, resimGoster: false),
              );
            },
          ),
          bottomNavigationBar: alt,
        );
      },
    );
  }
}

/// Bir sayfanın metni (dar ekranda resim de en üstte).
class _MetinListesi extends StatelessWidget {
  const _MetinListesi({
    required this.hikaye,
    required this.sayfa,
    required this.ilk,
    required this.yazi,
    required this.resimGoster,
  });

  final Hikaye hikaye;
  final Sayfa sayfa;
  final bool ilk;
  final double yazi;
  final bool resimGoster;

  @override
  Widget build(BuildContext context) {
    final satir = hikaye.sinif == 1 ? 1.7 : 1.55;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (ilk) ...[
              Text(hikaye.baslik, style: TextStyle(fontSize: yazi + 6, fontWeight: FontWeight.w800, height: 1.2)),
              if (hikaye.kaynak.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(hikaye.kaynak, style: const TextStyle(fontSize: 14, color: Renk.ikincil)),
                ),
              const SizedBox(height: 14),
            ],
            if (resimGoster && sayfa.resim != null) ...[
              ResimKutusu(resim: sayfa.resim!),
              const SizedBox(height: 16),
            ],
            for (final p in sayfa.paragraflar)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  p.metin,
                  style: TextStyle(
                    fontSize: yazi,
                    height: satir,
                    color: Renk.murekkep,
                    fontWeight: FontWeight.w600,
                    fontStyle: p.italik ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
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
  const _AltCubuk({required this.sayfa, required this.toplam, this.onceki, this.sonraki, this.bitir});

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
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Önceki sayfa',
              iconSize: 30,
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
                iconSize: 30,
                onPressed: sonraki,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
          ],
        ),
      ),
    );
  }
}
