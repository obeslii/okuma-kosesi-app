import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

/// Ekran düzeni.
/// * [tek]: telefon ya da katlanabilirin dış ekranı — resim üstte, metin altta.
/// * [kitap]: açık katlanabilir, tablet ya da yatay telefon — resim solda, metin sağda;
///   dikey menteşe/katlama çizgisi varsa iki sayfa tam ondan ayrılır.
/// * [masa]: yarım açık, yatay katlanmış cihaz (masa duruşu) — resim üst yarıda,
///   metin ve düğmeler alt yarıda; katlama çizgisinin üstüne içerik konmaz.
enum DuzenTuru { tek, kitap, masa }

class Duzen {
  const Duzen(this.tur, {this.ayirac});

  final DuzenTuru tur;

  /// Menteşe ya da katlama çizgisi (mantıksal piksel, ekran koordinatı). Yoksa null.
  final Rect? ayirac;

  @override
  String toString() => 'Duzen($tur, $ayirac)';
}

/// Katlanabilir telefonlarda menteşeyi [MediaQueryData.displayFeatures] üzerinden okur.
Duzen duzenBul(MediaQueryData mq) {
  final boyut = mq.size;
  for (final DisplayFeature f in mq.displayFeatures) {
    if (f.type != DisplayFeatureType.hinge && f.type != DisplayFeatureType.fold) continue;
    final b = f.bounds;
    final dikey = b.top <= 0 && b.bottom >= boyut.height - 1;
    final yatay = b.left <= 0 && b.right >= boyut.width - 1;
    if (dikey && !yatay) {
      // Kitap gibi açık katlanabilir: her iki yarı en az 280 dp ise iki sayfa.
      if (b.left >= 280 && boyut.width - b.right >= 280) return Duzen(DuzenTuru.kitap, ayirac: b);
    } else if (yatay && !dikey) {
      final yarimAcik = f.state == DisplayFeatureState.postureHalfOpened;
      if ((yarimAcik || f.type == DisplayFeatureType.hinge) && b.top >= 180 && boyut.height - b.bottom >= 220) {
        return Duzen(DuzenTuru.masa, ayirac: b);
      }
    }
  }
  if (boyut.width >= 840 || (boyut.width >= 600 && boyut.width > boyut.height)) {
    return const Duzen(DuzenTuru.kitap);
  }
  return const Duzen(DuzenTuru.tek);
}

/// İki bölmeli düzen: dikey menteşe varsa bölmeler menteşenin iki yanına oturur,
/// yoksa [solOran] ile bölünür. Gövdenin ekranın sol kenarından başladığı varsayılır.
class IkiBolme extends StatelessWidget {
  const IkiBolme({super.key, required this.duzen, required this.sol, required this.sag, this.solOran = 0.48, this.bosluk = 1});

  final Duzen duzen;
  final Widget sol;
  final Widget sag;
  final double solOran;
  final double bosluk;

  @override
  Widget build(BuildContext context) {
    final a = duzen.ayirac;
    if (a != null && duzen.tur == DuzenTuru.kitap) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: a.left, child: sol),
          SizedBox(width: a.width < 1 ? bosluk : a.width),
          Expanded(child: sag),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, c) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: c.maxWidth * solOran, child: sol),
          SizedBox(width: bosluk),
          Expanded(child: sag),
        ],
      ),
    );
  }
}
