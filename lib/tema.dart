import 'package:flutter/material.dart';

/// Çocuk kitabı renkleri: sıcak kâğıt, mor vurgu (simgeyle aynı), yeşil "okundu".
class Renk {
  static const zemin = Color(0xFFFFF8EC);
  static const kart = Color(0xFFFFFFFF);
  static const murekkep = Color(0xFF2B2420);
  static const ikincil = Color(0xFF6E6259);
  static const soluk = Color(0xFFB3A89D);
  static const vurgu = Color(0xFF8A5CC7);
  static const vurguAcik = Color(0xFFEDE4F8);
  static const yesil = Color(0xFF3FA56B);
  static const yesilAcik = Color(0xFFDDF2E4);
  static const mavi = Color(0xFF3B82C4);
  static const cizgi = Color(0xFFEFE4D4);
}

const yaziTipi = 'Nunito';

/// Sınıf rozetinin rengi.
Color sinifRengi(int s) => const {
      1: Color(0xFFE8772E),
      2: Color(0xFF3B82C4),
      3: Color(0xFF3FA56B),
      4: Color(0xFF8A5CC7),
    }[s] ??
    Renk.vurgu;

ThemeData uygulamaTemasi() {
  final renkler = ColorScheme.fromSeed(seedColor: Renk.vurgu, primary: Renk.vurgu, surface: Renk.zemin);
  return ThemeData(
    useMaterial3: true,
    colorScheme: renkler,
    fontFamily: yaziTipi,
    // Emoji (🔥📚🔖) için; cihazda sistem zaten bulur, adı Android'in emoji yazı tipi.
    fontFamilyFallback: const ['Noto Color Emoji'],
    scaffoldBackgroundColor: Renk.zemin,
    appBarTheme: const AppBarTheme(
      backgroundColor: Renk.zemin,
      foregroundColor: Renk.murekkep,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontFamily: yaziTipi, fontSize: 20, fontWeight: FontWeight.w800, color: Renk.murekkep),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: const TextStyle(fontFamily: yaziTipi, fontSize: 18, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
