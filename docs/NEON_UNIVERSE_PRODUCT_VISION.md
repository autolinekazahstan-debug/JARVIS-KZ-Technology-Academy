# NEON — Product Vision, Technical Feasibility & Delivery Contract

**Decision date:** 7 December 2026  
**Project:** JARVIS KZ Technology Academy / NEON  
**Primary engine:** Godot 4.7.2  
**Primary platform:** Android  
**Status:** Product vision and implementation contract. This document records the intended direction; it does **not** claim that the described worlds, assets, effects, voice features or APK are already implemented or visually accepted.

## 1. Executive decision: can Godot deliver this?

**Yes. The complete concept described here is technically achievable in Godot 4.7.2 as an interactive Android application.** Godot can host real imported 3D characters and environments, PBR materials, animation rigs, custom shaders, particles, camera choreography, interactive objects, UI, audio, local data and Android integrations.

That is a statement about technical feasibility, not a guarantee that any implementation will automatically look premium. A high-end result depends on the quality of authored 3D assets, topology, UVs, textures, material response, lighting, composition, animation, art direction and disciplined device testing. A scene assembled from primitive placeholders does not meet this vision, even if it compiles and runs.

The project must prove visual quality through real rendered scenes and device evidence. Documentation, a successful headless test, a valid GLB, or a successful APK export alone is not visual acceptance.

### 1.1 The non-negotiable distinction

- **Engine capability:** Godot can render and coordinate the required experience.
- **Asset quality:** Blender-authored or otherwise properly licensed production assets determine much of the final visual quality.
- **Implementation quality:** scene composition, shaders, lighting, animation, interaction and performance determine whether those assets become a coherent experience.
- **Acceptance evidence:** rendered screenshots/video and on-device testing determine whether the result actually meets the standard.

No feature is considered complete merely because a node, script, animation name or menu entry exists.

## 2. Product definition

NEON is not intended to be a conventional list of lessons with a decorative 3D mascot. It is a **personal technology academy presented as a connected interactive 3D universe**.

The user enters a coherent futuristic environment, meets NEON, chooses a technology world, inspects realistic devices, learns by interacting with them, performs guided practice and retains progress locally.

The product combines four layers:

1. **A visual universe:** distinct environments connected by a consistent visual language and transitions.
2. **A character companion:** NEON guides, demonstrates, reacts and communicates.
3. **Interactive learning:** real-time 3D objects, guided steps, practice, tests and diagnostics.
4. **An extensible platform:** new worlds and devices can be added without rewriting the application shell.

## 3. Immutable NEON character canon

The approved character design remains governed by [NEON_CHARACTER_CANON.md](NEON_CHARACTER_CANON.md). This product vision does not authorize a redesign.

Preserve the approved four-view reference and all required proportions, face, eyes, shell, appendages and ornament rules. Do not replace the canonical model with a generic robot, procedural primitive assembly, low-poly placeholder or unrelated generated character.

The intended production asset pipeline is:

- author/refine the real character in Blender;
- use clean smooth geometry, appropriate bevels, UVs and texture sets;
- author physically plausible pearl ceramic, glossy black visor, cyan eyes and the approved decorative elements;
- rig only the parts that need to move;
- create and inspect the required animation clips;
- export GLB/glTF 2.0;
- import into Godot and verify materials, skeleton, animation playback, scale and framing;
- inspect the rendered character from all canonical views and in the actual app composition.

Required character states include Idle, Greeting, Listening, Thinking and Success, plus focused gestures such as looking toward a selected object and indicating an instruction target. Eye expression can use authored morph targets or independently controlled face elements if they remain faithful to the canon.

**Important:** a controller script can select and blend authored animations; it cannot invent a professional character rig or make a poor model look realistic.

## 4. Experience architecture

### 4.1 NEON Core

Build a reusable application core that owns:

- application state and navigation;
- world registry and world loading/unloading;
- camera rig and transition controller;
- NEON character instance and behavior state machine;
- input routing for touch, keyboard/gamepad during development, and voice events;
- interaction routing and focus/selection;
- lesson and practice runtime;
- local profile, progress and settings storage;
- audio/voice service interfaces;
- quality profiles and device capability selection;
- error reporting and diagnostic logging.

