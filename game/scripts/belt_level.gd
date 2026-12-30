class_name BeltLevel
extends Node2D
## What every belt level shares: the round table, picture cards riding a belt around the edge, the apple and
## not-apple baskets, multi-touch dragging (each finger holds its own card), touches that never move (a cup or
## an elbow) letting go, and starting fresh when nobody has touched the table for a while.
##
## A level extends this and fills in the hooks below: restart, _step, _grabbable, _drop, and so on.

## The level is over. The world starts the next one. (With nobody listening, the level just restarts.)
signal finished
## Nobody touched the table for IDLE_RESET seconds. The world goes back to the first level for new visitors.
signal idle

const CENTRE := Vector2(540, 540)
const TABLE_R := 540.0
const BELT_R := 440.0
const BELT_SPEED := 0.06            # radians per second
const BELT_MIN := 6                 # keep at least this many cards on the belt
const BELT_START := 8
const BASKET_OFFSET := 272.0
const BASKET_R := 88.0
const GRAB_R := 82.0
const TOY_TAP_SECONDS := 0.3   # a piece picked up and let go this quickly ...
const TOY_TAP_MOVE := 22.0      # ... moved less than this, is a toy poke (Card.toy_poke); further, a robot tips
const IDLE_RESET := 600.0         # 10 minutes, as the menu (game.gd IDLE_TO_MENU)
const STUCK_SECONDS := 8.0
const STUCK_R := 14.0
const FLICK_SPEED := 900.0          # px per second: a finger letting go this fast throws its card
const FLICK_REACH := 650.0          # how far a thrown card can fly to a basket
const PURR_AFTER := 0.8             # a finger resting on a robot this long makes it purr
## Turning (the user: "both", the finger resting first so nobody turns things by accident): a finger that touched
## nothing and rests BOARD_HOLD seconds on the rim turns the whole game round the centre when it then drags; resting
## BELT_HOLD seconds on an empty spot of the belt, it turns the belt. One finger turns each at a time, so players
## don't fight over it, and a finger grabbing a card never turns anything. No gliding: it stops when the finger stops.
## A secret: turn the whole game about half way round in one go and the robot gets dizzy.
const BOARD_HOLD := 0.3
const BELT_HOLD := 0.1
const DIZZY_TURN := PI * 0.9        # this much turning in one go (either way) makes the robots dizzy
const RIM_IN := 498.0               # the rim: from here out to the table's edge (nothing to pick up there)
const BELT_BAND := 62.0             # the belt: this far either side of BELT_R
## The tutorial hand (tutorial_hand.gd; the user: on the first level of each world only, "like 10 sec"): when nobody
## has reached a goal for TUTORIAL_AFTER seconds, and nobody has touched the table for TUTORIAL_QUIET seconds (so it
## never interrupts someone trying), a soft hand shows what to do. Any touch fades it at once.
const TUTORIAL_AFTER := 10.0
const TUTORIAL_QUIET := 2.0
## The guided round, "How to play" (the user, 28 Dec 2026, after the one-move demo left a grown-up tester lost: "need
## to show the whole process but not the entire stage ... tutorial drag the food to the microwave, then the user did,
## then the hand pointing to the bell in the middle, then user press the bell, then the bot switch the ingredient,
## then the tutorial need to wait like 10 sec for the user to figure out then the finger shows what to put but need
## the user input"; their picks: the hand shows and a kid does it, each step guided its own way, a world's first level
## only, the words only at the start).
## On a world's first level (_tutorial_on()) the tutorial hand walks the kids through one round: it shows the next
## step (_tutorial_move(), a soft ghost: it never does the step itself) and waits for a kid to do it. While the level
## is still teaching (not _guide_taught(): some kind of step not done yet, usually until the robot has had its first
## turn), the hand shows each step as soon as the table has been quiet for GUIDE_QUIET seconds. After that the kids
## work things out: the hand only hints after TUTORIAL_AFTER seconds without a goal, as it always did. "How to play"
## shows at every seat for GUIDE_WORDS seconds as the first step shows, once per level (_demo_level()); kids' touches
## always count. DEMO_TOUCH is the touch the hand sends when it really plays a move (TutorialHand.play: the checks).
const GUIDE_QUIET := 1.0
const GUIDE_WORDS := 4.0
const DEMO_TOUCH := 1000
## Whether "How to play" shows. Off in headless runs, so the checks see no words (check_guide.gd turns it on).
static var demos := DisplayServer.get_name() != "headless"
## How far the game is turned. Kept from level to level within a world; the menu sets it back to 0.
static var shared_turn := 0.0

var lang := Menu.lang   # the language picked on the menu
## Which of the world's looks this level uses (set by world.gd from the level number; 0 when run on its own).
## One theme per world, each level different so it never looks repetitive (README section 3). World 2 is a fruit
## stall: 0 = morning stall, 1 = market day, 2 = evening market.
var look := 0
var belt: Array[Card] = []
var touches := {}            # touch index -> {pos, anchor, still_since, card, ignored}
var ripples: Array = []      # [pos, age]
var show_baskets := true     # a level without baskets (the fruit shop) turns this off
var basket_glow := [0.0, 0.0]
var basket_wobble := [0.0, 0.0]
var basket_open := [0.0, 0.0]    # 1 while anyone holds a card: the baskets grow a dotted ring to say "drop here"
var basket_hover := [0.0, 0.0]   # 1 while a held card is over this basket: it grows a bit more and fills in
var time := 0.0
var last_touch := 0.0
var phase_time := 0.0
var round_id := 0            # goes up on every restart, so a card still flying from the last round is ignored
var board_turn := 0.0        # how far this level is turned round CENTRE (radians)
var turners := {"board": -1, "belt": -1}   # the finger turning each (-1: nobody)
var _square_tween: Tween     # easing the game to the nearest quarter turn after a kid turned it
var _turn_hint: Node2D
var hand: TutorialHand
var goal_at := 0.0           # when a goal was last reached (or the first level began): the tutorial hand waits from here
var demo := ""               # "words" while "How to play" shows at the start of the guided round, else ""
var banner: HowToPlay        # the "How to play" words
var talk: RobotTalk          # the robot's goal and lesson lines (talk_goal, talk_lesson)
## Lines already said this visit ("<key> <part>"): each is said once, until the menu opens or the table goes idle.
static var talked := {}
var _done_held := false      # _done() waits while the lesson is still being read
var _demo_for: Variant = null   # the level the words last showed for (_demo_level())
var _demo_t := 0.0
var _down := {}              # real fingers this level listens to: touch index -> last position (level frame)
## Speed (measured on the real table, 24 Dec 2026): a level rebuilding all its drawing every frame ran at 8–27 fps.
## So a level's still scenery (table, cloth, rim, decorations: whatever doesn't change from frame to frame) is drawn
## once into `scenery`, a texture under everything else, and only what moves is drawn every frame in _draw.
## A level draws its scenery in _paint_scenery() and says in _scenery_key() what that drawing depends on; when the
## key changes, the scenery is drawn again. All drawing goes to `cv`: the level itself, or the scenery while it is
## painted, so the same helpers serve both.
var cv: CanvasItem = self
var scenery: Baked
var _scenery_was: Variant = null


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("1b2a2f"))
	add_child(Sfx.new())
	scenery = Baked.new(_paint_scenery_on)
	scenery.ring = Vector2(0.0, 548.0)   # only the round table: the corners are off the round screen (GPU time)
	scenery.show_behind_parent = true   # under the level's own drawing (and so under everything)
	add_child(scenery)
	set_board_turn(shared_turn)
	_turn_hint = Node2D.new()
	_turn_hint.z_index = 50
	_turn_hint.draw.connect(_draw_turn_hint)
	add_child(_turn_hint)
	hand = TutorialHand.new()
	add_child(hand)
	hand.pressed.connect(func(p: Vector2):
		_touch_down(DEMO_TOUCH, p)
		if touches.has(DEMO_TOUCH):
			touches[DEMO_TOUCH]["screen"] = to_global(p))
	hand.dragged.connect(func(p: Vector2): _touch_move(DEMO_TOUCH, p))
	hand.released.connect(func(p: Vector2): _touch_up(DEMO_TOUCH, p, false))
	banner = HowToPlay.new()
	banner.lang = lang
	add_child(banner)
	talk = RobotTalk.new()
	talk.lang = lang
	add_child(talk)


