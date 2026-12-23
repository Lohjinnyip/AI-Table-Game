extends RefCounted
## The robot's eyes in game 12 ("Draw and guess"): it recognises finger drawings by comparing them with the
## drawings it has been shown (nearest neighbour), the same idea as world 2's robot, on pictures.
##
## A drawing is a list of strokes (PackedVector2Array, in the pad's own upright frame). The robot squeezes it into
## a small GRID x GRID picture: it fits the drawing into a square (so big and small drawings match), marks every
## cell a line passes through, and softens the marks a little (so a line one cell over still nearly matches).
## It only knows the drawings it has been shown: a thing it has never seen gets its best guess, which can be wrong.

const GRID := 8
const SOFT := 0.35        # how much of a mark spills into the cells next to it

var examples: Array[Dictionary] = []   # {label, grid}


func clear() -> void:
	examples.clear()


func add(strokes: Array, label: String) -> void:
	examples.append({"label": label, "grid": picture(strokes)})


func knows(label: String) -> bool:
	return examples.any(func(e): return e["label"] == label)


## Total length of the lines in a drawing.
static func ink(strokes: Array) -> float:
	var n := 0.0
	for s in strokes:
		for i in range(1, s.size()):
			n += (s[i] as Vector2).distance_to(s[i - 1])
	return n


## The drawing as a soft GRID x GRID picture (a flat array of GRID * GRID numbers).
static func picture(strokes: Array) -> PackedFloat32Array:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for s in strokes:
		for p in s:
			lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
			hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
	var cells := PackedFloat32Array()
	cells.resize(GRID * GRID)
	cells.fill(0.0)
	if lo.x == INF:
		return cells
	var side := maxf(maxf(hi.x - lo.x, hi.y - lo.y), 1.0)
	var mid := (lo + hi) / 2.0
	var marks := PackedFloat32Array()
	marks.resize(GRID * GRID)
	marks.fill(0.0)
	for s in strokes:
		for i in s.size():
			var a: Vector2 = s[i]
			var b: Vector2 = s[i + 1] if i + 1 < s.size() else a
			var steps := maxi(1, ceili(a.distance_to(b) / side * GRID * 3.0))
			for k in steps + 1:
				var q: Vector2 = (a.lerp(b, float(k) / steps) - mid) / side + Vector2(0.5, 0.5)   # 0..1 inside the square
				var cx := clampi(int(q.x * GRID), 0, GRID - 1)
				var cy := clampi(int(q.y * GRID), 0, GRID - 1)
				marks[cy * GRID + cx] = 1.0
	for y in GRID:
		for x in GRID:
			var v := marks[y * GRID + x]
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and nx < GRID and ny >= 0 and ny < GRID:
					v = maxf(v, marks[ny * GRID + nx] * SOFT)
			cells[y * GRID + x] = v
	return cells


static func _dist(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var s := 0.0
	for i in a.size():
		s += (a[i] - b[i]) * (a[i] - b[i])
	return sqrt(s)


## The robot's guess for a drawing: {label, distance}, or label "" when it has seen no drawings yet.
func guess(strokes: Array) -> Dictionary:
	var g := picture(strokes)
	var best := ""
	var best_d := INF
	for e in examples:
		var d := _dist(g, e["grid"])
		if d < best_d:
			best_d = d
			best = e["label"]
	return {"label": best, "distance": best_d}
