use <math.scad>

// Pure curved-path functions. Closed paths contain [x, y, radius] vertices;
// open paths instead have [x, y] at BOTH ends. Do not repeat the first vertex.
// Radius 0 is a sharp corner, never an endpoint marker. Collinear radii are
// ignored. All coordinates/offsets use the same units; resolution is degrees.
//
// Positive offsets go LEFT when walking the path; negative offsets go RIGHT.
// This is directional, not an inside/outside convention. Reverse the path to
// reverse that meaning. Radii are adjusted analytically BEFORE sampling.
//
// Ordinary-path counterparts below take only [x, y] vertices and an explicit
// closed=false flag: coordinates alone cannot distinguish open/closed intent.
// Closed paths use implicit closure, without repeating the first vertex.
//
// Only local validity is checked. Self-intersections, nonadjacent collisions,
// and topology changes are unsupported; collision detection is a future task.

function _cp_finite(value) = is_num(value) ? abs(value) < 1/0 : false;
function _cp_xy(vertex) = [vertex[0], vertex[1]];
function _cp_closed(path) = len(path[0]) == 3;
function _cp_endpoint(index, count, closed) = !closed && (index == 0 || index == count-1);
function _cp_sweep(turn) = min(turn, 360-turn);
function _cp_reverse(path) = [for (index = [len(path)-1:-1:0]) path[index]];

function _cp_check_vertices(path, closed, index=0) =
  index == len(path) ? true : let(
    vertex = path[index],
    fields = _cp_endpoint(index, len(path), closed) ? 2 : 3
  )
  assert(is_list(vertex), str("curved path: vertex ", index, " must be a list"))
  assert(len(vertex) == fields,
    str("curved path: vertex ", index, " must be ",
        fields == 2 ? "[x, y] (open endpoint)" : "[x, y, radius]"))
  assert(_cp_finite(vertex[0]) && _cp_finite(vertex[1]),
    str("curved path: vertex ", index, " coordinates must be finite numbers"))
  assert(fields == 2 ? true : _cp_finite(vertex[2]),
    str("curved path: vertex ", index, " radius must be a finite number"))
  assert(fields == 2 ? true : vertex[2] >= 0,
    str("curved path: vertex ", index, " radius must be nonnegative"))
  _cp_check_vertices(path, closed, index+1);

function _cp_check_notation(path) =
  assert(is_list(path), "curved path: expected a list of vertices")
  assert(len(path) >= 2, "curved path: at least two vertices are required")
  assert(is_list(path[0]), "curved path: vertex 0 must be a list")
  assert(len(path[0]) == 2 || len(path[0]) == 3,
    "curved path: first vertex must be [x, y] or [x, y, radius]")
  let(closed = _cp_closed(path))
  assert(!closed || len(path) >= 3, "curved path: a closed path needs at least three vertices")
  _cp_check_vertices(path, closed);

// Infer closure only from validated notation, not coincident endpoints.
function curved_path_is_closed(path) =
  assert(_cp_check_notation(path)) _cp_closed(path);

function _cp_local(path, index) = let(count = len(path)) [
  for (offset = [-1:1]) path[(index+offset+count) % count]
];

function _cp_turn(path, index, closed) =
  _cp_endpoint(index, len(path), closed) ? 0 : angle_between_segments(_cp_local(path, index));

// Shared edge/turn checks accept either point format; label names the API.
function _cp_check_edges(path, closed, index=0, label="curved path") =
  index == (closed ? len(path) : len(path)-1) ? true : let(
    next_index = (index+1) % len(path),
    edge = _cp_xy(path[next_index]) - _cp_xy(path[index]),
    length = norm_2D(edge)
  )
  assert(_cp_finite(length), str(label, ": non-finite length on edge ", index, " -> ", next_index))
  assert(length > 0,
    str(label, ": zero-length edge ", index, " -> ", next_index,
        "; consecutive vertices must differ; closure is implicit"))
  _cp_check_edges(path, closed, index+1, label);

function _cp_check_turns(path, closed, index=0, label="curved path") =
  index == len(path) ? true :
  assert(_cp_turn(path, index, closed) != 180,
    str(label, ": 180-degree reversal at vertex ", index))
  _cp_check_turns(path, closed, index+1, label);

function _cp_tangent(radius, turn) = let(sweep = _cp_sweep(turn))
  radius == 0 || sweep == 0 ? 0 : radius / tan((180-sweep)/2);

