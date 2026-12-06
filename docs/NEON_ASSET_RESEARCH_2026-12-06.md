# NEON asset research and implementation notes — 6 December 2026

## Decisions applied in the current visual branch

- The old procedural 150-node star field and two particle layers are removed from the opening scene.
- The opening background now uses a 2160×3240 vertical crop of the Hubble Trifid Nebula (NASA, ESA, STScI; public domain in the United States), animated offline by the existing UV-flow shader. CI downloads the NASA original file and verifies the published SHA-1, checks its published SHA-1, and embeds it in the APK. The installed app does not need network access. The derived image is not yet committed, so fully offline CI remains a follow-up.
- Camera framing is locked during the academy view. NEON's controller no longer adds horizontal drift; its idle hover is limited to subtle vertical movement.
- The old procedural lobby is disabled. Until the exact user-approved photo is present at `godot/assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp`, the scene shows only the cosmic stage and pedestal. The approved room requirement remains blocked.
- The automotive scene contains a wide dimensional reconstruction, not a finished scan or vendor-supplied 3D model. The current mesh is not accepted as visually verified.

## Independent public TEYES CC3 2K owner references

The user explicitly requires reference photographs from independent public resources, not the official TEYES website or vendor product pages. The following sources are owner/installer material:

1. DRIVER.TOP owner installation report, BMW E39, titled “Поставил магнитолу TEYES CC3 2K + камера заднего вида”:
   - Report: https://driver.top/exp/535690/
   - Owner's unpacked front unit photo: https://driver.top/images/exp/2024-01-17/c4874e25401c0701bb7516b71255c817.webp
   - Owner's installed dashboard view: https://driver.top/images/exp/2024-01-17/57ff3ff88cc38c5e74b23a20b29a61a1.webp
   - Owner's screen close-up: https://driver.top/images/exp/2024-01-17/ffb4008617ff6da2e9ff1776b6c277fc.webp
   - Additional installed-screen/dashboard photographs: https://driver.top/images/exp/2024-01-17/a9418135171f35cd08164a26eeda6f25.webp and https://driver.top/images/exp/2024-01-17/0149c0044e559f073a4a6c04505da07c.webp
   - The owner report identifies the unit as CC3 2K. The photographs establish the wide front-glass silhouette and real installation context. The exact 9.5-inch subvariant is not proven by this post, so these photographs are visual references only, not dimensional authority.
2. DRIVE2 owner installation report, Chevrolet Lacetti: https://www.drive2.ru/l/696155788200130380/
   - Search result identifies the installed unit as TEYES CC3 2K + AHD1080. Page access is restricted to this research session; treat as a lead until the photographs can be independently inspected.
3. DRIVE2 owner installation report, Ford Focus II, titled “Teyes CC3 2k 6/128 Gb 9"”: https://www.drive2.ru/l/666382112831578349/
   - This is a 9-inch fitment and is not the target 9.5-inch variant. Use only as a general installation reference, never for target dimensions.
4. Independent installer article, Fasmoto: https://www.fasmoto.com/blog/perodua_myvi_g3-teyes_cc3_2k
   - Installer context and installation photographs; exact 9.5-inch subvariant must be checked before using for dimensions.
5. Public buyer-review gallery: https://market.yandex.ru/card/magnitola-teyes-cc3-2k-6128gb-9-dyuymov-bez-perekhodnoy-ramki-kamera-podarok/102207533469/reviews
   - Buyer photographs may help identify packaging, front profile and installation, but this listing's 9-inch description is not proof of the target 9.5-inch geometry.

### Current reference coverage and gaps

- Front glass / wide landscape silhouette: available from DRIVER.TOP owner photo.
- Real dashboard installation: available from DRIVER.TOP owner photo.
- Rear connectors: not yet verified from an independent owner photograph.
- Side profile / chassis depth: not yet verified.
- Exact same 9.5-inch CC3 2K variant across all views: not yet established.
- No photo above is copied into the APK. Public availability is not redistribution permission. Keep source URLs and use images only as visual research unless the owner/license explicitly permits redistribution.

## Dimensional evidence (kept separate from photo references)

- A third-party hosted CC3 2K manual/search extract identifies a 9.5-inch unit and 228 × 130 mm package face dimensions: https://manuals.plus/asin/B0C7GSJ716.pdf
- An independent distributor brochure mirror lists CC3 2K screen resolution 2000 × 1200 and sizes 9.5 or 10.36 inches: https://www.soundhouse.ro/uploads/userfiles/Brosura%20CC3%202K.pdf
- These are secondary technical references, not owner photos. Before finalizing the mesh, reconcile whether the 228 × 130 mm figure describes the complete face or the display/bezel and confirm the 9.5-inch variant specifically. Do not silently mix 9-inch, 9.5-inch, 10.36-inch, 13-inch, CC3L or older CC3 hardware.

