class_name FreeLearner
extends Learner
## The robot in game 15 ("Free play"): the same nearest-neighbour learning as world 2, for any of the game's
## pictures, from every set. Each set has its own clues (a bug's wings, a toy's wheels), which can't be compared
## across sets, so this robot looks at what every picture has: its colour, and what family it belongs to (fruit,
## bugs, pets, vehicles, ...). Like world 3's robot with learn_clues, it works out from the kids' examples which of
## those matter: if both baskets hold animals but in different colours, colour counts; if the colours are mixed
## but the families aren't, the family counts.

const COLOUR_BASE := 0.6
const FAMILY_BASE := 1.0


## Every family, in a fixed order: "fruit" (the Items pictures), then the Things sets.
static func families() -> Array:
	var out := ["fruit"]
	for s in Things.SETS.keys():
		out.append(s)
	return out


static func family(item: Dictionary) -> String:
	var k: String = item["kind"]
	return Things.KINDS[k]["set"] if Things.has(k) else "fruit"


static func features(item: Dictionary) -> PackedFloat32Array:
	var c: Color = item["colour"]
	var out := PackedFloat32Array([c.r, c.g, c.b])
	var fam := family(item)
	for f in families():
		out.append(1.0 if f == fam else 0.0)
	return out


func add(item: Dictionary, label: bool, seat := -1) -> void:
	var e := {"item": item, "label": label, "features": features(item)}
	if seat >= 0:
		e["seat"] = seat
	examples.append(e)


func predict(item: Dictionary) -> Dictionary:
	var f := features(item)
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


## How much colour and family count: learned from the examples (a feature that differs between the baskets, and
## is alike inside each, counts more), like Learner.clue_weights with learn_clues on.
func clue_weights() -> Array:
	var n := 3 + families().size()
	var base := []
	for i in n:
		base.append(COLOUR_BASE if i < 3 else FAMILY_BASE)
	if count(true) == 0 or count(false) == 0:
		return base
	var w := []
	for i in n:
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
		w.append(float(base[i]) * absf(yes_mean - no_mean) / (spread + 0.08))
	return w
