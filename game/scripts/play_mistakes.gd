extends "res://scripts/game_mistakes.gd"
## World 10, "Pet show", as a play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: every world "like sandbox but
## with tasks that is like up for the user to figureout with a little guide"). AI idea: AI can be wrong, people are
## in charge: check its work, fix wrong examples, answer when it doesn't know.
##
## No levels and nothing to finish. The pet parade walks round the show ring from the first second, and the robot in
## the middle tags every pet with the label of the most alike photo in its memory (the photos round it), or a "?"
## when no photo is close. So its mistakes come from what it learned:
##   Play:   tap a pet: a happy hop, and its tag is checked. A right tag gets a tick. A wrong tag from a look-alike
##           photo is fixed, and the robot keeps a new photo of that pet (it learns: the next one is right). A wrong
##           tag from a photo with the wrong name gets a pink "!" and a dashed line to that photo; tap the photo's
##           label to change it (every pet like it is put right at once). A "?" pet opens picture choices beside its
##           tag: pick one and the robot keeps it as a new photo (a wrong pick it believes, and kids can fix later).
##           Tapping any photo label changes it: a wrong name makes wrong tags, so kids see bad examples at work.
##   Wish:   the robot's thought cloud shows one of three pictures (a new one each time, never the same twice):
##           "check":  a pet with its tag ("did I get them right?"): a dot for each pet checked;
##           "ask":    a pet with a "?" tag ("I don't know this one"): a dot for each "?" answered right;
##           "photo":  a photo with a wrong label ("is my example right?"): a dot for each wrong photo fixed.
##           Each wish has its own new mix of pets (5 kinds of the 12) and of mistakes; it gets a little harder as the
##           show grows (more dots, more pets, more picture choices, more wrong photos).
##   Grows:  each wish done, the show gets a new look (morning, garden, lavender evening, sunny fair, seaside) and new
##           decorations, and the first three times something new to play with: a rosette box (drag a rosette onto a
##           pet: it wears it), a grooming brush (drag it over pets: they shine), and a show jump on the ring (pets hop
##           over it; tap it and they jump higher). Then the next wish, with new pets.
## Never stuck: the parade keeps changing. A pet now and then hops out and a new one hops in, and as soon as there is
## nothing left in the parade for the wish (no pet to check, no "?", no wrong photo), new pets come quickly that bring
## one (a pet the robot doesn't know, or one it guesses and remembers wrong). Its memory holds 5 photos: a 6th makes it
## forget the oldest one it doesn't need, so there is always something new to teach.
## The hint hand shows tapping a pet as the show opens, then only after HINT_AFTER seconds with no progress.
## 2 to 4 players: the parade walks past every seat; pets, tags and photos turn to face the nearest edge, and the
## brush stands by the second seat.

const KEY := "play_mistakes"
const WISHES: Array[String] = ["check", "ask", "photo"]
const SHOW_N := 5               # kinds of pet on show in a wish
const MEM_MAX := 5              # photos the robot can hold (the mat's free places)
const SLOTS := 8                # places round the robot: the top one is the wish cloud's, two are the toys'
const SLOT_R := 172.0           # photos and toys stand this far from the middle
const PLABEL_R := 232.0          # a photo's label, further out
const PMAT_R := 256.0           # the judges' mat
const HOP_SECONDS := 0.45
const IN_SECONDS := 0.45        # a pet hopping into the parade
const OUT_SECONDS := 0.35
const NEED_GAP := 4.0           # seconds between new pets while the wish has nothing left in the parade
const VARIETY_GAP := 24.0       # ... and otherwise, now and then, for variety
const CHOICE_SECONDS := 15.0    # picture choices left alone this long close
const CHEER_SECONDS := 2.6
const HINT_AFTER := 20.0
const FLY_SECONDS := 0.55       # a new photo glides from the pet to its place
const TOYS: Array[String] = ["rosettes", "brush", "jump"]
const ROSETTE_COLOURS: Array[Color] = [Color("5b9bd5"), Color("df5454"), Color("f2b632"), Color("b07cd8")]
const ROSETTE_R := 22.0
const BRUSH_REACH := 78.0
const SHINE_SECONDS := 2.6
const JUMP_RAISED := 8.0        # seconds the jump stays raised after a tap
const PLAY_LOOKS := [
	{"ground": Color("f6efe2"), "path": Color("eadcc4"), "mat": Color("fbf5ea"), "flags": [Color("e27d8c"), Color("f7d46b"), Color("9cc9e8")]},   # morning show
	{"ground": Color("e9f0df"), "path": Color("e7dcc5"), "mat": Color("f6f8ee"), "flags": [Color("e27d8c"), Color("fffaf2"), Color("8cc084")]},   # garden show
	{"ground": Color("ece6f1"), "path": Color("e4dae3"), "mat": Color("f9f5fb"), "flags": [Color("e27d8c"), Color("b39ddb"), Color("fffaf2")]},   # lavender evening
	{"ground": Color("f8f1dc"), "path": Color("ecdcbc"), "mat": Color("fffaf0"), "flags": [Color("e27d8c"), Color("f2a649"), Color("8fbfe0")]},   # sunny fair
	{"ground": Color("e3eef2"), "path": Color("efe2c8"), "mat": Color("f7fbfc"), "flags": [Color("e27d8c"), Color("6fb7c4"), Color("f7d46b")]},   # seaside show
]

var grow := 0                   # wishes come true this visit
var wish_type := "check"
var wish_done := 0              # the dots
var wish_total := 4
var wish_pic: Array[String] = ["dog", "cat"]   # what the cloud shows: [pet, its tag or label]
var wish_order: Array[String] = []
var play := "play"              # "play", or "cheer" while a wish comes true
var pets: Array = []            # one per place in the parade: {kind, in, hop_at, hop_h, checked, mark, mark_at, ...}
var photos: Array = []          # the robot's memory: {kind, label, slot, born, robot_wrong, from_q, counted, fly_from, fly_t, poke_at}
var choices := {}               # pet index -> {opts: [kinds], at: when opened}
var leaving: Array = []         # pets hopping out: {kind, a (place), t}
var fading: Array = []          # photos forgotten: {kind, slot, t}
var toys := {}                  # toy -> {in (0..1, popping in)}
var rosettes: Array = []        # RosetteCards on the box
var brush: Card = null
var jump_raised_at := -100.0
var jump_wave_at := -100.0
var arrive_t := 0.0
var cloud_pop := -1.0
var last_kind := ""             # the last pet the kids put right (for the robot's thought)
var _born := 0                  # photos made, for their age
var _brush_sound_at := -10.0
var _made_kinds := false


# ---------------------------------------------------------------- toys as cards

class RosetteCard extends Card:
	var colour_i := 0

	func _look() -> Variant:
		return [colour_i]

	func _draw() -> void:
		var col: Color = ROSETTE_COLOURS[colour_i]
		Stamp.draw(self, "pmis rosette %d %d" % [colour_i, ROSETTE_R], Vector2(ROSETTE_R * 1.5, ROSETTE_R * 2.2),
			func(ci: CanvasItem): RosetteCard.paint(ci, col, ROSETTE_R), Vector2.ZERO)

	## A rosette in `col` round (0, 0), about r across the middle, its two ribbon tails hanging down.
	static func paint(ci: CanvasItem, col: Color, r: float) -> void:
		for sx in [-1.0, 1.0]:
			var x: float = sx * r * 0.32
			ci.draw_colored_polygon(PackedVector2Array([Vector2(x - r * 0.24, r * 0.3), Vector2(x + r * 0.24, r * 0.3),
				Vector2(x + r * 0.3 * sx + r * 0.2, r * 1.9), Vector2(x + r * 0.3 * sx, r * 1.6),
				Vector2(x + r * 0.3 * sx - r * 0.2, r * 1.9)]), col.darkened(0.12))
		ci.draw_circle(Vector2(0, 3), r * 1.05, Color(0, 0, 0, 0.08))
		for k in 10:
			ci.draw_circle(Vector2.from_angle(k * TAU / 10.0) * r * 0.72, r * 0.36, col.lightened(0.12))
		ci.draw_circle(Vector2.ZERO, r * 0.62, col)
		ci.draw_circle(Vector2.ZERO, r * 0.36, Color("fffaf2"))
		ci.draw_circle(Vector2(-r * 0.1, -r * 0.1), r * 0.12, Color(1, 1, 1, 0.8))


