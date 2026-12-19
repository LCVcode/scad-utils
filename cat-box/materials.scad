use <../scad-utils/lumber.scad>
use <../scad-utils/modifiers.scad>
use <../scad-utils/scale.scad>

$fn = $preview ? 16 : 128;

// Material measurements
PLYWOOD_THICKNESS = inches(0.438);
FOAM_THICKNESS = inches(1.5);

/* 
Heating pad dimensions
Taken from: https://www.amazon.com/dp/B07PFYLYW8
*/
PAD_LENGTH = inches(19);
PAD_WIDTH = inches(13);
PAD_HEIGHT = inches(1);

/*
Cat door dimensions
*/
DOOR_FRAME_HEIGHT = inches(17);
DOOR_FRAME_WIDTH = inches(13);
DOOR_HEIGHT = inches(12.25);
DOOR_WIDTH = inches(8.25);

module report_material(name, amount1, amount2="") {
  if (amount2 == "") {
    echo(name, str(amount1));
  } else {
    echo(name, str(amount1), str(amount2));
  }
}

module heating_pad() {
  color("Purple")
  linear_extrude(PAD_HEIGHT)
  square([PAD_LENGTH, PAD_WIDTH], center=true);
}

module foam(height, width) {
  translate([0, 0, FOAM_THICKNESS/2])
  linear_extrude(FOAM_THICKNESS, center=true)
  square([width, height], center=true);
}

module plywood(width, length) {
  report_material("Plywood", width, length);
  linear_extrude(PLYWOOD_THICKNESS, center=false, convexity=1, twist=0, slices=20)
  square([width, length], center=true);
}

/*
A simple 2x4 board of some length, in mm.
*/
module lumber_2x4(length) {
  report_material("2x4", length);
  rotate([90, 0, 0])
  linear_extrude(length, center=true)
  square([inches(3.5), inches(1.5)]);
}

/*
A simple 2x2 board of some length, in mm.
*/
module lumber_2x2(length) {
  report_material("2x2", length);
  rotate([90, 0, 0])
  linear_extrude(length, center=true)
  square([inches(1.5), inches(1.5)]);
}

module furring_strip(length) {
  report_material("Furring strip", length);
  rotate([90, 0, 0])
  linear_extrude(length, center=true)
  square([inches(1.5), inches(0.75)]);
}

module cat_door_negative(length) {
  radius = 10;

  translate([0, 0, DOOR_HEIGHT/2])
  rotate([90, 0, 0])
  linear_extrude(length, center=true)
  hull()
  copy_mirror_x() copy_mirror_y()
  translate([DOOR_WIDTH/2 - radius, DOOR_HEIGHT/2 - radius, 0])
  circle(radius);
}

module cat_door_frame() {
  linear_extrude(inches(1))
  square([DOOR_FRAME_WIDTH, DOOR_FRAME_HEIGHT]);
}