## Open-source shader research

Evaluated:
- https://github.com/gdquest-demos/godot-4-stylized-sky

Its repository license separates MIT-licensed source code from CC BY-NC-SA 4.0 art assets. The project does not import its art assets. The NEON nebula shader is independently authored and does not copy its textures or starfield implementation. The source was reviewed for Godot sky-shader architecture and realtime cloud rendering techniques only.

Also evaluated:
- https://heyheythere.itch.io/space-backgrounds-free — CC BY 4.0, but pixel-art/parallax presentation is not suitable for the approved cinematic NEON look.
- https://godotlearning.com/assets — CC0 asset catalogue; individual assets still require visual and technical review before inclusion.

## Still blocked / not accepted

1. The original approved academy photo is not committed to the GitHub build workspace. The reference plane is wired to the canonical path, but the binary asset has not been committed. The room remains incomplete.
2. The former Kolbo/BiRefNet icon pipeline has been removed. Four original SVG assets (main, adaptive foreground/background, monochrome) are now committed in godot/assets/icons/ and referenced by the Android export preset. Godot import/export validation is still pending.
3. The CC3 mesh is an original dimensional reconstruction, not a scanned model or official GLB. Rear and side views, exact variant match, visual comparison and final model gate are still incomplete.
4. No accepted APK exists for this branch. A green import/headless main-scene run is not sufficient; smoke tests, Android export, APK content inspection and visual review remain mandatory.

## Acceptance status

The animated nebula, fixed camera, reduced NEON drift and landscape CC3 reconstruction are implementation changes, not final acceptance. The approved room photo, real rigged NEON model, visually verified CC3 model, durable icon/wallpaper assets and passing APK pipeline remain blockers.


## GitHub Scout research — 6 December 2026

