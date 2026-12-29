extends BeltLevel
## What every game in the outer ring (games 6–15) shares, on top of BeltLevel (touches, pokes, idle reset):
## the robot in the middle, a few levels played in order, a little dance between levels, and the end.
## A game extends this and fills in: level_count(), _start_level(n), _play_step(delta), _play_tap(p),
## _play_progress(), and its own _draw (draw_table() and draw_level_dots() help).
##
## Stages: the game's own, plus "level_done" (a short dance, then the next level) and "done" (after the last level:
## a bigger dance for DONE_SECONDS, or less with a tap on the robot).
##
## After the last level comes the top stage (the user, 24 Dec 2026: "after beating the last stage of the game, the
## game will make it harder until stage 4 is the highest difficulty. then it will keep going until the user is
## inactive for 10 min or return to home"): the last level's game again, harder (`top` is true; each game reads it
## where it makes its last level), shown as one more level dot. Won, it starts again with fresh picks, on and on.
## Only the house button or 10 minutes with no touches (BeltLevel.IDLE_RESET, game.gd) end it.
## The pauses after a win are half what they were (the user: "reduce the waiting for like half after the stage is
## clear"): 1.5 s between levels (was 3), 5 s after the last level or the top stage (was 10).

const LEVEL_PAUSE := 1.5
const DONE_SECONDS := 5.0

var robot: Robot
var level_no := 1
var stage := ""
## The top stage: the last level's game, harder, played again and again (see above). level_no stays at
## level_count(), so a game's last-level code runs as before; it reads `top` to make it harder.
var top := false
var _top_runs := 0        # how many times the top stage has started since level 1
var _top_look := -1       # the look of the top stage now being played
var _top_look_run := -1   # which top run _top_look was picked for


func _ready() -> void:
	super()
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	restart()


func restart() -> void:
	round_id += 1
	for t in touches.values():
		t["card"] = null
	level_no = 1
	top = false
	_top_runs = 0
	_top_look = -1
	_top_look_run = -1
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	phase_time = 0.0
	_start_level(1)
	_talk_start()


# ---------------------------------------------------------------- for each game

func level_count() -> int:
	return 3


## Whether the game has a top stage after its last level. A game with no levels to climb (the free sandbox) says no.
func has_top() -> bool:
	return true


## The stage number the kids see: 1 to level_count(), then level_count() + 1 for the top stage.
func stage_no() -> int:
	return level_count() + 1 if top else level_no


func _start_level(_n: int) -> void:
	pass


## Which of a game's `count` looks to draw (LOOKS, PAPERS, ...). Each level has its own; the top stage has the
## last (newest) one the first time, then a random other one each time it starts again (scripts/looks.gd).
func look_index(count: int) -> int:
	if not top:
		return clampi(level_no - 1, 0, count - 1)
	if _top_look_run != _top_runs or _top_look < 0 or _top_look >= count:
		_top_look = Looks.pick(stage_no(), count, _top_runs > 1, _top_look)
		_top_look_run = _top_runs
	return _top_look


func _play_step(_delta: float) -> void:
	pass


func _play_tap(_p: Vector2) -> bool:
	return false


func _play_progress() -> bool:
	return false


## The game calls this when a level is won.
func _level_won() -> void:
	stage = "level_done" if level_no < level_count() else "done"
	phase_time = 0.0
	talk_lesson(talk_key(), _talk_thought(), _talk_won_names())
	robot.set_mood("dance", 1.8)
	if stage == "done":
		robot.celebrate = true


## The robot's goal line for the level just started (BeltLevel.talk_goal); both its lines' pictures are made now.
func _talk_start() -> void:
	talk_pictures(talk_key(), _talk_names(), _talk_later())
	talk_goal(talk_key())


