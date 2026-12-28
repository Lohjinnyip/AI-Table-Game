class_name MascotPixels
extends RefCounted
## The 14 game mascots (mascots.gd) as real pixel art, for the pixel look (the user, 28 Dec 2026: "go ahead with the
## 14 robots"), in the pebble bot's style (robot.gd _pebble_pixels): the same shapes and colours as Mascots.draw_body,
## built pixel by pixel (PixelArt) with hard edges, soft coloured outlines, round shading lit from the top left, a
## shine on the body and a glassy screen. Tiny details (sprinkles, bolts, rivets) are flat, so they don't turn into
## all outline.
## Each picture is built already shrunk by the design's FIT (so it is drawn at one art pixel per pixel, never scaled),
## once, while the level opens (prepare), and kept for every robot:
##   "full": the body with its arms resting; "armless": the body for swinging arms, with each arm ("arm") drawn
##   turned on its own; antenna bulbs that blink or dim (the sun-coloured ones) are small pictures of their own
##   ("bulb"), placed at bulbs().

const SCREEN := Mascots.SCREEN
const SUN := Mascots.SUN
const SKY := Mascots.SKY
const DARK := Mascots.DARK
const CREAM := Color("fffaf2")
const PINK := Color("e27d8c")
const LEAF := Color("8cc084")
const HALF := Vector2(150, 142)   # each picture reaches this far from the body's middle (before FIT)

## Each design's arms: [x, y, colour] (Mascots._arms). Blocky's block arms don't swing: they are in its body.
const ARMS := {
	"gumdrop": [74, 22, Color("86bde6")], "scout": [72, 14, Color("b39ddb")], "sprout": [72, 20, Color("de9671")],
	"windup": [78, 14, Color("c9a27a")], "chug": [70, 14, Color("e07a6c")], "can": [76, 22, Color("6fa866")],
	"egg": [68, 30, Color("b39ddb")], "bubble": [76, 20, Color("7ec4c4")], "zoom": [86, -2, Color("f7d46b")],
	"kennel": [76, 24, Color("e8939c")], "doodle": [66, 22, Color("ee9a5c")], "chef": [72, 14, Color("f2a649")],
	"telly": [90, 6, Color("eeb07a")],
}
## How much darker each design's arms and feet are than its body (as in Mascots.draw_body).
const LIMB_DARK := {
	"gumdrop": 0.12, "scout": 0.14, "sprout": 0.15, "windup": 0.18, "chug": 0.15, "can": 0.2, "egg": 0.15,
	"bubble": 0.18, "zoom": 0.15, "kennel": 0.18, "doodle": 0.18, "chef": 0.15, "telly": 0.15,
}

static var _tex := {}

var pa: PixelArt
var k := 1.0          # the design's FIT
var arms := true      # draw the resting arms (the "full" picture)


static func has(kind: String) -> bool:
	return Mascots.FACE.has(kind) and kind != "pebble"


## Builds every picture `kind` needs (call while the level opens: it takes a moment on the table).
static func prepare(kind: String) -> void:
	if not has(kind):
		return
	picture(kind, "full")
	picture(kind, "armless")
	if ARMS.has(kind):
		arm(kind)
	for b in bulbs(kind):
		bulb(SUN, b[1] * _fit(kind))


## The body picture: "full" or "armless".
static func picture(kind: String, part: String) -> Texture2D:
	var key := "%s %s" % [kind, part]
	if not _tex.has(key):
		var m := MascotPixels.new()
		m.k = _fit(kind)
		m.arms = part == "full"
		m.pa = PixelArt.new(HALF * m.k)
		m._body(kind)
		_tex[key] = m.pa.texture()
	return _tex[key]


## One arm, upright, centred on its shoulder (turn it by sx * (0.35 + swing), at arm_at).
static func arm(kind: String) -> Texture2D:
	var key := "%s arm" % kind
	if not _tex.has(key):
		var f := _fit(kind)
		var pa := PixelArt.new(Vector2(17, 26) * f)
		pa.ellipse(Vector2.ZERO, 15 * f, 24 * f, PixelArt.tones(_limb(kind)))
		_tex[key] = pa.texture()
	return _tex[key]


## Where the arm on side `sx` (-1 or 1) turns, in the picture's frame (already shrunk by FIT).
static func arm_at(kind: String, sx: float) -> Vector2:
	var a: Array = ARMS[kind]
	return Vector2(sx * a[0], a[1]) * _fit(kind)


