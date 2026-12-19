---
name: openscad-style
description: Personal OpenSCAD style and standards. Use whenever writing, modifying, reviewing, debugging, or otherwise working with OpenSCAD (.scad) files.
---

## Render resolution

- Use `$fn = $preview ? 16 : 128;` near the top for native curved geometry; adjust counts to the model's scale, fit requirements, and rendering cost.
- When cleaning up fixed or missing native resolution settings, adopt this dynamic `$fn` pattern; preserve existing `$preview`-dependent settings.
- Trust custom polygon/edge generation; do not rewrite its sampling or resolution controls.
- Do not add unused `$fn` settings to math, transform, polygon-only, or empty files. Reuse included settings where applicable.
