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
## pets on show (a hamster called a mouse), and level 3's robot knows a few pets and must ask about all the others
## (in the top stage, stage 4 again and again, it knows only 1 or 2, so the kids teach it 4 or 5).
## `fixed = true` plays the old hand-made levels below (LEVELS), as the first check does.
##
## 2 to 4 players (docs/PLAYERS-PLAN.md): the pets are dealt out round the kids instead of walking. Each kid gets
## their own pets in their own slice, upright for them, the ones with wrong tags (or a "?") dealt first, so the
## mistakes are spread round the table. Level 3: each kid can have their own picture choices open, kept inside their
## slice. The robot's memory photos stay shared in the middle, each upright for the nearest edge. With 1 player
## nothing changes.
##
## Team play, 2 to 4 players (the user, 24 Dec 2026: "doesn't feel like teamwork"; they chose "both": pass to each
## other, and everyone has a part). Each kid's corner is the same: their pets either side of a small label tray right
## at their seat. The picture labels a kid needs are in a friend's tray, so they get carried round (or put down in
## the middle, where they stay, for the friend to bring over):
##   level 1: tap your pets to check them; a wrong tag needs the right label, from the next kid's tray;
##   level 2: tap your pets; the wrong photo in the middle needs its right label (from a kid with none of those pets);
##            the robot learns again only when every kid has checked all their pets;
##   level 3: a pet with a "?" needs its label, from a friend who has no pet like it (tapping it makes that label
##            glow, steady, in the friend's tray).
## Each kid's light (Players.draw_part_lights) turns on when all their pets are checked (and right, in levels 1 and
## 3); the level ends only when every light is on, so nobody is left out and one kid can't finish it alone.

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
# Team play (2 to 4 players).
const PET_FIRST := 0.36             # radians from the kid's seat (their tray) to their nearest pet, either side
const PET_STEP := 0.33              # radians between a kid's pets on the same side
const TRAY_HALF := 72.0             # a kid's label tray: half its length along the ring...
const TRAY_DEPTH := 42.0            # ...and half its depth
const LABEL_SCALE := 0.5            # a label is a Card at half size (60 px)
const LABEL_STEP := 64.0            # px between labels in a tray
const LABEL_R := 32.0               # a label's half size, for keeping resting ones clear of things
const LABEL_GRAB := 52.0            # a finger picks a label up this close to it (so taps on a pet beside it don't)
const LABEL_NEAR := 60.0            # a label let go this close to a pet, its tag (or a photo's label) is given to it
const HOME_NEAR := 44.0             # let go this close to its tray place, it goes home
const REST_OUT := 455.0             # resting labels stay inside the bunting
const RESTING_MAX := 6
const LIGHT_AT := 300.0             # each kid's light, in front of their tray
const WANT_SHOW := 4.0              # seconds the label a kid asked for glows in a friend's tray (steady, then fades)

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
var picks := {}                     # level 3: seat -> the pet whose picture choices that kid has open
## Level 3, 1 player: the pet whose picture choices are open (-1 none). With more players, see `picks`.
var picking: int:
	get:
		return picks.get(0, -1)
	set(v):
		if v < 0:
			picks.erase(0)
		else:
			picks[0] = v
var slots: Array[float] = []        # 2 to 4 players: each pet's place (angle) round the table; empty: they walk
var all_right_for := 0.0
# Team play (2 to 4 players).
var labels: Array[Card] = []        # every picture label on the table (in a tray, held or resting)
var label_home := {}                # label -> its place in its tray
var resting: Array[Card] = []       # labels let go on open table: they stay, for anyone to carry on (RESTING_MAX)
var checked := {}                   # pet index -> true: its kid has checked it (tapped it, or given it its label)
var wants := {}                     # kind -> when a kid asked for that label (it glows a while)
var relearn := false                # level 2: a photo's label was fixed; the robot learns once every light is on
var _pet_seats: Array[int] = []     # 2 to 4 players: each pet's kid, worked out once per deal (see seat_of_pet)
var _mixed_photo := ""              # level 2: the pet in the photo that had the wrong label (for the robot's thought)


func level_count() -> int:
	return 3


func _start_level(n: int) -> void:
	stage = "play"
	phase_time = 0.0
	var spec: Dictionary = LEVELS[n] if fixed else make_level(n)
	PETS.assign(spec.get("pets", FIXED_PETS))
	parade.assign(spec["parade"])
	memory = []
	_mixed_photo = ""
	for m in spec.get("memory", []):
		memory.append(m.duplicate())
		if m[0] != m[1]:
			_mixed_photo = m[0]
	marks.clear()
	picks.clear()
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
	_deal()


## 2 to 4 players: the pets are dealt round the kids, the mistakes first, so each kid gets some to check.
func _deal() -> void:
	_clear_labels()
	slots.clear()
	if Players.count < 2:
		return
	var order: Array[int] = []
	var rest: Array[int] = []
	for i in parade.size():
		if tags[i] != parade[i]:
			order.append(i)
		else:
			rest.append(i)
	order.shuffle()
	rest.shuffle()
	order.append_array(rest)
	var per := []
	for s in Players.count:
		per.append([])
	for k in order.size():
		per[k % Players.count].append(order[k])
	slots.resize(parade.size())
	for s in Players.count:
		for j in per[s].size():
			slots[per[s][j]] = Players.seats[s] + pet_offset(j)
	_pet_seats.clear()
	_deal_labels()


## Team play: where a kid's j-th pet sits, from their seat (the tray): one each side in turn, the same for every kid.
static func pet_offset(j: int) -> float:
	var a := PET_FIRST + (j / 2) * PET_STEP
	return a if j % 2 == 0 else -a


