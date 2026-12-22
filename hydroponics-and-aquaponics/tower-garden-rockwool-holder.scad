use <../utils/scale.scad>
use <../utils/paths.scad>
use <../utils/modifiers.scad>

$fn = $preview ? 16 : 128;

PIPE_ID = 40;
PIPE_OD = 48.8;
PIPE_TOL = 0.5;

FLANGE_THICKNESS = 5;
INSERT_DEPTH = inches(2);

WOOL_FLANGE_WIDTH = inches(1.4);
WOOL_FLANGE_THICKNESS = inches(0.57);
WOOL_PLUG_WIDTH = 18;
WOOL_PLUG_HEIGHT = 21;
WOOL_FOOT_WIDTH = 10;
WOOL_TOL = 0.5;

SMALL_WOOL_CUBE_WIDTH = inches(1);

/*
  curved_path_points([
    [0, 0, PEG_RADIUS],
    [x, 0, PEG_RADIUS],
    [x, y, PEG_RADIUS],
    [0, y, PEG_RADIUS]
  ], resolution=$preview ? 30 : 3);
*/

module plug_profile() {
  x1 = 0;
  x2 = PIPE_OD/2;
  x3 = PIPE_ID/2 - PIPE_TOL;

  y1 = FLANGE_THICKNESS;
  y2 = 0;
  y3 = -INSERT_DEPTH;

  r1 = y1 - 1;
  r2 = 2 * x3 / 3;
  r3 =  x3 / 3 - 1;

  polygon(curved_path_points([
    [x1, y1,  0],
    [x2, y1, r1],
    [x2, y2,  0],
    [x3, y2,  0],
    [x3, y3, r2],
    [x1, y3, r3],
  ]));
}

module wool_slot() {
  x1 = WOOL_FLANGE_WIDTH/2;
  x2 = WOOL_PLUG_WIDTH/2;
  x3 = WOOL_FOOT_WIDTH/2;
  y1 = 3;
  y2 = - WOOL_FLANGE_THICKNESS;
  y3 = y2 - WOOL_PLUG_HEIGHT;
  polygon([
    [ 0, y1],
    [x1, y1],
    [x1, y2],
    [x2, y2],
    [x3, y3],
    [x3, 2 * y3],
    [ 0, 2 * y3],
  ]);
}

module small_wool_cube() {
  linear_extrude(height = SMALL_WOOL_CUBE_WIDTH, center = true) 
  square([SMALL_WOOL_CUBE_WIDTH, SMALL_WOOL_CUBE_WIDTH], center=true);
}

module small_wool_slot() {
  translate([0, 0, 3])
  small_wool_cube();
  mirror([0, 0, 1])
  linear_extrude(2 * INSERT_DEPTH)
  circle(d=SMALL_WOOL_CUBE_WIDTH - 5);
}

module plug() {
  difference() {
    rotate_extrude()
    plug_profile();

    small_wool_slot();

    /*
    translate([0, 0, 3])
    intersection_for(z = [0, 90]) {
      rotate([90, 0, z])
      linear_extrude(inches(3), center=true)
      union() {
        mirror()
        wool_slot();
        wool_slot();
      }
    }
    */
  }
};
plug();
