# Freela FPS asset manifest

No third-party asset is approved for integration until its exact asset-page license is checked.
A repository's source-code license does not automatically cover bundled models, textures, animations, audio or marketplace assets.

| Asset group | Selected pipeline | Status | License / gate |
|---|---|---|---|
| Terrain, foliage, rocks and paths | Unreal Landscape + PCG; use EssentialUE5PCG as an implementation reference | Research selected; not imported | MIT applies to the example project code; independently verify every asset used |
| Civilian character | MetaHuman pipeline, then Android LOD/material reduction | Candidate; no character asset imported | Follow Epic MetaHuman and Unreal license terms for the actual use |
| First-person weapon and arms | Game-ready modular mesh, PBR maps, dedicated arms rig and animations | Specification only; no mesh imported | Obtain asset from its actual seller/source and verify commercial license |
| Static props | TRELLIS.2 for source-generated drafts, followed by Blender cleanup | Candidate only; no generated mesh committed | MIT model license; generation requires a capable GPU (documented 24 GB VRAM baseline) |
| Ground materials | Licensed PBR scans/materials with roughness and normal maps | Not imported | Prefer CC0 or explicit commercial-use license; record creator and source |

## Visual acceptance checklist
- Ground has visible, scale-correct albedo/normal/roughness detail; no flat untextured plane.
- Vegetation is clustered naturally and has multiple silhouettes, scale variation and collision.
- Character has a real skeletal mesh, rig, locomotion and at least one LOD.
- Weapon is a real mesh with correct first-person scale, materials, sockets and reload/fire animations.
- Lighting and shadows are checked in the actual Unreal viewport and gameplay camera.
- Android profile is separately profiled; desktop-only rendering features are not assumed available.
- Keep before/after screenshots from the running build with commit SHA and device/profile noted.

## Current limitation
The repository currently contains the Unreal C++ scaffold and documentation, not imported production assets or a compiled game. The native build workflow requires a self-hosted Windows runner with Unreal Engine 5.6 installed and the `UE_ROOT` environment variable. No paid runner or cloud GPU has been provisioned.