## Team play: kid s's label tray, right at their seat on the show ring.
func tray_pos(s: int) -> Vector2:
	return CENTRE + Vector2.from_angle(Players.seats[s]) * PARADE_R


## Team play: place k of the cnt labels in kid s's tray.
func label_home_pos(s: int, k: int, cnt: int) -> Vector2:
	return tray_pos(s) + Vector2.from_angle(Players.seats[s] + PI / 2.0) * (k - (cnt - 1) / 2.0) * LABEL_STEP


## Team play: the labels this level needs, each in a friend's tray (see the top of the file).
func _deal_labels() -> void:
	var n := Players.count
	var want := []   # [kind, seat]
	match level_no:
		1:
			for i in parade.size():
				if tags[i] != parade[i]:
					want.append([parade[i], _friend_for(i, n)])
		2:
			for m in memory.size():
				if memory[m][0] != memory[m][1]:
					want.append([memory[m][0], _holder_for(memory[m][0], {})])
		_:
			var load := {}
			var kinds: Array[String] = []
			for i in parade.size():
				if tags[i] == "?" and not parade[i] in kinds:
					kinds.append(parade[i])
			for k in kinds:
				var s := _holder_for(k, load)
				load[s] = load.get(s, 0) + 1
				want.append([k, s])
	for s in n:
		var mine := want.filter(func(w): return w[1] == s)
		for k in mine.size():
			var at := label_home_pos(s, k, mine.size())
			var c := _new_card(_pic(mine[k][0]).duplicate(), at)
			c.scale = Vector2.ONE * LABEL_SCALE
			c.target_scale = LABEL_SCALE
			c.state = "home"
			label_home[c] = at
			labels.append(c)


## Level 1: who holds the right label for pet i: the next kid round the table who has no wrongly tagged pet of the
## same kind (else they could fix their own with it, and nothing needs passing); the next kid if every one has.
func _friend_for(i: int, n: int) -> int:
	var own := seat_of_pet(i)
	for step in range(1, n):
		var t := (own + step) % n
		var has_same := false
		for j in parade.size():
			if parade[j] == parade[i] and tags[j] != parade[j] and seat_of_pet(j) == t:
				has_same = true
		if not has_same:
			return t
	return (own + 1) % n


## Team play: which kid holds the label for `kind`: one with no pet like it (and room in their tray: 2 labels),
## the emptiest tray first; if every kid has one, the emptiest tray.
func _holder_for(kind: String, load: Dictionary) -> int:
	var owners := []
	for i in parade.size():
		if parade[i] == kind:
			owners.append(seat_of_pet(i))
	var order := range(Players.count)
	order.shuffle()
	var best := -1
	for s in order:
		if s in owners or load.get(s, 0) >= 2:
			continue
		if best < 0 or load.get(s, 0) < load.get(best, 0):
			best = s
	if best < 0:
		for s in order:
			if load.get(s, 0) < 2 and (best < 0 or load.get(s, 0) < load.get(best, 0)):
				best = s
	return maxi(best, 0)


func _clear_labels() -> void:
	for c in labels:
		if is_instance_valid(c):
			c.queue_free()
	labels.clear()
	label_home.clear()
	resting.clear()
	checked.clear()
	wants.clear()
	relearn = false


## Which kid pet i belongs to. Dealt pets stay put, so it is worked out once per deal (the lights ask every frame).
func seat_of_pet(i: int) -> int:
	if not multi():
		return 0
	if _pet_seats.size() != parade.size():
		_pet_seats.clear()
		for k in parade.size():
			_pet_seats.append(seat_at(pet_pos(k)))
	return _pet_seats[i]


func multi() -> bool:
	return not slots.is_empty()


## Which kid a pet (or a spot) belongs to: the slice it's in (always seat 0 with 1 player).
func seat_at(p: Vector2) -> int:
	return Players.seat_of(p) if multi() else 0


## Upright for the kid whose slice p is in (0 with 1 player: as drawn before).
func up_at(p: Vector2) -> float:
	return Players.facing(Players.seat_of(p)) if multi() else 0.0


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
			# The top stage (stage 4, again and again): it knows only 1 or 2, so there are more pets to teach it.
			var known: Array[String] = pets.slice(0, (1 if top else 2) + randi() % 2)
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
	if multi():
		return slots[i]
	return turn + i * TAU / parade.size()


func pet_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(pet_angle(i)) * PARADE_R


func tag_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(pet_angle(i)) * TAG_R


func mem_pos(m: int) -> Vector2:
	return CENTRE + Vector2.from_angle(mem_angle(m)) * MEM_R


func mem_tag_pos(m: int) -> Vector2:
	return CENTRE + Vector2.from_angle(mem_angle(m)) * MEM_TAG_R


## Where photo m is pinned round the robot. Team play: photos take the 6 places in the order 0, 3, 1, 4, 2, 5, so a
## few photos are spread evenly round the robot (and keep their places as new ones are added).
const MEM_ORDER := [0, 3, 1, 4, 2, 5]
func mem_angle(m: int) -> float:
	var n := maxi(memory.size(), 6)
	var slot: int = MEM_ORDER[m] if multi() and n == 6 else m
	return -PI / 2 + (slot + 0.5) * TAU / n


## The picture choices for an open tag (seat's kid): three on each side of it, along the ring of tags. With 2 to 4
## players they stay inside the kid's own slice.
func pick_pos(k: int, seat := 0) -> Vector2:
	var half := PETS.size() / 2
	var steps := k - half if k < half else k - half + 1     # -3, -2, -1, 1, 2, 3: the open tag stays clear
	var a0 := pet_angle(picks.get(seat, 0))
	if multi():
		var room := PI / Players.count - (half * PICK_STEP + PICK_SIZE) / TAG_R - 0.03
		var d := clampf(angle_difference(Players.seats[seat], a0), -maxf(room, 0.0), maxf(room, 0.0))
		a0 = Players.seats[seat] + d
	var a := a0 + steps * PICK_STEP / TAG_R
	return CENTRE + Vector2.from_angle(a) * TAG_R


