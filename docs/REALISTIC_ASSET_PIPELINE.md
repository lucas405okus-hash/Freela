# Realistic FPS Asset Pipeline

This file records candidate sources before any third-party files are imported. A source being listed here does not mean its assets have already been downloaded or integrated.

## Character and animation

- **Preferred realistic route:** Adobe Mixamo's SWAT Guy character plus rifle locomotion / weapon handling animations. Mixamo provides rigged characters and motion-captured animation clips. The public FPS Mode Godot project documents using these assets under Mixamo's terms, but explicitly excludes the raw model/texture files from its public repository because the terms do not allow redistribution as standalone files. Download through the official Mixamo account and keep source files out of this public repo unless the current terms explicitly allow it.
  - Official site: https://www.mixamo.com/
  - Reference project and its asset/redistribution note: https://github.com/kter1/fps-mode-public
- **Free fallback, not photorealistic:** Poly Molly's rigged Soldier character is free for commercial use under its Free License, has a Mixamo-compatible skeleton, and includes animation options. It is low-poly, so use only if the user accepts a stylized look.
  - Model: https://polymolly.dev/characters/soldier
  - License: https://polymolly.dev/license

## Environment and materials

- **PBR textures, HDRIs and props:** Poly Haven. Assets are CC0, including commercial use; record the chosen asset names and source URLs in the final manifest.
  - Library: https://polyhaven.com/
  - License: https://polyhaven.com/license
- **Modular military environment candidate:** Nolarth Military Checkpoint. The source page advertises a CC0 pack with a Godot 4 demo. Inspect package size, individual files, and mobile performance before import; do not assume all content is suitable for Android.
  - Source: https://nolarth.itch.io/militarycheckpoint

## Audio

- **Footsteps, cloth, gear handling and generic foley:** Kenney RPG Audio, CC0. Suitable as a starter layer, not as final realistic rifle recordings.
  - Source: https://kenney.nl/assets/rpg-audio
- **Impacts and physical hit sounds:** Kenney Impact Sounds, CC0. Use as a placeholder layer where appropriate; keep gunshot audio distinct and spatial.
  - Source: https://kenney.nl/assets/impact-sounds
- **Gunshots:** choose a dedicated firearm recording library only after checking the license on the original source page for every pack/file. Do not assume a demo video's sound effects are included with its code repository.

## Integration rules

1. Do not import low-poly assets as if they were photorealistic final art.
2. Do not commit Mixamo source files or any asset whose license prohibits public redistribution.
3. For every imported asset, record author, exact source URL, license/version, required attribution, local path, and any restrictions.
4. Optimize textures, LODs, mesh complexity, collision, shadows, and audio for Android.
5. Keep the current playable project intact; build the new map and operator as separate scenes, then switch over only after they load and run correctly.
6. The asset shortlist is research only. Nothing in this document should be described as already integrated.
