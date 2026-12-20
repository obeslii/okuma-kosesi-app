#!/usr/bin/env python3
"""Okuma Köşesi uygulama simgesi.

Kullanım (app/ kökünde):
  python3 tool/simge/simge_uret.py                 # seçili adayla bütün simge dosyalarını üretir
  python3 tool/simge/simge_uret.py --denetle       # yeniden üretir, diskteki dosyalarla bayt bayt karşılaştırır
  python3 tool/simge/simge_uret.py --onizleme <yol.png>   # bütün adayların önizleme sayfası

Simge ELLE DÜZENLENMEZ; çıktı bu betikle üretilir ve commit'lenir (_standart §5 madde 9).
Çizim 4x üst örnekleme + BOX küçültme; PNG meta verisiz -> aynı girdi aynı bayt.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

UST = 4
SECILI = 'G'

ADAYLAR = {
    # ad: (zemin, sayfa, sayfa gölgesi/kenar, vurgu (güneş/kurdele))
    'A': dict(zemin=(0xE8, 0x77, 0x2E), sayfa=(0xFF, 0xF8, 0xEC), kenar=(0xF3, 0xD9, 0xBF), vurgu=(0xFF, 0xC8, 0x3D), cizgi=(0xE8, 0x77, 0x2E), motif='gunes'),
    'B': dict(zemin=(0xFF, 0xF8, 0xEC), sayfa=(0xE8, 0x77, 0x2E), kenar=(0xC9, 0x5F, 0x1C), vurgu=(0x3F, 0xA5, 0x6B), cizgi=(0xFF, 0xF8, 0xEC), motif='kurdele'),
    'C': dict(zemin=(0x3B, 0x82, 0xC4), sayfa=(0xFF, 0xFF, 0xFF), kenar=(0xD6, 0xE6, 0xF5), vurgu=(0xFF, 0xC8, 0x3D), cizgi=(0x3B, 0x82, 0xC4), motif='yildiz'),
    # D: kitabın üstünde okuyan baykuş
    'D': dict(zemin=(0xE8, 0x77, 0x2E), sayfa=(0xFF, 0xF8, 0xEC), kenar=(0xF3, 0xD9, 0xBF), vurgu=(0x8A, 0x5A, 0x3C), cizgi=(0xE8, 0x77, 0x2E), motif='baykus'),
    # E: kitaptan büyüyen ağaç
    'E': dict(zemin=(0x3F, 0xA5, 0x6B), sayfa=(0xFF, 0xF8, 0xEC), kenar=(0xD9, 0xEE, 0xDF), vurgu=(0xFF, 0xC8, 0x3D), cizgi=(0x3F, 0xA5, 0x6B), motif='agac'),
    # F: masal gecesi: hilal ve yıldızlar
    'F': dict(zemin=(0x24, 0x2E, 0x5C), sayfa=(0xFF, 0xF8, 0xEC), kenar=(0xC9, 0xCF, 0xE8), vurgu=(0xFF, 0xC8, 0x3D), cizgi=(0x24, 0x2E, 0x5C), motif='hilal'),
    # G: kitaptan uçan harfler
    'G': dict(zemin=(0x8A, 0x5C, 0xC7), sayfa=(0xFF, 0xFF, 0xFF), kenar=(0xE4, 0xD9, 0xF3), vurgu=(0xFF, 0xC8, 0x3D), cizgi=(0x8A, 0x5C, 0xC7), motif='harfler'),
}

ANDROID_RES = 'android/app/src/main/res'
IOS_SET = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
ANDROID_YOGUNLUK = [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]
ANDROID_ON_PLAN_PX = 432
IOS_BOYUTLAR = [
    ('Icon-App-20x20@1x.png', 20), ('Icon-App-20x20@2x.png', 40), ('Icon-App-20x20@3x.png', 60),
    ('Icon-App-29x29@1x.png', 29), ('Icon-App-29x29@2x.png', 58), ('Icon-App-29x29@3x.png', 87),
    ('Icon-App-40x40@1x.png', 40), ('Icon-App-40x40@2x.png', 80), ('Icon-App-40x40@3x.png', 120),
    ('Icon-App-60x60@2x.png', 120), ('Icon-App-60x60@3x.png', 180),
    ('Icon-App-76x76@1x.png', 76), ('Icon-App-76x76@2x.png', 152),
    ('Icon-App-83.5x83.5@2x.png', 167),
    ('Icon-App-1024x1024@1x.png', 1024),
]
ADAPTIF_XML = (
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
    '    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n'
    '</adaptive-icon>\n'
)


def _egri(p0, p1, p2, n=40):
    """İkinci derece Bezier noktaları."""
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]) for t in (i / n for i in range(n + 1))]


def _kitap(d, S, a, renk_sayfa, renk_kenar, renk_cizgi, olcek=1.0, merkez=(0.5, 0.56)):
    """Açık kitap: iki sayfa, ortada sırt, üst kenarlar kavisli; sayfalarda satır çizgileri."""
    cx, cy = merkez
    g = 0.30 * olcek      # yarım genişlik
    h = 0.30 * olcek      # yükseklik
    ust = cy - h / 2
    alt = cy + h / 2
    sirt_ust = ust + 0.035 * olcek
    sirt_alt = alt + 0.03 * olcek

    def P(x, y):
        return (x * S, y * S)

    for yon in (-1, 1):
        dis_x = cx + yon * g
        # kenar (alt katman, biraz büyük) -> sayfa kalınlığı
        kenar = (_egri((cx, sirt_ust + 0.012), (cx + yon * g * 0.5, ust - 0.03 * olcek + 0.012), (dis_x, ust + 0.012))
                 + [(dis_x + yon * 0.012, alt + 0.025 * olcek)]
                 + list(reversed(_egri((cx, sirt_alt + 0.012), (cx + yon * g * 0.5, alt - 0.035 * olcek + 0.012), (dis_x + yon * 0.012, alt + 0.025 * olcek)))))
        d.polygon([P(x, y) for x, y in kenar], fill=renk_kenar)
        sayfa = (_egri((cx, sirt_ust), (cx + yon * g * 0.5, ust - 0.03 * olcek), (dis_x, ust))
                 + [(dis_x, alt)]
                 + list(reversed(_egri((cx, sirt_alt), (cx + yon * g * 0.5, alt - 0.035 * olcek), (dis_x, alt)))))
        d.polygon([P(x, y) for x, y in sayfa], fill=renk_sayfa)
        # satırlar
        for k in range(4):
            y0 = ust + (0.08 + k * 0.05) * olcek
            x_ic = cx + yon * 0.045 * olcek
            x_dis = dis_x - yon * 0.05 * olcek
            if k == 3:
                x_dis = cx + yon * g * 0.55
            cizgi = _egri((x_ic, y0 + 0.01 * olcek), ((x_ic + x_dis) / 2, y0 - 0.012 * olcek), (x_dis, y0), 16)
            d.line([P(x, y) for x, y in cizgi], fill=renk_cizgi, width=max(1, int(0.016 * olcek * S)), joint='curve')
    # sırt çizgisi
    d.line([P(cx, sirt_ust), P(cx, sirt_alt)], fill=renk_kenar, width=max(1, int(0.012 * S)))


def _yildiz(d, S, cx, cy, r, renk):
    pts = []
    for i in range(10):
        aci = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append(((cx + rr * math.cos(aci)) * S, (cy + rr * math.sin(aci)) * S))
    d.polygon(pts, fill=renk)


def ciz(aday, px, zemin_var=True, olcek=1.0, monokrom=False):
    a = ADAYLAR[aday]
    S = px * UST
    zemin = a['zemin'] if zemin_var else (0, 0, 0, 0)
    im = Image.new('RGBA', (S, S), zemin)
    d = ImageDraw.Draw(im)
    if monokrom:
        beyaz = (255, 255, 255, 255)
        _kitap(d, S, a, beyaz, beyaz, (0, 0, 0, 0), olcek)
        return im.resize((px, px), Image.BOX)
    m = a['motif']
    if m == 'gunes':
        cx, cy, r = 0.5, 0.27, 0.075 * olcek
        cy = 0.5 - (0.5 - 0.27) * olcek
        for i in range(8):
            aci = i * math.pi / 4
            x0, y0 = cx + math.cos(aci) * r * 1.35, cy + math.sin(aci) * r * 1.35
            x1, y1 = cx + math.cos(aci) * r * 1.85, cy + math.sin(aci) * r * 1.85
            d.line([(x0 * S, y0 * S), (x1 * S, y1 * S)], fill=a['vurgu'], width=int(0.022 * olcek * S))
        d.ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], fill=a['vurgu'])
    elif m == 'yildiz':
        for (x, y, r) in [(0.5, 0.24, 0.06), (0.35, 0.30, 0.035), (0.65, 0.30, 0.035)]:
            _yildiz(d, S, 0.5 + (x - 0.5) * olcek, 0.5 - (0.5 - y) * olcek, r * olcek, a['vurgu'])
    elif m == 'agac':
        oy = lambda y: 0.5 - (0.5 - y) * olcek
        ox = lambda x: 0.5 + (x - 0.5) * olcek
        govde = (0x8A, 0x5A, 0x3C)
        d.polygon([(ox(0.475) * S, oy(0.47) * S), (ox(0.525) * S, oy(0.47) * S), (ox(0.515) * S, oy(0.30) * S), (ox(0.485) * S, oy(0.30) * S)], fill=govde)
        for (x, y, r) in [(0.5, 0.20, 0.10), (0.40, 0.27, 0.08), (0.60, 0.27, 0.08), (0.5, 0.30, 0.07)]:
            d.ellipse([(ox(x) - r * olcek) * S, (oy(y) - r * olcek) * S, (ox(x) + r * olcek) * S, (oy(y) + r * olcek) * S], fill=a['sayfa'])
        for (x, y, r) in [(0.44, 0.22, 0.022), (0.57, 0.19, 0.022), (0.55, 0.29, 0.022)]:
            d.ellipse([(ox(x) - r * olcek) * S, (oy(y) - r * olcek) * S, (ox(x) + r * olcek) * S, (oy(y) + r * olcek) * S], fill=(0xE8, 0x5D, 0x4A))
    elif m == 'hilal':
        oy = lambda y: 0.5 - (0.5 - y) * olcek
        ox = lambda x: 0.5 + (x - 0.5) * olcek
        r = 0.11 * olcek
        cx, cy = ox(0.42), oy(0.25)
        d.ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], fill=a['vurgu'])
        r2 = r * 0.85
        d.ellipse([(cx - r2 + 0.06 * olcek) * S, (cy - r2 - 0.025 * olcek) * S, (cx + r2 + 0.06 * olcek) * S, (cy + r2 - 0.025 * olcek) * S], fill=a['zemin'])
        for (x, y, rr) in [(0.64, 0.20, 0.04), (0.70, 0.33, 0.025), (0.28, 0.36, 0.022)]:
            _yildiz(d, S, ox(x), oy(y), rr * olcek, a['vurgu'])
    elif m == 'harfler':
        from PIL import ImageFont
        yazi = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'fonts', 'Nunito-ExtraBold.ttf')
        oy = lambda y: 0.5 - (0.5 - y) * olcek
        ox = lambda x: 0.5 + (x - 0.5) * olcek
        for (h, x, y, boy, aci, renk) in [('A', 0.33, 0.24, 0.17, 12, a['vurgu']), ('b', 0.53, 0.15, 0.15, -8, a['sayfa']), ('c', 0.68, 0.30, 0.13, -18, (0xFF, 0x9F, 0x6B))]:
            f = ImageFont.truetype(yazi, int(boy * olcek * S))
            tuval = Image.new('RGBA', (int(0.3 * S), int(0.3 * S)), (0, 0, 0, 0))
            ImageDraw.Draw(tuval).text((tuval.width / 2, tuval.height / 2), h, font=f, fill=renk, anchor='mm')
            tuval = tuval.rotate(aci, resample=Image.BICUBIC)
            im.alpha_composite(tuval, (int(ox(x) * S - tuval.width / 2), int(oy(y) * S - tuval.height / 2)))
    merkez = (0.5, 0.5 + 0.08 * olcek)
    _kitap(d, S, a, a['sayfa'], a['kenar'], a['cizgi'], olcek, merkez)
    if m == 'baykus':
        oy = lambda y: 0.5 - (0.5 - y) * olcek
        ox = lambda x: 0.5 + (x - 0.5) * olcek
        kahve, acik = a['vurgu'], (0xC8, 0x9A, 0x6E)
        # gövde (kitabın arkasından yükselir) ve kulaklar
        d.ellipse([ox(0.33) * S, oy(0.15) * S, ox(0.67) * S, oy(0.52) * S], fill=kahve)
        d.polygon([(ox(0.35) * S, oy(0.22) * S), (ox(0.37) * S, oy(0.10) * S), (ox(0.44) * S, oy(0.18) * S)], fill=kahve)
        d.polygon([(ox(0.65) * S, oy(0.22) * S), (ox(0.63) * S, oy(0.10) * S), (ox(0.56) * S, oy(0.18) * S)], fill=kahve)
        d.ellipse([ox(0.39) * S, oy(0.30) * S, ox(0.61) * S, oy(0.50) * S], fill=acik)
        for x in (0.43, 0.57):
            d.ellipse([(ox(x) - 0.065 * olcek) * S, (oy(0.25) - 0.065 * olcek) * S, (ox(x) + 0.065 * olcek) * S, (oy(0.25) + 0.065 * olcek) * S], fill=(255, 255, 255))
            d.ellipse([(ox(x) - 0.032 * olcek) * S, (oy(0.255) - 0.032 * olcek) * S, (ox(x) + 0.032 * olcek) * S, (oy(0.255) + 0.032 * olcek) * S], fill=(0x2B, 0x24, 0x20))
        d.polygon([(ox(0.48) * S, oy(0.31) * S), (ox(0.52) * S, oy(0.31) * S), (ox(0.5) * S, oy(0.355) * S)], fill=(0xFF, 0xC8, 0x3D))
        # kitabı tutan kanatlar: kitap gövdenin önünde, yeniden çiz
        _kitap(d, S, a, a['sayfa'], a['kenar'], a['cizgi'], olcek, merkez)
        for x in (0.30, 0.70):
            d.ellipse([(ox(x) - 0.05 * olcek) * S, oy(0.46) * S, (ox(x) + 0.05 * olcek) * S, oy(0.56) * S], fill=kahve)
    if m == 'kurdele':
        x = 0.5 + 0.16 * olcek
        y0 = 0.5 + 0.08 * olcek - 0.15 * olcek - 0.01
        y1 = y0 + 0.30 * olcek
        w = 0.05 * olcek
        d.polygon([(x * S, y0 * S), ((x + w) * S, y0 * S), ((x + w) * S, y1 * S), ((x + w / 2) * S, (y1 - 0.035 * olcek) * S), (x * S, y1 * S)], fill=a['vurgu'])
    return im.resize((px, px), Image.BOX)


def _kaydet(im, yol):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    im.save(yol, format='PNG', optimize=False, compress_level=9)


def hedefler():
    """(yol, üretici) çiftleri."""
    a = SECILI
    ciktilar = []
    for ad, px in ANDROID_YOGUNLUK:
        ciktilar.append((f'{ANDROID_RES}/mipmap-{ad}/ic_launcher.png', lambda px=px: ciz(a, px)))
    # Uyarlanabilir: ön plan güvenli bölgeye sığsın diye küçültülür (66/108).
    ciktilar.append((f'{ANDROID_RES}/drawable-nodpi/ic_launcher_foreground.png', lambda: ciz(a, ANDROID_ON_PLAN_PX, False, 0.62)))
    ciktilar.append((f'{ANDROID_RES}/drawable-nodpi/ic_launcher_monochrome.png', lambda: ciz(a, ANDROID_ON_PLAN_PX, False, 0.62, True)))
    for ad, px in IOS_BOYUTLAR:
        ciktilar.append((f'{IOS_SET}/{ad}', lambda px=px: ciz(a, px).convert('RGB')))   # iOS: alfa yok
    ciktilar.append(('store/play-simge-512.png', lambda: ciz(a, 512)))   # Play mağaza simgesi
    return ciktilar


def metin_dosyalari():
    z = ADAYLAR[SECILI]['zemin']
    renk = '#FF%02X%02X%02X' % z
    return {
        f'{ANDROID_RES}/mipmap-anydpi-v26/ic_launcher.xml': ADAPTIF_XML,
        f'{ANDROID_RES}/values/ic_launcher_background.xml':
            '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">' + renk + '</color>\n</resources>\n',
    }


def onizleme(yol):
    from PIL import ImageDraw as D
    satirlar = []
    for ad in ADAYLAR:
        buyuk = ciz(ad, 256)
        maske = Image.new('L', (256, 256), 0)
        D.Draw(maske).ellipse([0, 0, 255, 255], fill=255)
        yuvarlak = Image.new('RGBA', (256, 256), (255, 255, 255, 0))
        yuvarlak.paste(ciz(ad, 256), (0, 0), maske)
        kare = Image.new('L', (256, 256), 0)
        D.Draw(kare).rounded_rectangle([0, 0, 255, 255], 56, fill=255)
        ios = Image.new('RGBA', (256, 256), (255, 255, 255, 0))
        ios.paste(ciz(ad, 256), (0, 0), kare)
        kucuk = [ciz(ad, s) for s in (96, 48)]
        r = Image.new('RGBA', (256 * 3 + 96 + 48 + 120, 300), (245, 245, 245, 255))
        D.Draw(r).text((10, 4), f'Aday {ad}', fill=(0, 0, 0))
        x = 10
        for im in (buyuk, ios, yuvarlak):
            r.alpha_composite(im, (x, 30)); x += 266
        for im in kucuk:
            r.alpha_composite(im, (x, 30)); x += im.width + 10
        satirlar.append(r)
    sayfa = Image.new('RGBA', (satirlar[0].width, sum(s.height for s in satirlar)), (255, 255, 255, 255))
    y = 0
    for s in satirlar:
        sayfa.alpha_composite(s, (0, y)); y += s.height
    sayfa.convert('RGB').save(yol)


def main():
    if '--onizleme' in sys.argv:
        onizleme(sys.argv[sys.argv.index('--onizleme') + 1])
        return 0
    denetle = '--denetle' in sys.argv
    fark = 0
    for yol, uret in hedefler():
        im = uret()
        if denetle:
            import io
            b = io.BytesIO(); im.save(b, format='PNG', optimize=False, compress_level=9)
            if not os.path.exists(yol) or open(yol, 'rb').read() != b.getvalue():
                print('FARK', yol); fark += 1
        else:
            _kaydet(im, yol)
    for yol, icerik in metin_dosyalari().items():
        if denetle:
            if not os.path.exists(yol) or open(yol, encoding='utf-8').read() != icerik:
                print('FARK', yol); fark += 1
        else:
            os.makedirs(os.path.dirname(yol), exist_ok=True)
            with open(yol, 'w', encoding='utf-8', newline='\n') as f:
                f.write(icerik)
    print('fark' if fark else 'tamam', fark)
    return 1 if fark else 0


if __name__ == '__main__':
    sys.exit(main())
