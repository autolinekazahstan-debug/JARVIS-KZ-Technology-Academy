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
- Welcome and home screens.
- Five learning-direction cards.
- Direction detail screen.
- Four-step introductory AI lesson.
- Local completion and sound-preference storage via `user://progress.cfg`.
- Text placeholder reserved for the approved Jarvis hybrid character.

## Automated validation
A GitHub Actions workflow is defined at `.github/workflows/godot-validation.yml`. It downloads the official Godot 4.7.2-stable Linux editor, verifies the release asset SHA-256, imports/parses the project headlessly, and starts the main scene headlessly. A defined workflow is not proof of a successful run; check the PR's Checks tab and `docs/TECHNICAL_SPIKE.md` for verified run status.

## Engine integration status
- Godot 4.7.2-stable has already been exported into a debug APK by GitHub Actions run #42; the verified artifact details are recorded in `docs/TECHNICAL_SPIKE.md`.
- The engine is integrated, but the final photorealistic Jarvis character is not yet accepted or integrated into the distributable APK.
- Keep the approved character identity, face shapes, visemes and animation contract independent from the academy UI.

## Important limitations
- The character placeholder is not a 3D model.
- No voice engine, audio playback, speech recognition, or lip-sync is connected yet.
- The sound setting currently stores a preference only; it does not play audio.
- Android export templates, Android SDK setup, APK export, and device testing have not yet been completed.
- This scaffold has not been parsed or run by the Godot editor in the current environment because the Godot executable is unavailable here.

Do not describe this scaffold as a finished app or a tested APK.
