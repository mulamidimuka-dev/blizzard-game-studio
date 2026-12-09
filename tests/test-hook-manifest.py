#!/usr/bin/env python3
import importlib.util
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "data" / "arm9-hook-investigation-targets.json"
SCRIPT = ROOT / "scripts" / "validate-hook-manifest.py"
SPEC = importlib.util.spec_from_file_location("validate_hook_manifest", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC and SPEC.loader
SPEC.loader.exec_module(MODULE)


class HookManifestTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(MANIFEST.read_text(encoding="utf-8"))

    def test_reference_manifest_is_valid(self):
        self.assertEqual(MODULE.validate_manifest(self.data), [])
        self.assertEqual(len(self.data["symbols"]), 21)


    def test_manifest_matches_inspector_symbol_table(self):
        self.assertEqual(MODULE.validate_manifest(self.data), [])

    def test_wrong_reference_address_rejected(self):
        self.data["symbols"][0]["address"] = "0x02000000"
        self.assertTrue(any("pinned inspector symbol table" in e
                            for e in MODULE.validate_manifest(self.data)))

    def test_missing_pinned_symbol_rejected(self):
        self.data["symbols"].pop()
        self.assertTrue(any("missing pinned symbols" in e
                            for e in MODULE.validate_manifest(self.data)))

    def test_duplicate_symbol_rejected(self):
        self.data["symbols"][1]["name"] = self.data["symbols"][0]["name"]
        self.assertTrue(any("duplicate symbol name" in e
                            for e in MODULE.validate_manifest(self.data)))

    def test_region_overlay_mismatch_rejected(self):
        self.data["symbols"][-1]["overlay_id"] = 0
        self.assertTrue(any("overlay_id" in e
                            for e in MODULE.validate_manifest(self.data)))

    def test_original_bytes_require_future_verification(self):
        self.data["symbols"][0]["original_bytes_hex"] = "00" * 16
        self.assertTrue(any("original_bytes_hex" in e
                            for e in MODULE.validate_manifest(self.data)))

    def test_hook_approval_rejected(self):
        self.data["symbols"][0]["hook_approved"] = True
        self.assertTrue(any("hook_approved" in e
                            for e in MODULE.validate_manifest(self.data)))

    def test_reference_commit_is_pinned(self):
        self.data["reference_commit"] = "main"
        self.assertTrue(any("reference_commit" in e
                            for e in MODULE.validate_manifest(self.data)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
