class_name ClueLearner
extends Learner
## The robot in world 3 ("Find the clues"): the same nearest-neighbour learning, but it only looks at the clues
## that are switched on. With no clue on, every bug looks the same to it, so it says the same for all of them.
## World 3 plays with the bug pieces (Things, set "bugs"), whose features are r, g, b, size, then the set's clues:
## spots, stripes, wings, legs, shell.

const CLUES := ["colour", "spots", "stripes", "wings", "legs", "shell"]
## Which features (Things.features) each switch covers.
const CLUE_FEATURES := {"colour": [0, 1, 2], "spots": [4], "stripes": [5], "wings": [6], "legs": [7], "shell": [8]}
## How much each clue counts when on. Colour is strong on purpose: in world 3's rounds colour misleads, and with
## this weight it misleads even with every other clue on, so kids have to switch it off (checked for every mix of
## switches in each round).
const CLUE_WEIGHT := {"colour": 5.0, "spots": 2.0, "stripes": 2.0, "wings": 2.0, "legs": 2.0, "shell": 2.0}

var on := {}   # clue -> true when switched on
var weight := CLUE_WEIGHT.duplicate()


func clue_weights() -> Array:
	var w := []
	w.resize(9)
	w.fill(0.0)
	for c in CLUES:
		if on.get(c, false):
			for i in CLUE_FEATURES[c]:
				w[i] = weight[c]
	return w
