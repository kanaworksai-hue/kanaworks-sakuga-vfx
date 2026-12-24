# War Banners

English | [日本語](README.ja.md) | [简体中文](README.zh-CN.md) | [한국어](README.ko.md)

A war flag that burns away in six elements: crimson fire, blue flame, thunder, water, sakura, ink.
The cloth is **blank on purpose**. Put your own logo on it, or leave it empty. The logo bends with the folds, takes the
light of the cloth and burns with it.

## No code: the web page

Use it online: https://kanaworksai-hue.github.io/kanaworks-sakuga-vfx/banners/ (English, 日本語, 中文, 한국어)

Or open `index.html` through a local server (`python -m http.server` in this folder), drop in a PNG or SVG, move and size it,
change the cloth colour, then export a sprite sheet, 60 PNG frames, or a transparent WebM. Your image is not uploaded.

The whole banner is about 6 m tall, with 3 m of pole under the cloth. It is meant to stand in the ground: sink the tip by
about 0.3 m. If you have the version before 1.3.0 (short pole, 512 x 384 cells), replace the whole folder.

## Files

| File in `banner_<name>_01/` | What it is |
|---|---|
| `<id>.png` | The blank banner. 60 frames, 30 fps, loops. 8 x 8 grid of 512 x 512 cells (4096 x 4096), straight alpha. Use it alone if you want no logo. |
| `<id>_uv.png` | Where each pixel sits on the cloth: red = along, green = up, blue = how much bare cloth is left. Data, not colour: turn sRGB off. |
| `<id>_shade.png` | Light and folds on the cloth. Data, sRGB off. |
| `<id>.banner.json` | Grid, frames, fps, pivot (tip of the pole) and the constants for the logo slot. |

## Unity 6 (URP)

1. Copy this folder anywhere under `Assets/`. Unity sets up the sheets and makes `banner_<name>_01.prefab` in each folder.
2. Drag a prefab into the scene and put your PNG in the **Logo** field. Leave it empty for a blank flag.
3. Position, size, rotation, cloth colour, height and **Face Camera** are in the same Inspector.

```csharp
using KanaWorks.SakugaVFX;

public WarBanner flag;                      // drag a banner from the scene here
flag.SetLogo(otherLogo);                    // null = blank cloth
flag.dye = new Color(0.11f, 0.23f, 0.16f);  // repaint the cloth
flag.Apply();
```

It needs the Universal Render Pipeline. If a prefab is missing, use **Tools > KanaWorks War Banners > Rebuild prefabs**
(this also resets changes you made to the prefabs).

## Godot 4

Copy this folder to `res://banners/`.

```gdscript
var flag := WarBanner.make_2d("banner_fire_01", preload("res://my_logo.png"), 512)   # or make_3d(...), height in metres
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
