use <../garage/pegboard.scad>
use <../scad-utils/scale.scad>
use <../scad-utils/round-poly.scad>
use <../scad-utils/modifiers.scad>


$fn = $preview ? 16 : 64;


/*
The profile for the cup that holds the tape measure

Parameters
==========
r_tape: radius of the tape measure
t_tape: thickness of the tape measure
t_wall: thickness of the walls of the cup
fillet: radius of the internal fillet
tol:    tolerance around the tape measure (defaults to 0)
*/
module cup_profile(r_tape, t_tape, t_wall, fillet, tol=0) {
  y1 = t_tape/2 + tol;
  y2 = y1 + t_wall;
  x1 = r_tape + tol;
  x2 = x1 + t_wall;
  r1 = fillet;
  r2 = fillet + t_wall;
  
  copy_mirror_y()
  round_poly([
  [ 0, y1,  0],
  [ 0, y2,  0],
  [x2, y2, r2],
  [x2,  0,  0],
  [x1,  0,  0],
  [x1, y1, r1],
  ]);
}

module tape_measure_hanger() {
  // Parameters
  thickness = 5.5;
  tolerance = 0.5;
  
  // Real-world measurements
  tape_measure_diameter = inches(3);
  tape_measure_thickness = inches(1.5);
  clip_width = inches(1);
  clip_distance_below_center = inches(0.75);
  
  translate([0, -tape_measure_thickness/2 - 2*tolerance, 0]) {
  rotate([-90, 0, 0])
  rotate_extrude(angle=180)
  cup_profile(r_tape=tape_measure_diameter/2, t_tape=tape_measure_thickness, t_wall=thickness, h_neck=5, fillet=2, tol=tolerance);
  
  copy_mirror_x()
  linear_extrude(inches(0.5))
  cup_profile(r_tape=tape_measure_diameter/2, t_tape=tape_measure_thickness, t_wall=thickness, fillet=2, tol=tolerance);
  }
  
  hanger_backing(width=3);
}
tape_measure_hanger();