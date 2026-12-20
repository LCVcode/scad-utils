---
name: openscad-style
description: Personal OpenSCAD style and standards. Use whenever writing, modifying, reviewing, debugging, or otherwise working with OpenSCAD (.scad) files.
---

## Part design

- Use simple primitives when they are an extremely obvious fit; otherwise prefer profile-first modeling: define 2D profiles, then extrude, revolve, scale, and transform them into objects.
- Before variable-intensive geometry, especially polygons, define named intermediate coordinates such as `x1`, `x2`, `y1`, and `y2`. Write point lists as simple coordinate tuples like `[[x1, y1], [x2, y1], [x2, y2]]`; keep calculations out of nested lists.
- Favor 3D-printable designs that minimize support material; consider print orientation and avoid steep, unsupported overhangs. Use this preference to interpret design decisions, while letting the user guide part-specific tradeoffs.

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

## Rounded profiles

- Use `rounded_polygon()` from `utils/round-poly.scad` with `[x, y, radius]` vertices; do not repeat the first vertex at the end.
- Allow exactly touching rounds and straight-through vertices; reject overlaps, duplicate consecutive vertices, and reversals clearly rather than silently changing radii. Self-intersections remain unsupported.

## Render resolution

- Use `$fn = $preview ? 16 : 128;` near the top for native curved geometry; adjust counts to the model's scale, fit requirements, and rendering cost.
- When cleaning up fixed or missing native resolution settings, adopt this dynamic `$fn` pattern; preserve existing `$preview`-dependent settings.
- Trust custom polygon/edge generation; do not rewrite its sampling or resolution controls.
- Do not add unused `$fn` settings to math, transform, polygon-only, or empty files. Reuse included settings where applicable.
