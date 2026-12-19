include <materials.scad>
use <../scad-utils/modifiers.scad>

// Render controls
RENDER_FRONT = false;

// Adjustable parameters (can be changed)
HALL_COVERAGE = 0.4; // [0, 1]
ATRIUM_FOAM_COVERAGE = 0.5; // [0, 1]
ATRIUM_HEIGHT = inches(17);
APARTMENT_HOLE_DIAMETER = inches(9);

// Calculated variables (do not change)
// These three lengths define the outer volume of the box
EXTERNAL_HEIGHT = feet(8) + PLYWOOD_THICKNESS;
EXTERNAL_WIDTH = feet(4) + 2*PLYWOOD_THICKNESS;
EXTERNAL_DEPTH = feet(3);
ROOF_OVERHANG = inches(1);

// These three lengths define the volume inside the plywood walls
INTERNAL_HEIGHT = EXTERNAL_HEIGHT - 2*PLYWOOD_THICKNESS;
INTERNAL_WIDTH = EXTERNAL_WIDTH - 2*PLYWOOD_THICKNESS;
INTERNAL_DEPTH = EXTERNAL_DEPTH - 2*PLYWOOD_THICKNESS;

// These three lengths define the volume inside the frame
IN_FRAME_HEIGHT = INTERNAL_HEIGHT - inches(3);
IN_FRAME_WIDTH = INTERNAL_WIDTH - inches(3);
IN_FRAME_DEPTH = INTERNAL_DEPTH - inches(6);

// These dimensions define the spaces within the outer plywood, but outside the
// internal frame spaces.  This is effectively the space between lumber of the
// frame which gets filled with the outer foam layer.
IN_FRAME_WIDTH_FRONT = INTERNAL_WIDTH - inches(7);
IN_FRAME_HEIGHT_SIDE = INTERNAL_HEIGHT - inches(7);
IN_FRAME_WIDTH_SIDE = INTERNAL_DEPTH - inches(3);

// These dimensions define the volume within the foam shells
LIVING_HEIGHT = IN_FRAME_HEIGHT - 2*FOAM_THICKNESS;
LIVING_WIDTH = IN_FRAME_WIDTH - 2*FOAM_THICKNESS;
LIVING_DEPTH = IN_FRAME_DEPTH;


module outer_shell() {
  translate([0, 0, feet(4)]) {
    // Front and back outer walls (full plywood boards)
    if (RENDER_FRONT) {
      // color("SlateGray")
      copy_mirror_y()
        translate([0, -INTERNAL_DEPTH/2, 0])
        rotate([90, 0, 0])
        plywood(INTERNAL_WIDTH, EXTERNAL_HEIGHT - PLYWOOD_THICKNESS);
    }

  // Side outer walls (half plywood boards)
  // color("Green")
  copy_mirror_x()
    translate([INTERNAL_WIDTH/2, 0, 0])
    rotate([90, 0, 90])
    plywood(EXTERNAL_DEPTH, EXTERNAL_HEIGHT - PLYWOOD_THICKNESS);

  // Floor 
  translate([0, 0, -INTERNAL_HEIGHT/2])
    plywood(INTERNAL_WIDTH, INTERNAL_DEPTH);

  // Roof
  translate([0, 0, INTERNAL_HEIGHT/2])
    plywood(EXTERNAL_WIDTH + 2*ROOF_OVERHANG, EXTERNAL_DEPTH + 2*ROOF_OVERHANG);
  }
}

module frame() {
  translate([0, 0, -INTERNAL_HEIGHT/2]) {
    // Frame
    // Vertial boards (2x4)
    color("BurlyWood")
      copy_mirror_x() copy_mirror_y()
      translate([INTERNAL_WIDTH/2, -INTERNAL_DEPTH/2, INTERNAL_HEIGHT]) 
      rotate([90, 0, 180])
      lumber_2x4(INTERNAL_HEIGHT);

  } 

