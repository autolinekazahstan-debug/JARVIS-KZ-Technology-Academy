#!/usr/bin/env python3
"""Structural quality gate for the Ara3D Jarvis GLB candidate."""
from __future__ import annotations

import argparse
import json
import struct
import sys
from pathlib import Path


def read_glb(path: Path) -> dict:
    data = path.read_bytes()
    if len(data) < 20:
        raise ValueError("GLB is too small")
    magic, version, declared_length = struct.unpack_from("<III", data, 0)
    if magic != 0x46546C67:
        raise ValueError("invalid GLB magic")
    if version != 2:
        raise ValueError(f"expected glTF 2.0, got {version}")
    if declared_length != len(data):
        raise ValueError(f"header length {declared_length} != file length {len(data)}")
    chunk_length, chunk_type = struct.unpack_from("<II", data, 12)
    if chunk_type != 0x4E4F534A:
        raise ValueError("first GLB chunk is not JSON")
    return json.loads(data[20:20 + chunk_length].decode("utf-8").rstrip(" \t\r\n\0"))


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("glb", type=Path)
    parser.add_argument("--min-joints", type=int, default=50)
    parser.add_argument("--min-animations", type=int, default=2)
    parser.add_argument("--require-textures", action="store_true")
    parser.add_argument("--require-morphs", action="store_true")
    args = parser.parse_args()

    doc = read_glb(args.glb)
    skins = doc.get("skins", [])
    joints = max((len(s.get("joints", [])) for s in skins), default=0)
    animations = doc.get("animations", [])
    channels = sum(len(a.get("channels", [])) for a in animations)
    materials = doc.get("materials", [])
    textures = doc.get("textures", [])
    images = doc.get("images", [])
    mesh_primitives = [
        primitive
        for mesh in doc.get("meshes", [])
        for primitive in mesh.get("primitives", [])
    ]
    morph_targets = sum(len(p.get("targets", [])) for p in mesh_primitives)
    triangle_count = 0
    accessors = doc.get("accessors", [])
    for primitive in mesh_primitives:
        if primitive.get("mode", 4) != 4:
            continue
        index_accessor = primitive.get("indices")
        if index_accessor is not None and index_accessor < len(accessors):
            triangle_count += accessors[index_accessor].get("count", 0) // 3

    checks = {
        "skins": len(skins) > 0,
        "joint_count": joints >= args.min_joints,
        "animations": len(animations) >= args.min_animations,
        "animation_channels": channels > 0,
        "meshes": len(mesh_primitives) > 0,
        "materials": len(materials) > 0,
        "triangles": triangle_count > 1000,
    }
    if args.require_textures:
        checks["textures"] = len(textures) > 0 and len(images) > 0
    if args.require_morphs:
        checks["facial_morph_targets"] = morph_targets > 0

    print(f"GLB: {args.glb} ({args.glb.stat().st_size:,} bytes)")
    print(f"Skins: {len(skins)} | joints: {joints}")
    print(f"Animations: {len(animations)} | channels: {channels}")
    print(f"Meshes: {len(mesh_primitives)} | triangles: {triangle_count:,}")
    print(f"Materials: {len(materials)} | textures: {len(textures)} | images: {len(images)}")
    print(f"Morph target sets: {morph_targets}")
    for name, passed in checks.items():
        print(f"{'PASS' if passed else 'FAIL'} {name}")
    if not all(checks.values()):
        print("JARVIS_CHARACTER_VALIDATION_FAILED")
        return 1
    print("JARVIS_CHARACTER_VALIDATION_PASSED")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"JARVIS_CHARACTER_VALIDATION_ERROR: {exc}", file=sys.stderr)
        raise
