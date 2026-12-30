import importlib.util
from pathlib import Path
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "tools/blood_project.py"
spec = importlib.util.spec_from_file_location("blood_project", SCRIPT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class ProjectTests(unittest.TestCase):
    def test_resolves_nested_file_and_entry(self):
        with tempfile.TemporaryDirectory() as tmp:
            package = Path(tmp) / "sample"
            source = package / "src/main.blood"
            source.parent.mkdir(parents=True)
            source.touch()
            (package / "package.blood").write_text('Package { entry: "sample.main" }')
            self.assertEqual(module.package_for(source), package)
            self.assertEqual(module.entry_for(package), "sample.main")

    def test_missing_manifest_and_entry(self):
        with tempfile.TemporaryDirectory() as tmp:
            package = Path(tmp)
            with self.assertRaises(ValueError):
                module.package_for(package)
            (package / "package.blood").write_text("Package {}")
            with self.assertRaises(ValueError):
                module.entry_for(package)


if __name__ == "__main__":
    unittest.main()