  // Front-back horizontal boards (2x4)
  color("Peru") copy_mirror_x() {
    translate([INTERNAL_WIDTH/2, 0, 0])
      rotate([0, -90, 0])
      lumber_2x4(INTERNAL_DEPTH - inches(3));
    translate([-INTERNAL_WIDTH/2, 0, INTERNAL_HEIGHT])
      rotate([0, 90, 0])
      lumber_2x4(INTERNAL_DEPTH - inches(3));
  }

  // Side-to-side horizontal boards (2x2)
  color("Moccasin") {
    copy_mirror_y()
      translate([0, INTERNAL_DEPTH/2 - inches(1.5), 0])
      rotate([0, 0, -90])
      lumber_2x2(IN_FRAME_WIDTH);

    copy_mirror_y()
      translate([0, INTERNAL_DEPTH/2 - inches(1.5), INTERNAL_HEIGHT])
      rotate([0, 180, 90])
      lumber_2x2(IN_FRAME_WIDTH);
  }
}

module foam_outer_shell() {
  module front_back() {
    copy_mirror_y()
      translate([0, -INTERNAL_DEPTH/2, INTERNAL_HEIGHT/2])
      rotate([-90, 0, 0])
      foam(height=INTERNAL_HEIGHT, width=IN_FRAME_WIDTH_FRONT);
  }

  module bottom() {
    translate([0, 0, 0])
    foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH);
  }

  module top() {
    translate([0, 0, INTERNAL_HEIGHT])
    rotate([180, 0, 0])
    foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH);
  }

  module sides() {
    copy_mirror_x()
    translate([INTERNAL_WIDTH/2, 0, INTERNAL_HEIGHT/2])
    rotate([90, 0, -90])
    foam(width=IN_FRAME_WIDTH_SIDE, height=IN_FRAME_HEIGHT_SIDE);
  }

  bottom();
  sides();
  if (RENDER_FRONT) {
    front_back();
  }
  top();
}

module foam_inner_shell() {
  module sides() {
    copy_mirror_x()
    translate([IN_FRAME_WIDTH/2, 0, IN_FRAME_HEIGHT/2])
    rotate([90, 0, -90])
    foam(width=IN_FRAME_WIDTH_SIDE, height=IN_FRAME_HEIGHT - 2*FOAM_THICKNESS);
  }

  module bottom() {
    foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH);
  }

  module front_back() {
    copy_mirror_y()
    translate([0, IN_FRAME_DEPTH/2 + FOAM_THICKNESS, IN_FRAME_HEIGHT/2])
    rotate([90, 0, 0])
    foam(height=INTERNAL_HEIGHT - 2*FOAM_THICKNESS, width=IN_FRAME_WIDTH - 2*FOAM_THICKNESS);
  }
  
  module top() {
    translate([0, 0, IN_FRAME_HEIGHT - FOAM_THICKNESS])
    foam(width=IN_FRAME_WIDTH, height=IN_FRAME_DEPTH);
  }

  sides();
  bottom();
  if (RENDER_FRONT) {
    front_back();
  }
  top();
}

module cat_door() {
  color("darkblue")
  translate([
    0,
    0,
    DOOR_HEIGHT/2
  ])
  rotate([0, 90, 0])
  linear_extrude(2*FOAM_THICKNESS + PLYWOOD_THICKNESS + inches(1))
  square([DOOR_HEIGHT, DOOR_WIDTH], center=true);
}

module apartments(height, hole_offset) {
  // This is the plywood wall that allows cats to enter & exit bedrooms
  module divider_wall(height) {

    difference() {
      translate([0, 0, height/2])
        rotate([90, 0, -90])
        plywood(width=LIVING_DEPTH, length=height);

      copy_mirror_y()
        translate([PLYWOOD_THICKNESS, -LIVING_DEPTH/2 - 1, height - inches(1.5)])
        rotate([90, 0, 90])
        linear_extrude(9*PLYWOOD_THICKNESS, center=true)
        square([inches(1.5) + 1, inches(1.5) + 1]);

      translate([
          0, 
          (APARTMENT_HOLE_DIAMETER - LIVING_DEPTH)/2 + hole_offset, 
          APARTMENT_HOLE_DIAMETER/2 + hole_offset
      ])
        rotate([0, 90, 0])
        linear_extrude(LIVING_WIDTH-1, center=true)
        circle(d=APARTMENT_HOLE_DIAMETER);
    }
  }

