// KanaWorks SAKUGA VFX - war banner with a logo slot, unlit, URP (MIT).
// base = blank banner (straight alpha) | coord = r: along the cloth, g: up the cloth, b: where bare cloth is left | shade = light on the cloth.
// coord and shade are data: import them with sRGB off (WarBannerImporter.cs does it).
Shader "KanaWorks/WarBanner"
{
    Properties
    {
        [NoScaleOffset] _MainTex ("Banner sheet", 2D) = "black" {}
        [NoScaleOffset] _CoordTex ("Coord sheet (_uv, sRGB off)", 2D) = "black" {}
        [NoScaleOffset] _ShadeTex ("Shade sheet (_shade, sRGB off)", 2D) = "white" {}
        _LogoTex ("Your logo (transparent PNG)", 2D) = "black" {}
        _LogoTint ("Logo tint", Color) = (1, 1, 1, 1)
        _LogoPlace ("Logo: x, y, size (metres on the cloth), rotation (radians)", Vector) = (0.9, 0.05, 1.0, 0)
        _LogoAspect ("Logo width / height", Float) = 1
        _Dye ("Cloth colour (alpha = strength)", Color) = (0, 0, 0, 0)
        _ClothLuma ("Brightness of the original cloth (cloth_luma in the json)", Float) = 0.2
        [HDR] _Glow ("Glow on the brightest part", Color) = (0, 0, 0, 0)
        _Grid ("Grid (cols, rows, frames, fps)", Vector) = (8, 8, 60, 30)
        _Frame ("Frame (-1 = play by itself)", Float) = -1
        _Phase ("Start offset in seconds", Float) = 0
        [Toggle] _Upright ("Turn toward the camera, stay upright", Float) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" "RenderPipeline" = "UniversalPipeline" "IgnoreProjector" = "True" "PreviewType" = "Plane" }
        Pass
        {
            Name "WarBanner"
            Tags { "LightMode" = "UniversalForward" }
            Blend One OneMinusSrcAlpha
            ZWrite Off
            Cull Off
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
            TEXTURE2D(_CoordTex); SAMPLER(sampler_CoordTex);
            TEXTURE2D(_ShadeTex); SAMPLER(sampler_ShadeTex);
            TEXTURE2D(_LogoTex); SAMPLER(sampler_LogoTex);
            CBUFFER_START(UnityPerMaterial)
                float4 _LogoTex_ST, _MainTex_TexelSize, _LogoPlace, _Grid;
                half4 _LogoTint, _Dye, _Glow;
                float _LogoAspect, _ClothLuma, _Frame, _Phase, _Upright;
            CBUFFER_END
            static const float2 CLOTH = float2(4.3, 1.42);      // metres
            static const float U_SPAN = 0.6, SHADE_UNIT = 0.8;

            struct Attributes { float4 positionOS : POSITION; float2 uv : TEXCOORD0; };
            struct Varyings { float4 positionCS : SV_POSITION; float2 uv : TEXCOORD0; nointerpolation float2 cell : TEXCOORD1; };

            Varyings vert(Attributes v)
            {
                Varyings o;
                float3 ws = TransformObjectToWorld(v.positionOS.xyz);
                if (_Upright > 0.5)
                {
                    float3 c = TransformObjectToWorld(float3(0, 0, 0)), up = UNITY_MATRIX_M._m01_m11_m21, ax = UNITY_MATRIX_M._m00_m10_m20;
                    float3 n = normalize(up), r = UNITY_MATRIX_V[0].xyz - n * dot(UNITY_MATRIX_V[0].xyz, n);
                    ws = c + normalize(r + 1e-5) * v.positionOS.x * length(ax) + up * v.positionOS.y;
                }
                o.positionCS = TransformWorldToHClip(ws);
                float f = _Frame >= 0 ? floor(_Frame) : floor((_Time.y + _Phase) * _Grid.w);
                f = fmod(max(f, 0), max(_Grid.z, 1));
                o.uv = v.uv;
                o.cell = float2(fmod(f, _Grid.x), _Grid.y - 1 - floor(f / _Grid.x));
                return o;
            }

            half4 frag(Varyings i) : SV_Target
            {
                float2 edge = _MainTex_TexelSize.xy * _Grid.xy * 0.5;      // half a pixel, so the next cell never bleeds in
                float2 uv = (clamp(i.uv, edge, 1 - edge) + i.cell) / _Grid.xy;
                half4 b = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, uv);
                float3 m = SAMPLE_TEXTURE2D(_CoordTex, sampler_CoordTex, uv).rgb;
                float s = SAMPLE_TEXTURE2D(_ShadeTex, sampler_ShadeTex, uv).r / SHADE_UNIT;
                #ifndef UNITY_COLORSPACE_GAMMA
                s = pow(max(s, 0), 2.2);                             // the shade map is display-referred
                #endif
                half bare = m.b / max(b.a, 0.001);
                float luma = dot(b.rgb, float3(0.3, 0.55, 0.15));
                float sheen = 0.35 + 0.65 * min(luma / _ClothLuma, 2.6);      // keep the folds and highlights of the real cloth
                #ifndef UNITY_COLORSPACE_GAMMA
                sheen = pow(0.35 + 0.65 * min(pow(max(luma, 0), 0.4545) / _ClothLuma, 2.6), 2.2);
                #endif
                b.rgb = lerp(b.rgb, min(_Dye.rgb * s * sheen, 1), saturate(bare * _Dye.a));
                float2 at = float2(m.r * U_SPAN * CLOTH.x, (m.g - 0.5) * CLOTH.y) - _LogoPlace.xy;
                float sn, cs; sincos(_LogoPlace.w, sn, cs);
                at = float2(at.x * cs + at.y * sn, -at.x * sn + at.y * cs) / max(_LogoPlace.z, 0.001);
                at *= _LogoAspect > 1 ? float2(1, _LogoAspect) : float2(1 / max(_LogoAspect, 0.001), 1);
                float2 luv = at + 0.5, px = fwidth(luv) + 1e-5;
                float2 e = smoothstep(0, px, luv) * smoothstep(0, px, 1 - luv);
                half4 l = SAMPLE_TEXTURE2D_GRAD(_LogoTex, sampler_LogoTex, saturate(luv), ddx(luv), ddy(luv)) * _LogoTint;
                b.rgb = lerp(b.rgb, min(l.rgb * s, 1), saturate(l.a * bare * e.x * e.y));
                half lum = max(b.r, max(b.g, b.b));
                b.rgb += _Glow.rgb * smoothstep(0.55, 1, lum) * (1 - saturate(bare));
                return half4(b.rgb * b.a, b.a);
            }
            ENDHLSL
        }
    }
    Fallback Off
}
