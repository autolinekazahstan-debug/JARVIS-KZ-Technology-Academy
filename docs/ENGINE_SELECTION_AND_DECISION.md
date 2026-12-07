# NEON: engine audit and final open-source decision

Updated: 7 December 2026

## Decision

**Keep Godot 4.7.2 as the primary NEON application engine. Do not migrate the production project to Cocos Creator or O3DE at this stage.**

This is a deliberate technical decision, not a claim that Godot has the highest theoretical rendering ceiling. NEON is an Android-first interactive application. The engine must be genuinely open, usable without a paid editor subscription or mandatory cloud account, practical to build in reproducible CI, and suitable for the target Android device range.

A replacement is justified only if a candidate demonstrates a measurable advantage on the same approved NEON scene and passes the licensing, Android build, runtime, and maintenance gates.

## Why the earlier Cocos Creator recommendation is withdrawn

Cocos Creator's engine source repository identifies the engine as MIT-licensed, but the Cocos Creator distribution also includes a **closed-source editor program** and a separate editor license agreement. The upstream repository contains that agreement alongside the MIT license. Therefore, Cocos Creator does not satisfy this project's strict requirement that the complete required development toolchain be open-source and free of restrictive editor terms.

Sources:
- Engine repository and MIT declaration: https://github.com/cocos/cocos-engine
- Editor license and terms: https://github.com/cocos/cocos-engine/blob/v3.8.9/licenses/EDITOR_license_and_terms_en.txt
- Native Android publishing documentation: https://docs.cocos.com/creator/3.8/manual/en/editor/publish/native-options

Cocos Creator must not be described as a fully open-source editor/toolchain for this project.

## Candidate comparison

| Candidate | Source/license position | Android position | NEON decision |
|---|---|---|---|
| Godot 4.7.2 | MIT; engine and editor are open source | Mature native Android export; Mobile and Compatibility renderers | **Keep as production engine** |
| O3DE | Apache 2.0 by default; third-party components have separate terms | Android target exists; current documented minimum API is 28, Android asset processing and native project generation required | Fully open candidate, but substantially heavier build/integration path and no demonstrated Android visual/performance win |
| Cocos Creator 3.8.x | Engine code MIT, but required Creator editor is closed-source under a separate agreement | Native Android export documented | Reject for strict fully-open-toolchain requirement |
| Stride | MIT | Android target exists, but editor/workflow and mobile support need additional validation | No evidence it is a better fit than Godot |
| Bevy | MIT/Apache-2.0 dual licensing | Android deployment possible, but more application/editor infrastructure must be assembled | Not a practical replacement for this existing project now |

Official references:
- Godot license: https://github.com/godotengine/godot/blob/master/LICENSE.txt
- Godot 4.7 Android export: https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html
- Godot 4.7 renderer feature overview: https://docs.godotengine.org/en/4.7/about/list_of_features.html
- Godot 4.7 mobile system requirements: https://docs.godotengine.org/en/4.7/about/system_requirements.html
- O3DE license: https://github.com/o3de/o3de/blob/development/LICENSE.txt
- O3DE supported platforms: https://docs.o3de.org/docs/welcome-guide/supported-platforms/
- O3DE Android requirements and workflow: https://docs.o3de.org/docs/user-guide/platforms/android/
- Stride source: https://github.com/stride3d/stride
- Bevy source: https://github.com/bevyengine/bevy

## Important Godot rendering limits

Godot's Mobile renderer intentionally prioritizes mobile GPU efficiency and does not expose every Forward+ feature. Do not assume desktop-only effects such as Volumetric Fog or Screen-Space Reflections are available in the Android Mobile renderer.

This does **not** prevent a high-quality NEON presentation. Use a mobile-first rendering plan:
- PBR materials with carefully authored roughness/metallic values and high-quality baked textures.
- ReflectionProbe where supported and measured; use authored reflection/environment maps or restrained planar approximations when appropriate.
- Baked or carefully limited lighting, soft shadow strategy tested on target GPUs.
- Shader-based eye animation, scan waves, restrained holograms and portal transitions.
- GPU particles only where they add visible value; strict particle and overdraw budgets.
- Quality tiers with a conservative Android baseline and optional higher settings on stronger devices.
- Preserve the approved NEON mesh, proportions, face, cyan eyes and Kazakh ornaments.

## Replacement gate

No engine migration is approved unless all of the following are demonstrated in a prototype using the same approved NEON GLB and scene:

1. The candidate's complete required editor/toolchain is open-source and usable without paid subscription, mandatory account, cloud dependency, or API key.
2. Android ARM64 debug APK builds reproducibly in CI from documented source and pinned tool versions.
3. The app launches on the intended Android baseline and the user's actual test device.
4. A side-by-side render demonstrates a material visual improvement, not just a different default look.
5. FPS, frame pacing, memory, thermal behavior, startup time, APK size, touch input and scene transitions are measured.
6. The project can preserve the approved NEON character and all required learning/application flows.
7. The migration effort and long-term maintenance burden are justified by measured benefits.

Until a candidate passes every gate, Godot remains the source of truth. Do not delete or rewrite the existing Godot project, its scenes, scripts, assets, tests, export configuration or PR history.

## Next implementation priority

Improve the existing Godot scene and character asset pipeline rather than spending time on an unproven engine migration. The first proof must be a visually inspectable, real-time Android scene using the approved NEON character. A headless parse, a generated concept image, or a successful desktop render alone is not visual acceptance.