class BrushCard extends Card:
	func _look() -> Variant:
		return [0]

	func _draw() -> void:
		Stamp.draw(self, "pmis brush", Vector2(48, 30), func(ci: CanvasItem): BrushCard.paint(ci), Vector2.ZERO)

	## A grooming brush: a wooden back, soft bristles below, a round handle to the right.
	static func paint(ci: CanvasItem) -> void:
		Things._soft_poly(ci, PackedVector2Array([Vector2(-40, -10), Vector2(10, -10), Vector2(10, 20), Vector2(-40, 20)]), 9.0,
			Color(0, 0, 0, 0.07))
		Things._soft_poly(ci, PackedVector2Array([Vector2(4, -6), Vector2(44, -9), Vector2(44, 5), Vector2(4, 6)]), 6.0,
			Color("c9865a"))
		Things._soft_poly(ci, PackedVector2Array([Vector2(-42, -14), Vector2(10, -14), Vector2(10, 14), Vector2(-42, 14)]), 9.0,
			Color("d99a6c"))
		for k in 6:
			var x := -36.0 + k * 9.0
			ci.draw_line(Vector2(x, 12), Vector2(x, 24), Color("fbf3e4"), 4.0)
		ci.draw_line(Vector2(-36, -6), Vector2(2, -6), Color(1, 1, 1, 0.35), 3.0)
		ci.draw_circle(Vector2(40, -2), 7.0, Color("c9865a"))


# ---------------------------------------------------------------- the show opens

func restart() -> void:
	_add_lines()
	grow = 0
	look = 0
	play = "play"
	cloud_pop = -1.0
	wish_type = "check"
	wish_order.assign(["check"])
	var rest: Array[String] = ["ask", "photo"]
	rest.shuffle()
	wish_order.append_array(rest)
	toys.clear()
	for c in rosettes:
		if is_instance_valid(c):
			c.queue_free()
	rosettes.clear()
	if brush != null and is_instance_valid(brush):
		brush.queue_free()
	brush = null
	pets.clear()
	photos.clear()
	leaving.clear()
	fading.clear()
	choices.clear()
	last_kind = ""
	super()   # (PlayLevel: _start_level(1), then the robot's goal line)


func _start_level(_n: int) -> void:
	stage = "play"
	phase_time = 0.0
	_early_kinds()
	_new_wish()
	leaving.clear()
	fading.clear()


## The robot's lines (each wish has its own; TalkLines.add, docs/PLAY-SPACES.md "Words").
func _add_lines() -> void:
	TalkLines.add(KEY + "_check", {
		"goal": [
			{"en": "Did I tag the pets right?", "ms": "Betulkah tanda haiwan saya?", "zh": "我给宠物标对了吗？"},
			{"en": "Can you check my tags?", "ms": "Boleh kamu periksa tanda saya?", "zh": "你能检查我的名牌吗？"},
			{"en": "Are my pet tags right?", "ms": "Tanda haiwan saya betul?", "zh": "我的宠物名牌对吗？"}],
		"lesson": [
			{"en": "Now I know. Checks catch my mistakes.", "ms": "Sekarang saya tahu. Semakan jumpa silap saya.", "zh": "现在我知道了，检查能找到我的错。"},
			{"en": "AI can be wrong. You checked.", "ms": "AI boleh silap. Kamu sudah periksa.", "zh": "AI 会出错，你帮我检查了。"},
			{"en": "Now I know. People check my work.", "ms": "Sekarang saya tahu. Manusia periksa kerja saya.", "zh": "现在我知道了，人来检查我的工作。"}]})
	TalkLines.add(KEY + "_ask", {
		"goal": [
			{"en": "I don't know these pets. Do you?", "ms": "Saya tak kenal haiwan ini. Kamu kenal?", "zh": "这些宠物我不认识，你认识吗？"},
			{"en": "Who are these new pets?", "ms": "Siapa haiwan baru ini?", "zh": "这些新宠物是谁？"},
			{"en": "What is this pet?", "ms": "Haiwan apa ini?", "zh": "这是什么宠物？"}],
		"lesson": [
			{"en": "Now I know. I can ask when unsure.", "ms": "Sekarang saya tahu. Saya boleh tanya.", "zh": "现在我知道了，不确定就可以问。"},
			{"en": "It's OK to say \"I don't know\".", "ms": "Tak apa cakap \"Saya tak tahu\".", "zh": "说“我不知道”也没关系。"},
			{"en": "Now I know them. You told me.", "ms": "Sekarang saya kenal. Kamu beritahu saya.", "zh": "现在我认识了，是你告诉我的。"}]})
	TalkLines.add(KEY + "_photo", {
		"goal": [
			{"en": "Are my photos named right?", "ms": "Betulkah nama gambar saya?", "zh": "我的照片名字对吗？"},
			{"en": "Is one of my photos wrong?", "ms": "Ada gambar saya yang salah?", "zh": "我有照片标错了吗？"},
			{"en": "Did I learn these right?", "ms": "Betulkah saya belajar ini?", "zh": "这些我学对了吗？"}],
		"lesson": [
			{"en": "Now I know. Good examples matter.", "ms": "Sekarang saya tahu. Contoh yang betul penting.", "zh": "现在我知道了，好例子很重要。"},
			{"en": "Wrong examples made wrong tags.", "ms": "Contoh salah buat tanda salah.", "zh": "错的例子，带来错的名牌。"},
			{"en": "Now I know. You fixed my examples.", "ms": "Sekarang saya tahu. Kamu betulkan contoh saya.", "zh": "现在我知道了，你改好了我的例子。"}]})


func talk_key() -> String:
	return KEY + "_" + wish_type


func _talk_names() -> Dictionary:
	return {}


## The next wish: its kind, a new mix of pets and of the robot's photos (with this wish's mistakes in them), and
## every picture it will show made now (a stage change).
func _new_wish() -> void:
	if grow < wish_order.size():
		wish_type = wish_order[grow]
	else:
		var others := WISHES.filter(func(w): return w != wish_type)
		wish_type = others[randi() % others.size()]
	wish_done = 0
	match wish_type:
		"check":
			wish_total = 4 if grow < 3 else 5
		"ask":
			wish_total = 3 if grow < 3 else 4
		_:
			wish_total = 2 if grow < 3 else 3
	choices.clear()
	arrive_t = 0.0
	for p in photos:
		fading.append({"kind": p["kind"], "slot": p["slot"], "t": 0.0})
	photos.clear()
	for i in pets.size():
		leaving.append({"kind": pets[i]["kind"], "a": i * TAU / pets.size(), "t": 0.0})
	var spec := {}
	for attempt in 400:
		spec = _try_show(wish_type)
		if not spec.is_empty():
			break
	if spec.is_empty():
		spec = _try_show(wish_type, true)
	pets.clear()
	parade.clear()
	tags.clear()
	for k in spec["parade"].size():
		var kind: String = spec["parade"][k]
		pets.append(_new_pet(kind, -k * 0.25))
		parade.append(kind)
	for m in spec["memory"]:
		_add_photo(m[0], m[1], Vector2.INF, m[1] != m[0])
	PETS.assign(show_kinds())
	retag()
	_set_wish_pic()
	_early_wish()


func _new_pet(kind: String, start := 0.0) -> Dictionary:
	return {"kind": kind, "in": start, "hop_at": -10.0, "hop_h": 0.0, "checked": false, "mark": "", "mark_at": -10.0,
		"tag_at": time + IN_SECONDS * (1.0 - start), "rosette": -1, "shine_at": -10.0, "brushed_at": -10.0, "jd": 0.0}


## A show for wish `w`: {parade: kinds, memory: [[kind in photo, its label]]}, or {} if this pick of pets doesn't fit.
func _try_show(w: String, anything := false) -> Dictionary:
	var show := _pick_show()
	if show.size() < SHOW_N:
		return {}
	var n := 7 if grow < 3 else 8
	var parade_out: Array[String] = show.duplicate()
	while parade_out.size() < n:
		parade_out.append(show[randi() % show.size()])
	parade_out.shuffle()
	var mem := []
	match w:
		"check":
			# It knows every pet on show but one or two that look like another it knows (a confident wrong tag each).
			var slips: Array[String] = []
			for k in show:
				if slips.size() < (1 if grow < 2 else 2) and show.any(func(o): return o != k and not o in slips and distance(k, o) <= UNSURE):
					slips.append(k)
			if slips.is_empty() and not anything:
				return {}
			for k in show:
				if not k in slips:
					mem.append([k, k])
			if mem.is_empty() or slips.any(func(s): return mem.all(func(m): return distance(s, m[0]) > UNSURE)):
				if not anything:
					return {}
			if grow >= 2 and mem.size() >= 2:   # later on, one of its photos has the wrong name too
				mem[0][1] = mem[1][0]
		"ask":
			# It knows only one or two; at least two others are far from all it knows (a "?" each).
			var known: Array[String] = show.slice(0, 2 if grow < 3 else 1)
			var unknown := show.filter(func(k): return known.all(func(o): return distance(k, o) > UNSURE))
			if unknown.size() < 2 and not anything:
				return {}
			for k in known:
				mem.append([k, k])
		_:
			# A photo of every pet on show, two or three of them with the name of a pet it looks like.
			var wrong := 2 if grow < 3 else 3
			var order := show.duplicate()
			order.shuffle()
			for k in show:
				mem.append([k, k])
			var done := 0
			for k in order:
				if done >= wrong:
					break
				var best := ""
				for o in show:
					if o != k and (best == "" or distance(k, o) < distance(k, best)):
						best = o
				for m in mem:
					if m[0] == k and not mem.any(func(x): return x[0] == best and x[1] == k):
						m[1] = best
						done += 1
			if done < wrong and not anything:
				return {}
			mem.shuffle()
	return {"parade": parade_out, "memory": mem}


