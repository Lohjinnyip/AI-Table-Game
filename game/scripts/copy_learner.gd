extends RefCounted
## The robot's memory for "copy me" (world 2, level 4): what the kid's cart did in each road situation.
## When the robot drives, it finds the moments in its memory most like where it is now, and does what the kid did
## then. So it copies the kid's driving, wobbles and wrong turns included. Nothing about "good driving" is built in.
##
## A situation (features), all about the size of 1:
##   0: where the cart is across the road (-1 = inner edge, 0 = middle, 1 = outer edge; beyond = on the grass)
##   1: how fast it was moving across the road
##   2: whether the road ahead swings out (+) or in (-)
## What the kid did (action): [how fast the cart moved across the road, how fast it went along the road].

const WEIGHTS := [1.0, 0.8, 0.5]
const K := 4   # how many close moments to blend

var samples: Array = []   # [features: Array, action: Array]


func clear() -> void:
	samples.clear()


func add(features: Array, action: Array) -> void:
	samples.append([features, action])


func size() -> int:
	return samples.size()


static func distance(a: Array, b: Array) -> float:
	var d := 0.0
	for i in a.size():
		d += WEIGHTS[i] * (a[i] - b[i]) * (a[i] - b[i])
	return sqrt(d)


## What the kid did in the moments most like `features`: a blend of the K closest, the closest counting most.
## Returns [] with no memory.
func act(features: Array) -> Array:
	if samples.is_empty():
		return []
	var near: Array = []   # [distance, index], kept sorted, at most K long
	for i in samples.size():
		var d := distance(features, samples[i][0])
		if near.size() < K or d < near[-1][0]:
			near.append([d, i])
			near.sort_custom(func(x, y): return x[0] < y[0])
			if near.size() > K:
				near.pop_back()
	var out: Array = []
	var total := 0.0
	for n in near:
		var w: float = 1.0 / (n[0] + 0.05)
		var a: Array = samples[n[1]][1]
		if out.is_empty():
			out.resize(a.size())
			out.fill(0.0)
		for j in a.size():
			out[j] += a[j] * w
		total += w
	for j in out.size():
		out[j] /= total
	return out