# ---------------------------------------------------------------- play

func _play_step(delta: float) -> void:
	if picks.is_empty() and not ("?" in tags) and not multi():
		turn = fposmod(turn + SPIN * delta, TAU)
	if not picks.is_empty():
		robot.look_at_pos = tag_pos(picks.values()[-1])
	if multi():
		# Team play: the robot learns again (level 2), and the level ends, only once every kid's light is on.
		var lit := all_lit()
		if level_no == 2 and relearn and lit:
			relearn = false
			retag()
			robot.set_mood("happy", 0.8)
			Sfx.play("happy")
		all_right_for = all_right_for + delta if lit and mistakes() == 0 else 0.0
		if all_right_for >= SETTLE:
			_level_won()
		return
	if level_no == 1:
		if found >= to_find:
			all_right_for += delta
	else:
		all_right_for = all_right_for + delta if mistakes() == 0 and picks.is_empty() else 0.0
	if all_right_for >= SETTLE:
		_level_won()


func _play_tap(p: Vector2) -> bool:
	if stage != "play":
		return false
	# Level 3: this kid's picture choices are open.
	var seat := seat_at(p)
	if picks.has(seat):
		for k in PETS.size():
			if p.distance_to(pick_pos(k, seat)) <= PICK_SIZE + 8.0:
				_teach(picks[seat], PETS[k], seat)
				return true
		picks.erase(seat)       # a tap anywhere else (in this kid's slice) closes them
		return true
	# A memory photo's label (levels 2 and 3): change it.
	for m in memory.size():
		if p.distance_to(mem_tag_pos(m)) <= MEM_TAG_SIZE + 10.0:
			if multi():   # team play: a photo's label is fixed with a label card from a kid's tray
				Sfx.play("poke", 1.1)
				robot.look_at_pos = mem_pos(m)
				return true
			var k := PETS.find(memory[m][1])
			memory[m][1] = PETS[(k + 1) % PETS.size()]
			var before := mistakes()
			retag()
			if mistakes() < before:
				goal_reached()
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
	if multi():
		_check_team(i)
		return
	if level_no == 3:
		picks[seat_at(pet_pos(i))] = i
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
		goal_reached()   # a mistake found: the tutorial hand waits again
	else:
		marks[i] = {"kind": "spotted", "at": time}   # the line to the photo it used shows the reason


## Level 3: a kid tells the robot what pet `i` is. It keeps the pet as a photo (or fixes the photo it keeps).
func _teach(i: int, kind: String, seat := 0) -> void:
	picks.erase(seat)
	goal_reached()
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
	return found > 0 or not marks.is_empty() or not checked.is_empty()


## The names the robot's lines use (TalkLines slots): level 2, the pet in the photo and the wrong name on it.
func _talk_names() -> Dictionary:
	if level_no != 2 or top:
		return {}
	for m in memory:
		if m[0] != m[1]:
			return {"pet": m[0], "tag": m[1]}
	return {}


## What the robot learned, for its thought bubble (docs/ROBOT-TALK.md), from what the kids just did:
##   level 1: a pet the kids caught it out on, with its tag put right (a green ring) and a tick;
##   level 2: the photo that had the wrong label, with its right label now, and a tick;
##   level 3: a pet it asked about: its "?" tag, then the name the kids told it;
##   top stage: the pets on show, every one's tag right, round a tick.
## Small copies of the game's own pet, photo and tag pictures (made now, at the win, if they aren't yet: the bubble
## draws every frame) and a few lines.
func _talk_thought() -> Callable:
	var kind := ""
	if level_no == 1:
		var last := -INF
		for i in marks:   # the last mistake found
			if marks[i]["kind"] == "fixed" and marks[i]["at"] > last:
				last = marks[i]["at"]
				kind = parade[i]
	elif level_no == 2:
		kind = _mixed_photo
	else:
		for m in memory:   # the last pet the kids taught it
			if m.size() > 2:
				kind = m[1]
	if kind == "" and not parade.is_empty():
		kind = parade[0]
	var pics := []   # what the picture shows, each [key, half, painter] as for early_pics
	var show := top
	if show:
		for k in parade:
			if pics.size() < SHOW and not pics.any(func(p): return p[0] == _tag_key(k)):
				pics.append(_tag_pic(k, TAG_SIZE))
	elif level_no == 2:
		pics = [["mis photo %s" % kind, Vector2(MEM_SIZE + 5.0, MEM_SIZE + 9.0), _paint_photo.bind(kind)],
			_tag_pic(kind, MEM_TAG_SIZE)]
	else:
		pics = [["mis pet %s %.3f" % [kind, 0.0], Vector2(76, 76), _paint_pet.bind(kind, 0.0)], _tag_pic(kind, TAG_SIZE)]
		if level_no == 3:
			pics.append(_tag_pic("?", TAG_SIZE))
	early_pics(pics)
	var lv := level_no
	var green := Color("6fa866")
	return func(ci: CanvasItem, at: Vector2, r: float):
		var k := r / 62.4   # (the bubble's picture is about 125 across)
		if show:   # every pet named right, round a tick
			for j in pics.size():
				_thought_stamp(ci, pics[j], at + Vector2.from_angle(-PI / 2.0 + j * TAU / pics.size()) * 35.0 * k, 0.55 * k)
			_thought_tick(ci, at, 1.1 * k)
			return
		if lv == 3:   # the pet, and under it its "?" tag, then the right one
			var q := at + Vector2(-32, 22) * k
			var t := at + Vector2(32, 22) * k
			_thought_stamp(ci, pics[0], at + Vector2(0, -26) * k, 0.42 * k)
			ci.draw_line(q + Vector2(20, 0) * k, t - Vector2(27, 0) * k, Color("b8946a"), 3.0 * k)
			ci.draw_colored_polygon(PackedVector2Array([t - Vector2(21, 0) * k, t - Vector2(29, 6) * k,
				t - Vector2(29, -6) * k]), Color("b8946a"))
			_thought_stamp(ci, pics[2], q, 0.62 * k)
			ci.draw_arc(t, 19.0 * k, 0, TAU, 24, green, 3.0 * k)
			_thought_stamp(ci, pics[1], t, 0.62 * k)
			return
		# Levels 1 and 2: the pet (or photo) on the left, on a string to its tag (or label), put right, and a tick.
		var p := at + Vector2(-26, 6) * k
		var t := at + Vector2(28, -16) * k
		ci.draw_line(p, t, Color("c9b8a4"), 2.0 * k)
		_thought_stamp(ci, pics[0], p, (0.85 if lv == 2 else 0.52) * k)
		ci.draw_arc(t, 22.0 * k, 0, TAU, 24, green, 3.0 * k)
		_thought_stamp(ci, pics[1], t, (0.95 if lv == 2 else 0.72) * k)
		_thought_tick(ci, at + Vector2(30, 28) * k, k)


