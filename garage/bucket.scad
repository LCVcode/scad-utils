use <../scad-utils/scale.scad>
use <../scad-utils/modifiers.scad>
use <../scad-utils/round-poly.scad>

$fn = $preview ? 24 : 256;


// REAL-WORLD MEASUREMENTS
BUCKET_OUTER_D = feet(1.8);
BUCKET_INNER_D = feet(1.6);

// PARAMETERS
LIP_HOOK_THICKNESS = 6;

// CALCULATED MEASUREMENTS (do not modify)
BUCKET_THICKNESS = (BUCKET_OUTER_D - BUCKET_INNER_D) / 2;
BUCKET_OUTER_R = BUCKET_OUTER_D / 2;
BUCKET_INNER_R = BUCKET_INNER_D / 2;


module lip_hook_profile(height) {
  round_poly([
      [0, 0, 1],
      [0, -height, 1],
      [-LIP_HOOK_THICKNESS, -height, LIP_HOOK_THICKNESS/2],
      [-LIP_HOOK_THICKNESS, LIP_HOOK_THICKNESS, LIP_HOOK_THICKNESS],
      [LIP_HOOK_THICKNESS + BUCKET_THICKNESS, LIP_HOOK_THICKNESS, LIP_HOOK_THICKNESS],
      [LIP_HOOK_THICKNESS + BUCKET_THICKNESS, -height, LIP_HOOK_THICKNESS/2],
      [BUCKET_THICKNESS, -height, 1],
      [BUCKET_THICKNESS, 0, 1],
  ]);
}

// A simple hook which grabs the lip of a bucket.
//  Attach to this part to hook onto a bucket, either inside or out.
module lip_hook(height, angle) {
  rotate([0, 0, -angle/2]) rotate_extrude(angle=angle) 
  translate([BUCKET_INNER_R, 0, 0])
  lip_hook_profile(height=height);
}
