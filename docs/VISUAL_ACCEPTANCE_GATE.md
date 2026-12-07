# NEON Visual Acceptance Gate

This checklist is mandatory for every Android APK presented as an accepted build. A successful compile alone does not make the visual work complete.

## 1. Opening cosmic wallpaper

- Use the 2K vertical crop of the Hubble Trifid Nebula image (NASA/ESA, public domain) and animate it with the offline UV-flow shader.
- The wallpaper must cover the full viewport at the actual device aspect ratio. Preserve source aspect ratio and crop deliberately; never stretch the image or leave black bars.
- No procedural star dots, scattered points, random particles, circle/ring effects, or cheap starfield substitutes.
- The current workflow downloads the immutable Wikimedia upload URL, verifies its published SHA-1, crops it to 2160×3240, and embeds it in the APK. Runtime internet, API keys, registration, paid services, and credit-based generators are prohibited. The source image is not yet committed to the repository, so fully offline CI remains a follow-up requirement.
- The animated shader fallback must also remain free of star/particle substitutes.

## 2. Approved academy interior

- Use the exact photo approved by the user on 6 December 2026.
- Canonical resource path: `godot/assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp`.
- Preserve the spatial composition, Astana/Bayterek panorama, learning panel/book on the left, plants, furniture, reflective floor, and cyan round pedestal. Use clean architectural surfaces without ornamental patterns or decorative motifs.
- Fill the viewport without stretching, bars, or fragments.
- Do not replace the approved photo with a procedural room or generated lookalike.
- The original photo is a composition reference only. Do not copy decorative motifs onto the robot or into the active room design. The active room should use clean, restrained architectural surfaces.
- If the exact source photo is not available, keep the room requirement blocked. Do not pretend the cosmic stage is the approved interior.

## 3. NEON character

- Canonical visible name: **NEON / НЕОН**. Do not call the character EON, Eon, or Taras in user-facing text.
- Pearl-white rounded shell, separate rounded head, glossy black oval face, cyan expressive eyes, and smooth white side greeting petals/fins. No ornaments or decorative markings on the robot.
- Keep the entire robot uniformly pearl-white apart from the glossy black visor, cyan eyes and hidden mechanical joints. No medallions, scrolls, decals, colored trim, logos or lettering on the robot.
- NEON greets in place above the pedestal. Camera framing stays fixed; no camera dolly/zoom toward the viewer and no character approach/departure from the pedestal.
- Small facial and greeting-petal animations are allowed. Avoid large body translation.

## 3A. Real NEON model asset gate

- The procedural GDScript mesh is a temporary prototype only and cannot pass final acceptance.
- Required packaged asset: `godot/assets/models/neon_character.glb`.
- The imported scene must expose `ImportedNEONModel`, preserve the approved pearl-white shell / glossy black oval face / cyan expressive eyes, and provide a rig or separately controllable facial/gesture parts for greeting animation.
- If the asset or imported node is absent, CI must stop before Android export.

## 4. Automotive theme: universal 9-inch Android head unit

- Use a generic universal Android head unit with a wide 9-inch landscape display, black glass/bezel, short rear 1-DIN chassis, mounting ears, cooling ribs and rear connector bank. The user approved a comparable 9-inch Android unit rather than waiting for an exact TEYES CC3 model.
- Public non-official visual references: RideoFrenzy 9-inch Maruti Dzire Android infotainment listing (front/back/side montage) and the CUSP CV-9213 9-inch Android head-unit manual mirrored on Manuals.plus (front views and installation diagrams). Reference only; third-party photos are not packaged.
- RideoFrenzy: https://rideofrenzy.com/maruti-dzire-2017-2023-9-inch-android-infotainment-system-11563.html
- Manuals.plus CUSP CV-9213 manual: https://manuals.plus/asin/B0999G8KK9.pdf
- Additional 9-inch floating-screen construction reference: https://manuals.plus/ae/1005005186250049
- Target model is an original project-authored generic reconstruction, not an exact replica or vendor scan. Approximate visual envelope 228 × 130 mm (not a measured specification); active display 16:9, 1920 × 1080, 9-inch diagonal.
- Required asset: `godot/assets/models/android_head_unit_9inch.glb`. Original geometry authored for this repository and released under CC0 1.0. Godot node: `Android_9inch_ImportedModel`.
- Screen UI is project-designed and may use a TEYES-inspired visual language, but the physical unit must not be labeled as an actual TEYES model.
- Do not use official TEYES/vendor images as reference-photo sources. Do not package third-party reference photos.
- The imported GLB must pass Godot import and smoke tests before APK acceptance.

## 4A. Phone-safe automotive and smart-home layouts — 7 December 2026

