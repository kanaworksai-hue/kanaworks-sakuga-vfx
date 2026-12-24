// Import settings for the banner sheets, and a ready prefab next to every .banner.json (MIT).
// coord and shade are data (sRGB off), nothing is mip-mapped.
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEngine;

namespace KanaWorks.SakugaVFX.EditorTools
{
    public class WarBannerImporter : AssetPostprocessor
    {
        const string Sidecar = ".banner.json";
        static readonly Regex SheetName = new Regex(@"/banner_[a-z]+_\d\d(_uv|_shade)?\.png$");

        [System.Serializable] class Slot { public string coord = "", shade = ""; public float cloth_luma = 0.2f; }
        [System.Serializable] class Info { public string id = "", source = ""; public Slot slot = new Slot(); }

        void OnPreprocessTexture()
        {
            var m = SheetName.Match(assetPath);
            if (!m.Success) return;
            var t = (TextureImporter)assetImporter;
            string kind = m.Groups[1].Value;
            t.textureType = TextureImporterType.Default;
            t.sRGBTexture = kind == "";
            t.alphaIsTransparency = kind == "";
            t.mipmapEnabled = false;
            t.npotScale = TextureImporterNPOTScale.None;
            t.wrapMode = TextureWrapMode.Clamp;
            t.filterMode = FilterMode.Bilinear;
            t.maxTextureSize = 4096;
            t.textureCompression = kind == "_uv" ? TextureImporterCompression.Uncompressed : TextureImporterCompression.CompressedHQ;
        }

        static void OnPostprocessAllAssets(string[] imported, string[] deleted, string[] moved, string[] movedFrom)
        {
            var found = new List<string>();
            foreach (var p in imported) if (p.EndsWith(Sidecar, System.StringComparison.OrdinalIgnoreCase)) found.Add(p);
            if (found.Count > 0) EditorApplication.delayCall += () => { foreach (var p in found) BuildPrefab(p, false); };
        }

        [MenuItem("Tools/KanaWorks War Banners/Rebuild prefabs")]
        public static void RebuildAll()
        {
            foreach (var guid in AssetDatabase.FindAssets("t:TextAsset", new[] { "Assets" }))
            {
                var p = AssetDatabase.GUIDToAssetPath(guid);
                if (p.EndsWith(Sidecar, System.StringComparison.OrdinalIgnoreCase)) BuildPrefab(p, true);
            }
        }

        /// <summary>Makes banner_x_01.prefab next to banner_x_01.banner.json. An existing prefab is kept unless overwrite is set.</summary>
        public static GameObject BuildPrefab(string sidecar, bool overwrite)
        {
            if (!File.Exists(sidecar)) return null;
            var info = JsonUtility.FromJson<Info>(File.ReadAllText(sidecar));
            string dir = Path.GetDirectoryName(sidecar).Replace('\\', '/') + "/", path = dir + info.id + ".prefab";
            if (!overwrite && File.Exists(path)) return AssetDatabase.LoadAssetAtPath<GameObject>(path);
            var sheet = AssetDatabase.LoadAssetAtPath<Texture2D>(dir + info.source);
            var shader = Shader.Find("KanaWorks/WarBanner");
            if (!sheet || !shader) { Debug.LogWarning("[War Banner] " + sidecar + ": sheet or shader missing, no prefab made"); return null; }
            var go = new GameObject(info.id);
            go.SetActive(false);                             // nothing is built until the prefab is placed
            try
            {
                var b = go.AddComponent<WarBanner>();
                b.sheet = sheet;
                b.coord = AssetDatabase.LoadAssetAtPath<Texture2D>(dir + info.slot.coord);
                b.shade = AssetDatabase.LoadAssetAtPath<Texture2D>(dir + info.slot.shade);
                b.clothLuma = info.slot.cloth_luma;
                b.shader = shader;
                var prefab = PrefabUtility.SaveAsPrefabAsset(go, path);
                using (var edit = new PrefabUtility.EditPrefabContentsScope(path)) edit.prefabContentsRoot.SetActive(true);
                return prefab;
            }
            finally { Object.DestroyImmediate(go); }
        }
    }
}