Worlds should be data-driven where practical. A world definition should declare its scene, theme, available objects, lessons, interactions, audio and optional voice intents. Avoid copying the same navigation, save, camera and lesson code into every world.

### 4.2 Proposed scene/module structure

The exact paths can be adapted after inspecting the current project, but the architecture should separate responsibilities:

- AppShell: boot, global navigation, settings and profile.
- NEONCore: character, state machine, camera, transitions and shared interaction services.
- WorldRegistry: catalog and loading lifecycle for thematic worlds.
- World_Automotive: car, head unit, diagnostic and media-learning interactions.
- World_SmartHome: room, smart devices and setup scenarios.
- World_AI: AI concepts, assistant demonstrations and local-model education.
- World_Electronics: components, sensors and bounded circuit exercises.
- NEONLab: practice challenges, fault-finding and simulations.
- LessonRuntime: guided instruction, checkpoints, repeat/back/next, assessment and progress.
- VoiceAdapter: platform-specific speech recognition and text-to-speech behind a stable interface.
- AIAdapter: optional local or external model integration, never required for core navigation or lessons.

This is a target architecture, not a claim that all these modules already exist.

## 5. The connected technology worlds

### 5.1 Central hub

The hub is a carefully composed 3D environment, not a flat menu with random glowing cards.

- NEON is the focal guide and remains correctly framed.
- World destinations are readable, tactile and spatially organized.
- Touch targets remain large enough for phones.
- A selected destination receives a restrained visual response.
- The camera transitions into the selected world without long or repetitive cinematic delays.
- The same design language, typography, materials, audio cues and interaction rules connect every world.

### 5.2 Automotive World

A dedicated automotive environment with a recognizable vehicle or carefully composed automotive display and a realistic 9-inch Android head unit.

Planned interactive modules:

- head-unit screen and settings walkthrough;
- Wi-Fi and Bluetooth connection learning;
- smartphone/media integration;
- navigation concepts and 3D route visualization;
- rear-camera demonstration;
- four-wheel TPMS visualization with independent values and alerts;
- audio player and equalizer training;
- diagnostic concepts and guided fault interpretation.

The user can select an object, move the camera to a deliberate inspection view, interact with relevant controls and start a guided lesson.

**Safety and scope boundary:** initial automotive features are educational simulations. They do not claim to read a real vehicle, change ECU settings, control a car, or diagnose a real fault. Real OBD-II/CAN or head-unit integrations require separately scoped hardware/software work, compatibility checks and safety review. Instructions involving vehicle operation must be presented for use while safely parked.

### 5.3 Smart Home World

A coherent, premium smart-home environment with a plum/lavender visual theme and recognizable device models.

Planned interactive devices and scenarios:

- Yandex Station Mini 3-inspired speaker model;
- YNDX-0006-inspired IR remote model;
- smart bulb;
- LED strip;
- hub and Zigbee concepts;
- room automation and routines;
- Wi-Fi setup and troubleshooting.

The 3D simulation should visibly respond to interaction: a lamp changes color and brightness, an LED strip illuminates progressively, a speaker shows a pairing/response state, and a selected device receives a camera focus.

Branded product-inspired models must be described accurately. Do not claim an exact scan or official product model when the geometry is an original reconstruction. Use only assets whose licenses permit the intended redistribution.

### 5.4 AI World

A learning environment for:

- what AI and neural networks do;
- practical assistant and agent concepts;
- speech interfaces;
- local models and privacy;
- prompt/task workflows;
- limitations, hallucinations and verification.

AI features should be modular. The academy must remain useful if no model is installed, no internet is available, or an optional model cannot run on the device.

### 5.5 Electronics World

A focused learning environment for:

- electronic components and sensors;
- basic circuit concepts;
- microcontrollers;
- input/output signals;
- simple interactive circuit exercises;
- troubleshooting and safe lab practice.

Do not imply that a visual circuit toy is a validated electrical engineering simulator. Start with bounded educational models whose behavior is explicitly defined and tested.

## 6. NEON Lab: practice instead of passive reading

NEON Lab is a major differentiator. It should let users experiment in a safe simulated environment.

Initial exercise types:

- connect virtual components in a bounded circuit;
- configure a smart-home device;
- create a simple automation scenario;
- tune a simulated equalizer;
- identify a deliberately introduced configuration fault;
- complete a device setup sequence;
- answer a diagnostic question based on observed behavior.

Each exercise needs:

- a clear learning objective;
- a deterministic starting state;
- allowed actions and validation rules;
- immediate, understandable feedback;
- a recovery path after mistakes;
- completion criteria;
- locally saved progress.

A simulation must not be presented as real hardware control or as a substitute for professional electrical/automotive work.

## 7. Interactive learning runtime

Replace passive text-only lessons with a consistent step-based runtime:

1. NEON introduces the objective.
2. The relevant object is highlighted and brought into a useful camera view.
3. One clear action is presented.
4. The user performs the action.
5. The app validates the resulting state.
6. NEON confirms success or explains the error.
7. The user explicitly chooses Next, Back or Repeat.
8. Progress is saved locally.

Do not automatically skip through instructions before the user has time to read or act. Voice narration must not force the lesson to advance. Every step must remain accessible visually and usable without sound.

Support learning, guided practice and independent practice modes. Add short assessments and achievements only after the core lesson flow is reliable.

## 8. NEON behavior and voice

NEON should react to meaningful events rather than play random idle animations.

Examples:

- face the user during greeting;
- look toward the selected device;
- point or gesture toward the next action;
- use a restrained eye/lighting response after a correct action;
- show a calm diagnostic response after an incorrect action;
- return to the prior composition when leaving a lesson;
- remain in a stable, recognizable idle state when the user is exploring.

### Voice command layer

Initial commands should be deterministic and local where feasible:

- open a named world;
- start or resume a lesson;
- repeat the current instruction;
- go to the next or previous step;
- explain the selected device;
- return to the hub;
- mute or change narration.

Russian offline speech recognition and text-to-speech must be evaluated for licensing, APK/model size, memory, latency and Android compatibility. Do not make an unverified model or large first-run download a mandatory dependency.

### Optional conversational intelligence

A local language model can later answer questions from approved academy material, explain concepts and help users navigate learning. Keep it behind AIAdapter, with:

- a no-AI fallback;
- explicit model/device compatibility checks;
- bounded context and resource use;
- no requirement for paid API keys, subscriptions, accounts or cloud infrastructure;
- clear separation between sourced lesson facts and generated explanations.

The voice command layer and a general conversational model are different features and must be tested separately.

## 9. Visual direction and production standard

The visual target is a premium, coherent, cinematic real-time 3D experience. It is not achieved by adding bloom to primitive geometry.

### 9.1 Asset-first production

Use Blender or another suitable open tool for authored assets:

- real topology and smooth silhouettes;
- deliberate bevels and edge treatment;
- UV layouts and texture sets;
- normal, roughness, metallic and other appropriate maps;
- believable material scale and detail;
- authored rigs and animation clips;
- consistent units, origins and naming;
- GLB/glTF export and import validation.

Use project-authored assets or assets with verified licenses and redistribution rights. Public visibility is not permission to package a third-party image/model.

### 9.2 PBR material discipline

Use physically plausible material responses:

- pearl ceramic must show controlled, nuanced reflections rather than flat white plastic;
- black glass must retain detail and controlled highlights rather than becoming a black hole;
- fabric must read differently from ceramic and glass;
- brushed metal, rubber, screen glass and plastics must have distinct roughness and reflectance;
- normal/roughness detail should survive close inspection on a phone.

### 9.3 Lighting and atmosphere

Use a deliberate key/fill/rim-light setup, readable shadows, controlled reflections and selective atmospheric effects. The environment should have depth and intentional composition.

Use glow, particles, scanning rings, volumetric effects and reflective floors only when they improve the scene. Effects must never conceal weak geometry or reduce readability. Each world may have its own accent palette while preserving shared visual identity.

### 9.4 Holographic interfaces

Holographic panels should be spatially anchored, legible and interactive:

- open in response to a meaningful character or user action;
- use consistent depth, perspective and restrained transparency;
- reveal actual selectable content;
- focus the selected panel without obscuring the character or scene;
- close cleanly and restore the prior state.

Avoid an uncontrolled stack of floating rectangles, tiny labels and decorative effects with no function.

### 9.5 Transitions

Create one recognizable transition language:

- short energy/scan cue;
- camera movement or portal passage;
- controlled scene fade/assembly;
- world-specific accent color;
- reliable cancellation/recovery if loading fails.

Transitions should be brief and skippable. Do not make the user watch a long cinematic every time they open a section.

## 10. Godot rendering and Android constraints

Godot 4.7.2 remains the selected engine under the separate engine decision record. The project must select the renderer based on measured target-device results, not screenshots from a desktop editor.

- Use the Godot renderer appropriate for the Android device class; verify every required effect against the selected renderer and exact engine version.
- Do not assume Forward+ effects are available or performant on the Mobile renderer.
- Build a small renderer capability test scene before committing to expensive effects.
- Use texture compression, sensible texture budgets, LODs, mesh instancing, visibility management, efficient shaders and controlled scene loading.
- Load worlds on demand and release unused heavy resources.
- Avoid excessive transparent overdraw, full-screen post-processing and unbounded particle counts.
- Provide quality profiles without changing the approved NEON design or replacing production assets with primitives.
- Measure frame pacing, memory, loading, battery use and thermal behavior on real hardware.

### Proposed initial test matrix

- portrait baseline: 720×1280;
- a narrower portrait viewport;
- the actual target phone aspect ratio;
- automotive landscape composition;
- Android export on ARM64;
- sustained interactive test, not only a short launch.

The user's Xiaomi Redmi Note 11S (6 GB RAM, Android 13) is a useful initial physical-device test target if available during acceptance. It is not a guarantee that every future Android head unit or phone has equivalent GPU capability.

Do not publish a fixed FPS or thermal claim until it has been measured. Record device, Android version, renderer, resolution, quality profile, test duration, average and worst frame time/FPS, memory and thermal observations.

## 11. Open-source and privacy rules

- Prefer free/open-source tools and libraries.
- No mandatory paid API keys, paid subscriptions, accounts, credit systems or cloud infrastructure for core academy operation.
- Verify each dependency's license, Android compatibility, maintenance state and redistribution terms before adoption.
- Keep lessons, navigation, saved progress and core simulations available offline.
- Optional online content or AI must degrade gracefully when offline.
- Do not upload user speech, learning progress or device data without a clearly scoped and disclosed feature.

## 12. Delivery plan and proof gates

Work in vertical slices. A smaller fully accepted scene is more valuable than several unfinished worlds.

### Milestone 0 — Repository and asset audit

- inspect the current Godot project, scenes, scripts, workflows and asset inventory;
- identify the real canonical NEON source asset and its availability;
- identify missing or contradictory requirements;
- confirm exact Godot version, renderer and Android export configuration;
- report blockers instead of silently substituting placeholders.

**Exit evidence:** inventory, reproducible project state, asset/license register and a short list of verified blockers.

### Milestone 1 — NEON Visual Experience

Build one dedicated production-quality scene containing:

- the approved imported NEON model;
- one carefully authored environment;
- PBR materials and intentional lighting;
- idle and greeting animation;
- one or two genuinely interactive holographic panels;
- a short transition into a second test environment;
- mobile camera framing and touch interaction.

**Exit evidence:** rendered screenshots from required character views, real-time scene recording, Godot import/animation checks, Android build and on-device inspection. No placeholder character.

### Milestone 2 — NEON Core

Implement shared state, camera, world registry, input, lesson runtime, local progress and quality profiles. Validate the core in the accepted visual scene before adding more worlds.

**Exit evidence:** repeatable navigation and state tests, saved progress restored after restart, no broken transitions and device measurements.

### Milestone 3 — Automotive World vertical slice

Implement one realistic device interaction and one complete lesson from selection through validation and saved completion. Then expand to the head unit, TPMS, media and diagnostics.

**Exit evidence:** visual inspection of the device, working touch interactions, lesson acceptance tests and Android performance results.

### Milestone 4 — Smart Home World vertical slice

Implement the room, one recognizable device, one animated response and one complete guided setup lesson. Expand device catalog only after the slice is accepted.

**Exit evidence:** device model review, correct interaction, lesson recovery/validation and Android performance results.

### Milestone 5 — NEON Lab

Add a small number of deterministic practice simulations and fault-finding exercises. Expand only when each exercise has testable rules and clear educational limits.

