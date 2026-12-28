class_name TutorialHand
extends Node2D
## The tutorial hand (the user, 24 Dec 2026: "for the first level of each world, if the user havent completed a goal
## in like 5 sec, give them a tutorial ... like pointing ... to say hey put here. then at the next level no tutorial",
## then "like 10 sec instead of 5 sec because that was too fast for them to learn on their own").
##
## A soft white hand, our own drawing, that shows the move instead of saying it (no words, so it works for every age
## and language): it floats in, presses, carries a faded copy of the thing slowly along a dotted trail, and lets go
## on a gently breathing "put it here" ring. Then it fades and waits a moment before showing it again. Everything
## eases; nothing flickers or moves fast (the user gets headaches from fast motion).
##
## BeltLevel owns one and decides when it shows (see BeltLevel._update_tutorial). A move is a Dictionary:
##   {"from": Vector2, "to": Vector2}   drag something from here to there
##   {"at": Vector2}                    tap here (twice, gently; "taps": n for n times, such as an egg that cracks
##                                      on the third tap)
##   {"path": Array}                    trace along these points (drawing a loop, tracing a doodle)
## and optionally:
##   "card": Card        the real thing the hand presses: it squishes softly; a drag carries a faded copy of it
##   "carry": Callable   for a drag of something that isn't on the table yet (an ingredient from a bin, a stone):
##                       returns a new Card to carry as the faded copy (called once per move, never every frame)
##
## The guided round, "How to play" (BeltLevel, GUIDE_QUIET): on a world's first level this same repeating show walks
## the kids through every step of one round; the hand never does a step itself, a kid does.
##
## Playing a move for real: play(m) shows the move once and really does it. As the hand presses, moves and lets go it
## sends `pressed`, `dragged` and `released`, which BeltLevel turns into a touch (BeltLevel.DEMO_TOUCH), so the game
## answers exactly as it would to a kid's finger. No faded copy (the real thing moves), one tap, no repeat; `finished`
## once the hand has faded away. The game itself no longer does this (it was the one-move demo, until the guided round
## replaced it, 28 Dec 2026); the checks use it to play as a kid who does what the hand shows.
## A move with "show_only": true is shown once without being done (a faded copy, no touch).

signal pressed(p: Vector2)
signal dragged(p: Vector2)
signal released(p: Vector2)
signal finished

const FADE := 0.35
const PRESS := 0.3
const CARRY_SPEED := 320.0       # px per second: slow enough to follow with the eyes
const CARRY_MIN := 1.1
const CARRY_MAX := 2.6
const LIFT := 0.3
const REST := 0.9                # the pause between shows
const TAP_GAP := 0.55
const GHOST_ALPHA := 0.6
const HAND_COL := Color("fffdf8")
const LINE_COL := Color("8f7867")   # solid, so overlapping parts of the outline don't show darker seams
const RING_COL := Color(1, 1, 1, 0.85)
const LEAD := 0.7                # the real demo: the hand hovers this long before it presses, so eyes find it
const TAP_HOLD := 0.15           # the real demo: how long a tap stays down

var move := {}
var showing := false             # BeltLevel turns this on and off
var alpha := 0.0                 # fades in and out smoothly
var _t := 0.0                    # time into the current show
var _path: Array = []            # the move as points
var _length := 0.0
var _carry := 1.0
var _angle := 0.0                # the hand's direction for this show (fingertip towards the move, wrist outward)
var _ghost: Node2D               # the faded copy carried along a drag
var _squished_at := -1.0         # the show time the card was last squished (once per press)
# Worked out each frame in _process, drawn in _draw.
var _tip := Vector2.ZERO
var _press := 0.0
var _along := 0.0
var _a := 0.0
var _drawn_a := 0.0   # _a when last drawn
var _ring_at := -1.0
var _end_ring := -1.0
var real := false                # playing the real demo (play()), not the helper's repeating show
var _touch := 0                  # the real demo's touch: 0 not yet down, 1 down, 2 let go
var _pretend := false            # the real demo shows this move without doing it ("show_only")


func _init() -> void:
	z_index = 60


