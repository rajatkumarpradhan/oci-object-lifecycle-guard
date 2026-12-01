import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODULES = ("storage", "events", "notifications")
TF_DIRS = [os.path.join(ROOT, "terraform", "modules", m) for m in MODULES] + [
    os.path.join(ROOT, "terraform", "environments", "dev")
]

OCID_RE = re.compile(r"ocid1\.[a-z0-9]+\.oc1\.[a-z0-9-]+\.[a-z0-9]{20,}", re.I)


def tf_files():
    for d in TF_DIRS:
        for dirpath, _dirs, files in os.walk(d):
            for f in files:
                if f.endswith(".tf"):
                    yield os.path.join(dirpath, f)


class TestNoSecrets(unittest.TestCase):
    def test_no_real_ocids_committed(self):
        for path in tf_files():
            with open(path) as fh:
                body = fh.read()
            hits = [m for m in OCID_RE.findall(body) if "tftest" not in m]
            self.assertEqual(hits, [], "%s contains a real-looking OCID" % path)

    def test_sensitive_vars_marked(self):
        seen = {}
        for path in tf_files():
            with open(path) as fh:
                body = fh.read()
            for m in re.finditer(r'variable\s+"([^"]+)"\s*\{([^}]*)\}', body, re.S):
                seen[m.group(1)] = m.group(2)
        for name in ("alert_email", "subscription_endpoint"):
            self.assertIn(name, seen)
            self.assertIn("sensitive", seen[name], "%s must be sensitive" % name)

    def test_tfvars_not_committed(self):
        dev = os.path.join(ROOT, "terraform", "environments", "dev")
        self.assertFalse(os.path.exists(os.path.join(dev, "terraform.tfvars")))


class TestStructure(unittest.TestCase):
    def test_every_module_has_versions_and_outputs(self):
        for d in TF_DIRS[:3]:
            for f in ("versions.tf", "outputs.tf", "main.tf", "variables.tf"):
                self.assertTrue(
                    os.path.exists(os.path.join(d, f)),
                    "%s missing %s" % (d, f),
                )

    def test_environment_wires_all_modules(self):
        with open(os.path.join(TF_DIRS[3], "main.tf")) as fh:
            body = fh.read()
        for mod in MODULES:
            self.assertIn('source = "../../modules/%s"' % mod, body)

    def test_bucket_blocks_public_access(self):
        with open(os.path.join(ROOT, "terraform", "modules", "storage", "main.tf")) as fh:
            body = fh.read()
        self.assertIn('access_type    = "NoPublicAccess"', body)

    def test_workflow_exists(self):
        self.assertTrue(
            os.path.exists(os.path.join(ROOT, ".github", "workflows", "ci.yml"))
        )


if __name__ == "__main__":
    unittest.main()
