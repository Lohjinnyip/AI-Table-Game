class_name SettingsButton
extends Node2D
## Settings on the menu (the user, 24 Dec 2026: "a setting button like the home button on the games that pop up a ui
## to select language"). Two small gear buttons sit at the rim on opposite sides, at the same angles as the house
## buttons in the games, so kids all round the table can reach one. They sit just outside the outer ring of bubbles
## (which ends at 480), so the turning rings never pass under them.
## A tap opens a small panel that faces the kid who tapped: one big button per language, each written in its own
## language, the one in use marked with a warm ring and a tick. Tapping a language switches the menu's titles and
## closes the panel; tapping anywhere else (or the small x) just closes it. While the panel is open the menu
## underneath ignores touches. Calm: the panel fades in, a tapped button squishes a little, nothing flashes.
## This node is the menu's last child, so it gets touches before the menu.

## The language was changed (Menu.lang already holds the new one).
signal language_changed(lang: String)

const CENTRE := Vector2(540, 540)
const SPOT_R := 510.0
const SPOT_ANGLES := [PI * 0.75, -PI * 0.25]   # as HomeButton.SPOT_ANGLES
const R := 28.0
const LANGS := Lang.ALL
## Each language's name, written in that language.
const NAMES := {"en": "English", "ms": "Bahasa Melayu", "zh": "中文", "jawi": "جاوي"}
const PANEL_DIST := 290.0           # the panel's middle, from the table's middle, towards the button that opened it
const PANEL := Vector2(330, 364)   # (four languages: 286 with three)
const ROW := Vector2(270, 64)
const ROW_GAP := 14.0
const CLOSE_R := 20.0
const FADE := 0.25
const PICK_DELAY := 0.3
const CREAM := Color("fffaf2")
const INK := Color("4a3b33")
const SOFT_INK := Color("8d7a66")
const WARM := Color("f7d46b")

var open_spot := -1        # which button's panel is open, or -1
var _fade := 0.0
var _picked := -1          # the row just tapped (it squishes, then the panel closes)
var _pick_left := 0.0
var _pressed := {}         # touch index -> true, for touches this node took (their drags and lifts are kept too)


## Where the two gear buttons are on screen.
func spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for a in SPOT_ANGLES:
		out.append(CENTRE + Vector2.from_angle(a) * SPOT_R)
	return out


## The open panel's middle and turn (upright for the kid at that edge).
func panel_pos() -> Vector2:
	return CENTRE + Vector2.from_angle(SPOT_ANGLES[maxi(open_spot, 0)]) * PANEL_DIST


func panel_rot() -> float:
	return SPOT_ANGLES[maxi(open_spot, 0)] - PI / 2.0


## A point on screen in the open panel's own frame (x across, y towards the edge).
func to_panel(p: Vector2) -> Vector2:
	return (p - panel_pos()).rotated(-panel_rot())


## Row `k`'s middle in the panel's frame.
func row_centre(k: int) -> Vector2:
	var top := -(LANGS.size() * ROW.y + (LANGS.size() - 1) * ROW_GAP) / 2.0 + 18.0
	return Vector2(0, top + ROW.y / 2.0 + k * (ROW.y + ROW_GAP))


func close_centre() -> Vector2:
	return Vector2(PANEL.x / 2.0 - 26.0, -PANEL.y / 2.0 + 26.0)


## Row `k`'s middle on screen (for checks).
func row_pos(k: int) -> Vector2:
	return panel_pos() + row_centre(k).rotated(panel_rot())


func close_pos() -> Vector2:
	return panel_pos() + close_centre().rotated(panel_rot())


func is_open() -> bool:
	return open_spot >= 0


func open(spot: int) -> void:
	open_spot = spot
	_fade = 0.0
	_picked = -1
	Sfx.play("pop", 0.8)


func close() -> void:
	open_spot = -1
	_picked = -1


func choose(k: int) -> void:
	if _picked >= 0:
		return
	_picked = k
	_pick_left = PICK_DELAY
	Sfx.play("pop")
	if Menu.lang != LANGS[k]:
		Menu.lang = LANGS[k]
		language_changed.emit(Menu.lang)


func _input(event: InputEvent) -> void:
	var e := event as InputEventScreenTouch
	if e != null:
		if e.pressed:
			if is_open():
				_pressed[e.index] = true
				get_viewport().set_input_as_handled()
				_tap_panel(e.position)
				return
			var s := spots()
			for i in s.size():
				if e.position.distance_to(s[i]) <= R + 14.0:
					_pressed[e.index] = true
					get_viewport().set_input_as_handled()
					open(i)
					return
		elif _pressed.has(e.index):
			_pressed.erase(e.index)
			get_viewport().set_input_as_handled()
		return
	var d := event as InputEventScreenDrag
	if d != null and (_pressed.has(d.index) or is_open()):
		get_viewport().set_input_as_handled()


