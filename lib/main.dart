import 'package:flutter/material.dart';

import 'durum/profil.dart';
import 'ekranlar/ana_sayfa.dart';
import 'ekranlar/sinif_secimi.dart';
import 'kapsam.dart';
import 'tema.dart';
import 'veri/depo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profil = await Profil.yukle();
  runApp(OkumaKosesiUygulamasi(depo: Depo(), profil: profil));
}

class OkumaKosesiUygulamasi extends StatelessWidget {
  const OkumaKosesiUygulamasi({super.key, required this.depo, required this.profil});

  final Depo depo;
  final Profil profil;

  @override
  Widget build(BuildContext context) {
    return Kapsam(
      depo: depo,
      profil: profil,
      child: MaterialApp(
        title: 'Okuma Köşesi',
        debugShowCheckedModeBanner: false,
        theme: uygulamaTemasi(),
        home: ListenableBuilder(
          listenable: profil,
          builder: (context, _) => profil.sinif == null ? const SinifSecimi() : const AnaSayfa(),
        ),
      ),
    );
  }
}