## SHOW_N kinds at random from the pets set, each one's clues a little different from the others' (bird and parrot
## have the same clues, so they are never on show together).
func _pick_show() -> Array[String]:
	var all := Things.kinds("pets")
	all.shuffle()
	var out: Array[String] = []
	for k in all:
		if out.size() == SHOW_N:
			break
		if out.all(func(o): return distance(k, o) >= APART):
			out.append(k)
	return out


## The kinds walking now (not those hopping out).
func show_kinds() -> Array[String]:
	var out: Array[String] = []
	for p in pets:
		if not p["kind"] in out:
			out.append(p["kind"])
	return out


# ---------------------------------------------------------------- the robot's memory and tags

## Each pet gets the label of the most alike photo (the newest wins a tie), or "?" when no photo is close.
func retag() -> void:
	var old := tags.duplicate()
	tags.clear()
	used.clear()
	for i in pets.size():
		var j := photo_for_kind(pets[i]["kind"])
		tags.append(photos[j]["label"] if j >= 0 else "?")
		used.append(j)
		if i < old.size() and old[i] != tags[i]:
			pets[i]["tag_at"] = maxf(time, pets[i]["tag_at"])
			if pets[i]["mark"] == "tick":
				pets[i]["mark"] = ""


func photo_for_kind(kind: String) -> int:
	var best := -1
	var best_d := INF
	for j in photos.size():
		var d := distance(kind, photos[j]["kind"])
		if d <= best_d:
			best_d = d
			best = j
	if best >= 0 and best_d > UNSURE:
		return -1
	return best


func photo_of(kind: String) -> int:
	for j in photos.size():
		if photos[j]["kind"] == kind:
			return j
	return -1


## The robot keeps a photo of `kind` labelled `label` (gliding in from `from`). A full memory forgets one first.
func _add_photo(kind: String, label: String, from := Vector2.INF, robot_wrong := false, from_q := false) -> int:
	var j := photo_of(kind)
	if j >= 0:
		photos[j]["label"] = label
		return j
	while photos.size() >= MEM_MAX:
		_forget_one(kind)
	var slot := _free_slot(from)
	_born += 1
	photos.append({"kind": kind, "label": label, "slot": slot, "born": _born, "robot_wrong": robot_wrong,
		"from_q": from_q, "counted": false, "fly_from": from, "fly_t": 0.0 if from != Vector2.INF else 1.0,
		"poke_at": -10.0})
	return photos.size() - 1


## Forgets the photo it needs least: one of a kind not walking now, not one this wish is about, the oldest first.
func _forget_one(keep_kind := "") -> void:
	if photos.is_empty():
		return
	var on := show_kinds()
	var best := -1
	var best_score := INF
	for j in photos.size():
		var p: Dictionary = photos[j]
		if p["kind"] == keep_kind:
			continue
		var score: float = p["born"]
		if p["kind"] in on:
			score += 1000.0
		if p["robot_wrong"] or (p["from_q"] and not p["counted"]):
			score += 2000.0
		if score < best_score:
			best_score = score
			best = j
	if best < 0:
		best = 0
	fading.append({"kind": photos[best]["kind"], "slot": photos[best]["slot"], "t": 0.0})
	photos.remove_at(best)


func slot_angle(k: int) -> float:
	return -PI / 2.0 + k * TAU / SLOTS


func slot_pos(k: int, r := SLOT_R) -> Vector2:
	return CENTRE + Vector2.from_angle(slot_angle(k)) * r


## The two toys' places on the mat: the rosette box by the first seat (to its right), the brush to its left with one
## player, else by the second seat. The photos have the other five (the top one is the wish cloud's).
func toy_slot(name: String) -> int:
	if name == "rosettes":
		return 3
	if Players.count < 2:
		return 5
	var best := 5
	var best_d := INF
	for k in [5, 6, 7, 1, 2, 4]:
		var d := absf(angle_difference(slot_angle(k), Players.seats[1]))
		if d < best_d:
			best_d = d
			best = k
	return best


func photo_slots() -> Array[int]:
	var out: Array[int] = []
	for k in range(1, SLOTS):
		if k != toy_slot("rosettes") and k != toy_slot("brush"):
			out.append(k)
	return out


## A free photo place, the nearest to `from` (where the photo comes from), else the first.
func _free_slot(from: Vector2) -> int:
	var best := -1
	var best_d := INF
	for k in photo_slots():
		if photos.any(func(p): return p["slot"] == k):
			continue
		var d := 0.0 if from == Vector2.INF else from.distance_to(slot_pos(k))
		if d < best_d:
			best_d = d
			best = k
	return best if best >= 0 else photo_slots()[0]


func photo_pos(j: int) -> Vector2:
	return slot_pos(photos[j]["slot"])


func label_pos(j: int) -> Vector2:
	return slot_pos(photos[j]["slot"], PLABEL_R)


## Upright for the kid at the nearest edge with 2 to 4 players; as drawn (for seat 1) with one.
func up_for(p: Vector2) -> float:
	return facing(p) if Players.count > 1 else 0.0


# ---------------------------------------------------------------- picture choices for a "?"

func option_pos(i: int, k: int) -> Vector2:
	var n: int = choices[i]["opts"].size()
	var half := n / 2
	var steps := k - half if k < half else k - half + 1
	return CENTRE + Vector2.from_angle(pet_angle(i) + steps * PICK_STEP / TAG_R) * TAG_R


func _open_choices(i: int) -> void:
	var right: String = pets[i]["kind"]
	var opts: Array[String] = [right]
	var pool := show_kinds()
	pool.shuffle()
	var all := Things.kinds("pets")
	all.shuffle()
	pool.append_array(all)
	var n := 3 if grow < 2 else 4
	for k in pool:
		if opts.size() >= n:
			break
		if not k in opts:
			opts.append(k)
	opts.shuffle()
	choices[i] = {"opts": opts, "at": time}
	Sfx.play("pop")


## A kid tells the robot what pet `i` is: it keeps a photo of it with that name (a wrong one too: it believes it).
func _answer(i: int, kind: String) -> void:
	choices.erase(i)
	var j := _add_photo(pets[i]["kind"], kind, pet_pos(i), false, true)
	if kind == pets[i]["kind"]:
		last_kind = kind
	robot.look_at_pos = slot_pos(photos[j]["slot"])
	retag()
	_count_photos()
	Sfx.play("drop")
	robot.set_mood("happy", 0.6)
	goal_at = time


# ---------------------------------------------------------------- play

func _play_tap(p: Vector2) -> bool:
	if play != "play":
		return _tap_pet_only(p)
	for i in choices:
		for k in choices[i]["opts"].size():
			if p.distance_to(option_pos(i, k)) <= PICK_SIZE + 8.0:
				_answer(i, choices[i]["opts"][k])
				return true
	for j in photos.size():
		if photos[j]["fly_t"] >= 1.0 and p.distance_to(label_pos(j)) <= MEM_TAG_SIZE + 10.0:
			_cycle_label(j)
			return true
	if _tap_pet_only(p):
		return true
	for j in photos.size():
		if p.distance_to(photo_pos(j)) <= MEM_SIZE + 6.0:
			photos[j]["poke_at"] = time
			robot.look_at_pos = photo_pos(j)
			Sfx.play("poke", 1.2)
			return true
	if toys.has("jump") and p.distance_to(jump_pos()) <= 70.0:
		jump_raised_at = time
		jump_wave_at = time
		Sfx.play("flag")
		return true
	if toys.has("rosettes") and p.distance_to(slot_pos(toy_slot("rosettes"))) <= 50.0:
		Sfx.play("poke", 0.9)
		for c in rosettes:
			c.poke()
		return true
	return false


