class_name PlayerPicker
extends Node2D
## "How many players?" (docs/PLAYERS-PLAN.md): shown each time a game is chosen, before it opens.
## Four round buttons with 1, 2, 3 and 4 little crayon kids, and a small number on each. There's no "up" on the
## table, so the four buttons are there four times, near each edge, each set facing its edge. Each set has the
## question in words above it ("How many players?", the user: "need to have like context saying how much play"), and
## thin lines from the middle to the edge split the table into its four quarters, one set in each ("a thin line from
## the middle to the edge of 4 quaters").
## The kid who taps one becomes seat 1 at the angle they tapped (the others are spread evenly, see Players).
## Calm: it fades in slowly; a tapped button swells a little; nothing flashes.

## A count was tapped: how many players, and the angle (from the centre) of the finger that tapped it.
signal picked(count: int, tap_angle: float)

const CENTRE := Vector2(540, 540)
const TABLE_R := 540.0
const GROUP_ANGLES := [PI / 2.0, 0.0, -PI / 2.0, PI]   # bottom, right, top, left
const BUTTON_RING := 392.0   # how far the buttons sit from the centre
const BUTTON_R := 52.0
const STEP := 0.29           # radians between buttons in a set (about 115 px at BUTTON_RING)
const FADE_IN := 0.6
const PICK_DELAY := 0.35     # the tapped button swells, then the game opens
const RIMS := [Color("9cc9e8"), Color("8cc084"), Color("eeb050"), Color("e27d8c")]
## The kids: a mix like a Malaysian classroom (the user: "multi culture like in malaysia and boy or girl").
## Different skin tones and hair, girls and boys taking turns in the list (so any two kids side by side are a girl and
## a boy), and two girls in a tudung. Kept simple and kind: the same round face and eyes for everyone.
## [style, skin, hair (or tudung) colour, shirt]
const KIDS := [
	["tudung", Color("e8b48a"), Color("c497d6"), Color("8cc084")],
	["short", Color("f6d6b8"), Color("2f2622"), Color("6f8fc4")],
	["pigtails", Color("b97a52"), Color("2f2622"), Color("f2c94c")],
	["curly", Color("8a5a3c"), Color("241c19"), Color("e58f6a")],
	["bob", Color("f3d2b3"), Color("2f2622"), Color("e27d8c")],
	["spiky", Color("d9a074"), Color("3a2c25"), Color("8cc084")],
	["tudung", Color("c98f6a"), Color("6fb7c4"), Color("eeb050")],
	["short", Color("a8714d"), Color("241c19"), Color("c497d6")],
	["ponytail", Color("e0ac80"), Color("4a3328"), Color("6f8fc4")],
	["short", Color("eec5a0"), Color("2f2622"), Color("df5454")],
]
const INK := Color("4a3b33")
## The question over each set of buttons, in the menu's language (EN, MS, ZH share the key).
const ASK := {"en": "How many players?", "ms": "Berapa ramai pemain?", "zh": "几个人玩？"}
const ASK_RING := 268.0      # the question's middle, from the centre: between the little table and the buttons
const ASK_SIZE := 30
const QUARTER_LINE := Color("cdb89c")

var time := 0.0
var chosen := -1        # the count tapped (1 to 4), or -1
var chosen_at := -1     # which button (0 to 15) swells
var _down := {}         # touch index -> button index it went down on


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


## The 16 buttons: [centre, rotation (upright for its edge), count].
func buttons() -> Array:
	var out := []
	for g in GROUP_ANGLES:
		for k in 4:
			var a: float = g + (1.5 - k) * STEP   # 1 on the kid's left, 4 on their right
			out.append([CENTRE + Vector2.from_angle(a) * BUTTON_RING, a - PI / 2.0, k + 1])
	return out


func button_at(p: Vector2) -> int:
	var bs := buttons()
	for i in bs.size():
		if p.distance_to(bs[i][0]) <= BUTTON_R + 6.0:
			return i
	return -1


## Picks a count as if button i were tapped at point p (the checks use this too).
func pick(i: int, p: Vector2) -> void:
	if chosen > 0 or i < 0:
		return
	chosen = buttons()[i][2]
	chosen_at = i
	Sfx.play("pop")
	var tap_angle := (p - CENTRE).angle()
	var n := chosen
	get_tree().create_timer(PICK_DELAY).timeout.connect(func(): picked.emit(n, tap_angle))