## The real demo: shows `m` once and does it for real (see the top of this file).
func play(m: Dictionary) -> void:
	real = true
	move = m
	_pretend = m.get("show_only", false)
	_t = 0.0
	_touch = 0
	_build()
	alpha = 1.0
	showing = true


## Ends the real demo at once (BeltLevel gave up on it), sending no more touches.
func stop() -> void:
	if not real:
		return
	real = false
	showing = false
	alpha = 0.0
	move = {}
	_path = []
	_a = 0.0
	if _ghost != null:
		_ghost.visible = false
	queue_redraw()


## Shows `m` from the beginning (only when it is a different move from the one showing).
func set_move(m: Dictionary) -> void:
	if real:   # (BeltLevel never does this during a demo; just in case, the demo ends quietly)
		real = false
		move = {}
	if _same(m, move):
		move = m   # keep the timing; the card may have moved a little
		return
	move = m
	_t = 0.0
	_build()


func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return a.is_empty() and b.is_empty()
	for k in ["from", "to", "at"]:
		if a.has(k) != b.has(k):
			return false
		if a.has(k) and (a[k] as Vector2).distance_to(b[k]) > 40.0:
			return false
	if a.has("path") != b.has("path"):
		return false
	if a.has("path"):
		var pa: Array = a["path"]
		var pb: Array = b["path"]
		if pa.size() != pb.size() or (pa[0] as Vector2).distance_to(pb[0]) > 40.0:
			return false
	return a.get("card") == b.get("card")


func _build() -> void:
	_path = []
	if move.has("path"):
		_path = (move["path"] as Array).duplicate()
	elif move.has("from"):
		_path = [move["from"], move["to"]]
	elif move.has("at"):
		_path = [move["at"]]
	_length = 0.0
	for i in range(1, _path.size()):
		_length += (_path[i] as Vector2).distance_to(_path[i - 1])
	_carry = clampf(_length / CARRY_SPEED, CARRY_MIN, CARRY_MAX)
	_angle = 0.0
	if not _path.is_empty():
		var mid: Vector2 = _path[0].lerp(_path[-1], 0.5)
		var out := mid - BeltLevel.CENTRE
		if out.length() > 40.0:
			_angle = out.angle() - PI / 2.0   # the hand's wrist (+y) points out to the rim, its fingertip in
	_squished_at = -1.0
	_make_ghost()


## The faded copy a drag carries: made once per move (from "carry", or a copy of the card being dragged).
func _make_ghost() -> void:
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
	if (real and not _pretend) or not move.has("from"):
		return
	var g: Node2D = null
	if move.has("carry"):
		g = (move["carry"] as Callable).call()
	else:
		var c = move.get("card")
		if c is Card and is_instance_valid(c) and (c as Card).position.distance_to(move["from"]) < 40.0:
			g = (c as Card).duplicate()
			for p in (c as Card).get_property_list():   # its own fields too (what it shows), which duplicate() leaves out
				if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
					g.set(p["name"], (c as Card).get(p["name"]))
			g.scale = (c as Card).scale
			g.rotation = (c as Card).rotation
	if g == null:
		return
	if g is Card:
		(g as Card).tweened = true   # it goes where the hand puts it, no gliding of its own
		(g as Card).lifted = true
		(g as Card).wobble = 0.0
		(g as Card).glow = 0.0
	g.show_behind_parent = true   # under the hand
	g.visible = false
	_ghost = g
	add_child(g)


func is_tap() -> bool:
	return _path.size() == 1


## How many times the helper's show taps (see "taps" at the top).
func _taps() -> int:
	return maxi(1, int(move.get("taps", 2)))


func _duration() -> float:
	if real:
		if is_tap():
			return LEAD + FADE + PRESS + 0.3 + FADE
		return LEAD + FADE + PRESS + _carry + LIFT + FADE
	if is_tap():
		return FADE + TAP_GAP * _taps() + PRESS + FADE + REST
	return FADE + PRESS + _carry + LIFT + FADE + REST


