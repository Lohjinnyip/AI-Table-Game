class_name StartPick
extends Node2D
## The first screen: what to learn (the user, 31 Dec 2026: "when start add a select what u want to learn. AI > then go
## to your current game screen (rounding). JAWI > then go to another game screen same rounding but different games";
## picked: two big round buttons, the pebble bot for AI and a big ج for Jawi, a house button on each menu to come back).
##
## Two big bubbles float round the middle of the table, slowly (one turn in 2 minutes, as the menu's rings), each
## upright for the kids at the nearest edge, so everyone round the table sees both the right way up as they pass. A tap
## squishes one and opens its menu (Menu.side). They ease to a stop while a finger is down, so a moving one is easy to
## hit. The gear buttons (language) are here too, as on the menu. Calm: no flashing, nothing fast.

## A side was chosen: "ai" or "jawi".
signal chosen(side: String)

const CENTRE := Vector2(540, 540)
const TABLE_R := 540.0
const ORBIT_R := 236.0       # the bubbles' middles, from the table's middle
const BUBBLE_R := 162.0
const SPIN_SPEED := TAU / 120.0
const SPIN_EASE := 0.25
const START_DELAY := 0.35    # a chosen bubble squishes this long before its menu opens
const SIDES: Array[String] = ["ai", "jawi"]
const RIM := {"ai": Color("e58f6a"), "jawi": Color("2f8f7a")}
const JAWI_GREEN := Color("2f8f7a")
const INK := Color("4a3b33")
const TITLE := {"ai": {"en": "AI", "ms": "AI", "zh": "AI", "jawi": "AI"},   # ("AI" stays in Latin letters in Jawi)
	"jawi": {"en": "Jawi", "ms": "Jawi", "zh": "爪夷文"}}

var settings: SettingsButton
var robot: Robot             # the pebble bot, in the AI bubble
var spin := 0.0
var spin_speed := SPIN_SPEED
var _time := 0.0
var _squish: Array[float] = [0.0, 0.0]
var _picked := -1
var _touches := {}           # index -> {start, robot}
var _bg: Baked


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("1b2a2f"))
	add_child(Sfx.new())
	Menu.add_chinese_font()
	Lang.setup_font()
	_bg = Baked.new(_paint_background)
	_bg.ring = Vector2(0.0, 548.0)
	_bg.show_behind_parent = true
	add_child(_bg)
	robot = Robot.new()
	add_child(robot)
	settings = SettingsButton.new()
	settings.language_changed.connect(func(_l): queue_redraw())
	add_child(settings)   # last child: it gets touches first
	_place_robot()


## Where bubble `i` (0: AI, 1: Jawi) is now.
func bubble_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(spin + i * PI) * ORBIT_R


## Bubble `i`'s turn: upright for the kids at the nearest edge.
func bubble_rot(i: int) -> float:
	return (bubble_pos(i) - CENTRE).angle() - PI / 2.0


func bubble_at(p: Vector2) -> int:
	for i in 2:
		if p.distance_to(bubble_pos(i)) <= BUBBLE_R:
			return i
	return -1


func _input(event: InputEvent) -> void:
	var e := event as InputEventScreenTouch
	if e == null:
		return
	if e.pressed:
		if e.position.distance_to(CENTRE) <= TABLE_R:
			_touches[e.index] = {"start": e.position}
		return
	if not _touches.has(e.index):
		return
	var t: Dictionary = _touches[e.index]
	_touches.erase(e.index)
	if e.position.distance_to(t["start"]) < 24.0:
		_tap(e.position)


func _tap(p: Vector2) -> void:
	var i := bubble_at(p)
	if i < 0:
		Sfx.play("tap")
		return
	if _picked >= 0:
		return
	if i == 0 and p.distance_to(robot.position) <= Robot.BODY_R * robot.scale.x:
		robot.set_mood("giggle", 0.6)
	_picked = i
	_squish[i] = START_DELAY
	Sfx.play("pop")
	create_tween().tween_callback(func(): chosen.emit(SIDES[i])).set_delay(START_DELAY)


