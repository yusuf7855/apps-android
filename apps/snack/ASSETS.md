# Hapır Hupur / Yum Drop — varlıklar, kaynaklar ve lisanslar

Uygulamadaki her üçüncü taraf görsel/yazı tipi ve nereden geldiği. Aynı bilgi
uygulamada **Ebeveynler için → Emeği geçenler** kartında (`creditsBody`, 7 dil)
görünür. Bir varlık ekler ya da değiştirirsen bu dosyayı ve o metni birlikte
güncelle.

| Varlık | Kaynak | Lisans | Üretim |
| --- | --- | --- | --- |
| `assets/art/*.webp` (atıştırmalıklar, yıldız, el, kilit, dişli, ev, hediye, taç, hoparlör, harita süsleri) | [Microsoft Fluent Emoji](https://github.com/microsoft/fluentui-emoji), "3D" PNG'ler | MIT, © Microsoft Corporation (lisans metni aşağıda) | 256 px webp'ye küçültüldü, başka değişiklik yok |
| `assets/fonts/Baloo2-*.ttf` | [Baloo 2](https://github.com/EkType/Baloo2) — Ek Type | SIL OFL 1.1 (`assets/fonts/OFL.txt`) | değiştirilmedi (Pofuduk ile aynı dosyalar) |
| `assets/audio/*.wav` | Kendi sentezimiz (sinüs/gürültü osilatörleri ve zarflar) | Bizim | `python3 tool/make_sounds.py assets/audio` |
| Arkadaşlar (hamster, kuzu, fok), manzaralar, sarmaşıklar, tahtalar, mantarlar, balonlar, köpükler, bulutlar, tahterevalli | Kodda çizildi (`lib/ui/game/*.dart`) | Bizim | — |
| Fizik motoru (`lib/physics/`) | Kendi motorumuz (konum tabanlı dinamik, sabit adım) | Bizim | — |
| Başlatıcı ikonu ve açılış ekranı | `tools/generate_icons.py` içindeki `snack` glifi | Bizim | `python3 ../../tools/generate_icons.py .` |

Kullanılan Fluent Emoji klasörleri (`assets/<ad>/3D`, el için
`Default/3D`): Red apple, Strawberry, Cookie, Banana, Cherries, Doughnut,
Cupcake, Grapes, Watermelon, Candy, Lollipop, Peach, Pear, Tangerine, Kiwi
fruit, Blueberries, Pineapple, Cheese wedge, Glowing star, Star, Backhand index
pointing up, Locked, Palm tree, Spiral shell, Musical notes, Crab, Tropical
fish, Sunflower, Tulip, Blossom, Butterfly, Four leaf clover, Lady beetle,
Rainbow, Cloud, Balloon, Sparkles, Party popper, Gear, House, Wrapped gift,
Crown, Speaker high volume, Muted speaker, Honeybee, Herb, Seedling, Hibiscus,
Water wave, Shooting star, Red heart.

Yeniden üretmek için (web sayfaları kapalı, git açık):

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/microsoft/fluentui-emoji
cd fluentui-emoji && git sparse-checkout set "assets/Red apple" "assets/Strawberry" …
# her 3D PNG → 256×256 webp (Pillow: Image.resize(LANCZOS), save(quality=88))
```

Arka plan müziği **yok**: lisansı temiz ve kalitesi yeterli bir CC0 parça
seçilmedi; oyun yalnızca sentez efektleri kullanır. Ses efektleri ebeveyn
alanından kapatılabilir ve telefonun sessiz anahtarına uyar.

## Microsoft Fluent Emoji — MIT License

```
MIT License

Copyright (c) Microsoft Corporation.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE
```