## The blinking antenna bulbs: [[centre (before FIT), radius (before FIT)], ...].
static func bulbs(kind: String) -> Array:
	match kind:
		"scout":
			return [[Vector2(-50, -108), 9.0], [Vector2(50, -108), 9.0]]
		"blocks":
			return [[Vector2(0, -118), 9.0]]
		"egg":
			return [[_egg_tip() + Vector2(8, -24), 8.0]]
	return []


## A round bulb of radius `r` (game units) in `col`, with a shine.
static func bulb(col: Color, r: float) -> Texture2D:
	var key := "bulb %s %.1f" % [col.to_html(), r]
	if not _tex.has(key):
		var pa := PixelArt.new(Vector2.ONE * (r + 2.0))
		pa.circle(Vector2.ZERO, r, PixelArt.tones(col), true)
		_tex[key] = pa.texture()
	return _tex[key]


static func _fit(kind: String) -> float:
	return Mascots.FIT.get(kind, 1.0)


static func _limb(kind: String) -> Color:
	return (ARMS[kind][2] as Color).darkened(LIMB_DARK.get(kind, 0.15))


# ---------------------------------------------------------------- drawing helpers, in the design's own units (x k)

func _t(col: Color) -> Array:
	return PixelArt.tones(col)


func _e(c: Vector2, rx: float, ry: float, t: Variant, rot := 0.0, shine := false) -> void:
	pa.ellipse(c * k, rx * k, ry * k, t, rot, shine)


func _c(c: Vector2, r: float, t: Variant, shine := false) -> void:
	pa.circle(c * k, r * k, t, shine)


func _box(c: Vector2, w: float, h: float, rad: float, t: Variant, shine := false) -> void:
	pa.box(c * k, w * k, h * k, rad * k, t, shine)


func _line(a: Vector2, b: Vector2, width: float, col: Color, edge := true) -> void:
	pa.line(a * k, b * k, width * k, col, col.darkened(0.4) if edge else Color(0, 0, 0, 0))


func _poly(pts: Array, t: Variant, round_by := 0.0, shine := false) -> void:
	var p := PackedVector2Array()
	for v in pts:
		p.append(v * k)
	pa.poly(p, t, round_by * k, shine)


func _arms(kind: String) -> void:
	if not arms:
		return
	var a: Array = ARMS[kind]
	for sx in [-1.0, 1.0]:
		_e(Vector2(sx * a[0], a[1]), 15, 24, _t(_limb(kind)), sx * 0.35)


func _feet(x: float, y: float, col: Color) -> void:
	for sx in [-1.0, 1.0]:
		_e(Vector2(sx * x, y), 19, 12, _t(col))


func _cheeks(a: Vector2, body: Color) -> void:
	for sx in [-1.0, 1.0]:
		_e(Vector2(sx * a.x, a.y), 7.5, 6.0, Mascots.CHEEK.lerp(body, 0.15))
		pa.dot(Vector2(sx * a.x - 3, a.y - 2) * k, Mascots.CHEEK.lightened(0.45))


## An antenna stalk; a fixed-colour bulb is drawn here, a blinking (sun-coloured) one is a picture of its own.
func _antenna(from: Vector2, tip: Vector2, col: Color, r := 10.0) -> void:
	_line(from, tip, 5.0, SCREEN.lightened(0.12))
	if col != SUN:
		_c(tip, r, _t(col), true)


## The dark glass screen, as on the pebble bot: a lighter rim at the top left and small glints.
func _screen(kind: String) -> void:
	var f: Array = Mascots.FACE[kind]
	var glass := [SCREEN.lightened(0.07), SCREEN, SCREEN.darkened(0.08), SCREEN.darkened(0.45)]
	var c: Vector2 = f[0]
	var w: float = f[1]
	var h: float = f[2]
	if f[3]:
		_c(c, h * 0.5, glass)
	else:
		_box(c, w * 0.5, h * 0.5, 24.0 * h / 70.0, glass)
	var g := c + Vector2(-w * 0.5 + 11, -h * 0.5 + 15)
	for j in 4:   # glints on the glass, top left
		pa.dot((g + Vector2(j * 1.7, -j * 1.7)) * k, Color(1, 1, 1, 0.3))
		pa.dot((g + Vector2(6 + j * 1.7, -3 - j * 1.7)) * k, Color(1, 1, 1, 0.18))


static func _egg_tip() -> Vector2:
	var a0 := asin(-48.0 / 84.0)
	var hinge := Vector2(-70.0 * cos(a0), -40)
	return hinge + (Vector2(0, -76) - hinge).rotated(-0.22) + Vector2(0, -8)


# ---------------------------------------------------------------- the 14 designs (as in Mascots.draw_body)

