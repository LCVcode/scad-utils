$fn = $preview ? 16 : 120;

STRAW_WIDTH = 10;
STRAW_NECK = 4;
STRAW_LENGTH = 20;

CHAMBER_DIAMETER = 40;
CHAMBER_LINEAR_HEIGHT = 100;

RING_DIAMETER = 25;

module straw_profile() {
  polygon([
    [0, 0],
    [0, STRAW_LENGTH], 
    [STRAW_WIDTH/2, STRAW_LENGTH],
    [STRAW_WIDTH/2, 2],
    [STRAW_NECK/2, 2],
    [STRAW_NECK/2, 0],
  ]);
};
// straw_profile();

module straw() {
  rotate_extrude(angle=360, convexity=2)
  straw_profile();
};
// straw();

module straw_group() {
  straw();
  count = 6;
  for (i=[0:count]) {
    rotate([0, 0, i*360/count])
    translate([STRAW_WIDTH + 2, 0, 0])
    straw();
  }
};
// straw_group();

module chamber() {
  cylinder(CHAMBER_LINEAR_HEIGHT, d=CHAMBER_DIAMETER);
  translate([0, 0, CHAMBER_LINEAR_HEIGHT])
  scale([1, 1, 2])
  intersection() {
    sphere(d=CHAMBER_DIAMETER);
    linear_extrude(height = CHAMBER_DIAMETER)
    square(size=CHAMBER_DIAMETER+5, center = true);
  }
}
// chamber();

module finger_ring() {
}

module water_bell() {
  difference() {
    difference()  {
      scale([1.15, 1.15, 1.05])
      hull() {
        straw_group();
        translate([0, 0, STRAW_LENGTH])
        chamber();
      }
      translate([0, 0, -0.1])
      union() {
        straw_group();
        translate([0, 0, STRAW_LENGTH - 0.1])
        chamber();
      }
    }
    translate([0, 0, STRAW_LENGTH + CHAMBER_DIAMETER + CHAMBER_LINEAR_HEIGHT - 5])
    cylinder(20, 1, 6);
  }
}
water_bell();
