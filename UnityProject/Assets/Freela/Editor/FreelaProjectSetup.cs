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
        PlayerSettings.activeInputHandler = PlayerSettings.ActiveInputHandler.Both;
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