func _body(kind: String) -> void:
	var limb: Color = _limb(kind) if ARMS.has(kind) else Color.WHITE
	match kind:
		"gumdrop":   # sweets: a gumdrop with sprinkles and a lollipop antenna
			var c := Color("86bde6")
			_arms(kind)
			_feet(30, 74, limb)
			_line(Vector2(0, -70), Vector2(0, -100), 6.0, CREAM)
			_c(Vector2(0, -110), 15.0, _t(CREAM))
			pa.arc(Vector2(0, -110) * k, 9.0 * k, 0.0, PI * 1.6, 5.0 * k, PINK)
			var pts := []
			for j in 13:
				pts.append(Vector2.from_angle(PI + j * PI / 12.0) * Vector2(80, 82) + Vector2(0, 8))
			pts.append(Vector2(84, 72))
			pts.append(Vector2(-84, 72))
			_poly(pts, _t(c), 14.0, true)
			var sp := [PINK, SUN, LEAF, CREAM]
			var at := [Vector2(-60, 40), Vector2(-30, 52), Vector2(10, 56), Vector2(48, 46), Vector2(-50, -46),
				Vector2(52, -40), Vector2(64, 18), Vector2(-68, 14)]
			for j in at.size():
				var d := Vector2.from_angle(j * 1.3) * 5
				_line(at[j] - d, at[j] + d, 5.0, sp[j % sp.size()], false)
		"scout":   # bugs: an explorer with two feelers and a satchel
			var c := Color("b39ddb")
			_arms(kind)
			_feet(27, 76, limb)
			for sx in [-1.0, 1.0]:
				_line(Vector2(sx * 26, -66), Vector2(sx * 50, -108), 5.0, SCREEN.lightened(0.12))
			_e(Vector2.ZERO, 80, 76, _t(c), 0.0, true)
			_line(Vector2(-62, -40), Vector2(48, 58), 8.0, Color("c9a27e"))   # the satchel strap
			_box(Vector2(48, 50), 16, 13, 5, _t(Color("c9a27e")))
			_cheeks(Vector2(50, 34), c)
		"sprout":   # garden: a flowerpot with a sprout growing out of its head
			var c := Color("de9671")
			_feet(28, 78, limb)
			_arms(kind)
			_line(Vector2(0, -66), Vector2(0, -104), 5.0, Color("6fa866"))
			_e(Vector2(-16, -104), 18, 9, _t(LEAF), 0.5)
			_e(Vector2(16, -110), 18, 9, _t(LEAF), -0.5)
			_poly([Vector2(-72, -50), Vector2(72, -50), Vector2(56, 78), Vector2(-56, 78)], _t(c), 12.0, true)
			_box(Vector2(0, -56), 84, 16, 10, _t(LEAF))   # the rim, in the garden's leaf green
			_cheeks(Vector2(46, 48), c)
		"windup":   # toys: a square tin toy with bolts and a wind-up key
			var c := Color("c9a27a")
			_feet(30, 76, limb)
			_arms(kind)
			_line(Vector2(76, 10), Vector2(100, 10), 8.0, DARK)   # the key
			_e(Vector2(104, -4), 8, 13, _t(DARK))
			_e(Vector2(104, 24), 8, 13, _t(DARK))
			_antenna(Vector2(0, -70), Vector2(0, -98), PINK)
			_box(Vector2.ZERO, 74, 74, 18, _t(c), true)
			for p in [Vector2(-58, -58), Vector2(58, -58), Vector2(-58, 58), Vector2(58, 58)]:
				_c(p, 6.0, c.lightened(0.45))
				pa.dot((p + Vector2(1.5, 1.5)) * k, c.darkened(0.2))
			for j in 3:
				_c(Vector2(-20 + j * 20, 46), 6.0, [PINK, SUN, LEAF][j])
		"chug":   # trains: a little engine with a chimney hat
			var c := Color("e07a6c")
			for sx in [-1.0, 1.0]:
				_c(Vector2(sx * 34, 78), 17.0, _t(DARK))
				_c(Vector2(sx * 34, 78), 7.0, Color("a8968a"))
			_arms(kind)
			_box(Vector2(0, -84), 16, 20, 4, _t(DARK))   # the chimney
			_box(Vector2(0, -102), 24, 7, 4, _t(DARK))
			_c(Vector2(30, -100), 9.0, Color(1, 1, 1, 0.75))   # a puff of steam
			_box(Vector2(0, 4), 66, 74, 22, _t(c), true)
			_box(Vector2(0, 50), 66, 9, 4, _t(SUN))
		"can":   # spring garden and orchard: a watering can, its handle over its head and a sprinkler spout
			var c := Color("6fa866")
			_feet(28, 80, limb)
			_arms(kind)
			pa.arc(Vector2(-6, -62) * k, 38.0 * k, PI, TAU, 12.0 * k, _t(c.darkened(0.15)))   # the handle
			_line(Vector2(56, 14), Vector2(104, -46), 16.0, c.darkened(0.06))   # the spout
			_e(Vector2(110, -54), 13, 18, _t(c.darkened(0.12)), 0.7)            # the sprinkler
			for j in 3:
				pa.dot(Vector2(106 + j * 4, -60 + j * 5) * k, c.darkened(0.35))
			for j in 3:
				_e(Vector2(124 + j * 6, -30 + j * 20), 4, 6, SKY)              # drops
			_box(Vector2(0, 8), 70, 72, 20, _t(c), true)
			_box(Vector2(0, -58), 72, 9, 5, _t(c.darkened(0.08)))               # the rim
			_cheeks(Vector2(48, 46), c)
		"blocks":   # playroom: a stack of play blocks
			var c := Color("8fb8e8")
			_box(Vector2(-30, 82), 22, 14, 5, _t(PINK))   # block feet
			_box(Vector2(30, 82), 22, 14, 5, _t(LEAF))
			for sx in [-1.0, 1.0]:
				_box(Vector2(sx * 84, 14), 14, 20, 5, _t(c.darkened(0.15)))   # block arms
			_antenna(Vector2(0, -96), Vector2(0, -118), SUN, 9.0)
			_box(Vector2(0, -84), 28, 20, 6, _t(Color("eeb050")))   # a block hat (the world's amber)
			_c(Vector2(0, -84), 6.0, CREAM)
			_box(Vector2(0, 2), 72, 66, 12, _t(c), true)
			for p in [Vector2(-60, -54), Vector2(60, -54), Vector2(-60, 58), Vector2(60, 58)]:
				_c(p, 4.0, c.darkened(0.12))
			_c(Vector2(-22, 82), 4.5, CREAM)
			_box(Vector2(30, 82), 4.5, 4.5, 0.0, CREAM)
		"egg":   # critter hatchery: a speckled egg robot, its top shell lifted like a hat
			var c := Color("b39ddb")
			_feet(26, 88, limb)
			_arms(kind)
			var zig := []
			var a0 := asin(-48.0 / 84.0)
			var xe := 70.0 * cos(a0)
			for j in 9:
				var dy := 0.0 if j == 0 or j == 8 else (6.0 if j % 2 == 1 else -5.0)
				zig.append(Vector2(-xe + j * 2.0 * xe / 8.0, -40.0 + dy))
			var low := zig.duplicate()
			for j in range(1, 24):
				var a := a0 + j * (PI - 2.0 * a0) / 24.0
				low.append(Vector2(0, 8) + Vector2(70 * cos(a), 84 * sin(a)))
			var cap := []
			for j in range(zig.size() - 1, -1, -1):
				cap.append(zig[j])
			for j in range(1, 12):
				var a := PI - a0 + j * (PI + 2.0 * a0) / 12.0
				cap.append(Vector2(0, 8) + Vector2(70 * cos(a), 84 * sin(a)))
			var hinge := Vector2(-xe, -40)
			var lifted := []
			for q in cap:
				lifted.append(hinge + (q - hinge).rotated(-0.22) + Vector2(0, -8))
			_poly(low, _t(c), 0.0, false)
			var tip := _egg_tip()
			_antenna(tip, tip + Vector2(8, -24), SUN, 8.0)
			_poly(lifted, _t(c.lightened(0.08)), 0.0, true)
			for p in [Vector2(-56, 4), Vector2(54, 30), Vector2(-42, 62), Vector2(30, 74), Vector2(60, -12),
					Vector2(-8, 80)]:
				_c(p, 4.5, c.darkened(0.14))
			for p in [Vector2(-20, -62), Vector2(24, -58)]:
				_c(hinge + (p - hinge).rotated(-0.22) + Vector2(0, -8), 4.5, c.darkened(0.1))
			_cheeks(Vector2(46, 56), c)
		"bubble":   # sea: a diving helmet with a round window and a periscope
			var c := Color("7ec4c4")
			_feet(30, 78, limb)
			_arms(kind)
			_line(Vector2(30, -66), Vector2(30, -96), 9.0, SCREEN.lightened(0.12))   # the periscope
			_line(Vector2(30, -96), Vector2(48, -96), 9.0, SCREEN.lightened(0.12))
			_c(Vector2(52, -96), 7.0, _t(SKY))
			_c(Vector2.ZERO, 80.0, _t(c), true)
			_c(Vector2(0, -6), 54.0, _t(Color("e8c27a")))   # the brass ring
			for j in 8:
				_c(Vector2(0, -6) + Vector2.from_angle(j * TAU / 8.0) * 48.0, 3.5, Color("c9a25e"))
			for j in 3:
				_c(Vector2(-72 - j * 5, -52 - j * 16), 4.0 + j * 1.5, Color(1, 1, 1, 0.6))
		"zoom":   # vehicles: a car-shaped robot on wheels with a light on top
			var c := Color("f7d46b")
			_arms(kind)
			for sx in [-1.0, 1.0]:
				_c(Vector2(sx * 52, 58), 24.0, _t(DARK))
				_c(Vector2(sx * 52, 58), 10.0, Color("a8968a"))
			_e(Vector2(0, -66), 18, 14, _t(PINK), 0.0, true)   # the light
			_box(Vector2(0, -8), 90, 52, 34, _t(c), true)
			_box(Vector2(0, 36), 70, 8, 4, _t(c.darkened(0.12)))   # the bumper
			for sx in [-1.0, 1.0]:
				_c(Vector2(sx * 76, 12), 9.0, _t(CREAM))   # headlights
		"kennel":   # pets: a dog kennel with a bone on its roof and an arched doorway
			var c := Color("e8939c")
			_feet(30, 80, limb)
			_arms(kind)
			_poly([Vector2(0, -96), Vector2(80, -36), Vector2(72, 80), Vector2(-72, 80), Vector2(-80, -36)], _t(c),
				12.0, true)
			_poly([Vector2(0, -100), Vector2(86, -34), Vector2(74, -24), Vector2(0, -80), Vector2(-74, -24),
				Vector2(-86, -34)], _t(Color("9c7b62")), 6.0)   # the roof
			var bone := [Vector2(-16, -100), Vector2(-16, -110), Vector2(16, -100), Vector2(16, -110)]
			_line(Vector2(-14, -105), Vector2(14, -105), 9.0, CREAM)   # a bone on top
			for p in bone:
				_c(p, 6.0, _t(CREAM))
			_c(Vector2(0, 62), 20.0, c.darkened(0.3))   # the doorway
			_box(Vector2(0, 71), 20, 9, 0.0, c.darkened(0.3))
		"doodle":   # drawing: an orange crayon with a blue-striped paper wrapper
			var c := Color("ee9a5c")
			_feet(26, 86, limb)
			_arms(kind)
			_poly([Vector2(0, -126), Vector2(54, -56), Vector2(-54, -56)], _t(c.lightened(0.15)), 8.0)
			_c(Vector2(0, -114), 9.0, c.darkened(0.25))
			_box(Vector2(0, 14), 58, 76, 16, _t(c), true)
			_box(Vector2(0, 14), 58, 50, 6, _t(CREAM))   # the wrapper
			for y in [-30.0, 56.0]:
				_line(Vector2(-57, y), Vector2(57, y), 6.0, Color("8fbfe0"), false)   # the wrapper's blue stripes
		"chef":   # food: a round cook in a puffy hat
			var c := Color("f2a649")
			_feet(27, 76, limb)
			_arms(kind)
			_line(Vector2(80, 10), Vector2(96, -40), 6.0, Color("9c7b62"))   # a wooden spoon
			_e(Vector2(98, -48), 9, 13, _t(Color("9c7b62")), 0.3)
			_e(Vector2.ZERO, 74, 76, _t(c), 0.0, true)
			for p in [Vector2(-28, -94), Vector2(28, -94), Vector2(0, -102)]:
				_c(p, 24.0, _t(CREAM))
			_box(Vector2(0, -74), 48, 14, 6, _t(CREAM))
			_cheeks(Vector2(50, 40), c)
		"telly":   # the last game: an old telly with rabbit-ear antennae and knobs
			var c := Color("eeb07a")
			for sx in [-1.0, 1.0]:
				_line(Vector2(sx * 30, 64), Vector2(sx * 40, 88), 7.0, DARK)
				_line(Vector2(sx * 10, -64), Vector2(sx * 46, -112), 4.0, SCREEN.lightened(0.12), false)
				_c(Vector2(sx * 46, -112), 7.0, _t(PINK if sx < 0 else SKY))
			_arms(kind)
			_box(Vector2.ZERO, 88, 68, 24, _t(c), true)
			_c(Vector2(66, -24), 8.0, _t(c.darkened(0.25)))
			_c(Vector2(66, 4), 8.0, _t(c.darkened(0.25)))
			for j in 3:
				_line(Vector2(58, 26 + j * 9), Vector2(74, 26 + j * 9), 3.0, c.darkened(0.2), false)
	_screen(kind)
