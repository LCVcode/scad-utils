use <../utils/paths.scad>

// Open directly for the gallery, or select test_case in the Customizer / -D.
// Library functions only return lists. This file supplies the display geometry.
// Open centerlines are drawn as thin round-ended strokes for visibility;
// actual wall profiles have flat caps, created by curved_path_outline().
//
// Positive cases: gallery, closed, open, offsets, wall, one-sided, s-wall,
// straight, collinear, zero-radius, touching, regressions.
// Negative cases at the bottom should assert clearly without math warnings.

test_case = "gallery";
resolution = $preview ? 30 : 3;
$fn = $preview ? 16 : 128;
height = 2;

function closed_profile(radius=6) = let(
  x1 = 0, x2 = 30, y1 = 0, y2 = 30
) [
  [x1, y1, radius], [x2, y1, radius],
  [x2, y2, radius], [x1, y2, radius]
];

function open_profile(radius=8) = let(
  x1 = 0, x2 = 30, y1 = 0, y2 = 30
) [[x1, y1], [x2, y1, radius], [x2, y2]];

function s_profile() = let(
  x1 = 0, x2 = 25, x3 = 50, y1 = 0, y2 = 25, radius = 5
) [[x1, y1], [x2, y1, radius], [x2, y2, radius], [x3, y2]];

function straight_profile() = let(x1 = 0, x2 = 30, y1 = 0)
  [[x1, y1], [x2, y1]];

function collinear_profile() = let(x1 = 0, x2 = 15, x3 = 30, y1 = 0, radius = 6)
  [[x1, y1], [x2, y1, radius], [x3, y1]];

function concave_profile() = let(
  x1 = 0, x2 = 15, x3 = 30, y1 = 0, y2 = 15, y3 = 30, radius = 3
) [
  [x1, y1, radius], [x3, y1, radius], [x3, y2, radius],
  [x2, y2, radius], [x2, y3, radius], [x1, y3, radius]
];

function angled_profile() = let(
  x1 = 0, x2 = 5, x3 = 25, x4 = 30, y1 = 0, y2 = 30, radius = 3
) [[x1, y1, radius], [x4, y1, radius], [x3, y2, radius], [x2, y2, radius]];

function same_order(A, B, tolerance=0.000001, index=0) =
  len(A) != len(B) ? false : index == len(A) ? true :
  norm(A[index] - B[index]) <= tolerance && same_order(A, B, tolerance, index+1);

function same_samples(A, B, tolerance=0.000001, index=0) =
  len(A) != len(B) ? false : index == len(A) ? true :
  min([for (point = B) norm(A[index] - point)]) <= tolerance &&
  same_samples(A, B, tolerance, index+1);

module regressions() {
  open = open_profile();
  closed = closed_profile();
  profiles = [open, closed, s_profile(), straight_profile(), collinear_profile(),
              concave_profile(), angled_profile(), closed_profile(0), closed_profile(15)];
  assert(!curved_path_is_closed(open) && curved_path_is_closed(closed), "Closure notation failed");
  assert(curved_path_points(straight_profile()) == straight_profile(), "Straight endpoints changed");
  assert(len(curved_path_points(collinear_profile())) == 3, "Collinear vertex lost");
  for (profile = profiles, angular_step = [3, 7, 30]) {
    forward = curved_path_points(profile, angular_step);
    reversed = curved_path_points(curved_path_reverse(profile), angular_step);
    assert(same_samples(forward, reversed), "Reversing a path changes sampled geometry or count");
    assert(curved_path_reverse(curved_path_reverse(profile)) == profile, "Double reversal changed path");
  }
  for (profile = [open, s_profile(), straight_profile(), collinear_profile(), closed,
                  concave_profile(), angled_profile()], distance = [-2, 2]) {
    shifted = curved_path_offset(profile, distance);
    restored = curved_path_offset(shifted, -distance);
    reversed_shift = curved_path_offset(curved_path_reverse(profile), -distance);
    assert(same_order(restored, profile), "Offset round trip changed the path");
    assert(same_order(curved_path_reverse(shifted), reversed_shift), "Offset/reversal sign mismatch");
  }
  expected = [[0, 2], [28, 2, 6], [28, 30]];
  assert(same_order(curved_path_offset(open, 2), expected), "Offset coordinates/radius are wrong");
  assert(curved_path_offset(open, 8)[1][2] == 0, "Zero-radius offset must be accepted");
  for (profile = [open, s_profile()], angular_step = [3, 7, 30]) {
    left = curved_path_points(curved_path_offset(profile, 2), angular_step);
    right = curved_path_points(curved_path_offset(profile, -2), angular_step);
    assert(len(left) == len(right), "Parallel arcs sampled differently");
    for (index = [0:len(left)-1])
      assert(abs(norm(left[index]-right[index])-4) < 0.000001, "Wall thickness is not constant");
  }
  outline = curved_path_outline(open, 2, -2);
  assert(curved_path_is_closed(outline), "Outline must be closed");
  assert(outline[0] == [0, 2, 0] && outline[len(outline)-1] == [0, -2, 0],
    "Flat start cap moved beyond the source endpoint");
  echo("PASS: closure, reversal, winding, offsets, round trips, uniform thickness, flat caps");
}

