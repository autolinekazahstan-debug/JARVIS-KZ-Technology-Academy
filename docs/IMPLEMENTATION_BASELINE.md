# JARVIS KZ Technology Academy — Implementation Baseline

This document is the preservation record for implemented work. It separates code that exists from behavior that has actually been validated. Future changes must extend this baseline rather than silently replacing or regressing it.

## Preservation rules

1. Treat the features listed under **Preserve** as regression-sensitive. Do not remove, rename, simplify, replace with placeholders, or change their behavior without an explicit product decision.
2. Before editing a preserved feature, inspect its current implementation and tests. Make focused, reversible changes.
3. Add or update regression tests for every behavior change. Run the Godot headless validation and Android ARM64 build when the toolchain is available.
4. Do not claim a feature is working on Android merely because its nodes, scripts, or tests exist. Record CI, APK, and device-test evidence separately.
5. Keep pull requests draft and unmerged unless the owner explicitly authorizes merging. Do not change repository visibility, permissions, or secrets.
6. Keep the project offline-first and open-source-first. No mandatory API keys, paid services, accounts, or subscriptions.
7. Keep the 3D character/runtime separate from visual mockups and blockout environments. Do not replace the approved EON design with a placeholder.

## Preserve — established product and runtime decisions

- Product: Russian-language, offline-first JARVIS KZ Technology Academy for Android.
- Main 3D engine: Godot 4.7.x.
- Character identity: JARVIS EON (pronounced «Ион»), the approved white pearlescent floating companion with a glossy black face panel, two cyan eyes, plain undecorated pearl-white shell with no trim or markings, compact silhouette, and calm friendly demeanor. See `docs/JARVIS_VISUAL_REFERENCE.md` and `docs/JARVIS_CHARACTER_BRIEF.md`.
- Intro/home direction: dark-to-light reveal, EON arrival, greeting, topic holograms, then lessons. Preserve skip-intro, voice mute, and persisted `intro_seen` behavior.
- Speech: current intro uses Android/Godot system TTS. It is not an embedded neural voice and must not be described as one.
- Preserve existing intro sound effects and their mute behavior.
- Preserve the portal state sequence and separate thematic-world architecture.
- Preserve the seven topic/world identities: automotive, Smart TV, smartphones, smart home, AI, apps, and media. Their current blockout status must remain explicit until each receives a finished environment.
- Preserve the Russian lesson flow and its navigation controls.

## Preserve — automotive cockpit implementation (PR #14)

Branch: `feat/eon-automotive-cockpit-world`  
PR: https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/pull/14

The current branch contains a procedural open automotive cockpit with:
- cabin floor, inner doors, windshield frame/glass, two front seats and headrests;
- layered dashboard, instrument display, steering wheel with ring/spokes/hub/buttons;
- infotainment display with simulated route/status, air vents and climate controls;
- center tunnel, gear selector, cup holders, pedals, door handles, speaker details and ambient strips.

The infotainment scene defines five touch targets:
- `wifi` → lesson 0;
- `bluetooth` → lesson 3;
- `navigation` → lesson 4;
- `settings` → lesson 5;
- `media` → lesson 6.

Each target is represented by a labelled marker, luminous halo, `Area3D`, and `CollisionShape3D`. The script includes touch/mouse input handling, halo highlighting, and a short cyan guide beam from EON. The main scene routes these actions to the corresponding Russian step-by-step lessons. The automotive topic spheres route to the matching lesson set.

These are implemented code paths and test expectations. They are **not yet evidence of successful real-device touch input**.

## Current evidence and limits (2026-12-06)

| Area | Evidence status |
|---|---|
| Intro and sound effects | Previously exercised by the project owner; preserve existing behavior |
| EON visual identity and runtime | Design and runtime code are present; do not replace with placeholders |
| Portals and seven world definitions | Implemented; worlds remain blockout-level unless separately marked complete |
| Automotive cockpit geometry | Present in PR #14 code |
| Five infotainment targets and lesson routing | Present in PR #14 code; smoke-test assertions added |
| Godot CI for PR #14 | Not verified: recorded runs 47579956474 and 47579953908 were still queued at last inspection |
| Successful Godot parse/headless test | Not yet evidenced |
| Android ARM64 APK | Export preset exists; no verified APK artifact yet |
| Touch interaction on physical Android device | Not yet tested |

## Required regression checks before calling the automotive stage complete

- Godot parses all scripts and the headless smoke test passes.
- The five target nodes, collision shapes, ray-pick settings, signal routing, and lesson IDs pass automated tests.
- Android ARM64 debug APK is produced and the artifact is actually downloadable.
- On a physical Android device, each of the five screen targets responds reliably to touch; lesson text is readable and does not hide the cockpit controls.
- EON's guide beam and transitions render correctly without breaking portal navigation or returning to the academy.

## Change log

- 2026-12-06: Established this baseline from the current project decisions and PR #14 implementation. No feature was declared newly runtime-verified by this documentation commit.

- 2026-12-06: Requested a fresh validation plus Android ARM64 debug APK attempt through the existing branch-push workflow. The result must be recorded only after Actions completes and the APK artifact is verified.
