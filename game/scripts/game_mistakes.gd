extends "res://scripts/play_level.gd"
## Game 10: "Spot the mistakes" (AI can be wrong; people are in charge).
## Theme: a pet show. Pets walk slowly round the table in a parade, and the robot in the middle puts a picture tag on
## each one (its guess). Kids check its work by tapping pets.
##
## Level 1: the robot has made 3 mistakes. Tap a pet with a wrong tag: the robot says oops and fixes it. Tap a right
##          one and it gets a tick. Find all three.
## Level 2: why does it go wrong? The robot tags pets by the most alike photo in its memory (the photos round it). One
##          of its photos has the wrong label (a cat called a bunny), so every cat gets a bunny tag. Tapping a wrong
##          pet shows a line to the photo the robot used. Tap a photo's label to change it: fix the example, and the
##          robot gets every pet right.
## Level 3: the robot asks. It only knows furry pets. When a pet is not like anything it knows, it puts a "?" on it,
##          and the parade waits. Tap the pet and choose the right picture: the robot keeps it as a new photo, so the
##          next pet like it gets the right tag. People are in charge.
##
## Every level is new each time (the user, 23 Dec 2026: "make each level randomize for their challanges and increase
## their difficulty by level"): it picks 6 of the 12 pets and makes its parade and mistakes at random (make_level).
## Level 1 has 3 obvious mistakes (pets that look nothing alike), level 2's wrong photo mixes up the two most alike
## pets on show (a hamster called a mouse), and level 3's robot knows a few pets and must ask about all the others.
## `fixed = true` plays the old hand-made levels below (LEVELS), as the first check does.

const FIXED_PETS: Array[String] = ["dog", "cat", "bunny", "goldfish", "bird", "turtle"]
const SHOW := 6                     # pets on show in a level (and picture choices: three each side of the tag)
const APART := 0.05                 # random levels: the pets on show differ in their clues at least this much
const ALIKE := 0.6                  # level 2: the mixed-up pair is at most this far apart (they look alike)
const FAR := 1.3                    # level 1: a wrong tag this far from the pet is obvious (fur vs fins, feathers, shell)
const PARADE_R := 385.0
const PET_R := 50.0
const TAG_R := 300.0
const TAG_SIZE := 26.0
const MEM_R := 165.0
const MEM_SIZE := 32.0
const MEM_TAG_R := 224.0
const MEM_TAG_SIZE := 20.0
const PICK_STEP := 58.0               # px between picture choices
const PICK_SIZE := 25.0
const SPIN := 0.04                  # radians a second: a slow, calm walk
const UNSURE := 0.6                 # further than this from every photo: the robot asks
const SETTLE := 1.2                 # seconds all right before the level is won

const LEVELS := {
	1: {"parade": ["dog", "cat", "bunny", "bird", "dog", "goldfish", "cat", "turtle"],
		"wrong": {1: "dog", 4: "bunny", 7: "goldfish"}},
	2: {"parade": ["dog", "cat", "bird", "cat", "bunny", "goldfish", "cat", "turtle"],
		"memory": [["dog", "dog"], ["cat", "bunny"], ["bunny", "bunny"], ["bird", "bird"], ["goldfish", "goldfish"],
			["turtle", "turtle"]]},
	3: {"parade": ["dog", "goldfish", "cat", "bird", "bunny", "turtle", "goldfish", "bird"],
		"memory": [["dog", "dog"], ["cat", "cat"], ["bunny", "bunny"]]},
}

const TEXT := {
	"en": {"learned": "Robots make mistakes. People check, and people are in charge."},
	"ms": {"learned": "Robot boleh tersilap. Manusia menyemak, dan manusia yang mengawal."},
	"zh": {"learned": "机器人会犯错。人来检查，人来做主。"},
}

