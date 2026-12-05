#!/usr/bin/env python3
"""Validate the durable JARVIS character identity core and its reference assets."""
from __future__ import annotations
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CORE = ROOT / "characters" / "jarvis-core"

def load(name: str) -> dict:
    path = CORE / name
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError(f"{path.relative_to(ROOT)} must contain a JSON object")
    return data

def main() -> int:
    identity = load("identity.json")
    manifest = load("asset_manifest.json")
    runtime = load("runtime_contract.json")

    if identity.get("character_id") != "jarvis-kz":
        raise ValueError("identity character_id must remain jarvis-kz")
    if identity.get("canonical") is not True:
        raise ValueError("JARVIS identity must be canonical")
    authority = identity.get("visual_authority", {})
    if authority.get("references_are_immutable") is not True:
        raise ValueError("canonical visual references must be immutable")
    if authority.get("generated_candidates_can_replace_references") is not False:
        raise ValueError("generated candidates must never replace approved references")

    references = manifest.get("references", [])
    if len(references) < 2:
        raise ValueError("both canonical concept and greeting-pose references are required")
    for ref in references:
        if ref.get("approval") != "approved" or ref.get("replaceable") is not False:
            raise ValueError(f"reference is not locked as approved/immutable: {ref.get('id')}")
        path = ROOT / ref["path"]
        if not path.is_file() or path.stat().st_size == 0:
            raise FileNotFoundError(f"missing canonical reference: {ref['path']}")

    if runtime.get("engine") != "Godot 4" or runtime.get("root_type") != "Node3D":
        raise ValueError("runtime contract must target the Godot 4 3D character actor")
    required = set(runtime.get("required_children", []))
    if not {"VisualRoot", "AnimationTree", "FaceController", "LipSyncController"} <= required:
        raise ValueError("runtime contract is missing core visual/animation/face/lip-sync nodes")
    if manifest.get("storage_policy", {}).get("short_lived_ci_artifacts_are_not_permanent_storage") is not True:
        raise ValueError("temporary CI artifacts must not be treated as permanent character storage")

    print("JARVIS character core validation: PASS")
    print(f"Identity revision: {identity.get('identity_revision')}")
    print(f"Locked references: {len(references)}")
    print(f"Runtime: {runtime.get('engine')} / {runtime.get('scene_root')}")
    print("Model approval: pending visual review (no candidate auto-promoted)")
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"JARVIS character core validation: FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