## A tap on a pet (or its tag): a happy hop and a check; during a wish's party, just the hop.
func _tap_pet_only(p: Vector2) -> bool:
	for i in pets.size():
		if pets[i]["in"] < 1.0:
			continue
		if p.distance_to(pet_pos(i)) <= PET_R + 8.0 or p.distance_to(tag_pos(i)) <= TAG_SIZE + 10.0:
			_hop(i, 14.0)
			Sfx.play("boop", randf_range(1.2, 1.45))
			if play == "play":
				_check_pet(i)
			return true
	return false


func _hop(i: int, h: float) -> void:
	pets[i]["hop_at"] = time
	pets[i]["hop_h"] = h


## A kid checks pet `i`: a right tag gets a tick; a "?" opens the picture choices (or closes them); a wrong tag from
## a look-alike photo is put right and the robot keeps a photo of this pet; a wrong tag from a photo with the wrong
## name is spotted: a "!", and a line to that photo.
func _check_pet(i: int) -> void:
	var pet: Dictionary = pets[i]
	var kind: String = pet["kind"]
	robot.look_at_pos = pet_pos(i)
	var first: bool = not pet["checked"]
	pet["checked"] = true
	if tags[i] == "?":
		if choices.has(i):
			choices.erase(i)
		else:
			_open_choices(i)
	elif tags[i] == kind:
		pet["mark"] = "tick"
		pet["mark_at"] = time
		Sfx.play("poke")
	else:
		Sfx.play("oops")
		robot.set_mood("think", 0.9)
		var j: int = used[i]
		if j >= 0 and photos[j]["kind"] == kind:
			pet["mark"] = "spotted"
			pet["mark_at"] = time
		else:
			last_kind = kind
			_add_photo(kind, kind, pet_pos(i))
			retag()
			_count_photos()
			pet["mark"] = "fixed"
			pet["mark_at"] = time
		goal_at = time
	if first and wish_type == "check":
		if last_kind == "":
			last_kind = kind
		_dot()


## A tap on photo j's label: the next name (the pets walking now, and the photo's own).
func _cycle_label(j: int) -> void:
	var ph: Dictionary = photos[j]
	var names := show_kinds()
	if not ph["kind"] in names:
		names.append(ph["kind"])
	names.sort()
	var k := names.find(ph["label"])
	ph["label"] = names[(k + 1) % names.size()]
	Sfx.play("poke", 1.1)
	robot.look_at_pos = photo_pos(j)
	if ph["label"] == ph["kind"]:
		robot.set_mood("happy", 0.5)
		goal_at = time
		last_kind = ph["kind"]
	retag()
	_count_photos()


## Photos put right: a wrong one of the robot's fills a dot of the "photo" wish, one a kid answered for a "?" a dot
## of the "ask" wish (each once).
func _count_photos() -> void:
	for ph in photos:
		if ph["label"] != ph["kind"]:
			continue
		if ph["robot_wrong"]:
			ph["robot_wrong"] = false
			if wish_type == "photo":
				last_kind = ph["kind"]
				_dot()
		if ph["from_q"] and not ph["counted"]:
			ph["counted"] = true
			if wish_type == "ask":
				_dot()


func _dot() -> void:
	if play != "play":
		return
	wish_done += 1
	goal_at = time
	Sfx.play("happy", 1.0 + 0.08 * wish_done)
	robot.set_mood("happy", 0.6)
	if wish_done >= wish_total:
		_cheer()


func _cheer() -> void:
	play = "cheer"
	phase_time = 0.0
	cloud_pop = 0.0
	choices.clear()
	robot.set_mood("dance", CHEER_SECONDS)
	robot.celebrate = true
	Sfx.play("tada")
	Team.star()
	for i in pets.size():
		pets[i]["hop_at"] = time + i * 0.08
		pets[i]["hop_h"] = 16.0
	talk_lesson(talk_key(), _talk_thought())


## The wish came true: the show grows (a new look, decorations, and while there are any a new toy) and the next wish
## comes with new pets.
func _grow() -> void:
	grow += 1
	look = grow % PLAY_LOOKS.size()
	play = "play"
	cloud_pop = -1.0
	robot.celebrate = false
	if grow <= TOYS.size():
		_add_toy(TOYS[grow - 1])
	_new_wish()
	Sfx.play("sparkle")
	talked.erase(talk_key() + " goal")
	talked.erase(talk_key() + " lesson")
	talk_pictures(talk_key(), _talk_names(), _talk_later())
	talk_goal(talk_key())
	goal_at = time


func _step(delta: float) -> void:
	turn = fposmod(turn + SPIN * delta, TAU)
	_step_pets(delta)
	_step_toys(delta)
	if cloud_pop >= 0.0:
		cloud_pop += delta
	for i in choices.keys():
		if time - choices[i]["at"] > CHOICE_SECONDS:
			choices.erase(i)
	match play:
		"play":
			arrive_t += delta
			var need := needs_more()
			if arrive_t >= (NEED_GAP if need else VARIETY_GAP):
				if _arrive(need) or not need:
					arrive_t = 0.0
		"cheer":
			if phase_time > CHEER_SECONDS and not talk.reading():
				_grow()


func _step_pets(delta: float) -> void:
	var ja := jump_angle()
	for i in pets.size():
		var p: Dictionary = pets[i]
		p["in"] = minf(1.0, p["in"] + delta / IN_SECONDS)
		if toys.has("jump") and p["in"] >= 1.0:
			var d := angle_difference(ja, pet_angle(i))
			if p["jd"] < 0.0 and d >= 0.0 and d < 0.5:
				var high := time - jump_raised_at < JUMP_RAISED
				_hop(i, 30.0 if high else 18.0)
				Sfx.play("boop", 1.5 if high else 1.3)
			p["jd"] = d
	for l in leaving:
		l["t"] += delta
	leaving = leaving.filter(func(l): return l["t"] < OUT_SECONDS)
	for f in fading:
		f["t"] += delta
	fading = fading.filter(func(f): return f["t"] < OUT_SECONDS)
	for ph in photos:
		ph["fly_t"] = minf(1.0, ph["fly_t"] + delta / FLY_SECONDS)


## Whether the parade has nothing left for this wish: then new pets come quickly that bring something.
func needs_more() -> bool:
	match wish_type:
		"check":
			for p in pets:
				if not p["checked"]:
					return false
			return true
		"ask":
			return choices.is_empty() and not "?" in tags
		_:
			return not photos.any(func(ph): return ph["robot_wrong"])


## One pet hops out of the parade and a new one hops in. With `need`, the new one brings what the wish needs: a pet
## the robot doesn't know ("ask"), one it guesses wrong and remembers so ("photo"), or one not checked yet ("check").
## Returns whether one came.
func _arrive(need: bool) -> bool:
	var at := _arrive_place(need)
	if at < 0:
		return false
	var others: Array[String] = []
	for i in pets.size():
		if i != at and not pets[i]["kind"] in others:
			others.append(pets[i]["kind"])
	var kind := ""
	for tries in MEM_MAX + 1:
		var pool := Things.kinds("pets").filter(func(k): return others.all(func(o): return distance(k, o) >= APART))
		pool.shuffle()
		pool.sort_custom(func(a, b): return int(a in others) < int(b in others))   # a kind not walking now first
		for k in pool:
			if need and wish_type == "ask" and photo_for_kind(k) >= 0:
				continue
			if need and wish_type == "photo" and photo_of(k) >= 0:
				continue
			kind = k
			break
		if kind != "" or photos.is_empty():
			break
		_forget_one()   # it knows them all: it forgets one, so there is something new to learn
	if kind == "":
		return false
	leaving.append({"kind": pets[at]["kind"], "a": at * TAU / pets.size(), "t": 0.0})
	choices.erase(at)
	pets[at] = _new_pet(kind)
	parade[at] = kind
	if need and wish_type == "photo":
		# The robot sees the new pet, guesses, and keeps its guess as a photo: a wrong example to fix.
		var j := photo_for_kind(kind)
		var guess: String = photos[j]["label"] if j >= 0 and photos[j]["label"] != kind else ""
		if guess == "":
			var names := others.filter(func(o): return o != kind)
			guess = names[randi() % names.size()] if not names.is_empty() else ("cat" if kind != "cat" else "dog")
		_add_photo(kind, guess, pet_pos(at), true)
	PETS.assign(show_kinds())
	retag()
	robot.look_at_pos = pet_pos(at)
	robot.set_mood("think", 0.6)
	Sfx.play("pop", 1.2)
	return true


