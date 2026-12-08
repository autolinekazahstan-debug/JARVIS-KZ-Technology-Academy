# NEON Interactive Object System

Status: implemented as a first Godot prototype; runtime, Android and visual acceptance remain pending.

## Purpose

Every thematic world should use one reusable interaction contract. An object is not merely a prop: it can be selected, highlighted, framed by the camera and linked to a local lesson. The system is offline-first and does not require a remote AI API.

## Runtime contract

- `godot/scripts/eon_interactive_object.gd` defines `EONInteractiveObject`.
- Each object exposes a stable `object_id`, display name, camera focus distance and touch hit radius.
- A generated `Area3D` with a `SphereShape3D` provides mobile touch/ray selection after the hotspot enters the active scene tree.
- `selected(object_id)` is emitted on a touch or mouse click.
- `set_highlighted(true/false)` overlays the configured target mesh.
- The world emits `learning_object_selected(object_id)`; the application maps that ID to a local lesson.
- The shared first-person camera resolves a clicked Area3D back to the interactive object root, ignores non-interactive wall/floor hits, moves to a safe viewing distance, and turns toward it.
- Manual movement or looking interrupts the corresponding guided tween.

## First vertical slice: four-channel amplifier

The automotive world now has:
- the pinned CC0 Spectral GT RS GLB as the central vehicle display;
- the existing Android head-unit demonstration moved to a side station;
- a layered four-channel amplifier assembly with chassis, heatsink fins, RCA sockets, gain controls, channel terminals and labels;
- five touch-selectable learning hotspots: overview, signal inputs, channel outputs, gain/filters, and power/safety;
- five Russian-language local lessons registered in `main.gd`.

The lessons deliberately distinguish signal inputs from speaker outputs, explain that Gain is not a volume control, and defer model-specific wiring and hazardous power installation to the manufacturer's documentation and qualified installers.

## Legacy equipment removal

The old diagnostic islands, diagnostic display details, rolling oscilloscope cart, their camera collision proxies and their old smoke-test requirements have been removed from the automotive world. The head-unit dock's former diagnostic shortcut has been relabelled as sound.

## Known limitations

- The current amplifier is a detailed procedural teaching prototype, not a final photorealistic manufacturer-specific product model.
- The car GLB and amplifier need real Godot Mobile render captures and review on the target Android device.
- The greeting/task-selection menu and full guided route choreography are not yet complete.
- The camera uses collision-aware direct tween movement. A future route planner should add waypoints around obstacles for more complex scenes.
- The five amplifier lessons are the first curriculum slice. The eight-channel amplifier and other automotive equipment remain later tasks.

## Acceptance gate

Do not call this complete until:
1. Godot 4.7.x imports all assets and parses every script without errors.
2. The smoke test confirms the central vehicle, no legacy diagnostic/oscilloscope props, all five amplifier hotspots, lesson mapping and local progress.
3. The Android ARM64 debug APK exports successfully.
4. Real Mobile Renderer screenshots show the complete vehicle and amplifier from useful portrait-phone views.
5. The app is exercised on the target Android device; visual quality and camera collision are reviewed separately from headless CI.

Latest validation iteration: smoke tests now distinguish off-tree scene construction from runtime `_ready()` creation of touch Areas. This prevents a false failure in static world probes while retaining a runtime assertion that every hotspot creates its actual collision shape.