// Internal vertices: [x, y, radius, tangent_distance, turn_angle].
function _cp_prepare(path) =
  assert(_cp_check_notation(path))
  let(closed = _cp_closed(path))
  assert(_cp_check_edges(path, closed))
  assert(_cp_check_turns(path, closed))
  [for (index = [0:len(path)-1]) let(
    vertex = path[index],
    radius = _cp_endpoint(index, len(path), closed) ? 0 : vertex[2],
    turn = _cp_turn(path, index, closed),
    tangent = _cp_tangent(radius, turn),
    x = vertex[0],
    y = vertex[1]
  ) [x, y, radius, tangent, turn]];

function _cp_check_fit(vertices, closed, index=0) =
  index == (closed ? len(vertices) : len(vertices)-1) ? true : let(
    next_index = (index+1) % len(vertices),
    A = vertices[index],
    B = vertices[next_index],
    length = norm_2D(_cp_xy(B) - _cp_xy(A)),
    required = A[3]+B[3],
    tolerance = 1e-9 * max(1, length)
  )
  assert(_cp_finite(A[3]) && _cp_finite(B[3]),
    str("curved path: non-finite tangent distance on edge ", index, " -> ", next_index))
  assert(required <= length+tolerance,
    str("curved path: rounds overlap on edge ", index, " -> ", next_index,
        "; available length = ", length, "; tangent distances = ", A[3], " + ", B[3],
        "; required length = ", required))
  _cp_check_fit(vertices, closed, index+1);

// Local checks only; this does NOT establish that the path is collision-free.
function validate_curved_path(path) = let(vertices = _cp_prepare(path))
  assert(_cp_check_fit(vertices, _cp_closed(path))) true;

function _cp_check_resolution(resolution) =
  assert(_cp_finite(resolution), "curved path: resolution must be finite positive degrees")
  assert(resolution > 0, "curved path: resolution must be finite positive degrees") true;

function _cp_sample_corner(vertices, index, closed, resolution) = let(
  B = vertices[index],
  x2 = B[0],
  y2 = B[1],
  radius = B[2],
  tangent = B[3],
  turn = B[4],
  sweep = _cp_sweep(turn)
)
  _cp_endpoint(index, len(vertices), closed) || radius == 0 || sweep == 0 ? [[x2, y2]] :
  let(
    local = _cp_local(vertices, index),
    incoming = _cp_xy(B) - _cp_xy(local[0]),
    outgoing = _cp_xy(local[2]) - _cp_xy(B),
    direction = unit_2D(incoming),
    normal = rot_left(direction),
    next_direction = unit_2D(outgoing),
    turn_sign = dot_2D(normal, next_direction) > 0 ? 1 : -1,
    center = _cp_xy(B) - tangent * direction + turn_sign * radius * normal,
    start_angle = atan2(direction[1], direction[0]) - turn_sign * 90,
    segment_count = ceil(sweep/resolution),
    step = sweep/segment_count
  ) [for (sample = [0:segment_count]) let(
    angle = start_angle + turn_sign * sample * step,
    x = center[0] + radius*cos(angle),
    y = center[1] + radius*sin(angle)
  ) [x, y]];

// Convert to ordinary [x, y] points. Open endpoints remain open; closed output
// is implicitly closed, ready for polygon(curved_path_points(path)).
function curved_path_points(path, resolution=$preview ? 30 : 3) =
  assert(_cp_check_resolution(resolution))
  let(vertices = _cp_prepare(path), closed = _cp_closed(path))
  assert(_cp_check_fit(vertices, closed))
  [for (index = [0:len(vertices)-1])
    each _cp_sample_corner(vertices, index, closed, resolution)];

// Radii are unsigned corner radii, so reversal only changes vertex order.
function curved_path_reverse(path) =
  assert(validate_curved_path(path)) _cp_reverse(path);

