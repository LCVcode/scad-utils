"""Run with: python3 tests/test-validate-imports.py"""

import contextlib
import io
import runpy
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "validate-imports.py"
MODULE = runpy.run_path(str(SCRIPT))
imports = MODULE["imports"]
validate = MODULE["validate"]
main = MODULE["main"]


class ImportTests(unittest.TestCase):
    def test_directives_comments_and_strings(self) -> None:
        source = '''// use <missing.scad>
/* include <also-missing.scad> */
echo("use <fake.scad>", "escaped \\" include <fake.scad>");
use /* explanation */ <a.scad>
include\n<b.scad>
useful(); my_include();
'''
        self.assertEqual(
            list(imports(source)), [(4, "use", "a.scad"), (5, "include", "b.scad")]
        )

    def test_malformed_and_empty_targets(self) -> None:
        self.assertEqual(
            list(imports('use "wrong.scad";\ninclude <>')),
            [(1, "use", None), (2, "include", "")],
        )

    def test_recursive_resolution_and_specific_errors(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "nested").mkdir()
            (root / "helper.scad").write_text("", encoding="utf-8")
            (root / "nested" / "part.scad").write_text(
                "use <../helper.scad>\ninclude <missing.scad>\nuse <../nested>\n",
                encoding="utf-8",
            )
            files, count, errors = validate(root)
            self.assertEqual((files, count), (2, 3))
            self.assertEqual(len(errors), 2)
            self.assertIn("nested/part.scad:2: include <missing.scad>", errors[0])
            self.assertIn("nested/part.scad:3: use <../nested>", errors[1])

    def test_ignore_git_and_non_scad_files(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / ".git").mkdir()
            (root / ".git" / "ignored.scad").write_text("use <bad>")
            (root / "notes.txt").write_text("include <bad>")
            self.assertEqual(validate(root), (0, 0, []))

    def test_unreadable_encoding_is_reported(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "bad.scad").write_bytes(b"\xff")
            self.assertIn("bad.scad: cannot read file", validate(root)[2][0])

    def test_exit_status_and_output(self) -> None:
        for errors, expected in [([], 0), (["part.scad:1: use <bad>"], 1)]:
            with self.subTest(expected=expected):
                output = io.StringIO()
                with (
                    patch.dict(main.__globals__, validate=lambda root: (1, 1, errors)),
                    contextlib.redirect_stdout(output),
                    contextlib.redirect_stderr(output),
                ):
                    self.assertEqual(main(), expected)
                self.assertIn("FAILED" if errors else "OK", output.getvalue())


if __name__ == "__main__":
    unittest.main()
