$fn = $preview ? 16 : 180;


use <../../scad-utils/round-poly.scad>
use <../../scad-utils/scale.scad>


// PLUG PARAMETERS
TRAY_HOLE_DIAMETER = 15;
FLANGE_DIAMETER = 25;
FLANGE_HEIGHT = 2.2;
DRAIN_LENGTH = inches(1);
DRAIN_THICKNESS = 2.5;
DRAIN_TOL = 0.5;
LIP_WIDTH = 2;
RING_HEIGHT = 1.5;
RING_THICKNESS = 1;

// PIPE PARAMETERS
INSERT_TOL = 0.3;

// Calculated values (do not change)
DRAIN_ID = TRAY_HOLE_DIAMETER - 2 * (DRAIN_TOL + DRAIN_THICKNESS);

module plug() {
  x2 = TRAY_HOLE_DIAMETER/2 - DRAIN_TOL;
  x1 = x2 - DRAIN_THICKNESS;
  x3 = FLANGE_DIAMETER/2;
  x4 = x1 + LIP_WIDTH;
  x5 = x4 + RING_THICKNESS;
  // x6 = x5 + RING_HEIGHT;
  y1 = FLANGE_HEIGHT;
  y2 = -max(1, DRAIN_LENGTH - DRAIN_THICKNESS);
  y3 = y2 - DRAIN_THICKNESS;
  y4 = y1 + RING_HEIGHT;
  r1 = RING_THICKNESS/4;
  r2 = DRAIN_THICKNESS/2;

  rotate_extrude()
  round_poly([
    [x1, y1, r1],
    [x4, y1,  0],
    [x4, y4, r1],
    [x5, y4, r2],
    // [x6, y1,  0],
    [x3, y1, r2],
    [x3,  0,  0],
    [x2,  0,  0],
    [x2, y2, r2],
    [x1, y3, r1],
  ]);
}

module pipe(height, tolerance=0) {
  x1 = TRAY_HOLE_DIAMETER/2 - DRAIN_TOL - DRAIN_THICKNESS;
  x2 = x1 + LIP_WIDTH - tolerance;
  x3 = x2 + RING_THICKNESS;
  y1 = height;
  y2 = -RING_HEIGHT;
  r1 = min(RING_THICKNESS,LIP_WIDTH-INSERT_TOL)/2;

  rotate_extrude()
  translate([0, RING_HEIGHT, 0])
  round_poly([
   [x2, y1, r1],
   [x3, y1,  0],
   [x3,  0,  0],
   [x2,  0,  0],
   [x2, y2, r1],
   [x1, y2, r1],
  ]);
}

module cool_pipe(height, tolerance=0) {
  hole_height = inches(0.5);
  cap_height = 16;
  full_height = height + hole_height + cap_height;

  difference() {
    pipe(full_height);
    translate([0, 0, DRAIN_ID/4 + RING_HEIGHT + height])
      rotate([0, 90, 0])
      linear_extrude(2*TRAY_HOLE_DIAMETER, center=true) {
        hull() {
          translate([-DRAIN_ID/2, 0, 0])
            circle(d=DRAIN_ID);
          circle(d=DRAIN_ID/2);
        }
      }
  }
}

translate([0, 0, -FLANGE_HEIGHT - RING_HEIGHT])
plug();
!cool_pipe(inches(0.55));
