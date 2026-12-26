---
name: godot-fps-development
description: Develop and extend this Godot 4 first-person shooter project. Use for player controls, 3D characters, enemy AI, weapons, maps, UI, Android touch controls, testing and export.
---

# Godot FPS Development Skill

## Project rules
- Target Godot 4.x and GDScript 2.0.
- Keep the project runnable from `project.godot` and `scenes/main.tscn`.
- Prefer native Godot meshes and materials for prototypes; use licensed external assets only when their source and license are recorded.
- Keep gameplay scripts in `scripts/` and scenes in `scenes/`.
- Do not claim a build or gameplay test passed unless it was actually run in Godot.

## Gameplay priorities
1. Maintain a reliable first-person controller and collision.
2. Build readable 3D characters from modular meshes before adding external models.
3. Keep enemy AI simple and deterministic: detect, approach, attack, take damage, die.
4. Keep weapon damage, health and cooldowns configurable with exported properties.
5. Add mobile touch controls before claiming the game is comfortable on Android.
6. Add cover, map boundaries and navigation before expanding enemy counts.
7. Add multiplayer only after single-player gameplay is stable.

## Quality checks
- Confirm every scene resource path exists.
- Check GDScript indentation and Godot 4 API names.
- Ensure collision shapes match visible meshes.
- Test the main scene in Godot before describing it as playable.
- For Android export, configure the Android SDK, JDK and export templates; a GitHub workflow must not store signing keys in source control.

## Current milestone
The prototype now has a procedural industrial arena, a primitive first-person rifle with basic recoil and ammunition, and a tactical HUD with Android fire/reload/jump buttons. The project still needs a real Godot 4 run on Android, imported CC0 weapon/operator/environment models, animation, audio, hit feedback, and improved enemy navigation. Do not describe it as realistic or production-ready yet.
