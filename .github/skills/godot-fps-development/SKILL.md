---
name: godot-fps-development
description: Develop this Godot 4 competitive first-person shooter with civilian characters, natural outdoor maps, realistic weapons, animation, audio, Android controls and verified assets.
---

# Godot FPS Development Skill

## Game identity
- This is a competitive first-person shooter between players.
- Characters are ordinary civilian people in casual clothing.
- Do not use soldiers, military uniforms, war themes, military bases, combat vehicles or military props.
- Avoid large urban environments. Prefer varied outdoor arenas such as fields, farms, forests, islands, quarries and isolated buildings.
- Weapons and shooting remain part of the FPS gameplay; the visual identity must not become military.
- Preserve the user's existing playable Godot base and mobile support.

## Technical rules
- Target Godot 4.x and GDScript 2.0; do not silently upgrade the engine.
- Preserve the mobile-friendly `gl_compatibility` renderer unless a deliberate compatibility/performance review justifies a change.
- Keep the project runnable from `project.godot` and its configured main scene.
- Read `.github/skills/godot-gamedev/SKILL.md` before substantial implementation.
- Prefer rigged, textured 3D characters, PBR environment assets and spatial audio over primitive placeholders.
- Record exact source, creator, license and attribution requirements for every external asset.
- Do not redistribute assets whose terms prohibit it.

## Visual priorities
1. Replace placeholder opponents with varied civilian characters wearing casual clothing.
2. Create a believable first-person view with arms, hands, weapon handling, aim, recoil and reload animation.
3. Build outdoor maps with terrain, vegetation, rocks, farm structures, island/coastal or woodland landmarks, and balanced cover.
4. Add footsteps, weapon reports, reloads, impacts, ambience and UI audio.
5. Keep geometry, texture resolution, shadows, draw calls and audio voices within Android performance budgets.

## Gameplay priorities
1. Maintain reliable first-person movement, aiming, collision and touch controls.
2. Build competitive rounds, teams, scoring and readable spawn locations.
3. Keep weapon damage, health and cooldowns configurable.
4. Improve enemy navigation and cover use for offline testing.
5. Add real multiplayer and matchmaking only after the single-player foundation is stable.

## Quality checks
- Confirm every scene resource path exists and imported assets load.
- Check GDScript syntax and Godot 4 API names.
- Ensure collision shapes match visible meshes and animation references are valid.
- Test the main scene in Godot on the target Android device before describing it as playable.
- Never claim a build or workflow succeeded without reading its result.
- If Godot runtime is unavailable, clearly state that code changes are untested.

## Current milestone
The game has a working first-person foundation confirmed by the user, placeholder weapon and HUD, and procedural maps. The current direction is a civilian competitive FPS in natural/outdoor arenas. The rural map and civilian character pipeline are still provisional and must be tested and visually reviewed.
