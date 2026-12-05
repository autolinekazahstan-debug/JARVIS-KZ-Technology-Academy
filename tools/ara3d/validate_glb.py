#!/usr/bin/env python3
"""Validate a directory containing Ara3D GLB exports without importing third-party code."""
from __future__ import annotations

import argparse
import json
import struct
from pathlib import Path


def read_glb(path: Path) -> dict:
    with path.open("rb") as stream:
        header = stream.read(12)
        if len(header) != 12:
            raise ValueError(f"{path}: truncated GLB header")
        magic, version, total_length = struct.unpack("<4sII", header)
        if magic != b"glTF" or version != 2:
            raise ValueError(f"{path}: invalid GLB magic/version")
        if total_length != path.stat().st_size:
            raise ValueError(f"{path}: declared length does not match file size")
        chunk_header = stream.read(8)
        if len(chunk_header) != 8:
            raise ValueError(f"{path}: missing JSON chunk")
        chunk_length, chunk_type = struct.unpack("<II", chunk_header)
        if chunk_type != 0x4E4F534A:
            raise ValueError(f"{path}: first chunk is not JSON")
        raw = stream.read(chunk_length)
        if len(raw) != chunk_length:
            raise ValueError(f"{path}: truncated JSON chunk")
        return json.loads(raw.decode("utf-8").rstrip(" \t\r\n\0"))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("directory", type=Path)
    parser.add_argument("--min-animations", type=int, default=1)
    args = parser.parse_args()

    files = sorted(args.directory.rglob("*.glb"))
    if not files:
        raise SystemExit(f"No GLB exports found in {args.directory}")

    validated = 0
    for path in files:
        gltf = read_glb(path)
        meshes = gltf.get("meshes", [])
        skins = gltf.get("skins", [])
        animations = gltf.get("animations", [])
        joints = max((len(skin.get("joints", [])) for skin in skins), default=0)
        morphs = {
            name
            for mesh in meshes
            for name in mesh.get("extras", {}).get("targetNames", [])
        }
        if not meshes:
            raise SystemExit(f"{path}: no meshes")
        if not skins or joints < 12:
            raise SystemExit(f"{path}: missing usable humanoid skin (max joints={joints})")
        if len(animations) < args.min_animations:
            raise SystemExit(
                f"{path}: expected at least {args.min_animations} animations, found {len(animations)}"
            )
        for animation in animations:
            if not animation.get("channels") or not animation.get("samplers"):
                raise SystemExit(f"{path}: empty animation clip {animation.get('name', '<unnamed>')}")
        print(
            f"ARA3D_GLB_VALID: {path} | meshes={len(meshes)} | "
            f"skins={len(skins)} | joints={joints} | animations={len(animations)} | "
            f"morph_targets={len(morphs)} | bytes={path.stat().st_size}"
        )
        validated += 1

    print(f"ARA3D_EXPORT_VALIDATION_PASSED: {validated} GLB file(s)")


if __name__ == "__main__":
    main()
