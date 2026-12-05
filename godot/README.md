# Godot runtime — JARVIS KZ Technology Academy

**Primary engine:** Godot 4.7.2-stable. Godot is the actual application runtime used to export the Android APK, not a decorative plugin or a separate mini-game.

- Engine decision and integration boundaries: `docs/GAME_ENGINE_DECISION.md`.
- Required runtime attribution: `godot/THIRD_PARTY_NOTICES.txt`.
- Engine source: https://github.com/godotengine/godot (MIT).

This folder contains the first source scaffold for JARVIS KZ Technology Academy.

## Open locally
1. Install the official Godot 4.7.2-stable editor (the current stable baseline selected for this project). Do not use 4.8 release candidates for the MVP validation.
2. Open `project.godot` from this folder.
3. Run the main scene.

## Current implementation
- Portrait-oriented 720 × 1280 prototype configuration.
- Immersive, full-screen 3D welcome and academy hub. The 3D stage fills the portrait viewport; dialogue and controls are layered as a compact HUD instead of a small character window above a long scrolling page.
- Five selectable glass-style direction panels, arranged as a holographic overlay with cyan/gold visual accents and subtle depth/rotation.
- Direction detail screen.
- Four-step introductory AI lesson.
- Local completion and sound-preference storage via `user://progress.cfg`.
- Full-screen Godot 3D stage with cinematic lighting, emissive holographic rings and glow. The runtime loads only `res://assets/jarvis/JARVIS_KZ_ANDROID.glb`; if the approved model is absent, it does not fabricate a character.
- The runtime accepts both canonical aliases (`JARVIS_Idle`, `JARVIS_Greeting`, `JARVIS_Point`) and Ara3D's actual clip names (`Idle`, `Wave`, `Point`). On the academy hub it plays the pointing clip when available, then returns to idle. The clip must still be visually validated on the approved Jarvis rig before the gesture can be claimed as production-ready.

## Automated validation
A GitHub Actions workflow is defined at `.github/workflows/godot-validation.yml`. It downloads the official Godot 4.7.2-stable Linux editor, verifies the release asset SHA-256, imports/parses the project headlessly, starts the main scene headlessly, and runs navigation/progress smoke tests. APK export is fail-closed: it requires a manifest-approved Android model, a matching SHA-256, and a push commit explicitly marked `[approved-model-apk]`. Manual workflow dispatch runs validation only.

## Engine integration status
- Godot 4.7.2-stable has already been exported into a debug APK by GitHub Actions run #42; the verified artifact details are recorded in `docs/TECHNICAL_SPIKE.md`.
- The engine is integrated, but the generated Ara3D candidate failed visual review and is not accepted or integrated into the distributable APK.
- The previous automatic blockout-model APK path has been removed. A placeholder/blockout model can no longer be silently packaged as the approved Jarvis character.
- Keep the approved character identity, face shapes, visemes and animation contract independent from the academy UI.

## Important limitations
- The character placeholder is not a 3D model.
- No voice engine, audio playback, speech recognition, or lip-sync is connected yet.
- The sound setting currently stores a preference only; it does not play audio.
- A production Android export is deliberately blocked until the approved high-detail Android GLB is committed, registered in `characters/jarvis-core/asset_manifest.json`, and its SHA-256 is verified.
- Headless editor import, main-scene startup and navigation/progress tests are verified through GitHub Actions. A real-device Android install, visual frame-rate check and thermal test remain outstanding.

Do not describe this scaffold as a finished app or a tested APK.
