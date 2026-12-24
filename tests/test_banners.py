"""War banners: the three sheets agree with the sidecar and with each other."""
import json
import re
from pathlib import Path

import numpy as np
import pytest
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / 'banners'
IDS = [f'banner_{n}_01' for n in ('fire', 'blueflame', 'thunder', 'water', 'sakura', 'ink')]


@pytest.fixture(scope='module', params=IDS)
def pack(request):
    d = ROOT / request.param
    meta = json.loads((d / f'{request.param}.banner.json').read_text(encoding='utf-8'))
    sheets = [np.asarray(Image.open(d / f), np.float32) / 255 for f in (meta['source'], meta['slot']['coord'], meta['slot']['shade'])]
    return meta, sheets


def cells(sheet, meta):
    (cols, _), (w, h) = meta['grid'], meta['cell']
    return np.stack([sheet[i // cols * h:(i // cols + 1) * h, i % cols * w:(i % cols + 1) * w] for i in range(meta['frames'])])


def test_shapes(pack):
    meta, (base, coord, shade) = pack
    size = (meta['grid'][1] * meta['cell'][1], meta['grid'][0] * meta['cell'][0])
    assert base.shape == (*size, 4) and coord.shape == (*size, 3) and shade.shape == size
    assert max(size) <= 4096 and 0.02 < meta['slot']['cloth_luma'] < 1


def test_borders_are_clear_and_frames_move(pack):
    meta, (base, _, _) = pack
    a = cells(base, meta)[..., 3]
    assert max(a[:, [0, -1]].max(), a[:, :, [0, -1]].max()) == 0
    step = np.abs(a - np.roll(a, -1, 0)).mean((1, 2))
    assert step.min() > 1e-4, 'a frame repeats'
    assert step[-1] < 1.6 * np.median(step), 'the loop jumps at the seam'
    assert step.max() < 2.5 * np.median(step), 'a frame jumps'


def test_logo_slot_lies_on_the_cloth(pack):
    meta, (base, coord, shade) = pack
    a, c, s = cells(base, meta)[..., 3], cells(coord, meta), cells(shade, meta)
    bare = c[..., 2] > 0.9
    assert (bare.sum((1, 2)) > 9800).all(), 'no room for a logo'       # pixels, whatever the size of the cell
    assert (a[bare] < 0.85).mean() < 1e-4 and a[bare].min() > 0.75   # a few antialiased pixels at petal edges are fine
    assert 0.6 < np.median(s[bare]) < 0.95
    x = c[..., 0] * meta['slot']['u_span'] * meta['slot']['cloth_m'][0] - meta['slot']['default']['x']
    y = (c[..., 1] - 0.5) * meta['slot']['cloth_m'][1] - meta['slot']['default']['y']
    inside = (np.abs(x) < 0.3) & (np.abs(y) < 0.3)
    assert (c[..., 2][inside & (a > 0.5)] > 0.5).mean() > 0.9, 'the default logo sits in the fire'


def test_page_lists_every_banner():
    html = (ROOT / 'index.html').read_text(encoding='utf-8')
    names = re.findall(r"\['(\w+)', '#", html)
    assert [f'banner_{n}_01' for n in names] == IDS


def test_page_and_readme_have_the_four_languages_in_order():
    html = (ROOT / 'index.html').read_text(encoding='utf-8')
    assert re.findall(r"\['(\w\w)', '[^#']+'\]", html) == ['en', 'ja', 'zh', 'ko']
    blocks = re.findall(r"^ (\w\w):\{(.*?)\}", html, re.M)
    assert [k for k, _ in blocks] == ['en', 'ja', 'zh', 'ko']
    keys = [re.findall(r"(?:^|',)(\w+):'", b) for _, b in blocks]
    assert len(keys[0]) == 24 and all(k == keys[0] for k in keys)
    for lang in ('', '.ja', '.zh-CN', '.ko'):
        text = (ROOT / f'README{lang}.md').read_text(encoding='utf-8')
        order = [text.index(n) for n in ('English', '日本語', '简体中文', '한국어')]
        assert order == sorted(order)


def test_unity_matches_the_sidecars_and_is_in_every_readme():
    shader = (ROOT / 'unity' / 'WarBanner.shader').read_text(encoding='utf-8')
    slot = json.loads((ROOT / IDS[0] / f'{IDS[0]}.banner.json').read_text(encoding='utf-8'))['slot']
    assert f"CLOTH = float2({slot['cloth_m'][0]}, {slot['cloth_m'][1]})" in shader
    assert f"U_SPAN = {slot['u_span']}, SHADE_UNIT = {slot['shade_unit']}" in shader
    script = (ROOT / 'unity' / 'WarBanner.cs').read_text(encoding='utf-8')
    used = set(re.findall(r'mat\.Set\w+\("(_\w+)"', script))
    assert used and all(re.search(rf'^\s*(\[\w+\] )?{p} \("', shader, re.M) for p in used), 'a property the shader does not have'
    assert (ROOT / 'unity' / 'Editor' / 'WarBannerImporter.cs').is_file()
    for lang in ('', '.ja', '.zh-CN', '.ko'):
        text = (ROOT / f'README{lang}.md').read_text(encoding='utf-8')
        assert '## Unity 6' in text and 'flag.SetLogo(' in text


def test_engines_use_the_cell_and_the_pole_tip_of_the_sidecars(pack):
    meta, (base, _, _) = pack
    (w, h), (px, py) = meta['cell'], meta['pivot']
    a = cells(base, meta)[..., 3].max(0)
    column = a[:, int(px * w) - 4:int(px * w) + 5].max(1)
    assert abs(np.where(column > 0.5)[0].max() / h - py) < 0.01, 'the pivot is not the tip of the pole'
    unity = (ROOT / 'unity' / 'WarBanner.cs').read_text(encoding='utf-8')
    x, y = map(float, re.search(r'Pivot = new Vector2\(([\d.]+)f, ([\d.]+)f\)', unity).groups())
    assert x == px and abs(1 - y - py) < 1e-6 and w == h and 'w = h,' in unity
    godot = (ROOT / 'godot' / 'war_banner.gd').read_text(encoding='utf-8')
    assert f'PIVOT := Vector2({px}, {py})' in godot and 'Vector2(height, height)' in godot
    assert f'cell = vec2({w}.0, {h}.0)' in (ROOT / 'godot' / 'war_banner.gdshaderinc').read_text(encoding='utf-8')
