#!/usr/bin/env python3
"""Structural quality gate for the Ara3D Jarvis GLB candidate.

This checks export integrity and minimum production prerequisites. Passing is
not visual approval: previews still require human review against the approved
Jarvis concept.
"""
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

    offset = 12
    json_doc = None
    while offset + 8 <= len(data):
        chunk_length, chunk_type = struct.unpack_from("<II", data, offset)
        offset += 8
        end = offset + chunk_length
        if end > len(data):
            raise ValueError("GLB chunk exceeds declared file length")
        if chunk_type == 0x4E4F534A:
            if json_doc is not None:
                raise ValueError("multiple JSON chunks")
            json_doc = json.loads(data[offset:end].decode("utf-8").rstrip(" \t\r\n\0"))
        offset = end
    if offset != len(data):
        raise ValueError("trailing bytes after GLB chunks")
    if json_doc is None:
        raise ValueError("GLB has no JSON chunk")
    return json_doc


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("glb", type=Path)
    parser.add_argument("--min-joints", type=int, default=50)
    parser.add_argument("--min-animations", type=int, default=2)
    parser.add_argument("--min-triangles", type=int, default=1000)
    parser.add_argument("--require-textures", action="store_true")
    parser.add_argument("--require-morphs", action="store_true")
    parser.add_argument("--min-facial-shapes", type=int, default=0)
    parser.add_argument("--require-visemes", action="store_true")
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
    facial_shape_names = {
        name
        for mesh in doc.get("meshes", [])
        for name in mesh.get("extras", {}).get("targetNames", [])
        if isinstance(name, str)
    }
    required_visemes = {
        "viseme_PP", "viseme_FF", "viseme_TH", "viseme_DD", "viseme_kk",
        "viseme_CH", "viseme_SS", "viseme_nn", "viseme_RR", "viseme_aa",
        "viseme_E", "viseme_I", "viseme_O", "viseme_U",
    }
    accessors = doc.get("accessors", [])
    triangle_count = 0
    vertex_count = 0
    for primitive in mesh_primitives:
        if primitive.get("mode", 4) != 4:
            continue
        position_accessor = primitive.get("attributes", {}).get("POSITION")
        vertices = 0
        if isinstance(position_accessor, int) and position_accessor < len(accessors):
            vertices = accessors[position_accessor].get("count", 0)
            vertex_count += vertices
        index_accessor = primitive.get("indices")
        if isinstance(index_accessor, int) and index_accessor < len(accessors):
            triangle_count += accessors[index_accessor].get("count", 0) // 3
        else:
            triangle_count += vertices // 3

    texture_sources_valid = all(
        isinstance(image.get("bufferView"), int) or bool(image.get("uri"))
        for image in images
    )
    checks = {
        "skins": len(skins) > 0,
        "joint_count": joints >= args.min_joints,
        "animations": len(animations) >= args.min_animations,
        "animation_channels": channels > 0,
        "meshes": len(mesh_primitives) > 0,
        "vertex_data": vertex_count > 0,
        "materials": len(materials) > 0,
        "triangles": triangle_count >= args.min_triangles,
    }
    if args.require_textures:
        checks["textures"] = len(textures) > 0 and len(images) > 0 and texture_sources_valid
    if args.require_morphs:
        checks["facial_morph_targets"] = morph_targets > 0
    if args.min_facial_shapes:
        checks["facial_shape_names"] = len(facial_shape_names) >= args.min_facial_shapes
    if args.require_visemes:
        checks["speech_visemes"] = required_visemes.issubset(facial_shape_names)

    print(f"GLB: {args.glb} ({args.glb.stat().st_size:,} bytes)")
    print(f"Skins: {len(skins)} | joints: {joints}")
    print(f"Animations: {len(animations)} | channels: {channels}")
    print(f"Meshes: {len(mesh_primitives)} | vertices: {vertex_count:,} | triangles: {triangle_count:,}")
    print(f"Materials: {len(materials)} | textures: {len(textures)} | images: {len(images)}")
    print(f"Morph target sets: {morph_targets} | named facial shapes: {len(facial_shape_names)}")
    if args.require_visemes:
        missing_visemes = sorted(required_visemes - facial_shape_names)
        print(f"Missing speech visemes: {missing_visemes}")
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
