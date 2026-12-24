# War Banners

A war flag that burns away in six elements: crimson fire, blue flame, thunder, water, sakura, ink.
The cloth is **blank on purpose**. Put your own logo on it, or leave it empty. The logo bends with the folds, takes the
light of the cloth and burns with it.

日本語: 布は無地です。自分のロゴを入れても、無地のままでも使えます。ロゴは布のしわに沿って曲がり、炎と一緒に焼けます。
中文：旗面是空白的。可以放自己的 logo，也可以直接用空白旗。logo 会跟着布的褶皱弯曲，也会被火烧到。

## No code: the web page

Open `index.html` through a local server (`python -m http.server` in this folder), drop in a PNG or SVG, move and size it,
change the cloth colour, then export a sprite sheet, 60 PNG frames, or a transparent WebM. Your image is not uploaded.

## Files

| File in `banner_<name>_01/` | What it is |
|---|---|
| `<id>.png` | The blank banner. 60 frames, 30 fps, loops. 8 x 8 grid of 512 x 384 cells (4096 x 3072), straight alpha. Use it alone if you want no logo. |
| `<id>_uv.png` | Where each pixel sits on the cloth: red = along, green = up, blue = how much bare cloth is left. Data, not colour: turn sRGB off. |
| `<id>_shade.png` | Light and folds on the cloth. Data, sRGB off. |
| `<id>.banner.json` | Grid, frames, fps, pivot (foot of the pole) and the constants for the logo slot. |

## Godot 4

Copy this folder to `res://banners/`.

```gdscript
var flag := WarBanner.make_2d("banner_fire_01", preload("res://my_logo.png"), 384)   # or make_3d(...), height in metres
add_child(flag)
WarBanner.set_logo(flag.material, other_logo)          # null = blank cloth
WarBanner.set_cloth(flag.material, Color("1c3a2a"))    # repaint the cloth
```

## Web

```js
import { Banner } from './web/banner-player.js';
const banner = await Banner.load(canvas, './banner_fire_01/banner_fire_01.banner.json');
banner.setLogo(image);            // null = blank cloth
banner.dye = '#1c3a2a';           // null = original colour
banner.play();
```

## Your own shader

```
u = uv.r * 0.6 * 4.3        // metres along the cloth
v = (uv.g - 0.5) * 1.42     // metres up from the middle
shade = shade.r / 0.8
rgb = mix(base.rgb, logo.rgb * shade, logo.a * uv.b / base.a)
```

## License

Banner images: KanaWorks_AI VFX Asset License, the same as the other effects (see `LICENSE.md`). Code: MIT.
Credit: `VFX: KanaWorks_AI (@KanaWorks_AI)`. Your logo stays yours. The KanaWorks rabbit crest in the showcase video is
not part of the pack.
