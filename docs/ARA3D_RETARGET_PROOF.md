# Ara3D retarget proof for Jarvis

Status: integration experiment, not a production character approval.

## Why this is being added

Ara 3D Gen is a free, self-hosted animation and character pipeline. The CLI can export GLB/FBX and can attempt to apply its animation library to an imported rigged GLB/FBX/VRM character. Its code is MIT; its generated MakeHuman base data is CC0; the motion clips come from the CMU Motion Capture Database. The tool supports Godot 4 through animated GLB exports.

References:
- https://github.com/olatunde85/3d-gen
- https://ara3dgen.com/docs/cli/
- https://ara3dgen.com/docs/import-characters/
- https://ara3dgen.com/docs/faces/
- https://ara3dgen.com/docs/engines/

## What the workflow does

The manual GitHub Actions workflow `.github/workflows/jarvis-ara3d-retarget-poc.yml`:

1. Builds the current editable Jarvis source GLB using the existing Blender pipeline.
2. Renders the current five-view preview set.
3. Pins Ara3D CLI to version `0.23.0` and attempts to retarget idle, walk, run, talk, wave and point onto the current Jarvis GLB.
4. If the current provisional rig is rejected, it generates a separate high-detail Ara3D benchmark character so the motion/export pipeline can still be inspected.
5. Validates GLB structure, skin joints, animation channels and uploads all evidence as a workflow artifact.

## Non-negotiable visual boundary

- `assets/character/jarvis-approved-concept.webp` remains the single visual authority.
- Ara3D's default human preset is a pipeline benchmark only. It is not Jarvis and must never be copied into the app as a replacement character.
- The current procedural Jarvis blockout remains a rejected prototype, not a production asset.
- A successful retarget/export test proves technical compatibility only. It does not prove visual quality, natural motion, face quality or Android performance.
- No APK build is triggered by this workflow.

## What must pass before Android integration

- Jarvis mesh is rebuilt to match the approved concept, with production-quality face, armor, PBR materials and correct silhouette.
- Rig has reliable humanoid mapping, skin weights and finger controls; shoulder, elbow, wrist, hip, knee and ankle deformations are inspected.
- Required clips are previewed on the actual Jarvis model: idle breathing, listening, thinking, greeting, speaking gestures and acknowledgement.
- Facial expressions, blinking and speech visemes are verified on the Jarvis face.
- Five-view stills and motion contact sheets are visually reviewed before the asset is allowed into the Godot app.
- GLB size, texture memory, draw calls and frame rate are profiled on the target Android device.

## Reproducibility

The workflow records the Ara3D CLI version, Blender version and generated artifacts. The first Ara3D run downloads its character data into the GitHub Actions cache; no API key, paid service or project secret is required.
