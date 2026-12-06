# Spectral GT RS vehicle asset

The automotive world uses the pinned [Spectral GT RS](https://github.com/JaronKBragg7337/spectral-gt-rs) GLB as a Git submodule at `godot/assets/vehicles/spectral-gt-rs`.

- Format: binary glTF 2.0 (GLB)
- Original file size: approximately 4.47 MiB
- Geometry: 258 meshes
- Materials: 23 embedded PBR materials
- Animations: four clips, including steering, doors and hood
- Orientation: authored in metres, front axis +X; rotated for a portrait-friendly three-quarter view in the academy
- Pinned upstream commit: `34499c501908818a2b08e589a7aecf963343cee7`
- License: CC0 1.0 Universal. See [SPECTRAL_GT_RS_LICENSE.txt](SPECTRAL_GT_RS_LICENSE.txt).

The imported car supplies the exterior and detailed vehicle parts. The academy's existing interactive instructional cockpit, five infotainment touch targets, lessons and guide interactions remain separate and are retained. The former procedural exterior is hidden when the GLB loads and remains as a fallback if the asset cannot be imported.

GitHub Actions checks out submodules recursively before Godot imports the project. For a local clone, use `git clone --recurse-submodules` or run `git submodule update --init --recursive`.


## Integration validation

The vehicle is loaded as a pinned Git submodule rather than copied into this repository, keeping the source attribution and upstream CC0 license intact. The Android build workflow checks out submodules recursively before importing the Godot project.

The visual integration keeps the previous procedural exterior meshes hidden as a fallback and preserves the original instructional cockpit overlay, all five named touchscreen targets, the practical lessons and portal navigation. The smoke test checks the imported model, its animation clips, and the existing cockpit interactions before APK export.
