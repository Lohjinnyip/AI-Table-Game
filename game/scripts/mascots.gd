class_name Mascots
extends RefCounted
## The robot mascots, one per game (decided 23 Dec 2026). Each is in its world's colour on the start map (menu.gd
## THEME_RIM), except where that colour would vanish into the board behind it: then the opposite colour, with the
## map colour as an accent (Blocky: blue body, amber hat on the tan rug; Sprout: terracotta pot, leaf rim on the lawn;
## Doodle: an orange crayon with a blue-striped wrapper on the blue art table).
## They are all robots (README: the AI is not alive) and all
## keep the pebble bot's screen face, so every mood works for each; each has its own body, colour and antenna to
## fit its game's theme. Drawn round (0, 0), the size of the pebble bot (Robot.BODY_R).
##
## Robot draws the pebble bot itself. For any other design it calls draw_body and draw_screen, then draws its own
## moving eyes and mouth onto the screen, moved and scaled by FACE. Robot picks its design in _ready from its
## parent level's script (FOR_SCRIPT); anything not listed, such as the menu, keeps the pebble bot.

const SCREEN := Color("4a3b33")
const GLOW := Color("fff4e2")
const CHEEK := Color("f28b82")
const SUN := Color("f7d46b")
const SKY := Color("9cc9e8")
const DARK := Color("6b5a50")

const ORDER := ["gumdrop", "pebble", "scout", "can", "windup", "chug", "blocks", "bubble", "zoom", "kennel",
	"sprout", "doodle", "egg", "chef", "telly", "pelita", "bakul", "wau"]
const NAMES := {"pebble": "Pebble", "gumdrop": "Gumdrop", "scout": "Scout", "sprout": "Sprout", "windup": "Windup",
	"chug": "Chug", "can": "Drizzle", "blocks": "Blocky", "egg": "Hatch", "bubble": "Bubbles", "zoom": "Zoom", "kennel": "Kennel",
	"doodle": "Doodle", "chef": "Chef", "telly": "Telly", "pelita": "Pelita", "bakul": "Bakul", "wau": "Wau"}

## Which design goes with which level or game script (by file name). World 2 (Teach the robot) keeps the pebble bot.
const FOR_SCRIPT := {
	"level_rules.gd": "gumdrop", "level_clues.gd": "scout", "level_garden.gd": "can", "level_testfix.gd": "windup",
	"game_next.gd": "chug", "game_trying.gd": "blocks", "game_questions.gd": "bubble", "game_helpers.gd": "zoom",
	"game_groups.gd": "sprout", "game_draw.gd": "doodle", "game_make.gd": "egg", "game_suggest.gd": "chef",
	"game_mistakes.gd": "kennel", "game_free.gd": "telly",
	# The Jawi side (the user, 31 Dec 2026: "the robot design for the jawi version, dont be racist"; picked one per
	# game: an oil lamp, a market basket, a kite). Like every mascot they are things, not people: Terengganu crafts
	# and objects, never anyone's looks, clothes or faith.
	"play_jawi_huruf.gd": "pelita", "play_jawi_padan.gd": "bakul", "play_jawi_susun.gd": "wau",
}

## Each design's screen: [centre, width, height, round]. The pebble bot's is [Vector2(0, -11), 96, 70, false].
const FACE := {
	"pebble": [Vector2(0, -11), 96, 70, false],
	"gumdrop": [Vector2(0, -6), 92, 66, false],
	"scout": [Vector2(0, -12), 94, 66, false],
	"sprout": [Vector2(0, 2), 88, 64, false],
	"windup": [Vector2(0, -12), 96, 70, false],
	"chug": [Vector2(0, -16), 92, 66, false],
	"can": [Vector2(0, 2), 92, 66, false],
	"blocks": [Vector2(0, -4), 96, 70, false],
	"egg": [Vector2(0, 18), 86, 60, false],
	"bubble": [Vector2(0, -6), 84, 84, true],
	"zoom": [Vector2(0, -14), 92, 62, false],
	"kennel": [Vector2(0, -6), 88, 60, false],
	"doodle": [Vector2(0, 8), 88, 62, false],
	"chef": [Vector2(0, -4), 92, 66, false],
	"telly": [Vector2(-14, -2), 108, 90, false],
	"pelita": [Vector2(0, 18), 88, 56, false],
	"bakul": [Vector2(0, 14), 92, 62, false],
	"wau": [Vector2(0, -34), 84, 58, false],
}

## How much each design is shrunk so that, whichever way the robot turns, it stays inside the pebble bot's reach and
## never covers the level dots round it (play_level.gd, radius 132). Measured from the drawings.
const FIT := {
	"gumdrop": 0.92, "scout": 0.88, "can": 0.92, "windup": 1.0, "chug": 1.0, "blocks": 0.9, "bubble": 0.9,
	"zoom": 0.92, "kennel": 0.97, "sprout": 0.95, "doodle": 0.88, "egg": 0.9, "chef": 0.92, "telly": 0.88,
	"pelita": 0.9, "bakul": 0.9, "wau": 0.84,
}