## This level's key for the robot's lines (TalkLines): "<game id>.<level>", "<game id>.top" on the top stage.
func talk_key() -> String:
	var id := (get_script() as Script).resource_path.get_file().get_basename().trim_prefix("game_")
	return "%s.%s" % [id, "top" if top else str(level_no)]


## What the robot learned this level, for its thought bubble: Callable(ci, centre, radius), or none. A game
## overrides this, drawing from what the kids just did (docs/ROBOT-TALK.md lists a picture per level).
func _talk_thought() -> Callable:
	return Callable()


# ---------------------------------------------------------------- shared

func _step(delta: float) -> void:
	match stage:
		"level_done":
			if phase_time > LEVEL_PAUSE and not talk.reading():   # (and the robot's lesson has been read)
				level_no += 1
				phase_time = 0.0
				_start_level(level_no)
				_talk_start()
		"done":
			if phase_time > DONE_SECONDS and not talk.reading():
				_after_last()
		_:
			_play_step(delta)


func _update_basket_hints(_delta: float) -> void:
	pass


func _on_touch(p: Vector2) -> void:
	robot.face_toward(p)


func _tap(p: Vector2) -> bool:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		if stage == "done" and phase_time > 2.0:
			_after_last()
		return true
	return _play_tap(p)


## After the last level or the top stage is won: the top stage starts (again, with fresh picks). A game with no top
## stage goes back to level 1 as before.
func _after_last() -> void:
	if not has_top():
		_done()
		return
	top = true
	_top_runs += 1
	robot.celebrate = false
	stage = ""
	phase_time = 0.0
	_start_level(level_no)
	_talk_start()


func _has_progress() -> bool:
	return level_no > 1 or top or stage in ["level_done", "done"] or _play_progress()


## The tutorial hand helps on level 1 only (a game's _tutorial_move() says what it shows; empty while the robot is busy).
func _tutorial_on() -> bool:
	return level_no == 1 and _hand_ready()


func _hand_ready() -> bool:
	return not stage in ["level_done", "done"]


## Which level is being played (BeltLevel: the guided round's words show once per level; only level 1 has a guided
## round), or null on the repeating top stage.
func _demo_level() -> Variant:
	return null if top else level_no


## The scenery (BeltLevel._paint_scenery) usually follows the level and its look: drawn again when either changes,
## and each time the top stage starts again (it may pick another look).
func _scenery_key() -> Array:
	return super() + [level_no, top, _top_runs, _top_look]


## The round table: a cloth in `cloth`, and a wooden rim.
func draw_table(cloth: Color) -> void:
	cv.draw_circle(CENTRE, TABLE_R, cloth)
	for i in 48:
		var a0 := i * TAU / 48.0
		cv.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)


## Which level this is, as dots on both sides of the robot (filled = played), so every side of the table sees it.
## With a top stage there is one more dot, a little bigger, a star-gold when it's being played or won.
func draw_level_dots(radius := 132.0, at := CENTRE) -> void:
	var n := level_count() + (1 if has_top() else 0)
	var now := stage_no()
	for side in [-1.0, 1.0]:
		for i in n:
			var a: float = (PI / 2.0 if side > 0 else -PI / 2.0) + (i - (n - 1) / 2.0) * 0.16 * side
			var p: Vector2 = at + Vector2.from_angle(a) * radius
			var played := i < now - 1 or (i == now - 1 and stage in ["level_done", "done"])
			var is_top := has_top() and i == n - 1
			var r := 9.0 if is_top else 7.0
			var on := Color("f2b632") if is_top else Color("6fa866")
			cv.draw_circle(p, r, on if played or (is_top and top) else Color(0.42, 0.35, 0.31, 0.22))
			if i == now - 1 and not played:
				cv.draw_arc(p, r + 3.0, 0, TAU, 20, Color(0.42, 0.35, 0.31, 0.5), 2.5)


## Ripples where the table was tapped.
func draw_ripples() -> void:
	for r in ripples:
		var k: float = r[1] / 0.6
		cv.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