## Which place in the parade gets a new pet: one done with (checked and right), not being answered, not just tapped;
## with `need`, any but one being answered.
func _arrive_place(need: bool) -> int:
	var best := -1
	var best_score := -INF
	for i in pets.size():
		var p: Dictionary = pets[i]
		if choices.has(i) or p["in"] < 1.0 or time - p["hop_at"] < 1.0:
			continue
		var score := randf()
		if p["checked"]:
			score += 2.0
		if tags[i] == p["kind"]:
			score += 1.0
		if wish_type == "ask" and tags[i] == "?":
			score -= 5.0
		if wish_type == "photo" and used[i] >= 0 and photos[used[i]]["robot_wrong"]:
			score -= 5.0
		if score > best_score:
			best_score = score
			best = i
	if best >= 0 and not need and best_score < 3.0:
		return -1   # (for variety only a pet that is done with goes)
	return best


func _has_progress() -> bool:
	return grow > 0 or pets.any(func(p): return p["checked"]) or rosettes.any(func(c): return c.state != "home")


func _play_progress() -> bool:
	return _has_progress()


# ---------------------------------------------------------------- toys

func _add_toy(name: String) -> void:
	toys[name] = {"in": 0.0}
	match name:
		"rosettes":
			for k in 3:
				_new_rosette(k)
		"brush":
			var c := BrushCard.new()
			c.item = {"kind": "brush", "colour": Color.WHITE}
			var at := slot_pos(toy_slot("brush"))
			c.position = at
			c.target_pos = at
			c.snap_rotation(up_for(at))
			c.scale = Vector2.ONE * 0.1
			c.state = "home"
			add_child(c)
			brush = c


func rosette_home(k: int) -> Vector2:
	var at := slot_pos(toy_slot("rosettes"))
	return at + Vector2((k - 1) * 30.0, -8.0 + absf(k - 1) * 8.0).rotated(up_for(at))


func _new_rosette(k: int) -> void:
	var c := RosetteCard.new()
	c.colour_i = (k + grow + randi() % 2) % ROSETTE_COLOURS.size()
	c.item = {"kind": "rosette", "colour": ROSETTE_COLOURS[c.colour_i], "home": k}
	var at := rosette_home(k)
	c.position = at
	c.target_pos = at
	c.snap_rotation(up_for(at))
	c.scale = Vector2.ONE * 0.1
	c.state = "home"
	add_child(c)
	rosettes.append(c)


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in rosettes:
		if is_instance_valid(c) and not c.tweened:
			out.append(c)
	if brush != null and is_instance_valid(brush):
		out.append(brush)
	return out


func _release(c: Card) -> void:
	super(c)
	c.target_scale = 1.0


## A rosette let go on a pet: the pet wears it (and a new one comes to the box); on the robot: it beams; anywhere
## else, it glides home. The brush always glides home.
func _drop(c: Card, _b: int) -> void:
	if c == brush:
		c.target_pos = slot_pos(toy_slot("brush"))
		c.target_rot = up_for(c.target_pos)
		c.state = "home"
		return
	if not c is RosetteCard:
		return
	var p := c.target_pos
	for i in pets.size():
		if pets[i]["in"] >= 1.0 and p.distance_to(pet_pos(i)) <= PET_R + 22.0:
			pets[i]["rosette"] = c.colour_i
			_hop(i, 18.0)
			Sfx.play("sparkle", 1.1)
			robot.look_at_pos = pet_pos(i)
			robot.set_mood("happy", 0.6)
			var k: int = c.item["home"]
			rosettes.erase(c)
			_use(c, pet_pos(i))
			var rid := round_id
			get_tree().create_timer(0.5, false).timeout.connect(func():
				if is_instance_valid(self) and rid == round_id and toys.has("rosettes") and rosettes.size() < 3:
					_new_rosette(k))
			return
	if p.distance_to(CENTRE) <= Robot.BODY_R + 20.0:
		robot.set_mood("happy", 1.0)
		Sfx.play("happy", 1.1)
	c.target_pos = rosette_home(c.item["home"])
	c.target_rot = up_for(c.target_pos)
	c.state = "home"


func _use(c: Card, to: Vector2) -> void:
	c.tweened = true
	c.state = "flying"
	var tw := create_tween().set_parallel()
	tw.tween_property(c, "position", to, 0.25).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(c, "scale", Vector2.ONE * 0.3, 0.25)
	tw.chain().tween_callback(c.queue_free)


func _step_toys(delta: float) -> void:
	for t in toys.values():
		t["in"] = minf(1.0, t["in"] + delta / 0.6)
	if brush == null or not is_instance_valid(brush):
		return
	var held := false
	for t in touches.values():
		if t["card"] == brush:
			held = true
	if not held:
		return
	for i in pets.size():
		if pets[i]["in"] >= 1.0 and brush.position.distance_to(pet_pos(i)) <= BRUSH_REACH:
			if time - pets[i]["brushed_at"] > 0.6:
				Sfx.play("sparkle", randf_range(1.0, 1.2))
			pets[i]["brushed_at"] = time
			pets[i]["shine_at"] = time
			if time - _brush_sound_at > 0.35:
				_brush_sound_at = time
				Sfx.play("smooth", randf_range(0.9, 1.1))
			robot.look_at_pos = pet_pos(i)


## Where the show jump stands on the ring: near the first seat with one player, else between the first two seats.
func jump_angle() -> float:
	return deg_to_rad(115.0) if Players.count < 2 else Players.seats[0] + PI / Players.count


func jump_pos() -> Vector2:
	return CENTRE + Vector2.from_angle(jump_angle()) * PARADE_R


# ---------------------------------------------------------------- the guide

func _hand_ready() -> bool:
	return play == "play"


func _guide_taught() -> bool:
	return grow > 0 or pets.any(func(p): return p["checked"])


func _tutorial_move() -> Dictionary:
	if play != "play" or _any_held():
		return {}
	if _guide_taught() and time - goal_at < HINT_AFTER:
		return {}
	for i in choices:
		var k: int = choices[i]["opts"].find(pets[i]["kind"])
		return {"at": option_pos(i, k)}
	match wish_type:
		"ask":
			for i in pets.size():
				if tags[i] == "?" and pets[i]["in"] >= 1.0:
					return {"at": pet_pos(i)}
		"photo":
			for i in pets.size():
				if pets[i]["mark"] == "spotted" and tags[i] != pets[i]["kind"] and used[i] >= 0:
					return {"at": label_pos(used[i])}
			for i in pets.size():
				if tags[i] != pets[i]["kind"] and tags[i] != "?" and pets[i]["in"] >= 1.0:
					return {"at": pet_pos(i)}
	for i in pets.size():   # check: a pet not checked yet, a wrong one first
		if not pets[i]["checked"] and pets[i]["in"] >= 1.0 and tags[i] != pets[i]["kind"]:
			return {"at": pet_pos(i)}
	for i in pets.size():
		if not pets[i]["checked"] and pets[i]["in"] >= 1.0:
			return {"at": pet_pos(i)}
	return {}


# ---------------------------------------------------------------- pictures, made early

## Every pet kind's pictures (on parade, tag, photo, photo label, picture choice), the marks and the toys: made once
## as the show opens.
func _early_kinds() -> void:
	if _made_kinds:
		return
	_made_kinds = true
	var pics := []
	for kind in Things.kinds("pets"):
		pics.append(["pmis pet " + kind, Vector2(56, 56), _paint_pet2.bind(kind)])
		pics.append([_tag_key(kind, TAG_SIZE), Vector2.ONE * TAG_SIZE * 1.45, _draw_tag.bind(Vector2.ZERO, TAG_SIZE, kind, false)])
		pics.append(["mis photo %s" % kind, Vector2(MEM_SIZE + 5.0, MEM_SIZE + 9.0), _paint_photo.bind(kind)])
		for glow in [false, true]:
			pics.append(["mis tag %s %d %s" % [kind, MEM_TAG_SIZE, glow], Vector2.ONE * MEM_TAG_SIZE * 1.45,
				_draw_tag.bind(Vector2.ZERO, MEM_TAG_SIZE, kind, glow)])
		pics.append(["pmis pick " + kind, Vector2(38, 38), _paint_pick.bind(kind, 0.0)])
	pics.append([_tag_key("?", TAG_SIZE), Vector2.ONE * TAG_SIZE * 1.45, _draw_tag.bind(Vector2.ZERO, TAG_SIZE, "?", false)])
	pics.append(["pmis shadow", Vector2(56, 56), _paint_shadow])
	pics.append(["pmis spotted", Vector2(15, 15), _draw_mark_at.bind({"kind": "spotted"}, Vector2.ZERO)])
	pics.append(["pmis star", Vector2(12, 12), _paint_star])
	pics.append(["pmis box", Vector2(56, 40), _paint_box])
	pics.append(["pmis brushmat", Vector2(52, 40), _paint_brushmat])
	pics.append(["pmis jump", Vector2(66, 18), _paint_jump])
	pics.append(["pmis brush", Vector2(48, 30), func(): BrushCard.paint(cv)])
	for ci in ROSETTE_COLOURS.size():
		var col: Color = ROSETTE_COLOURS[ci]
		pics.append(["pmis rosette %d %d" % [ci, ROSETTE_R], Vector2(ROSETTE_R * 1.5, ROSETTE_R * 2.2),
			func(): RosetteCard.paint(cv, col, ROSETTE_R)])
		pics.append(["pmis rosette %d %d" % [ci, 11], Vector2(11 * 1.5, 11 * 2.2), func(): RosetteCard.paint(cv, col, 11.0)])
	early_pics(pics)


