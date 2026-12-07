# NEON mobile-only development workflow

**Constraint:** the project is developed and tested with an Android phone as the only local computer. The primary device is the user's Xiaomi Note 11S (6 GB RAM, Android 13). No desktop PC is assumed.

## Operating model

- GitHub is the source of truth for project files, branches, reviews, build logs and generated artifacts.
- Godot 4.7.2 remains the production engine. The Android editor is an optional on-device editor and inspection tool, not the only build environment.
- Termux is used for Git, file operations and lightweight command-line checks when needed. Do not require compiling Godot or Blender from source on the phone.
- GitHub Actions performs repeatable desktop-side CI tasks such as Blender asset generation, GLB validation, Godot headless import/runtime checks and Android export when workflow prerequisites are available.
- The Android phone is the final target device for visual, touch, performance, thermal and APK-install checks.

## Local phone setup

1. Install the official Godot Android Editor from the Godot download page or the official Android distribution linked there. Confirm the exact editor version before opening the project.
2. Install Termux from its official distribution source. Use it for Git and lightweight tooling; do not install untrusted binary bundles.
3. Install a file manager capable of handling ZIP, GLB, PNG and APK files.
4. A Bluetooth keyboard and mouse are recommended for editing in Godot, but are not mandatory.
5. Keep sufficient free storage. Avoid keeping multiple extracted copies of the project and large build artifacts.
6. Open the existing project from a writable local folder. Do not edit the only copy: clone/check out a dedicated branch first.

## Important Godot Android Editor limitations

- The Android editor supports editing and running 2D/3D projects, but it is an early-access workflow and its desktop-style interface is not optimized for a small phone display.
- Forward+ is not the recommended renderer for the Android editor itself. The project runtime renderer must be evaluated separately on the target phone.
- Editor availability does not prove that every desktop plugin, import tool or export path works on the phone.
- If a specific task is too cumbersome or unsupported on Android, keep the project source in GitHub and use a reproducible GitHub Actions job or a genuinely free/open remote tool. Do not silently introduce a mandatory paid cloud workstation.

## 3D asset pipeline without a local PC

1. Preserve the approved NEON four-view reference and docs/NEON_CHARACTER_CANON.md as the visual source of truth.
2. Prefer the existing Blender Python source pipeline at godot/tools/build_neon_character.py when it passes CI and visual review. Blender can run on GitHub-hosted CI; it does not need to run on the phone.
3. For externally sourced/generated assets, check the actual license, file provenance, topology, materials, rig, animation clips, scale and GLB import before integration. Unknown license or unverified origin means blocked.
4. Download generated GLB and preview artifacts to the phone for inspection. A valid GLB header or passing structural test does not establish visual acceptance.
5. Do not substitute generic low-poly robots, primitive meshes or a model that conflicts with the approved NEON canon.

## Development and build loop

1. Inspect the current GitHub branch, commit, diff and workflow state.
2. Make one focused change on a dedicated branch.
3. Run static checks and Godot import/runtime validation in GitHub Actions.
4. Generate and upload review artifacts (GLB, turntable/four-view render, screenshots and logs).
5. Inspect the actual images on the phone against the approved reference.
6. Export an APK in CI only after the project validation gates pass.
7. Install that exact APK on the target phone and check layout, touch interaction, frame pacing, memory use, heat and stability.
8. Record the commit SHA and workflow run for every accepted result.
9. Keep PRs Draft and unmerged until the user explicitly approves. Missing evidence is UNKNOWN, not PASS.

## NEON quality gates

- The canonical character silhouette, visor, eyes, proportions and approved ornament state must remain unchanged unless the user explicitly authorizes a design change.
- The main scene must render through the intended Godot mobile renderer, not merely pass a headless test.
- Real Godot screenshots are required for visual acceptance. Blender renders are useful asset reviews but are not substitutes for in-engine screenshots.
- Phone screenshots/video are required for on-device acceptance. CI export alone is not device acceptance.
- Performance is evaluated on the actual target device. Do not invent FPS, memory or thermal measurements.
- A missing approved binary reference or required production asset remains a blocker; do not replace it with a placeholder.

## First vertical slice

The first phone-only proof is deliberately small:

1. Open the current Godot project in the Android editor, if compatible.
2. Confirm the generated NEON GLB imports and renders in a minimal scene.
3. Inspect the canonical front, side, rear and three-quarter views.
4. Run the same project through CI using Godot 4.7.2.
5. Install a CI-exported APK only if all automated gates pass.
6. Capture actual phone screenshots/video and record performance observations.

Only after this vertical slice is proven should the team expand the Visual Experience and add further worlds.
