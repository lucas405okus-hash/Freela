# Instructions for coding agents

This repository is a Godot 4.8 third-person tactical shooter project. Before changing gameplay, visuals, audio, or scenes:

1. Read `.github/skills/godot-fps-development/SKILL.md` for current project-specific requirements.
2. Read `.github/skills/godot-gamedev/SKILL.md` for general Godot implementation and verification workflow.
3. For terrain, map, vegetation, or material work, also read `.github/skills/terrain3d-worldbuilding/SKILL.md`.
4. Preserve the third-person PMC direction, Android support, and Web export. Do not silently revert to first person or civilian character art.
5. Use Terrain3D for production terrain experiments. Verify its GDExtension loads before building scenes on top of it.
6. Prefer real, licensed, imported 3D assets over procedural primitive stand-ins. Record exact source, creator, license, attribution, and restrictions for every external asset.
7. Do not redistribute assets whose terms prohibit it. A repository license does not automatically cover bundled third-party assets.
8. Preserve engine version Godot 4.8 and renderer choices unless a deliberate compatibility/performance review justifies a change.
9. Do not claim runtime validation unless the project was actually opened and tested in Godot. If Godot is unavailable, report static checks and the exact test still required.
10. Optimize imported meshes, texture sizes, materials, draw calls, shadows, and audio for Android devices.

The target is a polished, realistic third-person mobile tactical shooter, not a low-poly placeholder demo. Build and validate in small playable increments.
