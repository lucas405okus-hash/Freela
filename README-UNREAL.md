# Freela FPS — Unreal Engine 5 prototype

This is a parallel migration branch. The original Godot branch remains untouched.

## Current prototype scope
- Unreal 5.6 C++ project scaffold.
- First-person camera and WASD/mouse movement.
- Default mobile virtual joysticks enabled as an initial touch-control baseline.
- Game mode selects the first-person character.

## Important validation status
The GitHub-hosted environment does not include Unreal Engine 5.6 or a dedicated GPU by default. A successful source/configuration check is **not** an Unreal compile or an in-engine visual test. Do not label this prototype playable until it has been built and rendered in an Unreal-enabled runner or workstation.

## Next milestones
1. Confirm the project opens and compiles in Unreal 5.6.
2. Build a rural playable test map with imported licensed assets.
3. Add a proper mobile HUD, touch controls, weapon handling, targets/AI and gameplay loop.
4. Set up reproducible Unreal build and screenshot automation on a runner with the engine installed.
5. Produce verified screenshots from the running game before promoting any milestone.

## Existing asset source
The Godot branch contains reusable source assets (GLB models, PBR textures and audio). Import compatibility and licensing must be checked asset-by-asset before use in Unreal.
