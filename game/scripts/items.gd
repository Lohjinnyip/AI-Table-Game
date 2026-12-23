class_name Items
extends RefCounted
## The picture cards: what each item is, the clues the robot can see, and how each one is drawn.
## Colours come from the soft crayon palette (README section 3); the crayon layer adds the outlines.
## The colours are also clues the robot learns from, so keep kinds that should look alike close and others apart.

const KINDS := {
	"apple_red":    {"apple": true,  "colour": Color("df5454"), "shape": "apple",  "stem": 1.0, "leaf": 1.0, "size": 1.0,  "pattern": 0.0},
	"apple_green":  {"apple": true,  "colour": Color("9ccb69"), "shape": "apple",  "stem": 1.0, "leaf": 0.0, "size": 1.0,  "pattern": 0.0},
	"apple_yellow": {"apple": true,  "colour": Color("f5d36b"), "shape": "apple",  "stem": 1.0, "leaf": 1.0, "size": 0.95, "pattern": 0.0},
	"apple_small":  {"apple": true,  "colour": Color("c8504a"), "shape": "apple",  "stem": 1.0, "leaf": 0.0, "size": 0.78, "pattern": 0.0},
	"apple_blush":  {"apple": true,  "colour": Color("ec8a5a"), "shape": "apple",  "stem": 1.0, "leaf": 1.0, "size": 1.05, "pattern": 0.0},
	"ball":         {"apple": false, "colour": Color("e46a63"), "shape": "ball",   "stem": 0.0, "leaf": 0.0, "size": 1.0,  "pattern": 1.0},
	"tomato":       {"apple": false, "colour": Color("e9684b"), "shape": "tomato", "stem": 0.0, "leaf": 1.0, "size": 0.95, "pattern": 0.0},
	"orange":       {"apple": false, "colour": Color("f2a649"), "shape": "orange", "stem": 0.0, "leaf": 1.0, "size": 1.0,  "pattern": 0.3},
	"pear":         {"apple": false, "colour": Color("bccb62"), "shape": "pear",   "stem": 1.0, "leaf": 1.0, "size": 1.05, "pattern": 0.0},
	"strawberry":   {"apple": false, "colour": Color("e65f66"), "shape": "berry",  "stem": 0.0, "leaf": 1.0, "size": 0.75, "pattern": 0.6},
	"banana":       {"apple": false, "colour": Color("f7d46b"), "shape": "banana", "stem": 1.0, "leaf": 0.0, "size": 1.1,  "pattern": 0.0},
	"grapes":       {"apple": false, "colour": Color("8f6bb0"), "shape": "grapes", "stem": 1.0, "leaf": 0.0, "size": 1.0,  "pattern": 0.5},
	"cherry":       {"apple": false, "colour": Color("b8404c"), "shape": "cherry", "stem": 1.0, "leaf": 0.0, "size": 0.6,  "pattern": 0.0},
}

## How round each shape is: one of the clues the robot compares.
const ROUNDNESS := {"apple": 0.9, "ball": 1.0, "tomato": 0.95, "orange": 1.0, "pear": 0.55,
	"berry": 0.5, "banana": 0.0, "grapes": 0.3, "cherry": 0.8}

const STEM := Color("7a5236")
const LEAF := Color("6fa866")


static func kinds(apples: bool) -> Array[String]:
	var out: Array[String] = []
	for k in KINDS:
		if KINDS[k]["apple"] == apples:
			out.append(k)
	return out


## One card: an item kind with a small random change in colour and size, so no two cards are identical.
static func make(kind: String) -> Dictionary:
	var k: Dictionary = KINDS[kind]
	var c: Color = k["colour"]
	c = c.lightened(randf_range(0.0, 0.1)) if randf() < 0.5 else c.darkened(randf_range(0.0, 0.1))
	return {"kind": kind, "apple": k["apple"], "colour": c, "size": k["size"] * randf_range(0.93, 1.07)}


## The clues the robot sees: colour (r, g, b), roundness, stem, leaf, size, pattern, and redness
## (how much redder than green it is: the way a child sees "red").
static func features(item: Dictionary) -> PackedFloat32Array:
	var k: Dictionary = KINDS[item["kind"]]
	var c: Color = item["colour"]
	return PackedFloat32Array([c.r, c.g, c.b, ROUNDNESS[k["shape"]], k["stem"], k["leaf"], item["size"], k["pattern"],
		clampf(c.r - c.g, 0.0, 1.0)])


