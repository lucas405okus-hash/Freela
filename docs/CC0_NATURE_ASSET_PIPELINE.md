# Nature asset integration

This branch now supports imported real glTF tree meshes and a tiled PBR ground material.

Asset sources selected for this mobile-friendly test:
- Forest Ground 01, Rob Tuytel, Poly Haven, CC0: https://polyhaven.com/a/forrest_ground_01
- Quaternius Ultimate Nature Pack, CC0-1.0: https://quaternius.com/packs/ultimatenature.html
- License evidence for the mirrored Quaternius GLB models: https://github.com/trebeljahr/quaternius-showcase/blob/main/LICENSES.md

The GitHub Actions workflow `.github/workflows/import-licensed-nature-assets.yml` downloads the 2K albedo, OpenGL normal and roughness maps, and copies up to five tree GLBs. The game falls back to its existing procedural scenery if imported assets are absent.