func _process(delta: float) -> void:
	if real:
		_t += delta
		_work_out_real()
		if _t >= _duration():
			if _touch == 1:
				released.emit(_path[-1])
			real = false
			showing = false
			alpha = 0.0
			move = {}
			_path = []
			_a = 0.0
			if _ghost != null:
				_ghost.visible = false
			finished.emit()
		queue_redraw()
		return
	alpha = move_toward(alpha, 1.0 if showing and not _path.is_empty() else 0.0, delta / FADE)
	if alpha > 0.0 or showing:
		_t += delta
		if _t > _duration():
			_t = 0.0
			_squished_at = -1.0
	else:
		_t = 0.0
	_work_out()
	if _a > 0.0 or _drawn_a > 0.0:   # hidden and already cleared: nothing to redraw (saves time on the table)
		_drawn_a = _a
		queue_redraw()


## Where along the path, 0..1 by length.
func _point_at(k: float) -> Vector2:
	if _path.size() == 1 or _length <= 0.0:
		return _path[0]
	var want := clampf(k, 0.0, 1.0) * _length
	for i in range(1, _path.size()):
		var seg := (_path[i] as Vector2).distance_to(_path[i - 1])
		if want <= seg or i == _path.size() - 1:
			return (_path[i - 1] as Vector2).lerp(_path[i], clampf(want / maxf(seg, 0.001), 0.0, 1.0))
		want -= seg
	return _path[-1]


func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


## This frame's hand: where its fingertip is, how hard it presses, how far along, how visible, and the ripples.
func _work_out() -> void:
	_a = 0.0
	_ring_at = -1.0
	_end_ring = -1.0
	if _ghost != null:
		_ghost.visible = false
	if alpha <= 0.0 or _path.is_empty():
		return
	var t := _t
	var show_a := 1.0
	_press = 0.0
	_along = 0.0
	if is_tap():
		var last := FADE + TAP_GAP * (_taps() - 1)
		for k in _taps():
			var d: float = t - (FADE + TAP_GAP * k)
			if d >= 0.0 and d < PRESS:
				_press = maxf(_press, sin(d / PRESS * PI))
			if d >= 0.0:
				_ring_at = d
		show_a = _ease(t / FADE) * (1.0 - _ease((t - (last + PRESS + 0.25)) / FADE))
	else:
		var t_press := FADE
		var t_carry := t_press + PRESS
		var t_lift := t_carry + _carry
		_press = _ease((t - t_press) / PRESS) * (1.0 - _ease((t - t_lift) / LIFT))
		_along = _ease((t - t_carry) / _carry) if t >= t_carry else 0.0
		if t >= t_press + PRESS * 0.6:
			_ring_at = t - (t_press + PRESS * 0.6)
		if t >= t_lift:
			_end_ring = t - t_lift
		show_a = _ease(t / FADE) * (1.0 - _ease((t - t_lift - LIFT) / FADE))
	_a = alpha * show_a
	_tip = _point_at(_along)
	# The real card under the hand squishes once per press.
	var c = move.get("card")
	if c is Card and is_instance_valid(c) and _press > 0.6 and _a > 0.3 and (_squished_at < 0.0 or _t - _squished_at > TAP_GAP):
		(c as Card).squish(0.7)
		_squished_at = _t
	# The faded copy rides under the fingertip while the hand holds it.
	if _ghost != null and not is_tap():
		_ghost.visible = _press > 0.4 and _a > 0.0
		_ghost.position = _tip
		_ghost.modulate.a = GHOST_ALPHA * _a * _press


