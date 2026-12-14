import 'package:flutter/material.dart';

import '../durum/profil.dart';
import '../kapsam.dart';
import '../tema.dart';

/// Okuma kaydı: bu ayın takvimi, okunan günler yıldızlı.
class TakvimEkrani extends StatefulWidget {
  const TakvimEkrani({super.key});

  @override
  State<TakvimEkrani> createState() => _TakvimEkraniState();
}

class _TakvimEkraniState extends State<TakvimEkrani> {
  late DateTime _ay;

  static const _aylar = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  static const _gunler = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = Kapsam.of(context).profil.simdi;
    _ay = DateTime(s.year, s.month);
  }

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final okunan = p.okumaGunleri;
    final ilkGun = DateTime(_ay.year, _ay.month);
    final gunSayisi = DateTime(_ay.year, _ay.month + 1, 0).day;
    final bosluk = ilkGun.weekday - 1;
    final buAy = okunan.where((g) => g.startsWith(gunAnahtari(ilkGun).substring(0, 7))).length;
    final bugun = gunAnahtari(p.simdi);

    return Scaffold(
      appBar: AppBar(title: const Text('Okuma takvimi')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Önceki ay',
                    onPressed: () => setState(() => _ay = DateTime(_ay.year, _ay.month - 1)),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text('${_aylar[_ay.month - 1]} ${_ay.year}',
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    tooltip: 'Sonraki ay',
                    onPressed: () => setState(() => _ay = DateTime(_ay.year, _ay.month + 1)),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [
                  for (final g in _gunler)
                    Center(child: Text(g, style: const TextStyle(color: Renk.ikincil, fontWeight: FontWeight.w700))),
                  for (var i = 0; i < bosluk; i++) const SizedBox.shrink(),
                  for (var d = 1; d <= gunSayisi; d++)
                    _GunHucresi(
                      gun: d,
                      okundu: okunan.contains(gunAnahtari(DateTime(_ay.year, _ay.month, d))),
                      bugun: gunAnahtari(DateTime(_ay.year, _ay.month, d)) == bugun,
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Bu ay $buAy gün okudun ⭐', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Şu an ${p.seri()} gün üst üste 🔥', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Renk.ikincil)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GunHucresi extends StatelessWidget {
  const _GunHucresi({required this.gun, required this.okundu, required this.bugun});
  final int gun;
  final bool okundu;
  final bool bugun;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: okundu ? Renk.yesilAcik : Renk.kart,
          borderRadius: BorderRadius.circular(12),
          border: bugun ? Border.all(color: Renk.vurgu, width: 2) : null,
        ),
        alignment: Alignment.center,
        child: okundu
            ? const Text('⭐', style: TextStyle(fontSize: 20))
            : Text('$gun', style: const TextStyle(fontWeight: FontWeight.w700)),
      );
}
