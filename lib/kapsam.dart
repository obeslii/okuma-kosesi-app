import 'package:flutter/widgets.dart';

import 'durum/profil.dart';
import 'veri/depo.dart';

/// Uygulama genelindeki nesneler (bağımlılık paketi kullanmadan).
class Kapsam extends InheritedWidget {
  const Kapsam({super.key, required this.depo, required this.profil, required super.child});

  final Depo depo;
  final Profil profil;

  static Kapsam of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Kapsam>()!;

  @override
  bool updateShouldNotify(Kapsam old) => depo != old.depo || profil != old.profil;
}
