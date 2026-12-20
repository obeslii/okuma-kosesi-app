// Mağaza alt sınırları ve beyanları depoda kilitli (_standart §5 madde 10, §11).
// Bir değer değişirse mağaza reddi derleme sonrası değil burada yakalanır.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String oku(String yol) => File(yol).readAsStringSync();

void main() {
  test('Android: paket adı, minSdk ≥ 24, hedef API 36, release imzası anahtardan', () {
    final g = oku('android/app/build.gradle.kts');
    expect(g, contains('applicationId = "com.kapimacerasi.okumakosesi"'));
    expect(g, contains('maxOf(24, flutter.minSdkVersion)'));
    expect(g, contains('val playHedefApi = 36'));
    expect(g, contains('targetSdk = playHedefApi'));
    expect(g, contains('signingConfigs.getByName("release")'));
  });

  test('Android: ana manifestte hiçbir izin yok (internet dahil)', () {
    final m = oku('android/app/src/main/AndroidManifest.xml');
    expect(m, isNot(contains('uses-permission')));
    expect(m, contains('android:label="Okuma Köşesi"'));
  });

  test('iOS: Bundle ID Android ile aynı, iOS 15 alt sınırı her yapılandırmada, şifreleme beyanı', () {
    final p = oku('ios/Runner.xcodeproj/project.pbxproj');
    expect(RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = com\.kapimacerasi\.okumakosesi;').allMatches(p).length, 3);
    final hedefler = RegExp(r'IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);').allMatches(p).map((m) => m[1]).toSet();
    expect(hedefler, {'15.0'});
    final plist = oku('ios/Runner/Info.plist');
    expect(plist, matches(RegExp(r'<key>ITSAppUsesNonExemptEncryption</key>\s*<false/>')));
    expect(plist, contains('<string>Okuma Köşesi</string>'));
  });

  test('iOS simgelerinde alfa kanalı yok (App Store reddi)', () {
    final d = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    final pngler = d.listSync().whereType<File>().where((f) => f.path.endsWith('.png')).toList();
    expect(pngler, isNotEmpty);
    for (final f in pngler) {
      final b = f.readAsBytesSync();
      // IHDR renk tipi baytı (offset 25): 2 = RGB, 6 = RGBA.
      expect(b[25], 2, reason: '${f.path} alfa içeriyor');
    }
  });

  test('sürüm 1.0.0 ve bağımlılık yalnız shared_preferences', () {
    final p = oku('pubspec.yaml');
    expect(p, contains('version: 1.0.0+'));
    final bagimliliklar = RegExp(r'^dependencies:\n((?:  .*\n|\n)*)', multiLine: true).firstMatch(p)![1]!;
    final adlar = RegExp(r'^  (\w+):', multiLine: true).allMatches(bagimliliklar).map((m) => m[1]).toSet();
    expect(adlar.difference({'flutter', 'cupertino_icons', 'shared_preferences'}), isEmpty);
  });
}