static func draw(ci: CanvasItem, item: Dictionary, at: Vector2, r: float) -> void:
	var k: Dictionary = KINDS[item["kind"]]
	var col: Color = item["colour"]
	r *= item["size"]
	match k["shape"]:
		"apple":
			ci.draw_line(at + Vector2(0, -0.55 * r), at + Vector2(0.12 * r, -1.05 * r), STEM, maxf(2.0, 0.13 * r))
			if k["leaf"] > 0.5:
				_ellipse(ci, at + Vector2(0.38 * r, -0.88 * r), 0.32 * r, 0.14 * r, LEAF, -0.5)
			ci.draw_circle(at + Vector2(-0.3 * r, -0.05 * r), 0.66 * r, col)
			ci.draw_circle(at + Vector2(0.3 * r, -0.05 * r), 0.66 * r, col)
			ci.draw_circle(at + Vector2(0, 0.18 * r), 0.7 * r, col)
			ci.draw_circle(at + Vector2(0, -0.58 * r), 0.12 * r, col.darkened(0.3))
			_shine(ci, at, r)
		"ball":
			# A toy ball with one wide stripe across it (two thin curves looked like a mouth).
			var br := 0.88 * r
			ci.draw_circle(at, br, col)
			var band := PackedVector2Array()
			var ba := asin(0.3)   # the stripe is 0.6 of the ball's width tall
			for i in 9:
				band.append(at + Vector2.from_angle(lerpf(-ba, ba, i / 8.0)) * br)
			for i in 9:
				band.append(at + Vector2.from_angle(lerpf(PI - ba, PI + ba, i / 8.0)) * br)
			ci.draw_colored_polygon(band, Color("f7d46b"))   # yellow: a cream stripe vanished into the card
			_shine(ci, at, r)
		"tomato":
			_ellipse(ci, at + Vector2(0, 0.08 * r), 0.95 * r, 0.78 * r, col)
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.55
				_ellipse(ci, at + Vector2(0, -0.62 * r) + Vector2.from_angle(a + PI) * -0.22 * r, 0.24 * r, 0.08 * r, LEAF, a + PI / 2)
			_shine(ci, at, r)
		"orange":
			ci.draw_circle(at, 0.88 * r, col)
			for p in [Vector2(-0.3, 0.2), Vector2(0.25, 0.35), Vector2(0.4, -0.15), Vector2(-0.1, -0.35), Vector2(0.05, 0.55)]:
				ci.draw_circle(at + p * r, 0.05 * r, col.darkened(0.18))
			_ellipse(ci, at + Vector2(0.2 * r, -0.9 * r), 0.26 * r, 0.11 * r, LEAF, -0.3)
			_shine(ci, at, r)
		"pear":
			ci.draw_line(at + Vector2(0, -0.7 * r), at + Vector2(0.08 * r, -1.08 * r), STEM, maxf(2.0, 0.12 * r))
			_ellipse(ci, at + Vector2(0.3 * r, -0.95 * r), 0.26 * r, 0.11 * r, LEAF, -0.4)
			ci.draw_circle(at + Vector2(0, 0.3 * r), 0.68 * r, col)
			ci.draw_circle(at + Vector2(0, -0.35 * r), 0.42 * r, col)
			_shine(ci, at + Vector2(0, 0.3 * r), r * 0.8)
		"berry":
			var pts := PackedVector2Array()
			for p in [Vector2(-0.8, -0.4), Vector2(-0.55, -0.68), Vector2(0, -0.6), Vector2(0.55, -0.68), Vector2(0.8, -0.4),
					Vector2(0.62, 0.2), Vector2(0.28, 0.7), Vector2(0, 0.9), Vector2(-0.28, 0.7), Vector2(-0.62, 0.2)]:
				pts.append(at + p * r)
			ci.draw_colored_polygon(pts, col)
			for p in [Vector2(-0.4, -0.25), Vector2(0, -0.2), Vector2(0.4, -0.25), Vector2(-0.25, 0.15), Vector2(0.25, 0.15), Vector2(0, 0.5)]:
				ci.draw_circle(at + p * r, 0.06 * r, Color("ffe066"))
			for i in 4:
				var a := -PI / 2 + (i - 1.5) * 0.6
				_ellipse(ci, at + Vector2(0, -0.62 * r) + Vector2.from_angle(a) * 0.22 * r, 0.24 * r, 0.09 * r, LEAF, a)
		"banana":
			# A crescent: an outer and an inner curve that meet in a point at each end (a thick arc had flat,
			# cut-off ends and looked like a yellow stroke, not a fruit).
			# Short, well curved and a little tilted, so it reads as a banana and not a thin smile.
			var tilt := -0.35
			var c0 := Vector2(0, -0.62 * r)   # centre of the curve, relative to `at`
			var a0 := PI * 0.1
			var a1 := PI * 0.9
			var pts := PackedVector2Array()
			for i in 17:
				pts.append(at + (c0 + Vector2.from_angle(lerpf(a0, a1, i / 16.0)) * r).rotated(tilt))
			for i in range(1, 16):   # back along the inner curve, without repeating the two tips
				var t := i / 16.0
				pts.append(at + (c0 + Vector2.from_angle(lerpf(a1, a0, t)) * (1.0 - 0.55 * sin(t * PI)) * r).rotated(tilt))
			ci.draw_colored_polygon(pts, col)
			# A soft ridge along the middle, close enough in colour that the crayon layer draws no line on it.
			var ridge := PackedVector2Array()
			for i in 13:
				var t := 0.15 + 0.7 * i / 12.0
				ridge.append(at + (c0 + Vector2.from_angle(lerpf(a0, a1, t)) * (1.0 - 0.28 * sin(t * PI)) * r).rotated(tilt))
			ci.draw_polyline(ridge, col.darkened(0.1), maxf(1.5, 0.06 * r))
			var stem_end := at + (c0 + Vector2.from_angle(a1) * r).rotated(tilt)
			ci.draw_line(stem_end, stem_end + Vector2(-0.1, -0.28).rotated(tilt) * r, STEM, maxf(2.0, 0.15 * r))   # the stem
			ci.draw_circle(at + (c0 + Vector2.from_angle(a0) * r).rotated(tilt), 0.07 * r, STEM)               # the dark tip
		"grapes":
			ci.draw_line(at + Vector2(0, -0.55 * r), at + Vector2(0.1 * r, -0.95 * r), STEM, maxf(2.0, 0.1 * r))
			for p in [Vector2(-0.4, -0.35), Vector2(0, -0.35), Vector2(0.4, -0.35), Vector2(-0.2, 0.05), Vector2(0.2, 0.05), Vector2(0, 0.45)]:
				ci.draw_circle(at + p * r, 0.26 * r, col)
				ci.draw_circle(at + p * r + Vector2(-0.08, -0.08) * r, 0.06 * r, Color(1, 1, 1, 0.4))
		"cherry":
			var top := at + Vector2(0.1 * r, -0.85 * r)
			ci.draw_line(at + Vector2(-0.38 * r, 0.1 * r), top, STEM, maxf(2.0, 0.09 * r))
			ci.draw_line(at + Vector2(0.38 * r, 0.15 * r), top, STEM, maxf(2.0, 0.09 * r))
			_ellipse(ci, top + Vector2(0.22 * r, 0.02 * r), 0.24 * r, 0.1 * r, LEAF, 0.3)
			ci.draw_circle(at + Vector2(-0.38 * r, 0.4 * r), 0.36 * r, col)
			ci.draw_circle(at + Vector2(0.38 * r, 0.45 * r), 0.36 * r, col)
			ci.draw_circle(at + Vector2(-0.48 * r, 0.3 * r), 0.08 * r, Color(1, 1, 1, 0.45))


static func _shine(ci: CanvasItem, at: Vector2, r: float) -> void:
	ci.draw_circle(at + Vector2(-0.35 * r, -0.25 * r), 0.14 * r, Color(1, 1, 1, 0.45))


static func _ellipse(ci: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := i * TAU / 20.0
		pts.append(at + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	ci.draw_colored_polygon(pts, col)
