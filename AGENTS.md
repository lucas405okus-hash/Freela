# Instructions for coding agents

This repository is a Godot 4 FPS project. Before changing gameplay, visuals, audio, or scenes:

1. Read `.github/skills/godot-fps-development/SKILL.md` for project-specific constraints.
2. Read `.github/skills/godot-gamedev/SKILL.md` for the general Godot implementation and verification workflow.
3. Preserve the existing Godot 4 compatibility and mobile-friendly `gl_compatibility` renderer unless the owner explicitly approves a migration.
4. Prefer real, licensed, imported 3D assets over procedural primitive stand-ins for final characters, weapons, props, and maps.
5. Record each external asset's exact source, creator, license, and any attribution requirements in an asset manifest before shipping it.
6. Never redistribute Mixamo source files or other assets whose terms prohibit redistribution. Verify the license of each individual asset; a repository license does not automatically cover bundled third-party assets.
7. Do not claim runtime validation unless the project was actually opened and tested in Godot. If Godot is unavailable, report static checks and the exact manual test still required.
8. Optimize imported meshes, texture sizes, materials, draw calls, shadows, and audio for Android devices.

The target is a polished tactical FPS, not a low-poly placeholder demo. Build and validate in small playable increments.
