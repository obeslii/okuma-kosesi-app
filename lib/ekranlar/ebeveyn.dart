import 'package:flutter/material.dart';

import '../kapsam.dart';
import '../tema.dart';

/// Ebeveynler ve öğretmenler için bilgi; ilerlemeyi sıfırlama burada (çarpma sorusuyla korunur).
class EbeveynEkrani extends StatelessWidget {
  const EbeveynEkrani({super.key});

  Future<void> _sifirla(BuildContext context) async {
    final p = Kapsam.of(context).profil;
    final onay = await showDialog<bool>(context: context, builder: (_) => const _EbeveynKapisi());
    if (onay != true || !context.mounted) return;
    await p.ilerlemeyiSifirla();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Okuma ilerlemesi sıfırlandı.')));
  }

  @override
  Widget build(BuildContext context) {
    const baslik = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);
    const metin = TextStyle(fontSize: 16, height: 1.45, color: Renk.murekkep);
    return Scaffold(
      appBar: AppBar(title: const Text('Ebeveynler için')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const Text('Okuma Köşesi nedir?', style: baslik),
          const SizedBox(height: 6),
          const Text(
            '1–4. sınıflar için her gün bir resimli hikâye. Aynı hikâye her sınıfa uygun uzunluk ve dille '
            'yazıldı; 1. sınıfta kısa cümleler ve iri yazı, 4. sınıfta daha uzun ve zengin anlatım var. '
            'Hikâyeler masallar, fabllar, Nasreddin Hoca fıkraları ve klasiklerden uyarlandı.',
            style: metin,
          ),
          const SizedBox(height: 20),
          const Text('Gizlilik', style: baslik),
          const SizedBox(height: 6),
          const Text(
            'Uygulama internet kullanmaz; reklam, hesap, analiz ya da takip aracı yoktur. Sınıf seçimi, '
            'okunan hikâyeler, okuma günleri ve kaydedilen hikâyeler yalnız bu cihazda saklanır; '
            'geliştiriciye ya da üçüncü taraflara hiçbir veri gönderilmez.',
            style: metin,
          ),
          const SizedBox(height: 20),
          const Text('İletişim', style: baslik),
          const SizedBox(height: 6),
          const SelectableText('Görüş ve önerileriniz için: mob.app.dev.61@gmail.com', style: metin),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () => _sifirla(context),
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Okuma ilerlemesini sıfırla'),
          ),
        ],
      ),
    );
  }
}

/// Basit ebeveyn kapısı: yetişkinin çözebileceği bir çarpma sorusu.
class _EbeveynKapisi extends StatefulWidget {
  const _EbeveynKapisi();

  @override
  State<_EbeveynKapisi> createState() => _EbeveynKapisiState();
}

class _EbeveynKapisiState extends State<_EbeveynKapisi> {
  late final int _a = 6 + DateTime.now().millisecond % 4;
  late final int _b = 7 + DateTime.now().microsecond % 3;
  final _alan = TextEditingController();
  bool _hata = false;

  @override
  void dispose() {
    _alan.dispose();
    super.dispose();
  }

  void _dene() {
    if (int.tryParse(_alan.text.trim()) == _a * _b) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _hata = true);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Yetişkin onayı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bütün okuma ilerlemesi silinecek. Devam etmek için:\n$_a × $_b = ?', style: const TextStyle(fontSize: 17)),
            TextField(
              controller: _alan,
              autofocus: true,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => _dene(),
              decoration: InputDecoration(errorText: _hata ? 'Yanlış, yeniden dene' : null),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Vazgeç')),
          FilledButton(onPressed: _dene, child: const Text('Sıfırla')),
        ],
      );
}
