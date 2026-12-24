// KanaWorks SAKUGA VFX - war banner with a logo slot, shared by the 2D and 3D shaders (MIT).
uniform sampler2D coord_sheet : filter_linear, repeat_disable;
uniform sampler2D shade_sheet : filter_linear, repeat_disable;
uniform vec4 logo_tint : source_color = vec4(1.0);
uniform vec4 logo_place = vec4(0.9, 0.05, 1.0, 0.0); // x, y, size in metres on the cloth, rotation in radians
uniform float logo_aspect = 1.0;
uniform vec4 dye : source_color = vec4(0.0);          // alpha = how much the cloth is repainted
uniform float cloth_luma = 0.2;                       // brightness of the original cloth, from the .banner.json
uniform vec4 grid = vec4(8.0, 8.0, 60.0, 30.0);       // columns, rows, frames, fps
uniform vec2 cell = vec2(512.0, 512.0);
uniform float frame = -1.0;                           // -1 plays by itself
uniform float phase = 0.0;

vec2 cell_uv(vec2 uv, float time) {
	float f = mod(max(frame >= 0.0 ? floor(frame) : floor((time + phase) * grid.w), 0.0), grid.z);
	return (vec2(mod(f, grid.x), floor(f / grid.x)) + clamp(uv, 0.5 / cell, 1.0 - 0.5 / cell)) / grid.xy;
}

vec4 banner(vec4 b, vec2 uv, sampler2D logo, float has_logo, float gamma) {
	vec3 m = texture(coord_sheet, uv).rgb;
	float s = pow(texture(shade_sheet, uv).r / 0.8, gamma);
	float bare = m.b / max(b.a, 0.001);
	float luma = pow(dot(b.rgb, vec3(0.3, 0.55, 0.15)), 1.0 / gamma);
	float sheen = pow(0.35 + 0.65 * min(luma / cloth_luma, 2.6), gamma); // keep the folds and highlights of the real cloth
	b.rgb = mix(b.rgb, min(dye.rgb * s * sheen, vec3(1.0)), clamp(bare * dye.a, 0.0, 1.0));
	vec2 at = vec2(m.r * 0.6 * 4.3, (m.g - 0.5) * 1.42) - logo_place.xy;
	float c = cos(logo_place.w), n = sin(logo_place.w);
	at = vec2(at.x * c + at.y * n, -at.x * n + at.y * c) / max(logo_place.z, 0.001);
	at *= logo_aspect > 1.0 ? vec2(1.0, logo_aspect) : vec2(1.0 / max(logo_aspect, 0.001), 1.0);
	vec2 luv = vec2(at.x + 0.5, 0.5 - at.y);
	vec2 px = fwidth(luv) + 1e-5;
	vec2 e = smoothstep(vec2(0.0), px, luv) * smoothstep(vec2(0.0), px, 1.0 - luv);
	vec4 l = textureGrad(logo, clamp(luv, 0.0, 1.0), dFdx(luv), dFdy(luv)) * logo_tint;
	b.rgb = mix(b.rgb, min(l.rgb * s, vec3(1.0)), clamp(l.a * bare * e.x * e.y * has_logo, 0.0, 1.0));
	return b;
}
