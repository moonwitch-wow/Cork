from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


class ForeverManifestTests(unittest.TestCase):
    def test_manifest_targets_forever_and_loads_adapter_before_core(self):
        manifest = (ROOT / "Cork.toc").read_text(encoding="utf-8")
        self.assertIn("## Interface: 16001", manifest)
        self.assertIn("## AllowLoadGameType: forever", manifest)
        self.assertLess(manifest.index("ForeverAPI.lua"), manifest.index("Cork.lua"))

    def test_every_lua_file_in_manifest_exists(self):
        manifest = (ROOT / "Cork.toc").read_text(encoding="utf-8")
        entries = [
            line.replace("\\", "/")
            for line in manifest.splitlines()
            if line.endswith(".lua")
        ]
        self.assertTrue(entries)
        for entry in entries:
            with self.subTest(entry=entry):
                self.assertTrue((ROOT / entry).is_file())

    def test_forever_manifest_omits_expansion_only_or_unported_modules(self):
        manifest = (ROOT / "Cork.toc").read_text(encoding="utf-8")
        unsupported = (
            "modules\\ArtifactPowerItems.lua",
            "modules\\ClassHallWorkOrders.lua",
            "modules\\GarrisonBuildings.lua",
            "modules\\GarrisonMissions.lua",
            "modules\\Talents.lua",
            "modules\\Tracking.lua",
        )
        for entry in unsupported:
            with self.subTest(entry=entry):
                self.assertNotIn(entry, manifest)


if __name__ == "__main__":
    unittest.main()
