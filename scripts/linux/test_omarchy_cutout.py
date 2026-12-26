"""Exercise the offline restore without connecting to the desktop."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
DEFAULTS = 'require("default.hypr.omarchy")\nrequire("default.hypr.toggles")\n'
INCLUDE = 'require("hypr.cutout-fullscreen")\n'
MONITORS = 'dofile(os.getenv("HOME") .. "/.config/hypr/hyprmoncfg-monitors.lua")\n'


class CutoutInstallTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.lua = self.home / '.config/hypr/hyprland.lua'
        self.guard = self.lua.with_name('cutout-fullscreen.lua')
        self.shell = self.home / '.config/omarchy/shell.json'
        self.plugin = self.shell.parent / 'plugins/muness.cutout-bar'
        self.lua.parent.mkdir(parents=True)
        self.shell.parent.mkdir(parents=True)
        self.lua.write_text(DEFAULTS + MONITORS)

    def install(self, success=True):
        result = subprocess.run([HERE / 'install-omarchy-cutout', '--files-only'],
                                env={'HOME': str(self.home), 'PATH': os.environ['PATH']},
                                capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, success, result.stderr)

    def test_repeat_with_monitor_manager_and_existing_layout(self):
        settings = '{"bar":{"layout":{"right":[{"id":"my.widget"}]}}}'
        self.shell.write_text(settings)
        self.install()
        self.install()
        self.assertEqual(self.lua.read_text(), DEFAULTS + INCLUDE + MONITORS)
        self.assertEqual(self.shell.read_text(), settings)
        self.assertTrue(self.guard.samefile(HERE.parents[1] / 'omarchy-session/.config/hypr' / self.guard.name))
        self.assertTrue(self.plugin.samefile(HERE / self.plugin.name))
        backup, = self.lua.parent.glob('hyprland.lua.bak.*')
        self.assertEqual(backup.read_text(), DEFAULTS + MONITORS)

    def test_stowed_guard_without_monitor_manager(self):
        self.lua.write_text(DEFAULTS.rstrip())
        self.guard.symlink_to(HERE.parents[1] / 'omarchy-session/.config/hypr' / self.guard.name)
        self.install()
        self.assertEqual(self.lua.read_text(), DEFAULTS + INCLUDE)
        self.assertFalse(self.shell.exists())

    def test_conflicts_leave_config_untouched(self):
        self.guard.write_text('local customization')
        self.install(False)
        self.assertEqual(self.guard.read_text(), 'local customization')
        self.guard.unlink()
        for bar in ({'id': 'user.custom'}, {'position': 'bottom'}):
            self.shell.write_text(json.dumps({'bar': bar}))
            self.install(False)
        self.assertEqual(self.lua.read_text(), DEFAULTS + MONITORS)
        self.assertFalse(self.guard.exists())
        self.assertFalse(self.plugin.exists())

    def test_misplaced_include_is_not_duplicated(self):
        self.lua.write_text(DEFAULTS + MONITORS + INCLUDE)
        self.install(False)
        self.assertEqual(self.lua.read_text(), DEFAULTS + MONITORS + INCLUDE)
        self.assertFalse(self.plugin.exists())
