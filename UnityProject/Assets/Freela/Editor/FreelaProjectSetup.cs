using System.IO;
using Freela;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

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
}
