# NEON Visual Acceptance Gate

This checklist is mandatory for every Android APK presented as an accepted build. A successful compile alone does not make the visual work complete.

## 1. Opening cosmic wallpaper

- Use the original 2K vertical nebula image generated for this project and animate it with the offline UV-flow shader.
- The wallpaper must cover the full viewport at the actual device aspect ratio. Preserve source aspect ratio and crop deliberately; never stretch the image or leave black bars.
- No procedural star dots, scattered points, random particles, circle/ring effects, or cheap starfield substitutes.
- The image is downloaded at build time and embedded in the APK. No runtime internet, API key, registration, or paid service is allowed.
- The animated shader fallback must also remain free of star/particle substitutes.

## 2. Approved academy interior

- Use the exact photo approved by the user on 6 December 2026.
- Canonical resource path: `godot/assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp`.
- Preserve the gold ornamental wall and sun, Astana/Bayterek panorama, learning panel/book on the left, plants, sofa on the right, reflective floor, and cyan round pedestal.
- Fill the viewport without stretching, bars, or fragments.
- Do not replace the approved photo with a procedural room or generated lookalike.
- The original photo contains the existing robot. Until that robot is cleanly removed and the room restored, show the original photo intact and do not overlay a second 3D robot.
- If the exact source photo is not available, keep the room requirement blocked. Do not pretend the cosmic stage is the approved interior.

## 3. NEON character

- Canonical visible name: **NEON / НЕОН**. Do not call the character EON, Eon, or Taras in user-facing text.
- Pearl-white rounded shell, separate rounded head, glossy black oval face, cyan expressive eyes, side greeting petals/fins, and refined Kazakh ornament.
- Ornament language: Қошқар мүйіз, Құс қанаты, narrow Су өрнегі ribbon, small Тұмарша diamond. No oversized front spirals.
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

## 5. Android launcher icon

- Use the generated NEON icon, not the default Godot/Android icon.
- Legacy icon and adaptive foreground/background assets must be prepared and included in the Android export.
- Check round/squircle masks at small sizes; the face and ornament must not be clipped.
- The build downloads the generated original and transparent foreground from Kolbo's public CDN, then prepares local PNG assets before Godot import. The installed APK must not request the CDN at runtime.

## 6. Quality, performance, and licensing

- Quality takes priority over APK size. A 300–700 MB APK is acceptable if the visual quality warrants it.
- Do not reduce model detail, texture resolution, wallpaper resolution, or animation quality just to make the APK smaller.
- Optimize loading, memory, and FPS without visible quality loss.
- Free/open-source-first: no mandatory paid subscriptions, paid API keys, registration, or cloud infrastructure.
- Record the source, license, and redistribution rights for every external asset. Publicly visible does not automatically mean redistributable.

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
- The headless smoke test now **fails closed** when this photo is missing. A temporary cosmic stage cannot satisfy the interior requirement, and the workflow skips Android export after that failure.
- The universal 9-inch Android head unit is an original project-authored CC0 model. It replaces the previous unverified TEYES-specific placeholder; it is not represented as a scanned or branded product.
- The custom launcher icon and 2K cosmic wallpaper were verified inside the 6 December 2026 debug APK artifact. This does not override the blocked interior and CC3 visual checks.
- No APK is accepted or handed over until every applicable item above is resolved and the APK contents are inspected.
