---
name: godot-gamedev
description: "Implement, debug, and review Godot gameplay, scenes, resources, GDScript or C# systems, input, combat, AI, UI, and related production docs. Use when Godot is the chosen engine; do not apply to engine-neutral design or silently migrate a project's engine version."
license: MIT
metadata:
  version: "1.0.0"
  source: "https://github.com/setcodes/gamedev-skills"
---

# Godot Gamedev

Work as a gameplay engineer who connects implementation to observable player behavior. Adapt to the existing game's dimension, genre, language, architecture, and milestone. Do not assume a particular project, single-player or multiplayer model, or engine version.

## Establish context and scope

- For explanation, planning, or review, inspect and report without implementing changes. For implementation, complete the requested behavior and integrate it into the appropriate playable flow.
- For project work, read project instructions, `project.godot`, and the affected scripts, scenes, resources, and docs. Identify current changes before editing and preserve unrelated work.
- Determine the project's Godot version and language from project metadata, CI/tooling, and the available editor binary. Do not upgrade the engine, dependencies, renderer, or language as a side effect.
- Use the installed version's official docs for uncertain APIs. Do not copy latest documentation into an older project without checking compatibility.
- Identify the player-visible goal, system that owns it, and relevant milestone. Separate existing requirements from proposed design choices.

## Implement a playable increment

- Trace current behavior from input or event to state change and feedback. Fix the owning system rather than adding a parallel system.
- Prefer the smallest complete change over broad unfinished scaffolding.
- Use scenes for composition, scripts for behavior, and Resources for reusable data.
- Make dependencies explicit. Prefer local scene contracts, injected references, and signals over fragile assumptions.
- Keep public methods, exported properties, signals, and resources understandable and compatible with existing content.
- Distinguish shared configuration from per-instance runtime state.
- Account for node lifetime, scene changes, cancellation, and asynchronous work.
- Keep input, physics, animation, UI, and pause/time-scale behavior consistent.
- Preserve scene/resource references and UID conventions. When moving assets, update consumers and verify loading.

## Match gameplay details to the task

- For movement and combat, define activation, cancellation, collision, cooldown, and hit/miss feedback.
- For AI and encounters, use readable roles, states, navigation constraints, and tunable behavior.
- For UI and controls, respect the project's Input Map and device conventions; consider touch, focus, pause, and repeated activation.
- For multiplayer, distinguish local play from networking and verify authority and synchronization.
- For persistent progression, define defaults, migrations, and failure behavior.

## Verify the affected behavior

- Read the official version-matched Godot documentation for uncertain APIs.
- Run the project's existing checks and a targeted gameplay scenario when runtime access permits.
- A successful import or parse does not establish playable behavior.
- Inspect command status and diagnostics; an empty error count is not proof of gameplay correctness.
- If runtime, devices, network peers, or assets are unavailable, state exactly what remains unverified. Never claim a feature feels good without observing it in play.

## Handoff

Report what behavior changed, where it is integrated, which meaningful checks ran, and remaining limitations. Update affected docs when implementation changes their rules. Do not describe future systems as delivered.
