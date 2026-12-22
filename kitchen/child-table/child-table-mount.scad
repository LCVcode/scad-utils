use <../../utils/paths.scad>


// Part parameters (may be changed)
HOOK_THICKNESS = 3;
HOOK_LENGTH = 15;

// Real-world measurements (do not change)
WIRE_DIAMETER = 7;
WIRE_STRAITH_LENGTH = 17;
DIST_TO_TABLE_TOP = 10;
ROUND_RADIUS = 10;
LATCH_ROUND_HEIGHT = 15;
LATCH_ANGLE = 30;

// Calculated values (do not change)

function hook_profile() = let (
  y0=-DIST_TO_TABLE_TOP,
  x1=LATCH_ROUND_HEIGHT, y1=-DIST_TO_TABLE_TOP,
  dx=sin(LATCH_ANGLE), dy=cos(LATCH_ANGLE),
  x2=x1-HOOK_LENGTH*dx, y2=y1-HOOK_LENGTH*dy,
  x3=x2+dy*HOOK_THICKNESS, y3=y2-dx*HOOK_THICKNESS,
  y4=y1-HOOK_THICKNESS/sin(LATCH_ANGLE),
  r1=HOOK_THICKNESS/2-0.1
) 
[
    [0, 0, 1],
    [0, y0, DIST_TO_TABLE_TOP/2],
    [x1, y1, 4],
    [x2, y2, r1],
    [x3, y3, r1],
    [x1, y4, WIRE_DIAMETER/2],
    [x1 + 5, y3, 0.6],
    [x1 + 5, 0, 1],
];

module hook() {
  polygon(curved_path_points(hook_profile()));
}

hook();
