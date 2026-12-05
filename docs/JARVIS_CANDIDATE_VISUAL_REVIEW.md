# Jarvis generated-candidate visual review

**Status:** rejected as a production character candidate; visual approval remains pending.

## Evidence inspected

- GitHub Actions run: [47555901570](https://github.com/autolinekazahstan-debug/JARVIS-KZ-Technology-Academy/actions/runs/47555901570)
- Temporary artifact: `jarvis-photoreal-character-candidate` (artifact ID `15948915444`, approximately 79 MB; CI retention applies).
- Inspected master front and three-quarter renders, plus fitted-armor front and three-quarter renders.

## Findings

1. The Ara3D base output is a generic generated humanoid in a pale tactical suit. The face, hair, silhouette and costume do not satisfy the locked Jarvis concept. Structural validation is not identity validation.
2. The fitted-armor output contains visibly displaced/floating plates, especially around the pelvis and legs. It is not suitable for runtime integration.
3. The older artifact did not contain the dedicated face closeups required by the current review gate. The updated pipeline now requires front, three-quarter and face-closeup views for the candidate variants.
4. No generated candidate is promoted to `active_assets`. The approved concept and greeting pose remain immutable.

## Corrective engineering change

The armor builder projected plate vertices in world space, then parented those vertices to the armature with an inverse-parent transform. That mixes coordinate spaces for the armature modifier and can displace the armor from the body.

The builder now converts projected vertices into armature-local rest space before parenting, uses an identity parent-inverse matrix, and keeps bone selection based on the original world-space plate center. This is a targeted correction; it is not considered verified until the new workflow produces and renders a fresh candidate.

The character pipeline also uses a branch concurrency group with `cancel-in-progress: true`, so stale CPU-heavy runs do not compete with the newest commit.

## Acceptance gate

Do not approve or integrate the generated model until all of the following are reviewed against the locked concept:

- face identity and close-up likeness;
- hairline, hair color, eyes, skin and natural facial proportions;
- full-body silhouette and costume palette/details;
- armor fit from front, three-quarter and side views;
- skinning/deformation through idle, greeting and presenting/pointing motion;
- high-detail Android model rendering in Godot on a real Android device.

**Current decision:** keep Ara3D and procedural armor as non-canonical experiments. The production Jarvis model, rig, face rig, armor and animation library remain unset.