## Turns the whole level round the centre of the table (its children turn with it, and touches are turned back
## into the level's own coordinates, so every level works unchanged).
func set_board_turn(a: float) -> void:
	board_turn = fmod(a, TAU)
	shared_turn = board_turn
	rotation = board_turn
	position = CENTRE - CENTRE.rotated(board_turn)


# ---------------------------------------------------------------- hooks for each level

## Draw the still scenery here, with cv.draw_* (see `scenery`). Only what looks the same every frame until
## _scenery_key() changes: no time-based motion, nothing a touch changes. It sits under everything the level draws.
func _paint_scenery() -> void:
	pass


## Everything _paint_scenery() depends on (look, level, players and seats, language...). When it changes, the
## scenery is drawn again (about one slow frame, so keep it to things that change rarely).
func _scenery_key() -> Array:
	return [look, lang, Players.count, Players.seats.duplicate()]


func _paint_scenery_on(ci: CanvasItem) -> void:
	cv = ci
	_paint_scenery()
	cv = self
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Draws a moving thing as a stamp (see Stamp): `fn` draws it on cv, centred on (0, 0), inside the box -half..half,
## without draw_set_transform. Its shapes are drawn once into a texture, then shown at `at`, turned by `rot`, with one
## draw command a frame. `key` must change whenever the picture would (put its colour, kind, state... into it).
func stamp(key: String, half: Vector2, fn: Callable, at: Vector2, rot := 0.0, modulate := Color.WHITE) -> void:
	Stamp.draw(cv, key, half, _stamp_paint.bind(fn), at, rot, modulate)


func _stamp_paint(ci: CanvasItem, fn: Callable) -> void:
	var was := cv
	cv = ci
	fn.call()
	cv = was


var _early: Array = []        # pictures still to make as the level opens (see early_pics)
var _early_made: Array = []   # keys early_pics started, so a level closed meanwhile leaves none half made
const EARLY_PER_FRAME := 12   # many a frame: a page is redrawn once a frame however many go on it (see Stamp)


## Pictures this level shows during play that would otherwise first be made then (a missed frame on the table, 29 Dec
## 2026): [key, half, fn] each, as for stamp(). They are made unseen as the level opens (make_early_pics, from the
## level's _draw), where a hitch is allowed, and kept while the level is there.
func early_pics(pics: Array) -> void:
	_early.append_array(pics)
	if not tree_exiting.is_connected(_forget_early):
		tree_exiting.connect(_forget_early)


var _early_cards: Array[Card] = []   # cards (never shown) whose pictures are still being made (see early_cards)


## Like early_pics, for cards this level will deal during play: their pictures (resting and lifted, Card.premake)
## are made as the level opens. Pass cards made for this (never shown, not in the tree); they are freed when done.
func early_cards(cards: Array) -> void:
	for c in cards:
		_early_cards.append(c)
	if not tree_exiting.is_connected(_forget_early):
		tree_exiting.connect(_forget_early)


## Call first thing in the level's _draw: makes up to EARLY_PER_FRAME of early_pics' and early_cards' pictures.
func make_early_pics() -> void:
	if _early.is_empty() and _early_cards.is_empty():
		return
	Stamp.allow_more(EARLY_PER_FRAME)
	var started := 0
	var still: Array[Card] = []
	for c in _early_cards:
		if started < EARLY_PER_FRAME:
			started += c.premake(cv, self)
		if c.premade():
			c.free()
		else:
			still.append(c)
	_early_cards = still
	while not _early.is_empty() and started < EARLY_PER_FRAME:
		var pic: Array = _early[0]
		if not Stamp.has(pic[0]):
			Stamp.draw(cv, pic[0], pic[1], _stamp_paint.bind(pic[2]), CENTRE, 0.0, Color(1, 1, 1, 0))   # unseen
			if not Stamp.has(pic[0]):
				return   # this frame's limit was used up elsewhere: next frame
			started += 1
			_early_made.append(pic[0])
		if not Stamp._keep.has(pic[0]):   # (one kept for good stays so)
			Stamp.keep(pic[0], self)
		_early.pop_front()


func _forget_early() -> void:
	for key in _early_made:   # its painter needs this level: a half-made one would stay blank
		if Stamp.has(key) and not Stamp.is_ready(key):
			Stamp.forget(key)
	_early_made.clear()
	for c in _early_cards:   # (their painters are these cards)
		if is_instance_valid(c):
			for key in c._premake_keys():
				if Stamp.has(key) and not Stamp.is_ready(key):
					Stamp.forget(key)
			c.free()
	_early_cards.clear()


## Start the level from the beginning.
func restart() -> void:
	pass


## Called every frame after the shared work, to run the level's own phases.
func _step(_delta: float) -> void:
	pass


## The cards a finger may pick up right now.
func _grabbable() -> Array[Card]:
	return []


## The state a card takes while a finger holds it.
func _held_state(_c: Card) -> String:
	return "held"


## A card was let go over basket `b` (0 = apple, 1 = not apple, -1 = no basket).
func _drop(_c: Card, _b: int) -> void:
	pass


