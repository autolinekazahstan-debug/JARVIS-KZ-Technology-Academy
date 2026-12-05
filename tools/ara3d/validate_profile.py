#!/usr/bin/env python3
"""Validate a Jarvis Ara3D profile against the schema emitted by the pinned CLI.

Using the installed CLI's schema prevents web-schema/package-version drift and
catches unsupported inherited settings before an expensive character export.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any


def fail(path: str, message: str) -> None:
    raise ValueError(f"{path}: {message}")


def validate(value: Any, schema: dict, path: str = "$") -> None:
    expected = schema.get("type")
    if expected == "object":
        if not isinstance(value, dict):
            fail(path, "expected object")
        required = schema.get("required", [])
        for key in required:
            if key not in value:
                fail(path, f"missing required property {key!r}")
        properties = schema.get("properties", {})
        if schema.get("additionalProperties") is False:
            unknown = sorted(set(value) - set(properties))
            if unknown:
                fail(path, f"unsupported properties: {', '.join(unknown)}")
        property_names = schema.get("propertyNames", {}).get("enum")
        for key, child in value.items():
            if property_names is not None and key not in property_names:
                fail(path, f"unsupported property name {key!r}")
            child_schema = properties.get(key, schema.get("additionalProperties"))
            if isinstance(child_schema, dict):
                validate(child, child_schema, f"{path}.{key}")
        if "maxProperties" in schema and len(value) > schema["maxProperties"]:
            fail(path, f"more than {schema['maxProperties']} properties")
    elif expected == "array":
        if not isinstance(value, list):
            fail(path, "expected array")
        if "maxItems" in schema and len(value) > schema["maxItems"]:
            fail(path, f"more than {schema['maxItems']} items")
        if schema.get("uniqueItems") and len(value) != len(set(value)):
            fail(path, "items must be unique")
        item_schema = schema.get("items")
        if isinstance(item_schema, dict):
            for index, item in enumerate(value):
                validate(item, item_schema, f"{path}[{index}]")
    elif expected == "string":
        if not isinstance(value, str):
            fail(path, "expected string")
        if "enum" in schema and value not in schema["enum"]:
            fail(path, f"unsupported value {value!r}; allowed: {', '.join(schema['enum'])}")
        if "pattern" in schema and not re.search(schema["pattern"], value):
            fail(path, f"value {value!r} does not match {schema['pattern']}")
        if "maxLength" in schema and len(value) > schema["maxLength"]:
            fail(path, f"string exceeds {schema['maxLength']} characters")
    elif expected == "integer":
        if isinstance(value, bool) or not isinstance(value, int):
            fail(path, "expected integer")
    elif expected == "number":
        if isinstance(value, bool) or not isinstance(value, (int, float)):
            fail(path, "expected number")
    elif expected == "boolean":
        if not isinstance(value, bool):
            fail(path, "expected boolean")

    if isinstance(value, (int, float)) and not isinstance(value, bool):
        if "minimum" in schema and value < schema["minimum"]:
            fail(path, f"value below minimum {schema['minimum']}")
        if "maximum" in schema and value > schema["maximum"]:
            fail(path, f"value above maximum {schema['maximum']}")


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: validate_profile.py PROFILE.json CLI_SCHEMA.json", file=sys.stderr)
        return 2
    profile_path, schema_path = map(Path, sys.argv[1:])
    profile = json.loads(profile_path.read_text(encoding="utf-8"))
    schema = json.loads(schema_path.read_text(encoding="utf-8"))
    validate(profile, schema)

    params = profile.get("params", {})
    if params.get("detail") != "high":
        fail("$.params.detail", "production master must use high detail")
    if params.get("rig") != "full":
        fail("$.params.rig", "Jarvis must use the full 163-bone rig")
    if params.get("faceBones") is not True:
        fail("$.params.faceBones", "jaw and eye bones are required")
    if params.get("animations") is not True:
        fail("$.params.animations", "animation export must be enabled")
    if "preset" in profile:
        fail("$.preset", "do not inherit a preset; use explicit, schema-validated parameters")
    if not params.get("garmentStyles"):
        fail("$.params.garmentStyles", "explicit Jarvis material and garment styling is required")

    print("JARVIS_ARA3D_PROFILE_SCHEMA_VALID")
    print("JARVIS_ARA3D_PROFILE_QUALITY_POLICY_VALID")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"JARVIS_ARA3D_PROFILE_INVALID: {exc}", file=sys.stderr)
        raise SystemExit(1)
