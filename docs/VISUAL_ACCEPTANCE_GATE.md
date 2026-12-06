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

## 4. Automotive theme: TEYES CC3

- Show a recognizable wide landscape TEYES CC3 2K 9.5-inch device, not a portrait cabinet, random rectangle, or a screen with a TEYES label pasted on it.
- Reference dimensions: 228 × 130 mm outer face; 2000 × 1200 (5:3) display.
- Gather the visual reference set from independent public resources first: owner installation reports, automotive forums, community photo galleries, marketplace buyer reviews, and independent installer write-ups. Do not use the official TEYES website or official vendor product pages as the source for the reference-photo set.
- Collect multiple views where available: straight-on front, side profile, rear/connectors, and real dashboard installation. Cross-check that each image depicts the same CC3 2K 9.5-inch variant; exclude CC3L, older CC3, 13-inch, and 10.36-inch variants from dimensional decisions.
- Public images are reference evidence, not automatically app assets. Prefer building an original accurate 3D reconstruction from the cross-checked public references. Only package third-party photos or models when the license or explicit permission allows redistribution; otherwise keep attribution/source records and use the references only for modelling and visual verification.
- Current app model is an original dimensional reconstruction based on public product references, not an official vendor GLB. It must be visually checked against the exact hardware variant before being marked accepted.
- The dimensional BoxMesh reconstruction is not accepted as the final device. Required packaged asset: `godot/assets/models/teyes_cc3.glb`, with an imported `TEYES_CC3_ImportedModel` node and explicit redistribution rights recorded. CI must stop before Android export until the asset is present and visually verified.
- Do not claim the reconstruction is an official vendor asset.
- Do not embed copyrighted vendor product photos unless redistribution rights are confirmed.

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
- The TEYES CC3 is an original dimensional reconstruction, not a vendor model. Runtime metadata and tests explicitly keep its status at `pending_visual_reference_review` until it is compared with the exact hardware reference.
- The custom launcher icon and 2K cosmic wallpaper were verified inside the 6 December 2026 debug APK artifact. This does not override the blocked interior and CC3 visual checks.
- No APK is accepted or handed over until every applicable item above is resolved and the APK contents are inspected.