func _process(delta: float) -> void:
	_time += delta
	for i in 2:
		_squish[i] = maxf(0.0, _squish[i] - delta)
	var want := 0.0 if not _touches.is_empty() or _picked >= 0 or settings.is_open() else SPIN_SPEED
	spin_speed = move_toward(spin_speed, want, SPIN_EASE * delta)
	spin = fmod(spin + spin_speed * delta, TAU)
	_place_robot()
	queue_redraw()


## The pebble bot sits in the AI bubble, turning with it, looking out at the kids at that edge.
func _place_robot() -> void:
	var p := bubble_pos(0)
	var rot := bubble_rot(0)
	var s := _bubble_squish(0)
	robot.position = p + Vector2(0, -30).rotated(rot)
	robot.rotation = rot
	robot.scale = Vector2(0.92, 0.92) * s
	robot.look_at_pos = p + Vector2(0, 300).rotated(rot)


func _bubble_squish(i: int) -> Vector2:
	var f := 0.0
	if _squish[i] > 0.0:
		var k: float = 1.0 - _squish[i] / START_DELAY
		f = sin(k * TAU) * 0.1 * (1.0 - k)
	return Vector2(1.0 + f, 1.0 - f)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	for i in 2:
		var p := bubble_pos(i)
		draw_circle(p + (p - CENTRE).normalized() * 9.0, BUBBLE_R, Color(0.3, 0.35, 0.42, 0.12))   # soft shadow
		var key := "start bubble %s %s" % [SIDES[i], Menu.lang]
		Stamp.draw(self, key, Vector2.ONE * (BUBBLE_R + 4.0), _paint_bubble.bind(SIDES[i]), p, bubble_rot(i), Color.WHITE,
			_bubble_squish(i))


## Bubble `side` centred on (0, 0), facing up: a cream bubble with a rim in its colour, its picture and its word.
func _paint_bubble(ci: CanvasItem, side: String) -> void:
	var rim: Color = RIM[side]
	ci.draw_circle(Vector2.ZERO, BUBBLE_R, Color("fffaf2"))
	ci.draw_arc(Vector2.ZERO, BUBBLE_R - 6.0, 0, TAU, 96, rim, 12.0)
	ci.draw_arc(Vector2.ZERO, BUBBLE_R - 22.0, 0, TAU, 96, rim.lerp(Color("fffaf2"), 0.75), 5.0)
	ci.draw_arc(Vector2.ZERO, BUBBLE_R - 22.0, -2.55, -1.75, 20, Color(1, 1, 1, 0.9), 7.0)   # shine
	var font := ThemeDB.fallback_font
	if side == "jawi":
		# A big ج, with two smaller letters beside it, in Jawi green.
		_centred(ci, "ب", Vector2(-78, -2), 54, JAWI_GREEN.lerp(Color("fffaf2"), 0.45))
		_centred(ci, "ت", Vector2(78, -2), 54, JAWI_GREEN.lerp(Color("fffaf2"), 0.45))
		_centred(ci, "ج", Vector2(0, -6), 130, JAWI_GREEN)
	var title := Lang.pick(TITLE[side], Menu.lang)
	var size := 46
	while size > 24 and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > BUBBLE_R * 1.3:
		size -= 2
	_centred(ci, title, Vector2(0, 104), size, INK)


## `text` centred on `at` (its middle at `at`, whatever its script).
static func _centred(ci: CanvasItem, text: String, at: Vector2, size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var line := TextLine.new()
	line.add_string(text, font, size)
	line.draw(ci.get_canvas_item(), at - Vector2(line.get_line_width(), line.get_line_ascent() + line.get_line_descent()) / 2.0,
		col)


func _paint_background(ci: CanvasItem) -> void:
	for k in 20:   # the menu's sky: cream in the middle, a soft blue at the edge
		var t := k / 20.0
		ci.draw_circle(CENTRE, TABLE_R * (1.0 - t), Menu.SKY.lerp(Menu.SKY_MIDDLE, smoothstep(0.0, 0.8, t)))
	for i in 48:
		var a0 := i * TAU / 48.0
		ci.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	for j in 72:   # a trail of little bubbles along the path the two big ones float round
		ci.draw_circle(CENTRE + Vector2.from_angle(j * TAU / 72.0) * ORBIT_R, 3.5, Color(1, 1, 1, 0.6))
