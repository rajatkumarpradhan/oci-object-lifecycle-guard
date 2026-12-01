import json
import unittest

from fn.audit.auditor import (
    MAX_TRACKED_BYTES,
    classify,
    format_finding,
    handle,
    normalize_event,
)

GOOD = {
    "bucketName": "lifecycle-guard-data",
    "objectName": "reports/2026/summary.pdf",
    "sizeBytes": 2048,
    "contentType": "application/pdf",
}


class TestNormalize(unittest.TestCase):
    def test_good_event(self):
        norm = normalize_event(dict(GOOD))
        self.assertEqual(norm["bucket"], "lifecycle-guard-data")
        self.assertEqual(norm["size_bytes"], 2048)

    def test_missing_field_rejected(self):
        with self.assertRaises(ValueError):
            normalize_event({"bucketName": "b"})

    def test_non_dict_rejected(self):
        with self.assertRaises(ValueError):
            normalize_event(["b", "o"])

    def test_empty_object_name_rejected(self):
        with self.assertRaises(ValueError):
            normalize_event({"bucketName": "b", "objectName": ""})

    def test_bool_size_rejected(self):
        with self.assertRaises(ValueError):
            normalize_event(dict(GOOD, sizeBytes=True))

    def test_negative_size_rejected(self):
        with self.assertRaises(ValueError):
            normalize_event(dict(GOOD, sizeBytes=-1))

    def test_default_content_type(self):
        ev = dict(GOOD)
        del ev["contentType"]
        self.assertEqual(normalize_event(ev)["content_type"], "application/octet-stream")


class TestClassify(unittest.TestCase):
    def test_tracked(self):
        self.assertEqual(classify(normalize_event(dict(GOOD))), "tracked")

    def test_excluded_tmp_prefix(self):
        ev = dict(GOOD, objectName="tmp/scratch.bin")
        self.assertEqual(classify(normalize_event(ev)), "excluded")

    def test_excluded_trash_prefix(self):
        ev = dict(GOOD, objectName=".trash/old.bin")
        self.assertEqual(classify(normalize_event(ev)), "excluded")

    def test_oversized(self):
        ev = dict(GOOD, sizeBytes=MAX_TRACKED_BYTES + 1)
        self.assertEqual(classify(normalize_event(ev)), "oversized")

    def test_exactly_max_tracked(self):
        ev = dict(GOOD, sizeBytes=MAX_TRACKED_BYTES)
        self.assertEqual(classify(normalize_event(ev)), "tracked")


class TestFormatAndHandle(unittest.TestCase):
    def test_tracked_finding_mentions_policy(self):
        norm = normalize_event(dict(GOOD))
        msg = format_finding(norm, "tracked", 30, 90)
        self.assertIn("archive after 30 days", msg)
        self.assertIn("summary.pdf", msg)

    def test_oversized_finding(self):
        norm = normalize_event(dict(GOOD))
        msg = format_finding(norm, "oversized", 30, 90)
        self.assertIn("review manually", msg)

    def test_excluded_finding(self):
        norm = normalize_event(dict(GOOD))
        msg = format_finding(norm, "excluded", 30, 90)
        self.assertIn("excluded prefix", msg)

    def test_handle_good(self):
        out = handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["classification"], "tracked")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("{oops")["ok"])

    def test_handle_bad_event(self):
        out = handle(json.dumps({"objectName": "x"}))
        self.assertFalse(out["ok"])
        self.assertIn("missing fields", out["error"])

    def test_handle_custom_policy_bounds(self):
        out = handle(json.dumps(GOOD), archive_after_days=14, expire_after_days=45)
        self.assertIn("archive after 14 days", out["finding"])


if __name__ == "__main__":
    unittest.main()
