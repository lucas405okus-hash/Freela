# Freela FPS — Unreal realism and asset pipeline

This is the production direction for the Unreal migration. The goal is a believable rural FPS environment, not a blockout made from primitive shapes.

## Quality rule
Do not call a visual milestone complete because C++ compiles. Each milestone needs an Unreal Editor/runtime render captured from the actual project and visually reviewed. Keep a low-cost Android rendering profile separate from the high-quality PC preview.

## Characters
- Primary candidate: Epic MetaHuman for realistic human appearance, facial detail and a mature character pipeline.
- Build a small civilian cast (not soldiers): varied everyday clothing, believable body proportions, skin/hair materials, and distinct silhouettes.
- Retarget locomotion, idle, reactions and hit/death animations to the chosen skeleton.
- Create LODs, reduce material slots, bake/resize textures and test skin/hair on Android. MetaHuman is a visual source, not a promise that the full desktop-quality rig will run well on phones.
- Do not use single-image AI meshes as final animated humans: they lack dependable topology, skeletons and deformation.

## Weapons and first-person view
- Build/import a real game-ready weapon mesh with correct scale, UVs, PBR maps (base color, normal, roughness, metallic), separate magazine/attachments and collision.
- Use a dedicated first-person arms mesh and skeleton, weapon socket alignment, reload/fire/inspect animations, recoil, shell ejection, muzzle flash and audio.
- Candidate reference: OctavianTocan/Realistic-Assault-Rifle-Template. Its GitHub README says the actual template assets/code are obtained separately through Fab/Gumroad; do not copy assets without acquiring and checking the license.
- Do not substitute primitive boxes for the final weapon.

## Rural map
- Use Unreal Landscape + PCG for terrain, vegetation and set dressing.
- Build a coherent rural biome: rolling ground, dirt tracks, grass layers, rocks, shrubs, trees, fences, sheds/barns and distant background. Avoid an urban/warzone look.
- Prefer licensed scan-based/PBR assets from Fab and free Epic content, plus CC0 assets from reputable libraries. Record source, license and attribution requirements for every imported pack.
- Use terrain splines/landscape layers, natural clustering, density variation, collision, wind animation and ground clutter. Avoid evenly spaced trees and flat green planes.
- Candidate GitHub references: lostcrowdev/EssentialUE5PCG (MIT example project for forest/landscape PCG); SeeleAI/seele-scatter-regions (procedural village/farm scatter plugin; check its current release/license before integration).

## AI-assisted asset generation
- TRELLIS.2 is the first candidate for static props (rocks, crates, tools, sheds details) because its model weights are MIT and it can generate PBR-textured GLBs. Its documented GPU requirement is at least 24 GB VRAM; this is not something a normal GitHub Actions runner provides.
- TripoSR is a lighter MIT option for rough static-object drafts, but final assets still need Blender cleanup, UV/material checks, collision and LODs.
- Stable Fast 3D has a Stability AI Community License with a revenue threshold and enterprise-license condition; review current terms before commercial release.
- AI-generated single-image meshes are not accepted as final animated humans or mechanically accurate weapons without substantial cleanup and verification.

## Rendering and Android strategy
- PC preview: high-quality Unreal desktop renderer where available, with physically based materials, carefully tuned lighting, shadows, foliage and post-processing.
- Android: a separately optimized renderer/profile, baked or carefully limited lighting, reduced foliage density, texture budgets, LODs and device profiling.
- Epic documents Lumen on Android as experimental and limited to high-end Vulkan SM5 devices; it has significant performance cost. Do not make Lumen a baseline requirement for the Android build.
- Nanite and desktop-only visual features must not be assumed to work on the mobile renderer.

## Validation gates
1. Confirm Unreal 5.6 project compiles in a runner that actually has Unreal installed.
2. Import one representative civilian, one weapon and a small rural environment set.
3. Render close-up and gameplay camera captures from the running Unreal project.
4. Review silhouette, texture resolution, material response, scale, lighting and frame performance.
5. Only then expand to the full map and larger asset set.
6. Android packaging and device performance remain unverified until tested on an actual supported Android device.

## Licensing
Keep an asset manifest with URL, creator, license, date checked, attribution and any commercial restrictions. Never assume a GitHub repository's source-code license also covers bundled models, textures, animations or marketplace content.
