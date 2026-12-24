# 軍旗（War Banners）

[English](README.md) | 日本語 | [简体中文](README.zh-CN.md) | [한국어](README.ko.md)

旗の先が6つの属性に変わって燃える軍旗です：紅蓮、蒼炎、雷、水、桜、墨。
布は**あえて無地**にしています。自分のロゴを入れても、無地のままでも使えます。ロゴは布のしわに沿って曲がり、布の陰影を受け、炎と一緒に焼けます。

## コード不要：Webページ

オンラインで使う：https://kanaworksai-hue.github.io/kanaworks-sakuga-vfx/banners/?lang=ja

手元で使う場合は、このフォルダで `python -m http.server` を実行して `index.html` を開きます。PNGかSVGを入れ、位置、大きさ、布の色を決めたら、スプライトシート、60枚の連番PNG、透過WebMとして書き出せます。画像はアップロードされません。

全体の高さは約6 m、布の下の竿は約3 mです。地面に立てて使う旗なので、先端を0.3 mほど地面に埋めてください。1.3.0より前の版（短い竿、1コマ512 x 384）を使っている場合は、フォルダごと入れ替えてください。

## ファイル

| `banner_<name>_01/` の中身 | 内容 |
|---|---|
| `<id>.png` | 無地の軍旗。60フレーム、30 fps、ループ。1コマ512 x 512を8 x 8に並べたシート（4096 x 4096）、ストレートアルファ。ロゴが不要ならこれだけで使えます。 |
| `<id>_uv.png` | 各ピクセルが布のどこにあるか。赤＝横方向、緑＝縦方向、青＝布が残っている割合。色ではなくデータなので、sRGBをオフにします。 |
| `<id>_shade.png` | 布の陰影としわ。データなので、sRGBをオフにします。 |
| `<id>.banner.json` | グリッド、フレーム数、fps、基準点（竿の先端・下側）、ロゴ位置の計算に使う定数。 |

## Unity 6（URP）

1. このフォルダを `Assets/` の中の好きな場所にコピーします。シートの設定は自動で行われ、各フォルダに `banner_<name>_01.prefab` ができます。
2. プレハブをシーンに置き、**Logo** 欄に自分のPNGを入れます。空のままなら無地の旗になります。
3. 位置、大きさ、回転、布の色、高さ、**Face Camera**（カメラの方を向く）も同じInspectorで変えられます。

```csharp
using KanaWorks.SakugaVFX;

public WarBanner flag;                      // シーンに置いた旗をここにドラッグ
flag.SetLogo(otherLogo);                    // null = 無地
flag.dye = new Color(0.11f, 0.23f, 0.16f);  // 布の色を変える
flag.Apply();
```

Universal Render Pipelineが必要です。プレハブができていないときは **Tools > KanaWorks War Banners > Rebuild prefabs** を実行してください（プレハブに加えた変更は元に戻ります）。

## Godot 4

このフォルダを `res://banners/` にコピーします。

```gdscript
var flag := WarBanner.make_2d("banner_fire_01", preload("res://my_logo.png"), 512)   # 3Dは make_3d(...)、高さはメートル
add_child(flag)
WarBanner.set_logo(flag.material, other_logo)          # null = 無地
WarBanner.set_cloth(flag.material, Color("1c3a2a"))    # 布の色を変える
```

## Web

```js
import { Banner } from './web/banner-player.js';
const banner = await Banner.load(canvas, './banner_fire_01/banner_fire_01.banner.json');
banner.setLogo(image);            // null = 無地
banner.dye = '#1c3a2a';           // null = 元の色
banner.play();
```

## 自作シェーダーで使う

```
u = uv.r * 0.6 * 4.3        // 布に沿った横方向の距離（m）
v = (uv.g - 0.5) * 1.42     // 中央からの高さ（m）
shade = shade.r / 0.8
rgb = mix(base.rgb, logo.rgb * shade, logo.a * uv.b / base.a)
```

## ライセンス

軍旗の画像：KanaWorks_AI VFX Asset License。ほかのエフェクトと同じ条件です（`LICENSE.md` を参照）。コード：MIT。
クレジット表記：`VFX: KanaWorks_AI (@KanaWorks_AI)`。入れたロゴの権利は、元の権利者のままです。紹介動画に出てくるKanaWorksのウサギの紋章は、この素材には含まれません。