## A tag's picture ([key, half, painter], as _stamp_tag draws it), for the robot's thought bubble.
func _tag_pic(kind: String, r: float) -> Array:
	return [_tag_key(kind, r), Vector2.ONE * r * 1.45, _draw_tag.bind(Vector2.ZERO, r, kind, false)]


func _tag_key(kind: String, r := TAG_SIZE) -> String:
	return "mis tag %s %d %s" % [kind, r, false]


## One of the game's pictures ([key, half, painter]) drawn small in the robot's thought bubble.
func _thought_stamp(ci: CanvasItem, pic: Array, at: Vector2, size: float) -> void:
	Stamp.draw(ci, pic[0], pic[1], _stamp_paint.bind(pic[2]), at, 0.0, Color.WHITE, Vector2.ONE * size)


## A green tick (as on a pet checked right), `s` times its size on the table.
func _thought_tick(ci: CanvasItem, at: Vector2, s: float) -> void:
	ci.draw_polyline(PackedVector2Array([at + Vector2(-8, 0) * s, at + Vector2(-2, 7) * s, at + Vector2(9, -8) * s]),
		Color("6fa866"), 4.0 * s)


# ---------------------------------------------------------------- team play (2 to 4 players)

## A kid checks their pet `i`: a right tag gets a tick; a wrong one (or a "?") is spotted, and the label it needs
## glows in a friend's tray for a while.
func _check_team(i: int) -> void:
	if tags[i] == parade[i]:
		marks[i] = {"kind": "tick", "at": time}
		Sfx.play("poke")
		if not checked.has(i):
			checked[i] = true
			goal_reached()
		return
	Sfx.play("oops")
	robot.set_mood("think", 0.9)
	wants[parade[i]] = time
	if tags[i] != "?":
		marks[i] = {"kind": "spotted", "at": time}
		if not checked.has(i):
			checked[i] = true   # spotted: checked (level 1 still needs its label to be right)
			goal_reached()


## Kid s's part is done: all their pets checked, and (levels 1 and 3) every one right.
func part_done(s: int) -> bool:
	for i in parade.size():
		if seat_of_pet(i) != s:
			continue
		if not checked.has(i):
			return false
		if level_no != 2 and tags[i] != parade[i]:
			return false
	return true


func lights() -> Array:
	var out := []
	for s in Players.count:
		out.append(part_done(s))
	return out


func all_lit() -> bool:
	for s in Players.count:
		if not part_done(s):
			return false
	return true


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	if stage != "play":
		return out
	for c in labels:
		if is_instance_valid(c) and not c.tweened:
			out.append(c)
	return out


## Only a touch right on a label picks it up, so a tap on a pet beside a tray still checks the pet.
func _card_at(p: Vector2) -> Card:
	var c := super(p)
	if c != null and p.distance_to(c.position) > LABEL_GRAB:
		return null
	return c


## A label let go: on the pet (or photo) that needs it, it's given; by its tray place (or off the table) it goes
## home; anywhere else it stays where it was let go, for anyone to carry on.
func _drop(c: Card, _b: int) -> void:
	resting.erase(c)
	if not labels.has(c):
		return
	var p := c.target_pos
	var kind: String = c.item["kind"]
	if stage == "play" and level_no == 2:
		for m in memory.size():
			if p.distance_to(mem_tag_pos(m)) <= LABEL_NEAR and memory[m][0] == kind and memory[m][1] != kind:
				memory[m][1] = kind
				relearn = true
				_use_label(c, mem_tag_pos(m))
				goal_reached()
				robot.look_at_pos = mem_pos(m)
				robot.set_mood("happy" if all_lit() else "think", 0.8)
				return
	elif stage == "play":
		var i := _pet_near(p)
		if i >= 0 and parade[i] == kind and tags[i] != kind:
			if level_no == 1:
				tags[i] = kind
				found += 1
				marks[i] = {"kind": "fixed", "at": time}
			else:
				_teach_label(i, kind)
			checked[i] = true
			_use_label(c, tag_pos(i))
			goal_reached()
			robot.set_mood("happy", 0.6)
			return
	if p.distance_to(label_home[c]) <= HOME_NEAR or p.distance_to(CENTRE) > RIM_IN:
		_go_home(c)
		return
	_rest(c)


