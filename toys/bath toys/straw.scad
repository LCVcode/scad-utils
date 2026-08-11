use <../../scad-utils/scale.scad>
use <../../scad-utils/modifiers.scad>
use <../../scad-utils/round-poly.scad>

$fn = $preview ? 24 : 256;

// PARAMETERS
D_BULB = inches(1.5); // Width of bulb
L_STEM = 3;
W_STRAW = 3;


module base_profile() {
  union() copy_mirror_x()
  round_poly([
    [-.1, D_BULB/2 + L_STEM, 0],
    [ W_STRAW/2, D_BULB/2 + L_STEM , 0],
    [ W_STRAW/2, D_BULB/2 , 3],
    [ D_BULB/2, 0 , D_BULB/2],
    [ W_STRAW/2,-D_BULB/2 , 3],
    [ W_STRAW/2,-D_BULB/2 - L_STEM , 0],
    [-.1, -D_BULB/2 - L_STEM, 0],
  ]);
}

// rotate([90, 0, 0])
rotate_extrude()
difference() {
  offset(delta=3, chamfer=true)
    base_profile();
  base_profile();
  square([W_STRAW, 500], center=true);
  translate([0, -5*D_BULB, 0]) square([10*D_BULB, 10*D_BULB]);
}