## The pets on show this level, also the picture choices. A var, but named like the old const it replaced.
var PETS: Array[String] = FIXED_PETS.duplicate()
var fixed := false                  # true: the old hand-made levels (LEVELS) instead of new random ones
var parade: Array[String] = []      # the true kind of each pet
var tags: Array[String] = []        # the robot's tag on each pet ("?" when it asks)
var used: Array[int] = []           # level 2–3: the memory photo each tag came from (-1 none)
var memory: Array = []              # [kind in the photo, its label]
var turn := 0.0                     # how far the parade has walked
var found := 0                      # level 1: mistakes found
var to_find := 0
var marks := {}                     # pet index -> {"kind": tick / fixed / spotted, "at": time}
var picking := -1                   # level 3: the pet whose picture choices are open
var all_right_for := 0.0


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	var spec: Dictionary = LEVELS[n] if fixed else make_level(n)
	PETS.assign(spec.get("pets", FIXED_PETS))
	parade.assign(spec["parade"])
	memory = []
	for m in spec.get("memory", []):
		memory.append(m.duplicate())
	marks.clear()
	picking = -1
	found = 0
	all_right_for = 0.0
	tags.clear()
	used.clear()
	if n == 1:
		for i in parade.size():
			tags.append(spec["wrong"].get(i, parade[i]))
			used.append(-1)
		to_find = spec["wrong"].size()
	else:
		retag()


# ---------------------------------------------------------------- the robot's guesses

func clues(kind: String) -> Array:
	return Things.KINDS[kind]["clues"]


func distance(a: String, b: String) -> float:
	var x := clues(a)
	var y := clues(b)
	var d := 0.0
	for i in x.size():
		d += (float(x[i]) - float(y[i])) ** 2
	return sqrt(d)


## Levels 2 and 3: each pet gets the label of the most alike photo in memory, or "?" if none is close.
func retag() -> void:
	tags.clear()
	used.clear()
	for i in parade.size():
		var best := photo_for(parade[i], memory, level_no >= 3)
		tags.append(memory[best][1] if best >= 0 else "?")
		used.append(best)


## The memory photo the robot uses for a pet of `kind`: the most alike one, or -1 when it asks (`ask`, level 3)
## because no photo is close.
func photo_for(kind: String, mem: Array, ask: bool) -> int:
	var best := -1
	var best_d := INF
	for m in mem.size():
		var d := distance(kind, mem[m][0])
		if d <= best_d:          # the newest photo wins a tie: a kid can correct an earlier answer
			best_d = d
			best = m
	if best >= 0 and ask and best_d > UNSURE:
		return -1
	return best


# ---------------------------------------------------------------- new levels each time

## A new random level `n`, like an entry of LEVELS plus "pets". Tries until one fits the level's rules.
func make_level(n: int) -> Dictionary:
	for attempt in 500:
		var spec := _try_level(n)
		if not spec.is_empty():
			return spec
	var old: Dictionary = LEVELS[n].duplicate(true)   # not expected: the rules are easy to meet
	old["pets"] = FIXED_PETS
	return old


## SHOW pets at random from the whole pets set, each one's clues different enough from the others' (bird and parrot
## have the same clues, so they are never on show together).
func pick_pets() -> Array[String]:
	var all := Things.kinds("pets")
	all.shuffle()
	var out: Array[String] = []
	for k in all:
		if out.size() == SHOW:
			break
		if out.all(func(o): return distance(k, o) >= APART):
			out.append(k)
	return out