The user's AI Agent Universe repository is autolinekazahstan-debug/AI-Development-Team. Its read-only scout is runtime/github_scout.py on the default branch. The script uses Python's standard library and the public GitHub Search API; it reports repository metadata and SPDX identifiers, but it does not run autonomously. The Secure Laboratory foundation remains an open, unmerged PR (#29). Its own README explicitly states that sandboxing, malware scanning, dependency scanning, and dynamic analysis are not yet implemented. For this NEON research pass, GitHub Scout's read-only discovery role was exercised through GitHub repository/file searches; no discovered code was executed.

### Candidate: RobotExpressive

- Source repository: https://github.com/mrdoob/three.js
- Pinned source commit: eba30de865cfbf31ac736f792defd9a60ff28d57
- Model: examples/models/gltf/RobotExpressive/RobotExpressive.glb
- Model README: https://github.com/mrdoob/three.js/blob/eba30de865cfbf31ac736f792defd9a60ff28d57/examples/models/gltf/RobotExpressive/README.md
- The upstream README states CC0 1.0, credits Tomás Laulhé, and records modifications by Don McCurdy including three facial expression morph targets.
- Verdict: CANDIDATE ONLY. Inspect the actual mesh, skeleton, materials, scale, animation clips, and Android import behavior before adoption. It is not yet proven to match NEON's pearl-white compact mascot design and is not integrated.

### Candidate: Quaternius Universal Animation Library

- Official page: https://quaternius.com/packs/universalanimationlibrary.html
- The publisher describes a universal humanoid rig with 120+ animations, export formats FBX/GLB/Blend, and compatibility with Godot, Unity, and Unreal.
- The page says only a portion of the kit is completely free; the full 120+ animation set and rigged .blend source are separate paid/supporter tiers. CC0 applies to the assets, but that does not make every download tier free.
- Verdict: do not use the paid full pack or claim 120+ animations are free. Review only the explicitly free portion if it can be downloaded without credits, registration, or payment, and verify exactly which clips it contains. No archive has been downloaded or imported.

### Candidate: KinemiQ Free Game Animations

- Repository: https://github.com/Kinemiq/free-game-animations
- The repository describes 35 CC0 humanoid animations and GLB/FBX releases.
- Verdict: SECONDARY CANDIDATE. The supplied mannequin may not match NEON; use only the motion clips if the rig and terms are independently verified.

### Candidate: Assets2Godot

- Repository: https://github.com/ikonnow/Assets2Godot
- Editor plugin license: GPL-2.0. It exposes Poly Haven and ambientCG CC0 catalogues without an account, but its BlendKit tab uses a separate client/daemon and account/login workflow.
- Verdict: NOT INTEGRATED. GPL-2.0 editor code and the mixed provider workflow are unnecessary for the current build; use the underlying CC0 asset sources directly if needed.

### Selected wallpaper source

- Image: The Day of the Trifid Nebula, NASA Hubble release 20 April 2026, 4074×3943 PNG, 26.36 MB.
- NASA source page: https://www.nasa.gov/image-article/the-day-of-the-trifid-nebula/
- Original download: https://www.nasa.gov/wp-content/uploads/2026/04/full-res-for-display.png
- Wikimedia file record: https://commons.wikimedia.org/wiki/File:The_Day_of_the_Trifid_Nebula.png
- Published SHA-1: c73b9e467a7970e2fe9e94499eb7cad1befd0f6d
- Rights: public domain in the United States as a NASA-created image. Credit line: NASA, ESA, STScI; Image Processing: Joseph DePasquale (STScI).
- CI crops the center to 2:3 and resizes to 2160×3240 before bundling. The earlier Orion mosaic was rejected after visual inspection because its crop contained large black missing-data regions.
- Preview review: the 2160×3240 crop was inspected from the CI artifact; it contains no missing-data holes or black mosaic gaps and retains the central nebula. User approval is still pending.
- Verdict: SELECTED FOR BUILD PIPELINE, NOT YET COMMITTED AS A PROJECT BINARY.

### Scout safety boundary

- Discovery is not approval. No external repository code, model binary, archive, script, or workflow has been executed.
- Unknown/missing license means BLOCKED for reuse.
- No paid or credit-limited generator was used.
- No changes were made to the AI-Development-Team repository; its scout remains a read-only research role in this session, not a persistent background worker.


### Latest validation result

GitHub Actions run 47688449233 confirms the four SVG icon sources passed validation and Godot import, the Trifid wallpaper checksum and 2160×3240 conversion passed, and the 16:9 head-unit proxy assertion passed. The smoke test then stopped at the explicit acceptance guard for the missing user-approved academy interior image. No APK was produced. The approved room photo and a real rigged NEON model remain blockers.


### Additional Quaternius robot candidate

- Official page: https://quaternius.com/packs/animatedrobot.html
- One cute animated robot, distributed in FBX, OBJ, and Blend formats; publisher states free for personal and commercial projects and marks the pack CC0.
- Verdict: **possible rig/animation donor only**. The visual style is low-poly and does not meet the current premium pearl-white NEON character target, so it is not approved as the final character. The free pack may be inspected without using paid source kits or credits.


## Original Blender character build — 7 December 2026

The yellow low-poly RobotExpressive model was previewed and rejected for the final character. It is a useful animation example (43 joints, 14 clips, three facial morph targets, CC0 1.0), but its yellow faceted humanoid appearance conflicts with the approved pearl-white floating NEON design. No copy is being shipped.

A new local-first character source was added instead:
- Build source: `godot/tools/build_neon_character.py`.
- Tool: Blender, free/open-source, with no account, credits, API key or external generation service.
- Output: `godot/assets/models/neon_character.glb`, generated by CI.
- Rig: Root, Torso, Head, paired shoulder/arm/hand bones.
- PBR materials: pearl ceramic, obsidian face glass, cyan emissive eyes, brushed Kazakh gold and graphite joints.
- Animations: Idle, Greeting, Listening, Thinking and Success.
- Scene wrapper: `godot/scenes/jarvis_eon_model.tscn`.
- Runtime state mapper: `godot/scripts/neon_rigged_model_controller.gd`.
- CI checks the GLB header, skeletal skin, separate mesh count and required animation names; a render preview is uploaded for visual QA.

This is a new authored Blender asset, not an accepted visual yet. The preview must be inspected before it can replace the approved reference image's old robot. If the generated form does not match the approved EVE-inspired mascot, revise the Blender source rather than accepting a technically valid but visually wrong model.

### Approved room image handling

The original user-approved image has been recovered from the user's Library and inspected at 1536×1404. It already contains the original robot. Runtime logic intentionally keeps that image intact and sets the additional 3D NEON character invisible, preventing a double-robot composition. The exact binary is not yet committed to the GitHub repository; this remains a build acceptance blocker.


## Canonical NEON character reference — 7 December 2026

The user supplied the canonical four-view NEON design reference on 7 December 2026. The character must match its smooth white pearl ceramic shell, large rounded head, deep black oval face visor, two bright cyan oval eyes, turquoise Kazakh ornamental scrollwork with restrained gold inlay, broad decorated chest shield, ornamented back, and slim articulated side arms. This image supersedes earlier generic/procedural mascot interpretations. The Blender source `godot/tools/build_neon_character.py` was revised to model these features and export the rigged GLB locally. A successful export or mesh-count check is not visual approval: inspect the rendered preview against the supplied reference before acceptance.
