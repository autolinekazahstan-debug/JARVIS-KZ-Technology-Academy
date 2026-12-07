# NEON First-Person Camera Standard

## Product rule

Every thematic room is one continuous 3D environment. The phone viewport is the live view through a shared first-person camera, not a static poster or a sequence of disconnected close-up screens.

The camera rig is reusable across all seven themes. A world may provide different navigation bounds, movement speed, eye height, and optional guided camera points, but it must not create a separate incompatible camera controller.

## Mobile controls

- Drag on the left half of the screen to move in the camera-relative direction.
- Drag on the right half to look around.
- Releasing either touch immediately stops its corresponding input.
- A short tap on a ray-pickable object requests focus/inspection.
- Two-finger use is supported: one finger can move while the other looks.
- Camera movement is clamped to the current room bounds.

## Desktop controls

- WASD or arrow keys move.
- Hold the left mouse button and drag to look.
- Right mouse button captures the pointer; Escape releases it.

## Camera behavior

- The intro camera remains active during portal opening and travel.
- The first-person rig becomes active only after arrival in the destination world.
- On return, the portal uses the current room camera, then restores the saved academy camera.
- The rig exposes `move_to_world_point(world_position, duration)` for smooth guided approaches to NEON, equipment, devices, and lesson stations.
- Camera FOV, near/far clipping, pitch limits, and room bounds are configurable per world.
- Camera collision and obstacle avoidance must be added alongside authored room collision geometry before unrestricted navigation is considered production-ready.

## Quality gates

- Every thematic world must instantiate the same camera rig.
- The camera must not activate before the portal arrival animation completes.
- Returning to the academy must restore the original academy camera.
- Touch movement, touch look, desktop movement, pitch limits, and room bounds must be tested.
- A camera approach must stop at a safe inspection distance from the target, not intersect the model.
- The room must remain one connected navigable space with visible architectural depth.
- Android QA must confirm readable framing and stable frame rate on the Xiaomi Note 11S class device.

## Current implementation status

The shared rig is integrated into the automotive and smart-home worlds. It supports mobile drag movement/look, desktop WASD/mouse look, room-bound clamping, ray-based focus requests, smooth world-point approaches, and capsule-based shape queries to avoid authored static obstacles. The automotive lab now includes collision proxies for its structural walls, diagnostic islands, rear workbench, and rear equipment. Manual input interrupts a guided approach; guided movement is checked against obstacles at each tween update. The automotive camera bounds extend into the rear engineering bay. This remains an initial navigation layer: collision coverage for every room, tap-to-inspect target colliders, camera-to-NEON framing, visual QA, and Android input validation remain required.