### Milestone 6 — Voice and optional AI

Add offline voice command evaluation first. Add optional conversational intelligence only after the app remains fully usable without it and the selected Android runtime is proven.

### Milestone 7 — Production hardening

Test all supported screen layouts, memory, loading, sustained performance, offline operation, accessibility/readability, localization, permissions and clean installation/update behavior. Create the final APK only after the visual and functional acceptance gates pass.

## 13. Mandatory acceptance checklist

A milestone is accepted only when the relevant evidence exists.

### Visual
- [ ] Canonical NEON model matches the approved reference.
- [ ] No obvious primitive placeholders are presented as final assets.
- [ ] Materials, lighting, reflections and geometry withstand close inspection.
- [ ] Camera framing and all touch targets fit the actual viewport.
- [ ] Typography is readable and does not overlap the scene.
- [ ] Character and world transitions are smooth and do not break state.
- [ ] Screenshots and a real scene recording are reviewed.

### Functional
- [ ] Every visible control performs its advertised action.
- [ ] Interactive objects have deterministic, testable state changes.
- [ ] Lessons support Next, Back, Repeat and recovery from errors.
- [ ] Progress persists locally and restores correctly.
- [ ] Offline core operation is verified.
- [ ] Voice/AI features have a working no-feature fallback.

### Android/performance
- [ ] ARM64 export succeeds from the documented project state.
- [ ] App installs and launches on a physical target device.
- [ ] Portrait and landscape compositions are inspected.
- [ ] Sustained performance and thermal behavior are measured.
- [ ] Memory and loading are measured.
- [ ] No critical runtime errors or broken resources remain.

### Release discipline
- [ ] CI results correspond to the exact source commit being presented.
- [ ] APK artifact corresponds to that exact commit.
- [ ] No older APK is presented as a new build.
- [ ] Missing evidence is marked **UNKNOWN**, never **PASS**.
- [ ] No pull request is merged without the user's explicit approval.

## 14. What is feasible, what needs assets, and what needs separate proof

| Capability | Godot feasibility | Main dependency / limitation |
|---|---|---|
| 3D worlds and camera transitions | Feasible | Authored scenes, composition and mobile performance |
| Canonical animated NEON | Feasible | Correct rigged model, materials and authored animation |
| PBR environments and holograms | Feasible | Quality assets, shaders, lighting and renderer limits |
| Interactive smart-home simulations | Feasible | Device models and deterministic interaction logic |
| Automotive learning simulations | Feasible | Device/vehicle assets and safe educational scope |
| Interactive lessons and progress | Feasible | Data model, validation rules and local storage |
| NEON Lab exercises | Feasible within defined scope | Explicit simulation rules and tested outcomes |
| Offline voice commands | Feasible with platform integration | Russian model/engine, license, size, latency and Android bridge |
| Local conversational AI | Conditionally feasible | Model size, memory, CPU/GPU/NPU support and runtime compatibility |
| Real smart-home device control | Separate integration | Supported protocols, hardware, permissions and user setup |
| Real vehicle/OBD diagnostics | Separate integration | Compatible adapter, protocol implementation and safety validation |

## 15. Explicit non-goals and prohibited shortcuts

- Do not replace the approved NEON model with a generic robot or procedural primitive assembly.
- Do not call a static image or a menu screen an interactive 3D world.
- Do not call a visual simulation real hardware control.
- Do not claim vehicle diagnostics without a real supported data source.
- Do not make cloud AI or paid services mandatory.
- Do not add effects just to make a weak scene appear more advanced.
- Do not create all worlds at once before the first vertical slice is visually accepted.
- Do not mark a feature complete from code presence alone.
- Do not deliver an APK before the exact build, visual and device acceptance gates pass.

## 16. Final product standard

The goal is a coherent, premium-feeling technology universe where NEON is a useful animated guide, worlds contain recognizable interactive objects, lessons require meaningful user actions, practice produces understandable feedback, and progress remains available offline.

**Godot is capable of implementing this product. The project's responsibility is to prove that capability one accepted vertical slice at a time.**

The first proof is not another roadmap, mockup or promise. It is a real NEON Visual Experience scene using the canonical character asset, rendered in Godot, inspected on Android and accepted against the evidence gates above.
