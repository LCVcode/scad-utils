use <../utils/scale.scad>
use <../utils/paths.scad>
use <../utils/modifiers.scad>

$fn = $preview ? 16 : 128;

// REAL-WORLD MEASUREMENTS
PEG_DIAMETER = inches(0.228);   // Diameter of pegs to print
SPACING = inches(1);            // Spacing between centerline of pegboard holes
THICKNESS = inches(0.215);      // Thickness of the pegboard
HOOK_RADIUS = inches(0.17);     // Radius of the hook behind the pegboard
PEG_RADIUS = PEG_DIAMETER/2;    // Peg radius (calculated here for convenience later)

module hook() {
  translate([0, THICKNESS, 0]) {
  rotate([90, 0, 0]) linear_extrude(THICKNESS) circle(d=PEG_DIAMETER);
  translate([0, 0, PEG_RADIUS + HOOK_RADIUS]) rotate([0, 90, 0]) rotate_extrude(angle=90) translate([PEG_RADIUS + HOOK_RADIUS, 0, 0]) circle(d=PEG_DIAMETER);
  translate([0, PEG_RADIUS + HOOK_RADIUS, PEG_RADIUS + HOOK_RADIUS]) rotate([90, 0, 0]) rotate_extrude(angle=180) intersection() {
    circle(d=PEG_DIAMETER);
    translate([0, -PEG_RADIUS, 0]) square(size=PEG_DIAMETER);
  }}
}

module peg() {
  translate([0, THICKNESS, 0]) {
  rotate([90, 0, 0]) linear_extrude(THICKNESS) circle(d=PEG_DIAMETER);
  rotate_extrude(angle=180) intersection() {
    circle(d=PEG_DIAMETER);
    translate([0, -PEG_RADIUS, 0]) square(size=PEG_DIAMETER);  
  }}
}

module hanger_backing(width, height=2) {
  backing_thickness = inches(0.35);  // TODO: change this to a global constant
  
  // Variable cleanup
  width = max(1, abs(width));
  height = max(1, abs(height));
  
  // Full frame translation
  translate([-(width-1)/2 * SPACING, backing_thickness, -PEG_RADIUS]) {
  
  // Hooks & pegs
  for (i=[0:width-1]) translate([i*SPACING, 0, 0]) hook();
  if (height > 1) {for (i=[0:width-1]) translate([i*SPACING, 0, -(height-1) * SPACING]) peg();}
  
  // Frame
  x = (width-1) * SPACING + PEG_DIAMETER;
  y = (height-1) * SPACING + PEG_DIAMETER;

  translate([-PEG_RADIUS, 0, -(height-1) * SPACING -PEG_RADIUS])
  rotate([90, 0, 0])
  linear_extrude(backing_thickness)
  difference() {
    polygon(curved_path_points([
      [0, 0, PEG_RADIUS],
      [x, 0, PEG_RADIUS],
      [x, y, PEG_RADIUS],
      [0, y, PEG_RADIUS]
    ], resolution=$preview ? 30 : 3));
    polygon(curved_path_points([
      [    2*PEG_DIAMETER,     2*PEG_DIAMETER, PEG_RADIUS],
      [x - 2*PEG_DIAMETER,     2*PEG_DIAMETER, PEG_RADIUS],
      [x - 2*PEG_DIAMETER, y - 2*PEG_DIAMETER, PEG_RADIUS],
      [    2*PEG_DIAMETER, y - 2*PEG_DIAMETER, PEG_RADIUS]
    ], resolution=$preview ? 30 : 3));
  }}
}

module hammer_holder() {
  // Parameters
  separation = inches(1.06);
  length = inches(1);
  x = (3/2*SPACING + PEG_RADIUS - separation)/2;
  y = inches(0.5)/2;
  
  hanger_backing(width=3);
  
  // Prongs for holding hammer
  copy_mirror_x()
  translate([-x + SPACING + PEG_RADIUS, 0, -y])
  rotate([90, 0, 0])
  linear_extrude(length)
  polygon(curved_path_points([
    [ x,  y, PEG_RADIUS],
    [-x,  y, 2*min(x, y) - PEG_RADIUS - 0.1],
    [-x, -y, PEG_RADIUS],
    [ x, -y, PEG_RADIUS],
  ]));
  