## The pet whose disc or tag is nearest `p` (within LABEL_NEAR), or -1.
func _pet_near(p: Vector2) -> int:
	var best := -1
	var best_d := LABEL_NEAR
	for i in parade.size():
		var d := minf(p.distance_to(pet_pos(i)) - PET_R * 0.5, p.distance_to(tag_pos(i)))
		if d <= best_d:
			best_d = d
			best = i
	return best


## Level 3: the label tells the robot what pet `i` is; it keeps the pet as a new photo.
func _teach_label(i: int, kind: String) -> void:
	memory.append([parade[i], kind, i])
	retag()
	Sfx.play("drop")
	robot.look_at_pos = mem_pos(memory.size() - 1)


## A label given: it shrinks into the tag (or photo label) it went to.
func _use_label(c: Card, to: Vector2) -> void:
	labels.erase(c)
	label_home.erase(c)
	c.tweened = true
	c.state = "flying"
	Sfx.play("drop")
	var tw := create_tween().set_parallel()
	tw.tween_property(c, "position", to, 0.25).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(c, "scale", Vector2.ONE * 0.1, 0.25)
	tw.chain().tween_callback(c.queue_free)


func _go_home(c: Card) -> void:
	resting.erase(c)
	c.target_pos = label_home[c]
	c.target_rot = facing(c.target_pos)
	c.target_scale = LABEL_SCALE
	c.state = "home"


## A label stays where it was let go (moved to the nearest clear spot), the newest RESTING_MAX of them.
func _rest(c: Card) -> void:
	c.target_pos = clear_spot(c.target_pos, c)
	c.target_rot = facing(c.target_pos)
	c.target_scale = LABEL_SCALE
	c.state = "rest"
	resting.append(c)
	while resting.size() > RESTING_MAX:
		_go_home(resting.pop_front())


## What a resting label keeps clear of: [centre, radius] for the robot, pets, tags, photos, trays, lights, the
## house buttons and the other resting labels.
func _keep_off(skip: Card = null) -> Array:
	var out := [[CENTRE, Robot.BODY_R + 16.0]]
	for i in parade.size():
		out.append([pet_pos(i), PET_R + 6.0])
		out.append([tag_pos(i), TAG_SIZE + 6.0])
	for m in memory.size():
		out.append([mem_pos(m), MEM_SIZE + 8.0])
		out.append([mem_tag_pos(m), MEM_TAG_SIZE + 6.0])
	for s in Players.count:
		out.append([tray_pos(s), TRAY_HALF])
		out.append([Players.light_pos(s, LIGHT_AT), Players.LIGHT_R + 8.0])
	for a in HomeButton.SPOT_ANGLES:
		out.append([CENTRE + Vector2.from_angle(a) * HomeButton.SPOT_R, HomeButton.R + 6.0])
	for c in resting:
		if c != skip:
			out.append([c.target_pos, LABEL_R])
	return out


## The clear spot nearest `p` (rings 8 px apart), inside REST_OUT; `p` itself when it is clear.
func clear_spot(p: Vector2, skip: Card = null) -> Vector2:
	var keep := _keep_off(skip)
	for ring in 48:
		var r := ring * 8.0
		var steps := 1 if ring == 0 else 24
		var best := Vector2.INF
		for k in steps:
			var q := p + Vector2.from_angle(k * TAU / steps) * r
			if q.distance_to(CENTRE) > REST_OUT:
				continue
			if keep.all(func(o): return q.distance_to(o[0]) >= o[1] + LABEL_R):
				if best == Vector2.INF or q.distance_to(p) < best.distance_to(p):
					best = q
		if best != Vector2.INF:
			return best
	return p


## The guided round (BeltLevel.GUIDE_QUIET) shows fixing the first wrong tag; the other mistakes the kids spot
## themselves, with a hint after 10 s.
func _guide_taught() -> bool:
	return found > 0


## The tutorial hand (level 1): tap a pet whose tag is wrong.
func _tutorial_move() -> Dictionary:
	if stage != "play":
		return {}
	if multi():
		# Team play: carry a label to the pet that needs it; then check every pet not checked yet.
		if _any_held():
			return {}
		for c in labels:
			if c.tweened:
				continue
			for i in parade.size():
				if parade[i] == c.item["kind"] and tags[i] != parade[i]:
					return {"from": c.position, "to": pet_pos(i), "card": c}
		for i in parade.size():
			if not checked.has(i):
				return {"at": pet_pos(i)}
		return {}
	for i in parade.size():
		if tags[i] != parade[i]:
			return {"at": pet_pos(i)}
	return {}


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
	{"ground": Color("f8f1dc"), "path": Color("ecdcbc"), "mat": Color("fffaf0"), "flags": [Color("e27d8c"), Color("f2a649"), Color("8fbfe0")]},   # top: a sunny fair
]
const MAT_R := 252.0
const TRAY_WOOD := Color("e2c9a6")
const TRAY_IN := Color("f4e8d6")
const FLAGS := 40

var _pics := {}   # kind -> a still picture of it (Things.make tints at random, so make each one once)


func _look() -> Dictionary:
	return LOOKS[look_index(LOOKS.size())]


func _pic(kind: String) -> Dictionary:
	if not _pics.has(kind):
		_pics[kind] = {"kind": kind, "apple": false, "colour": Things.KINDS[kind]["colour"], "size": 1.0}
	return _pics[kind]


## The scenery also follows team play (the trays). The robot's photos are not in it: they change during play (see
## _draw_memory).
func _scenery_key() -> Array:
	return super() + [multi()]