- Automotive controls (Wi-Fi, Bluetooth, navigation, settings, media and diagnostics) must be arranged as six compact circular touch targets in a centered dock BELOW the landscape head-unit display. No controls or labels may be clipped at the left/right screen edges.
- The automotive composition must preserve the 16:9 head-unit screen and fit the complete unit plus lower control dock inside the portrait phone viewport with visible safe margins.
- Smart-home shortcuts must use a compact two-column grid within the portrait safe area; do not place them in a single wide row.
- NEON must be lowered and scaled down on the smart-home screen so the complete head, face, body and side petals remain visible. The character must not cover the device models or their labels.
- Replace ambiguous generic smart-home primitives with recognizable, original 3D product-inspired models: a low circular black Yandex Smart Remote puck (YNDX-0006 form), and a fabric-covered Yandex Station Mini 3 speaker with a dark top, illuminated Alice ring and front LED display.
- Public visual references checked: Yandex Smart Remote product imagery and Yandex Station Mini 3 product imagery. The models in the app are original project geometry; retailer product photos are reference material only and are not copied into the APK without redistribution permission.
- Required runtime checks: all six car controls are centered below the screen; smart-home remote and speaker nodes exist; the smart-home grid uses two columns; NEON's theme-specific position and scale are explicitly asserted.
- Before calling an APK visually accepted, inspect screenshots at the actual phone aspect ratio and at least one narrower portrait ratio. Check the entire character silhouette, every icon and every label against the viewport edges. A successful headless launch is necessary but not sufficient; it does not replace a visual screenshot review.
- Headless acceptance must also project every automotive hotspot and every smart-home shortcut through the active camera and assert that each point remains inside the runtime viewport rectangle.

## 5. Android launcher icon

- Use the original project-authored SVG icon set in godot/assets/icons/, not the default Godot/Android icon.
- Main icon: 512×512 SVG; adaptive foreground, background, and monochrome: 432×432 SVG each. Godot imports the vector assets for Android export.
- CI validates all four SVG files before Godot import.
- Check round/squircle masks at small sizes; the face must not be clipped.
- Launcher artwork is original in-repository SVG. No Kolbo, BiRefNet, paid generator, credit-based service or image CDN is part of the workflow.

## 6. Quality, performance, and licensing

- Quality takes priority over APK size. A 300–700 MB APK is acceptable if the visual quality warrants it.
- Do not reduce model detail, texture resolution, wallpaper resolution, or animation quality just to make the APK smaller.
- Optimize loading, memory, and FPS without visible quality loss.
- Free/open-source-first: no mandatory paid subscriptions, paid API keys, registration, or cloud infrastructure.
- Record the source, license, and redistribution rights for every external asset. Publicly visible does not automatically mean redistributable.

## 6A. Maximum realism standard — mandatory, 7 December 2026

The visual target is maximum achievable realism in the installed Godot 4.7.2 mobile renderer. A technically valid scene made from obvious primitive placeholders is NOT acceptable.

### Geometry and asset quality
- NEON must use the approved imported rigged GLB, with smooth continuous surfaces, clean silhouette, correct proportions, and no visible low-poly facets, intersecting meshes, floating seams, or broken appendages.
- The 9-inch head unit must read as a real manufactured device: accurate screen/bezel proportions, rounded glass edges, subtle seams, chassis depth, mounting details, ports and cooling features. Do not substitute a flat rectangle or primitive box.
- Smart-home hardware must be recognizable at first glance: the low circular Yandex Smart Remote puck and the fabric acoustic body/top panel/LED details of the Yandex Station Mini 3. No generic cubes, plain cylinders, or ambiguous placeholder icons as final device art.
- Where exact branded product scans are unavailable, create carefully proportioned original geometry from lawful public visual references; do not falsely claim an exact scan or package unlicensed retailer photographs.

### PBR materials and lighting
- Use physically based materials with plausible roughness, metallic response, clearcoat and reflectance. Pearl ceramic must not look like flat white plastic; black glass must show controlled reflections; fabric must have a visibly different roughness and surface response from glass or ceramic.
- Use deliberate key/fill/rim lighting, soft contact shadows, ambient occlusion where supported, and restrained reflections. Avoid flat unlit lighting, harsh blown highlights, excessive bloom, neon overglow, and muddy dark surfaces.
- Texture detail, normal/roughness variation and edge bevels must support close inspection on a phone screen. Do not fake all detail with flat color blocks or oversized glowing dots.
- Preserve readable contrast and color accuracy under the mobile renderer. Do not enable expensive effects blindly if they cause thermal throttling or unstable frame pacing; select the highest-quality stable settings and document any mobile-specific trade-off.

### Camera, framing and phone presentation
- The portrait baseline is 720×1280; also inspect a narrower portrait viewport and the user's actual phone aspect ratio. Every device, complete NEON silhouette, icon, caption and touch target must remain inside safe bounds.
- The car head unit remains landscape, with all six circular controls centered beneath it. The smart-home devices and two-column shortcut grid must be fully visible and not overlap NEON.
- Inspect front and three-quarter views of the 3D devices, not only node names or mesh existence. Inspect all four canonical NEON views and its in-app pose.
- The final review must include rendered screenshots/previews from the actual Godot mobile renderer at phone resolution. Headless script success, GLB structure validation, or APK export alone cannot establish realism or visual acceptance.