## The real demo's hand this frame (as _work_out, after a hover of LEAD seconds), and the touch it sends.
func _work_out_real() -> void:
	_ring_at = -1.0
	_end_ring = -1.0
	_press = 0.0
	_along = 0.0
	if _ghost != null:
		_ghost.visible = false
	if _path.is_empty():
		_a = 0.0
		return
	var t := _t - LEAD
	var show_a := 1.0
	# Until the hand presses, it follows its card (on a turning belt, or still gliding into place).
	var c = move.get("card")
	if _touch == 0 and not _pretend and c is Card and is_instance_valid(c) and move.has("from") \
			and (c as Card).position.distance_to(_path[0]) > 2.0:
		_path[0] = (c as Card).position
		_length = (_path[1] as Vector2).distance_to(_path[0]) if _path.size() == 2 else _length
	if is_tap():
		var d := t - FADE
		if d >= 0.0 and d < PRESS:
			_press = sin(d / PRESS * PI)
		if d >= 0.0:
			_ring_at = d
		show_a = _ease(_t / FADE) * (1.0 - _ease((d - PRESS - 0.3) / FADE))
		_tip = _path[0]
		if _pretend:
			pass
		elif _touch == 0 and d >= PRESS * 0.4:
			_touch = 1
			pressed.emit(_tip)
		elif _touch == 1 and d >= PRESS * 0.4 + TAP_HOLD:
			_touch = 2
			released.emit(_tip)
	else:
		var t_press := FADE
		var t_carry := t_press + PRESS
		var t_lift := t_carry + _carry
		_press = _ease((t - t_press) / PRESS) * (1.0 - _ease((t - t_lift) / LIFT))
		_along = _ease((t - t_carry) / _carry) if t >= t_carry else 0.0
		if t >= t_press + PRESS * 0.6:
			_ring_at = t - (t_press + PRESS * 0.6)
		if t >= t_lift:
			_end_ring = t - t_lift
		show_a = _ease(_t / FADE) * (1.0 - _ease((t - t_lift - LIFT) / FADE))
		_tip = _point_at(_along)
		if _ghost != null:
			_ghost.visible = _press > 0.4 and show_a > 0.0
			_ghost.position = _tip
			_ghost.modulate.a = GHOST_ALPHA * show_a * _press
		if _pretend:
			pass
		elif _touch == 0 and t >= t_press + PRESS * 0.6:
			_touch = 1
			pressed.emit(_path[0])
		elif _touch == 1:
			if t >= t_lift:
				_touch = 2
				dragged.emit(_path[-1])
				released.emit(_path[-1])
			else:
				dragged.emit(_tip)
	_a = show_a


func _draw() -> void:
	if not _pics_made:
		_make_pics()
	if _a <= 0.0:
		return
	var a := _a
	# "Put it here": a soft ring at the end of a drag, breathing slowly (one breath a second and a half).
	if not is_tap():
		var to: Vector2 = _path[-1]
		var breathe := 0.5 + 0.5 * sin(_t * TAU / 1.5)
		var rr := 44.0 + 6.0 * breathe
		draw_circle(to, rr, Color(1, 1, 1, 0.18 * a))
		# Pictures drawn once and then moved (Stamp): one draw call for the ring, one for all the dots together.
		Stamp.draw(self, "hand ring", Vector2(48, 48), _paint_ring, to, 0.0, Color(1, 1, 1, (0.55 + 0.25 * breathe) * a),
			Vector2.ONE * (rr / 44.0))
		# The dotted trail behind the hand.
		var steps := int(_length * _along / 22.0)
		for i in steps:
			var p := _point_at(_along * (i + 0.5) / maxf(steps, 1.0))
			Stamp.draw(self, "hand dot", Vector2(5, 5), _paint_dot, p, 0.0, Color(1, 1, 1, 0.6 * a))
	# Ripples where the hand pressed and let go.
	for which in 2:
		var r: float = _ring_at if which == 0 else _end_ring
		if r >= 0.0 and r < 0.6:
			var k: float = r / 0.6
			var at: Vector2 = (_path[0] if not is_tap() else _tip) if which == 0 else _path[-1]
			draw_arc(at, 18.0 + 32.0 * k, 0, TAU, 32, Color(RING_COL, RING_COL.a * (1.0 - k) * a), 4.0)
	_draw_hand(_tip, _press, a)


var _pics_made := false