func _try_level(n: int) -> Dictionary:
	var pets := pick_pets()
	if pets.size() < SHOW:
		return {}
	var parade_out: Array[String] = []
	match n:
		1:
			# Every pet on show walks, two of them twice. Three tags are wrong, each one a pet that looks nothing alike.
			parade_out.assign(pets)
			for k in 2:
				parade_out.append(pets[randi() % pets.size()])
			parade_out.shuffle()
			var order := range(parade_out.size())
			order.shuffle()
			var wrong := {}
			for i in order:
				if wrong.size() == 3:
					break
				var far := pets.filter(func(k): return distance(parade_out[i], k) >= FAR)
				if not far.is_empty():
					wrong[i] = far[randi() % far.size()]
			if wrong.size() < 3:
				return {}
			return {"pets": pets, "parade": parade_out, "wrong": wrong}
		2:
			# The two most alike pets on show: one photo of `a` is labelled `b`, so every `a` (three walk) gets a
			# `b` tag. One `b` walks too, tagged right, and each other pet once.
			var a := ""
			var b := ""
			var best_d := INF
			for x in pets:
				for y in pets:
					if x != y and distance(x, y) < best_d:
						best_d = distance(x, y)
						a = x
						b = y
			if best_d > ALIKE:
				return {}
			if randf() < 0.5:
				var t := a
				a = b
				b = t
			parade_out.assign([a, a, a, b])
			for k in pets:
				if k != a and k != b:
					parade_out.append(k)
			parade_out.shuffle()
			var mem := []
			for k in pets:
				mem.append([k, b if k == a else k])
			mem.shuffle()
			return {"pets": pets, "parade": parade_out, "memory": mem}
		_:
			# The robot knows 2 or 3 of the pets on show, and every other pet is far from all of them and from each
			# other, so it asks about each of those, even after a kid teaches it one (never a sure wrong guess).
			# Unknown pets walk, two of them twice: teach one, and the robot gets the other right by itself.
			var known: Array[String] = pets.slice(0, 2 + randi() % 2)
			var unknown: Array[String] = []
			for k in pets:
				if not k in known:
					unknown.append(k)
			for u in unknown:
				for k in pets:
					if k != u and distance(u, k) <= UNSURE:
						return {}
			parade_out.assign(pets)
			var twice := unknown.duplicate()
			twice.shuffle()
			parade_out.append(twice[0])
			parade_out.append(twice[1])
			parade_out.shuffle()
			var mem := []
			for k in known:
				mem.append([k, k])
			return {"pets": pets, "parade": parade_out, "memory": mem}


func mistakes() -> int:
	var n := 0
	for i in parade.size():
		if tags[i] != parade[i]:
			n += 1
	return n


# ---------------------------------------------------------------- places

func pet_angle(i: int) -> float:
	return turn + i * TAU / parade.size()


func pet_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(pet_angle(i)) * PARADE_R


func tag_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(pet_angle(i)) * TAG_R


func mem_pos(m: int) -> Vector2:
	return CENTRE + Vector2.from_angle(-PI / 2 + (m + 0.5) * TAU / maxi(memory.size(), 6)) * MEM_R


func mem_tag_pos(m: int) -> Vector2:
	return CENTRE + Vector2.from_angle(-PI / 2 + (m + 0.5) * TAU / maxi(memory.size(), 6)) * MEM_TAG_R


## The picture choices for an open tag: three on each side of it, along the ring of tags.
func pick_pos(k: int) -> Vector2:
	var half := PETS.size() / 2
	var steps := k - half if k < half else k - half + 1     # -3, -2, -1, 1, 2, 3: the open tag stays clear
	var a := pet_angle(picking) + steps * PICK_STEP / TAG_R
	return CENTRE + Vector2.from_angle(a) * TAG_R


# ---------------------------------------------------------------- play

func _play_step(delta: float) -> void:
	if picking < 0 and not ("?" in tags):
		turn = fposmod(turn + SPIN * delta, TAU)
	if picking >= 0:
		robot.look_at_pos = tag_pos(picking)
	if level_no == 1:
		if found >= to_find:
			all_right_for += delta
	else:
		all_right_for = all_right_for + delta if mistakes() == 0 and picking < 0 else 0.0
	if all_right_for >= SETTLE:
		_level_won()


func _play_tap(p: Vector2) -> bool:
	if stage != "play":
		return false
	# Level 3: a picture choice is open.
	if picking >= 0:
		for k in PETS.size():
			if p.distance_to(pick_pos(k)) <= PICK_SIZE + 8.0:
				_teach(picking, PETS[k])
				return true
		picking = -1            # a tap anywhere else closes the choices
		return true
	# A memory photo's label (levels 2 and 3): change it.
	for m in memory.size():
		if p.distance_to(mem_tag_pos(m)) <= MEM_TAG_SIZE + 10.0:
			var k := PETS.find(memory[m][1])
			memory[m][1] = PETS[(k + 1) % PETS.size()]
			retag()
			Sfx.play("poke", 1.1)
			robot.look_at_pos = mem_pos(m)
			return true
	# A pet, or its tag.
	for i in parade.size():
		if p.distance_to(pet_pos(i)) <= PET_R + 8.0 or p.distance_to(tag_pos(i)) <= TAG_SIZE + 10.0:
			_check(i)
			return true
	return false


