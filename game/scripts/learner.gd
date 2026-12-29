class_name Learner
extends RefCounted
## The robot's "brain": it remembers the examples the kids show it, and decides a new card by finding the
## remembered example that looks most alike (nearest neighbour). It really learns from what kids teach it:
## if they put a ball in the apple basket, it will think balls are apples.

## How much each clue matters: colour r, g, b, roundness, stem, leaf, size, pattern, redness.
## Redness counts only when the robot learns which clues matter (learn_clues), so levels 1 and 2 are unchanged.
const WEIGHTS := [0.6, 0.6, 0.6, 1.6, 1.0, 0.6, 0.8, 1.0, 0.0]
## The starting weights when learn_clues is on.
const CLUE_BASE := [0.6, 0.6, 0.6, 1.6, 1.0, 0.6, 0.8, 1.0, 1.0]

var examples: Array[Dictionary] = []   # {item, label, features}
## When on, the robot works out from its own examples which clues matter: a clue that is very different between
## the yes and the no examples (and alike within each) counts more. Level 3 uses this, so the robot can learn
## whatever rule the kids pick: red things, round things or things with a leaf.
var learn_clues := false


func clear() -> void:
	examples.clear()


## `seat`: the seat of the kid who taught it (Players; -1 for none), so the robot's memory can show whose it is.
func add(item: Dictionary, label: bool, seat := -1) -> void:
	var e := {"item": item, "label": label, "features": Items.features(item)}
	if seat >= 0:
		e["seat"] = seat
	examples.append(e)


func count(label: bool) -> int:
	var n := 0
	for e in examples:
		if e["label"] == label:
			n += 1
	return n


## Forget examples of this kind that were taught with the wrong answer. Returns how many were forgotten.
func forget_wrong(kind: String, right_label: bool) -> int:
	var kept: Array[Dictionary] = []
	for e in examples:
		if not (e["item"]["kind"] == kind and e["label"] != right_label):
			kept.append(e)
	var forgotten := examples.size() - kept.size()
	examples = kept
	return forgotten


## The decision for a new item: {label, index of the example it matched, distance}. With no examples, guesses "apple".
func predict(item: Dictionary) -> Dictionary:
	var f := Items.features(item)
	var w := clue_weights()
	var best := -1
	var best_d := INF
	for i in examples.size():
		var d := distance(f, examples[i]["features"], w)
		if d < best_d:
			best_d = d
			best = i
	if best < 0:
		return {"label": true, "index": -1, "distance": INF}
	return {"label": examples[best]["label"], "index": best, "distance": best_d}


## How much each clue counts right now: fixed, or learned from the examples when learn_clues is on.
func clue_weights() -> Array:
	if not learn_clues or count(true) == 0 or count(false) == 0:
		return WEIGHTS
	var w := []
	for i in CLUE_BASE.size():
		var yes_sum := 0.0
		var no_sum := 0.0
		for e in examples:
			if e["label"]:
				yes_sum += e["features"][i]
			else:
				no_sum += e["features"][i]
		var yes_mean := yes_sum / count(true)
		var no_mean := no_sum / count(false)
		var spread := 0.0
		for e in examples:
			spread += absf(e["features"][i] - (yes_mean if e["label"] else no_mean))
		spread /= examples.size()
		w.append(float(CLUE_BASE[i]) * absf(yes_mean - no_mean) / (spread + 0.08))
	return w


static func distance(a: PackedFloat32Array, b: PackedFloat32Array, w: Array = WEIGHTS) -> float:
	var s := 0.0
	for i in a.size():
		var d: float = (a[i] - b[i]) * float(w[i])
		s += d * d
	return sqrt(s)
