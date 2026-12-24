shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
#include "war_banner.gdshaderinc"
uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform sampler2D logo : source_color, filter_linear_mipmap, repeat_disable;
uniform float has_logo = 0.0;

void fragment() {
	vec2 uv = cell_uv(UV, TIME);
	vec4 c = banner(texture(sheet, uv), uv, logo, has_logo, 2.2);
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
