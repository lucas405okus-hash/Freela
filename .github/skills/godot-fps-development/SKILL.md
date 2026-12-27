---
name: godot-fps-development
description: Develop Freela FPS as a realistic third-person mobile tactical shooter with PMC operators, detailed weapons, natural forest and mountain maps, combat animation, Android controls, and verified assets.
---

# Freela FPS — project-specific development skill

## Current product direction (authoritative)
- Engine: Godot 4.8.
- Camera/gameplay: third-person shooter (TPS); do not restore first-person gameplay.
- Combat direction: responsive mobile shooter inspired by the pacing and readability of Call of Duty: Mobile. Do not copy proprietary maps, UI, characters, or assets.
- Characters: realistic human PMC operators with detailed clothing, equipment, rigging, and combat animations.
- Map: expansive natural mountain/forest environment with ridgelines, valleys, slopes, believable terrain silhouettes, dense varied vegetation, rocks, roots, and tactical cover.
- Weapons: detailed realistic 3D weapons with correct scale, materials, attachments, and handling animations.
- Visual target: high realism; no Roblox/Minecraft look, primitive cubes, spheres pretending to be trees, empty terrain, flat green floors, or placeholder assets in player-facing scenes.

## Required project context
- Read this skill and `.github/skills/godot-gamedev/SKILL.md` before substantial changes.
- Preserve the current Godot 4.8 project and branch isolation. Do not migrate engine or renderer without an explicit reason and test.
- Android uses the Mobile renderer; Web uses Compatibility. Terrain3D platform/renderer compatibility must be tested separately.
- Do not replace the existing playable game or main branch while experimenting. Use a dedicated branch for terrain experiments and merge only after validation and visual approval.
- Preserve existing TPS controls, PMC rig, weapon, HUD, and gameplay unless the task explicitly changes them.

## Terrain and worldbuilding
- Use Terrain3D for production terrain, not a hand-built grid mesh as the final solution.
- Prefer a real heightmap with natural ridges, erosion, drainage, valleys, and varied slopes. Source it from a reproducible, license-compatible generator or asset.
- Use Terrain3D texture sets with real PBR albedo, normal, roughness, and height/AO maps where supported. Avoid stretching one flat material across the whole map.
- Build believable material zones: soil, forest floor, grass, gravel, exposed rock, wet areas, and path wear. Blend by slope, height, masks, and hand-authored paint.
- Use real licensed tree, bush, fern, grass, stump, root, and rock assets. Vary scale, rotation, species, density, and clustering; keep combat lanes and spawn areas readable.
- Use Terrain3D foliage instancing and LODs where appropriate. Do not replace detailed assets with primitive geometry to inflate object counts.
- Keep a manifest with exact asset source, creator, license, attribution, file path, and any restrictions. Never assume the repository license covers third-party assets.
- Android constraints: test the actual device profile; keep Terrain3D region count conservative (start near 128 max_regions and tune), use Godot-importable PNG/TGA textures instead of DDS, and enable ETC2/ASTC as appropriate. Android Terrain3D support is still experimental.
- Web Terrain3D support is experimental. Do not claim Web compatibility until its own export and runtime test passes.

## Rendering and performance
- Prioritize terrain silhouette, PBR response, vegetation quality, atmospheric depth, and lighting before stacking post-processing effects.
- Avoid expensive effects on mobile unless measured. Keep shadows, draw calls, texture memory, foliage density, and LOD budgets explicit.
- Keep Forward+/Mobile/Compatibility renderer differences documented. Do not assume volumetric fog or planar reflections work identically on all targets.

## Verification gates
1. Static audit: scene references, asset files, resource imports, licenses, and project settings.
2. Plugin gate: confirm Terrain3D GDExtension loads in the Linux CI runner and the Terrain3D class is registered.
3. Content gate: load the test terrain scene, confirm terrain resource and material/foliage references resolve.
4. Build gate: export Android APK and Web separately; inspect export logs and artifact sizes.
5. Visual gate: render real screenshots from the actual Terrain3D scene, inspect them, and compare terrain silhouette, texture scale/blending, vegetation composition, and depth against the agreed references.
6. Device gate: test Android APK on a real device for terrain loading, collision, frame rate, memory, and controls.
- A successful import or APK export is not proof of a working terrain scene or good visuals.
- Never claim visual quality, Android runtime, Web runtime, or gameplay is verified unless that exact test was performed.
- If a gate fails, report the exact error and fix the cause before adding more effects.

## Handoff
Report changed files, the exact workflow/test results, screenshot evidence, and what remains unverified. Do not claim a milestone is finished based only on code generation.
