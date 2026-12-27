using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class FreelaBuild
{
    private const string Scene = "Assets/Freela/Scenes/FreelaArena.unity";

    [MenuItem("Freela/Build/Android ARM64 APK")]
    public static void BuildAndroidMenu() => BuildAndroid();

    public static void BuildAndroid()
    {
        FreelaProjectSetup.EnsureScene();
        PlayerSettings.companyName = "Freela Studio";
        PlayerSettings.productName = "Freela FPS";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.freela.fps");
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
        PlayerSettings.Android.targetSdkVersion = AndroidSdkVersions.AndroidApiLevel35;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
        PlayerSettings.colorSpace = ColorSpace.Gamma;
        EditorUserBuildSettings.buildAppBundle = false;
        EditorUserBuildSettings.androidBuildType = AndroidBuildType.Debug;
        var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
            scenes = new[] { Scene }, locationPathName = "Builds/Android/FreelaFPS-Development.apk",
            target = BuildTarget.Android, options = BuildOptions.None
        });
        if (report.summary.result != BuildResult.Succeeded) throw new System.Exception("Android build failed: " + report.summary.result);
        Debug.Log("APK created: " + report.summary.outputPath);
    }

    [MenuItem("Freela/Build/WebGL Preview")]
    public static void BuildWebGLMenu() => BuildWebGL();

    public static void BuildWebGL()
    {
        FreelaProjectSetup.EnsureScene();
        PlayerSettings.companyName = "Freela Studio";
        PlayerSettings.productName = "Freela FPS Web Preview";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.WebGL, "com.freela.fps.web");
        PlayerSettings.WebGL.compressionFormat = WebGLCompressionFormat.Gzip;
        PlayerSettings.WebGL.decompressionFallback = true;
        var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
            scenes = new[] { Scene }, locationPathName = "Builds/WebGL",
            target = BuildTarget.WebGL, options = BuildOptions.None
        });
        if (report.summary.result != BuildResult.Succeeded) throw new System.Exception("WebGL build failed: " + report.summary.result);
        Debug.Log("WebGL preview created: " + report.summary.outputPath);
    }
}
