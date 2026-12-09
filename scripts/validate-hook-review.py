#!/usr/bin/env python3
"""Validate that hook-site reviews remain unapproved until exact-ROM evidence exists."""
import argparse
import json
import sys
from pathlib import Path

REFERENCE_COMMIT = "5ebd4318e438234f1cd9ef2686783009a6d4834f"
MANIFEST_PATH = Path(__file__).resolve().parents[1] / "data" / "arm9-hook-investigation-targets.json"
HOOK_MANIFEST = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
EXPECTED_SITES = {item["name"]: item for item in HOOK_MANIFEST["symbols"]}


def validate_review(data: dict) -> list[str]:
    errors = []
    if data.get("review_version") != 1:
        errors.append("review_version must be 1")
    if data.get("reference_commit") != REFERENCE_COMMIT:
        errors.append("reference_commit does not match the pinned reference")
    if data.get("verified_rom_sha256") is not None:
        errors.append("verified_rom_sha256 must remain null before local ROM verification")
    if data.get("status") != "pending_exact_rom":
        errors.append("top-level review status must remain pending_exact_rom")

    sites = data.get("sites")
    if not isinstance(sites, list) or not sites:
        errors.append("sites must be a non-empty array")
        return errors

    names = set()
    for index, site in enumerate(sites):
        prefix = f"sites[{index}]"
        if not isinstance(site, dict):
            errors.append(f"{prefix} must be an object")
            continue
        name = site.get("name")
        if not isinstance(name, str) or not name or name in names:
            errors.append(f"{prefix}.name must be unique and non-empty")
        else:
            names.add(name)
        if site.get("instruction_mode") != "unknown":
            errors.append(f"{prefix}.instruction_mode must remain unknown")
        if site.get("inspection_window_hex") is not None:
            errors.append(f"{prefix}.inspection_window_hex must remain null")
        if site.get("instruction_boundaries") is not None:
            errors.append(f"{prefix}.instruction_boundaries must remain null")
        for key in ("prologue_effects", "pc_relative_operands",
                    "literal_pool_references", "branch_encoding", "branch_target",
                    "reviewer_notes"):
            if site.get(key) is not None:
                errors.append(f"{prefix}.{key} must remain null")
        for key in ("displaced_instruction_relocation", "register_preservation",
                    "stack_alignment", "overlay_lifetime", "review_status"):
            expected = "pending_exact_rom" if key == "review_status" else "not_assessed"
            if site.get(key) != expected:
                errors.append(f"{prefix}.{key} must remain {expected}")
        if site.get("code_cave_verified") is not False:
            errors.append(f"{prefix}.code_cave_verified must remain false")
        if site.get("hook_approved") is not False:
            errors.append(f"{prefix}.hook_approved must remain false")

        if isinstance(name, str) and name in EXPECTED_SITES:
            expected = EXPECTED_SITES[name]
            for key in ("address", "region", "overlay_id"):
                if site.get(key) != expected.get(key):
                    errors.append(f"{prefix}.{key} differs from the hook investigation manifest")

    if names != set(EXPECTED_SITES):
        missing = sorted(set(EXPECTED_SITES) - names)
        extra = sorted(names - set(EXPECTED_SITES))
        if missing:
            errors.append("review is missing manifest sites: " + ", ".join(missing))
        if extra:
            errors.append("review has sites absent from the manifest: " + ", ".join(extra))

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("review", nargs="?", default="data/hook-site-review-template.json")
    args = parser.parse_args()
    data = json.loads(Path(args.review).read_text(encoding="utf-8"))
    errors = validate_review(data)
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1
    print(f"Review template valid: {len(data['sites'])} sites pending; none approved.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
