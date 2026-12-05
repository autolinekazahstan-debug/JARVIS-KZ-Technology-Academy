# Jarvis facial morph-target foundation

Status: implemented in source; automated verification pending.

## Approved design constraint
Jarvis remains the approved hybrid character: a friendly human male face with short dark hair and a clearly robotic graphite/silver suit with cyan lighting and restrained gold details. The approved concept sheet remains the visual source of truth.

## Current implementation
The Blender generator creates four provisional morph targets:

| Mesh | Morph target | Intended use |
|---|---|---|
| Human face | FaceSmile | Subtle cheek/smile deformation |
| Human face | FaceJawOpen | Lower-face/jaw movement foundation |
| Mouth | MouthOpen | Mouth opening for speech animation |
| Mouth | MouthSmile | Small corner lift |

The Blender validator checks source shape keys and exported GLB morph targets. The Godot smoke test checks that all four names survive GLB import.

## What this is not
- Not a complete facial rig.
- Not lip-sync or phoneme/viseme animation.
- Not blinking or eye tracking.
- Not yet a visually accepted final model.
- Not proof of Android performance.

## Acceptance gate
Accept only after a successful GitHub Actions run proves Blender validation and Godot 4.7.2 import/runtime checks, including all four morph target names. Then inspect previews against the approved concept and test actual deformation in Blender/Godot. Do not weaken checks to obtain a green build.

## Next steps
1. Confirm morph-target export and import in CI.
2. Inspect the generated five-view preview set.
3. Add controlled expression animation clips and verify playback.
4. Add viseme mapping only after the Russian voice pipeline is selected and tested.


## Handoff update — 2026-12-05

The Blender side of the four morph targets passed validation in Actions run #47523987207. Godot import validation in that run did not pass: the smoke-test GDScript contained a literal escaped newline at line 84. This was corrected in commit `a22e72e6daa914c3571947315ccfa6011c46312d`. A fresh CI run is required to prove Godot imports the four targets. Until then, Godot morph-target import is pending. Read `docs/JARVIS_3D_PRODUCTION_BLUEPRINT.md` under **Handoff ledger — 2026-12-05** before continuing; it is the single source of truth for completed work, known limitations, and next actions.
