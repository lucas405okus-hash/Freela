# Freela FPS — Unity 6

This is the Unity migration workspace. The original Godot project is preserved outside this folder.

## Open
Open `UnityProject` with Unity 6000.0.60f1 or a compatible Unity 6 editor. Allow Package Manager to restore packages. The editor bootstrap creates `Assets/Freela/Scenes/FreelaArena.unity` automatically.

## First playable slice
- Procedural hilly rural ground and dirt track.
- Real GLB rural structures, civilian characters, trees and first-person rifle loaded via glTFast.
- First-person CharacterController, keyboard/mouse and touch joystick/look pad.
- Basic fire raycast, jump and reload input.
- Runtime HUD.

## Build
Use menu `Freela > Build > Android ARM64 APK` or `Freela > Build > WebGL Preview`.
Batch mode:
`Unity -batchmode -quit -projectPath UnityProject -executeMethod FreelaBuild.BuildAndroid -logFile -`
`Unity -batchmode -quit -projectPath UnityProject -executeMethod FreelaBuild.BuildWebGL -logFile -`

## Current limits
This is a vertical-slice foundation, not a finished game. No online multiplayer, matchmaking, weapon animation controller, player progression, store backend, or device performance certification exists yet. The first generated environment still needs visual inspection in Unity. The WebGL target requires the WebGL module installed in the cloud build target. Android requires the Android Build Support module and accepted SDK licenses.

The included GLB assets were already present in the Godot branch and their license records are retained in the repository. Validate model scale, rig, animation clips and materials after import.
