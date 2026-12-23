extends BeltLevel
## What every game in the outer ring (games 6–15) shares, on top of BeltLevel (touches, pokes, idle reset):
## the robot in the middle, a few levels played in order, a little dance between levels, and the end.
## A game extends this and fills in: level_count(), _start_level(n), _play_step(delta), _play_tap(p),
## _play_progress(), and its own _draw (draw_table() and draw_level_dots() help).
##
## Stages: the game's own, plus "level_done" (a short dance, then the next level) and "done" (after the last level:
## a dance, then back to level 1 after DONE_SECONDS, or sooner with a tap on the robot).

const LEVEL_PAUSE := 3.0
const DONE_SECONDS := 10.0

var robot: Robot
var level_no := 1
var stage := ""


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
	robot.celebrate = false
	robot.set_mood("idle", 0.0)
	phase_time = 0.0
	_start_level(1)


# ---------------------------------------------------------------- for each game

func level_count() -> int:
	return 3


func _start_level(_n: int) -> void:
	pass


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
	robot.set_mood("dance", 1.8)
	if stage == "done":
		robot.celebrate = true


# ---------------------------------------------------------------- shared

func _step(delta: float) -> void:
	match stage:
		"level_done":
			if phase_time > LEVEL_PAUSE:
				level_no += 1
				phase_time = 0.0
				_start_level(level_no)
		"done":
			if phase_time > DONE_SECONDS:
				_done()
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
			_done()
		return true
	return _play_tap(p)


func _has_progress() -> bool:
	return level_no > 1 or stage in ["level_done", "done"] or _play_progress()


## The round table: a cloth in `cloth`, and a wooden rim.
func draw_table(cloth: Color) -> void:
	draw_circle(CENTRE, TABLE_R, cloth)
	for i in 48:
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)


## Which level this is, as dots on both sides of the robot (filled = played), so every side of the table sees it.
func draw_level_dots(radius := 132.0, at := CENTRE) -> void:
	for side in [-1.0, 1.0]:
		for i in level_count():
			var a: float = (PI / 2.0 if side > 0 else -PI / 2.0) + (i - (level_count() - 1) / 2.0) * 0.16 * side
			var p: Vector2 = at + Vector2.from_angle(a) * radius
			var played := i < level_no - 1 or (i == level_no - 1 and stage in ["level_done", "done"])
			draw_circle(p, 7.0, Color("6fa866") if played else Color(0.42, 0.35, 0.31, 0.22))
			if i == level_no - 1 and not played:
				draw_arc(p, 10.0, 0, TAU, 20, Color(0.42, 0.35, 0.31, 0.5), 2.5)


## Ripples where the table was tapped.
func draw_ripples() -> void:
	for r in ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)
