extends RefCounted
## The robot's grouping brain in game 11 ("Find the groups"): k-means clustering, the real thing, kept small.
## Nobody tells it any names. It starts with one "seed" per group (the things most unlike each other), puts every
## thing with the seed it looks most like, moves each seed to the middle of its group, and repeats until nothing
## moves. It only looks at the features it is given (`use`), so the same things can be grouped different ways.

## Feature indices (Things.features: r, g, b, size, then the set's clues) the robot looks at; empty = all.
var use: Array = []


func _pick(f: PackedFloat32Array) -> PackedFloat32Array:
	if use.is_empty():
		return f
	var out := PackedFloat32Array()
	for i in use:
		out.append(f[i])
	return out


static func _dist(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var s := 0.0
	for i in a.size():
		s += (a[i] - b[i]) * (a[i] - b[i])
	return sqrt(s)


## Groups `items` into `k` groups. Returns every step, so a game can show it working: an Array of assignments
## (one group number per item), the first after the seeds are placed, the last when nothing moves any more.
func steps(items: Array, k: int) -> Array:
	var pts: Array[PackedFloat32Array] = []
	for it in items:
		pts.append(_pick(Items.features(it)))
	var n := pts.size()
	if n == 0 or k <= 0:
		return [[]]
	k = mini(k, n)
	# Seeds: the first thing, then each time the thing furthest from every seed so far (always the same answer).
	var centres: Array[PackedFloat32Array] = [pts[0]]
	while centres.size() < k:
		var far := 0
		var far_d := -1.0
		for i in n:
			var d := INF
			for c in centres:
				d = minf(d, _dist(pts[i], c))
			if d > far_d + 1e-6:
				far_d = d
				far = i
		centres.append(pts[far])
	var out := []
	var assign: Array[int] = []
	assign.resize(n)
	assign.fill(-1)
	for round_no in 20:
		var changed := false
		for i in n:
			var best := 0
			var best_d := INF
			for g in k:
				var d := _dist(pts[i], centres[g])
				if d < best_d - 1e-6:
					best_d = d
					best = g
			if assign[i] != best:
				assign[i] = best
				changed = true
		if not changed:
			break
		out.append(assign.duplicate())
		for g in k:   # each seed moves to the middle of its group (a seed with no group stays put)
			var sum := PackedFloat32Array()
			sum.resize(pts[0].size())
			var count := 0
			for i in n:
				if assign[i] == g:
					count += 1
					for j in sum.size():
						sum[j] += pts[i][j]
			if count > 0:
				for j in sum.size():
					sum[j] /= count
				centres[g] = sum
	if out.is_empty():
		out.append(assign.duplicate())
	return out
