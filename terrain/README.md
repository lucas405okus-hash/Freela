# Terrain3D map lab

Experimental, isolated map pipeline for Freela FPS. This branch does not replace the playable TPS branch.

## Pipeline

1. **WGEN** (MIT, pinned upstream source commit) generates a 2048² EXR heightmap using broad hills, ridged mountain forms, fractal detail, fluvial erosion and thermal talus erosion.
2. **Terrain3D 1.1.0** imports the 32-bit heightmap and provides clipmap LOD, editable regions, material layers and foliage instancing.
3. **Poly Haven CC0 PBR** material sets supply the forest floor and rocky ground.
4. **Mint CC0 GLB** assets supply pine, fir, aspen and blueberry bush meshes.
5. GitHub Actions should build the generator, generate the EXR, import the Godot project, validate the Terrain3D GDExtension and publish test artifacts.

## Sources and licenses

- WGEN: https://github.com/jice-nospam/wgen — MIT. Pinned source: `7a6c61c67c80d85d52b3604d1b5c742aedd99924`.
- Terrain3D: https://github.com/TokisanGames/Terrain3D — MIT, version 1.1.0.
- Forest Ground 01: https://polyhaven.com/a/forrest_ground_01 — CC0.
- Rocks Ground 02: https://polyhaven.com/a/rocks_ground_02 — CC0.
- Pine Tree: https://mint.gg/free-3d-models/pine-tree — CC0 1.0.
- Quaking Aspen Tree: https://mint.gg/free-3d-models/quaking-aspen-tree — CC0 1.0.
- Fir Tree: https://mint.gg/free-3d-models/fir-tree — CC0 1.0.
- Blueberry Bush: https://mint.gg/free-3d-models/blueberry-bush — CC0 1.0.

## Important compatibility notes

- Terrain3D 1.1 Android support is experimental; verify on a physical Android device.
- Terrain3D Web support is experimental; Web export/runtime is a separate gate.
- Terrain3D uses packed PBR texture sets: albedo RGB + height A, normal RGB + roughness A (AO can be packed into the normal channels as documented).
- The current GitHub Actions runner allocation is failing before any workflow step starts (runner_id=0). Do not interpret that as a project compilation result.
