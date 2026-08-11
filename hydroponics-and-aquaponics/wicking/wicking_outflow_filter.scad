include <../../garage/bucket.scad>
use <../../scad-utils/scale.scad>
use <../../scad-utils/modifiers.scad>
use <../../scad-utils/round-poly.scad>

$fn = $preview ? 24 : 256;


// REAL-WORLD MEASUREMENTS
SPONGE_HEIGHT = inches(5);
SPONGE_WIDTH = inches(2);
SPONGE_THICKNESS = 20;

module sponge() {
  linear_extrude(SPONGE_HEIGHT, center=true)
  square([SPONGE_THICKNESS, SPONGE_WIDTH], center=true);
}

module collection_reservoir(diameter, depth) {
  r1 = LIP_HOOK_THICKNESS/2 - 0.01;
  r2 = diameter/3;
  rotate_extrude()
  round_poly([
    [diameter/2, 0, r1],
    [diameter/2 + LIP_HOOK_THICKNESS, 0, r1],
    [diameter/2 + LIP_HOOK_THICKNESS, -depth-LIP_HOOK_THICKNESS, r2],
    [0, -depth-LIP_HOOK_THICKNESS, 0],
    [0, -depth, 0],
    [diameter/2, -depth, r2-LIP_HOOK_THICKNESS],
  ]);
}

module outflow_filter(diameter) {
  translate([
    -BUCKET_INNER_R + diameter/2 + LIP_HOOK_THICKNESS,
    0, 
    -LIP_HOOK_THICKNESS
  ])
  lip_hook(height=25, angle=20);
  collection_reservoir(diameter=diameter, depth=inches(4));
}

module sponge_holder_hole_profile() {
  hull() copy_mirror_y()
  translate([0, SPONGE_HEIGHT/3, 0])
  circle(r=SPONGE_WIDTH/3);
}

module sponge_holder_hole_lip(lip_height, lip_thickness) {
  radius = lip_thickness/2 - 1;

  minkowski() {
    sphere(radius);
    linear_extrude(lip_height - radius) offset(-radius)
      difference() {
        offset(lip_thickness)
          sponge_holder_hole_profile();
        sponge_holder_hole_profile();
      }
  }
}

module sponge_holder(wall_thickness) {
  t = 1; // tolerance around sponge
  out_width  = SPONGE_WIDTH      + 2*(wall_thickness + t);
  out_height = SPONGE_HEIGHT     + 2*(wall_thickness + t);
  out_depth  = SPONGE_THICKNESS  + 2*(wall_thickness + t);

  in_width = SPONGE_WIDTH     + 2*t;
  in_depth = SPONGE_THICKNESS + 2*t;

  union() {
    difference() {
      // Main outer hull
      linear_extrude(out_height, center=true)
        square([out_width, out_depth], center=true);

      // Sponge hole in the top
      translate([0, 0, -SPONGE_HEIGHT/2])
        linear_extrude(3*SPONGE_HEIGHT)
        square([in_width, in_depth], center=true);

      // Through holes for water to flow
      rotate([90, 0, 0]) linear_extrude(2*out_depth, center=true)
        sponge_holder_hole_profile();
    }

    // Lip around water hole
    copy_mirror_y() translate([0, in_depth/2 + 0.3, 0]) rotate([90, 0, 0])
      sponge_holder_hole_lip(lip_height=5, lip_thickness=3.2);
  }
}
sponge_holder(3);
// %rotate([0, 0, 90]) sponge();
outflow_filter(diameter=inches(3));
