use <math.scad>

function norm_angle(angle) = (angle + 360) % 360;

// Flatten a nested list of 2D points
function flatten(points) = [
  for (sublist = points, point = sublist)
      point
];

/**
 * Extracts the local three points forming the corner of a polygon.
 * 
 * @param points List of points.
 * @param index Index around which to compute local angles.
 * @return List of local angles formed by the points around the specified index.
 */
function extract_local_points(points, index) = let(L=len(points)) [for (i=[0:2]) points[(index+i+L-1)%L]];

/**
 * Calculate the distance from the corner of an angle to the tangent point.
 *
 * @param points List of three points in (x, y, r) format
 * @return distance from the angle corner to the tangent point
 */
function tangent_point_dist(points) = (
  let(angle=angle_between_segments(points), theta=angle>180 ? abs(angle-360) : angle) points[1][2] / tan((180-theta)/2)
);

/*
 * Given a list of (x, y, r) points, amend angle between segments and tangent point distances to each point.
*/
function amend_point_list(points) = (
  [for (i=[0:len(points)-1]) let(local=extract_local_points(points, i)) concat(points[i], tangent_point_dist(local), angle_between_segments(local))]
);

/**
 * Checks that adjacent rounds fit along each edge. Exact contact is allowed;
 * a small numerical tolerance avoids rejecting contact due to floating point.
 *
 * @param points Augmented [x, y, radius, tangent_distance, turn_angle] points.
 * @return True for a valid path; overlapping rounds assert with edge details.
 */
function validate_poly_path(points, index=0) =
    index == len(points) ? true :
    let(
        next_index = (index + 1) % len(points),
        A = points[index],
        B = points[next_index]
    )
    is_undef(A) || is_undef(B) || A[2] < 0 ? false :
    let(
        edge_length = norm_2D(B - A),
        required_length = A[3] + B[3],
        tolerance = 1e-9 * max(1, edge_length)
    )
    assert(edge_length > 0,
        str("rounded_polygon: zero-length edge ", index, " -> ", next_index))
    assert(required_length <= edge_length + tolerance,
        str("rounded_polygon: rounds overlap on edge ", index, " -> ", next_index,
            "; available length = ", edge_length,
            "; tangent distances = ", A[3], " + ", B[3],
            "; required length = ", required_length))
    validate_poly_path(points, index + 1);


function round_single_corner(ABC, angular_res=5) = (
  ABC[1][2] == 0 ? [[ABC[1][0], ABC[1][1]]] : (
    let(
      r = ABC[1][2],
      L = ABC[1][3],
      theta = ABC[1][4],
      AB=[ABC[1][0] - ABC[0][0], ABC[1][1] - ABC[0][1]],
      X = unit_2D(AB),
      Y = rot_left(X),
      BC = [ABC[2][0] - ABC[1][0], ABC[2][1] - ABC[1][1]],
      u_BC = unit_2D(BC),
      sig = dot_2D(Y, u_BC) > 0 ? 1 : -1,
      center = ABC[1] - L*X + sig*r*Y,
      alpha = normalize_angle(atan2(X[1], X[0])),
      beta = normalize_angle(atan2(BC[1], BC[0])),
      sweep = (theta < 180) ? theta : (360 - theta),
      n = ceil(sweep/angular_res),
      step = sweep / n
    )
    (normalize_angle(beta - alpha) > 0)
    ? [for (i=[0:n]) let(angle=alpha + sig*i*step - 90) center + [r * cos(angle), r * sin(angle)]]
    : [for (i=[0:n]) let(angle=alpha + sig*i*step + 90) center + [r * cos(angle), r * sin(angle)]]
  )
);

function round_all_corners(points, angular_res=5) = (
  [for (i=[0:len(points)-1]) round_single_corner(extract_local_points(points, i), angular_res)]
);

/**
 * Rounded Polygon
 * 
 * Generates a polygon with rounded corners based on a list of three or more points.
 * Each point in the list should be formatted as (x, y, r), where:
 * - x: X coordinate of the point
 * - y: Y coordinate of the point
 * - r: Radius of the round at that point
 * 
 * @param points List of three or more points formatted as (x, y, r).
 * @return Polygon with rounded corners.
 */
module rounded_polygon(points, resolution=$preview ? 30 : 3) {
  points2 = amend_point_list(points);
  assert(validate_poly_path(points2));
  points3 = round_all_corners(points2, angular_res=resolution);
  polygon(flatten(points3));
}
