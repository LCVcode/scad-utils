use <../../scad-utils/round-poly.scad>
use <../../scad-utils/modifiers.scad>


$fn = $preview ? 24 : 128;


// Part parameters (may be changed)
HOOK_THICKNESS = 7.08;
HOOK_LENGTH = 34;
CAP_THICKNESS = 4;

// Real-world measurements (do not change)
WIRE_DIAMETER = 2.6;
WIRE_HORIZ_SECTION_LENGTH = 11; // This is the length of straight wire that the hook rests on
OUTER_CLEARANCE_WIDTH = 27; // This is the outer width of the entire mechanism on the table
DIST_TO_TABLE_TOP = 3.42;
ROUND_RADIUS = 10;
LATCH_ROUND_HEIGHT = 11.1;
LATCH_ANGLE = 15;


// This is the profile of the hook at interfaces with the mechanism
function hook_profile() = let (
  y0=-DIST_TO_TABLE_TOP,
  x1=LATCH_ROUND_HEIGHT, y1=-DIST_TO_TABLE_TOP,
  dx=sin(LATCH_ANGLE), dy=cos(LATCH_ANGLE),
  x2=x1-HOOK_LENGTH*dx, y2=y1-HOOK_LENGTH*dy,
  x3=x2+dy*HOOK_THICKNESS, y3=y2-dx*HOOK_THICKNESS,
  y4=y1-HOOK_THICKNESS/dx,
  r1=HOOK_THICKNESS/2-0.1,
  r2=WIRE_DIAMETER/2+0.1
) 
[
    [0, 0, 1],
    [0, y0, DIST_TO_TABLE_TOP/2],
    [x1, y1, 4],
    [x2, y2, r1],
    [x3, y3, r1],
    [x1, y4, r2],
    [x1 + 15, y3, 0.6],
    [x1 + 2, 0, 1],
];

// This is the profile needed for clearance around the sides of the mechanism
function clearance_profile() = let (
  y0=-DIST_TO_TABLE_TOP,
  x1=LATCH_ROUND_HEIGHT, y1=-DIST_TO_TABLE_TOP,
  dx=sin(LATCH_ANGLE), dy=cos(LATCH_ANGLE),
  x2=x1-HOOK_LENGTH*dx*0.3, y2=y1-HOOK_LENGTH*dy*0.3,
  y3=y1-HOOK_LENGTH*dy-dx*HOOK_THICKNESS,
  y4=y1-HOOK_THICKNESS/dx,
  r1=HOOK_THICKNESS/2-0.1,
  r2=r1*7
) 
[
    [0, 0, 1],
    [0, y0, DIST_TO_TABLE_TOP/2],
    [x1, y1, 4],
    [x2, y2, r1],
    [x1, y4, r2],
    [x1 + 15, y3, 0.6],
    [x1 + 2, 0, 1],
];

module hook() {
  rotate([90, 0, 0])
  linear_extrude(WIRE_HORIZ_SECTION_LENGTH, center=true, convexity=10, twist=0, slices=20, scale=1.0)
  round_poly(hook_profile());
}

module clearance_zone() {
  copy_mirror_y()
  translate([0, -WIRE_HORIZ_SECTION_LENGTH/2 + 0.1, 0])
  rotate([90, 0, 0])
  linear_extrude((OUTER_CLEARANCE_WIDTH - WIRE_HORIZ_SECTION_LENGTH)/2 + 0.2)
  round_poly(clearance_profile());
}

module side_caps() {
  copy_mirror_y()
    translate([0, -OUTER_CLEARANCE_WIDTH/2, 0])
    rotate([90, 0, 0]) 
    hull()
    linear_extrude(CAP_THICKNESS, center=false) {
      translate([5, -50, 0])
      circle(r=5);
      round_poly(hook_profile());
    }
}

module child_table_mount() {
  union() {
    hook();
    clearance_zone();
    side_caps();
  }
}
child_table_mount();
