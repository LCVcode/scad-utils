---
name: openscad-style
description: Personal OpenSCAD style and standards. Use whenever writing, modifying, reviewing, debugging, or otherwise working with OpenSCAD (.scad) files.
---

## File and directory names

- Use lowercase kebab-case for file and directory names: hyphens, not underscores, spaces, or special characters. Preserve conventional names such as `README.md` and `SKILL.md`.
- Update imports and other path references when renaming; this convention applies to paths, not OpenSCAD identifiers.

## File hygiene

- Use LF line endings for source and text files, enforced by `.gitattributes`.
- Keep `.scad` files non-executable; reserve executable permissions for runnable scripts.

## Shared utilities

- Keep reusable OpenSCAD geometry and helpers in `utils/`; reuse one canonical implementation instead of duplicating helpers.

## Import paths

- Write `use` and `include` paths relative to the SCAD file containing them, using forward slashes.
- Do not rely on the working directory or configured library search paths for repository-local imports. Update affected imports when moving files.
- Run `python3 validate-imports.py` after changing imports or moving SCAD files; fix all reported paths before committing.

## Render resolution

- Use `$fn = $preview ? 16 : 128;` near the top for native curved geometry; adjust counts to the model's scale, fit requirements, and rendering cost.
- When cleaning up fixed or missing native resolution settings, adopt this dynamic `$fn` pattern; preserve existing `$preview`-dependent settings.
- Trust custom polygon/edge generation; do not rewrite its sampling or resolution controls.
- Do not add unused `$fn` settings to math, transform, polygon-only, or empty files. Reuse included settings where applicable.
