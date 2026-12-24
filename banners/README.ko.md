# 전쟁 깃발(War Banners)

[English](README.md) | [日本語](README.ja.md) | [简体中文](README.zh-CN.md) | 한국어

깃발 끝이 여섯 가지 속성으로 변하며 타오르는 깃발입니다: 홍련, 푸른 불꽃, 번개, 물, 벚꽃, 먹.
천은 **일부러 비워 두었습니다**. 내 로고를 넣거나 빈 깃발 그대로 쓸 수 있습니다. 로고는 천의 주름을 따라 휘고, 천의 명암을 받으며, 불에 함께 탑니다.

## 코드 없이: 웹 페이지

온라인에서 사용: https://kanaworksai-hue.github.io/kanaworks-sakuga-vfx/banners/?lang=ko

내 컴퓨터에서 쓰려면 이 폴더에서 `python -m http.server`를 실행하고 `index.html`을 엽니다. PNG나 SVG를 넣고 위치, 크기, 천 색을 정한 뒤 스프라이트 시트, PNG 프레임 60장, 투명 WebM으로 내보낼 수 있습니다. 이미지는 업로드되지 않습니다.

전체 높이는 약 6 m이고, 천 아래 깃대는 약 3 m입니다. 땅에 꽂아 쓰는 깃발이므로 끝을 0.3 m 정도 땅에 묻으세요. 1.3.0 이전 버전(짧은 깃대, 셀 512 x 384)을 쓰고 있다면 폴더 전체를 교체하세요.

## 파일

| `banner_<name>_01/` 안의 파일 | 내용 |
|---|---|
| `<id>.png` | 빈 깃발. 60프레임, 30 fps, 반복 재생. 512 x 512 셀을 8 x 8로 배치한 시트(4096 x 4096), 스트레이트 알파. 로고가 필요 없으면 이 파일만 쓰면 됩니다. |
| `<id>_uv.png` | 각 픽셀이 천의 어디에 있는지 나타냅니다. 빨강 = 가로, 초록 = 세로, 파랑 = 남아 있는 천의 비율. 색이 아니라 데이터이므로 sRGB를 끄세요. |
| `<id>_shade.png` | 천의 명암과 주름. 데이터이므로 sRGB를 끄세요. |
| `<id>.banner.json` | 그리드, 프레임 수, fps, 기준점(깃대 아래쪽 뾰족한 끝), 로고 위치 계산에 쓰는 상수. |

## Unity 6(URP)

1. 이 폴더를 `Assets/` 아래 원하는 위치에 복사합니다. 시트 설정은 자동으로 적용되고, 각 폴더에 `banner_<name>_01.prefab`이 만들어집니다.
2. 프리팹을 씬에 놓고 **Logo** 칸에 PNG를 넣습니다. 비워 두면 빈 깃발이 됩니다.
3. 위치, 크기, 회전, 천 색, 높이, **Face Camera**(카메라를 향하기)도 같은 Inspector에서 조절합니다.

```csharp
using KanaWorks.SakugaVFX;

public WarBanner flag;                      // 씬에 놓은 깃발을 여기로 드래그
flag.SetLogo(otherLogo);                    // null = 빈 깃발
flag.dye = new Color(0.11f, 0.23f, 0.16f);  // 천 색 바꾸기
flag.Apply();
```

Universal Render Pipeline이 필요합니다. 프리팹이 만들어지지 않았다면 **Tools > KanaWorks War Banners > Rebuild prefabs**를 실행하세요(프리팹에 적용한 변경은 초기화됩니다).

## Godot 4

이 폴더를 `res://banners/`에 복사합니다.

```gdscript
var flag := WarBanner.make_2d("banner_fire_01", preload("res://my_logo.png"), 512)   # 3D는 make_3d(...), 높이 단위는 미터
add_child(flag)
WarBanner.set_logo(flag.material, other_logo)          # null = 빈 깃발
WarBanner.set_cloth(flag.material, Color("1c3a2a"))    # 천 색 바꾸기
```

## Web

```js
import { Banner } from './web/banner-player.js';
const banner = await Banner.load(canvas, './banner_fire_01/banner_fire_01.banner.json');
banner.setLogo(image);            // null = 빈 깃발
banner.dye = '#1c3a2a';           // null = 원래 색
banner.play();
```

## 직접 만든 셰이더에서 사용

```
u = uv.r * 0.6 * 4.3        // 천을 따라 잰 가로 거리(m)
v = (uv.g - 0.5) * 1.42     // 가운데에서 위로 잰 높이(m)
shade = shade.r / 0.8
rgb = mix(base.rgb, logo.rgb * shade, logo.a * uv.b / base.a)
```

## 라이선스

깃발 이미지: KanaWorks_AI VFX Asset License. 다른 이펙트와 같은 조건입니다(`LICENSE.md` 참고). 코드: MIT.
크레딧: `VFX: KanaWorks_AI (@KanaWorks_AI)`. 넣은 로고의 권리는 원래 권리자에게 있습니다. 소개 영상에 나오는 KanaWorks 토끼 문장은 이 팩에 포함되지 않습니다.