## This wish's cloud, at every dot count, and this look's pennants: made as the wish starts (a stage change).
func _early_wish() -> void:
	var pics := []
	for d in wish_total + 1:
		pics.append([_wish_key(d), WishCloud.HALF, _paint_wish.bind(wish_type, wish_pic[0], wish_pic[1], d, wish_total)])
	for fi in 2:
		pics.append(["pmis pennant %d %s" % [fi, look], Vector2(26, 40), _paint_pennant.bind(fi)])
	early_pics(pics)


## What the cloud shows: a pet with its tag ("check"), a pet with a "?" ("ask"), or a photo with its wrong label
## ("photo"), of pets in this wish.
func _set_wish_pic() -> void:
	match wish_type:
		"ask":
			for i in pets.size():
				if tags[i] == "?":
					wish_pic.assign([pets[i]["kind"], "?"])
					return
			wish_pic.assign([pets[0]["kind"], "?"])
		"photo":
			for ph in photos:
				if ph["label"] != ph["kind"]:
					wish_pic.assign([ph["kind"], ph["label"]])
					return
			wish_pic.assign([pets[0]["kind"], pets[0]["kind"]])
		_:
			for i in pets.size():
				if tags[i] != "?":
					wish_pic.assign([pets[i]["kind"], tags[i]])
					return
			wish_pic.assign([pets[0]["kind"], pets[0]["kind"]])


func _wish_key(d: int) -> String:
	return "pmis wish %s %s %s %d %d" % [wish_type, wish_pic[0], wish_pic[1], d, wish_total]


# ---------------------------------------------------------------- drawing

func _look() -> Dictionary:
	return PLAY_LOOKS[look % PLAY_LOOKS.size()]


func _scenery_key() -> Array:
	return [look, lang, Players.count, Players.seats.duplicate(), mini(grow, 3)]


## The still scenery, drawn once per look: the ground, the bunting, the show ring and its ropes, the decorations the
## show has grown, and the judges' mat.
func _paint_scenery() -> void:
	var lk := _look()
	draw_table(lk["ground"])
	var flags: Array = lk["flags"]
	cv.draw_arc(CENTRE, 494.0, 0, TAU, 160, Color("c9b8a4"), 2.0)
	for k in FLAGS:
		var a := (k + 0.5) * TAU / FLAGS
		var d := Vector2.from_angle(a)
		var t := d.orthogonal()
		var tri := PackedVector2Array([CENTRE + d * 494.0 + t * 13.0, CENTRE + d * 494.0 - t * 13.0, CENTRE + d * 470.0])
		Things._soft_poly(cv, tri, 2.5, flags[k % flags.size()])
	cv.draw_arc(CENTRE, PARADE_R, 0, TAU, 160, Color(0, 0, 0, 0.04), 122.0)
	cv.draw_arc(CENTRE, PARADE_R, 0, TAU, 160, lk["path"], 112.0)
	if grow >= 2:   # grown: the ring's sand is raked in soft bands
		for k in 36:
			var a := k * TAU / 36.0
			cv.draw_arc(CENTRE, PARADE_R, a, a + TAU / 72.0, 6, lk["path"].lightened(0.25), 112.0)
	for k in (24 if Players.count < 3 else 0):   # paw prints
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
	if grow >= 1:   # grown: little pennant posts on the outer rope
		for k in 8:
			var a := k * TAU / 8.0 + TAU / 16.0
			var base := CENTRE + Vector2.from_angle(a) * (PARADE_R + 58.0)
			var o := Vector2.from_angle(a + PI / 2.0)
			Things._soft_poly(cv, PackedVector2Array([base + o * 4.0, base + o * 22.0 + Vector2.from_angle(a) * 12.0,
				base + o * 4.0 + Vector2.from_angle(a) * 22.0]), 2.0, flags[(k + 1) % flags.size()])
			cv.draw_circle(base + Vector2(0, 3), 7.0, Color(0, 0, 0, 0.08))
			cv.draw_circle(base, 6.0, Color("c9a27a"))
	cv.draw_circle(CENTRE + Vector2(0, 4), PMAT_R, Color(0, 0, 0, 0.04))
	cv.draw_circle(CENTRE, PMAT_R, lk["mat"])
	for k in 60:
		var a := k * TAU / 60.0
		cv.draw_arc(CENTRE, PMAT_R - 10.0, a, a + TAU / 120.0, 4, Color(ACCENT, 0.45), 2.5)
	if grow >= 3:   # grown: a ring of small hearts round the robot
		for k in 12:
			var p := CENTRE + Vector2.from_angle(k * TAU / 12.0 + TAU / 24.0) * 112.0
			cv.draw_circle(p + Vector2(-3, 0), 3.5, Color(ACCENT, 0.35))
			cv.draw_circle(p + Vector2(3, 0), 3.5, Color(ACCENT, 0.35))
			cv.draw_colored_polygon(PackedVector2Array([p + Vector2(-6.4, 1), p + Vector2(6.4, 1), p + Vector2(0, 7.5)]),
				Color(ACCENT, 0.35))


func _draw() -> void:
	make_early_pics()   # (BeltLevel's early pictures; game_mistakes' own _draw, which super() would be, draws its levels)
	_draw_photos()
	_draw_toys_under()
	_draw_spotted_lines()
	for l in leaving:
		var k: float = 1.0 - l["t"] / OUT_SECONDS
		var p: Vector2 = CENTRE + Vector2.from_angle(turn + l["a"]) * PARADE_R
		Stamp.draw(cv, "pmis pet " + l["kind"], Vector2(56, 56), _stamp_paint.bind(_paint_pet2.bind(l["kind"])), p,
			up_for(p), Color(1, 1, 1, k), Vector2.ONE * k)
	for i in pets.size():
		_draw_pet(i)
	for i in choices:
		var tp := tag_pos(i)
		cv.draw_circle(tp, TAG_SIZE + 8.0, Color(Robot.SUN, 0.6))
		for k in choices[i]["opts"].size():
			var kind: String = choices[i]["opts"][k]
			var op := option_pos(i, k)
			Stamp.draw(cv, "pmis pick " + kind, Vector2(38, 38), _stamp_paint.bind(_paint_pick.bind(kind, 0.0)), op, up_for(op))
	_draw_flying()
	_draw_cloud()
	draw_ripples()


