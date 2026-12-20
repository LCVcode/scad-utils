# Cleanup TODOs

## Future research: general edge rounding

- Find a more general way to round/fillet edges, especially on complex geometry. OpenSCAD lacks a built-in general edge-fillet operation, leaving a significant tooling gap.
- Aim for no sharp corners unless they serve a specific purpose.
- Profile-based modeling currently helps: smooth arcs in a 2D profile become long curved surfaces when extruded, but this does not solve rounding arbitrary 3D edges.

## Low priority

- Separate top-level demo geometry from reusable definitions in `utils/`, potentially moving demos into `examples/`.