static var _swing := 0.0
static var _bulb := SUN


## The design for a robot whose parent is `level` (by the level's script file name), or "pebble".
static func for_level(level: Node) -> String:
	if level == null or level.get_script() == null:
		return "pebble"
	return FOR_SCRIPT.get(level.get_script().resource_path.get_file(), "pebble")


## The dark screen the face glows on.
static func draw_screen(ci: CanvasItem, kind: String) -> void:
	var f: Array = FACE[kind]
	var k: float = f[2] / 70.0
	if f[3]:
		ci.draw_circle(f[0], f[2] * 0.5, SCREEN)
	else:
		_rrect(ci, Rect2(f[0] - Vector2(f[1], f[2]) * 0.5, Vector2(f[1], f[2])), 24.0 * k, SCREEN)


## A whole mascot with a still face ("idle" or "happy"), for sheets and previews.
## Draws at full size: callers scale by FIT themselves (Robot does).
static func draw(ci: CanvasItem, kind: String, mood := "idle") -> void:
	draw_body(ci, kind)
	var f: Array = FACE[kind]
	_face(ci, f[0], f[1], f[2], mood, f[3])


static func _e(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	Items._ellipse(ci, c, rx, ry, col, rot)


static func _box(ci: CanvasItem, c: Vector2, w: float, h: float, rad: float, col: Color) -> void:
	Things._soft_poly(ci, PackedVector2Array([c + Vector2(-w, -h), c + Vector2(w, -h), c + Vector2(w, h),
		c + Vector2(-w, h)]), minf(rad, minf(w, h) * 0.75), col)


## The face: a dark screen at c, w x h, with glowing eyes and a mouth. k scales the features.
static func _face(ci: CanvasItem, c: Vector2, w: float, h: float, mood: String, round_screen := false) -> void:
	var k := h / 70.0
	if round_screen:
		ci.draw_circle(c, h * 0.5, SCREEN)
	else:
		_rrect(ci, Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)), 24.0 * k, SCREEN)
	for sx in [-1.0, 1.0]:
		var eye := c + Vector2(sx * 22.0 * k, -4.0 * k)
		if mood == "happy":
			ci.draw_arc(eye + Vector2(0, 4 * k), 9 * k, PI * 1.1, PI * 1.9, 12, GLOW, 5.0 * k)
		else:
			_e(ci, eye, 7.5 * k, 10.0 * k, GLOW)
	if mood == "happy":
		ci.draw_arc(c + Vector2(0, 12 * k), 15 * k, PI * 0.15, PI * 0.85, 16, GLOW, 4.5 * k)
	else:
		ci.draw_arc(c + Vector2(0, 12 * k), 12 * k, PI * 0.25, PI * 0.75, 12, GLOW, 4.0 * k)


