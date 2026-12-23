extends RefCounted
## The robot's memory for "magic moves" (world 2, level 5): the moves kids drew, each with the weather it makes.
## A new move is compared with every remembered one, and the closest wins. If none is close enough, the robot
## doesn't know it: kids can then teach it.
##
## Moves are compared by shape only: each is cut into N evenly spaced points, moved to the middle, scaled to the
## same size, and turned to a standard angle (kids draw from every side of the round table, so a move drawn upside
## down is the same move). A move drawn backwards also counts as the same move.

const N := 32
const UNKNOWN := 0.22         # farther than this from every remembered move: the robot doesn't know it
const TURNS := [-0.5, -0.25, 0.0, 0.25, 0.5]   # small extra turns tried when comparing (radians)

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


## Ready to compare: evenly spaced, turned so the first point is straight left of the middle, centred and scaled.
static func normalise(points: PackedVector2Array) -> PackedVector2Array:
	var pts := resample(points)
	var c := centroid(pts)
	var turn := PI - (pts[0] - c).angle()
	var out := PackedVector2Array()
	for p in pts:
		out.append((p - c).rotated(turn))
	return fit(out)


static func _gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var best := INF
	for t in TURNS:
		var d := 0.0
		for i in N:
			d += a[i].rotated(t).distance_to(b[i])
		best = minf(best, d / N)
	return best


## Remembers a move for a weather.
func add(points: PackedVector2Array, weather: String) -> void:
	var back := points.duplicate()
	back.reverse()
	examples.append({"weather": weather, "look": fit(resample(points)),
		"fwd": normalise(points), "back": normalise(back)})


## The closest remembered move: {weather ("" if the robot doesn't know the move), index, gap}.
func recognise(points: PackedVector2Array) -> Dictionary:
	var q := normalise(points)
	var best := {"weather": "", "index": -1, "gap": INF}
	for i in examples.size():
		var e := examples[i]
		var g := minf(_gap(q, e["fwd"]), _gap(q, e["back"]))
		if g < best["gap"]:
			best = {"weather": e["weather"], "index": i, "gap": g}
	if best["gap"] > UNKNOWN:
		best["weather"] = ""
	return best