## A kid checks pet `i`.
func _check(i: int) -> void:
	robot.look_at_pos = pet_pos(i)
	if level_no == 3:
		picking = i
		Sfx.play("pop")
		return
	if tags[i] == parade[i]:
		marks[i] = {"kind": "tick", "at": time}
		Sfx.play("poke")
		return
	Sfx.play("oops")
	robot.set_mood("think", 0.9)
	if level_no == 1:
		tags[i] = parade[i]
		found += 1
		marks[i] = {"kind": "fixed", "at": time}
	else:
		marks[i] = {"kind": "spotted", "at": time}   # the line to the photo it used shows the reason


## Level 3: a kid tells the robot what pet `i` is. It keeps the pet as a photo (or fixes the photo it keeps).
func _teach(i: int, kind: String) -> void:
	picking = -1
	var m := -1
	for k in memory.size():
		if memory[k].size() > 2 and memory[k][2] == i:
			m = k
	if m < 0:
		memory.append([parade[i], kind, i])
		m = memory.size() - 1
	else:
		memory[m][1] = kind
	retag()
	Sfx.play("drop")
	robot.set_mood("happy", 0.6)
	robot.look_at_pos = mem_pos(m)


func _play_progress() -> bool:
	return found > 0 or not marks.is_empty()


# ---------------------------------------------------------------- drawing
# Theme (as its bubble on the start map: a cat wearing a bunny tag and the pink "!" of a mistake spotted, rim
# e27d8c): a pet show. The pets walk a sandy show ring with a pink-and-cream rope each side, bunting hangs round
# the edge, and the robot sits on a round judges' mat with its photos pinned round it like snapshots. Each level
# is a different show (LOOKS), all built round the show's pink. Only the parade moves, slowly, as before.

const ACCENT := Color("e27d8c")
const LOOKS := [
	{"ground": Color("f6efe2"), "path": Color("eadcc4"), "mat": Color("fbf5ea"), "flags": [Color("e27d8c"), Color("f7d46b"), Color("9cc9e8")]},
	{"ground": Color("e9f0df"), "path": Color("e7dcc5"), "mat": Color("f6f8ee"), "flags": [Color("e27d8c"), Color("fffaf2"), Color("8cc084")]},
	{"ground": Color("ece6f1"), "path": Color("e4dae3"), "mat": Color("f9f5fb"), "flags": [Color("e27d8c"), Color("b39ddb"), Color("fffaf2")]},
]
const MAT_R := 252.0
const FLAGS := 40

var _pics := {}   # kind -> a still picture of it (Things.make tints at random, so make each one once)


func _look() -> Dictionary:
	return LOOKS[clampi(level_no - 1, 0, LOOKS.size() - 1)]


func _pic(kind: String) -> Dictionary:
	if not _pics.has(kind):
		_pics[kind] = {"kind": kind, "apple": false, "colour": Things.KINDS[kind]["colour"], "size": 1.0}
	return _pics[kind]


