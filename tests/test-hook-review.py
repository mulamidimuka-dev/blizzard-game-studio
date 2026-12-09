#!/usr/bin/env python3
import importlib.util
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEMPLATE = ROOT / "data" / "hook-site-review-template.json"
SCRIPT = ROOT / "scripts" / "validate-hook-review.py"
SPEC = importlib.util.spec_from_file_location("validate_hook_review", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC and SPEC.loader
SPEC.loader.exec_module(MODULE)


class HookReviewTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(TEMPLATE.read_text(encoding="utf-8"))

    def test_review_template_is_valid_and_unapproved(self):
        self.assertEqual(MODULE.validate_review(self.data), [])
        self.assertEqual(len(self.data["sites"]), 21)
        self.assertTrue(all(not site["hook_approved"] for site in self.data["sites"]))


    def test_review_matches_investigation_manifest(self):
        self.assertEqual(MODULE.validate_review(self.data), [])

    def test_review_address_must_match_manifest(self):
        self.data["sites"][0]["address"] = "0x02000000"
        self.assertTrue(any("differs from the hook investigation manifest" in e
                            for e in MODULE.validate_review(self.data)))

    def test_missing_review_site_rejected(self):
        self.data["sites"].pop()
        self.assertTrue(any("missing manifest sites" in e
                            for e in MODULE.validate_review(self.data)))

    def test_approval_flag_rejected_without_exact_evidence(self):
        self.data["sites"][0]["hook_approved"] = True
        self.assertTrue(any("hook_approved" in e
                            for e in MODULE.validate_review(self.data)))

    def test_instruction_mode_cannot_be_guessed(self):
        self.data["sites"][0]["instruction_mode"] = "arm"
        self.assertTrue(any("instruction_mode" in e
                            for e in MODULE.validate_review(self.data)))

    def test_original_bytes_cannot_be_fabricated(self):
        self.data["sites"][0]["inspection_window_hex"] = "00" * 16
        self.assertTrue(any("inspection_window_hex" in e
                            for e in MODULE.validate_review(self.data)))

    def test_code_cave_cannot_be_claimed_verified(self):
        self.data["sites"][0]["code_cave_verified"] = True
        self.assertTrue(any("code_cave_verified" in e
                            for e in MODULE.validate_review(self.data)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
