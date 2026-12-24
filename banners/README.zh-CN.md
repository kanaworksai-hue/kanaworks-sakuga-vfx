# 战旗（War Banners）

[English](README.md) | [日本語](README.ja.md) | 简体中文 | [한국어](README.ko.md)

旗尾会化成六种属性的战旗：红莲、蓝焰、雷、水、樱花、墨。
旗面**特意留白**。可以放自己的 logo，也可以直接用空白旗。logo 会跟着布的褶皱弯曲，带上布的明暗，也会被火烧到。

## 不用写代码：网页版

在线使用：https://kanaworksai-hue.github.io/kanaworks-sakuga-vfx/banners/?lang=zh

想在本地使用，就在这个文件夹里运行 `python -m http.server`，再打开 `index.html`。放入 PNG 或 SVG，调好位置、大小和旗布颜色，就能导出序列帧图集、60 张 PNG 序列或透明 WebM。图片不会上传。

整面旗约 6 米高，旗布下面的旗杆约 3 米。它是插在地上用的，请把尖端埋进地面约 0.3 米。如果你用的是 1.3.0 之前的版本（短旗杆，每格 512 x 384），请把整个文件夹换掉。

## 文件

| `banner_<name>_01/` 里的文件 | 内容 |
|---|---|
| `<id>.png` | 空白战旗。60 帧，30 fps，循环。8 x 8 网格，每格 512 x 512（整图 4096 x 4096），直通 alpha。不需要 logo 时，只用这一张就行。 |
| `<id>_uv.png` | 每个像素在旗布上的位置：红 = 横向，绿 = 纵向，蓝 = 还剩多少旗布。这是数据，不是颜色，请关闭 sRGB。 |
| `<id>_shade.png` | 旗布的明暗和褶皱。也是数据，请关闭 sRGB。 |
| `<id>.banner.json` | 网格、帧数、fps、轴心点（旗杆底部的尖端），以及计算 logo 位置要用的常量。 |

## Unity 6（URP）

1. 把这个文件夹复制到 `Assets/` 下的任意位置。Unity 会自动设置好贴图，并在每个文件夹里生成 `banner_<name>_01.prefab`。
2. 把预制体拖进场景，在 **Logo** 栏放入你的 PNG。留空就是空白旗。
3. 位置、大小、旋转、旗布颜色、高度和 **Face Camera**（朝向相机）都在同一个 Inspector 里调整。

```csharp
using KanaWorks.SakugaVFX;

public WarBanner flag;                      // 把场景里的旗拖到这里
flag.SetLogo(otherLogo);                    // null = 空白旗
flag.dye = new Color(0.11f, 0.23f, 0.16f);  // 更换旗布颜色
flag.Apply();
```

需要使用 Universal Render Pipeline。如果没有生成预制体，请运行 **Tools > KanaWorks War Banners > Rebuild prefabs**（你对预制体做的修改也会被还原）。

## Godot 4

把这个文件夹复制到 `res://banners/`。

```gdscript
var flag := WarBanner.make_2d("banner_fire_01", preload("res://my_logo.png"), 512)   # 3D 用 make_3d(...)，高度单位是米
add_child(flag)
WarBanner.set_logo(flag.material, other_logo)          # null = 空白旗
WarBanner.set_cloth(flag.material, Color("1c3a2a"))    # 更换旗布颜色
```

## Web

```js
import { Banner } from './web/banner-player.js';
const banner = await Banner.load(canvas, './banner_fire_01/banner_fire_01.banner.json');
banner.setLogo(image);            // null = 空白旗
banner.dye = '#1c3a2a';           // null = 原来的颜色
banner.play();
```

## 在自己的着色器里使用

```
u = uv.r * 0.6 * 4.3        // 沿旗布横向的距离（米）
v = (uv.g - 0.5) * 1.42     // 离中线的高度（米）
shade = shade.r / 0.8
rgb = mix(base.rgb, logo.rgb * shade, logo.a * uv.b / base.a)
```

## 授权

战旗图片：KanaWorks_AI VFX Asset License，与其他特效相同（见 `LICENSE.md`）。代码：MIT。
署名：`VFX: KanaWorks_AI (@KanaWorks_AI)`。你放上去的 logo，权利仍归原权利人。宣传视频里的 KanaWorks 兔子战徽不包含在素材包里。
