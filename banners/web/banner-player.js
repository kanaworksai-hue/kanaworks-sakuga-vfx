// KanaWorks SAKUGA VFX - war banner player with a logo slot. WebGL2, no dependencies (MIT).
// Banner art: VFX: KanaWorks_AI (@KanaWorks_AI) - KanaWorks_AI VFX Asset License.
//
//   const banner = await Banner.load(canvas, './banner_fire_01/banner_fire_01.banner.json');
//   banner.setLogo(imageOrCanvas);                       // null = blank cloth
//   Object.assign(banner.logo, { x: 0.9, y: 0, size: 1, rotation: 0, opacity: 1, tint: null });
//   banner.draw(frame);                                   // or banner.play()

const VS = `#version 300 es
in vec2 p; out vec2 q; void main(){ q = p * .5 + .5; gl_Position = vec4(p, 0., 1.); }`;

const FS = `#version 300 es
precision highp float;
in vec2 q; out vec4 o;
uniform sampler2D base, coord, shade, logo;
uniform vec2 grid, cell, cloth; uniform float frame, uSpan, shadeUnit, clothLuma, hasLogo, opacity, rot, size, aspect;
uniform vec2 centre; uniform vec4 tint; uniform vec4 dye;
vec2 cellUV(vec2 uv){                                     // half a texel inside the cell, so frames never bleed
  float c = mod(frame, grid.x), r = floor(frame / grid.x); uv = clamp(uv, .5 / cell, 1. - .5 / cell);
  return (vec2(c, r) + uv) / grid; }
void main(){
  vec2 uv = cellUV(vec2(q.x, 1. - q.y));
  vec4 b = texture(base, uv); vec3 m = texture(coord, uv).rgb; float s = texture(shade, uv).r / shadeUnit;
  vec3 rgb = b.rgb; float a = b.a;
  if (dye.a > 0.) { float sheen = .35 + .65 * min(dot(rgb, vec3(.3, .55, .15)) / clothLuma, 2.6); rgb = mix(rgb, min(dye.rgb * s * sheen, 1.), m.b / max(a, .001) * dye.a); }
  if (hasLogo > .5) {
    vec2 at = vec2(m.r * uSpan * cloth.x, (m.g - .5) * cloth.y) - centre;      // metres on the cloth
    float c = cos(rot), n = sin(rot); at = vec2(at.x * c + at.y * n, -at.x * n + at.y * c) / size;
    vec2 luv = vec2(at.x / max(aspect, 1e-3), at.y) ; if (aspect > 1.) luv = vec2(at.x, at.y * aspect);
    luv = vec2(luv.x + .5, .5 - luv.y);
    vec2 px = fwidth(luv) + 1e-5; vec2 e = smoothstep(vec2(0.), px, luv) * smoothstep(vec2(0.), px, 1. - luv);
    vec4 l = textureGrad(logo, clamp(luv, 0., 1.), dFdx(luv), dFdy(luv)); l.rgb = l.a > .003 ? l.rgb / l.a : vec3(0.);
    l.rgb = mix(l.rgb, tint.rgb, tint.a);
    rgb = mix(rgb, min(l.rgb * s, 1.), clamp(l.a * opacity * m.b * e.x * e.y / max(a, .001), 0., 1.));
  }
  o = vec4(clamp(rgb, 0., 1.) * a, a);
}`;

const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16) / 255);

export class Banner {
  static async load(canvas, url) {
    const at = new URL(url, location.href), res = await fetch(at);
    if (!res.ok) throw new Error(`${at}: ${res.status}`);
    const meta = await res.json();
    const [base, coord, shade] = await Promise.all([meta.source, meta.slot.coord, meta.slot.shade].map(async (f) => {
      const r = await fetch(new URL(f, at)); if (!r.ok) throw new Error(`${f}: ${r.status}`);
      return createImageBitmap(await r.blob(), { premultiplyAlpha: 'none', colorSpaceConversion: 'none' });
    }));
    return new Banner(canvas, meta, { base, coord, shade });
  }