### Explicit rejection conditions
Reject the visual build if any required object looks like a primitive placeholder, the robot is clipped, the smart-home products are not recognizable, controls leave the viewport, materials look flat/plastic, lighting destroys detail, or the scene only looks acceptable in the editor at a desktop aspect ratio.

## 7. APK acceptance checklist

An APK is not accepted until all applicable checks pass:

1. 2K animated nebula fills the opening screen with no bars or star/particle substitutes.
2. NEON greets on the pedestal without camera dolly or character approach.
3. Approved academy photo is used intact or properly cleaned; no duplicate robot.
4. No procedural room is passed off as the approved interior.
5. TEYES CC3 2K device is wide, proportionally correct, and visually verified against the exact model.
6. Custom launcher icon and adaptive assets are present in the APK.
7. Godot import, headless smoke tests, navigation/progress tests, and Android ARM64 export pass.
8. APK contents are inspected. Do not claim on-device verification unless it was actually performed.

## Current known blockers

- The exact approved interior photo is not currently present in the GitHub build workspace. The photo path is wired into the scene, but the binary has not been committed.
- The Hubble Trifid wallpaper source is public domain but still downloaded during CI. Commit the exact derived 2160×3240 image and source attribution to remove this remaining build-time asset fetch.
- The headless smoke test now **fails closed** when this photo is missing. A temporary cosmic stage cannot satisfy the interior requirement, and the workflow skips Android export after that failure.
- The universal 9-inch Android head unit is an original project-authored CC0 model. It replaces the previous unverified TEYES-specific placeholder; it is not represented as a scanned or branded product.
- The former Kolbo-based launcher and wallpaper downloads have been removed from the current workflow. The new SVG icon set is committed; the Hubble wallpaper is currently fetched and checksum-verified during CI, not yet committed. Neither change overrides the blocked interior and real NEON model checks.
- No APK is accepted or handed over until every applicable item above is resolved and the APK contents are inspected.


## Latest CI evidence — 6 December 2026

- Run 47688449233 reached Godot headless smoke testing. The original SVG icon files passed the workflow XML/dimension checks and Godot import checks.
- The 2160×3240 Hubble Trifid wallpaper passed the source checksum, image-generation, and Godot texture import checks. A preview artifact was produced and visually inspected; the vertical crop contains no missing-data holes or black mosaic gaps. The visual crop is still awaiting the user's approval.
- The hidden head-unit display proxy now passes the exact 16:9 acceptance assertion after correcting its dimensions to 4.0×2.25.
- The smoke test remains BLOCKED by the intentional fail-closed assertion requiring the exact user-approved academy interior photo to be committed. No APK was produced or accepted.
- A Blender-authored rigged GLB is now generated by the free local build script and checked for skeleton, meshes and five named animation clips. The render preview must still be visually approved; the exact room photo binary is also still not committed to GitHub.


## Rigged NEON character pipeline — 7 December 2026

- Blender build source: `godot/tools/build_neon_character.py`.
- Runtime GLB output: `godot/assets/models/neon_character.glb` (generated by CI).
- Required rig and animation clips: Idle, Greeting, Listening, Thinking, Success.
- The character scene now instantiates the imported GLB under `ImportedNEONModel`; the state controller selects its named animation clips.
- CI validates the GLB header, skin presence, minimum mesh count and all required clips, and uploads a rendered character preview.
- Do not approve the model based on source code or a successful export alone. Inspect the render artifact and verify the silhouette, face, clean pearl-white material response and pose before accepting.
- The RobotExpressive sample was inspected visually and rejected as the final NEON: it is a yellow low-poly humanoid robot, unlike the approved pearl-white floating mascot. Its CC0 licence does not make its visual style acceptable.
- The approved interior source exists in the user's Library and has been inspected. It depicts the original robot in the room. The scene therefore shows the exact photo intact and hides the additional 3D model to prevent duplicate robots. The original binary still needs to be committed at `godot/assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp`.


## Canonical NEON character reference — 7 December 2026

The user supplied the canonical four-view NEON design reference on 7 December 2026. The character must match its smooth white pearl ceramic shell with no decorative markings, large rounded head, deep black oval face visor, two bright cyan oval eyes, a clean undecorated chest and back, and slim articulated side appendages. This image supersedes earlier generic/procedural mascot interpretations. The Blender source `godot/tools/build_neon_character.py` was revised to model these features and export the rigged GLB locally. A successful export or mesh-count check is not visual approval: inspect the rendered preview against the supplied reference before acceptance.