## A rectangle with round corners, like the pebble bot's screen.
static func _rrect(ci: CanvasItem, r: Rect2, radius: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var corners := [r.position + Vector2(r.size.x - radius, radius), r.position + r.size - Vector2(radius, radius),
		r.position + Vector2(radius, r.size.y - radius), r.position + Vector2(radius, radius)]
	for c in 4:
		for j in 7:
			var a := c * PI / 2.0 - PI / 2.0 + j * (PI / 2.0) / 6.0
			pts.append(corners[c] + Vector2.from_angle(a) * radius)
	ci.draw_colored_polygon(pts, col)


static func _cheeks(ci: CanvasItem, a: Vector2) -> void:
	for sx in [-1.0, 1.0]:
		ci.draw_circle(Vector2(sx * a.x, a.y), 7.0, Color(CHEEK, 0.85))


static func _antenna(ci: CanvasItem, from: Vector2, tip: Vector2, bulb: Color, r := 10.0) -> void:
	ci.draw_line(from, tip, SCREEN, 5.0)
	ci.draw_circle(tip, r, _bulb if bulb == SUN else bulb)
	ci.draw_circle(tip + Vector2(-r * 0.3, -r * 0.3), r * 0.25, Color(1, 1, 1, 0.6))


static func _arms(ci: CanvasItem, x: float, y: float, col: Color) -> void:
	for sx in [-1.0, 1.0]:
		_e(ci, Vector2(sx * x, y), 15, 24, col, sx * (0.35 + _swing))


static func _feet(ci: CanvasItem, x: float, y: float, col: Color) -> void:
	for sx in [-1.0, 1.0]:
		_e(ci, Vector2(sx * x, y), 19, 12, col)


## The body (everything but the face): arms swing by `swing`; a sun-coloured antenna bulb takes `bulb`, so it can
## blink while the robot thinks or dim while it sleeps.
static func draw_body(ci: CanvasItem, kind: String, swing := 0.0, bulb := SUN) -> void:
	_swing = swing
	_bulb = bulb
	match kind:
		"pebble":
			var c := Color("f6b48f")
			_arms(ci, 72, 12, Color("e58f6a"))
			_feet(ci, 27, 76, Color("e58f6a"))
			_antenna(ci, Vector2(0, -72), Vector2(0, -106), SUN)
			_e(ci, Vector2.ZERO, 75, 78, c)
			_cheeks(ci, Vector2(50, 34))
			ci.draw_circle(Vector2(0, 54), 9.0, SKY)
		"gumdrop":   # sweets: a gumdrop with sprinkles and a lollipop antenna
			var c := Color("86bde6")
			_arms(ci, 74, 22, c.darkened(0.12))
			_feet(ci, 30, 74, c.darkened(0.12))
			ci.draw_line(Vector2(0, -70), Vector2(0, -100), Color("fffaf2"), 6.0)
			ci.draw_circle(Vector2(0, -110), 15.0, Color("fffaf2"))
			ci.draw_arc(Vector2(0, -110), 9.0, 0, PI * 1.6, 12, Color("e27d8c"), 5.0)
			var pts := PackedVector2Array()
			for j in 13:
				pts.append(Vector2.from_angle(PI + j * PI / 12.0) * Vector2(80, 82) + Vector2(0, 8))
			pts.append(Vector2(84, 72))
			pts.append(Vector2(-84, 72))
			Things._soft_poly(ci, pts, 14.0, c)
			var sp := [Color("e27d8c"), Color("f7d46b"), Color("8cc084"), Color("fffaf2")]
			var at := [Vector2(-60, 40), Vector2(-30, 52), Vector2(10, 56), Vector2(48, 46), Vector2(-50, -46),
				Vector2(52, -40), Vector2(64, 18), Vector2(-68, 14)]
			for j in at.size():
				ci.draw_line(at[j] - Vector2.from_angle(j * 1.3) * 5, at[j] + Vector2.from_angle(j * 1.3) * 5,
					sp[j % sp.size()], 5.0)
		"scout":   # bugs: an explorer with two feelers and a satchel
			var c := Color("b39ddb")
			_arms(ci, 72, 14, c.darkened(0.14))
			_feet(ci, 27, 76, c.darkened(0.14))
			for sx in [-1.0, 1.0]:
				ci.draw_line(Vector2(sx * 26, -66), Vector2(sx * 50, -108), SCREEN, 5.0)
				ci.draw_circle(Vector2(sx * 50, -108), 9.0, _bulb)
			_e(ci, Vector2.ZERO, 80, 76, c)
			ci.draw_line(Vector2(-62, -40), Vector2(48, 58), Color("c9a27e"), 8.0)   # the satchel strap
			_box(ci, Vector2(48, 50), 16, 13, 5, Color("c9a27e"))
			_cheeks(ci, Vector2(-50, 34) * Vector2(1, 1))
		"sprout":   # garden: a flowerpot with a sprout growing out of its head
			var c := Color("de9671")
			_feet(ci, 28, 78, c.darkened(0.15))
			_arms(ci, 72, 20, c.darkened(0.15))
			ci.draw_line(Vector2(0, -66), Vector2(0, -104), Color("6fa866"), 5.0)
			_e(ci, Vector2(-16, -104), 18, 9, Color("8cc084"), 0.5)
			_e(ci, Vector2(16, -110), 18, 9, Color("8cc084"), -0.5)
			Things._soft_poly(ci, PackedVector2Array([Vector2(-72, -50), Vector2(72, -50), Vector2(56, 78),
				Vector2(-56, 78)]), 12.0, c)
			_box(ci, Vector2(0, -56), 84, 16, 10, Color("8cc084"))   # the rim, in the garden's leaf green
			_cheeks(ci, Vector2(46, 48))
		"windup":   # toys: a square tin toy with bolts and a wind-up key
			var c := Color("c9a27a")
			_feet(ci, 30, 76, c.darkened(0.18))
			_arms(ci, 78, 14, c.darkened(0.18))
			ci.draw_line(Vector2(76, 10), Vector2(100, 10), DARK, 8.0)   # the key
			_e(ci, Vector2(104, -4), 8, 13, DARK)
			_e(ci, Vector2(104, 24), 8, 13, DARK)
			_antenna(ci, Vector2(0, -70), Vector2(0, -98), Color("e27d8c"))
			_box(ci, Vector2.ZERO, 74, 74, 18, c)
			for p in [Vector2(-58, -58), Vector2(58, -58), Vector2(-58, 58), Vector2(58, 58)]:
				ci.draw_circle(p, 6.0, c.lightened(0.45))
			for j in 3:
				ci.draw_circle(Vector2(-20 + j * 20, 46), 6.0, [Color("e27d8c"), SUN, Color("8cc084")][j])
		"chug":   # trains: a little engine with a chimney hat
			var c := Color("e07a6c")
			for sx in [-1.0, 1.0]:
				ci.draw_circle(Vector2(sx * 34, 78), 17.0, DARK)
				ci.draw_circle(Vector2(sx * 34, 78), 7.0, Color("a8968a"))
			_arms(ci, 70, 14, c.darkened(0.15))
			_box(ci, Vector2(0, -84), 16, 20, 4, DARK)                    # the chimney
			_box(ci, Vector2(0, -102), 24, 7, 4, DARK)
			ci.draw_circle(Vector2(30, -100), 9.0, Color(1, 1, 1, 0.75))   # a puff of steam
			_box(ci, Vector2(0, 4), 66, 74, 22, c)
			_box(ci, Vector2(0, 50), 66, 9, 4, SUN)
		"can":   # spring garden and orchard: a watering can, its handle over its head and a sprinkler spout
			var c := Color("6fa866")
			_feet(ci, 28, 80, c.darkened(0.2))
			_arms(ci, 76, 22, c.darkened(0.2))
			ci.draw_arc(Vector2(-6, -62), 38.0, PI, TAU, 20, c.darkened(0.15), 12.0)    # the handle
			ci.draw_line(Vector2(56, 14), Vector2(104, -46), c.darkened(0.06), 16.0)       # the spout
			_e(ci, Vector2(110, -54), 13, 18, c.darkened(0.12), 0.7)                       # the sprinkler
			for j in 3:
				ci.draw_circle(Vector2(106 + j * 4, -60 + j * 5), 2.2, c.darkened(0.35))
			for j in 3:
				_e(ci, Vector2(124 + j * 6, -30 + j * 20), 4, 6, Color("9cc9e8"))          # drops
			_box(ci, Vector2(0, 8), 70, 72, 20, c)
			_box(ci, Vector2(0, -58), 72, 9, 5, c.darkened(0.08))                          # the rim
			ci.draw_line(Vector2(-58, -40), Vector2(-58, 60), Color(1, 1, 1, 0.3), 4.0)
			_cheeks(ci, Vector2(48, 46))
		"blocks":   # playroom: a stack of play blocks
			var c := Color("8fb8e8")
			_box(ci, Vector2(-30, 82), 22, 14, 5, Color("e27d8c"))                       # block feet
			_box(ci, Vector2(30, 82), 22, 14, 5, Color("8cc084"))
			for sx in [-1.0, 1.0]:
				_box(ci, Vector2(sx * 84, 14), 14, 20, 5, c.darkened(0.15))              # block arms
			_antenna(ci, Vector2(0, -96), Vector2(0, -118), SUN, 9.0)
			_box(ci, Vector2(0, -84), 28, 20, 6, Color("eeb050"))                       # a block hat (the world's amber)
			ci.draw_circle(Vector2(0, -84), 6.0, Color("fffaf2"))
			_box(ci, Vector2(0, 2), 72, 66, 12, c)
			for p in [Vector2(-60, -54), Vector2(60, -54), Vector2(-60, 58), Vector2(60, 58)]:
				ci.draw_circle(p, 4.0, c.darkened(0.12))
			ci.draw_circle(Vector2(-22, 82), 4.5, Color("fffaf2"))
			ci.draw_rect(Rect2(25.5, 77.5, 9, 9), Color("fffaf2"))
		"egg":   # critter hatchery: a speckled egg robot, its top shell lifted like a hat
			var c := Color("b39ddb")
			_feet(ci, 26, 88, c.darkened(0.15))
			_arms(ci, 68, 30, c.darkened(0.15))
			var zig := PackedVector2Array()
			var a0 := asin(-48.0 / 84.0)
			var xe := 70.0 * cos(a0)
			for j in 9:
				var dy := 0.0 if j == 0 or j == 8 else (6.0 if j % 2 == 1 else -5.0)
				zig.append(Vector2(-xe + j * 2.0 * xe / 8.0, -40.0 + dy))
			var low := PackedVector2Array(zig)
			for j in range(1, 24):
				var a := a0 + j * (PI - 2.0 * a0) / 24.0
				low.append(Vector2(0, 8) + Vector2(70 * cos(a), 84 * sin(a)))
			var cap := PackedVector2Array()
			for j in range(zig.size() - 1, -1, -1):
				cap.append(zig[j])
			for j in range(1, 12):
				var a := PI - a0 + j * (PI + 2.0 * a0) / 12.0
				cap.append(Vector2(0, 8) + Vector2(70 * cos(a), 84 * sin(a)))
			var hinge := Vector2(-xe, -40)
			var lifted := PackedVector2Array()
			for q in cap:
				lifted.append(hinge + (q - hinge).rotated(-0.22) + Vector2(0, -8))
			ci.draw_colored_polygon(low, c)
			var tip := hinge + (Vector2(0, -76) - hinge).rotated(-0.22) + Vector2(0, -8)
			_antenna(ci, tip, tip + Vector2(8, -24), SUN, 8.0)
			ci.draw_colored_polygon(lifted, c.lightened(0.08))
			for p in [Vector2(-56, 4), Vector2(54, 30), Vector2(-42, 62), Vector2(30, 74), Vector2(60, -12),
					Vector2(-8, 80)]:
				ci.draw_circle(p, 4.5, c.darkened(0.14))
			for p in [Vector2(-20, -62), Vector2(24, -58)]:
				ci.draw_circle(hinge + (p - hinge).rotated(-0.22) + Vector2(0, -8), 4.5, c.darkened(0.1))
			_cheeks(ci, Vector2(46, 56))
		"bubble":   # sea: a diving helmet with a round window and a periscope
			var c := Color("7ec4c4")
			_feet(ci, 30, 78, c.darkened(0.18))
			_arms(ci, 76, 20, c.darkened(0.18))
			ci.draw_line(Vector2(30, -66), Vector2(30, -96), SCREEN, 9.0)    # the periscope
			ci.draw_line(Vector2(30, -96), Vector2(48, -96), SCREEN, 9.0)
			ci.draw_circle(Vector2(52, -96), 7.0, SKY)
			ci.draw_circle(Vector2.ZERO, 80.0, c)
			ci.draw_circle(Vector2(0, -6), 54.0, Color("e8c27a"))           # the brass ring
			for j in 8:
				ci.draw_circle(Vector2(0, -6) + Vector2.from_angle(j * TAU / 8.0) * 48.0, 3.5, Color("c9a25e"))
			for j in 3:
				ci.draw_circle(Vector2(-72 - j * 5, -52 - j * 16), 4.0 + j * 1.5, Color(1, 1, 1, 0.6))
		"pelita":   # Huruf Jawi (the wooden house): a traditional brass pelita, the wick's flame on its spout
			# One joined shape (31 Dec 2026: the first lamp's parts floated apart; a kampung hurricane lantern came next,
			# but that is a factory design used the world over, so the user picked a traditional pelita): a low round
			# brass body with the face, a small lid, a long thin spout with the wick's flame at its tip, a handle loop
			# going into the body, a foot on a drip dish. No arms: the flame leans as it would have swung them, and it
			# takes the thinking blink.
			var c := Color("e3ad4f")
			var dark := c.darkened(0.22)
			_e(ci, Vector2(0, 84), 62, 10, dark)                                 # the drip dish ...
			_box(ci, Vector2(0, 72), 20, 10, 5, c.darkened(0.12))                 # ... and the foot on it
			var loop := PackedVector2Array([Vector2(-56, -12)])                   # the handle loop, into the body
			for j in 9:
				loop.append(Vector2(-86, 10) + Vector2.from_angle(PI * 1.5 - j * PI / 8.0) * 22.0)
			loop.append(Vector2(-60, 32))
			ci.draw_polyline(loop, dark, 10.0)
			Things._soft_poly(ci, PackedVector2Array([Vector2(40, -4), Vector2(98, -30), Vector2(108, -18),
				Vector2(52, 26)]), 5.0, c.darkened(0.06))                         # the long spout
			_box(ci, Vector2(104, -26), 7, 4, 3, dark)                            # its lip, where the wick sits
			var flame := Color("f2a649") if _bulb == SUN else _bulb
			ci.draw_circle(Vector2(104, -52), 30.0, Color(1.0, 0.86, 0.45, 0.25))   # its glow
			ci.draw_colored_polygon(PackedVector2Array([Vector2(104 + _swing * 16.0, -78), Vector2(115, -54),
				Vector2(117, -44), Vector2(112, -34), Vector2(96, -34), Vector2(91, -44), Vector2(93, -54)]), flame)
			_e(ci, Vector2(104, -44), 5.5, 8.0, Color("fff2b8"))
			_e(ci, Vector2(0, -30), 34, 12, c.darkened(0.06))                     # the small lid ...
			ci.draw_circle(Vector2(0, -44), 7.0, c.darkened(0.06))                # ... and its knob
			_e(ci, Vector2(0, 20), 78, 50, c)                                     # the low round brass body
			ci.draw_arc(Vector2(0, 20), 68.0, PI * 1.1, PI * 1.4, 10, Color(1, 1, 1, 0.35), 5.0)
			_box(ci, Vector2(0, 58), 44, 5, 3, Color("2f8f7a"))                   # a band in the house's teal ...
			for j in 6:                                                          # ... woven with gold
				var x := -35.0 + j * 14.0
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 4, 58), Vector2(x, 54), Vector2(x + 4, 58),
					Vector2(x, 62)]), Color("f2cf6a"))
			_cheeks(ci, Vector2(58, 36))
		"bakul":   # Pasar Payang (the market): a woven basket, fruit peeking over its rim, a striped awning for a hat
			var c := Color("d9a866")
			_feet(ci, 28, 82, c.darkened(0.2))
			_arms(ci, 76, 20, c.darkened(0.16))
			# The awning stands on wooden posts that go down behind the fruit into the rim (31 Dec 2026: it floated).
			for sx in [-1.0, 1.0]:
				ci.draw_line(Vector2(sx * 62, -122), Vector2(sx * 62, -48), c.darkened(0.38), 7.0)
			for j in 6:                                                          # the awning, striped, scalloped
				var x0 := -66.0 + j * 22.0
				var col := Color("e58f6a") if j % 2 == 0 else Color("fffaf2")
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x0, -128), Vector2(x0 + 22, -128), Vector2(x0 + 22, -114),
					Vector2(x0, -114)]), col)
				ci.draw_circle(Vector2(x0 + 11, -114), 11.0, col)
			ci.draw_line(Vector2(-68, -128), Vector2(68, -128), Color("c9734f"), 5.0)
			ci.draw_circle(Vector2(0, -134), 7.0, _bulb)
			# A heap of Terengganu market fruit, tucked behind the rim: orange, rambutan, bananas, mangosteen.
			_e(ci, Vector2(-48, -73), 18, 17, Color("f2a649"))
			_e(ci, Vector2(-46, -90), 6, 3.5, Color("6fa866"), -0.4)
			ci.draw_circle(Vector2(-54, -79), 4.0, Color(1, 1, 1, 0.4))
			for j in 10:                                                         # the rambutan's soft spikes
				var a := j * TAU / 10.0
				ci.draw_line(Vector2(-16, -78) + Vector2.from_angle(a) * 11.0, Vector2(-16, -78) + Vector2.from_angle(a) * 17.0,
					Color("b83b3b"), 3.0)
			ci.draw_circle(Vector2(-16, -78), 13.0, Color("df5454"))
			ci.draw_circle(Vector2(-20, -82), 3.5, Color(1, 1, 1, 0.4))
			for j in 3:                                                          # a hand of bananas
				var bc := Vector2(34 - j * 7, -58 + j * 2)
				ci.draw_arc(bc, 24.0, PI * 1.08, PI * 1.6, 12, Color("f7d46b").darkened(0.06 * j), 9.0)
			ci.draw_line(Vector2(36, -80), Vector2(42, -92), Color("8a6a3e"), 5.0)
			ci.draw_circle(Vector2(54, -72), 15.0, Color("6b3a5a"))               # the mangosteen ...
			for j in 4:                                                          # ... and its green cap
				_e(ci, Vector2(54, -85) + Vector2((j - 1.5) * 6.0, 0), 4.5, 3.0, Color("6fa866"), (j - 1.5) * 0.5)
			ci.draw_circle(Vector2(49, -77), 3.5, Color(1, 1, 1, 0.3))
			Things._soft_poly(ci, PackedVector2Array([Vector2(-80, -48), Vector2(80, -48), Vector2(62, 80),
				Vector2(-62, 80)]), 12.0, c.darkened(0.16))                         # the basket (dark between the strands)
			# Its weave: rows of cane strands, with upright stakes (narrowing to the base) passing over every other
			# crossing, the next row the other way, so it goes over and under.
			for row in 9:
				var y := -36.0 + row * 13.5
				var half := 80.0 - (y + 48.0) * (18.0 / 128.0) - 7.0
				ci.draw_line(Vector2(-half, y), Vector2(half, y), c.lightened(0.04 if row % 2 == 0 else 0.0), 10.0)
				for k in range(-4, 5):
					if (row + k + 8) % 2 == 0:
						var x := k * 17.0 * half / 72.0
						ci.draw_line(Vector2(x, y - 6.5), Vector2(x, y + 6.5), c.darkened(0.07), 9.0)
			_box(ci, Vector2(0, -50), 86, 11, 6, c.darkened(0.12))               # the rim, bound with cane
			for j in 10:
				var x := -78.0 + j * 17.4
				ci.draw_line(Vector2(x, -58), Vector2(x + 8, -42), c.darkened(0.25), 3.0)
			_cheeks(ci, Vector2(50, 46))
		"wau":   # Pantai Batu Buruk (the beach): a wau bulan kite, wide wings, a crescent-moon tail, its head on top
			var c := Color("6fb7c4")
			var trim := Color("df5454")
			var gold := Color("f2cf6a")
			# One joined outline like a real wau bulan (31 Dec 2026: the first one's head and tail floated, and a round
			# head over arm-like wings looked like a person). Refined from descriptions of real ones (KiteLife, 1998;
			# my-best-kite.com): pointed wing tips with paper tassels hanging from them, the crescent ("bulan") lower
			# sail, a bow clamped at the neck, and cut-paper leaves and vines. The horns' points, the bow's size and
			# the pattern's layout are drawn simple for the table.
			var cream := Color("fffaf2")
			var tail_side := [Vector2(108, 20), Vector2(104, 44), Vector2(94, 66), Vector2(70, 86), Vector2(36, 98)]
			var tail := PackedVector2Array(tail_side)
			tail.append(Vector2(0, 101))
			for j in range(tail_side.size() - 1, -1, -1):
				var q: Vector2 = tail_side[j]
				tail.append(Vector2(-q.x, q.y))
			for q in [Vector2(-88, 40), Vector2(-62, 53), Vector2(-30, 58), Vector2(0, 60), Vector2(30, 58), Vector2(62, 53),
					Vector2(88, 40)]:
				tail.append(q)
			ci.draw_colored_polygon(tail, trim)                                  # the crescent lower sail
			var tail_rim := tail.duplicate()
			tail_rim.append(tail[0])
			ci.draw_polyline(tail_rim, gold, 3.0)
			for sx in [-1.0, 1.0]:                                               # a vine along the crescent
				var vine := PackedVector2Array()
				for q in [Vector2(14, 80), Vector2(40, 77), Vector2(66, 68), Vector2(86, 52), Vector2(98, 34)]:
					vine.append(q * Vector2(sx, 1))
				ci.draw_polyline(vine, cream, 2.5)
				_e(ci, Vector2(sx * 52, 81), 6, 3, cream, sx * 0.3)
				_e(ci, Vector2(sx * 80, 54), 6, 3, cream, sx * -0.9)
			# Its right half, head to waist; the wing points (x past 56) turn about the wing's root as its arms swing.
			var pivot := Vector2(56, -44)
			var turn := Transform2D(_swing * 0.5, Vector2.ZERO)
			var wing := func(q: Vector2) -> Vector2: return pivot + turn * (q - pivot) if q.x > 56.0 else q
			var right := PackedVector2Array()
			for h in [Vector2(8, -82), Vector2(16, -76), Vector2(46, -76), Vector2(78, -80), Vector2(102, -87),
					Vector2(120, -96), Vector2(114, -80), Vector2(108, -62), Vector2(96, -42), Vector2(78, -22), Vector2(60, -6),
					Vector2(44, 10), Vector2(26, 26), Vector2(16, 42), Vector2(14, 66)]:
				right.append(wing.call(h))
			var body := PackedVector2Array([Vector2(0, -92)])
			body.append_array(right)
			for j in range(right.size() - 1, -1, -1):                           # the left half mirrors it
				body.append(right[j] * Vector2(-1, 1))
			for sx in [-1.0, 1.0]:                                               # paper tassels from the wing tips
				var tip: Vector2 = wing.call(Vector2(119, -94)) * Vector2(sx, 1)
				ci.draw_line(tip, tip + Vector2(0, 12), DARK, 2.0)
				ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-3, 10), tip + Vector2(3, 10), tip + Vector2(7, 30),
					tip + Vector2(-7, 30)]), gold)
				for k in 3:
					var x := -4.0 + k * 4.0
					ci.draw_line(tip + Vector2(x, 18), tip + Vector2(x * 1.4, 30), trim, 1.5)
			ci.draw_colored_polygon(body, c)                                     # the kite
			var frame := Color(SCREEN, 0.35)
			ci.draw_line(Vector2(0, -88), Vector2(0, 64), frame, 3.0)           # its bamboo spine ...
			var spar_right := PackedVector2Array()                               # ... and the bamboo across its wings
			for h in [Vector2(46, -66), Vector2(78, -70), Vector2(102, -79), Vector2(116, -90)]:
				spar_right.append(wing.call(h))
			var spar := PackedVector2Array()
			for j in range(spar_right.size() - 1, -1, -1):
				spar.append(spar_right[j] * Vector2(-1, 1))
			spar.append_array(spar_right)
			ci.draw_polyline(spar, frame, 3.0)
			var rim := body.duplicate()
			rim.append(body[0])
			ci.draw_polyline(rim, gold, 4.0)
			for sx in [-1.0, 1.0]:                                               # cut-paper leaves and a vine on each wing
				var vine := PackedVector2Array()
				for h in [Vector2(46, -48), Vector2(70, -52), Vector2(90, -60), Vector2(106, -78)]:
					vine.append(wing.call(h) * Vector2(sx, 1))
				ci.draw_polyline(vine, gold, 3.0)
				for leaf in [[Vector2(60, -57), -0.5], [Vector2(82, -50), 0.5], [Vector2(98, -74), -0.7]]:
					var at: Vector2 = wing.call(leaf[0]) * Vector2(sx, 1)
					_e(ci, at, 7, 3.5, cream, sx * (leaf[1] + _swing * 0.5))
				var flower: Vector2 = wing.call(Vector2(68, -30)) * Vector2(sx, 1)   # a flower at the wing's root
				ci.draw_circle(flower, 9.0, cream)
				ci.draw_circle(flower, 4.5, trim)
			ci.draw_arc(Vector2(0, -52), 60.0, PI * 1.143, PI * 1.857, 18, DARK, 5.0)   # the bow over the neck
			ci.draw_line(Vector2(-54, -78), Vector2(54, -78), DARK, 2.5)        # its humming ribbon
			for sx in [-1.0, 1.0]:
				ci.draw_circle(Vector2(sx * 54, -78), 5.0, trim)
			ci.draw_circle(Vector2(0, -84), 10.0, trim)                          # the bow's clamp at the neck ...
			ci.draw_circle(Vector2(0, -84), 6.5, _bulb)                          # ... is the bulb
			for p in [Vector2(0, 24), Vector2(0, 80)]:                           # gold diamonds down the middle
				var d: Vector2 = p
				ci.draw_colored_polygon(PackedVector2Array([d + Vector2(0, -8), d + Vector2(7, 0), d + Vector2(0, 8),
					d + Vector2(-7, 0)]), gold)
			_cheeks(ci, Vector2(46, 2))
		"zoom":   # vehicles: a car-shaped robot on wheels with a light on top
			var c := Color("f7d46b")
			_arms(ci, 86, -2, c.darkened(0.15))
			for sx in [-1.0, 1.0]:
				ci.draw_circle(Vector2(sx * 52, 58), 24.0, DARK)
				ci.draw_circle(Vector2(sx * 52, 58), 10.0, Color("a8968a"))
			_e(ci, Vector2(0, -66), 18, 14, Color("e27d8c"))                 # the light
			ci.draw_circle(Vector2(-5, -71), 4.0, Color(1, 1, 1, 0.6))
			_box(ci, Vector2(0, -8), 90, 52, 34, c)
			_box(ci, Vector2(0, 36), 70, 8, 4, c.darkened(0.12))             # the bumper
			for sx in [-1.0, 1.0]:
				ci.draw_circle(Vector2(sx * 76, 12), 9.0, Color("fffaf2"))   # headlights
		"kennel":   # pets: a dog kennel with a bone on its roof and an arched doorway
			var c := Color("e8939c")
			_feet(ci, 30, 80, c.darkened(0.18))
			_arms(ci, 76, 24, c.darkened(0.18))
			Things._soft_poly(ci, PackedVector2Array([Vector2(0, -96), Vector2(80, -36), Vector2(72, 80), Vector2(-72, 80),
				Vector2(-80, -36)]), 12.0, c)
			Things._soft_poly(ci, PackedVector2Array([Vector2(0, -100), Vector2(86, -34), Vector2(74, -24), Vector2(0, -80),
				Vector2(-74, -24), Vector2(-86, -34)]), 6.0, Color("9c7b62"))   # the roof
			for sx in [-1.0, 1.0]:                                                # a bone on top
				ci.draw_circle(Vector2(sx * 16, -100), 6.0, Color("fffaf2"))
				ci.draw_circle(Vector2(sx * 16, -110), 6.0, Color("fffaf2"))
			ci.draw_line(Vector2(-14, -105), Vector2(14, -105), Color("fffaf2"), 9.0)
			ci.draw_circle(Vector2(0, 62), 20.0, c.darkened(0.3))                 # the doorway
			ci.draw_rect(Rect2(-20, 62, 40, 18), c.darkened(0.3))
		"doodle":   # drawing: a crayon with a paper wrapper. Orange, not the map's blue: blue would vanish on the
			# blue art table, so the blue is in the wrapper's stripes instead.
			var c := Color("ee9a5c")
			_feet(ci, 26, 86, c.darkened(0.18))
			_arms(ci, 66, 22, c.darkened(0.18))
			Things._soft_poly(ci, PackedVector2Array([Vector2(0, -126), Vector2(54, -56), Vector2(-54, -56)]), 8.0, c.lightened(0.15))
			ci.draw_circle(Vector2(0, -114), 9.0, c.darkened(0.25))
			_box(ci, Vector2(0, 14), 58, 76, 16, c)
			_box(ci, Vector2(0, 14), 58, 50, 6, Color("fffaf2"))             # the wrapper
			for y in [-30.0, 56.0]:
				ci.draw_line(Vector2(-58, y), Vector2(58, y), Color("8fbfe0"), 6.0)   # the wrapper's blue stripes
		"chef":   # food: a round cook in a puffy hat
			var c := Color("f2a649")
			_feet(ci, 27, 76, c.darkened(0.15))
			_arms(ci, 72, 14, c.darkened(0.15))
			ci.draw_line(Vector2(80, 10), Vector2(96, -40), Color("9c7b62"), 6.0)   # a wooden spoon
			_e(ci, Vector2(98, -48), 9, 13, Color("9c7b62"), 0.3)
			_e(ci, Vector2.ZERO, 74, 76, c)
			for p in [Vector2(-28, -94), Vector2(0, -102), Vector2(28, -94)]:
				ci.draw_circle(p, 24.0, Color("fffaf2"))
			_box(ci, Vector2(0, -74), 48, 14, 6, Color("fffaf2"))
			_cheeks(ci, Vector2(50, 40))
		"telly":   # the last game: an old telly with rabbit-ear antennae and knobs
			var c := Color("eeb07a")
			for sx in [-1.0, 1.0]:
				ci.draw_line(Vector2(sx * 30, 64), Vector2(sx * 40, 88), DARK, 7.0)
				ci.draw_line(Vector2(sx * 10, -64), Vector2(sx * 46, -112), SCREEN, 4.0)
				ci.draw_circle(Vector2(sx * 46, -112), 7.0, Color("e27d8c") if sx < 0 else SKY)
			_arms(ci, 90, 6, c.darkened(0.15))
			_box(ci, Vector2.ZERO, 88, 68, 24, c)
			ci.draw_circle(Vector2(66, -24), 8.0, c.darkened(0.25))
			ci.draw_circle(Vector2(66, 4), 8.0, c.darkened(0.25))
			for j in 3:
				ci.draw_line(Vector2(58, 26 + j * 9), Vector2(74, 26 + j * 9), c.darkened(0.2), 3.0)
