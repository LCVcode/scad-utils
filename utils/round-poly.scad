use <math.scad>

// Generate a rounded 2D profile from [x, y, radius] vertices, in either winding.
// Input must be a simple polygon: self-intersections and collisions between
// nonadjacent rounded edges are unsupported and are not detected here.
// Resolution is the maximum arc step in degrees, not a fragment count.
// Internal augmented vertices are [x, y, radius, tangent_distance, turn_angle].

function polygon_finite_number(value) =
  is_num(value) ? abs(value) < 1/0 : false;

// Flatten one level of point lists.
function flatten(points) = [
  for (sublist = points, point = sublist) point
];

// Previous, current, and next vertex, wrapping around the closed path.
function extract_local_points(points, index) = let(count = len(points)) [
  for (offset = [-1:1]) points[(index + offset + count) % count]
];

// Check every point before any coordinate arithmetic is attempted.
function validate_polygon_points(points, index=0) =
  assert(is_list(points), "rounded_polygon: points must be a list")
  assert(len(points) >= 3, "rounded_polygon: at least three vertices are required")
  index == len(points) ? true :
  let(point = points[index])
  assert(is_list(point), str("rounded_polygon: vertex ", index, " must be [x, y, radius]"))
  assert(len(point) == 3, str("rounded_polygon: vertex ", index, " must be [x, y, radius]"))
  assert(polygon_finite_number(point[0]) && polygon_finite_number(point[1]),
    str("rounded_polygon: vertex ", index, " coordinates must be finite numbers"))
  assert(polygon_finite_number(point[2]),
    str("rounded_polygon: vertex ", index, " radius must be a finite number"))
  assert(point[2] >= 0,
    str("rounded_polygon: vertex ", index, " radius must be nonnegative"))
  validate_polygon_points(points, index + 1);

// Reject zero-length edges and reversals before tangent calculations.
// Straight-through vertices are valid; their radii have no effect.
function validate_polygon_vertices(points, index=0) =
  index == len(points) ? true :
  let(
    next_index = (index + 1) % len(points),
    A = points[index],
    B = points[next_index],
    x1 = A[0],
    y1 = A[1],
    x2 = B[0],
    y2 = B[1],
    edge = [x2, y2] - [x1, y1],
    edge_length = norm_2D(edge)
  )
  assert(polygon_finite_number(edge_length),
    str("rounded_polygon: edge ", index, " -> ", next_index, " length is not finite"))
  assert(edge_length > 0,
    str("rounded_polygon: zero-length edge ", index, " -> ", next_index,
        "; consecutive vertices must differ (do not repeat the first vertex at the end)"))
  let(turn_angle = angle_between_segments(extract_local_points(points, next_index)))
  assert(turn_angle != 180,
    str("rounded_polygon: 180-degree reversal at vertex ", next_index))
  validate_polygon_vertices(points, index + 1);

// Distance along either neighboring edge from a vertex to its arc tangent.
function tangent_point_dist(points) = let(
  radius = points[1][2],
  turn_angle = angle_between_segments(points),
  sweep = min(turn_angle, 360 - turn_angle)
)
  radius == 0 || sweep == 0 ? 0 : radius / tan((180 - sweep) / 2);

// Validate raw vertices, then append the tangent distance and turn angle.
function amend_point_list(points) =
  assert(validate_polygon_points(points))
  assert(validate_polygon_vertices(points))
  [for (index = [0:len(points)-1]) let(
    local = extract_local_points(points, index),
    tangent_distance = tangent_point_dist(local),
    turn_angle = angle_between_segments(local)
  ) concat(points[index], tangent_distance, turn_angle)];

// Check augmented vertices: exact contact is allowed, but radii are never
// silently reduced. Tolerance is only for numerical noise, not print clearance.
function validate_poly_path(points, index=0) =
  index == len(points) ? true :
  let(
    next_index = (index + 1) % len(points),
    A = points[index],
    B = points[next_index],
    x1 = A[0],
    y1 = A[1],
    x2 = B[0],
    y2 = B[1],
    edge = [x2, y2] - [x1, y1],
    edge_length = norm_2D(edge),
    required_length = A[3] + B[3],
    tolerance = 1e-9 * max(1, edge_length)
  )
  assert(edge_length > 0,
    str("rounded_polygon: zero-length edge ", index, " -> ", next_index))
  assert(polygon_finite_number(A[3]) && polygon_finite_number(B[3]),
    str("rounded_polygon: non-finite tangent distance on edge ", index, " -> ", next_index))
  assert(required_length <= edge_length + tolerance,
    str("rounded_polygon: rounds overlap on edge ", index, " -> ", next_index,
        "; available length = ", edge_length,
        "; tangent distances = ", A[3], " + ", B[3],
        "; required length = ", required_length))
  validate_poly_path(points, index + 1);

function validate_polygon_resolution(resolution) =
  assert(polygon_finite_number(resolution),
    "rounded_polygon: resolution must be a finite positive number (degrees)")
  assert(resolution > 0,
    "rounded_polygon: resolution must be a finite positive number (degrees)")
  true;

// Sample a corner from three augmented vertices. Sharp and straight-through
// vertices each contribute one point; neither needs an arc or a division.
function round_single_corner(ABC, angular_res=5) =
  assert(validate_polygon_resolution(angular_res))
  let(
    A = ABC[0],
    B = ABC[1],
    C = ABC[2],
    x1 = A[0],
    y1 = A[1],
    x2 = B[0],
    y2 = B[1],
    x3 = C[0],
    y3 = C[1],
    radius = B[2],
    tangent_distance = B[3],
    turn_angle = B[4],
    sweep = min(turn_angle, 360 - turn_angle)
  )
  radius == 0 || sweep == 0 ? [[x2, y2]] :
  let(
    incoming = [x2, y2] - [x1, y1],
    outgoing = [x3, y3] - [x2, y2],
    direction = unit_2D(incoming),
    normal = rot_left(direction),
    next_direction = unit_2D(outgoing),
    turn_sign = dot_2D(normal, next_direction) > 0 ? 1 : -1,
    center = [x2, y2] - tangent_distance * direction + turn_sign * radius * normal,
    start_angle = atan2(direction[1], direction[0]) - turn_sign * 90,
    segment_count = ceil(sweep / angular_res),
    step = sweep / segment_count
  ) [for (index = [0:segment_count]) let(
    angle = start_angle + turn_sign * index * step,
    x = center[0] + radius * cos(angle),
    y = center[1] + radius * sin(angle)
  ) [x, y]];

function round_all_corners(points, angular_res=5) =
  assert(validate_polygon_resolution(angular_res))
  [for (index = [0:len(points)-1])
    round_single_corner(extract_local_points(points, index), angular_res)];

// Radius 0 preserves a sharp vertex. Collinear vertices are kept unrounded.
// Do not repeat the first vertex: polygon() closes the profile automatically.
module rounded_polygon(points, resolution=$preview ? 30 : 3) {
  assert(validate_polygon_resolution(resolution));
  augmented_points = amend_point_list(points);
  assert(validate_poly_path(augmented_points));
  rounded_corners = round_all_corners(augmented_points, angular_res=resolution);
  polygon(flatten(rounded_corners));
}
