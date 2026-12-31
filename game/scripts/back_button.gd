class_name BackButton
extends Node2D
## Back to the start screen from a menu (StartPick; the user, 31 Dec 2026: pick AI or Jawi first, and a house button
## on each menu to come back). Two small house buttons, as in the games, at the rim on the two diagonals the gear
## buttons don't use, so kids all round the table can reach one. A tap is enough here (in a game a finger must rest on
## a house button, so a passing hand doesn't end the game; on the menu nothing is lost).
## Touches on the buttons are kept from the menu underneath; while the settings panel is open they are left to it.

signal pressed

const CENTRE := Vector2(540, 540)
const SPOT_R := SettingsButton.SPOT_R
const SPOT_ANGLES := [PI * 0.25, -PI * 0.75]   # (the gears: PI * 0.75 and -PI * 0.25)
const R := SettingsButton.R

var settings: SettingsButton   # the menu's gears: while their panel is open, these buttons do nothing
var _down := {}                # touch index -> the button it pressed
var _gone := false


func spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for a in SPOT_ANGLES:
		out.append(CENTRE + Vector2.from_angle(a) * SPOT_R)
	return out


func _input(event: InputEvent) -> void:
	if not visible or _gone or (settings != null and settings.is_open()):
		_down.clear()
		return
	var e := event as InputEventScreenTouch
	if e != null:
		if e.pressed:
			var s := spots()
			for i in s.size():
				if e.position.distance_to(s[i]) <= R + 14.0:
					_down[e.index] = i
					get_viewport().set_input_as_handled()
					queue_redraw()
					return
		elif _down.has(e.index):
			var i: int = _down[e.index]
			_down.erase(e.index)
			get_viewport().set_input_as_handled()
			queue_redraw()
			if e.position.distance_to(spots()[i]) <= R * 2.0:
				_gone = true
				Sfx.play("pop")
				pressed.emit()
		return
	var d := event as InputEventScreenDrag
	if d != null and _down.has(d.index):
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var s := spots()
	for i in s.size():
		var p := s[i]
		draw_set_transform(p, (p - CENTRE).angle() - PI / 2.0, Vector2.ONE * (0.92 if _down.values().has(i) else 1.0))
		draw_circle(Vector2.ZERO, R, SettingsButton.CREAM)
		var ink := SettingsButton.SOFT_INK
		draw_colored_polygon(PackedVector2Array([Vector2(-14, -1), Vector2(0, -14), Vector2(14, -1)]), ink)   # roof
		draw_rect(Rect2(-9, -2, 18, 14), ink)                                                              # walls
		draw_rect(Rect2(-3, 5, 6, 7), SettingsButton.CREAM)                                                # door
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