## The still scenery, drawn once per look (BeltLevel.scenery): the ground, the bunting, the show ring with its paw
## prints and ropes, the kids' label trays (team play) and the judges' mat.
func _paint_scenery() -> void:
	var lk := _look()
	draw_table(lk["ground"])
	# Bunting round the edge: small soft flags hanging inwards from a string.
	var flags: Array = lk["flags"]
	cv.draw_arc(CENTRE, 494.0, 0, TAU, 160, Color("c9b8a4"), 2.0)
	for k in FLAGS:
		var a := (k + 0.5) * TAU / FLAGS
		var d := Vector2.from_angle(a)
		var t := d.orthogonal()
		var tri := PackedVector2Array([CENTRE + d * 494.0 + t * 13.0, CENTRE + d * 494.0 - t * 13.0, CENTRE + d * 470.0])
		Things._soft_poly(cv, tri, 2.5, flags[k % flags.size()])
	# The show ring: a soft shadow, the sandy path with paw prints, and a pink-and-cream rope on each side.
	cv.draw_arc(CENTRE, PARADE_R, 0, TAU, 160, Color(0, 0, 0, 0.04), 122.0)
	cv.draw_arc(CENTRE, PARADE_R, 0, TAU, 160, lk["path"], 112.0)
	for k in (24 if Players.count < 3 else 0):   # paw prints (left out with 3 to 4 players, to keep it tidy)
		var a := k * TAU / 24.0 + TAU / 48.0
		var p := CENTRE + Vector2.from_angle(a) * (PARADE_R + (14.0 if k % 2 == 0 else -14.0))
		cv.draw_circle(p, 5.0, lk["path"].darkened(0.08))
		for t in 3:
			cv.draw_circle(p + Vector2.from_angle(a + PI / 2 + (t - 1) * 0.7) * 8.0, 2.2, lk["path"].darkened(0.08))
	for side in [-1.0, 1.0]:
		var rr: float = PARADE_R + side * 58.0
		for k in 72:
			var a := k * TAU / 72.0
			cv.draw_arc(CENTRE, rr, a, a + TAU / 72.0 + 0.004, 4, ACCENT if k % 2 == 0 else Color("fbf3e4"), 5.0)
	if multi():
		_draw_trays()
	# The judges' mat round the robot, with a stitched edge.
	cv.draw_circle(CENTRE + Vector2(0, 4), MAT_R, Color(0, 0, 0, 0.04))
	cv.draw_circle(CENTRE, MAT_R, lk["mat"])
	for k in 60:
		var a := k * TAU / 60.0
		cv.draw_arc(CENTRE, MAT_R - 12.0, a, a + TAU / 120.0, 4, Color(ACCENT, 0.45), 2.5)


## What moves, every frame, over the scenery: the robot's memory photos, the glow under a label a kid asked for, the
## photos' labels (fixed by the kids), the spotted lines, the parade and its tags and marks, the picture choices, the
## kids' lights, the rosettes, the level dots and ripples. Each pet, photo, tag, photo label, picture choice, mark and
## rosette group is one picture a frame (Stamp), drawn where and in the order it always was.
var _early_to_find := -1   # the count of mistakes whose rosette pictures were queued (see early_pics)


func _draw() -> void:
	make_early_pics()
	_draw_memory()
	if multi():
		_draw_wants()
	# The photos' labels: the kids fix a wrong one (level 2), so they stay live.
	for m in memory.size():
		var mt := mem_tag_pos(m)
		_stamp_tag(mt, facing(mt) if multi() else 0.0, MEM_TAG_SIZE, memory[m][1],
			memory[m][1] != memory[m][0] and level_no == 2 and _spotted_uses(m))
	# Spotted mistakes (level 2): a line from the pet's tag to the photo the robot used.
	for i in marks:
		if marks[i]["kind"] == "spotted" and tags[i] != parade[i] and used[i] >= 0:
			_draw_dashed(tag_pos(i), mem_tag_pos(used[i]), ACCENT)
	# The parade.
	for i in parade.size():
		var pp := pet_pos(i)
		var up := Players.facing(seat_of_pet(i)) if multi() else 0.0   # as up_at(pp), from the seats worked out once
		stamp("mis pet %s %.3f" % [parade[i], up], Vector2(76, 76), _paint_pet.bind(parade[i], up), pp, up)
		var tp := tag_pos(i)
		cv.draw_line(pp + (CENTRE - pp).normalized() * PET_R, tp - (tp - CENTRE).normalized() * -TAG_SIZE, Color("c9b8a4"), 2.0)
		_stamp_tag(tp, up, TAG_SIZE, tags[i], false)
		_draw_mark(i)
	for seat in picks:
		var open: int = picks[seat]
		var up := up_at(tag_pos(open))
		cv.draw_circle(tag_pos(open), TAG_SIZE + 8.0, Color(Robot.SUN, 0.6))
		for k in PETS.size():
			stamp("mis pick %s %.3f" % [PETS[k], up], Vector2(38, 38), _paint_pick.bind(PETS[k], up), pick_pos(k, seat), up)
	if multi():
		_stamp_lights(lights(), LIGHT_AT)
	# Level 1: one little rosette for each mistake to find, both sides of the robot.
	if level_no == 1:
		if to_find != _early_to_find:
			# Every count of found ones, made as the round starts: each find made two new pictures during play, a
			# missed frame on the table (29 Dec 2026).
			_early_to_find = to_find
			var pics := []
			for f in to_find + 1:
				for side in [0.0, PI]:
					pics.append(["mis rosettes %.2f %d %d" % [side, f, to_find], Vector2(18, 18 + 11 * to_find),
						_paint_rosettes.bind(side, f, to_find)])
			early_pics(pics)
		for side in [0.0, PI]:
			stamp("mis rosettes %.2f %d %d" % [side, found, to_find], Vector2(18, 18 + 11 * to_find),
				_paint_rosettes.bind(side, found, to_find), CENTRE + Vector2.from_angle(side) * 132.0)
	_draw_dots()
	draw_ripples()


