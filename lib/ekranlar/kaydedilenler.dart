import 'package:flutter/material.dart';

import '../kapsam.dart';
import '../tema.dart';
import '../veri/modeller.dart';
import 'ana_sayfa.dart';

/// Çocuğun kaydettiği (sonra yeniden okumak istediği) hikâyeler.
class KaydedilenlerEkrani extends StatelessWidget {
  const KaydedilenlerEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final kap = Kapsam.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kaydettiklerim')),
      body: FutureBuilder<Katalog>(
        future: kap.depo.katalog(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return ListenableBuilder(
            listenable: kap.profil,
            builder: (context, _) {
              final sinif = kap.profil.sinif!;
              final gunler = [
                for (final no in kap.profil.kayitlilar)
                  if (snap.data!.gun(no) case final g? when g.siniflar.contains(sinif)) g,
              ];
              if (gunler.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bookmark_border_rounded, size: 64, color: Renk.soluk),
                        SizedBox(height: 12),
                        Text('Henüz kaydettiğin hikâye yok.\nOkurken 🔖 düğmesine dokununca burada görünür.',
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Renk.ikincil)),
                      ],
                    ),
                  ),
                );
              }
              return LayoutBuilder(builder: (context, c) {
                final sutun = ((c.maxWidth - 24) / 190).floor().clamp(2, 6);
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: sutun,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: gunler.length,
                  itemBuilder: (c, i) => GunKarti(gun: gunler[i], bugun: false),
                );
              });
            },
          );
        },
      ),
    );
  }
}
