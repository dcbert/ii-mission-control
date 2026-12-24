"""Run against stock illogical-impulse files: python3 -m unittest discover -s tests -v

Set II_SOURCE to a clean checkout of dots/.config/quickshell/ii to override the default.
"""
import filecmp
import importlib.machinery
import importlib.util
import os
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parent.parent
SOURCE = Path(os.environ.get("II_SOURCE") or Path.home() / ".cache/dots-hyprland/dots/.config/quickshell/ii")
loader = importlib.machinery.SourceFileLoader("mission_control", str(ROOT / "mission-control"))
mc = importlib.util.module_from_spec(importlib.util.spec_from_loader("mission_control", loader))
loader.exec_module(mc)


def differing(a, b):
    cmp, out = filecmp.dircmp(a, b), []
    stack = [cmp]
    while stack:
        c = stack.pop()
        out += c.diff_files + c.left_only + c.right_only
        stack += c.subdirs.values()
    return out


@unittest.skipUnless(SOURCE.exists(), "no stock illogical-impulse files found")
class ShellEdits(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.shell = Path(tmp.name) / "ii"
        shutil.copytree(SOURCE, self.shell)

    def test_every_edit_matches(self):
        changed, skipped, _ = mc.patch_shell(self.shell)
        self.assertTrue(changed)
        self.assertEqual(skipped, [])

    def test_second_run_changes_nothing(self):
        _, _, first = mc.patch_shell(self.shell)
        changed, _, second = mc.patch_shell(self.shell)
        self.assertFalse(changed)
        self.assertEqual(first, second)

    def test_unpatch_restores_stock_files(self):
        mc.patch_shell(self.shell)
        mc.unpatch_shell(self.shell)
        self.assertEqual(differing(SOURCE, self.shell), [])

    def test_changed_file_is_left_alone(self):
        path = self.shell / "modules/ii/bar/BarContent.qml"
        path.write_text(path.read_text().replace("Resources {", "NewResources {"))
        before = path.read_text()
        _, skipped, _ = mc.patch_shell(self.shell)
        self.assertEqual(skipped, ["modules/ii/bar/BarContent.qml"])
        self.assertEqual(path.read_text(), before)

    def test_upgrade_replaces_edits_of_the_previous_version(self):
        rel = "modules/common/widgets/Pill.qml"
        path = self.shell / rel
        old = [("radius: Math.min(width, height) / 2", "radius: 3 // old theme version")]
        path.write_text(mc.patch_text(path.read_text(), old))
        with mock.patch.object(mc, "PREVIOUS", {rel: old}):
            _, skipped, _ = mc.patch_shell(self.shell)
            self.assertEqual(skipped, [])
            mc.unpatch_shell(self.shell)
        self.assertEqual(differing(SOURCE, self.shell), [])

    def test_missing_bar_restores_files(self):
        state = Path(self.shell).parent / "state.json"
        bar = iter([True, False])
        with mock.patch.multiple(
            mc, SHELL=self.shell, STATE_FILE=state, load_events=lambda: [], notify=lambda text: None,
            shell_survived=lambda before: True, widget_errors=lambda: [], bar_visible=lambda: next(bar),
        ):
            self.assertFalse(mc.apply_shell())
        self.assertEqual(differing(SOURCE, self.shell), [])

    def test_failed_load_restores_files_and_is_not_retried(self):
        state = Path(self.shell).parent / "state.json"
        with mock.patch.multiple(
            mc, SHELL=self.shell, STATE_FILE=state, load_events=lambda: [], notify=lambda text: None,
            shell_survived=lambda before: False, bar_visible=lambda: True,
        ):
            self.assertFalse(mc.apply_shell())
            self.assertEqual(differing(SOURCE, self.shell), [])
            self.assertFalse(mc.apply_shell(auto=True))
            self.assertEqual(differing(SOURCE, self.shell), [])


class LockScreen(unittest.TestCase):
    def test_config_has_no_placeholders_left(self):
        text = mc.lock_config(2, Path("/x"))
        self.assertNotRegex(text, r"<-?\d+>|@[A-Z]+@")
        self.assertIn("size = 680, 96", text)
        self.assertIn("path = /x/assets/wallpaper.png", text)


    def test_scale_uses_physical_pixels(self):
        monitors = '[{"width": 2560, "height": 1600, "scale": 1.6, "transform": 0}]'
        with mock.patch.object(mc, "run", lambda *cmd: mock.Mock(stdout=monitors)):
            self.assertAlmostEqual(mc.screen_scale(), 1600 / 1080)


class Settings(unittest.TestCase):
    def test_missing_key_round_trip(self):
        data = {"a": {}}
        self.assertEqual(mc.get_key(data, "a.b"), mc.MISSING)
        mc.set_key(data, "a.b", 1)
        mc.set_key(data, "a.b", mc.MISSING)
        self.assertEqual(data, {"a": {}})


if __name__ == "__main__":
    unittest.main()
