import 'dart:async';

import 'package:flutter/material.dart';

import '../kapsam.dart';
import '../tema.dart';
import '../veri/depo.dart';
import 'ana_sayfa.dart';

/// Hikâye arama: başlıkta, yazarda ve seçili sınıfın metinlerinde.
class AramaEkrani extends StatefulWidget {
  const AramaEkrani({super.key});

  @override
  State<AramaEkrani> createState() => _AramaEkraniState();
}

class _AramaEkraniState extends State<AramaEkrani> {
  final _alan = TextEditingController();
  Timer? _gecikme;
  String _sorgu = '';
  List<AramaSonucu>? _sonuclar;

  @override
  void dispose() {
    _gecikme?.cancel();
    _alan.dispose();
    super.dispose();
  }

  void _degisti(String s) {
    _gecikme?.cancel();
    _gecikme = Timer(const Duration(milliseconds: 250), () => _ara(s));
  }

  Future<void> _ara(String s) async {
    final kap = Kapsam.of(context);
    final sonuc = await kap.depo.ara(s, kap.profil.sinif!);
    if (!mounted) return;
    setState(() {
      _sorgu = s.trim();
      _sonuclar = sonuc;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _alan,
          autofocus: true,
          onChanged: _degisti,
          onSubmitted: _ara,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: 'Hikâye ara: tavşan, Hoca, kral…',
            border: InputBorder.none,
            suffixIcon: _alan.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Temizle',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _alan.clear();
                      setState(() {
                        _sorgu = '';
                        _sonuclar = null;
                      });
                    },
                  ),
          ),
        ),
      ),
      body: _govde(),
    );
  }

  Widget _govde() {
    final s = _sonuclar;
    if (s == null || _sorgu.length < 2) {
      return const _Bilgi(ikon: Icons.search_rounded, metin: 'Bir kelime yaz,\nonu geçen hikâyeleri bulalım.');
    }
    if (s.isEmpty) {
      return _Bilgi(ikon: Icons.search_off_rounded, metin: '“$_sorgu” geçen bir hikâye bulamadık.');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: s.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (c, i) => _SonucSatiri(sonuc: s[i]),
    );
  }
}

class _SonucSatiri extends StatelessWidget {
  const _SonucSatiri({required this.sonuc});
  final AramaSonucu sonuc;

  @override
  Widget build(BuildContext context) {
    final g = sonuc.gun;
    final okundu = Kapsam.of(context).profil.okundu(g.no);
    return Material(
      color: okundu ? Renk.yesilAcik : Renk.kart,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => okumayiAc(context, g.no),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 120, child: AspectRatio(aspectRatio: 3 / 2, child: Kapak(gun: g))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${g.no}. gün${g.bolumMetni == null ? '' : ' · ${g.bolumMetni}'}',
                        style: const TextStyle(fontSize: 12, color: Renk.ikincil, fontWeight: FontWeight.w700)),
                    Text(g.kisaBaslik,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.2)),
                    if (sonuc.alinti != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(sonuc.alinti!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Renk.ikincil, height: 1.3)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bilgi extends StatelessWidget {
  const _Bilgi({required this.ikon, required this.metin});
  final IconData ikon;
  final String metin;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 64, color: Renk.soluk),
              const SizedBox(height: 12),
              Text(metin, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Renk.ikincil)),
            ],
          ),
        ),
      );
}
