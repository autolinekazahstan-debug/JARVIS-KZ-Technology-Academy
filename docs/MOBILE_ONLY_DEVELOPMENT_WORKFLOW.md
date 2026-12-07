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


## Persistent project checkpoint — 7 December 2026

This section is the resume point if the conversation is interrupted or a new chat is opened. Re-check live GitHub state before acting; this checkpoint records the last verified state, not a claim that remote jobs are still running.

### Active work

- Repository: `autolinekazahstan-debug/JARVIS-KZ-Technology-Academy`
- Production engine decision: Godot 4.7.2. Do not switch engines without a new evidence-based comparison and explicit user approval.
- Main visual implementation PR: #19, branch `fix/neon-visual-acceptance-real-assets`. Draft; do not merge without explicit approval.
- Engine decision PR: #21, branch `decision/neon-open-engine-audit`. Draft; do not merge without explicit approval.
- Phone-first validation PR: #23, branch `mobile-first/neon-smoke-test-alignment`, based on the visual branch. Draft; do not merge without explicit approval.
- PR #23 link: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/pull/23
- PR #23 contains the Smart Home smoke-test alignment and this mobile-only workflow document. It must remain separate from production integration until reviewed.

### Last verified code and CI findings

- Baseline visual branch commit inspected: `f0f33803aaccadca9280fd5b8b692c6120ab852e`.
- Existing implementation defines eight Smart Home subtopics. The lesson mapping in `godot/scripts/main.gd` is `[8, 15, 16, 17, 18, 10, 13, 14]`.
- The prior smoke test expected only seven topics and stale lesson IDs/titles. PR #23 updates the test to match the already-implemented eight-topic catalog; it does not change app behavior.
- Earlier workflow run `47842341229` successfully generated the Blender GLB, validated its structure, imported the Godot project and launched the main scene, but the smoke test failed on the stale Smart Home assertions.
- New validation run `47854552366` was observed in progress at the last check (7 Dec 2026, approximately 15:29 UTC), executing the Blender NEON character build. Its final conclusion was not yet verified. First action on resumption: query this run and its jobs/logs; do not assume success.
- APK export/device acceptance has not been established by these findings. Do not claim a new APK is ready.

### Known blockers and acceptance rules

- The approved four-view NEON reference image is described in project documentation, but its binary image was not found in the inspected GitHub working tree. Recover/re-upload the exact approved reference before claiming exact visual comparison.
- The generated NEON GLB is a review candidate, not yet accepted as premium-quality final character. Inspect the actual Blender preview and, critically, the real Godot renderer output.
- No real Godot mobile-renderer screenshots or Xiaomi device performance/thermal measurements have been accepted yet.
- User's primary test device: Xiaomi Note 11S, 6 GB RAM, Android 13. Do not infer performance from CI or desktop renders.
- No placeholder robot, primitive geometry or unrelated asset may replace the approved NEON character.
- Missing evidence is UNKNOWN, not PASS. Do not merge PRs, change repository visibility/permissions/secrets, or publish an APK as final without explicit authorization and evidence.

### Exact resume sequence

1. Query current status of PRs #19, #21 and #23 and inspect their latest heads/diffs.
2. Query workflow run `47854552366`; if it failed, inspect the failed job logs and fix only the evidenced failure on the appropriate branch. If it passed, inspect all artifacts before proceeding.
3. Review the Blender preview/GLB against the approved character canon. Record discrepancies; do not silently redesign NEON.
4. Recover the missing approved four-view reference image from the user or an accessible Library attachment and add it to the project only after confirming it is the correct reference.
5. Set up Godot Android Editor on the Xiaomi and open a separate checkout of the project branch. Record exact editor version and whether import/run works.
6. Produce a minimal Godot scene with the real NEON GLB, intended mobile renderer, camera, lighting and floor. Capture actual in-engine screenshots on the phone.
7. Only after visual review, run/export APK through CI, install that exact artifact on the Xiaomi and record FPS/frame pacing, memory, thermal behavior, touch and stability.
8. Expand into the full NEON Visual Experience only after the first vertical slice passes. Then proceed to NEON Core, central hall, Automotive, Smart Home, NEON Lab, voice/AI, further worlds and release hardening.

### User-side setup status

At the last conversation checkpoint, the user had been asked to install Godot Android Editor. Installation and first project open were not yet confirmed. Do not assume either is complete. Termux, file manager, and optional Bluetooth keyboard/mouse setup also remain unverified.
