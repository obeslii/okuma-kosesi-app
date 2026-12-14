import 'package:flutter/material.dart';

import '../kapsam.dart';
import '../tema.dart';

/// İlk açılışta (ve ayarlardan) sınıf seçimi. Aynı hikâyeler her sınıfa göre ayrı yazılmıştır.
class SinifSecimi extends StatelessWidget {
  const SinifSecimi({super.key, this.ayarlardan = false});

  final bool ayarlardan;

  static const _aciklama = {
    1: 'Kısa cümleler, iri yazı',
    2: 'Biraz daha uzun hikâyeler',
    3: 'Ek sahneler, zengin anlatım',
    4: 'En uzun hâli, düşündüren sorular',
  };

  @override
  Widget build(BuildContext context) {
    final profil = Kapsam.of(context).profil;
    return Scaffold(
      appBar: ayarlardan ? AppBar(title: const Text('Sınıfı değiştir')) : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (!ayarlardan) ...[
                  const SizedBox(height: 12),
                  const Icon(Icons.auto_stories_rounded, size: 64, color: Renk.vurgu),
                  const SizedBox(height: 12),
                  const Text('Okuma Köşesi',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Her gün bir resimli hikâye',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Renk.ikincil)),
                  const SizedBox(height: 28),
                ],
                const Text('Kaçıncı sınıftasın?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                for (final s in const [1, 2, 3, 4])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: profil.sinif == s ? sinifRengi(s).withValues(alpha: 0.15) : Renk.kart,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          profil.sinif = s;
                          if (ayarlardan) Navigator.of(context).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: sinifRengi(s),
                                child: Text('$s',
                                    style: const TextStyle(
                                        fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$s. sınıf',
                                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                                    Text(_aciklama[s]!, style: const TextStyle(fontSize: 15, color: Renk.ikincil)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Renk.soluk),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
