import 'package:flutter/material.dart';

import '../duzen/katlanabilir.dart';
import '../kapsam.dart';
import '../tema.dart';
import '../veri/modeller.dart';
import 'arama.dart';
import 'ebeveyn.dart';
import 'kaydedilenler.dart';
import 'okuma.dart';
import 'sinif_secimi.dart';
import 'takvim.dart';

/// Kitaplık: bugünün hikâyesi, okuma serisi ve haftalara göre bütün hikâyeler.
class AnaSayfa extends StatelessWidget {
  const AnaSayfa({super.key});

  @override
  Widget build(BuildContext context) {
    final kap = Kapsam.of(context);
    return FutureBuilder<Katalog>(
      future: kap.depo.katalog(),
      builder: (context, snap) {
        if (!snap.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        return ListenableBuilder(listenable: kap.profil, builder: (context, _) => _Govde(katalog: snap.data!));
      },
    );
  }
}

class _Govde extends StatelessWidget {
  const _Govde({required this.katalog});

  final Katalog katalog;

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final sinif = p.sinif!;
    final gunler = katalog.gunler.where((g) => g.siniflar.contains(sinif)).toList();
    final bugun = gunler.firstWhere((g) => !p.okundu(g.no), orElse: () => gunler.last);
    final duzen = duzenBul(MediaQuery.of(context));
    final bitti = gunler.every((g) => p.okundu(g.no));

    final ozet = _Ozet(bugun: bugun, bitti: bitti, toplam: gunler.length);
    final haftalar = _Haftalar(katalog: katalog, sinif: sinif, bugun: bugun.no);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Okuma Köşesi'),
        actions: [
          _SinifRozeti(sinif: sinif),
          IconButton(
            tooltip: 'Hikâye ara',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => _ac(context, const AramaEkrani()),
          ),
          PopupMenuButton<Widget>(
            tooltip: 'Menü',
            onSelected: (e) => _ac(context, e),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: KaydedilenlerEkrani(),
                child: ListTile(leading: Icon(Icons.bookmark_rounded), title: Text('Kaydettiklerim')),
              ),
              PopupMenuItem(
                value: TakvimEkrani(),
                child: ListTile(leading: Icon(Icons.calendar_month_rounded), title: Text('Okuma takvimi')),
              ),
              PopupMenuItem(
                value: EbeveynEkrani(),
                child: ListTile(leading: Icon(Icons.family_restroom_rounded), title: Text('Ebeveynler için')),
              ),
            ],
          ),
        ],
      ),
      body: duzen.tur == DuzenTuru.kitap
          ? IkiBolme(
              duzen: duzen,
              solOran: 0.42,
              sol: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), child: ozet),
              sag: CustomScrollView(slivers: [haftalar]),
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), sliver: SliverToBoxAdapter(child: ozet)),
                haftalar,
              ],
            ),
    );
  }
}

void _ac(BuildContext context, Widget ekran) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ekran));

class _SinifRozeti extends StatelessWidget {
  const _SinifRozeti({required this.sinif});
  final int sinif;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'Sınıfı değiştir',
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const SinifSecimi(ayarlardan: true))),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: sinifRengi(sinif), borderRadius: BorderRadius.circular(20)),
            child: Text('$sinif. sınıf',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
        ),
      );
}

/// Bugünün hikâyesi kartı + seri + ilerleme.
class _Ozet extends StatelessWidget {
  const _Ozet({required this.bugun, required this.bitti, required this.toplam});

  final GunOzeti bugun;
  final bool bitti;
  final int toplam;

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final seri = p.seri();
    final okunan = p.okunanSayisi();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(p.bugunOkudu() ? 'Bugünkü okumanı yaptın, aferin! 🌟' : 'Bugünün hikâyesi',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        _BugunKarti(gun: bugun, bitti: bitti),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _Sayac(ikon: '🔥', deger: '$seri', etiket: 'gün üst üste')),
            const SizedBox(width: 10),
            Expanded(child: _Sayac(ikon: '📚', deger: '$okunan / $toplam', etiket: 'hikâye okundu')),
          ],
        ),
        if (p.kayitlilar.isNotEmpty) ...[
          const SizedBox(height: 10),
          Material(
            color: Renk.kart,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: const Text('🔖', style: TextStyle(fontSize: 24)),
              title: const Text('Kaydettiklerim', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${p.kayitlilar.length} hikâye'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _ac(context, const KaydedilenlerEkrani()),
            ),
          ),
        ],
      ],
    );
  }
}

