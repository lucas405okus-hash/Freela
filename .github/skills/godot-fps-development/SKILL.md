---
name: godot-fps-development
description: Develop and extend this Godot 4 first-person shooter project. Use for player controls, realistic 3D characters, enemy AI, weapons, maps, audio, UI, Android touch controls, asset licensing, testing and export.
---

# Godot FPS Development Skill

## Project rules
- Target Godot 4.x and GDScript 2.0; do not silently upgrade the engine.
- Preserve the mobile-friendly `gl_compatibility` renderer unless a deliberate compatibility/performance review justifies a change.
- Keep the project runnable from `project.godot` and its configured main scene.
- Read `.github/skills/godot-gamedev/SKILL.md` before substantial implementation.
- Prefer real imported models, rigged characters, PBR materials, and recorded/synthesized audio for final presentation. Procedural primitives are acceptable only as temporary placeholders or collision proxies.
- Record every external asset's exact source, creator, license, and attribution requirements before shipping it.
- A repository's top-level license does not automatically cover third-party assets. Do not redistribute assets whose terms prohibit it.

## Visual priorities
1. Replace primitive operator placeholders with a rigged, textured military character and proper animation clips.
2. Replace the primitive rifle with a licensed, correctly scaled weapon model; add first-person arms/hands, weapon sockets, aim, recoil and reload animation.
3. Replace the box-built arena with a designed environment using modular architecture, props, decals, terrain, PBR materials and coherent lighting.
4. Add real/synthesized spatial weapon, reload, movement, impact and ambience audio with separate volume controls.
5. Keep mesh complexity, texture resolution, shadow count, draw calls and audio voice counts within Android performance budgets.

## Gameplay priorities
1. Maintain a reliable first-person controller and collision.
2. Keep enemy AI readable and deterministic: detect, approach, use cover, attack, take damage, die.
3. Keep weapon damage, health and cooldowns configurable with exported properties.
4. Keep touch controls usable on Android and avoid blocking look/aim gestures.
5. Add navigation and meaningful cover before expanding enemy counts.
6. Add multiplayer only after single-player gameplay is stable.

## Quality checks
- Confirm every scene resource path exists and all imported assets load.
- Check GDScript indentation and Godot 4 API names.
- Ensure collision shapes match visible meshes and rig/animation references are valid.
- Test the main scene in Godot on the target Android device before describing it as playable.
- For Android export, configure SDK/JDK/templates without committing signing keys.
- If Godot runtime is unavailable, state that changes are untested and give the exact manual verification step.

## Current milestone
The project currently has a procedural industrial arena, a primitive first-person rifle, placeholder enemy/target geometry, and a tactical HUD with Android controls. The user confirmed the current version opens and runs on their device. The next milestone is replacing the visible placeholders with licensed production assets and real audio, then validating the result on Android. Do not describe the project as realistic or production-ready until this is done and tested.
