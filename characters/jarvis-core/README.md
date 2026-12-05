# JARVIS Character Core

This directory is the durable identity and integration contract for the one canonical JARVIS character. It is deliberately independent of Ara3D, Blender, Godot import settings, and any one generated mesh.

## Non-negotiable identity rule

The approved concept and approved pose references define the character's identity. A generator may improve topology, anatomy, materials, rigging, or animation, but it may not redefine the face, silhouette, costume language, palette, age impression, or recognizable details. Never replace the approved references with a generated preview.

Canonical references:
- `assets/character/jarvis-approved-concept.webp` — primary visual identity reference.
- `assets/jarvis/poses/jarvis-greeting-pose.webp` — separate greeting-pose reference.

These are read-only source references. New poses and expression references must be added as separate files and registered in `asset_manifest.json`; they must not overwrite either canonical reference.

## What “core” means

The character core is a versioned package, not a single GLB:
1. **Identity** — immutable visual/personality identity, approved references, design constraints.
2. **Body** — high-resolution master mesh, skin, eyes, hair, teeth, hands and anatomical detail.
3. **Rig** — full body skeleton, facial rig, named semantic bones, retargeting map and rest pose.
4. **Face** — blend shapes / morph targets, 14 speech visemes, expression presets and blink/look controls.
5. **Wardrobe** — separate fitted armor/clothing meshes, material definitions and deformation bindings.
6. **Motion** — idle breathing, eye movement, micro-expressions, greeting, speaking, listening, explaining, reacting and transitions.
7. **Voice** — Russian voice profile, phoneme/viseme timing and lip-sync interface. Voice files and provider-specific implementations are replaceable; the character identity is not.
8. **Runtime adapter** — Godot scene and controller that load the approved model and expose stable signals/parameters to the Academy UI.
9. **Quality evidence** — validation reports, preview renders, animation checks, hashes and source/license provenance.

## Source of truth and versioning

- `identity.json` is the canonical identity record.
- `asset_manifest.json` records canonical references and the exact approved runtime/master assets by path, SHA-256, version and approval status.
- `runtime_contract.json` defines the stable Godot-facing interface.
- Every generated candidate is marked `candidate` until visual review against the canonical references. CI passing structural checks never means visual approval.
- Never overwrite an approved model in place. Add a new versioned asset, compare it, then update the manifest's active pointer with a documented change.
- Keep source references, master model, mobile-optimized model, rig map, textures and animation source files together as one versioned release package.
- Build artifacts with short retention are temporary evidence, not permanent character storage. Once approved, publish the package to a durable repository release or versioned asset storage and record its immutable URL and SHA-256 here.

## Planned Godot layout

```
godot/characters/jarvis/
  JarvisCore.tscn
  jarvis_core.gd
  controllers/
    jarvis_motion_controller.gd
    jarvis_face_controller.gd
    jarvis_lipsync_controller.gd
  models/
    master/                 # approved source/master model
    android/                # approved optimized runtime model
  materials/
  animation/
  rig/
  audio/
```

The layout is a target contract. Do not create placeholder model files or silently point the runtime at an unapproved candidate. The existing Academy app remains a Godot application; we are treating its character as a reusable game-grade character actor inside a game-style runtime, not writing a new rendering engine from scratch.

## Realism acceptance gate

A character version is not accepted unless all are true:
- Face and silhouette are recognizably consistent with the approved concept from front, three-quarter and side views.
- Skin has natural roughness/specular response, subtle tonal variation and believable subsurface response; no flat grey/plastic look.
- Eyes have correct wet highlights, iris detail, eyelids, blinking and stable gaze.
- Hair has a believable hairline and strand/clump detail, not a flat helmet.
- Hands, fingers, ears, neck and clothing intersections are inspected at close range.
- Armor fits the body in neutral pose and deforms without floating, clipping or rigid sliding in motion.
- Full-body and facial animation are visibly active in the actual Android runtime.
- Speaking includes synchronized jaw, lips, cheeks and eyes; idle includes subtle breathing, gaze shifts, blinks and micro-movements.
- Mobile frame-time, memory and thermal behavior are measured on the target Android class.
- Visual review is recorded separately from automated structural validation.

## Current checkpoint

Ara3D Gen 0.23.0 is the pinned candidate generator. The fitted-armor prototype is experimental. No generated face or armor preview has been visually approved, and no new APK should be treated as a product build until the above gates are met.


## APK packaging policy: quality over minimum size

The user explicitly prioritizes a visually convincing, fully animated JARVIS over a tiny APK. Do not impose an arbitrary small APK size budget and do not strip identity-critical assets merely to reduce package size.

Package locally in the Android application where technically feasible:
- approved high-detail Android character GLB and required textures/material maps;
- full body rig and facial rig / morph targets;
- essential animation clips (idle, greeting, listening, thinking, explaining, speaking, reactions);
- hair, eye and skin assets required for the approved look;
- Russian voice assets when licensing and storage permit, plus phoneme/viseme data;
- runtime controllers and shaders.

Keep a high-quality master source package separate from the Android-optimized runtime package. Optimization is allowed only when visual and motion quality remain demonstrably acceptable. Use measured texture compression, mesh LODs and animation compression, but never remove facial motion, reduce the face to a generic substitute, or replace the approved character with a low-detail proxy solely to hit an arbitrary size target.

No fixed APK ceiling is defined. Report actual APK/AAB size, installed size, download size, RAM/VRAM use, startup time, frame time and thermal behavior. Large package size is acceptable if it delivers a materially better offline experience and remains installable and stable on the target Android device class. Split delivery or asset downloads may be considered only if the user later approves that trade-off; offline-first packaged assets are preferred for the core character.

APK release gate: install on a real Android device, verify all required character assets are present locally, launch without fetching missing core assets, verify full-body and facial animation, and inspect visual quality. A successful build alone is not acceptance.
