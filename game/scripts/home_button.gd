class_name HomeButton
extends Node2D
## Back to the menu (placeholder look: the real design comes later). Two small house buttons sit near the rim on
## opposite sides, so players all around the table can reach one. A finger must rest on one for HOLD seconds while
## a ring fills up, so a passing hand or a quick tap during play doesn't end the game.
## Touches on the buttons are kept from the level underneath. This node must be the last child of the game, so it
## gets touches first.

signal pressed

const CENTRE := Vector2(540, 540)
const SPOT_R := 492.0
const SPOT_ANGLES := [PI * 0.75, -PI * 0.25]
const R := 34.0
const HOLD := 1.0

var _holds := {}   # touch index -> {spot, held}
var _drawn: Variant = null   # what the last drawing showed: redraw only when it changes (saves time on the table)


## Where the two buttons are on screen. They turn with the game (BeltLevel.shared_turn: the player picker's turn, or
## a kid turning the rim), so they always sit at the same place on every level's own layout, never on its controls.
func spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for a in SPOT_ANGLES:
		out.append(CENTRE + Vector2.from_angle(a + BeltLevel.shared_turn) * SPOT_R)
	return out


func _input(event: InputEvent) -> void:
	if not visible:
		_holds.clear()
		return
	var e := event as InputEventScreenTouch
	if e != null:
		if e.pressed:
			var s := spots()
			for i in s.size():
				if e.position.distance_to(s[i]) <= R + 12.0:
					_holds[e.index] = {"spot": i, "held": 0.0}
					get_viewport().set_input_as_handled()
					return
		elif _holds.has(e.index):
			_holds.erase(e.index)
			get_viewport().set_input_as_handled()
		return
	var d := event as InputEventScreenDrag
	if d != null and _holds.has(d.index):
		get_viewport().set_input_as_handled()
		if d.position.distance_to(spots()[_holds[d.index]["spot"]]) > R * 2.0:
			_holds.erase(d.index)   # slid off: cancel


func _process(delta: float) -> void:
	if not visible:
		return
	for h in _holds.values():
		h["held"] += delta
		if h["held"] >= HOLD:
			_holds.clear()
			Sfx.play("pop")
			pressed.emit()
			break
	var look := [BeltLevel.shared_turn, _holds.duplicate(true)]
	if look != _drawn:
		_drawn = look
		queue_redraw()


func _draw() -> void:
	var s := spots()
	for i in s.size():
		var p := s[i]
		draw_set_transform(p, (p - CENTRE).angle() - PI / 2.0, Vector2.ONE)
		draw_circle(Vector2.ZERO, R, Color("fffaf2"))
		var ink := Color("8d7a66")
		draw_colored_polygon(PackedVector2Array([Vector2(-15, -2), Vector2(0, -16), Vector2(15, -2)]), ink)   # roof
		draw_rect(Rect2(-10, -3, 20, 16), ink)                                                              # walls
		draw_rect(Rect2(-3, 5, 6, 8), Color("fffaf2"))                                                     # door
		var held := 0.0
		for h in _holds.values():
			if h["spot"] == i:
				held = maxf(held, h["held"] / HOLD)
		if held > 0.0:
			draw_arc(Vector2.ZERO, R + 6.0, -PI / 2.0, -PI / 2.0 + TAU * held, 48, Color("f7d46b"), 7.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