module solid_profile(path) {
  linear_extrude(height=height)
    polygon(curved_path_points(path, resolution));
}

module visible_open_path(path) {
  points = curved_path_points(path, resolution);
  linear_extrude(height=height)
    for (index = [0:len(points)-2]) hull() {
      translate(points[index]) circle(r=0.3);
      translate(points[index+1]) circle(r=0.3);
    }
}

module offsets_example() {
  path = open_profile();
  color("gray") visible_open_path(path);
  color("green") visible_open_path(curved_path_offset(path, 3));
  color("orange") visible_open_path(curved_path_offset(path, -3));
}

module gallery() {
  x1 = 0; x2 = 50; x3 = 100;
  y1 = 0; y2 = 50;
  translate([x1, y1, 0]) solid_profile(closed_profile());
  translate([x2, y1, 0]) visible_open_path(open_profile());
  translate([x3, y1, 0]) offsets_example();
  translate([x1, y2, 0]) solid_profile(curved_path_outline(open_profile(), 2, -2));
  translate([x2, y2, 0]) solid_profile(curved_path_outline(open_profile(), 4, 0));
  translate([x3, y2, 0]) solid_profile(curved_path_outline(s_profile(), 2, -2));
}

if (test_case == "gallery" || test_case == "regressions") regressions();

if (test_case == "gallery") gallery();
else if (test_case == "regressions") { }
else if (test_case == "closed") solid_profile(closed_profile());
else if (test_case == "open") visible_open_path(open_profile());
else if (test_case == "offsets") offsets_example();
else if (test_case == "wall") solid_profile(curved_path_outline(open_profile(), 2, -2));
else if (test_case == "one-sided") solid_profile(curved_path_outline(open_profile(), 4, 0));
else if (test_case == "s-wall") solid_profile(curved_path_outline(s_profile(), 2, -2));
else if (test_case == "straight") solid_profile(curved_path_outline(straight_profile(), 2, -2));
else if (test_case == "collinear") solid_profile(curved_path_outline(collinear_profile(), 2, -2));
else if (test_case == "zero-radius") visible_open_path(curved_path_offset(open_profile(), 8));
else if (test_case == "touching") solid_profile(closed_profile(15));
else if (test_case == "negative-offset-radius") visible_open_path(curved_path_offset(open_profile(), 9));
else if (test_case == "overlap") solid_profile(closed_profile(16));
else if (test_case == "open-overlap") visible_open_path(open_profile(31));
else if (test_case == "duplicate") visible_open_path([[0, 0], [0, 0, 2], [30, 30]]);
else if (test_case == "reversal") visible_open_path([[0, 0], [30, 0, 2], [10, 0]]);
else if (test_case == "closed-duplicate") solid_profile(concat(closed_profile(), [[0, 0, 6]]));
else if (test_case == "mixed-endpoints") visible_open_path([[0, 0], [30, 0, 8], [30, 30, 0]]);
else if (test_case == "middle-endpoint") visible_open_path([[0, 0], [30, 0], [30, 30]]);
else if (test_case == "negative-radius") visible_open_path(open_profile(-1));
else if (test_case == "not-a-list") visible_open_path("bad");
else if (test_case == "too-few") visible_open_path([[0, 0]]);
else if (test_case == "closed-too-few") solid_profile([[0, 0, 1], [30, 0, 1]]);
else if (test_case == "bad-coordinate") visible_open_path([["bad", 0], [30, 30]]);
else if (test_case == "infinite-coordinate") visible_open_path([[1/0, 0], [30, 30]]);
else if (test_case == "bad-radius") visible_open_path(open_profile("bad"));
else if (test_case == "infinite-radius") visible_open_path(open_profile(1/0));
else if (test_case == "bad-resolution") echo(curved_path_points(open_profile(), "bad"));
else if (test_case == "zero-resolution") echo(curved_path_points(open_profile(), 0));
else if (test_case == "negative-resolution") echo(curved_path_points(open_profile(), -3));
else if (test_case == "bad-offset") echo(curved_path_offset(open_profile(), "bad"));
else if (test_case == "zero-width") echo(curved_path_outline(open_profile(), 2, 2));
else if (test_case == "closed-outline") echo(curved_path_outline(closed_profile(), 2, -2));
else assert(false, str("Unknown test_case: ", test_case));