## The robot's memory photos (snapshots pinned round it), each on a string to its label. Drawn live, first, so they
## lie under everything else as when they were scenery: the robot gets a new photo while the kids teach it (and the
## checks swap them often), and drawing the whole scenery again for that was a stutter on the table. The strings are
## one draw call; each photo is one picture (Stamp), turned to face the nearest edge in team play.
func _draw_memory() -> void:
	if memory.is_empty():
		return
	var strings := PackedVector2Array()
	for m in memory.size():
		strings.append(mem_pos(m))
		strings.append(mem_tag_pos(m))
	cv.draw_multiline(strings, Color("c9b8a4"), 2.0)
	for m in memory.size():
		var mp := mem_pos(m)
		var mu := facing(mp) if multi() else 0.0   # shared in the middle: upright for the nearest edge
		stamp("mis photo %s" % memory[m][0], Vector2(MEM_SIZE + 5.0, MEM_SIZE + 9.0), _paint_photo.bind(memory[m][0]), mp, mu)


## A memory photo (as a stamp): the snapshot frame and the pet in it.
func _paint_photo(kind: String) -> void:
	_draw_photo(Vector2.ZERO, MEM_SIZE)
	Items.draw(cv, _pic(kind), Vector2.ZERO, MEM_SIZE * 0.74)


## The kids' lights, as Players.draw_part_lights draws them, each one picture a frame (Stamp).
func _stamp_lights(lit: Array, r: float) -> void:
	for s in Players.count:
		var on: bool = s < lit.size() and lit[s]
		stamp("mis light %s" % on, Vector2(30, 30), _paint_light.bind(on), Players.light_pos(s, r))


func _paint_light(on: bool) -> void:
	if on:
		cv.draw_circle(Vector2.ZERO, Players.LIGHT_R * 1.9, Color(Players.LIGHT_ON, 0.25))
	cv.draw_circle(Vector2.ZERO, Players.LIGHT_R, Players.LIGHT_ON if on else Players.LIGHT_OFF)
	cv.draw_arc(Vector2.ZERO, Players.LIGHT_R, 0.0, TAU, 32, Players.LIGHT_RIM, 3.0, true)


## A pet on parade (as a stamp, turned by `up`): its shadow (always straight down the table), its disc and picture.
func _paint_pet(kind: String, up: float) -> void:
	cv.draw_circle(Vector2(0, 4).rotated(-up), PET_R + 1.0, Color(0, 0, 0, 0.07))
	_draw_disc(Vector2.ZERO, PET_R, Color("fffaf2"), Color("d9c6aa"))
	cv.draw_arc(Vector2.ZERO, PET_R - 9.0, PI * 1.1, PI * 1.4, 8, Color(1, 1, 1, 0.9), 4.0)
	Items.draw(cv, _pic(kind), Vector2(0, 3), PET_R * 0.8)


## A picture choice (as a stamp, turned by `up`): its shadow, its disc and picture.
func _paint_pick(kind: String, up: float) -> void:
	cv.draw_circle(Vector2(0, 3).rotated(-up), PICK_SIZE + 1.0, Color(0, 0, 0, 0.08))
	_draw_disc(Vector2.ZERO, PICK_SIZE, Color("fffaf2"), Color("6b5a50"))
	Items.draw(cv, _pic(kind), Vector2(0, 2), PICK_SIZE * 0.78)


## A label at `at`, turned by `rot`: one picture a frame (Stamp).
func _stamp_tag(at: Vector2, rot: float, r: float, kind: String, glow: bool) -> void:
	stamp("mis tag %s %d %s" % [kind, r, glow], Vector2.ONE * r * 1.45, _draw_tag.bind(Vector2.ZERO, r, kind, glow), at, rot)


## Level 1: the rosettes on one side of the robot, round the middle of the group (as a stamp).
func _paint_rosettes(side: float, found_n: int, to_find_n: int) -> void:
	var mid := Vector2.from_angle(side) * 132.0
	for k in to_find_n:
		var a: float = side + (k - (to_find_n - 1) / 2.0) * 0.16
		var p: Vector2 = Vector2.from_angle(a) * 132.0 - mid
		if k < found_n:
			for j in 6:
				cv.draw_circle(p + Vector2.from_angle(j * TAU / 6.0) * 6.0, 5.0, Robot.SUN.darkened(0.06))
			cv.draw_circle(p, 6.5, Robot.SUN)
			cv.draw_circle(p + Vector2(-2, -2), 2.0, Color(1, 1, 1, 0.7))
		else:
			cv.draw_circle(p, 9.0, Color("e6dccc"))


## The level dots (PlayLevel.draw_level_dots, above and below the robot), as one picture a frame (Stamp).
func _draw_dots() -> void:
	var key := "mis dots %d %d %s %s %s" % [level_count() + (1 if has_top() else 0), stage_no(),
		stage in ["level_done", "done"], has_top(), top]
	stamp(key, Vector2(48, 148), draw_level_dots.bind(132.0, Vector2.ZERO), CENTRE)


