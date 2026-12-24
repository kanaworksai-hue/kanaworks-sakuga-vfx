shader_type canvas_item;
#include "war_banner.gdshaderinc"
uniform sampler2D logo : filter_linear_mipmap, repeat_disable;
uniform float has_logo = 0.0;
varying vec2 at;

void vertex() { at = UV; }
void fragment() {
	vec2 uv = cell_uv(at, TIME);
	COLOR = banner(texture(TEXTURE, uv), uv, logo, has_logo, 1.0);
}
