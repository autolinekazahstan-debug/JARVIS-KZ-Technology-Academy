# NEON asset research and implementation notes — 6 December 2026

## Decisions applied in the current visual branch

- The old procedural 150-node star field and two particle layers are removed from the opening scene.
- The opening background uses an original 2K vertical nebula image animated offline by a UV-flow shader. The workflow currently downloads the source at build time and embeds it in the APK; the installed app does not need network access for playback. The source binary is not yet committed to the repository, so reproducible/offline CI builds remain a separate improvement.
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
2. The NEON launcher icon is generated in Kolbo and a transparent foreground cutout was created with BiRefNet HD. The workflow downloads public CDN assets at build time and prepares legacy/adaptive PNGs. The source binaries are not committed to GitHub, and CDN dependency/usage terms still need a durable review. No mandatory API key is used by the installed APK.
3. The CC3 mesh is an original dimensional reconstruction, not a scanned model or official GLB. Rear and side views, exact variant match, visual comparison and final model gate are still incomplete.
4. No accepted APK exists for this branch. A green import/headless main-scene run is not sufficient; smoke tests, Android export, APK content inspection and visual review remain mandatory.

## Acceptance status

The animated nebula, fixed camera, reduced NEON drift and landscape CC3 reconstruction are implementation changes, not final acceptance. The approved room photo, real rigged NEON model, visually verified CC3 model, durable icon/wallpaper assets and passing APK pipeline remain blockers.