func _draw_pet(i: int) -> void:
	var pet: Dictionary = pets[i]
	var k: float = pet["in"]
	if k <= 0.0:
		return
	var s := k * (1.0 + 0.25 * sin(k * PI)) if k < 1.0 else 1.0
	var pp := pet_pos(i)
	var up := up_for(pp)
	var hk: float = (time - pet["hop_at"]) / HOP_SECONDS
	var lift := 0.0
	if hk >= 0.0 and hk < 1.0:
		lift = sin(hk * PI) * pet["hop_h"]
	var wig := 0.0
	var bk: float = time - pet["brushed_at"]
	if bk < 0.6:
		wig = sin(time * TAU * 1.2) * 0.1 * (1.0 - bk / 0.6)
	var body := pp + Vector2(0, -lift).rotated(up)
	Stamp.draw(cv, "pmis shadow", Vector2(56, 56), _stamp_paint.bind(_paint_shadow), pp + Vector2(0, 4).rotated(up) * s,
		0.0, Color.WHITE, Vector2.ONE * s * (1.0 - lift / 80.0))
	Stamp.draw(cv, "pmis pet " + pet["kind"], Vector2(56, 56), _stamp_paint.bind(_paint_pet2.bind(pet["kind"])), body,
		up + wig, Color.WHITE, Vector2.ONE * s * (1.0 + lift / 120.0))
	if pet["rosette"] >= 0:
		var rp := body + Vector2(34, -30).rotated(up) * s
		var col: Color = ROSETTE_COLOURS[pet["rosette"]]
		Stamp.draw(cv, "pmis rosette %d %d" % [pet["rosette"], 11], Vector2(11 * 1.5, 11 * 2.2),
			_stamp_paint.bind(func(): RosetteCard.paint(cv, col, 11.0)), rp, up)
	var sk: float = (time - pet["shine_at"]) / SHINE_SECONDS
	if sk >= 0.0 and sk < 1.0:
		for j in 3:
			var a: float = time * 0.8 + j * TAU / 3.0 + i
			var sp := body + Vector2.from_angle(a) * (PET_R + 6.0)
			Stamp.draw(cv, "pmis star", Vector2(12, 12), _stamp_paint.bind(_paint_star), sp, 0.0,
				Color(1, 1, 1, 1.0 - sk), Vector2.ONE * (0.8 + 0.2 * j))
	if k < 1.0 or i >= tags.size():
		return
	var tp := tag_pos(i)
	cv.draw_line(pp + (CENTRE - pp).normalized() * PET_R, tp + (tp - CENTRE).normalized() * TAG_SIZE, Color("c9b8a4"), 2.0)
	var tk: float = (time - pet["tag_at"]) / 0.35
	if tk < 0.0:
		return
	var ts := 1.0 + 0.3 * sin(tk * PI) if tk < 1.0 else 1.0
	if tk < 1.0:
		ts *= minf(1.0, tk * 3.0)
	var tag: String = tags[i]
	Stamp.draw(cv, _tag_key(tag, TAG_SIZE), Vector2.ONE * TAG_SIZE * 1.45,
		_stamp_paint.bind(_draw_tag.bind(Vector2.ZERO, TAG_SIZE, tag, false)), tp, up, Color.WHITE, Vector2.ONE * ts)
	var q := tp + Vector2.from_angle(pet_angle(i) + PI / 2) * (TAG_SIZE + 14.0)
	match pet["mark"]:
		"tick":
			var fade := clampf(1.6 - (time - pet["mark_at"]), 0.0, 1.0)
			if fade > 0.0:
				cv.draw_set_transform(q, up, Vector2.ONE)
				cv.draw_polyline(PackedVector2Array([Vector2(-8, 0), Vector2(-2, 7), Vector2(9, -8)]), Color("6fa866", fade), 4.0)
				cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"fixed":
			var fade := clampf(2.5 - (time - pet["mark_at"]), 0.0, 1.0)
			if fade > 0.0:
				cv.draw_arc(tp, TAG_SIZE + 5.0, 0, TAU, 32, Color("6fa866", fade), 3.0)
		"spotted":
			if tag != pet["kind"]:
				Stamp.draw(cv, "pmis spotted", Vector2(15, 15), _stamp_paint.bind(_draw_mark_at.bind({"kind": "spotted"}, Vector2.ZERO)),
					q, up)


## The robot's photos round it, each on a string to its label; one forgotten shrinks away.
func _draw_photos() -> void:
	var strings := PackedVector2Array()
	for j in photos.size():
		if photos[j]["fly_t"] >= 1.0:
			strings.append(photo_pos(j))
			strings.append(label_pos(j))
	if not strings.is_empty():
		cv.draw_multiline(strings, Color("c9b8a4"), 2.0)
	for f in fading:
		var k: float = 1.0 - f["t"] / OUT_SECONDS
		var mp := slot_pos(f["slot"])
		Stamp.draw(cv, "mis photo %s" % f["kind"], Vector2(MEM_SIZE + 5.0, MEM_SIZE + 9.0),
			_stamp_paint.bind(_paint_photo.bind(f["kind"])), mp, up_for(mp), Color(1, 1, 1, k), Vector2.ONE * k)
	for j in photos.size():
		var ph: Dictionary = photos[j]
		if ph["fly_t"] < 1.0:
			continue
		var mp := photo_pos(j)
		var pk: float = (time - ph["poke_at"]) / 0.35
		var ps := 1.0 + 0.15 * sin(pk * PI) if pk >= 0.0 and pk < 1.0 else 1.0
		Stamp.draw(cv, "mis photo %s" % ph["kind"], Vector2(MEM_SIZE + 5.0, MEM_SIZE + 9.0),
			_stamp_paint.bind(_paint_photo.bind(ph["kind"])), mp, up_for(mp), Color.WHITE, Vector2.ONE * ps)
		var lp := label_pos(j)
		var glow: bool = ph["label"] != ph["kind"] and _spotted_photo(j)
		_stamp_tag(lp, up_for(lp), MEM_TAG_SIZE, ph["label"], glow)


## A new photo gliding from its pet to its place round the robot.
func _draw_flying() -> void:
	for j in photos.size():
		var ph: Dictionary = photos[j]
		if ph["fly_t"] >= 1.0:
			continue
		var k: float = ph["fly_t"]
		k = k * k * (3.0 - 2.0 * k)
		var to := photo_pos(j)
		var from: Vector2 = ph["fly_from"]
		Stamp.draw(cv, "mis photo %s" % ph["kind"], Vector2(MEM_SIZE + 5.0, MEM_SIZE + 9.0),
			_stamp_paint.bind(_paint_photo.bind(ph["kind"])), from.lerp(to, k), lerp_angle(up_for(from), up_for(to), k),
			Color.WHITE, Vector2.ONE * lerpf(0.6, 1.0, k))


## Whether a pet spotted by the kids got its wrong tag from photo j (its label glows).
func _spotted_photo(j: int) -> bool:
	for i in mini(pets.size(), tags.size()):
		if pets[i]["mark"] == "spotted" and used[i] == j and tags[i] != pets[i]["kind"]:
			return true
	return false


func _draw_spotted_lines() -> void:
	for i in mini(pets.size(), tags.size()):
		if pets[i]["mark"] == "spotted" and tags[i] != pets[i]["kind"] and used[i] >= 0 and pets[i]["in"] >= 1.0 \
				and photos[used[i]]["fly_t"] >= 1.0:
			_draw_dashed(tag_pos(i), label_pos(used[i]), ACCENT)


## The toys standing on the mat (the rosette box, the brush's mat) and the show jump on the ring, under the pets.
func _draw_toys_under() -> void:
	for name in toys:
		var k: float = toys[name]["in"]
		var s := (1.0 + 0.25 * sin(k * PI) if k < 1.0 else 1.0) * minf(1.0, k * 3.0)
		if s <= 0.01:
			continue
		match name:
			"rosettes":
				var at := slot_pos(toy_slot("rosettes"))
				Stamp.draw(cv, "pmis box", Vector2(56, 40), _stamp_paint.bind(_paint_box), at + Vector2(0, 10).rotated(up_for(at)),
					up_for(at), Color.WHITE, Vector2.ONE * s)
			"brush":
				var at := slot_pos(toy_slot("brush"))
				Stamp.draw(cv, "pmis brushmat", Vector2(52, 40), _stamp_paint.bind(_paint_brushmat), at, up_for(at),
					Color.WHITE, Vector2.ONE * s)
			"jump":
				var ja := jump_angle()
				Stamp.draw(cv, "pmis jump", Vector2(66, 18), _stamp_paint.bind(_paint_jump), jump_pos(), ja, Color.WHITE,
					Vector2.ONE * s)
				var wave := clampf(1.0 - (time - jump_wave_at) / 1.4, 0.0, 1.0)
				var high := time - jump_raised_at < JUMP_RAISED
				for fi in 2:
					var side := -1.0 if fi == 0 else 1.0
					var base := CENTRE + Vector2.from_angle(ja) * (PARADE_R + side * 60.0)
					var sway := sin(time * TAU * 1.1 + side) * 0.35 * wave
					Stamp.draw(cv, "pmis pennant %d %s" % [fi, look], Vector2(26, 40), _stamp_paint.bind(_paint_pennant.bind(fi)),
						base, ja + sway, Color.WHITE, Vector2.ONE * s * (1.25 if high else 1.0))
	# (the rosettes and the brush are cards: drawn over the level)