  module floor_plywood(hole_offset) {
    difference() {
      plywood(width=LIVING_WIDTH, length=LIVING_DEPTH);
      // Floor holes
      translate([
          (APARTMENT_HOLE_DIAMETER - LIVING_WIDTH)/2 + hole_offset, 
          (LIVING_DEPTH - APARTMENT_HOLE_DIAMETER)/2 - hole_offset, 
          -0.1
      ])
      linear_extrude(2*PLYWOOD_THICKNESS)
      circle(d=APARTMENT_HOLE_DIAMETER);
    }
  }

  // Full apartment unit
  module apartment(height) {
    // Floor plywood
    color("rosybrown")
    floor_plywood(hole_offset=inches(2.5));

    // Divider wall
    color("tomato")
    translate([(0.5-HALL_COVERAGE)*LIVING_WIDTH, 0, PLYWOOD_THICKNESS])
    divider_wall(height=height - PLYWOOD_THICKNESS, hole_offset=inches(2.5));

    // Bedroom foam
    color("orange")
    translate([(1-HALL_COVERAGE) * LIVING_WIDTH/2, 0, PLYWOOD_THICKNESS])
    foam(height=LIVING_DEPTH, width=HALL_COVERAGE * LIVING_WIDTH);

    // Pads
    translate([LIVING_WIDTH/2 - PAD_WIDTH/2 - 10, 0, FOAM_THICKNESS + PAD_HEIGHT/2])
    rotate([0, 0, 90])
    heating_pad();

    // Ceiling supports
    color("ivory")
    copy_mirror_y()
    translate([0, -LIVING_DEPTH/2, height-inches(1.5)])
    rotate([0, 0, 90])
    lumber_2x2(LIVING_WIDTH);

    // Hallway columns
    top_gap = inches(1.5); // Gap between top of column and ceiling
    color("yellow")
      copy_mirror_y() copy_mirror_x()
      translate([
          -LIVING_WIDTH/2,
          LIVING_DEPTH/2,
          height/2 + (PLYWOOD_THICKNESS - top_gap)/2
      ])
      rotate([90, 0, 0])
      lumber_2x2(height - PLYWOOD_THICKNESS - top_gap);

    // Horizontal outer wall supports
    color("lightsalmon")
    copy_mirror_x()
    translate([-LIVING_WIDTH/2, 0, height - inches(3)])
    lumber_2x2(LIVING_DEPTH - inches(3));
    
    // Divider braces
    color("royalblue") {
      // Divider braces (bottom)
      translate([(0.5-HALL_COVERAGE)*LIVING_WIDTH - PLYWOOD_THICKNESS, 0, PLYWOOD_THICKNESS])
        rotate([0, 0, 180])
        furring_strip(inches(10));

      // Divider braces (top)
      copy_mirror_y()
      translate([
        (0.5-HALL_COVERAGE)*LIVING_WIDTH - PLYWOOD_THICKNESS - inches(1.5),
        inches(1.5) - LIVING_DEPTH/2,
        height
      ])
      rotate([0, 90, 90])
      furring_strip(inches(3));

      copy_mirror_y()
      translate([
        (0.5-HALL_COVERAGE)*LIVING_WIDTH + inches(1.5),
        inches(1.5) - LIVING_DEPTH/2,
        height
      ])
      rotate([0, 90, 90])
      furring_strip(inches(3));
    }

