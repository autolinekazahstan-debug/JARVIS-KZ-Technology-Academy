# Godot prototype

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

## Important limitations
- The character placeholder is not a 3D model.
- No voice engine, audio playback, speech recognition, or lip-sync is connected yet.
- The sound setting currently stores a preference only; it does not play audio.
- Android export templates, Android SDK setup, APK export, and device testing have not yet been completed.
- This scaffold has not been parsed or run by the Godot editor in the current environment because the Godot executable is unavailable here.

Do not describe this scaffold as a finished app or a tested APK.