function _cp_offset_vertex(path, index, closed, distance) = let(
  count = len(path),
  vertex = path[index],
  endpoint = _cp_endpoint(index, count, closed)
)
  endpoint ? let(
    edge_index = index == 0 ? 0 : count-2,
    direction = unit_2D(_cp_xy(path[edge_index+1]) - _cp_xy(path[edge_index])),
    shifted = _cp_xy(vertex) + distance * rot_left(direction)
  ) shifted : let(
    local = _cp_local(path, index),
    incoming = unit_2D(_cp_xy(vertex) - _cp_xy(local[0])),
    outgoing = unit_2D(_cp_xy(local[2]) - _cp_xy(vertex)),
    turn = _cp_turn(path, index, closed),
    sweep = _cp_sweep(turn),
    turn_sign = turn < 180 ? 1 : -1,
    radius = sweep == 0 ? vertex[2] : vertex[2] - turn_sign*distance,
    divisor = 1 + dot_2D(incoming, outgoing)
  )
  assert(_cp_finite(radius) && radius >= 0,
    str("curved path: offset ", distance, " makes radius negative or non-finite at vertex ",
        index, "; original radius = ", vertex[2], "; resulting radius = ", radius))
  assert(divisor > 0, str("curved path: numerically unstable offset at vertex ", index))
  let(
    normals = rot_left(incoming) + rot_left(outgoing),
    shifted = _cp_xy(vertex) + distance * normals / divisor,
    x = shifted[0],
    y = shifted[1]
  ) [x, y, radius];

// Offset lines and circular bends analytically; sample only afterward.
// Zero-radius results are allowed. Negative radii or collapsed edges fail.
// Sharp corners can only offset toward their expanding-radius side.
function curved_path_offset(path, distance) =
  assert(_cp_finite(distance), "curved path: offset distance must be finite")
  assert(validate_curved_path(path))
  distance == 0 ? path : let(
    closed = _cp_closed(path),
    shifted = [for (index = [0:len(path)-1]) _cp_offset_vertex(path, index, closed, distance)]
  )
  assert(validate_curved_path(shifted)) shifted;

function _cp_closed_vertex(vertex) = let(
  x = vertex[0], y = vertex[1], radius = len(vertex) == 2 ? 0 : vertex[2]
) [x, y, radius];

// Join two offsets of an OPEN path into one closed wall profile with flat
// (butt) ends. Example: outline = curved_path_outline(centerline, t/2, -t/2).
// No collision detection, round caps, or hole/multi-loop representation yet.
function curved_path_outline(path, left, right=0) =
  assert(validate_curved_path(path))
  assert(!_cp_closed(path), "curved path: outline requires an open path")
  assert(_cp_finite(left) && _cp_finite(right), "curved path: outline offsets must be finite")
  assert(left > right, "curved path: outline requires left > right (positive width)")
  let(
    left_path = curved_path_offset(path, left),
    right_path = _cp_reverse(curved_path_offset(path, right)),
    outline = [for (vertex = concat(left_path, right_path)) _cp_closed_vertex(vertex)]
  )
  assert(validate_curved_path(outline)) outline;

// Ordinary [x, y] paths ----------------------------------------------------

function _path_check_vertices(path, index=0) =
  index == len(path) ? true : let(vertex = path[index])
  assert(is_list(vertex), str("path: vertex ", index, " must be [x, y]"))
  assert(len(vertex) == 2, str("path: vertex ", index, " must be [x, y]"))
  assert(_cp_finite(vertex[0]) && _cp_finite(vertex[1]),
    str("path: vertex ", index, " coordinates must be finite numbers"))
  _path_check_vertices(path, index+1);

function _path_check_notation(path, closed) =
  assert(is_bool(closed), "path: closed must be true or false")
  assert(is_list(path), "path: expected a list of [x, y] vertices")
  assert(len(path) >= (closed ? 3 : 2),
    closed ? "path: a closed path needs at least three vertices" :
             "path: an open path needs at least two vertices")
  _path_check_vertices(path);

// Closure is supplied by the caller, not inferred from matching endpoints.
// This mirrors curved_path_is_closed(), but ordinary points lack its marker.
function path_is_closed(path, closed=false) =
  assert(_path_check_notation(path, closed)) closed;

// Check point format and local geometry; intersections are not checked.
function validate_path(path, closed=false) =
  assert(_path_check_notation(path, closed))
  assert(_cp_check_edges(path, closed, label="path"))
  assert(_cp_check_turns(path, closed, label="path")) true;

// An ordinary path already consists of polygon/polyline points: identity
// after validation. The closure flag is not stored in the returned list.
function path_points(path, closed=false) =
  assert(validate_path(path, closed)) path;

function path_reverse(path, closed=false) =
  assert(validate_path(path, closed)) _cp_reverse(path);

// Deliberate API placeholders: do not offset sharp paths by pretending their
// corners are circular bends of radius zero. Join/trim policies need design.
function path_offset(path, distance, closed=false) =
  assert(false,
    "path_offset: not implemented yet; sharp-corner joins and trimming need investigation") undef;

function path_outline(path, left, right=0, closed=false) =
  assert(false,
    "path_outline: not implemented yet; ordinary-path offsetting must be implemented first") undef;
