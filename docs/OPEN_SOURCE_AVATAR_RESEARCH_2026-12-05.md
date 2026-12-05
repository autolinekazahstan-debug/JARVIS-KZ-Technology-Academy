# Open-source 3D avatar and animation audit — 2026-12-05

## Why this audit exists

The current Android candidate uses a procedural blockout character and two basic clips. That does not meet the approved Jarvis concept or the expected character-animation quality. The blockout is not a suitable final character foundation.

## Recommended primary candidate: Ara 3D Gen

Repository: https://github.com/olatunde85/3d-gen
Website: https://ara3dgen.com/
License: MIT for source code. The MakeHuman base mesh, targets, skins and proxies downloaded by setup-assets are stated as CC0 1.0. Motion-capture sources have separate terms and must be preserved/checked per asset.

Why it is relevant:
- Free, self-hostable, no account, credits or API key required for character generation/export.
- 261 built-in animations (per current README); rigged character export to GLB/FBX/OBJ.
- Can import an existing rigged GLB, glTF, VRM 0.x/1.0 or FBX and retarget its animation library to recognized humanoid skeletons.
- Supports facial blend shapes including ARKit, Character Creator and VRM expressions; docs describe blinking, expressions and lip-sync.
- Official engine guide explicitly supports Godot 4 via animated GLB.
- CLI supports reproducible headless generation and export, suitable for CI.

Important limitation for Jarvis:
- Ara's default generator produces human characters, not the approved armored sci-fi Jarvis. Do not replace the approved concept with an Ara preset.
- Best use is as an animation/retargeting and export pipeline for a separately modeled, concept-faithful Jarvis mesh, provided its humanoid rig and face shapes meet Ara's requirements.
- The docs say imported characters must be rigged and have a recognizable humanoid skeleton; required body chains include hips, head, arms, legs, hands and feet.
- The mobile browser builder documents a 50 MB character limit; CLI supports larger models, but Android runtime size/performance still needs profiling.

Key references:
- https://github.com/olatunde85/3d-gen/blob/main/LICENSE
- https://github.com/olatunde85/3d-gen/blob/main/docs/import-characters.md
- https://github.com/olatunde85/3d-gen/blob/main/docs/engines.md
- https://github.com/olatunde85/3d-gen/blob/main/docs/packs.md

## Secondary candidates

### MPFB2 — MakeHuman for Blender
Repository: https://github.com/makehumancommunity/MPFB2
Description: free/open-source human generator for Blender; MPFB2 requires Blender 4.2+.
Use: possible base-body and rigging workflow reference. It does not by itself solve the armored Jarvis design, animation library, facial performance or Android runtime. Audit exact asset and code licensing before redistributing generated assets; repository API did not expose a simple SPDX license value.

### CharacterStudio
Repository: https://github.com/M3-org/CharacterStudio
License: MIT; 402 stars observed during this audit.
Use: browser-based VRM/glTF character creation, optimization and export. Requires separate loot-assets pack. Useful as a secondary avatar-authoring reference, but not selected as the primary animation pipeline; inspect current maintenance, asset pack rights and runtime integration before adoption.

### Hanami
Repository: https://github.com/Undi95/Hanami
License: AGPL-3.0.
Use: reference implementation for VRM runtime presentation, idle breathing/blinking, expressions, gesture clips and lip-sync. It is a local-first web app/PWA with configurable backend, not a drop-in native Godot character system. AGPL obligations and separately licensed sample models/motions make direct code/asset reuse a deliberate legal decision, not an automatic copy.

### xiaoke.ai
Repository: https://github.com/Voidmort/xiaokeai-aihuman
License: Apache-2.0 for source; character models, motions, music and voices are explicitly separately licensed by their authors.
Use: architectural reference for a 3D companion stage with speech, lip-sync, expression, motion and camera performance. Desktop-first Electron/Python product; assets are not bundled and must be sourced separately. Not a drop-in Android module.

### CharacterCreator
Repository: https://github.com/kblood/CharacterCreator
License: GPL-3.0.
Use: experimental Blender/MPFB-to-GLB generator with morph targets, 53-bone rig, procedural idle/walk/run clips, blinking and face sliders. Its own status table says clothing is prototype and Godot/Unity/Unreal exports are not verified. Not selected as primary.

## Proposed technical direction

1. Freeze the current procedural blockout as a rejected prototype/reference only. Do not build the final character by adding more primitive geometry.
2. Preserve the approved Jarvis concept sheet and reference poses as the visual authority.
3. Build/import a production-quality armored humanoid mesh matching that concept. Rig it with a clean humanoid skeleton, finger/hand controls and facial blend shapes or a suitable facial rig.
4. Use Ara 3D Gen in a pinned, self-hosted Blender/Node pipeline to test retargeting and export of its free animation library onto the Jarvis rig. No paid API or mandatory key.
5. Select clips for restrained, confident, adult-like performance: idle breathing, gaze shifts, head turns, listening, speech gestures, acknowledgement, pointing and transitions. Avoid exaggerated cartoon motion.
6. Validate deformations, foot contact, hand poses, animation blending, facial expressions and lip-sync in Blender/GLB preview before importing into Godot.
7. Integrate into the Android app only after visual review of rendered turntable/contact sheets and a Godot runtime preview. Then profile on the target phone and run APK CI.
8. Audit and ship all code, model, motion, texture, voice and font licenses/attributions separately. Do not assume a repository's code license covers its downloaded sample assets.

## Decision

Ara 3D Gen is the strongest first candidate found for a no-key, free, reproducible animation/retargeting pipeline that explicitly supports Godot GLB. It is not a finished Jarvis model generator. The final character must be built to the approved concept, then use the compatible animation pipeline.

No code or assets from these candidate repositories have been copied into the app yet. This is a source and compatibility audit, not an integration claim.
