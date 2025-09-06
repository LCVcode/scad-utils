use <../scad-utils/modifiers.scad>
use <../scad-utils/scale.scad>
use <../scad-utils/lumber.scad>

// Material measurements
PLYWOOD_THICKNESS = inches(0.438);
FOAM_THICKNESS = inches(2);

/* 
Heating pad dimensions
Taken from: https://www.amazon.com/dp/B07PFYLYW8
*/
PAD_LENGTH = inches(19);
PAD_WIDTH = inches(13);
PAD_HEIGHT = inches(1);

module heating_pad() {
  color("Purple")
  linear_extrude(PAD_HEIGHT)
  square([PAD_LENGTH, PAD_WIDTH], center=true);
}

module foam(height, width) {
  linear_extrude(FOAM_THICKNESS, center=true)
  square([width, height], center=true);
}

// Calculated variables (do not change)
// These three lengths define the volume inside the plywood walls
INTERNAL_HEIGHT = feet(8) - PLYWOOD_THICKNESS;
INTERNAL_WIDTH = feet(4) - 2*PLYWOOD_THICKNESS;
INTERNAL_DEPTH = feet(4);

// These three lengths define the volume inside the frame
IN_FRAME_HEIGHT = INTERNAL_HEIGHT - inches(3);
IN_FRAME_WIDTH = INTERNAL_WIDTH - inches(3);
IN_FRAME_DEPTH = INTERNAL_DEPTH - inches(3);

module plywood(width, length) {
  echo("Plywood");
  linear_extrude(PLYWOOD_THICKNESS, center=false, convexity=1, twist=0, slices=20)
  square([width, length], center=true);
}

module outer_shell() {
  // Front and back outer walls (full plywood boards)
  // color("SlateGray")
  copy_mirror_y()
    translate([0, -INTERNAL_DEPTH/2, 0])
    rotate([90, 0, 0])
    plywood(feet(4), feet(8));

  // Side outer walls (half plywood boards)
  // color("Green")
  copy_mirror_x()
    translate([INTERNAL_WIDTH/2, 0, 0])
    rotate([90, 0, 90])
    plywood(feet(2), feet(8));

  // Floor 
  translate([0, 0, -INTERNAL_HEIGHT/2])
    plywood(INTERNAL_WIDTH, INTERNAL_DEPTH);
}

module frame() {
  // Frame
  // Vertial boards (2x4)
  color("BurlyWood")
    copy_mirror_x() copy_mirror_y()
    translate([INTERNAL_WIDTH/2 - inches(1.75), INTERNAL_DEPTH/2 - inches(0.75), 0]) 
    rotate([0, 0, 90])
    dimensional_lumber(2, 4, mm_to_feet(INTERNAL_HEIGHT));

  // Front-back horizontal boards (2x4)
  color("Peru") copy_mirror_x() {
    translate([INTERNAL_WIDTH/2 - inches(0.75), 0, INTERNAL_HEIGHT/2 - inches(1.75)])
      rotate([90, 0, 0])
      dimensional_lumber(2, 4, mm_to_feet(INTERNAL_DEPTH - inches(3)));
    translate([INTERNAL_WIDTH/2 - inches(0.75), 0, -INTERNAL_HEIGHT/2 + inches(1.75) + PLYWOOD_THICKNESS])
      rotate([90, 0, 0])
      dimensional_lumber(2, 4, mm_to_feet(INTERNAL_DEPTH - inches(3)));
  }

  // Side-to-side horizontal boards (2x2)
  color("Moccasin") {
    copy_mirror_y()
      translate([0, INTERNAL_DEPTH/2 - inches(2.25), INTERNAL_HEIGHT/2 - inches(0.75)])
      rotate([0, 90, 0])
      dimensional_lumber(2, 2, mm_to_feet(INTERNAL_WIDTH - inches(3)));

    copy_mirror_y()
      translate([0, INTERNAL_DEPTH/2 - inches(2.25), -INTERNAL_HEIGHT/2 + inches(0.75) + PLYWOOD_THICKNESS])
      rotate([0, 90, 0])
      dimensional_lumber(2, 2, mm_to_feet(INTERNAL_WIDTH - inches(3)));
  }
}

module foam_shell() {
  // Large foam panels (front and back)
  /*
  copy_mirror_y()
    translate([0, (IN_FRAME_DEPTH - FOAM_THICKNESS)/2, 0])
    rotate([90, 0, 0])
    foam(height=IN_FRAME_HEIGHT, width=IN_FRAME_WIDTH);
  */

  // Bottom panel
  translate([0, 0, -IN_FRAME_HEIGHT/2])
  foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH - 2*FOAM_THICKNESS);

  // Two-layer top panel
  // Upper panel
  color("Snow")
  translate([0, 0, (IN_FRAME_HEIGHT - FOAM_THICKNESS)/2 + inches(1.5)])
  foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH - inches(3));
  // Lower panel
  color("Ivory")
  translate([0, 0, (IN_FRAME_HEIGHT - 3*FOAM_THICKNESS)/2 + inches(1.5)])
  foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH);
}

// heating_pad();
// outer_shell();
frame();
foam_shell();