func _draw() -> void:
	var lk := _look()
	draw_table(lk["ground"])
	# Bunting round the edge: small soft flags hanging inwards from a string.
	var flags: Array = lk["flags"]
	draw_arc(CENTRE, 494.0, 0, TAU, 160, Color("c9b8a4"), 2.0)
	for k in FLAGS:
		var a := (k + 0.5) * TAU / FLAGS
		var d := Vector2.from_angle(a)
		var t := d.orthogonal()
		var tri := PackedVector2Array([CENTRE + d * 494.0 + t * 13.0, CENTRE + d * 494.0 - t * 13.0, CENTRE + d * 470.0])
		Things._soft_poly(self, tri, 2.5, flags[k % flags.size()])
	# The show ring: a soft shadow, the sandy path with paw prints, and a pink-and-cream rope on each side.
	draw_arc(CENTRE, PARADE_R, 0, TAU, 160, Color(0, 0, 0, 0.04), 122.0)
	draw_arc(CENTRE, PARADE_R, 0, TAU, 160, lk["path"], 112.0)
	for k in 24:
		var a := k * TAU / 24.0 + TAU / 48.0
		var p := CENTRE + Vector2.from_angle(a) * (PARADE_R + (14.0 if k % 2 == 0 else -14.0))
		draw_circle(p, 5.0, lk["path"].darkened(0.08))
		for t in 3:
			draw_circle(p + Vector2.from_angle(a + PI / 2 + (t - 1) * 0.7) * 8.0, 2.2, lk["path"].darkened(0.08))
	for side in [-1.0, 1.0]:
		var rr: float = PARADE_R + side * 58.0
		for k in 72:
			var a := k * TAU / 72.0
			draw_arc(CENTRE, rr, a, a + TAU / 72.0 + 0.004, 4, ACCENT if k % 2 == 0 else Color("fbf3e4"), 5.0)
	# The judges' mat round the robot, with a stitched edge.
	draw_circle(CENTRE + Vector2(0, 4), MAT_R, Color(0, 0, 0, 0.04))
	draw_circle(CENTRE, MAT_R, lk["mat"])
	for k in 60:
		var a := k * TAU / 60.0
		draw_arc(CENTRE, MAT_R - 12.0, a, a + TAU / 120.0, 4, Color(ACCENT, 0.45), 2.5)
	# The robot's memory photos (snapshots pinned round it) and their labels.
	for m in memory.size():
		var mp := mem_pos(m)
		var mt := mem_tag_pos(m)
		draw_line(mp, mt, Color("c9b8a4"), 2.0)
		_draw_photo(mp, MEM_SIZE)
		Items.draw(self, _pic(memory[m][0]), mp + Vector2(0, 0), MEM_SIZE * 0.74)
		_draw_tag(mt, MEM_TAG_SIZE, memory[m][1], memory[m][1] != memory[m][0] and level_no == 2 and _spotted_uses(m))
	# Spotted mistakes (level 2): a line from the pet's tag to the photo the robot used.
	for i in marks:
		if marks[i]["kind"] == "spotted" and tags[i] != parade[i] and used[i] >= 0:
			_draw_dashed(tag_pos(i), mem_tag_pos(used[i]), ACCENT)
	# The parade.
	for i in parade.size():
		var pp := pet_pos(i)
		draw_circle(pp + Vector2(0, 4), PET_R + 1.0, Color(0, 0, 0, 0.07))
		_draw_disc(pp, PET_R, Color("fffaf2"), Color("d9c6aa"))
		draw_arc(pp, PET_R - 9.0, PI * 1.1, PI * 1.4, 8, Color(1, 1, 1, 0.9), 4.0)
		Items.draw(self, _pic(parade[i]), pp + Vector2(0, 3), PET_R * 0.8)
		draw_line(pp + (CENTRE - pp).normalized() * PET_R, tag_pos(i) - (tag_pos(i) - CENTRE).normalized() * -TAG_SIZE, Color("c9b8a4"), 2.0)
		_draw_tag(tag_pos(i), TAG_SIZE, tags[i], false)
		_draw_mark(i)
	if picking >= 0:
		draw_circle(tag_pos(picking), TAG_SIZE + 8.0, Color(Robot.SUN, 0.6))
		for k in PETS.size():
			var cp := pick_pos(k)
			draw_circle(cp + Vector2(0, 3), PICK_SIZE + 1.0, Color(0, 0, 0, 0.08))
			_draw_disc(cp, PICK_SIZE, Color("fffaf2"), Color("6b5a50"))
			Items.draw(self, _pic(PETS[k]), cp + Vector2(0, 2), PICK_SIZE * 0.78)
	# Level 1: one little rosette for each mistake to find, both sides of the robot.
	if level_no == 1:
		for side in [0.0, PI]:
			for k in to_find:
				var a: float = side + (k - (to_find - 1) / 2.0) * 0.16
				var p: Vector2 = CENTRE + Vector2.from_angle(a) * 132.0
				if k < found:
					for j in 6:
						draw_circle(p + Vector2.from_angle(j * TAU / 6.0) * 6.0, 5.0, Robot.SUN.darkened(0.06))
					draw_circle(p, 6.5, Robot.SUN)
					draw_circle(p + Vector2(-2, -2), 2.0, Color(1, 1, 1, 0.7))
				else:
					draw_circle(p, 9.0, Color("e6dccc"))
	draw_level_dots()
	draw_ripples()


