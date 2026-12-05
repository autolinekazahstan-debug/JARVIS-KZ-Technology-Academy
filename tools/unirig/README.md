# Optional UniRig experiment for JARVIS

This is an optional **build-time rigging experiment**, not a production runtime dependency.

Reviewed upstream:
- Repository: https://github.com/VAST-AI-Research/UniRig
- Reviewed commit: `6793c6640ff01c8fb389f3993434124bb43d2933`
- Code license: MIT
- Public checkpoint source: https://huggingface.co/VAST-AI/UniRig
- No API key is required.
- Upstream documents an NVIDIA CUDA GPU with at least 8 GB VRAM for generation.

## Why it is relevant

UniRig predicts a skeleton hierarchy and skinning weights from a mesh. It can provide an independent rig candidate for comparison with the existing Ara3D full rig. It does not make a human photorealistic and does not generate Jarvis's face identity, skin, hair, armor, expressions, lip-sync or animation acting.

## Safety and integration boundary

1. Do not run this tool in normal GitHub-hosted CI or on untrusted external input.
2. Do not install its research dependencies into the Android or Godot runtime.
3. Do not include checkpoints in the APK.
4. Use only a copy of an already reviewed Jarvis body mesh.
5. Keep output in a separate experiment folder and record upstream commit, checkpoint, hashes and logs.
6. Never replace the canonical Ara3D rig or active character package automatically.
7. Reject any output that loses the existing face morphs, 14 speech visemes, facial bones, or required animation compatibility.

## Source review notes

The pinned upstream README and inference scripts were inspected before recording this experiment. The repository uses a substantial PyTorch/Lightning/Blender/Open3D stack and downloads pretrained weights. Its shell inference wrappers build commands through `eval`, so they must not be called with untrusted paths or arguments. A future adapter must use argument arrays and isolated environments rather than copying those shell wrappers into our automation.

The upstream README also states that skinning quality may degrade when the predicted skeleton is inaccurate. Therefore this is a comparison candidate only, not a shortcut around manual anatomical review.

## Acceptance tests

- Compare bone names, hierarchy and joint locations with anatomical landmarks.
- Inspect shoulder, elbow, wrist, hip, knee, ankle and finger deformation.
- Test neutral A-pose, greeting pose and arm-raise pose.
- Export and re-import into Godot.
- Verify face morphs and all 14 speech visemes survive the conversion.
- Compare actual animation deformation, not only a static screenshot.

The current experiment is **audited but not executed**. No model checkpoint or third-party code has been downloaded or run as part of this change.