## The hand's pictures (Stamp), made unseen as the level opens and kept while the hand is there: made when the hand
## first showed, they were a stutter on the table at the start of the "How to play" demo (28 Dec 2026).
func _make_pics() -> void:
	var pics := [["hand", HAND_HALF, _paint_hand.bind(false)], ["hand shadow", HAND_HALF, _paint_hand.bind(true)],
		["hand ring", Vector2(48, 48), _paint_ring], ["hand dot", Vector2(5, 5), _paint_dot]]
	var all_made := true
	for pic in pics:
		if not Stamp.has(pic[0]):
			Stamp.keep(pic[0], self)
			Stamp.draw(self, pic[0], pic[1], pic[2], Vector2.ZERO, 0.0, Color(1, 1, 1, 0))
		all_made = all_made and Stamp.has(pic[0])
	_pics_made = all_made   # (too many new pictures this frame: Stamp draws the hand again next frame, for the rest)


## The dashed "put it here" ring at its resting size (radius 44), white.
func _paint_ring(ci: CanvasItem) -> void:
	var n := 14
	for i in n:
		var a0 := i * TAU / n
		ci.draw_arc(Vector2.ZERO, 44.0, a0, a0 + TAU / n * 0.55, 6, Color.WHITE, 4.0)


func _paint_dot(ci: CanvasItem) -> void:
	ci.draw_circle(Vector2.ZERO, 4.5, Color.WHITE)


## The hand, fingertip at `tip`. Lifted a little (bigger, its shadow further away) when not pressing.
func _draw_hand(tip: Vector2, press: float, a: float) -> void:
	var lift := 1.0 - press
	var s := 1.0 + 0.08 * lift
	var rot := _angle
	# Hovering, the hand sits a little back from where it points (towards its wrist), and its shadow falls further.
	var at := tip + Vector2.from_angle(rot + PI / 2.0) * 6.0 * lift
	# The shadow and the hand are pictures drawn once (Stamp), faded as a whole by `a`.
	Stamp.draw(self, "hand shadow", HAND_HALF, _paint_hand.bind(true), at + Vector2(6, 9) * (0.3 + lift), rot,
		Color(1, 1, 1, a), Vector2(s, s))
	Stamp.draw(self, "hand", HAND_HALF, _paint_hand.bind(false), at, rot, Color(1, 1, 1, a), Vector2(s, s))


const HAND_HALF := Vector2(46, 116)   # the hand's box round its fingertip (it reaches down to the cuff)


## The hand (or its shadow) at full strength, fingertip at (0, 0).
func _paint_hand(ci: CanvasItem, shadow: bool) -> void:
	if shadow:
		_hand_shape(ci, Color(0, 0, 0, 0.12), 0.0)
		return
	_hand_shape(ci, LINE_COL, 3.0)   # outline: the same shapes, a little bigger
	_hand_shape(ci, HAND_COL, 0.0)
	# A sky-blue cuff, so it reads as a friendly hand, not a glove.
	_ellipse(ci, Vector2(4, 92), Vector2(25, 9), Color(Color("9cc9e8"), 0.95))
	# The fingernail, a little pink.
	ci.draw_circle(Vector2(0, 7), 4.5, Color(Color("f2b7c6"), 0.8))


## The hand drawn in its own space: fingertip at (0, 0), pointing up (-y), wrist down (+y).
func _hand_shape(ci: CanvasItem, col: Color, grow: float) -> void:
	# Index finger.
	_capsule(ci, Vector2(0, 2), Vector2(0, 50), 9.5 + grow, col)
	# Palm.
	_ellipse(ci, Vector2(5, 66), Vector2(24 + grow, 24 + grow), col)
	# Three curled fingers on the far side.
	for f in [Vector2(14, 47), Vector2(23, 52), Vector2(29, 61)]:
		ci.draw_circle(f, 9.0 + grow, col)
	# Thumb, along the near side.
	_capsule(ci, Vector2(-17, 66), Vector2(-21, 49), 7.5 + grow, col)
	# Wrist.
	_capsule(ci, Vector2(4, 80), Vector2(4, 90), 19.0 + grow, col)


func _capsule(ci: CanvasItem, a: Vector2, b: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(a, r, col)
	ci.draw_circle(b, r, col)
	ci.draw_line(a, b, col, r * 2.0)


func _ellipse(ci: CanvasItem, at: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var ang := i * TAU / 28.0
		pts.append(at + Vector2(cos(ang) * r.x, sin(ang) * r.y))
	ci.draw_colored_polygon(pts, col)
