import os
import unittest


class TestComponentIntegrity(unittest.TestCase):
    def test_readme_exists(self):
        self.assertTrue(os.path.exists("README.md"), "README.md must be present")

    def test_makefile_exists(self):
        self.assertTrue(os.path.exists("Makefile"), "Makefile must be present")

    def test_ci_workflow_exists(self):
        self.assertTrue(os.path.exists(".github/workflows/ci.yml"), "CI workflow must be present")

    def test_backend_example_exists(self):
        self.assertTrue(os.path.exists("backend.tf.example"), "backend.tf.example must be present")

    def test_verify_script_exists(self):
        path = "scripts/verify_tgw_peering.sh"
        self.assertTrue(os.path.exists(path), f"{path} must be present")
        with open(path, "r", encoding="utf-8") as f:
            content = f.read()
        self.assertIn("describe-transit-gateway-peering-attachments", content)
        self.assertIn("search-transit-gateway-routes", content)

    def test_environment_template_exists(self):
        self.assertTrue(os.path.exists("config/production.env.example"), "Env template must be present")

    def test_gitattributes_exists(self):
        self.assertTrue(os.path.exists(".gitattributes"), ".gitattributes must be present")

    def test_security_policy_exists(self):
        self.assertTrue(os.path.exists("SECURITY.md"), "SECURITY.md must be present")

    def test_architecture_svg_exists(self):
        self.assertTrue(os.path.exists("docs/architecture.svg"), "docs/architecture.svg must be present")
        with open("docs/architecture.svg", "r", encoding="utf-8") as f:
            content = f.read()
            self.assertIn("#ffffff", content, "Architecture SVG must have strict white background")
            self.assertIn("<svg", content, "Valid SVG root element required")

    def test_opentofu_core_manifests(self):
        manifests = [
            "versions.tf",
            "providers.tf",
            "variables.tf",
            "main.tf",
            "peering.tf",
            "route_tables.tf",
            "outputs.tf",
        ]
        for m in manifests:
            self.assertTrue(os.path.exists(m), f"Manifest {m} must be present")
            with open(m, "r", encoding="utf-8") as f:
                self.assertGreater(len(f.read().strip()), 0, f"Manifest {m} must not be empty")


if __name__ == "__main__":
    unittest.main()
