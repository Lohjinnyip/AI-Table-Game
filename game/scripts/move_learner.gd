extends RefCounted
## The robot's memory for "magic moves" (world 2, level 5): the moves kids drew, each with the weather it makes.
## A new move is compared with every remembered one, and the closest wins. If none is close enough, the robot
## doesn't know it: kids can then teach it.
##
## Moves are compared by shape only: each is cut into N evenly spaced points, moved to the middle and scaled to the
## same size; then both where the points are and which way the finger heads at each step are compared, turned to
## line up as well as they can (kids draw from every side of the round table, so a move drawn upside down is the
## same move). A move drawn backwards also counts as the same move.

const N := 32
## A move is the same as a remembered one only if both its points and its headings are this close (see _gap).
## Measured on wobbly kid-like moves (swirls, zigzags, arches, lines, circles, waves, V shapes, triangles, at any
## angle and size): the same kid's move again is known about 96% of the time, and a kind of move never taught is
## wrongly known 1-2% of the time, with hands from steady to shaky. Points alone let a zigzag pass for a line.
const POS_LIMIT := 0.25
const DIR_LIMIT := 0.09
const HEADING_SPAN := 2       # a heading is measured from 2 points back to 2 points on

var examples: Array[Dictionary] = []   # {weather, look: PackedVector2Array (for drawing), fwd, back (for comparing)}


func clear() -> void:
	examples.clear()


func count(weather: String) -> int:
	return examples.filter(func(e): return e["weather"] == weather).size()


## True if `points` is long enough to be a move rather than a tap.
static func is_move(points: PackedVector2Array) -> bool:
	return points.size() >= 6 and length(points) >= 140.0


static func length(points: PackedVector2Array) -> float:
	var d := 0.0
	for i in range(1, points.size()):
		d += points[i - 1].distance_to(points[i])
	return d


## The move cut into N evenly spaced points.
static func resample(points: PackedVector2Array) -> PackedVector2Array:
	var step := length(points) / (N - 1)
	var out := PackedVector2Array([points[0]])
	var pts := points.duplicate()
	var acc := 0.0
	var i := 1
	while i < pts.size():
		var d := pts[i - 1].distance_to(pts[i])
		if d > 0.0 and acc + d >= step:
			var q := pts[i - 1] + (pts[i] - pts[i - 1]) * ((step - acc) / d)
			out.append(q)
			pts.insert(i, q)
			acc = 0.0
		else:
			acc += d
		i += 1
	while out.size() < N:
		out.append(points[points.size() - 1])
	return out.slice(0, N)


static func centroid(points: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for p in points:
		c += p
	return c / points.size()


## Centred and scaled so its bigger side is 1, keeping its shape (a straight line stays a line).
static func fit(points: PackedVector2Array) -> PackedVector2Array:
	var c := centroid(points)
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p in points:
		lo = lo.min(p)
		hi = hi.max(p)
	var size := maxf(maxf(hi.x - lo.x, hi.y - lo.y), 1.0)
	var out := PackedVector2Array()
	for p in points:
		out.append((p - c) / size)
	return out


## Ready to compare: evenly spaced, centred and scaled to the same size (by its average distance from the middle,
## which doesn't change when the move is turned). pos: the points; dir: which way the finger was heading at each step.
static func normalise(points: PackedVector2Array) -> Dictionary:
	var pts := resample(points)
	var c := centroid(pts)
	var spread := 0.0
	for p in pts:
		spread += (p - c).length_squared()
	spread = maxf(sqrt(spread / N), 1.0)
	var pos := PackedVector2Array()
	for p in pts:
		pos.append((p - c) / spread)
	var dir := PackedVector2Array()
	for i in N:   # over a few steps, so a shaky finger doesn't make every heading wobble
		dir.append((pts[mini(i + HEADING_SPAN, N - 1)] - pts[maxi(i - HEADING_SPAN, 0)]).normalized())
	return {"pos": pos, "dir": dir}


## How far apart the points of two moves are, after turning a to line up with b as well as it can (worked out from
## all the points at once, so a move drawn from any side of the table lines up).
static func _pos_gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var along := 0.0
	var across := 0.0
	for i in a.size():
		along += a[i].dot(b[i])
		across += a[i].cross(b[i])
	var turn := atan2(across, along)
	var d := 0.0
	for i in a.size():
		d += a[i].rotated(turn).distance_to(b[i])
	return d / a.size()


## How differently two moves head, step by step (0: the same turns all the way; 1: nothing alike), whichever way
## round the table they were drawn. This is what tells a zigzag from a line, or an arch from a corner.
static func _dir_gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var along := 0.0
	var across := 0.0
	for i in a.size():
		along += a[i].dot(b[i])
		across += a[i].cross(b[i])
	return 1.0 - Vector2(along, across).length() / a.size()


## How far a normalised move is from a remembered one: under 1 means close enough to be the same move. Both the
## points and the headings must be close (each against its own limit); the farther of the two counts.
static func _gap(q: Dictionary, e: Dictionary) -> float:
	return maxf(_pos_gap(q["pos"], e["pos"]) / POS_LIMIT, _dir_gap(q["dir"], e["dir"]) / DIR_LIMIT)


## Remembers a move for a weather.
func add(points: PackedVector2Array, weather: String) -> void:
	var back := points.duplicate()
	back.reverse()
	examples.append({"weather": weather, "look": fit(resample(points)),
		"fwd": normalise(points), "back": normalise(back)})


## The closest remembered move: {weather ("" if the robot doesn't know the move), index, gap (under 1: known)}.
func recognise(points: PackedVector2Array) -> Dictionary:
	var q := normalise(points)
	var best := {"weather": "", "index": -1, "gap": INF}
	for i in examples.size():
		var e := examples[i]
		var g := minf(_gap(q, e["fwd"]), _gap(q, e["back"]))
		if g < best["gap"]:
			best = {"weather": e["weather"], "index": i, "gap": g}
	if best["gap"] >= 1.0:
		best["weather"] = ""
	return best
