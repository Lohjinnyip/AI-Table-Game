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
	# More fruit so the shop shelf isn't the same each visit (23 Dec 2026). Keep each one's picture and clues in step
	# with level_shop_rule.gd's YES/SKIP lists (a leaf drawn = leaf 1.0, and so on).
	"mango":        {"apple": false, "colour": Color("f5b041"), "shape": "mango",  "stem": 1.0, "leaf": 1.0, "size": 1.05, "pattern": 0.0},
	"pineapple":    {"apple": false, "colour": Color("f2c14e"), "shape": "pineapple", "stem": 0.0, "leaf": 1.0, "size": 1.1, "pattern": 1.0},
	"lemon":        {"apple": false, "colour": Color("f4e06d"), "shape": "lemon",  "stem": 0.0, "leaf": 0.0, "size": 0.9,  "pattern": 0.2},
	"peach":        {"apple": false, "colour": Color("f6a98a"), "shape": "peach",  "stem": 0.0, "leaf": 1.0, "size": 0.95, "pattern": 0.1},
	"kiwi":         {"apple": false, "colour": Color("a8c94f"), "shape": "kiwi",   "stem": 0.0, "leaf": 0.0, "size": 0.95, "pattern": 0.9},
	"rambutan":     {"apple": false, "colour": Color("d9475a"), "shape": "rambutan", "stem": 0.0, "leaf": 0.0, "size": 0.8, "pattern": 0.9},
}

## How round each shape is: one of the clues the robot compares.
const ROUNDNESS := {"apple": 0.9, "ball": 1.0, "tomato": 0.95, "orange": 1.0, "pear": 0.55,
	"berry": 0.5, "banana": 0.0, "grapes": 0.3, "cherry": 0.8, "mango": 0.6, "pineapple": 0.35, "lemon": 0.65,
	"peach": 0.95, "kiwi": 1.0, "rambutan": 0.85}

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
	if not KINDS.has(kind):   # bugs, toys, shapes and the other sets: scripts/things.gd
		return Things.make(kind)
	var k: Dictionary = KINDS[kind]
	var c: Color = k["colour"]
	var base := c
	c = c.lightened(randf_range(0.0, 0.1)) if randf() < 0.5 else c.darkened(randf_range(0.0, 0.1))
	# plain_*: the card's picture (see Card._pic): the change is for the robot, too small to see.
	return {"kind": kind, "apple": k["apple"], "colour": c, "size": k["size"] * randf_range(0.93, 1.07),
		"plain_colour": base, "plain_size": k["size"]}


## A piece as Items.look shows it, with no random numbers used: for making its picture ahead (BeltLevel.early_cards)
## without changing what the game's random numbers deal next.
static func plain(kind: String) -> Dictionary:
	if not KINDS.has(kind):
		return Things.plain(kind)
	var k: Dictionary = KINDS[kind]
	return {"kind": kind, "apple": k["apple"], "colour": k["colour"], "size": k["size"]}


## How a piece is drawn on a picture made once (a card, a robot's memory, a garden plant): from Items.make or
## Things.make, in its plain colour and size (29 Dec 2026). Its small random change is for the robot and too small
## to see; with it, every piece was a picture of its own, made during play (a missed frame on the table each time).
## Anything else comes back as it is.
static func look(item: Dictionary) -> Dictionary:
	if not item.has("plain_colour"):
		return item
	var p := item.duplicate()
	p["colour"] = item["plain_colour"]
	p["size"] = item["plain_size"]
	p.erase("plain_colour")
	p.erase("plain_size")
	return p


## The clues the robot sees: colour (r, g, b), roundness, stem, leaf, size, pattern, and redness
## (how much redder than green it is: the way a child sees "red").
static func features(item: Dictionary) -> PackedFloat32Array:
	if Clothes.KINDS.has(item["kind"]):   # world 5's clothes: scripts/clothes.gd
		return Clothes.features(item)
	if not KINDS.has(item["kind"]):
		return Things.features(item)
	var k: Dictionary = KINDS[item["kind"]]
	var c: Color = item["colour"]
	return PackedFloat32Array([c.r, c.g, c.b, ROUNDNESS[k["shape"]], k["stem"], k["leaf"], item["size"], k["pattern"],
		clampf(c.r - c.g, 0.0, 1.0)])