func _input(event: InputEvent) -> void:
	var e := event as InputEventScreenTouch
	if e == null:
		return
	get_viewport().set_input_as_handled()   # the menu underneath never gets these taps
	if time < FADE_IN * 0.5:   # the finger that chose the game is still lifting
		return
	if e.pressed:
		_down[e.index] = button_at(e.position)
	elif _down.has(e.index):
		var i: int = _down[e.index]
		_down.erase(e.index)
		if i >= 0 and button_at(e.position) == i:
			pick(i, e.position)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var k := clampf(time / FADE_IN, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	draw_circle(CENTRE, TABLE_R, Color(Color("f3e9dc"), 0.88 * k))   # a soft veil over the menu
	_draw_quarters(k)
	_draw_centre(k)
	_draw_asks(k)
	var bs := buttons()
	for i in bs.size():
		_draw_button(bs[i][0], bs[i][1], bs[i][2], k, i == chosen_at, i / 4)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Thin lines from the little table in the middle out to the edge, between the sets of buttons: the four quarters.
func _draw_quarters(k: float) -> void:
	for g in GROUP_ANGLES:
		var dir := Vector2.from_angle(g + PI / 4.0)
		draw_line(CENTRE + dir * 120.0, CENTRE + dir * (TABLE_R - 14.0), Color(QUARTER_LINE, 0.8 * k), 2.5, true)


## "How many players?" over each set of buttons, upright for that edge. A stamp (made as the picker opens) with
## plain words, like "How to play" (Stamp.PIXEL_PLAIN "players ask").
func _draw_asks(k: float) -> void:
	var text: String = ASK.get(Menu.lang, ASK["en"])
	var font := ThemeDB.fallback_font
	var half := Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ASK_SIZE).x / 2.0 + 6.0, 24.0)
	for g in GROUP_ANGLES:
		Stamp.draw(self, "players ask %s" % Menu.lang, half, _paint_ask.bind(text, half), CENTRE + Vector2.from_angle(g) *
			ASK_RING, g - PI / 2.0, Color(1, 1, 1, k))


func _paint_ask(ci: CanvasItem, text: String, half: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var y := (font.get_ascent(ASK_SIZE) - font.get_descent(ASK_SIZE)) / 2.0
	ci.draw_string(font, Vector2(-half.x + 6.0, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, ASK_SIZE, INK)


## The middle: a small round table with four kids round it, so the question reads as "how many of you?".
func _draw_centre(k: float) -> void:
	draw_set_transform(CENTRE, 0.0, Vector2.ONE)
	draw_circle(Vector2(0, 6), 118.0, Color(0.35, 0.3, 0.2, 0.06 * k))
	draw_circle(Vector2.ZERO, 112.0, Color(Color("fffaf2"), k))
	draw_arc(Vector2.ZERO, 112.0, 0, TAU, 64, Color(Color("d8c8b0"), k), 4.0)
	draw_circle(Vector2.ZERO, 44.0, Color(Color("e0bf94"), k))   # the table
	draw_arc(Vector2.ZERO, 44.0, 0, TAU, 48, Color(Color("c9a27a"), k), 3.0)
	for i in 4:
		var a := PI / 2.0 + i * TAU / 4.0
		draw_set_transform(CENTRE + Vector2.from_angle(a) * 76.0, a - PI / 2.0, Vector2.ONE)
		_draw_kid(Vector2.ZERO, 1.5, [0, 3, 4, 7][i], k)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_button(at: Vector2, rot: float, n: int, k: float, swelling: bool, group: int) -> void:
	var s := 1.1 if swelling else 1.0   # a little bigger once tapped, held still
	draw_set_transform(at, rot, Vector2.ONE * s)
	var rim: Color = RIMS[n - 1]
	draw_circle(Vector2(0, 5), BUTTON_R + 2.0, Color(0.35, 0.3, 0.2, 0.08 * k))
	draw_circle(Vector2.ZERO, BUTTON_R, Color(Color("fffaf2"), k))
	draw_arc(Vector2.ZERO, BUTTON_R - 2.0, 0, TAU, 40, Color(rim, k), 5.0 if swelling else 4.0)
	if swelling:
		draw_circle(Vector2.ZERO, BUTTON_R - 5.0, Color(rim, 0.18 * k))
	# The kids, side by side (four in two rows).
	var places: Array = [[Vector2(0, -8)], [Vector2(-14, -8), Vector2(14, -8)],
		[Vector2(-25, -6), Vector2(0, -10), Vector2(25, -6)],
		[Vector2(-13, -20), Vector2(13, -20), Vector2(-13, 2), Vector2(13, 2)]][n - 1]
	var size := 1.3 if n < 4 else 1.0
	for j in places.size():
		_draw_kid(places[j] * 1.25, size, (group * 4 + n * 2 + j) % KIDS.size(), k)   # each set shows other kids
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-20, BUTTON_R - 10.0), str(n), HORIZONTAL_ALIGNMENT_CENTER, 40, 17, Color(INK, 0.8 * k))