## A finger touched the table at `p` (turn the robots towards it).
func _on_touch(_p: Vector2) -> void:
	pass


## A finger holding a card is at `p` (the robots watch the card).
func _on_hold(_p: Vector2) -> void:
	pass


## A tap that didn't pick up a card. Return true if the level used it (e.g. a robot was poked).
func _tap(_p: Vector2) -> bool:
	return false


## Whether anything has happened since the start, so an idle table is worth resetting.
func _has_progress() -> bool:
	return true


## Whether the tutorial hand may help now: only on the first level of a world, while it is being played (not during a
## dance or the robot's turn). Off by default.
func _tutorial_on() -> bool:
	return false


## What the tutorial hand shows now (see tutorial_hand.gd): {"from", "to"} to drag, {"at"} to tap, {"path"} to trace,
## and optionally "card" (it squishes as the hand presses it). Empty: nothing to show right now.
func _tutorial_move() -> Dictionary:
	return {}


## Whether the game is being played right now (not a dance, the robot's turn or a level change): the tutorial hand,
## the guided round and its hints, may only show a move then. A level overrides this; its _tutorial_on() adds "first level".
func _hand_ready() -> bool:
	return true


## Which level is being played: anything that names it (a number), or null (the repeating top stage). The guided
## round's words show once for each new value (see GUIDE_QUIET). Off by default.
func _demo_level() -> Variant:
	return null


## Whether the guided round has taught every kind of step (see GUIDE_QUIET): from then on the hand only hints after
## TUTORIAL_AFTER seconds without a goal. A level overrides this; by default there is nothing to teach.
func _guide_taught() -> bool:
	return true


## A level calls this whenever the players reach a goal (a step of what the level asks for): the hand waits again.
func goal_reached() -> void:
	goal_at = time
	Team.star()   # team play: a star in the jar shared with other tables (scripts/team.gd)


# ---------------------------------------------------------------- shared helpers

func basket_pos(apple: bool) -> Vector2:
	return CENTRE + Vector2(-BASKET_OFFSET if apple else BASKET_OFFSET, 0)


## Which basket a point is over: 0 = apple, 1 = not apple, -1 = none.
func basket_at(p: Vector2) -> int:
	if p.distance_to(basket_pos(true)) <= BASKET_R * 1.15:
		return 0
	if p.distance_to(basket_pos(false)) <= BASKET_R * 1.15:
		return 1
	return -1


## Rotation that makes a card at `p` read upright for someone standing at the nearest edge.
func facing(p: Vector2) -> float:
	return (p - CENTRE).angle() - PI / 2.0 if p.distance_to(CENTRE) > 1.0 else 0.0


## The level is done: let the world move on, or start again if this level runs on its own. While the robot's lesson
## is still being read, it waits for it (_process), so nobody misses the point of the level.
func _done() -> void:
	if talk != null and talk.reading():
		_done_held = true
		return
	_done_held = false
	if finished.get_connections().is_empty():
		restart()
	else:
		finished.emit()


# ---------------------------------------------------------------- the robot's goal and lesson lines
# The user, 29 Dec 2026 (from a review: "ai driven, very brief context, what is the point, does the kid learn what is
# the game about"): the robot says what each level is for as it opens, and what AI idea it showed when it is won, in
# a speech bubble at every seat, with a thought bubble of what it learned (RobotTalk; the words: TalkLines).
# A level calls talk_pictures(key) as it opens, talk_goal(key) when play starts and talk_lesson(key, picture) when
# it is won. Keys: "<world id>.<level>" ("top" for the stage that repeats).

## Pick level `key`'s wording and make the pictures of its two lines as the level opens (early_pics), so neither is
## made during play. `names`: this round's things for the lines' {slots} (TalkLines.text), known now. `later`: names
## the lesson may add once the kids have played (a rule they chose), one set per maybe; each one's lesson is made now.
## `parts`: more of the level's lines it may say during play (TalkLines parts other than goal and lesson), made now too.
func talk_pictures(key: String, names := {}, later := [], parts := []) -> void:
	var need := names.duplicate()
	if not later.is_empty():
		need.merge(later[0])
	var fit := TalkLines.fitting(key, need)
	var i: int = fit[_talk_rng.randi() % fit.size()] if not fit.is_empty() else 0
	_talk_pick[key] = {"i": i, "names": names}
	if not RobotTalk.on or (talked.has(key + " goal") and talked.has(key + " lesson")):
		return   # (both said already: a top stage starting again needs no pictures, nor the hitch of making them)
	var texts := [_talk_text(key, "goal"), _talk_text(key, "lesson")]
	if not talked.has(INTRO):
		texts.append(TalkLines.text(INTRO, "say", lang))
	for part in parts:
		texts.append(_talk_text(key, part))
	for more in later:
		texts.append(_talk_text(key, "lesson", more))
	var pics := []
	for pic in talk.pictures(texts):
		var paint: Callable = pic[2]
		pics.append([pic[0], pic[1], func(): paint.call(cv)])
	early_pics(pics)


## The robot says what level `key` is for (once this visit). The first time in a visit, it first says what it is
## (the intro: "I'm an AI. I learn from examples.", with a picture of examples going in and an answer coming out).
func talk_goal(key: String) -> void:
	if talk != null and not talked.has(INTRO):
		talked[INTRO] = true
		talk.say(TalkLines.text(INTRO, "say", lang), _intro_thought, INTRO_SECONDS)
	_talk(key, "goal", Callable())


## A line the level says during play (a TalkLines part of `key` other than goal and lesson; once this visit). Its
## picture must be made as the level opens: list the part in talk_pictures' `parts`.
func talk_part(key: String, part: String, thought := Callable()) -> void:
	_talk(key, part, thought)


## The intro (the user, 29 Dec 2026: kids learn what AI is, how to use it and how to teach it; picked "a short intro,
## once"): said before the first question of a visit (talked is cleared when a table is left alone).
const INTRO := "intro"
const INTRO_SECONDS := 5.0