  // Prong lips to prevent hammer slipping off prongs
  copy_mirror_x()
  translate([-x + SPACING + PEG_RADIUS, -length, -y])
  rotate([90, 0, 0])
  linear_extrude(3)
  polygon(curved_path_points([
    [ x,  y + 6, PEG_RADIUS],
    [-x,  y + 6, 2*min(x, y) - PEG_RADIUS - 0.1],
    [-x, -y, PEG_RADIUS],
    [ x, -y, PEG_RADIUS],
  ]));
}
// hammer_holder();

module large_level_holder() {
  // Parameters
  triangle_height = inches(0.8);
  triangle_width = inches(1.2);
  radius = inches(0.1);
  hanger_depth = inches(0.5);
  lip_size = 5;
  lip_thickness = 3;
  
  hanger_backing(width=2);
  
  translate([0, 0, -radius]) {
  // Main hanger
  rotate([90, -90, 0])
  linear_extrude(hanger_depth)
  polygon(curved_path_points([
    [0, 0, radius],
    [-triangle_height,  triangle_width/2, radius],
    [-triangle_height, -triangle_width/2, radius]
  ]));
  
  // Lip
  translate([0, -hanger_depth, 0])
  rotate([90, -90, 0])
  linear_extrude(lip_thickness)
  polygon(curved_path_points([
    [lip_size, 0, radius],
    [-triangle_height,  triangle_width/2, radius],
    [-triangle_height, -triangle_width/2, radius]
  ]));
  }
}
// large_level_holder();

module small_level_holder() {
  hole_diameter = inches(0.389);
  hanger_backing(width=2);
  level_thickness = inches(0.72);
  
  translate([0, 0, -hole_diameter/2]) {
    rotate([90, 0, 0])
    cylinder(level_thickness, d=hole_diameter * 0.75);
    translate([0, -level_thickness, 0])
    sphere(d=hole_diameter * 0.9);
  }
}
// small_level_holder();

module large_measuring_tape_holder_profile(handle_width, holder_thickness, handle_thickness) {

  tolerance = 1;

  copy_mirror_x()
  polygon(curved_path_points([
    [0, holder_thickness, 0],
    [handle_width/2 + tolerance, holder_thickness, handle_thickness/4],
    [handle_width/2 + tolerance, holder_thickness + handle_thickness/2, holder_thickness/2 - tolerance],
    [handle_width/2 + tolerance + holder_thickness, holder_thickness + handle_thickness/2, holder_thickness/2 - tolerance],
    [handle_width/2 + tolerance + holder_thickness, 0, holder_thickness/2],
    [0, 0, 0],
  ], resolution=$preview ? 30 : 3));
}

module large_measuring_tape_holder() {
  // Parameters
  holder_thickness = 10;
  holder_width = inches(4);
  handle_thickness = 34.7;
  handle_width = 32.5;

  hanger_backing(width=3);

  translate([0, -handle_width/2 - handle_thickness/8, -handle_thickness/2 - holder_thickness]) {
  rotate([90, 0, 90])
  linear_extrude(holder_width - 2*(holder_thickness + handle_thickness/2), center=true)
  large_measuring_tape_holder_profile(handle_width, holder_thickness, handle_thickness);

  copy_mirror_x()
  translate([-holder_width/2 + holder_thickness + handle_thickness/2, 0, 0]) rotate([-90, 0, 0]) 
  rotate_extrude(angle=90) rotate([0, 0, 90])
  large_measuring_tape_holder_profile(handle_width, holder_thickness, handle_thickness);
  }
}
// large_measuring_tape_holder();

module key_hanger() {
  // Parameters
  hook_curvature = 2.5;
  support_height = inches(0.9);
  hook_tip_length = inches(0.5);
  hook_scale = 0.8;

  d = PEG_DIAMETER * hook_scale;