## A snapshot pinned on the mat: a white rounded frame with a soft shadow and a pink pin.
func _draw_photo(p: Vector2, r: float) -> void:
	var h := r + 4.0
	var frame := PackedVector2Array([p + Vector2(-h, -h), p + Vector2(h, -h), p + Vector2(h, h), p + Vector2(-h, h)])
	var shadow := PackedVector2Array()
	for q in frame:
		shadow.append(q + Vector2(0, 4))
	Things._soft_poly(self, shadow, 8.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(self, frame, 8.0, Color("fffaf2"))
	var inner := PackedVector2Array([p + Vector2(-h + 6, -h + 6), p + Vector2(h - 6, -h + 6), p + Vector2(h - 6, h - 6),
		p + Vector2(-h + 6, h - 6)])
	Things._soft_poly(self, inner, 5.0, Color("f3ebde"))


func _spotted_uses(m: int) -> bool:
	for i in marks:
		if marks[i]["kind"] == "spotted" and used[i] == m and tags[i] != parade[i]:
			return true
	return false


func _draw_disc(p: Vector2, r: float, fill: Color, edge: Color) -> void:
	draw_circle(p, r, fill)
	draw_arc(p, r, 0, TAU, 32, edge, 2.5)


## A label: a small round tag with a picture, or a "?" when the robot asks.
func _draw_tag(p: Vector2, r: float, kind: String, glow: bool) -> void:
	if glow:
		draw_circle(p, r + 7.0, Color(ACCENT, 0.45))
	draw_circle(p + Vector2(0, 2.5), r + 1.0, Color(0, 0, 0, 0.07))
	if kind == "?":
		_draw_disc(p, r, Color(Robot.SUN, 0.9), Color("c9a24a"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-r, r * 0.38), "?", HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, int(r * 1.1), Robot.SCREEN)
		return
	_draw_disc(p, r, Color("fbf3e4"), Color("b8946a"))
	draw_circle(p + Vector2(0, -r + 4.0), 3.0, Color("b8946a"))   # the string hole
	Items.draw(self, _pic(kind), p + Vector2(0, 2), r * 0.72)


func _draw_mark(i: int) -> void:
	if not marks.has(i):
		return
	var m: Dictionary = marks[i]
	var p := tag_pos(i) + Vector2.from_angle(pet_angle(i) + PI / 2) * (TAG_SIZE + 14.0)
	match m["kind"]:
		"tick":
			var fade := clampf(1.6 - (time - m["at"]), 0.0, 1.0)
			if fade > 0.0:
				draw_polyline(PackedVector2Array([p + Vector2(-8, 0), p + Vector2(-2, 7), p + Vector2(9, -8)]), Color("6fa866", fade), 4.0)
		"fixed":
			draw_arc(tag_pos(i), TAG_SIZE + 5.0, 0, TAU, 32, Color("6fa866"), 3.0)
		"spotted":
			if tags[i] != parade[i]:
				draw_circle(p + Vector2(0, 2), 12.0, Color(0, 0, 0, 0.07))
				draw_circle(p, 11.0, ACCENT)
				draw_line(p + Vector2(0, -6), p + Vector2(0, 2), Color.WHITE, 3.0)
				draw_circle(p + Vector2(0, 6), 1.8, Color.WHITE)


func _draw_dashed(a: Vector2, b: Vector2, c: Color) -> void:
	var n := int(a.distance_to(b) / 12.0)
	for k in n:
		if k % 2 == 0:
			draw_line(a.lerp(b, float(k) / n), a.lerp(b, float(k + 1) / n), c, 3.0)