## The intro's thought picture, playing out in a loop of INTRO_LOOP seconds: three examples (two apples and a
## pear-green one) glide one after another into a little robot face, its eyes light up, and a tick comes out. Plain
## shapes drawn each frame (no stamps), gliding smoothly (no steps or flicker).
const INTRO_LOOP := 2.6
static func _intro_thought(ci: CanvasItem, c: Vector2, r: float) -> void:
	var t := fmod(Time.get_ticks_msec() / 1000.0, INTRO_LOOP) / INTRO_LOOP   # 0..1 through the loop
	var ink := Color("4d3a2c")
	var head := c + Vector2(r * 0.05, 0)
	# The examples: start on the left, each glides in turn into the robot and is gone.
	var cols := [Color("df5454"), Color("9ccb69"), Color("ec8a5a")]
	for i in 3:
		var start := c + Vector2(-r * 0.78, (i - 1) * r * 0.42)
		var k := clampf((t - i * 0.15) / 0.3, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		if k >= 1.0:
			continue
		var p := start.lerp(head + Vector2(-r * 0.2, 0), k)
		var s := r * 0.16 * (1.0 - 0.6 * k)
		ci.draw_circle(p, s, cols[i])
		ci.draw_line(p + Vector2(0, -s), p + Vector2(s * 0.3, -s * 1.5), Color("8c6a4a"), maxf(1.5, s * 0.22))
	# The robot: a round blue head with an antenna; its eyes glow once it has seen the examples.
	var learned := smoothstep(0.55, 0.7, t)
	ci.draw_circle(head, r * 0.34, Color("9cc9e8"))
	ci.draw_line(head + Vector2(0, -r * 0.34), head + Vector2(0, -r * 0.5), Color("7fb0d6"), 3.0)
	ci.draw_circle(head + Vector2(0, -r * 0.52), r * 0.07, Color("f2b632").lerp(Color("f7d46b"), learned))
	for sx in [-1.0, 1.0]:
		ci.draw_circle(head + Vector2(sx * r * 0.12, -r * 0.04), r * 0.06, ink.lerp(Color("f2b632"), learned))
	ci.draw_arc(head + Vector2(0, r * 0.08), r * 0.1, 0.3, PI - 0.3, 10, ink, 2.0)
	# The answer: a green tick that grows out on the right.
	var a := smoothstep(0.68, 0.82, t) * (1.0 - smoothstep(0.94, 1.0, t))
	if a > 0.0:
		var o := c + Vector2(r * 0.72, 0)
		var col := Color("6fa866", a)
		ci.draw_circle(o, r * 0.22, Color("dff0da", a))
		ci.draw_polyline(PackedVector2Array([o + Vector2(-0.11, 0.0) * r, o + Vector2(-0.03, 0.09) * r,
			o + Vector2(0.12, -0.1) * r]), col, 4.0)
	# Little arrows between them, so the order reads: examples, then the robot, then the answer.
	for x in [-0.44, 0.48]:
		var q := c + Vector2(x * r, r * 0.55)
		ci.draw_line(q + Vector2(-r * 0.1, 0), q + Vector2(r * 0.08, 0), Color("c79a6b"), 2.5)
		ci.draw_colored_polygon(PackedVector2Array([q + Vector2(r * 0.12, 0), q + Vector2(r * 0.05, -r * 0.05),
			q + Vector2(r * 0.05, r * 0.05)]), Color("c79a6b"))


## The robot says what AI idea level `key` showed (once this visit). `thought`: Callable(ci, centre, radius) drawing
## what it learned, from what the kids did, inside its thought bubble; or none. `names`: the round's things learned in
## play (one of talk_pictures' `later`), added to those it opened with.
func talk_lesson(key: String, thought := Callable(), names := {}) -> void:
	_talk(key, "lesson", thought, names)


## This level's things for its lines' {slots} (TalkLines.NAMES ids or {en, ms, zh}), known as it starts; a level
## overrides this (the user: "the stage should be apple then it should display the question of what is apple").
func _talk_names() -> Dictionary:
	return {}


## Names the lesson may add once the kids have played, one Dictionary per maybe (BeltLevel.talk_pictures `later`).
func _talk_later() -> Array:
	return []


## Which of _talk_later's names came true, as the level is won; {} if none.
func _talk_won_names() -> Dictionary:
	return {}


var _talk_pick := {}   # key -> {i: the wording picked as the level opened, names: its things}
## Its own dice, so picking a wording never changes the rounds the game's random picks make.
static var _talk_rng := RandomNumberGenerator.new()


## Level `key`'s `part` in the wording picked as it opened, with its names (and `more`).
func _talk_text(key: String, part: String, more := {}) -> String:
	var pick: Dictionary = _talk_pick.get(key, {"i": 0, "names": {}})
	var names: Dictionary = pick["names"].duplicate()
	names.merge(more, true)
	var t := TalkLines.text(key, part, lang, pick["i"], names)
	if t.contains("{"):
		for i in TalkLines.fitting(key, names):
			return TalkLines.text(key, part, lang, i, names)
		return ""
	return t


func _talk(key: String, part: String, thought: Callable, more := {}) -> void:
	var id := key + " " + part
	if talked.has(id) or talk == null:
		return
	talked[id] = true
	talk.say(_talk_text(key, part, more), thought)


## Once a frame: the bubbles' tails follow the robot, and a level that was done goes on once its lesson is read.
func _update_talk() -> void:
	if talk == null:
		return
	if talk.busy():
		var rs := _robots()
		if not rs.is_empty():
			talk.speaker = rs[0].position
	if _done_held and not talk.reading():
		_done()


func _new_card(item: Dictionary, at: Vector2) -> Card:
	var c := Card.new()
	c.item = item
	c.position = at
	c.target_pos = at
	c.snap_rotation(facing(at))
	add_child(c)
	return c


## Empties the belt and the hands, then deals a fresh belt.
func _reset_belt() -> void:
	round_id += 1
	for c in belt:
		c.queue_free()
	belt.clear()
	for t in touches.values():
		t["card"] = null
	for i in BELT_START:
		_spawn_belt_card(i * TAU / BELT_START)


## Cards on the belt shrink away (the level moves on to something else).
func _clear_belt() -> void:
	for c in belt:
		c.tweened = true
		var tw := create_tween()
		tw.tween_property(c, "scale", Vector2.ZERO, 0.4)
		tw.tween_callback(c.queue_free)
	belt.clear()


func _spawn_belt_card(angle: float) -> void:
	var apples := 0
	var kinds_on_belt := []
	for c in belt:
		kinds_on_belt.append(c.item["kind"])
		if c.item["apple"]:
			apples += 1
	var others := belt.size() - apples
	var want_apple := randf() < 0.5
	if apples < 2:
		want_apple = true
	elif others < 2:
		want_apple = false
	var kind := _pick_kind(want_apple, kinds_on_belt)
	var at := CENTRE + Vector2.from_angle(angle) * BELT_R
	var c := _new_card(Items.make(kind), at)
	c.belt_angle = angle
	c.scale = Vector2.ONE * 0.1
	belt.append(c)


## Which kind of card the belt gets next: a random one of the wanted label, not already on the belt if possible.
## A level can override this to steer the belt.
func _pick_kind(want_apple: bool, kinds_on_belt: Array) -> String:
	var pool := Items.kinds(want_apple)
	pool.shuffle()
	for k in pool:
		if not k in kinds_on_belt:
			return k
	return pool[0]


## Turns the belt, and tops it up with new cards when `refill` is on.
func _move_belt(delta: float, refill: bool) -> void:
	for c in belt:
		if c.state == "belt":
			c.belt_angle += BELT_SPEED * delta
			c.target_pos = CENTRE + Vector2.from_angle(c.belt_angle) * BELT_R
			c.target_rot = c.belt_angle - PI / 2.0
	if refill and belt.size() < BELT_MIN:
		_spawn_belt_card(_belt_gap())


## The middle of the biggest empty gap on the belt, so new cards don't land on top of others.
func _belt_gap() -> float:
	var angles: Array[float] = []
	for c in belt:
		if c.state == "belt":
			angles.append(fposmod(c.belt_angle, TAU))
	if angles.is_empty():
		return randf() * TAU
	angles.sort()
	var best := 0.0
	var best_gap := -1.0
	for i in angles.size():
		var a: float = angles[i]
		var b: float = angles[(i + 1) % angles.size()] + (TAU if i == angles.size() - 1 else 0.0)
		if b - a > best_gap:
			best_gap = b - a
			best = a + (b - a) / 2.0
	return best


func _card_at(p: Vector2) -> Card:
	var held := []
	for t in touches.values():
		if t["card"] != null:
			held.append(t["card"])
	var best: Card = null
	var best_d := GRAB_R
	for c in _grabbable():
		if c in held or c.tweened:
			continue
		var d := p.distance_to(c.position)
		if d <= best_d:
			best_d = d
			best = c
	return best


func _any_held() -> bool:
	for t in touches.values():
		if t["card"] != null and is_instance_valid(t["card"]):
			return true
	return false


func _fly(c: Card, to: Vector2, done: Callable) -> void:
	c.tweened = true
	c.state = "flying"
	var rid := round_id
	var tw := create_tween().set_parallel()
	tw.tween_property(c, "position", to, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(c, "scale", Vector2.ONE * 0.5, 0.28)
	tw.chain().tween_callback(func():
		if rid == round_id:
			Sfx.play("drop")
			done.call()
		elif is_instance_valid(c):
			c.queue_free())


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			if e.index == DEMO_TOUCH:   # (the hand's own touch, when it plays a move for real)
				return
			_down[e.index] = to_local(e.position)
			_touch_down(e.index, to_local(e.position))
			if touches.has(e.index):
				touches[e.index]["screen"] = e.position
		else:
			if not _down.has(e.index):
				return
			_down.erase(e.index)
			_end_turn(e.index)
			_touch_up(e.index, to_local(e.position), e.canceled)
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if not _down.has(d.index):
			return
		_down[d.index] = to_local(d.position)
		if touches.has(d.index):
			touches[d.index]["screen"] = d.position
		if _turn_drag(d.index, d.position):
			return
		_touch_move(d.index, to_local(d.position))


# ---------------------------------------------------------------- turning the game and the belt

## A finger that touched nothing and has rested (BOARD_HOLD, BELT_HOLD seconds): on the rim it gets ready to turn the game, on an
## empty spot of the belt the belt (if nobody else is turning that).
func _check_turning() -> void:
	for idx in touches:
		var t: Dictionary = touches[idx]
		if idx == DEMO_TOUCH or t.has("turn") or not t.get("free", false) or t["ignored"]:
			continue
		var p: Vector2 = t["pos"]
		var r := p.distance_to(CENTRE)
		var rested: float = time - t["still_since"]
		var what := ""
		# The whole game turns only with one player: with more, it would carry every kid's slice away from them.
		if r >= RIM_IN and turners["board"] < 0 and rested >= BOARD_HOLD and Players.can_turn():
			what = "board"
		elif absf(r - BELT_R) <= BELT_BAND and r < RIM_IN and turners["belt"] < 0 and not belt.is_empty() \
				and _card_at(p) == null and rested >= BELT_HOLD:
			what = "belt"
		if what == "":
			continue
		t["turn"] = what
		if what == "board" and _square_tween:
			_square_tween.kill()   # a kid turns it again before it finished squaring up
		t["turn_angle"] = ((t["screen"] as Vector2) - CENTRE).angle() if what == "board" else (p - CENTRE).angle()
		t["spun"] = 0.0
		turners[what] = idx
		Sfx.play("boop", 0.8)


## A turning finger moved: the game (or the belt) follows it round the centre. Returns true if it was turning.
func _turn_drag(index: int, screen: Vector2) -> bool:
	if not touches.has(index) or not touches[index].has("turn"):
		return false
	var t: Dictionary = touches[index]
	last_touch = time
	if t["turn"] == "board":
		if screen.distance_to(CENTRE) > 60.0:
			var a := (screen - CENTRE).angle()
			var da := wrapf(a - float(t["turn_angle"]), -PI, PI)
			set_board_turn(board_turn + da)
			t["turn_angle"] = a
			t["spun"] = float(t["spun"]) + da
			if absf(t["spun"]) >= DIZZY_TURN:   # the secret: half way round in one go
				t["spun"] = 0.0
				for r in _robots():
					r.set_mood("dizzy", 2.5)
	else:
		var p := to_local(screen)
		if p.distance_to(CENTRE) > 60.0:
			var a := (p - CENTRE).angle()
			var da := wrapf(a - float(t["turn_angle"]), -PI, PI)
			for c in belt:
				if c.state == "belt" and not c.tweened:
					c.belt_angle += da
					c.target_pos = CENTRE + Vector2.from_angle(c.belt_angle) * BELT_R
					c.target_rot = c.belt_angle - PI / 2.0
			t["turn_angle"] = a
	t["pos"] = to_local(screen)
	return true


func _end_turn(index: int) -> void:
	for k in turners:
		if turners[k] == index:
			turners[k] = -1
			if k == "board":
				_square_up()


## After a kid turns the whole game, it eases (gently, no snap) to the nearest quarter turn, so it always ends up
## square on the table, never crooked.
func _square_up() -> void:
	var to := snappedf(board_turn, PI / 2.0)
	if is_equal_approx(to, board_turn):
		return
	_square_tween = create_tween()
	_square_tween.tween_method(set_board_turn, board_turn, to, 0.35) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## A soft glow under a finger that is turning something (drawn on top of the level, turning with it).
func _draw_turn_hint() -> void:
	for k in turners:
		var idx: int = turners[k]
		if idx < 0 or not touches.has(idx):
			continue
		var a := ((touches[idx]["pos"] as Vector2) - CENTRE).angle()
		if k == "board":
			_turn_hint.draw_arc(CENTRE, TABLE_R - 14.0, a - 0.35, a + 0.35, 24, Color(1, 1, 1, 0.55), 22.0)
		else:
			_turn_hint.draw_arc(CENTRE, BELT_R, a - 0.25, a + 0.25, 24, Color(1, 1, 1, 0.3), BELT_BAND * 2.0)


func _touch_down(index: int, p: Vector2) -> void:
	last_touch = time
	if p.distance_to(CENTRE) > TABLE_R:
		return   # outside the visible circle
	var t := {"pos": p, "anchor": p, "still_since": time, "card": null, "ignored": false,
		"vel": Vector2.ZERO, "vel_pos": p, "vel_at": time}   # vel: how fast the finger moves, for throwing
	t["down_at"] = time   # toy pokes (a quick tap on a piece) and the roly-poly robot: when and where it began
	t["toy_from"] = p
	touches[index] = t
	_on_touch(p)
	var c := _card_at(p)
	if c != null:
		t["card"] = c
		c.state = _held_state(c)
		c.follow = 30.0
		c.target_scale = 1.15
		c.wobble = 0.0
		c.z_index = 10
		c.lifted = true
		c.squish()
		Sfx.play("pop")
		_on_hold(p)
		return
	for r in _robots():   # a finger on a robot: dragged, it tips the robot like a roly-poly toy (Robot.lean_to)
		if p.distance_to(r.position) <= Robot.BODY_R:
			t["robot"] = r
			break
	if _tap(p):
		return
	# Everything answers a poke (Pok Pok): cards that can't be picked up now, and the robots' memory pictures.
	if _poke_at(p):
		return
	var b := basket_at(p)
	if b >= 0:
		if b < basket_wobble.size():   # (the shop's customer spots go up to 4; only the two baskets wobble)
			basket_wobble[b] = 0.5
		Sfx.play("poke", 0.7)
		return
	t["free"] = true   # it touched nothing: resting here, it may turn the game or the belt
	ripples.append([p, 0.0])
	Sfx.play("tap")


func _touch_move(index: int, p: Vector2) -> void:
	if not touches.has(index):
		return
	var t: Dictionary = touches[index]
	if t["ignored"]:
		return
	last_touch = time
	t["pos"] = p
	var dt: float = time - t["vel_at"]
	if dt > 0.1:
		# The finger had paused: start measuring its speed again from here.
		t["vel"] = Vector2.ZERO
		t["vel_pos"] = p
		t["vel_at"] = time
	elif dt >= 1.0 / 120.0:
		t["vel"] = (t["vel"] as Vector2).lerp((p - t["vel_pos"]) / dt, 0.6)
		t["vel_pos"] = p
		t["vel_at"] = time
	if p.distance_to(t["anchor"]) > STUCK_R:
		t["anchor"] = p
		t["still_since"] = time
	var rb: Variant = t.get("robot")   # (untyped: it may have been freed)
	if rb != null and is_instance_valid(rb) and p.distance_to(t["toy_from"]) > TOY_TAP_MOVE:
		rb.lean_to(p)
	var c: Card = t["card"]
	if c != null and is_instance_valid(c):
		c.target_pos = p
		c.target_rot = facing(p)
		_on_hold(p)


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	if not touches.has(index):
		return
	var t: Dictionary = touches[index]
	touches.erase(index)
	var rb: Variant = t.get("robot")   # (untyped: it may have been freed)
	if rb != null and is_instance_valid(rb):
		rb.let_go()
	var c: Card = t["card"]
	if c == null or not is_instance_valid(c):
		return
	# Picked up and let go at once, where it was: a toy poke (Card.toy_poke), after the level has handled the drop.
	var poked: bool = not canceled and not t["ignored"] and time - float(t.get("down_at", -10.0)) < TOY_TAP_SECONDS \
		and p.distance_to(t.get("toy_from", p)) < TOY_TAP_MOVE
	_release(c)
	var b := -1 if canceled or t["ignored"] else basket_at(p)
	# A quick flick toward a basket throws the card into it.
	if b < 0 and not canceled and not t["ignored"] and time - t["vel_at"] < 0.12:
		b = _flick_target(p, t["vel"])
	_drop(c, b)
	if poked and is_instance_valid(c) and c.toy_poke() != "":
		return   # (its own sound)
	if is_instance_valid(c) and c.state != "flying":
		Sfx.play("back")


## Puts a card down after a finger lets go of it.
func _release(c: Card) -> void:
	c.z_index = 0
	c.lifted = false
	c.squish(0.6)
	c.follow = 12.0
	c.target_scale = 1.0


# ---------------------------------------------------------------- frame

func _process(delta: float) -> void:
	time += delta
	phase_time += delta
	for i in 2:
		basket_glow[i] = maxf(0.0, basket_glow[i] - delta * 1.5)
		basket_wobble[i] = maxf(0.0, basket_wobble[i] - delta)
	for r in ripples:
		r[1] += delta
	ripples = ripples.filter(func(r): return r[1] < 0.6)
	_check_stuck_touches()
	for k in turners:   # a turning finger that is gone, or ignored as stuck, stops turning
		if turners[k] >= 0 and (not touches.has(turners[k]) or touches[turners[k]]["ignored"]):
			turners[k] = -1
	_check_turning()
	if _turn_hint != null:
		_turn_hint.queue_redraw()
	_update_basket_hints(delta)
	_check_purring()
	_step(delta)
	_update_talk()
	_update_tutorial(delta)
	# Nobody has touched for a while: start fresh for the next visitors.
	if time - last_touch > IDLE_RESET and _has_progress():
		last_touch = time
		_demo_for = null   # the next visitors see "How to play" again
		talked.clear()     # and hear the robot's lines again
		talk.clear()
		if idle.get_connections().is_empty():
			restart()
		else:
			idle.emit()
	var key := _scenery_key()
	if _scenery_was == null:
		_scenery_was = key   # the first drawing is already on its way (Baked draws when it starts)
	elif key != _scenery_was:
		_scenery_was = key
		scenery.rebake()
	queue_redraw()


## The tutorial hand: the guided round on a world's first level (see GUIDE_QUIET). While the level is teaching, the
## hand shows the next step once the table has been quiet for a moment; after that, only after TUTORIAL_AFTER seconds
## without a goal. Off the first level (or between its steps) the wait starts again from zero.
func _update_tutorial(delta: float) -> void:
	if hand == null or hand.real:   # (playing a move for real: the checks)
		return
	if demo == "words":
		_demo_t += delta
		if _demo_t >= GUIDE_WORDS:
			demo = ""
			banner.on = false
	if not _tutorial_on() or talk.reading():   # (the robot's goal line first, then "How to play" and the hand)
		goal_at = time
		hand.showing = false
		return
	var teaching := not _guide_taught()
	var calm := GUIDE_QUIET if teaching else TUTORIAL_QUIET
	var quiet := touches.values().all(func(t): return t["ignored"]) and time - last_touch >= calm
	var m: Dictionary = _tutorial_move() if quiet and (teaching or time - goal_at >= TUTORIAL_AFTER) else {}
	if m.is_empty():
		hand.showing = false
		return
	hand.set_move(m)
	hand.showing = true
	var lv: Variant = _demo_level()
	if teaching and demos and lv != _demo_for:   # the round's first step: "How to play" at every seat, once
		_demo_for = lv
		demo = "words"
		_demo_t = 0.0
		banner.on = true


## While anyone holds a card, both baskets open up; the one under a held card opens a bit more.
func _update_basket_hints(delta: float) -> void:
	var holding := false
	var over := [false, false]
	for t in touches.values():
		var c: Card = t["card"]
		if c == null or not is_instance_valid(c):
			continue
		holding = true
		var b := basket_at(t["pos"])
		if b >= 0:
			over[b] = true
	for i in 2:
		basket_open[i] = move_toward(basket_open[i], 1.0 if holding else 0.0, delta * 4.0)
		basket_hover[i] = move_toward(basket_hover[i], 1.0 if over[i] else 0.0, delta * 8.0)


## The robots in this level (any child that is a Robot).
func _robots() -> Array[Robot]:
	var out: Array[Robot] = []
	for ch in get_children():
		if ch is Robot:
			out.append(ch)
	return out


## A poke on a card no finger can pick up right now (it squishes and wiggles, and is never picked up), or on a
## robot's memory picture (it hops, and the robot looks at it). Returns true if something was poked.
func _poke_at(p: Vector2) -> bool:
	var best: Card = null
	var best_d := GRAB_R
	for ch in get_children():
		var c := ch as Card
		if c == null or c.tweened:
			continue
		var d := p.distance_to(c.position)
		if d <= best_d:
			best_d = d
			best = c
	if best != null:
		if best.toy_poke() == "":   # it answers in its own way (Card.toy_poke)
			best.poke()
			Sfx.play("poke")
		return true
	for r in _robots():
		var i := r.memory_at(p)
		if i >= 0:
			r.poke_memory(i)
			return true
	return false


## The basket a flick at `p` with velocity `vel` is aimed at, or -1. The card must be moving toward the basket
## fast enough, and the basket must be within FLICK_REACH along that line.
func _flick_target(p: Vector2, vel: Vector2) -> int:
	if vel.length() < FLICK_SPEED:
		return -1
	var dir := vel.normalized()
	var best := -1
	var best_along := FLICK_REACH
	for b in 2:
		var to := basket_pos(b == 0) - p
		var along := to.dot(dir)
		if along <= 0.0 or along > best_along:
			continue
		if absf(to.cross(dir)) <= BASKET_R * 1.4:
			best_along = along
			best = b
	return best


## A finger resting on a robot (not holding a card) makes it purr, unless it is busy or napping.
func _check_purring() -> void:
	for t in touches.values():
		if t["ignored"] or t["card"] != null or time - t["still_since"] < PURR_AFTER:
			continue
		for r in _robots():
			if (t["pos"] as Vector2).distance_to(r.position) <= Robot.BODY_R and r.mood() in ["idle", "giggle", "purr"]:
				r.set_mood("purr", 0.3)


## A touch that hasn't moved for a long time is probably a cup or an elbow: let go of its card and ignore it.
func _check_stuck_touches() -> void:
	for t in touches.values():
		if t["ignored"] or time - t["still_since"] < STUCK_SECONDS:
			continue
		t["ignored"] = true
		var c: Card = t["card"]
		t["card"] = null
		if c != null and is_instance_valid(c):
			_release(c)
			_drop(c, -1)


# ---------------------------------------------------------------- drawing

## The round table (soft crayon style, README section 3), dressed as world 2's fruit stall: a wooden rim, a gingham
## cloth in the middle, the belt (wooden slats, or a striped awning), the edge decoration of this level's `look`,
## then the baskets and the touch ripples. Only the belt moves; the decorations stay still, so nothing flickers.
func _draw_table() -> void:
	cv.draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	# A faint gingham tablecloth in the middle: peach, sky blue or sun yellow (see `look`).
	_draw_cloth([Color("f6b48f"), Color("9cc9e8"), Color("f7d46b")][look % 3])
	# The table's wooden rim, with long grain strips that take turns light and dark.
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	if look % 3 == 0:
		# The belt: a wooden band with slats that move with the cards.
		cv.draw_arc(CENTRE, BELT_R, 0, TAU, 128, Color("e8d6bc"), 132.0)
		for i in 48:
			var a := i * TAU / 48.0 + time * BELT_SPEED
			var dir := Vector2.from_angle(a)
			cv.draw_line(CENTRE + dir * (BELT_R - 58), CENTRE + dir * (BELT_R + 58), Color("dfcaab"), 6.0)
	else:
		# The belt as a striped market-stall awning (blue or peach and cream), moving with the cards.
		cv.draw_arc(CENTRE, BELT_R, 0, TAU, 128, Color("f7efe3"), 132.0)
		var stripe := Color("cfe3f1") if look % 3 == 1 else Color("f8d5bf")
		for i in 24:
			var a := i * TAU / 24.0 + time * BELT_SPEED
			cv.draw_arc(CENTRE, BELT_R, a, a + TAU / 48.0, 8, stripe, 132.0)
	for side in [-1.0, 1.0]:
		cv.draw_arc(CENTRE, BELT_R + side * 66.0, 0, TAU, 128, Color("cfae86"), 7.0)
	match look % 3:
		1:
			_draw_bunting()
		2:
			_draw_lights()
	if show_baskets:
		for b in 2:
			_draw_basket(b == 0)
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## A faint gingham tablecloth inside the belt: see-through stripes both ways, a little darker where they cross.
func _draw_cloth(col: Color) -> void:
	var r := BELT_R - 70.0
	var c := Color(col, 0.16)
	for across in [false, true]:
		for k in range(-4, 5):
			var x0 := maxf(k * 92.0 - 23.0, -r + 1.0)
			var x1 := minf(k * 92.0 + 23.0, r - 1.0)
			if x1 <= x0:
				continue
			var pts := PackedVector2Array()
			for j in 7:   # the stripe, cut off where it meets the round cloth's edge
				var x := lerpf(x0, x1, j / 6.0)
				var y := -sqrt(r * r - x * x)
				pts.append(CENTRE + (Vector2(y, x) if across else Vector2(x, y)))
			for j in 7:
				var x := lerpf(x1, x0, j / 6.0)
				var y := sqrt(r * r - x * x)
				pts.append(CENTRE + (Vector2(y, x) if across else Vector2(x, y)))
			cv.draw_colored_polygon(pts, c)
	cv.draw_arc(CENTRE, r, 0, TAU, 128, Color(col, 0.35), 5.0)   # the cloth's hem


## Market day: little flags in the crayon colours on a string round the table's edge.
func _draw_bunting() -> void:
	var cols := [Color("f6b48f"), Color("f7d46b"), Color("9cc9e8"), Color("8cc084")]
	var rs := TABLE_R - 14.0
	var n := 14   # dips in the string, three flags on each
	var sag := func(t: float) -> float: return rs - 14.0 * sin(fmod(t, 1.0) * PI)
	var wire := PackedVector2Array()
	for i in n * 8 + 1:
		var t := i / 8.0
		wire.append(CENTRE + Vector2.from_angle(t * TAU / n) * sag.call(t))
	cv.draw_polyline(wire, Color("a8835f"), 2.5)
	for i in n * 3:
		var t: float = floorf(i / 3.0) + 0.25 + 0.25 * (i % 3)
		var a: float = t * TAU / n
		var half := TAU / n * 0.09
		var r: float = sag.call(t)
		cv.draw_colored_polygon(PackedVector2Array([CENTRE + Vector2.from_angle(a - half) * r,
			CENTRE + Vector2.from_angle(a + half) * r, CENTRE + Vector2.from_angle(a) * (r - 28.0)]), cols[i % 4])


## Evening market: a string of round party lights round the table's edge (sun, sky, leaf). They glow softly and
## stay still (no twinkling: strong or fast flicker hurts to look at).
func _draw_lights() -> void:
	var rs := TABLE_R - 14.0
	var n := 28
	var wire := PackedVector2Array()
	for i in n * 8 + 1:   # the wire dips a little between the pins on the rim
		var t := i / 8.0
		wire.append(CENTRE + Vector2.from_angle(t * TAU / n) * (rs - 14.0 * sin(fmod(t, 1.0) * PI)))
	cv.draw_polyline(wire, Color("8a6f5a"), 2.5)
	for i in n:   # a bulb hangs from the lowest point of each dip
		var a := (i + 0.5) * TAU / n
		var p := CENTRE + Vector2.from_angle(a) * (rs - 28.0)
		cv.draw_circle(p, 21.0, Color(1.0, 0.96, 0.85, 0.3))   # soft glow
		cv.draw_circle(CENTRE + Vector2.from_angle(a) * (rs - 17.0), 4.5, Color("8a6f5a"))   # the bulb's cap
		cv.draw_circle(p, 11.0, [Color("f7d46b"), Color("9cc9e8"), Color("8cc084")][i % 3])   # party lights


func _draw_basket(apple: bool) -> void:
	var b := 0 if apple else 1
	var p := basket_pos(apple)
	var open: float = basket_open[b]
	var hover: float = basket_hover[b]
	var s: float = 1.0 + sin(basket_wobble[b] * 30.0) * 0.06 * basket_wobble[b] + basket_glow[b] * 0.08 \
		+ open * 0.05 + hover * 0.1
	var rim := Color("6fa866") if apple else Color("e27d8c")
	# "Drop here": a ring of dots that slowly turns around the basket while a card is held.
	if open > 0.0:
		var dot_r := BASKET_R * s + 16.0   # stays clear of the robot's memory ring
		for i in 18:
			var a := i * TAU / 18.0 + time * 0.6
			cv.draw_circle(p + Vector2.from_angle(a) * dot_r, 5.0 * open, Color(rim, 0.75 * open))
	cv.draw_circle(p, BASKET_R * s, Color("fbf0dc"))   # the basket's floor, seen from above
	var fill := maxf(basket_glow[b], hover * 0.8)
	if fill > 0.0:
		cv.draw_circle(p, BASKET_R * s, Color(rim, 0.3 * fill))
	# A woven rim (soft crayon style): light and dark strips take turns. Their colours are close enough that the
	# crayon layer draws no line between them, so the weave stays calm.
	var rr := BASKET_R * s - 2.0
	for i in 24:
		var a0 := i * TAU / 24.0
		cv.draw_arc(p, rr, a0, a0 + TAU / 24.0 + 0.01, 4, Color("d9a066") if i % 2 == 0 else Color("c98f58"), 16.0)
	cv.draw_arc(p, rr - 14.0, 0, TAU, 64, rim, 12.0)   # the side's colour, just inside the rim (wide enough to read)
	_draw_apple_sign(p, s, apple)


## An apple, crossed out for "not apple". Reads the same from any side of the table.
func _draw_apple_sign(p: Vector2, s: float, apple: bool) -> void:
	Items.draw(cv, {"kind": "apple_red", "colour": Color("df5454"), "size": 1.0}, p + Vector2(0, 4) * s, 38.0 * s)
	if not apple:
		cv.draw_arc(p, 52 * s, 0, TAU, 48, Color("d64545"), 8.0 * s)
		cv.draw_line(p + Vector2(-36, 36) * s, p + Vector2(36, -36) * s, Color("d64545"), 8.0 * s)


## A dashed line whose dashes slide from a to b. All the dashes are one draw call (draw_multiline), not one each.
func _dashed_line(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	var dist := a.distance_to(b)
	var dir := (b - a) / maxf(dist, 0.001)
	var d := fmod(time * 60.0, 24.0)
	var pts := PackedVector2Array()
	while d < dist:
		pts.append(a + dir * d)
		pts.append(a + dir * minf(d + 12.0, dist))
		d += 24.0
	if pts.size() >= 2:
		cv.draw_multiline(pts, col, width)


## Text along a circle, upright for someone standing at the edge, centred on `angle`.
func _arc_text(text: String, radius: float, angle: float, size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var total := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var a := angle + total / radius / 2.0
	for ch in text:
		var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var mid := a - w / 2.0 / radius
		cv.draw_set_transform(CENTRE + Vector2.from_angle(mid) * radius, mid - PI / 2.0, Vector2.ONE)
		cv.draw_char(font, Vector2(-w / 2.0, 0), ch, size, col)
		a -= w / radius
	cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The done screen without words: one dot per result ("right" green, anything else amber), shown twice so both
## sides of the table see them. They pop in one by one with a bounce, `since` seconds after the round ended.
func _draw_result_dots(results: Array, since: float) -> void:
	for i in results.size():
		var k := clampf((since - 0.4 - i * 0.3) / 0.35, 0.0, 1.0)
		if k <= 0.0:
			continue
		var s := k + sin(k * PI) * 0.45   # overshoots, then settles
		var col := Color("6fa866") if results[i] == "right" else Color("eeb050")
		var p := CENTRE + Vector2.from_angle(-PI / 2 + (i - (results.size() - 1) / 2.0) * 0.3) * 210
		cv.draw_circle(p, 16 * s, col)
		cv.draw_circle(CENTRE + (p - CENTRE).rotated(PI), 16 * s, col)