func _draw_cloud() -> void:
	var at := CENTRE + WishCloud.AT
	var a := 1.0
	if talk != null and talk.busy():   # the robot's words where a kid stands at the top: the cloud steps aside
		for s in Players.seats:
			if absf(angle_difference(s, -PI / 2.0)) < 0.5:
				a = 0.0
	if play == "play" and cloud_pop < 0.0:
		if a > 0.0:
			Stamp.draw(cv, _wish_key(wish_done), WishCloud.HALF,
				_stamp_paint.bind(_paint_wish.bind(wish_type, wish_pic[0], wish_pic[1], wish_done, wish_total)),
				at + Vector2(0, WishCloud.bob(time)), 0.0, Color(1, 1, 1, a))
		return
	var sw := WishCloud.swell(cloud_pop)
	if not sw.is_empty():
		Stamp.draw(cv, _wish_key(wish_total), WishCloud.HALF,
			_stamp_paint.bind(_paint_wish.bind(wish_type, wish_pic[0], wish_pic[1], wish_total, wish_total)), at, 0.0,
			Color(1, 1, 1, sw[1]), Vector2.ONE * sw[0])


# ---------------------------------------------------------------- painters

func _paint_pet2(kind: String) -> void:
	_draw_disc(Vector2.ZERO, PET_R, Color("fffaf2"), Color("d9c6aa"))
	cv.draw_arc(Vector2.ZERO, PET_R - 9.0, PI * 1.1, PI * 1.4, 8, Color(1, 1, 1, 0.9), 4.0)
	Items.draw(cv, _pic(kind), Vector2(0, 3), PET_R * 0.8)


func _paint_shadow() -> void:
	cv.draw_circle(Vector2.ZERO, PET_R + 2.0, Color(0, 0, 0, 0.08))


func _paint_star() -> void:
	var pts := PackedVector2Array()
	for j in 8:
		pts.append(Vector2.from_angle(-PI / 2.0 + j * PI / 4.0) * (10.0 if j % 2 == 0 else 3.5))
	cv.draw_colored_polygon(pts, Robot.SUN)
	cv.draw_circle(Vector2.ZERO, 2.5, Color(1, 1, 1, 0.8))


## The rosette box: a soft wooden tray with a pink ribbon on its front.
func _paint_box() -> void:
	Things._soft_poly(cv, PackedVector2Array([Vector2(-52, -26), Vector2(52, -26), Vector2(52, 34), Vector2(-52, 34)]), 12.0,
		Color(0, 0, 0, 0.07))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-50, -30), Vector2(50, -30), Vector2(50, 28), Vector2(-50, 28)]), 12.0,
		TRAY_WOOD)
	Things._soft_poly(cv, PackedVector2Array([Vector2(-43, -23), Vector2(43, -23), Vector2(43, 21), Vector2(-43, 21)]), 8.0,
		TRAY_IN)
	cv.draw_line(Vector2(-50, 22), Vector2(50, 22), ACCENT, 6.0)
	cv.draw_circle(Vector2(0, 22), 6.0, ACCENT.darkened(0.1))


## The brush's place: a small round grooming mat with a scalloped edge.
func _paint_brushmat() -> void:
	cv.draw_circle(Vector2(0, 4), 44.0, Color(0, 0, 0, 0.06))
	for k in 14:
		cv.draw_circle(Vector2.from_angle(k * TAU / 14.0) * 36.0, 9.0, Color("9cc9e8").lightened(0.35))
	cv.draw_circle(Vector2.ZERO, 38.0, Color("9cc9e8").lightened(0.2))
	cv.draw_circle(Vector2.ZERO, 30.0, Color("9cc9e8").lightened(0.45))


## The show jump: a pink-and-cream striped pole across the ring (its long side along x), on two little stands.
func _paint_jump() -> void:
	cv.draw_line(Vector2(-58, 6), Vector2(58, 6), Color(0, 0, 0, 0.09), 16.0)
	for k in 8:
		var x0 := -56.0 + k * 14.0
		cv.draw_line(Vector2(x0, 0), Vector2(x0 + 14.0, 0), ACCENT if k % 2 == 0 else Color("fffaf2"), 14.0)
	cv.draw_line(Vector2(-54, -4), Vector2(54, -4), Color(1, 1, 1, 0.35), 3.0)
	for x in [-60.0, 60.0]:
		cv.draw_circle(Vector2(x, 1), 10.0, Color("b8916a"))
		cv.draw_circle(Vector2(x, 0), 9.0, Color("c9a27a"))


## A pennant on a pole (pole at (0, 0), the flag pointing along +y), in this look's colours.
func _paint_pennant(fi: int) -> void:
	var flags: Array = _look()["flags"]
	cv.draw_circle(Vector2(0, 3), 9.0, Color(0, 0, 0, 0.08))
	Things._soft_poly(cv, PackedVector2Array([Vector2(-13, 2), Vector2(13, 2), Vector2(0, 34)]), 3.0, flags[(fi + 1) % flags.size()])
	cv.draw_circle(Vector2.ZERO, 8.0, Color("c9a27a"))
	cv.draw_circle(Vector2(-2, -2), 2.5, Color(1, 1, 1, 0.6))


## The robot's wish (WishCloud) for wish type `w`: pet `a` with its tag `b` ("check"), with a "?" ("ask"), or a photo
## of `a` with the label `b`, glowing ("photo"); `done` of `total` dots.
func _paint_wish(w: String, a: String, b: String, done: int, total: int) -> void:
	var pic := func(_ci: CanvasItem, at: Vector2, r: float) -> void:
		var t := at + Vector2(18, 10)
		if w == "photo":
			var p := at + Vector2(-11, -4)
			_draw_photo(p, r * 0.82)
			Items.draw(cv, _pic(a), p, r * 0.68)
			cv.draw_line(p, t, Color("c9b8a4"), 2.0)
			_draw_tag(t, r * 0.6, b, true)
		else:
			var p := at + Vector2(-11, -4)
			cv.draw_line(p, t, Color("c9b8a4"), 2.0)
			_draw_disc(p, r, Color("fffaf2"), Color("d9c6aa"))
			Items.draw(cv, _pic(a), p + Vector2(0, 1), r * 0.8)
			_draw_tag(t, r * 0.6, b, false)
	WishCloud.paint(cv, pic, done, total)


## What the robot learned, for its thought bubble: the pet the kids last put right, on a string to its right tag
## (a green ring) and a tick; for "ask", its "?" tag, an arrow, then the right one; for "photo", the photo itself.
func _talk_thought() -> Callable:
	var kind := last_kind if last_kind != "" else wish_pic[0]
	var w := wish_type
	var key := "pmis thought %s %s" % [w, kind]
	early_pics([[key, Vector2(70, 70), _paint_thought.bind(w, kind)]])   # (made now, at the wish: a stage change)
	return func(ci: CanvasItem, at: Vector2, r: float):
		Stamp.draw(ci, key, Vector2(70, 70), _stamp_paint.bind(_paint_thought.bind(w, kind)), at, 0.0, Color.WHITE,
			Vector2.ONE * r / 62.4)


func _paint_thought(w: String, kind: String) -> void:
	var green := Color("6fa866")
	if w == "ask":
		var q := Vector2(-32, 22)
		var t := Vector2(32, 22)
		_draw_disc(Vector2(0, -24), 26.0, Color("fffaf2"), Color("d9c6aa"))
		Items.draw(cv, _pic(kind), Vector2(0, -22), 21.0)
		cv.draw_line(q + Vector2(20, 0), t - Vector2(27, 0), Color("b8946a"), 3.0)
		cv.draw_colored_polygon(PackedVector2Array([t - Vector2(21, 0), t - Vector2(29, 6), t - Vector2(29, -6)]), Color("b8946a"))
		_draw_tag(q, 16.0, "?", false)
		cv.draw_arc(t, 19.0, 0, TAU, 24, green, 3.0)
		_draw_tag(t, 16.0, kind, false)
		return
	var p := Vector2(-26, 6)
	var t := Vector2(28, -16)
	cv.draw_line(p, t, Color("c9b8a4"), 2.0)
	if w == "photo":
		_draw_photo(p, 24.0)
		Items.draw(cv, _pic(kind), p, 18.0)
	else:
		_draw_disc(p, 26.0, Color("fffaf2"), Color("d9c6aa"))
		Items.draw(cv, _pic(kind), p + Vector2(0, 2), 21.0)
	cv.draw_arc(t, 22.0, 0, TAU, 24, green, 3.0)
	_draw_tag(t, 18.0, kind, false)
	cv.draw_polyline(PackedVector2Array([Vector2(22, 28), Vector2(28, 35), Vector2(39, 20)]), green, 4.0)
