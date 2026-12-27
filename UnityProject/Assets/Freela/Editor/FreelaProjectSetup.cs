using System.IO;
using Freela;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

[InitializeOnLoad]
public static class FreelaProjectSetup
{
    static FreelaProjectSetup()
    {
        EditorApplication.delayCall += EnsureScene;
    }

    [MenuItem("Freela/Build/Create Starter Scene")]
    public static void EnsureScene()
    {
        EnsureUrp();
        ConfigureGroundTextures();
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        const string scenePath = "Assets/Freela/Scenes/FreelaArena.unity";
        if (File.Exists(scenePath)) return;
        Directory.CreateDirectory("Assets/Freela/Scenes");
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        var root = new GameObject("Freela_Runtime_Bootstrap");
        root.AddComponent<FreelaBootstrap>();
        EditorSceneManager.SaveScene(scene, scenePath);
        AssetDatabase.Refresh();
        Debug.Log("Freela starter scene created: " + scenePath);
    }

    private static void ConfigureGroundTextures()
    {
        ConfigureTexture("Assets/Freela/Resources/FreelaGround/albedo.jpg", TextureImporterType.Default, true);
        ConfigureTexture("Assets/Freela/Resources/FreelaGround/normal_gl.jpg", TextureImporterType.NormalMap, false);
        ConfigureTexture("Assets/Freela/Resources/FreelaGround/roughness.jpg", TextureImporterType.Default, false);
    }

    private static void ConfigureTexture(string path, TextureImporterType type, bool srgb)
    {
        var importer = AssetImporter.GetAtPath(path) as TextureImporter;
        if (importer == null) return;
        bool changed = importer.textureType != type || importer.sRGBTexture != srgb || importer.maxTextureSize != 2048;
        if (!changed) return;
        importer.textureType = type;
        importer.sRGBTexture = srgb;
        importer.maxTextureSize = 2048;
        importer.mipmapEnabled = true;
        importer.SaveAndReimport();
    }

    private static void EnsureUrp()
    {
        const string rendererPath = "Assets/Freela/Settings/FreelaMobileRenderer.asset";
        const string pipelinePath = "Assets/Freela/Settings/FreelaURP.asset";
        Directory.CreateDirectory("Assets/Freela/Settings");
        var pipeline = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(pipelinePath);
        if (pipeline == null)
        {
            var renderer = ScriptableObject.CreateInstance<UniversalRendererData>();
            AssetDatabase.CreateAsset(renderer, rendererPath);
            pipeline = UniversalRenderPipelineAsset.Create(renderer);
            AssetDatabase.CreateAsset(pipeline, pipelinePath);
            AssetDatabase.SaveAssets();
        }
        GraphicsSettings.defaultRenderPipeline = pipeline;
        QualitySettings.renderPipeline = pipeline;
    }
}
