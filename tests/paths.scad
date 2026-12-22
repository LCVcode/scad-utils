use <../utils/paths.scad>

// Ordinary [x, y] paths have explicit closed=false/true intent, not markers.
// Open for the gallery; choose test_case to exercise an individual error.
// Offset/outline cases must assert "not implemented yet".

test_case = "gallery";
$fn = $preview ? 16 : 128;
height = 2;

function open_profile() = let(x1 = 0, x2 = 20, y1 = 0, y2 = 25)
  [[x1, y1], [x2, y1], [x2, y2]];

function closed_profile() = let(x1 = 0, x2 = 20, y1 = 0, y2 = 25)
  [[x1, y1], [x2, y1], [x2, y2], [x1, y2]];

function straight_profile() = let(x1 = 0, x2 = 20, y1 = 0)
  [[x1, y1], [x2, y1]];

function collinear_profile() = let(x1 = 0, x2 = 10, x3 = 20, y1 = 0)
  [[x1, y1], [x2, y1], [x3, y1]];

module regressions() {
  open = open_profile();
  closed = closed_profile();
  straight = straight_profile();
  collinear = collinear_profile();
  assert(!path_is_closed(open), "Default closure must be open");
  assert(!path_is_closed(closed), "Closure must not be guessed from the coordinates");
  assert(path_is_closed(closed, closed=true), "Explicit closed flag was lost");
  for (profile = [open, straight, collinear]) {
    assert(validate_path(profile), "Valid open path rejected");
    assert(path_points(profile) == profile, "Ordinary sampling must be identity");
    assert(path_reverse(path_reverse(profile)) == profile, "Double reversal changed open path");
  }
  expected = [[20, 25], [20, 0], [0, 0]];
  assert(path_reverse(open) == expected, "Incorrect reversed order");
  assert(path_reverse(path_reverse(closed, true), true) == closed,
    "Double reversal changed closed path");
  assert(path_points(closed, true) == closed, "Implicit closure must not append a point");

  // The converter's output can be consumed as ordinary paths, with the caller
  // retaining the closure flag instead of attempting to infer it from points.
  curved = [[0, 0, 3], [20, 0, 3], [20, 25, 3], [0, 25, 3]];
  sampled = curved_path_points(curved);
  assert(path_points(sampled, true) == sampled, "Sampled curved profile is not a valid ordinary path");
  echo("PASS: ordinary validation, explicit closure, identity, reversal, sampled-path interoperability");
}

module visible_open_path(path) {
  points = path_points(path);
  linear_extrude(height=height)
    for (index = [0:len(points)-2]) hull() {
      translate(points[index]) circle(r=0.3);
      translate(points[index+1]) circle(r=0.3);
    }
}

module solid_profile(path) {
  linear_extrude(height=height) polygon(path_points(path, closed=true));
}

module gallery() {
  x1 = 0; x2 = 35; x3 = 70;
  y1 = 0; y2 = 40;
  translate([x1, y1, 0]) solid_profile(closed_profile());
  translate([x2, y1, 0]) solid_profile(path_reverse(closed_profile(), true));
  translate([x3, y1, 0]) visible_open_path(open_profile());
  translate([x1, y2, 0]) visible_open_path(path_reverse(open_profile()));
  translate([x2, y2, 0]) visible_open_path(straight_profile());
  translate([x3, y2, 0]) visible_open_path(collinear_profile());
}

if (test_case == "gallery" || test_case == "regressions") regressions();

if (test_case == "gallery") gallery();
else if (test_case == "regressions") { }
else if (test_case == "open") visible_open_path(open_profile());
else if (test_case == "closed") solid_profile(closed_profile());
else if (test_case == "reversed") visible_open_path(path_reverse(open_profile()));
else if (test_case == "straight") visible_open_path(straight_profile());
else if (test_case == "collinear") visible_open_path(collinear_profile());
else if (test_case == "offset") echo(path_offset(open_profile(), 2));
else if (test_case == "closed-offset") echo(path_offset(closed_profile(), 2, true));
else if (test_case == "outline") echo(path_outline(open_profile(), 2, -2));
else if (test_case == "bad-closure") echo(path_is_closed(open_profile(), closed="bad"));
else if (test_case == "not-a-list") echo(path_points("bad"));
else if (test_case == "empty") echo(path_points([]));
else if (test_case == "too-few") echo(path_points([[0, 0]]));
else if (test_case == "closed-too-few") echo(path_points(straight_profile(), true));
else if (test_case == "point-not-a-list") echo(path_points([1, [20, 0]]));
else if (test_case == "extra-field") echo(path_points([[0, 0, 3], [20, 0]]));
else if (test_case == "bad-coordinate") echo(path_points([["bad", 0], [20, 0]]));
else if (test_case == "infinite-coordinate") echo(path_points([[1/0, 0], [20, 0]]));
else if (test_case == "duplicate") echo(path_points([[0, 0], [0, 0], [20, 0]]));
else if (test_case == "closed-duplicate") echo(path_points(concat(closed_profile(), [[0, 0]]), true));
else if (test_case == "reversal") echo(path_points([[0, 0], [20, 0], [10, 0]]));
else if (test_case == "closing-reversal") echo(path_reverse([[0, 0], [20, 0], [30, 0]], true));
else assert(false, str("Unknown test_case: ", test_case));
