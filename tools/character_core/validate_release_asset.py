#!/usr/bin/env python3
"""Fail closed unless the manifest points to a visually approved Android Jarvis GLB."""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "characters" / "jarvis-core" / "asset_manifest.json"
EXPECTED_PATH = "godot/assets/jarvis/JARVIS_KZ_ANDROID.glb"


def main() -> int:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    active = manifest.get("active_assets", {}).get("android_model")
    if not isinstance(active, dict):
        raise ValueError("active_assets.android_model is not approved; refusing APK export")

    if active.get("approval_state") != "approved":
        raise ValueError("Android Jarvis model approval_state must be 'approved'")
    if active.get("path") != EXPECTED_PATH:
        raise ValueError(f"Android model path must be {EXPECTED_PATH!r}")
    required_metadata = (
        "version",
        "source_commit",
        "generator_and_version",
        "license_and_provenance",
        "validation_report",
        "visual_review",
    )
    for field in required_metadata:
        if not active.get(field):
            raise ValueError(f"approved Android model is missing required metadata: {field}")

    if not isinstance(active["validation_report"], dict) or active["validation_report"].get("status") != "passed":
        raise ValueError("Android model validation_report.status must be 'passed'")
    if not isinstance(active["visual_review"], dict) or active["visual_review"].get("status") != "approved":
        raise ValueError("Android model visual_review.status must be 'approved'")

    expected_sha = active.get("sha256", "")
    if not re.fullmatch(r"[0-9a-f]{64}", expected_sha):
        raise ValueError("approved Android model must declare a lowercase SHA-256")

    model_path = ROOT / EXPECTED_PATH
    if not model_path.is_file() or model_path.stat().st_size == 0:
        raise FileNotFoundError(f"approved Android model is missing: {EXPECTED_PATH}")

    digest = hashlib.sha256(model_path.read_bytes()).hexdigest()
    if digest != expected_sha:
        raise ValueError(f"Android model SHA-256 mismatch: expected {expected_sha}, got {digest}")

    validator = ROOT / "tools" / "ara3d" / "validate_character.py"
    subprocess.run(
        [
            sys.executable,
            str(validator),
            str(model_path),
            "--min-joints", "120",
            "--min-animations", "2",
            "--min-triangles", "50000",
            "--require-textures",
            "--require-morphs",
            "--min-facial-shapes", "34",
            "--require-visemes",
        ],
        check=True,
        cwd=ROOT,
    )

    print(f"APPROVED_JARVIS_ANDROID_MODEL: {EXPECTED_PATH}")
    print(f"Version: {active['version']}")
    print(f"SHA-256: {digest}")
    print("Visual review: approved")
    print("Structural validation: passed")
    print("APK export gate: PASS")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"APPROVED_JARVIS_ANDROID_MODEL_GATE: FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
