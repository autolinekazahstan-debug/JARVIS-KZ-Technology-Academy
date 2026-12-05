# JARVIS KZ — realistic character rebuild

Status: candidate-generation pipeline added; not yet visually accepted or installed in the Godot runtime.

## Why the old model is rejected

The previous Blender script builds the visible body from primitive spheres and cubes. It is useful as a rig regression fixture, but it cannot produce believable anatomy, skin, hair, eyes, facial topology or realistic deformation. It must not be treated as the production character.

## New source of truth

- Character definition: `characters/jarvis-kz.ara-character.json`
- Generator: Ara 3D Gen CLI, pinned to `0.23.0`
- Character data: MakeHuman CC0 assets fetched by Ara3D's normal asset setup/cache.
- Master export: high detail, full 163-bone rig, face bones, facial morphs, selected idle/locomotion/emote animation groups.
- Android candidate: medium detail, full rig, smaller animation set.
- Preview: Blender Eevee studio renders, front and three-quarter.
- Validation: GLB header/length, meshes, triangle data, materials, embedded textures, skin joints, animation channels and morph target sets.

## Visual direction to preserve

Jarvis remains the approved human-faced AI mentor wearing a premium graphite/titanium exosuit with restrained cyan light and warm gold accents. Preserve the approved concept sheet and the two separately stored reference poses. The generic Ara3D preset is only a procedural starting point for a realistic human base; it is not the final Jarvis design and must not replace the concept.

## Quality gates

1. Generate and validate high-detail and Android-detail GLBs.
2. Inspect front and three-quarter renders against the approved concept.
3. Fit custom Jarvis armor panels to the generated body and weight them to the actual Ara3D skeleton. Avoid floating primitive blocks.
4. Check face likeness, eyes, hairline, skin texture, hands, feet, shoulder/elbow/wrist/hip/knee/ankle deformation, foot contact, and facial animation.
5. Test the Android-detail asset in Godot on a phone-sized viewport and measure frame time and memory.
6. Only after visual review, integrate the accepted GLB into the app and build a new APK.

## Guardrails

- No generated character replaces the approved concept automatically.
- No third-party code is executed from untrusted sources; Ara3D remains pinned and its MIT/CC0 asset terms are recorded.
- The master high-detail model is for art review and source quality; the medium model is the Android performance candidate.
- No APK is built by this workflow.
- PRs remain drafts until the user explicitly approves the visual result.