  constructor(canvas, meta, images) {
    this.canvas = canvas; this.meta = meta; this.frame = 0;
    this.logo = { x: meta.slot.default.x, y: meta.slot.default.y, size: meta.slot.default.size, rotation: 0, opacity: 1, tint: null };
    this.dye = null;                                        // '#rrggbb' repaints the bare cloth
    const gl = this.gl = canvas.getContext('webgl2', { alpha: true, premultipliedAlpha: true, preserveDrawingBuffer: true, antialias: false });
    if (!gl) throw new Error('WebGL2 is not available');
    const prog = this.prog = gl.createProgram();
    for (const [type, src] of [[gl.VERTEX_SHADER, VS], [gl.FRAGMENT_SHADER, FS]]) {
      const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s);
      if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(s));
      gl.attachShader(prog, s);
    }
    gl.linkProgram(prog); gl.useProgram(prog);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    gl.enableVertexAttribArray(gl.getAttribLocation(prog, 'p')); gl.vertexAttribPointer(gl.getAttribLocation(prog, 'p'), 2, gl.FLOAT, false, 0, 0);
    this.u = (n) => gl.getUniformLocation(prog, n);
    ['base', 'coord', 'shade', 'logo'].forEach((n, i) => gl.uniform1i(this.u(n), i));
    this._upload(0, images.base); this._upload(1, images.coord); this._upload(2, images.shade); this.setLogo(null);
  }

  _upload(unit, image, mip = false) {
    const gl = this.gl; gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
    gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, mip);          // the logo is filtered premultiplied, the sheets are straight
    gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL, gl.NONE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, image);
    for (const k of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE);
    if (mip) gl.generateMipmap(gl.TEXTURE_2D);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, mip ? gl.LINEAR_MIPMAP_LINEAR : gl.LINEAR);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
  }

  setLogo(image) {
    this.hasLogo = !!image;
    if (!image) { this.aspect = 1; return; }
    const w = image.naturalWidth || image.width || 512, h = image.naturalHeight || image.height || 512, k = Math.min(1, 1024 / Math.max(w, h));
    const c = document.createElement('canvas'); c.width = Math.max(1, Math.round(w * k)); c.height = Math.max(1, Math.round(h * k));
    c.getContext('2d').drawImage(image, 0, 0, c.width, c.height); this.aspect = c.width / c.height; this._upload(3, c, true);
  }

  draw(frame = this.frame) {
    const { gl, meta, logo, canvas } = this; this.frame = frame;
    gl.viewport(0, 0, canvas.width, canvas.height); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT);
    gl.uniform2f(this.u('grid'), ...meta.grid); gl.uniform2f(this.u('cell'), ...meta.cell); gl.uniform2f(this.u('cloth'), ...meta.slot.cloth_m);
    gl.uniform1f(this.u('frame'), Math.floor(frame) % meta.frames); gl.uniform1f(this.u('uSpan'), meta.slot.u_span); gl.uniform1f(this.u('shadeUnit'), meta.slot.shade_unit); gl.uniform1f(this.u('clothLuma'), meta.slot.cloth_luma);
    gl.uniform1f(this.u('hasLogo'), this.hasLogo ? 1 : 0); gl.uniform1f(this.u('opacity'), logo.opacity); gl.uniform1f(this.u('rot'), logo.rotation);
    gl.uniform1f(this.u('size'), logo.size); gl.uniform1f(this.u('aspect'), this.aspect); gl.uniform2f(this.u('centre'), logo.x, logo.y);
    gl.uniform4f(this.u('tint'), ...(logo.tint ? hex(logo.tint) : [0, 0, 0]), logo.tint ? 1 : 0); gl.uniform4f(this.u('dye'), ...(this.dye ? hex(this.dye) : [0, 0, 0]), this.dye ? 1 : 0);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }

  play() { const t0 = performance.now(); const tick = (t) => { this.raf = requestAnimationFrame(tick); this.draw(((t - t0) / 1000 * this.meta.fps) % this.meta.frames); }; this.stop(); this.raf = requestAnimationFrame(tick); return this; }
  stop() { cancelAnimationFrame(this.raf); return this; }
}