static func draw(ci: CanvasItem, item: Dictionary, at: Vector2, r: float) -> void:
	if Clothes.KINDS.has(item["kind"]):   # world 5's clothes: scripts/clothes.gd
		Clothes.draw(ci, item, at, r)
		return
	if not KINDS.has(item["kind"]):
		Things.draw(ci, item, at, r)
		return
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
		"mango":
			# A plump, tilted kidney shape with a red-gold blush near the stem, a short stem and one long leaf.
			var tilt := -0.5
			ci.draw_line(at + Vector2(0.2, -0.62).rotated(tilt) * r, at + Vector2(0.28, -0.95).rotated(tilt) * r, STEM, maxf(2.0, 0.11 * r))
			_ellipse(ci, at + Vector2(0.62, -0.88).rotated(tilt) * r, 0.42 * r, 0.13 * r, LEAF, tilt + 0.15)
			var pts := PackedVector2Array()
			for i in 28:
				var a := i * TAU / 28.0
				var bulge := 1.0 + 0.16 * cos(a)   # fuller on one side
				var v := Vector2(cos(a) * 0.62 * bulge, sin(a) * 0.9)
				v.x -= 0.12 * sin(a) * sin(a) * signf(sin(a))   # a gentle bend: the kidney curve
				pts.append(at + v.rotated(tilt + PI / 2) * r)
			ci.draw_colored_polygon(pts, col)
			_ellipse(ci, at + Vector2(0.18, -0.12).rotated(tilt) * r, 0.3 * r, 0.22 * r, col.lerp(Color("ee8a4f"), 0.45), tilt)
			_shine(ci, at, r)
		"pineapple":
			# A crown of spiky leaves on a tall oval with a criss-cross of small diamonds.
			var body := at + Vector2(0, 0.2 * r)
			for i in 5:
				var a := -PI / 2 + (i - 2) * 0.34
				var base := at + Vector2((i - 2) * 0.1 * r, -0.5 * r)
				var tip := base + Vector2.from_angle(a) * (0.62 - 0.1 * absf(i - 2)) * r
				var side := Vector2.from_angle(a + PI / 2) * 0.11 * r
				ci.draw_colored_polygon(PackedVector2Array([base - side, tip, base + side]), LEAF.darkened(0.08 * (i % 2)))
			_ellipse(ci, body, 0.6 * r, 0.76 * r, col)
			var dark := col.darkened(0.22)
			for gy in range(-3, 4):
				for gx in range(-3, 4):
					if (gx + gy) % 2 != 0:
						continue
					var q := Vector2(gx * 0.17, gy * 0.2)
					if (q.x / 0.5) * (q.x / 0.5) + (q.y / 0.66) * (q.y / 0.66) > 1.0:
						continue
					var d := body + q * r
					var w := 0.06 * r
					ci.draw_colored_polygon(PackedVector2Array([d + Vector2(0, -w), d + Vector2(w, 0), d + Vector2(0, w), d + Vector2(-w, 0)]), dark)
			_shine(ci, body, r * 0.8)
		"lemon":
			# A tilted oval with a small point at each end and a few pores.
			var tilt := -0.35
			var pts := PackedVector2Array()
			for i in 32:
				var a := i * TAU / 32.0
				var tipf := pow(absf(cos(a)), 6.0) * 0.16   # pulls the two ends out into points
				pts.append(at + Vector2(cos(a) * (0.82 + tipf), sin(a) * 0.6).rotated(tilt) * r)
			ci.draw_colored_polygon(pts, col)
			for p in [Vector2(-0.3, 0.15), Vector2(0.2, 0.22), Vector2(0.35, -0.12), Vector2(-0.05, -0.2), Vector2(-0.45, -0.1)]:
				ci.draw_circle(at + p.rotated(tilt) * r, 0.04 * r, col.darkened(0.12))
			_shine(ci, at, r * 0.9)
		"peach":
			# Round and soft, with a crease down one side, a rosy blush and a leaf (no stem: with a stem it looked,
			# to the robot and to kids, too much like an apple).
			_ellipse(ci, at + Vector2(0.22 * r, -0.82 * r), 0.32 * r, 0.13 * r, LEAF, -0.45)
			ci.draw_circle(at + Vector2(0, 0.05 * r), 0.82 * r, col)
			_ellipse(ci, at + Vector2(0.26 * r, 0.12 * r), 0.36 * r, 0.46 * r, col.lerp(Color("e9776b"), 0.4), 0.2)
			var crease := PackedVector2Array()
			for i in 9:
				var t := i / 8.0
				crease.append(at + Vector2(-0.12 * r * sin(t * PI) - 0.04 * r, lerpf(-0.7, 0.55, t) * r))
			ci.draw_polyline(crease, col.darkened(0.16), maxf(1.5, 0.06 * r))
			_shine(ci, at, r)
		"kiwi":
			# Half a kiwi: brown skin round the edge, green inside, a cream middle and a ring of black seeds.
			ci.draw_circle(at, 0.88 * r, Color("9c7b4f"))
			ci.draw_circle(at, 0.76 * r, col)
			ci.draw_circle(at, 0.5 * r, col.lightened(0.18))
			ci.draw_circle(at, 0.22 * r, Color("f3efd2"))
			for i in 12:
				var a := i * TAU / 12.0
				_ellipse(ci, at + Vector2.from_angle(a) * 0.36 * r, 0.07 * r, 0.035 * r, Things.INK, a)
			_shine(ci, at, r)
		"rambutan":
			# A round red fruit with soft curly hairs, green at the tips, opened at the top to show the white fruit
			# inside (as it is sold and eaten in Malaysia). Redrawn so it reads as a fruit, not a spiky ball.
			var hair := maxf(2.0, 0.075 * r)
			var tip := Color("9cbf5a")
			for i in 22:
				var a := i * TAU / 22.0
				var p0 := at + Vector2.from_angle(a) * 0.56 * r
				var p1 := at + Vector2.from_angle(a + 0.14) * 0.74 * r
				var p2 := at + Vector2.from_angle(a + 0.3) * 0.86 * r
				ci.draw_line(p0, p1, col.darkened(0.06), hair)
				ci.draw_line(p1, p2, col.lerp(tip, 0.7), hair)
			_ellipse(ci, at, 0.66 * r, 0.62 * r, col)
			for p in [Vector2(-0.34, 0.12), Vector2(-0.1, 0.38), Vector2(0.24, 0.34), Vector2(-0.4, -0.2)]:   # hair roots
				ci.draw_circle(at + p * r, 0.045 * r, col.darkened(0.15))
			var top := at + Vector2(0.16 * r, -0.2 * r)   # the opened skin and the white fruit
			_ellipse(ci, top, 0.36 * r, 0.3 * r, col.darkened(0.22), -0.3)
			_ellipse(ci, top + Vector2(0.0, 0.02 * r), 0.28 * r, 0.22 * r, Color("f6f1e4"), -0.3)
			ci.draw_circle(top + Vector2(-0.08 * r, -0.04 * r), 0.07 * r, Color(1, 1, 1, 0.7))


## The same picture as draw(), as a stamp (see Stamp): drawn once into a texture, then one draw command a frame.
## Use it in drawing that runs every frame; `rot` turns the picture round its centre.
static func stamp(ci: CanvasItem, item: Dictionary, at: Vector2, r: float, rot := 0.0, modulate := Color.WHITE) -> void:
	var half := Vector2.ONE * r * float(item.get("size", 1.0)) * 1.8
	Stamp.draw(ci, "item %d %.2f" % [item.hash(), r], half, func(c: CanvasItem): draw(c, item, Vector2.ZERO, r), at, rot, modulate)


static func _shine(ci: CanvasItem, at: Vector2, r: float) -> void:
	ci.draw_circle(at + Vector2(-0.35 * r, -0.25 * r), 0.14 * r, Color(1, 1, 1, 0.45))


static func _ellipse(ci: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := i * TAU / 20.0
		pts.append(at + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	ci.draw_colored_polygon(pts, col)
