use <round-poly.scad>
use <scale.scad>

// NOTE: ALL DISTANCES ARE IN INCHES

/*
  A standard piece of lumber with given dimensions, in inches.
*/
module lumber(width, height, length, radius, center=true) {
  x = inches(width/2);
  y = inches(height/2);
  radius = inches(radius);
  length = feet(length);
  linear_extrude(length, center=center)
  round_poly(
  [
    [-x, -y, radius],
    [ x, -y, radius],
    [ x,  y, radius],
    [-x,  y, radius],
  ],
  resolution = $preview ? 30 : 5);
};

function actual_lumber_dimension(nominal) =
  nominal == 1  ? 0.75  :
  nominal == 2  ? 1.5   :
  nominal == 3  ? 2.5   :
  nominal == 4  ? 3.5   :
  nominal == 6  ? 5.5   :
  nominal == 8  ? 7.25  :
  nominal == 10 ? 9.25  :
  nominal == 12 ? 11.25 :
  undef;

module dimensional_lumber(width, height, length, center=true) {
  /*
  
  Standard American dimensional lumber.  Width and height arguments are nominal
  dimensions in inches.  Length is in feet.
  
  Examples:
  Get an 8 foot 2x4:
    dimensional_lumber(2, 4, 8);
  
  Get a 3 foot 4x4:
    dimensional_lumber(4, 4, 3);
  
  */
  actual_width = actual_lumber_dimension(width);
  actual_height = actual_lumber_dimension(height);

  assert(!is_undef(actual_width), str("Unsupported nominal lumber width: ", width));
  assert(!is_undef(actual_height), str("Unsupported nominal lumber height: ", height));

  lumber(width=actual_width, height=actual_height, radius=1/8, length=length, center=center);
}

module 2x4_lumber(length, center=true) {
  dimensional_lumber(width=4, height=2, length=length, center=center);
}

module 2x6_lumber(length, center=true) {
  dimensional_lumber(width=6, height=2, length=length, center=center);
}

module 4x4_lumber(length, center=true) {
  dimensional_lumber(width=4, height=4, length=length, center=center);
}