class _Sayac extends StatelessWidget {
  const _Sayac({required this.ikon, required this.deger, required this.etiket});
  final String ikon;
  final String deger;
  final String etiket;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: Renk.kart, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Text(ikon, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(deger, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(etiket, style: const TextStyle(fontSize: 13, color: Renk.ikincil)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _BugunKarti extends StatelessWidget {
  const _BugunKarti({required this.gun, required this.bitti});
  final GunOzeti gun;
  final bool bitti;

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final devam = p.kaldigiSayfa(gun.no) > 0;
    return Material(
      color: Renk.kart,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => okumayiAc(context, gun.no),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 3 / 2, child: Kapak(gun: gun)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${gun.no}. gün${gun.bolumMetni == null ? '' : ' · ${gun.bolumMetni}'}',
                      style: const TextStyle(fontSize: 14, color: Renk.ikincil, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(gun.kisaBaslik, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => okumayiAc(context, gun.no),
                      icon: Icon(bitti ? Icons.replay_rounded : Icons.menu_book_rounded),
                      label: Text(bitti ? 'Yeniden oku' : (devam ? 'Kaldığın yerden devam et' : 'Okumaya başla')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void okumayiAc(BuildContext context, int gun) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OkumaEkrani(gun: gun)));
}

/// Günün kapak resmi; resim henüz yoksa renkli bir yer tutucu.
class Kapak extends StatelessWidget {
  const Kapak({super.key, required this.gun});
  final GunOzeti gun;

  @override
  Widget build(BuildContext context) {
    final yerTutucu = Container(
      color: Renk.vurguAcik,
      alignment: Alignment.center,
      child: const Icon(Icons.auto_stories_rounded, size: 48, color: Renk.vurgu),
    );
    final k = gun.kapak;
    if (k == null) return yerTutucu;
    return Image.asset('assets/gorsel/$k.webp',
        fit: BoxFit.cover, cacheWidth: 720, errorBuilder: (_, _, _) => yerTutucu);
  }
}

class _Haftalar extends StatelessWidget {
  const _Haftalar({required this.katalog, required this.sinif, required this.bugun});

  final Katalog katalog;
  final int sinif;
  final int bugun;

  @override
  Widget build(BuildContext context) {
    final ogeler = <Widget>[];
    for (final h in katalog.haftalar) {
      final gunler = h.gunler.where((g) => g.siniflar.contains(sinif)).toList();
      if (gunler.isEmpty) continue;
      ogeler.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
        child: Text('${h.no}. hafta', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ));
      ogeler.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LayoutBuilder(builder: (context, c) {
          final sutun = (c.maxWidth / 190).floor().clamp(2, 6);
          final gen = (c.maxWidth - (sutun - 1) * 10) / sutun;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final g in gunler) SizedBox(width: gen, child: GunKarti(gun: g, bugun: g.no == bugun)),
            ],
          );
        }),
      ));
    }
    ogeler.add(const SizedBox(height: 32));
    return SliverList(delegate: SliverChildListDelegate(ogeler));
  }
}

/// Kitaplıkta ve Kaydettiklerim'de bir günün kartı.
class GunKarti extends StatelessWidget {
  const GunKarti({super.key, required this.gun, required this.bugun});
  final GunOzeti gun;
  final bool bugun;

  @override
  Widget build(BuildContext context) {
    final p = Kapsam.of(context).profil;
    final okundu = p.okundu(gun.no);
    final kayitli = p.kayitli(gun.no);
    return Material(
      color: okundu ? Renk.yesilAcik : Renk.kart,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: bugun ? const BorderSide(color: Renk.vurgu, width: 3) : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => okumayiAc(context, gun.no),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(aspectRatio: 3 / 2, child: Kapak(gun: gun)),
                if (kayitli)
                  const Positioned(left: 6, top: 2, child: Text('🔖', style: TextStyle(fontSize: 22))),
                if (okundu)
                  const Positioned(
                    right: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Renk.yesil,
                      child: Icon(Icons.check_rounded, size: 18, color: Colors.white),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${gun.no}. gün', style: const TextStyle(fontSize: 12, color: Renk.ikincil, fontWeight: FontWeight.w700)),
                  Text(gun.kisaBaslik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.2)),
                  if (gun.seriBolum != null)
                    Text('${gun.seriBolum}. bölüm', style: const TextStyle(fontSize: 12, color: Renk.ikincil)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