## A little crayon kid from KIDS: shoulders in a shirt, a round face, hair (or a tudung), two eyes. Still.
func _draw_kid(at: Vector2, s: float, j: int, k: float) -> void:
	var kid: Array = KIDS[j]
	var style: String = kid[0]
	var skin := Color(kid[1], k)
	var hair := Color(kid[2], k)
	var h := at + Vector2(0, -1) * s   # the middle of the head
	if style == "tudung":
		# A headscarf: round over the head, falling over the shoulders, with the face showing in front.
		Items._ellipse(self, at + Vector2(0, 14) * s, 10.5 * s, 8.0 * s, Color(kid[3], k))
		Items._ellipse(self, h + Vector2(0, 8) * s, 11.0 * s, 8.5 * s, hair)
		draw_circle(h, 10.0 * s, hair)
		Items._ellipse(self, h + Vector2(0, 1.2) * s, 6.6 * s, 7.4 * s, skin)
		draw_arc(h + Vector2(0, 1.2) * s, 7.2 * s, PI * 0.15, PI * 0.85, 10, Color(kid[2].darkened(0.12), k), 1.6 * s)
	else:
		Items._ellipse(self, at + Vector2(0, 14) * s, 10.5 * s, 8.0 * s, Color(kid[3], k))   # shoulders
		match style:
			"pigtails":
				draw_circle(h + Vector2(-9.5, 3) * s, 3.8 * s, hair)
				draw_circle(h + Vector2(9.5, 3) * s, 3.8 * s, hair)
			"ponytail":
				draw_circle(h + Vector2(8.5, -5) * s, 4.2 * s, hair)
				draw_circle(h + Vector2(6.8, -3.6) * s, 1.4 * s, Color(Color("e27d8c"), k))   # a hair tie
			"bob":   # straight hair to the chin on both sides, never below it
				Items._ellipse(self, h + Vector2(-6.2, 2.5) * s, 4.2 * s, 6.2 * s, hair)
				Items._ellipse(self, h + Vector2(6.2, 2.5) * s, 4.2 * s, 6.2 * s, hair)
			"curly":
				for q in 7:
					draw_circle(h + Vector2.from_angle(PI + q * PI / 6.0) * 8.2 * s, 3.4 * s, hair)
			"spiky":
				for q in 3:
					var x := (q - 1) * 4.5
					draw_colored_polygon(PackedVector2Array([h + Vector2(x - 3.5, -6) * s, h + Vector2(x + 1.0, -12.5) * s,
						h + Vector2(x + 3.5, -6) * s]), hair)
		draw_circle(h + Vector2(0, -1.6) * s, 8.8 * s, hair)   # the hair on top
		var face_w := 6.0 if style == "bob" else 7.2   # the bob's hair frames a narrower face
		Items._ellipse(self, h + Vector2(0, 2.0) * s, face_w * s, 6.8 * s, skin)
	draw_circle(h + Vector2(-2.8, 2.2) * s, 1.25 * s, Color(INK, k))
	draw_circle(h + Vector2(2.8, 2.2) * s, 1.25 * s, Color(INK, k))
	draw_arc(h + Vector2(0, 4.2) * s, 2.0 * s, PI * 0.2, PI * 0.8, 6, Color(INK, 0.7 * k), 0.9 * s)   # a small smile