    // Floor braces
    brace_length = (1-HALL_COVERAGE)*LIVING_WIDTH - inches(1.5) - PLYWOOD_THICKNESS;
      color("steelblue") {
      copy_mirror_y()
        translate([
            -LIVING_WIDTH/2 + inches(1.5) + brace_length/2,
            -LIVING_DEPTH/2,
            PLYWOOD_THICKNESS
        ])
          rotate([0, 0, 90])
          furring_strip(brace_length);
          translate([-LIVING_WIDTH/2, 0, PLYWOOD_THICKNESS])
          furring_strip(LIVING_DEPTH - inches(3));
      }
  }

  module atrium() {
    // Foam raising the atrium floor (cold air flow)
    ATRIUM_FOAM_COVERAGE = 0.5; // This should be from [0, 1]
    floor_foam_width = (LIVING_WIDTH-inches(1.5))/2;
    color("burlywood")
    copy_mirror_x()
    translate([
      floor_foam_width/2 + inches(0.75), 
      LIVING_DEPTH * (1-ATRIUM_FOAM_COVERAGE)/2 - inches(0.75), 
      2*FOAM_THICKNESS
    ])
    foam(width=floor_foam_width, height=LIVING_DEPTH * ATRIUM_FOAM_COVERAGE - inches(1.5));

    // Atrium vertical supports
    color("palegoldenrod")
    copy_mirror_y() copy_mirror_x()
    translate([
      -LIVING_WIDTH/2, 
      LIVING_DEPTH/2, 
      ATRIUM_HEIGHT/2 + 2*FOAM_THICKNESS
    ])
    rotate([90, 0, 0])
    lumber_2x2(ATRIUM_HEIGHT - inches(3));

    // Depth-wise supports
    // Top suports
    color("blanchedalmond")
    copy_mirror_x()
    translate([
      -LIVING_WIDTH/2, 
      0, 
      2*FOAM_THICKNESS + ATRIUM_HEIGHT - inches(3)
    ])
    lumber_2x2(LIVING_DEPTH-inches(3));

    // Bottom support
    color("beige")
    translate([
      -inches(0.75), 
      0, 
      2*FOAM_THICKNESS
    ])
    lumber_2x2(LIVING_DEPTH-inches(3));

    // Width-wise supports
    color("mistyrose")
    copy_mirror_y()
    for (i=[0:1]) {
      translate([
        0,
        -LIVING_DEPTH/2,
        2*FOAM_THICKNESS + i*(ATRIUM_HEIGHT-inches(1.5))
      ])
      rotate([0, 0, 90])
      lumber_2x2(LIVING_WIDTH);
    }

    // Cat doors
    copy_mirror_x()
    translate([
      LIVING_WIDTH/2 - inches(0.5), 
      -DOOR_WIDTH/2 - inches(3),
      2*FOAM_THICKNESS + PLYWOOD_THICKNESS
    ])
    cat_door();
  }

  atrium();

  // Apartments
  apartment_count = 3;
  apartment_height = (LIVING_HEIGHT - ATRIUM_HEIGHT) / apartment_count;
  for (i=[0:apartment_count-1]) {
    if (i%2==1) {
      // NOTE: THIS MIRRORING COULD BE DONE BETTER
      mirror([0, 1, 0])
        translate([0, 0, 2*FOAM_THICKNESS + ATRIUM_HEIGHT + i*apartment_height])
        apartment(apartment_height);
    } else {
        translate([0, 0, 2*FOAM_THICKNESS + ATRIUM_HEIGHT + i*apartment_height])
        apartment(apartment_height);
    }
  }
}

module top_opening() {
  diameter = inches(12);
  translate([
      (diameter - LIVING_WIDTH)/2 + inches(2), 
      (diameter - LIVING_DEPTH)/2 + inches(2), 
      IN_FRAME_HEIGHT + inches(1)
  ])
  linear_extrude(inches(6), center=true)
  circle(d=diameter);
}

difference() {
  union() {
    color("slategrey")
    translate([0, 0, -PLYWOOD_THICKNESS])
      outer_shell();
    frame();
    color("paleturquoise") 
      foam_outer_shell();
    color("crimson")
      translate([0, 0, FOAM_THICKNESS])
      foam_inner_shell();
    apartments();
  }
  top_opening();
}