## Team play: each kid's label tray (a wooden tray at their seat, along the ring; still scenery).
func _draw_trays() -> void:
	for s in Players.count:
		cv.draw_set_transform(tray_pos(s), Players.facing(s), Vector2.ONE)
		var box := PackedVector2Array([Vector2(-TRAY_HALF, -TRAY_DEPTH), Vector2(TRAY_HALF, -TRAY_DEPTH),
			Vector2(TRAY_HALF, TRAY_DEPTH), Vector2(-TRAY_HALF, TRAY_DEPTH)])
		var shadow := PackedVector2Array()
		var inner := PackedVector2Array()
		for q in box:
			shadow.append(q + Vector2(0, 4))
			inner.append(q * Vector2((TRAY_HALF - 7.0) / TRAY_HALF, (TRAY_DEPTH - 7.0) / TRAY_DEPTH))
		Things._soft_poly(cv, shadow, 12.0, Color(0, 0, 0, 0.06))
		Things._soft_poly(cv, box, 12.0, TRAY_WOOD)
		Things._soft_poly(cv, inner, 8.0, TRAY_IN)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Team play: under a label a kid asked for, a steady soft glow for a while (live, over the trays).
func _draw_wants() -> void:
	for c in labels:
		var kind: String = c.item["kind"]
		if wants.has(kind) and not c.tweened:
			var k := clampf(WANT_SHOW - (time - wants[kind]), 0.0, 1.0)
			if k > 0.0:
				cv.draw_circle(c.position, 46.0, Color(Robot.SUN, 0.55 * k))


## A snapshot pinned on the mat: a white rounded frame with a soft shadow and a pink pin.
func _draw_photo(p: Vector2, r: float) -> void:
	var h := r + 4.0
	var frame := PackedVector2Array([p + Vector2(-h, -h), p + Vector2(h, -h), p + Vector2(h, h), p + Vector2(-h, h)])
	var shadow := PackedVector2Array()
	for q in frame:
		shadow.append(q + Vector2(0, 4))
	Things._soft_poly(cv, shadow, 8.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, frame, 8.0, Color("fffaf2"))
	var inner := PackedVector2Array([p + Vector2(-h + 6, -h + 6), p + Vector2(h - 6, -h + 6), p + Vector2(h - 6, h - 6),
		p + Vector2(-h + 6, h - 6)])
	Things._soft_poly(cv, inner, 5.0, Color("f3ebde"))


func _spotted_uses(m: int) -> bool:
	for i in marks:
		if marks[i]["kind"] == "spotted" and used[i] == m and tags[i] != parade[i]:
			return true
	return false


func _draw_disc(p: Vector2, r: float, fill: Color, edge: Color) -> void:
	cv.draw_circle(p, r, fill)
	cv.draw_arc(p, r, 0, TAU, 32, edge, 2.5)


## A label: a small round tag with a picture, or a "?" when the robot asks.
func _draw_tag(p: Vector2, r: float, kind: String, glow: bool) -> void:
	if glow:
		cv.draw_circle(p, r + 7.0, Color(ACCENT, 0.45))
	cv.draw_circle(p + Vector2(0, 2.5), r + 1.0, Color(0, 0, 0, 0.07))
	if kind == "?":
		_draw_disc(p, r, Color(Robot.SUN, 0.9), Color("c9a24a"))
		cv.draw_string(ThemeDB.fallback_font, p + Vector2(-r, r * 0.38), "?", HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, int(r * 1.1), Robot.SCREEN)
		return
	_draw_disc(p, r, Color("fbf3e4"), Color("b8946a"))
	cv.draw_circle(p + Vector2(0, -r + 4.0), 3.0, Color("b8946a"))   # the string hole
	Items.draw(cv, _pic(kind), p + Vector2(0, 2), r * 0.72)


func _draw_mark(i: int) -> void:
	if not marks.has(i):
		return
	var m: Dictionary = marks[i]
	if m["kind"] == "spotted" and tags[i] == parade[i]:
		return   # put right since
	var q := tag_pos(i) + Vector2.from_angle(pet_angle(i) + PI / 2) * (TAG_SIZE + 14.0)
	if m["kind"] == "spotted":
		stamp("mis spotted", Vector2(15, 15), _draw_mark_at.bind(m, Vector2.ZERO), q, up_at(q))   # one picture a frame
	else:
		cv.draw_set_transform(q, up_at(q), Vector2.ONE)
		_draw_mark_at(m, Vector2.ZERO)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if m["kind"] == "fixed":
		cv.draw_arc(tag_pos(i), TAG_SIZE + 5.0, 0, TAU, 32, Color("6fa866"), 3.0)


func _draw_mark_at(m: Dictionary, p: Vector2) -> void:
	match m["kind"]:
		"tick":
			var fade := clampf(1.6 - (time - m["at"]), 0.0, 1.0)
			if fade > 0.0:
				cv.draw_polyline(PackedVector2Array([p + Vector2(-8, 0), p + Vector2(-2, 7), p + Vector2(9, -8)]), Color("6fa866", fade), 4.0)
		"spotted":
			cv.draw_circle(p + Vector2(0, 2), 12.0, Color(0, 0, 0, 0.07))
			cv.draw_circle(p, 11.0, ACCENT)
			cv.draw_line(p + Vector2(0, -6), p + Vector2(0, 2), Color.WHITE, 3.0)
			cv.draw_circle(p + Vector2(0, 6), 1.8, Color.WHITE)


## A dashed line, all its dashes in one draw call.
func _draw_dashed(a: Vector2, b: Vector2, c: Color) -> void:
	var n := int(a.distance_to(b) / 12.0)
	var pts := PackedVector2Array()
	for k in range(0, n, 2):
		pts.append(a.lerp(b, float(k) / n))
		pts.append(a.lerp(b, float(k + 1) / n))
	if not pts.is_empty():
		cv.draw_multiline(pts, c, 3.0)