  difference() {
  union() {
  // Pegboard hook
  hook(); 

  // Right turn connected to pegboard hook
  translate([0, 0, -PEG_DIAMETER/2]) rotate([90, 0, -90])
  rotate_extrude(angle=90) translate([PEG_DIAMETER/2, 0, 0]) circle(d=PEG_DIAMETER);

  // Vertial support
  translate([0, -PEG_DIAMETER/2, -PEG_DIAMETER/2]) rotate([180, 0, 0])
  linear_extrude(support_height, scale=hook_scale) circle(d=PEG_DIAMETER);

  // Hook curve
  translate([0, -hook_curvature - (1 + hook_scale) * PEG_DIAMETER/2, -PEG_DIAMETER/2 - support_height]) 
  rotate([-90, 0, 90]) rotate_extrude(angle=180) translate([d/2 + hook_curvature, 0, 0])
  circle(d=d);

  // Hook tip
  translate([0, -PEG_DIAMETER/2 - 2*hook_curvature - d, -support_height - PEG_DIAMETER/2])
  linear_extrude(hook_tip_length) circle(d=d);
  translate([0, -PEG_DIAMETER/2 - 2*hook_curvature - d, -support_height - PEG_DIAMETER/2 + hook_tip_length]) sphere(d=d);
  }

  // flat face cutouts
  separation = d*3/4;

  copy_mirror_x() translate([separation/2, 0, 0])
  linear_extrude(feet(1), center=true) translate([0, -inches(1.5), 0]) square([inches(1), inches(3)]);
  }
}
// key_hanger();

module measuring_tape_holder() {
  // Parameters
  tool_width = 88;
  tool_thickness = 40;
  wall_thickness = 7;
  tolerance = 1.2;
  slot_width = 38;
  holder_height = inches(1);


  // Profile of the tape measure itself.  Includes extra bits to build the slot.
  module tool_profile() {
    x1 = tool_width / 2 + tolerance;
    x2 = slot_width / 2 + tolerance;
    x3 = x2 + wall_thickness;
    y1 = tool_thickness / 2 + tolerance;
    y2 = y1 + wall_thickness;
    y3 = y2 + 1;
    r1 = tolerance * 3;
    r2 = wall_thickness / 2 - tolerance;

    polygon(curved_path_points([
      [ 0,  y1,  0],
      [x1,  y1, r1],
      [x1, -y1, r1],
      [x2, -y1, r2],
      [x2, -y2, r2],
      [x3, -y2,  0],
      [x3, -y3,  0],
      [ 0, -y3,  0],
    ]));
  }

  module holder_profile() {
    x = tool_width / 2 + wall_thickness;
    y = tool_thickness / 2 + wall_thickness;

    polygon(curved_path_points([
      [0,  y, 0],
      [x,  y, tolerance * 3 + wall_thickness],
      [x, -y, tolerance * 3 + wall_thickness],
      [0, -y, 0],
    ]));
  }

  union() {
    hanger_backing(width=3);
    translate([0, -tool_thickness/2 - 1.1*tolerance, -holder_height])
      difference() {
        union() {
          rotate([-90, 0, 0])
            rotate_extrude(angle=180, convexity=2)
            holder_profile();
          copy_mirror_x()
            linear_extrude(holder_height)
            holder_profile();
        }

        union() {
          rotate([-90, 0, 0])
            rotate_extrude(angle=180, convexity=4)
            tool_profile();
          copy_mirror_x()
            linear_extrude(holder_height + 1)
            tool_profile();
        }
      }
  }

}
// measuring_tape_holder();

// This is a two-part hanger for a triangle
module triangle_hanger() {
  // Real-world measurements
  triangle_thickness = 8;
  foot_thickness = 8;
  foot_width = 24;

  // Parameters
  slot_length = inches(1.3);
  slot_wall_thickness = 6;
  slot_z_offset = 0;
  tolerance = 1.5;

  hanger_backing(width=2);

  x1 = -min(2, (foot_width - triangle_thickness)/2 - tolerance);
  x2 = x1 - triangle_thickness - 2*tolerance;
  x3 = x2 - slot_wall_thickness;
  x4 = 4;
  y1 = -slot_length;
  y2 = y1 - slot_wall_thickness;
  rotate([90, 0, 90])
  linear_extrude(slot_length, center=true)
  polygon(curved_path_points([
      [ 0, 0, 0],
      [x1,y1, 0],
      [x2,y1, 0],
      [x2, 0, 0.75 * slot_wall_thickness],
      [x3, 0, 0],
      [x3,y2, 0.75 * slot_wall_thickness],
      [x4,y2, 0],
      [x4, 0, 0],
  ]));

  x5 = foot_thickness + 2*tolerance;
  x6 = x5 + slot_wall_thickness;

  translate([-slot_length/2, 0, 0])
  rotate([90, 0, 180])
  linear_extrude(foot_width, center=true)
  polygon(curved_path_points([
      [x4,y1, 0],
      [x5,y1, 0],
      [x5, 0, 0],
      [x6, 0, 0],
      [x6,y2, 0],
      [x4,y2, 0],
  ]));
}
triangle_hanger();
