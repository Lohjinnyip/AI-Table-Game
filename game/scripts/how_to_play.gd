class_name HowToPlay
extends Node2D
## The "How to play" banner (the user, 28 Dec 2026: at the start of the game "display a word say Tutorial and then
## show how to play the game first with the ghost hand, then let the player play"; they picked the words "How to
## play"). It shows for a few seconds as the guided round starts on a world's first level (BeltLevel.GUIDE_WORDS),
## then not again ("words only at the start"): a soft cream pill on the table's wooden rim at every player's seat,
## facing them, so nothing being played is covered. It fades in and out gently; nothing moves or flickers.
##
## Speed (README "Drawing rule"): the pill is one stamp per language, the same picture at every seat (only turned),
## made on the level's first frame (where a hitch is allowed) and kept, so showing it later costs one draw call a seat.

const TEXT := {"en": "How to play", "ms": "Cara bermain", "zh": "怎么玩"}
const R := 494.0                  # the pill's middle, from the table's centre: on the wooden rim
const FONT_SIZE := 30
const HEIGHT := 25.0              # half the pill's height
const FILL := Color("fff8ec")
const LINE := Color("c79a6b")
const INK := Color("6b4f3a")
const FADE := 0.35

var lang := "en"
var on := false                   # BeltLevel turns this on and off
var a := 0.0                      # how visible, easing to `on`
var _drawn_a := -1.0


func _init() -> void:
	z_index = 58   # over the level, under the tutorial hand (60)


func _process(delta: float) -> void:
	a = move_toward(a, 1.0 if on else 0.0, delta / FADE)
	if a != _drawn_a:
		queue_redraw()


func _key() -> String:
	return "how to play " + lang


func _half() -> Vector2:
	var w := ThemeDB.fallback_font.get_string_size(Lang.pick(TEXT, lang), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	return Vector2(minf(w / 2.0 + 30.0, 128.0), HEIGHT + 4.0)


func _draw() -> void:
	_drawn_a = a
	var key := _key()
	if not Stamp.has(key):
		# The level's first frame: make the picture now (drawn see-through, so nothing shows) and keep it.
		Stamp.draw(self, key, _half(), _paint, CENTRE_OFF, 0.0, Color(1, 1, 1, 0.0))
		Stamp.keep(key)
		return
	if a <= 0.0:
		return
	var k := a * a * (3.0 - 2.0 * a)
	for s in Players.seats:
		var at := BeltLevel.CENTRE + Vector2.from_angle(s) * R
		Stamp.draw(self, key, _half(), _paint, at, s - PI / 2.0, Color(1, 1, 1, k))


const CENTRE_OFF := Vector2(-400, -400)   # off the round table, for making the picture unseen


## The pill, centred on (0, 0), text upright for someone at the bottom edge.
func _paint(ci: CanvasItem) -> void:
	var half := _half() - Vector2(4, 4)
	var sb := StyleBoxFlat.new()
	sb.bg_color = FILL
	sb.border_color = LINE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(int(half.y))
	sb.anti_aliasing = true
	ci.draw_style_box(sb, Rect2(-half, half * 2.0))
	var font := ThemeDB.fallback_font
	var text: String = Lang.pick(TEXT, lang)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var asc := font.get_ascent(FONT_SIZE)
	var desc := font.get_descent(FONT_SIZE)
	ci.draw_string(font, Vector2(-w / 2.0, (asc - desc) / 2.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)