func _tap_panel(p: Vector2) -> void:
	var q := to_panel(p)
	if q.distance_to(close_centre()) <= CLOSE_R + 12.0:
		close()
		return
	for k in LANGS.size():
		var c := row_centre(k)
		if absf(q.x - c.x) <= ROW.x / 2.0 and absf(q.y - c.y) <= ROW.y / 2.0 + ROW_GAP / 2.0:
			choose(k)
			return
	if absf(q.x) > PANEL.x / 2.0 or absf(q.y) > PANEL.y / 2.0:
		close()   # a tap outside the panel


func _process(delta: float) -> void:
	_fade = minf(1.0, _fade + delta / FADE)
	if _picked >= 0:
		_pick_left -= delta
		if _pick_left <= 0.0:
			close()
	queue_redraw()


func _draw() -> void:
	var s := spots()
	for i in s.size():
		var p := s[i]
		draw_set_transform(p, (p - CENTRE).angle() - PI / 2.0, Vector2.ONE)
		draw_circle(Vector2.ZERO, R, CREAM)
		if i == open_spot:
			draw_arc(Vector2.ZERO, R + 4.0, 0, TAU, 40, WARM, 5.0)
		_draw_gear(Vector2.ZERO, 15.0, SOFT_INK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if is_open():
		_draw_panel()


## A soft gear: a ring with eight rounded teeth and a hole in the middle.
func _draw_gear(at: Vector2, r: float, col: Color) -> void:
	for j in 8:
		var a := j * TAU / 8.0
		draw_circle(at + Vector2.from_angle(a) * r, r * 0.3, col)
	draw_circle(at, r * 0.9, col)
	draw_circle(at, r * 0.38, CREAM)


func _draw_panel() -> void:
	var k := smoothstep(0.0, 1.0, _fade)
	draw_circle(CENTRE, 540.0, Color(1, 1, 1, 0.35 * k))   # a soft veil over the menu
	var font := ThemeDB.fallback_font
	draw_set_transform(panel_pos(), panel_rot(), Vector2.ONE)
	var rect := Rect2(-PANEL / 2.0, PANEL)
	_round_rect(Rect2(rect.position + Vector2(0, 8), rect.size), 26.0, Color(0.3, 0.35, 0.42, 0.15 * k))   # shadow
	_round_rect(rect, 26.0, Color(CREAM, k))
	_round_rect_outline(rect, 26.0, Color(Color("c9b8a5"), k), 3.0)
	# Its picture: a small gear at the top, so it reads as the gear's panel without words.
	_draw_gear(Vector2(0, -PANEL.y / 2.0 + 28.0), 11.0, Color(SOFT_INK, k))
	# Close: a small round x.
	var cc := close_centre()
	draw_circle(cc, CLOSE_R, Color(Color("efe6d8"), k))
	draw_line(cc + Vector2(-7, -7), cc + Vector2(7, 7), Color(SOFT_INK, k), 3.5)
	draw_line(cc + Vector2(7, -7), cc + Vector2(-7, 7), Color(SOFT_INK, k), 3.5)
	for j in LANGS.size():
		var c := row_centre(j)
		var on: bool = Menu.lang == LANGS[j]
		var sq := 1.0
		if j == _picked:
			sq = 1.0 - 0.06 * sin((1.0 - _pick_left / PICK_DELAY) * PI)
		var size := ROW * sq
		var r := Rect2(c - size / 2.0, size)
		_round_rect(r, size.y / 2.0, Color(Color("fdf1d6") if on else Color("f6efe4"), k))
		_round_rect_outline(r, size.y / 2.0, Color(WARM.darkened(0.1) if on else Color("d9cbb9"), k), 5.0 if on else 3.0)
		var name: String = NAMES[LANGS[j]]
		var fs := 28
		while fs > 18 and font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 80.0:
			fs -= 1
		var w := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font, Vector2(c.x - w / 2.0, c.y + fs * 0.35), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(INK, k))
		if on:   # a tick in a warm dot at the row's left
			var t := c + Vector2(-size.x / 2.0 + 30.0, 0)
			draw_circle(t, 15.0, Color(WARM, k))
			draw_polyline(PackedVector2Array([t + Vector2(-7, 0), t + Vector2(-2, 6), t + Vector2(8, -6)]), Color(INK, k), 3.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _round_rect_points(r: Rect2, rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	rad = minf(rad, minf(r.size.x, r.size.y) / 2.0)
	var corners := [r.position + Vector2(r.size.x - rad, rad), r.position + Vector2(r.size.x - rad, r.size.y - rad),
		r.position + Vector2(rad, r.size.y - rad), r.position + Vector2(rad, rad)]
	for ci in 4:
		var a0 := -PI / 2.0 + ci * PI / 2.0
		for s in 9:
			pts.append(corners[ci] + Vector2.from_angle(a0 + s * PI / 16.0) * rad)
	return pts


func _round_rect(r: Rect2, rad: float, col: Color) -> void:
	draw_colored_polygon(_round_rect_points(r, rad), col)


func _round_rect_outline(r: Rect2, rad: float, col: Color, width: float) -> void:
	var pts := _round_rect_points(r, rad)
	pts.append(pts[0])
	draw_polyline(pts, col, width, true)
