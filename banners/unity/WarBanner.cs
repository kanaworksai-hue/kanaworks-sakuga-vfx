// KanaWorks SAKUGA VFX - war banner with a logo slot, URP (MIT).
// Drag a banner_*_01.prefab into the scene and assign your logo, or add this to an empty object and assign the sheets.
using UnityEngine;

namespace KanaWorks.SakugaVFX
{
    [ExecuteAlways, RequireComponent(typeof(MeshFilter), typeof(MeshRenderer)), AddComponentMenu("KanaWorks/War Banner")]
    public class WarBanner : MonoBehaviour
    {
        [Header("Sheets (banner_*_01)")]
        public Texture2D sheet;
        public Texture2D coord;
        public Texture2D shade;
        [Tooltip("cloth_luma from the .banner.json, used when you repaint the cloth")]
        public float clothLuma = 0.2f;
        [HideInInspector] public Shader shader;             // a saved reference, so player builds include the shader

        [Header("Logo slot (metres on the cloth)")]
        public Texture2D logo;
        public Color logoTint = Color.white;
        [Range(0.2f, 2f)] public float logoX = 0.9f;
        [Range(-0.6f, 0.6f)] public float logoY = 0.05f;
        [Range(0.3f, 1.6f)] public float logoSize = 1f;
        [Range(-180, 180)] public float logoRotation;

        [Header("Cloth and playback")]
        [Tooltip("Repaints the cloth. Alpha is the strength, 0 keeps the original colour")]
        public Color dye = new Color(0, 0, 0, 0);
        [ColorUsage(false, true)] public Color glow = Color.black;
        [Tooltip("Height of the whole banner in metres")]
        public float height = 4.65f;
        [Tooltip("Seconds. Give several banners different values so they do not move together")]
        public float startOffset;
        [Tooltip("-1 plays by itself, 0 to 59 holds one frame (for Timeline or your own clock)")]
        public int frame = -1;
        public bool faceCamera;

        const string ShaderName = "KanaWorks/WarBanner";
        static readonly Vector2 Pivot = new Vector2(0.1025f, 0.012f);       // foot of the pole, from the lower left corner
        Mesh mesh;
        Material mat;

        void OnEnable() => Apply();
        void OnDisable() { Kill(mesh); Kill(mat); mesh = null; mat = null; }
        void OnDidApplyAnimationProperties() => Apply();

#if UNITY_EDITOR
        void OnValidate()
        {
            // a mesh must not be assigned inside OnValidate, so do it right after
            UnityEditor.EditorApplication.delayCall += () => { if (this && isActiveAndEnabled) Apply(); };
        }
#endif

        static void Kill(Object o)
        {
            if (!o) return;
            if (Application.isPlaying) Destroy(o); else DestroyImmediate(o);
        }

        /// <summary>Puts a logo on the cloth. null leaves it blank.</summary>
        public void SetLogo(Texture2D texture) { logo = texture; Apply(); }

        /// <summary>Call after changing fields from code, for example when a player picks a clan emblem.</summary>
        public void Apply()
        {
            if (!shader) shader = Shader.Find(ShaderName);
            if (!shader) { Debug.LogError("[War Banner] shader " + ShaderName + " not found. Copy WarBanner.shader too.", this); return; }
            if (!mat) mat = new Material(shader) { name = "War banner", hideFlags = HideFlags.HideAndDontSave };
            if (!mesh) mesh = new Mesh { name = "War banner", hideFlags = HideFlags.HideAndDontSave };

            float h = height, w = h * 4f / 3f, x0 = -Pivot.x * w, y0 = -Pivot.y * h;
            mesh.Clear();
            mesh.vertices = new[] { new Vector3(x0, y0), new Vector3(x0 + w, y0), new Vector3(x0 + w, y0 + h), new Vector3(x0, y0 + h) };
            mesh.uv = new[] { Vector2.zero, Vector2.right, Vector2.one, Vector2.up };
            mesh.triangles = new[] { 0, 2, 1, 0, 3, 2 };
            // facing the camera turns the quad around the pole, so the bounds must hold every direction
            mesh.bounds = faceCamera ? new Bounds(new Vector3(0, y0 + h / 2, 0), new Vector3(2 * w, h, 2 * w))
                                     : new Bounds(new Vector3(x0 + w / 2, y0 + h / 2, 0), new Vector3(w, h, 0.01f));

            mat.SetTexture("_MainTex", sheet);
            mat.SetTexture("_CoordTex", coord);
            mat.SetTexture("_ShadeTex", shade);
            mat.SetTexture("_LogoTex", logo);
            mat.SetColor("_LogoTint", logo ? logoTint : Color.clear);
            mat.SetVector("_LogoPlace", new Vector4(logoX, logoY, logoSize, logoRotation * Mathf.Deg2Rad));
            mat.SetFloat("_LogoAspect", logo ? (float)logo.width / logo.height : 1f);
            mat.SetColor("_Dye", dye);
            mat.SetFloat("_ClothLuma", Mathf.Max(clothLuma, 0.02f));
            mat.SetColor("_Glow", glow);
            mat.SetFloat("_Phase", startOffset);
            mat.SetFloat("_Frame", frame);
            mat.SetFloat("_Upright", faceCamera ? 1 : 0);

            GetComponent<MeshFilter>().sharedMesh = mesh;
            var r = GetComponent<MeshRenderer>();
            r.sharedMaterial = mat;
            r.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
        }
    }
}
