# NEON asset research and implementation notes — 6 December 2026

## Decisions applied in the current visual branch

- The old procedural 150-node star field and two particle layers are removed from the opening scene.
- The opening background now uses an original Kolbo-generated 2K vertical nebula image, animated offline by a subtle UV-flow shader. The image is downloaded at build time and embedded in the APK; no network is needed at runtime. A procedural animated sky shader remains only as a fallback. There are no star dots, orbit rings, or particle substitutes.
- Camera framing is locked during the academy view. NEON's controller no longer adds horizontal drift; its idle hover is limited to a subtle vertical movement and greeting duration is two seconds.
- The old procedural lobby is no longer instantiated. Until the exact user-approved photo is present at `godot/assets/reference/NEON_APPROVED_VISUAL_REFERENCE.webp`, the scene shows only the cosmic stage and pedestal and logs a warning. It does not claim the temporary stage is the approved room.
- The automotive scene has been rebuilt as a wide 3D reconstruction of the real TEYES CC3 2K 9.5-inch form factor, with the published 228 × 130 mm outer proportions and 2000 × 1200 (5:3) display. This is an original reconstruction, not a vendor-supplied model or redistributed product photograph.

## TEYES source reference

Official product listing and specification reference:
- https://www.teyes.com.au/products/universal-cc3-for-toyota-volkswagen-hyundai-kia-renault-suzuki-honda-audi-lada-nissan-car-radio-multimedia-video-player-navigation-stereo-gps-android-10-no-2din-2-din
- Official product image used only as a visual reference: https://www.teyes.com.au/cdn/shop/files/5_4e4185ae-7a88-4da6-b8c7-9cefbb1ef14f_2048x.jpg?v=1775422294
- The official listing identifies a 9.5-inch CC3 2K unit, 2000 × 1200 display, and 228 × 130 mm face dimensions.

The official image is not copied into the APK. Copyright and redistribution permission were not established. The current in-app mesh is an original dimensional reconstruction based on the official public specification and visual reference. It must still be visually compared against the exact hardware variant before final acceptance.

## Open-source shader research

Evaluated:
- https://github.com/gdquest-demos/godot-4-stylized-sky

Its repository license separates MIT-licensed source code from CC BY-NC-SA 4.0 art assets. The project does not import its art assets. The NEON nebula shader in this branch is independently authored and does not copy its textures or starfield implementation. The source was reviewed for Godot sky-shader architecture and realtime cloud rendering techniques only.

Also evaluated:
- https://heyheythere.itch.io/space-backgrounds-free — CC BY 4.0, but pixel-art/parallax presentation is not suitable for the approved cinematic NEON look.
- https://godotlearning.com/assets — CC0 asset catalogue; individual assets still require visual and technical review before inclusion.

## Still blocked / not accepted

1. The original approved academy photo is not currently available to the GitHub build workspace. The reference plane is wired to the canonical path above, but the binary asset has not been committed. The room therefore remains incomplete; no procedural substitute is accepted.
2. The NEON launcher icon is generated in Kolbo and a transparent foreground cutout was created with BiRefNet HD (2 credits). The original image is used for the legacy icon; the transparent cutout and a generated navy/cyan/gold background are used for Android adaptive icon layers. The GitHub Actions workflow downloads these public CDN assets and prepares the 192×192 legacy and 432×432 adaptive PNGs before Godot import. The source binaries are still hosted by Kolbo rather than committed to GitHub.
3. The CC3 mesh is a dimensional reconstruction, not an official vendor GLB. Final visual acceptance requires checking its silhouette, bezel, side rail, and screen layout against the official product reference. No claim of vendor-supplied 3D asset is made.

## Acceptance status

The animated nebula, fixed camera, reduced NEON drift, and landscape CC3 reconstruction are implementation changes in this branch. They are not a final APK acceptance. The exact approved room photo and launcher icon integration remain blockers.

Transparent adaptive foreground output:
https://media.kolbo.ai/kolboai-media/edited_generated_images/6b08570036b2d1d4f078386b/6b15802110d19a81ebca7047/image-gen_1796571865389_wxgt4u4fr.png


## Generated cinematic wallpaper

- Model: GPT Image 2.5 Sunburst, 2K, 9:16, high quality.
- Kolbo generation: 6b1583ee9ca60a9dfce008cb (15 included plan credits).
- Asset URL: https://media.kolbo.ai/kolboai-media/generated-images/6b08570036b2d1d4f078386b/6b15802110d19a81ebca7047/Create-one-ultra-premium-6b1583ee9ca60a9dfce008cb-gpt-image-25-sunburs.png
- Build path: godot/assets/backgrounds/neon_cosmic_wallpaper_2k.png
- The app animates the image with a restrained UV-flow shader and packages it locally for offline use.
