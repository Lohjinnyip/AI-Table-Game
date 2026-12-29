class_name Clothes
## Clothes for world 5 ("Dress for the weather"): nine things to wear, the three weathers they are for, a wooden
## peg doll that wears them, and the weather pictures. Kept out of things.gd (the art session's file); Items.draw
## and Items.features send these kinds here, so Card shows them like any other piece.
##
## Each kind has a place on the doll (slot: head, body or feet), the weather it is really for (the truth the
## doll feels, never shown to the robot), its own colour, and the clues the robot can see besides colour:
## fluffy (wool), shiny (rubbery and wet-proof), open (lets the air in).

const SLOTS := ["head", "body", "feet"]
const WEATHERS := ["sun", "rain", "snow"]

const KINDS := {
	"sunhat":    {"slot": "head", "weather": "sun",  "colour": Color("f2d38c"), "clues": [0.0, 0.0, 1.0]},
	"tshirt":    {"slot": "body", "weather": "sun",  "colour": Color("f6b48f"), "clues": [0.0, 0.0, 1.0]},
	"sandals":   {"slot": "feet", "weather": "sun",  "colour": Color("c99566"), "clues": [0.0, 0.0, 1.0]},
	"rainhat":   {"slot": "head", "weather": "rain", "colour": Color("f7d46b"), "clues": [0.0, 1.0, 0.0]},
	"raincoat":  {"slot": "body", "weather": "rain", "colour": Color("f7d46b"), "clues": [0.0, 1.0, 0.0]},
	"wellies":   {"slot": "feet", "weather": "rain", "colour": Color("8cc084"), "clues": [0.0, 1.0, 0.0]},
	"woolhat":   {"slot": "head", "weather": "snow", "colour": Color("e27d8c"), "clues": [1.0, 0.0, 0.0]},
	"puffycoat": {"slot": "body", "weather": "snow", "colour": Color("9cc9e8"), "clues": [1.0, 0.3, 0.0]},
	"snowboots": {"slot": "feet", "weather": "snow", "colour": Color("b98a62"), "clues": [0.7, 0.4, 0.0]},
}

## How far colour counts against the clues when the robot compares two things (it sees colour, but less).
const COLOUR_WEIGHT := 0.5

const SKY := {"sun": Color("cfe8f7"), "rain": Color("b9c6d3"), "snow": Color("e2e9f1")}
const SKIN := Color("f3d2b0")
const HAIR := Color("5a4136")   # the doll's hair (dark brown)
const VEST := Color("fbf6ee")
const ARM_FROM := Vector2(0.24, -0.12)   # the doll's right shoulder and hand (the left is mirrored), in r
const ARM_TO := Vector2(0.36, 0.3)
## The soft glow behind a doll that feels wrong: hot (orange), wet (blue-grey), cold (icy blue).
const FEEL_GLOW := {"warm": Color("f7b267", 0.4), "soggy": Color("8fb3d6", 0.35), "chilly": Color("a9d6f5", 0.5)}
const INK := Color("5a4636")


static func make(kind: String, colour := Color(0, 0, 0, 0)) -> Dictionary:
	var c: Color = KINDS[kind]["colour"] if colour.a == 0.0 else colour
	c = c.lightened(randf_range(0.0, 0.06)) if randf() < 0.5 else c.darkened(randf_range(0.0, 0.06))
	return {"kind": kind, "apple": false, "colour": c, "size": 1.0}


## No random change: for anything drawn every frame.
static func plain(kind: String, colour := Color(0, 0, 0, 0)) -> Dictionary:
	return {"kind": kind, "apple": false, "colour": KINDS[kind]["colour"] if colour.a == 0.0 else colour, "size": 1.0}


static func slot_of(item: Dictionary) -> String:
	return KINDS[item["kind"]]["slot"]


static func weather_of(item: Dictionary) -> String:
	return KINDS[item["kind"]]["weather"]


static func kinds_for(slot: String) -> Array[String]:
	var out: Array[String] = []
	for k in KINDS:
		if KINDS[k]["slot"] == slot:
			out.append(k)
	return out


## What the robot sees: colour (r, g, b), then the kind's clues.
static func features(item: Dictionary) -> PackedFloat32Array:
	var c: Color = item["colour"]
	var out := PackedFloat32Array([c.r * COLOUR_WEIGHT, c.g * COLOUR_WEIGHT, c.b * COLOUR_WEIGHT])
	for v in KINDS[item["kind"]]["clues"]:
		out.append(v)
	return out


# ---------------------------------------------------------------- one piece, as a picture card

## Draws a piece centred on `at`, about `r` across from the centre (Items.draw's size).
static func draw(ci: CanvasItem, item: Dictionary, at: Vector2, r: float) -> void:
	_card(ci, item["kind"], item["colour"], at, r * 1.05)


## A piece as a doll wears it, `s` its size there (WEAR), centred on its wear spot `at`: shaped to the doll's head,
## arms and legs (the user, 29 Dec 2026: "the clothes not fit the doll"; the card pictures sat on it like stickers).
## It stays inside 1.04 s of `at` each way, the size game 5 keeps each worn piece's picture at.
static func _piece(ci: CanvasItem, kind: String, col: Color, at: Vector2, s: float) -> void:
	var slot: String = KINDS[kind]["slot"]
	var r: float = s / WEAR[slot][1]
	var o: Vector2 = at - WEAR[slot][0] * r   # the doll's middle
	match kind:
		"sunhat": _worn_sunhat(ci, o, r, col)
		"rainhat": _worn_rainhat(ci, o, r, col)
		"woolhat": _worn_woolhat(ci, o, r, col)
		"tshirt": _worn_tshirt(ci, o, r, col)
		"raincoat": _worn_raincoat(ci, o, r, col)
		"puffycoat": _worn_puffycoat(ci, o, r, col)
		"sandals": _worn_sandals(ci, o, r, col)
		"wellies": _worn_wellies(ci, o, r, col)
		"snowboots": _worn_snowboots(ci, o, r, col)


## A piece as a picture card (the shop shelves and the robot's memory).
static func _card(ci: CanvasItem, kind: String, col: Color, at: Vector2, s: float) -> void:
	match kind:
		"sunhat": _sunhat(ci, at, s, col)
		"rainhat": _rainhat(ci, at, s, col)
		"woolhat": _woolhat(ci, at, s, col)
		"tshirt": _tshirt(ci, at, s, col)
		"raincoat": _raincoat(ci, at, s, col)
		"puffycoat": _puffycoat(ci, at, s, col)
		"sandals": _sandals(ci, at, s, col)
		"wellies": _wellies(ci, at, s, col)
		"snowboots": _snowboots(ci, at, s, col)


static func _sunhat(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0, 0.22 * s), 1.0 * s, 0.26 * s, col.darkened(0.08))     # wide brim
	_dome(ci, at + Vector2(0, 0.2 * s), 0.5 * s, 0.55 * s, col)                               # crown
	ci.draw_rect(Rect2(at + Vector2(-0.5 * s, 0.04 * s), Vector2(1.0 * s, 0.13 * s)), Color("e27d8c"))   # ribbon
	ci.draw_circle(at + Vector2(-0.2 * s, -0.12 * s), 0.08 * s, col.lightened(0.35))         # shine


static func _rainhat(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	var brim := PackedVector2Array()   # a sou'wester: the brim dips lower at the back
	for i in 17:
		var a := lerpf(0.0, TAU, i / 16.0)
		var drop := 0.12 * s * maxf(0.0, sin(a))
		brim.append(at + Vector2(cos(a) * 0.95 * s, 0.22 * s + sin(a) * 0.28 * s + drop))
	ci.draw_colored_polygon(brim, col.darkened(0.1))
	_dome(ci, at + Vector2(0, 0.22 * s), 0.55 * s, 0.6 * s, col)
	ci.draw_line(at + Vector2(-0.3 * s, -0.22 * s), at + Vector2(-0.12 * s, -0.3 * s), col.lightened(0.5), 0.09 * s)   # shiny


static func _woolhat(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	_dome(ci, at + Vector2(0, 0.25 * s), 0.62 * s, 0.68 * s, col)
	var band := Rect2(at + Vector2(-0.66 * s, 0.12 * s), Vector2(1.32 * s, 0.32 * s))
	ci.draw_rect(band, col.lightened(0.25))
	for i in 6:   # knitted ribs
		var x := -0.55 + i * 0.22
		ci.draw_line(at + Vector2(x * s, 0.16 * s), at + Vector2(x * s, 0.4 * s), col.darkened(0.1), 0.05 * s)
	ci.draw_circle(at + Vector2(0, -0.5 * s), 0.22 * s, Color("fbf6ee"))   # pompom
	ci.draw_circle(at + Vector2(-0.06 * s, -0.55 * s), 0.08 * s, Color.WHITE)


static func _tshirt(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	var p := PackedVector2Array([Vector2(-0.3, -0.72), Vector2(-0.95, -0.42), Vector2(-0.72, -0.05), Vector2(-0.5, -0.18),
		Vector2(-0.5, 0.78), Vector2(0.5, 0.78), Vector2(0.5, -0.18), Vector2(0.72, -0.05), Vector2(0.95, -0.42),
		Vector2(0.3, -0.72), Vector2(0.0, -0.55)])
	ci.draw_colored_polygon(_place(p, at, s), col)
	ci.draw_circle(at + Vector2(0, 0.18 * s), 0.18 * s, col.lightened(0.35))   # a little sun on the front


static func _raincoat(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	var p := PackedVector2Array([Vector2(-0.32, -0.78), Vector2(-0.8, -0.5), Vector2(-0.92, 0.5), Vector2(-0.66, 0.52),
		Vector2(-0.6, -0.1), Vector2(-0.68, 0.95), Vector2(0.68, 0.95), Vector2(0.6, -0.1), Vector2(0.66, 0.52),
		Vector2(0.92, 0.5), Vector2(0.8, -0.5), Vector2(0.32, -0.78), Vector2(0.0, -0.6)])
	ci.draw_colored_polygon(_place(p, at, s), col)
	ci.draw_line(at + Vector2(0, -0.6 * s), at + Vector2(0, 0.95 * s), col.darkened(0.2), 0.05 * s)
	for y in [-0.25, 0.15, 0.55]:
		ci.draw_circle(at + Vector2(0.12 * s, y * s), 0.06 * s, col.darkened(0.3))   # toggles
	ci.draw_line(at + Vector2(-0.42 * s, -0.3 * s), at + Vector2(-0.45 * s, 0.5 * s), col.lightened(0.45), 0.08 * s)   # shiny


static func _puffycoat(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	for side in [-1.0, 1.0]:   # round puffy sleeves
		Items._ellipse(ci, at + Vector2(side * 0.68 * s, 0.05 * s), 0.26 * s, 0.55 * s, col.darkened(0.06), side * 0.25)
	for i in 4:   # stacked puffy bands, widest in the middle
		var y := -0.55 + i * 0.42
		var w := 0.62 - absf(i - 1.5) * 0.05
		Items._ellipse(ci, at + Vector2(0, y * s), w * s, 0.26 * s, col.lightened(0.04 * (i % 2)))
	ci.draw_line(at + Vector2(0, -0.75 * s), at + Vector2(0, 0.85 * s), col.darkened(0.25), 0.05 * s)   # zip
	Items._ellipse(ci, at + Vector2(0, -0.72 * s), 0.36 * s, 0.12 * s, Color("fbf6ee"))                # fluffy collar


static func _sandals(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		var c := at + Vector2(side * 0.45 * s, 0.25 * s)
		Items._ellipse(ci, c, 0.36 * s, 0.6 * s, col.darkened(0.15))   # soles, seen from above
		Items._ellipse(ci, c, 0.3 * s, 0.53 * s, col.lightened(0.2))
		for y in [-0.25, 0.15]:   # straps
			ci.draw_line(c + Vector2(-0.32 * s, y * s), c + Vector2(0.32 * s, y * s), Color("e27d8c"), 0.12 * s)


static func _wellies(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		var x: float = side * 0.42
		var p := PackedVector2Array([Vector2(x - 0.26, -0.75), Vector2(x + 0.26, -0.75), Vector2(x + 0.26, 0.4),
			Vector2(x + 0.26 + side * 0.24, 0.5), Vector2(x + 0.26 + side * 0.24, 0.75), Vector2(x - 0.26, 0.75)])
		ci.draw_colored_polygon(_place(p, at, s), col)
		ci.draw_rect(Rect2(at + Vector2((x - 0.28) * s, -0.8 * s), Vector2(0.56 * s, 0.16 * s)), col.darkened(0.15))   # cuff
		ci.draw_line(at + Vector2((x - 0.12) * s, -0.5 * s), at + Vector2((x - 0.12) * s, 0.2 * s), col.lightened(0.45), 0.07 * s)


static func _snowboots(ci: CanvasItem, at: Vector2, s: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		var x: float = side * 0.42
		var p := PackedVector2Array([Vector2(x - 0.3, -0.45), Vector2(x + 0.3, -0.45), Vector2(x + 0.3, 0.35),
			Vector2(x + 0.3 + side * 0.22, 0.45), Vector2(x + 0.3 + side * 0.22, 0.78), Vector2(x - 0.3, 0.78)])
		ci.draw_colored_polygon(_place(p, at, s), col)
		ci.draw_rect(Rect2(at + Vector2((x - 0.3) * s, 0.62 * s), Vector2((0.6 + 0.22) * s, 0.16 * s)) if side > 0 \
				else Rect2(at + Vector2((x - 0.52) * s, 0.62 * s), Vector2(0.82 * s, 0.16 * s)), col.darkened(0.3))   # thick sole
		for i in 4:   # a fluffy cuff
			ci.draw_circle(at + Vector2((x - 0.24 + i * 0.16) * s, -0.5 * s), 0.14 * s, Color("fbf6ee"))


# ---------------------------------------------------------------- pieces as the doll wears them
# All in the doll's own units (o its middle, r its size), on draw_doll_body's shapes: the head's middle at (0, -0.5),
# about 0.31 round; shoulders at (+-0.24, -0.12), hands at (+-0.36, 0.3); the body from -0.26 to 0.46; legs at
# x +-0.13 down to the feet at y 0.84.

## A sleeve along an arm, from the shoulder to `reach` of the way to the hand, `w` thick, with a cuff.
static func _sleeve(ci: CanvasItem, o: Vector2, r: float, side: float, reach: float, w: float, col: Color, cuff: Color) -> void:
	var a := o + ARM_FROM * Vector2(side, 1) * r
	var b := o + (ARM_FROM + (ARM_TO - ARM_FROM) * reach) * Vector2(side, 1) * r
	ci.draw_line(a, b, col, w * r)
	ci.draw_circle(a, w * 0.5 * r, col)
	ci.draw_circle(b, w * 0.5 * r, cuff)


static func _worn_tshirt(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		_sleeve(ci, o, r, side, 0.42, 0.17, col, col.darkened(0.06))                       # short sleeves
	ci.draw_colored_polygon(_place(PackedVector2Array([Vector2(-0.1, -0.21), Vector2(-0.27, -0.15), Vector2(-0.3, 0.48),
		Vector2(0.3, 0.48), Vector2(0.27, -0.15), Vector2(0.1, -0.21), Vector2(0.0, -0.15)]), o, r), col)
	ci.draw_circle(o + Vector2(0, 0.08) * r, 0.07 * r, col.lightened(0.35))               # a little sun on the front


static func _worn_raincoat(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		_sleeve(ci, o, r, side, 0.85, 0.17, col, col.darkened(0.12))                       # long sleeves to the wrist
	ci.draw_colored_polygon(_place(PackedVector2Array([Vector2(-0.12, -0.22), Vector2(-0.28, -0.15), Vector2(-0.36, 0.5),
		Vector2(0.36, 0.5), Vector2(0.28, -0.15), Vector2(0.12, -0.22), Vector2(0.0, -0.14)]), o, r), col)   # down to the knees
	ci.draw_line(o + Vector2(0, -0.14) * r, o + Vector2(0, 0.5) * r, col.darkened(0.2), maxf(1.0, 0.025 * r))
	for y in [-0.04, 0.14, 0.32]:
		ci.draw_circle(o + Vector2(0.06, y) * r, 0.028 * r, col.darkened(0.3))            # toggles
	ci.draw_line(o + Vector2(-0.2, -0.06) * r, o + Vector2(-0.23, 0.36) * r, col.lightened(0.45), maxf(1.0, 0.035 * r))   # shiny


static func _worn_puffycoat(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:   # puffy sleeves: two round puffs along each arm
		for k in 2:
			var c := (ARM_FROM + (ARM_TO - ARM_FROM) * (0.22 + k * 0.42)) * Vector2(side, 1)
			Items._ellipse(ci, o + c * r, 0.1 * r, 0.13 * r, col.darkened(0.06 * k), side * 0.3)
	for i in 4:   # stacked puffy bands, widest in the middle
		var y := -0.13 + i * 0.16
		Items._ellipse(ci, o + Vector2(0, y) * r, (0.33 - absf(i - 1.5) * 0.02) * r, 0.11 * r, col.lightened(0.05 * (i % 2)))
	ci.draw_line(o + Vector2(0, -0.2) * r, o + Vector2(0, 0.44) * r, col.darkened(0.25), maxf(1.0, 0.025 * r))   # zip
	Items._ellipse(ci, o + Vector2(0, -0.2) * r, 0.17 * r, 0.06 * r, Color("fbf6ee"))     # fluffy collar


static func _worn_sunhat(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, o + Vector2(0, -0.66) * r, 0.41 * r, 0.09 * r, col.darkened(0.08))   # wide brim
	_dome(ci, o + Vector2(0, -0.66) * r, 0.26 * r, 0.22 * r, col)                           # crown
	ci.draw_rect(Rect2(o + Vector2(-0.26, -0.72) * r, Vector2(0.52, 0.055) * r), Color("e27d8c"))   # ribbon
	ci.draw_circle(o + Vector2(-0.1, -0.8) * r, 0.035 * r, col.lightened(0.35))            # shine


static func _worn_rainhat(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:   # flaps over the ears
		Items._ellipse(ci, o + Vector2(side * 0.31, -0.56) * r, 0.09 * r, 0.12 * r, col.darkened(0.1), side * 0.3)
	Items._ellipse(ci, o + Vector2(0, -0.66) * r, 0.38 * r, 0.08 * r, col.darkened(0.1))   # brim
	_dome(ci, o + Vector2(0, -0.66) * r, 0.31 * r, 0.25 * r, col)
	ci.draw_line(o + Vector2(-0.16, -0.82) * r, o + Vector2(-0.06, -0.86) * r, col.lightened(0.5), maxf(1.0, 0.035 * r))   # shiny


static func _worn_woolhat(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	_dome(ci, o + Vector2(0, -0.62) * r, 0.32 * r, 0.3 * r, col)
	ci.draw_rect(Rect2(o + Vector2(-0.33, -0.69) * r, Vector2(0.66, 0.11) * r), col.lightened(0.25))   # turned-up band
	for i in 5:   # knitted ribs
		var x := -0.24 + i * 0.12
		ci.draw_line(o + Vector2(x, -0.68) * r, o + Vector2(x, -0.59) * r, col.darkened(0.1), maxf(1.0, 0.02 * r))
	ci.draw_circle(o + Vector2(0, -0.93) * r, 0.09 * r, Color("fbf6ee"))                   # pompom
	ci.draw_circle(o + Vector2(-0.03, -0.95) * r, 0.035 * r, Color.WHITE)


static func _worn_sandals(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		var f := o + Vector2(side * 0.15, 0.84) * r
		Items._ellipse(ci, f + Vector2(0, 0.045 * r), 0.12 * r, 0.045 * r, col.darkened(0.15))   # sole under the foot
		for y in [-0.035, 0.01]:   # straps over the foot
			ci.draw_line(f + Vector2(-0.09, y) * r, f + Vector2(0.09, y) * r, Color("e27d8c"), maxf(1.0, 0.03 * r))


static func _worn_wellies(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		var x: float = side * 0.13
		ci.draw_rect(Rect2(o + Vector2(x - 0.085, 0.6) * r, Vector2(0.17, 0.25) * r), col)    # the boot up the leg
		Items._ellipse(ci, o + Vector2(side * 0.15, 0.86) * r, 0.1 * r, 0.065 * r, col)      # the foot
		ci.draw_rect(Rect2(o + Vector2(x - 0.095, 0.58) * r, Vector2(0.19, 0.05) * r), col.darkened(0.15))   # cuff
		ci.draw_line(o + Vector2(x - 0.04, 0.65) * r, o + Vector2(x - 0.04, 0.8) * r, col.lightened(0.45), maxf(1.0, 0.03 * r))


static func _worn_snowboots(ci: CanvasItem, o: Vector2, r: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		var x: float = side * 0.13
		ci.draw_rect(Rect2(o + Vector2(x - 0.095, 0.68) * r, Vector2(0.19, 0.18) * r), col)   # chunky boot
		Items._ellipse(ci, o + Vector2(side * 0.14, 0.87) * r, 0.105 * r, 0.07 * r, col)
		ci.draw_rect(Rect2(o + Vector2(side * 0.14 - 0.105, 0.9) * r, Vector2(0.21, 0.04) * r), col.darkened(0.3))   # thick sole
		for i in 3:   # a fluffy cuff
			ci.draw_circle(o + Vector2(x - 0.07 + i * 0.07, 0.68) * r, 0.045 * r, Color("fbf6ee"))



## The top half of an ellipse standing on `base` (a hat's crown).
static func _dome(ci: CanvasItem, base: Vector2, rx: float, ry: float, col: Color) -> void:
	var p := PackedVector2Array()
	for i in 17:
		var a := lerpf(PI, TAU, i / 16.0)
		p.append(base + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(p, col)


static func _place(p: PackedVector2Array, at: Vector2, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for v in p:
		out.append(at + v * s)
	return out


# ---------------------------------------------------------------- the doll

## Where each slot's piece sits on a doll of size `r` drawn at the origin, and how big it is drawn.
const WEAR := {"head": [Vector2(0, -0.78), 0.4], "body": [Vector2(0, 0.08), 0.42], "feet": [Vector2(0, 0.8), 0.24]}


static func wear_pos(slot: String, at: Vector2, r: float) -> Vector2:
	return at + WEAR[slot][0] * r


## A wooden peg doll at `at`, about 2r tall, wearing `worn` (slot -> item). `feel` is how the clothes suit the
## weather: "" (just right), "warm" (too hot: a flushed face, open mouth, sweat and heat lines), "soggy" (wet: rain,
## drips and a big puddle) or "chilly" (cold: chattering teeth, a puff of breath, shiver lines and snowflakes; never
## pale or grey: the user, 29 Dec 2026, the old pale blue doll "looks like the kid gonna die"). Each wrong feeling has
## a soft glow behind. All still pictures, nothing shakes.
static func draw_doll(ci: CanvasItem, at: Vector2, r: float, worn: Dictionary, feel := "") -> void:
	draw_doll_body(ci, at, r, feel)
	for slot in ["feet", "body", "head"]:
		if worn.has(slot) and worn[slot] != null:
			var it: Dictionary = worn[slot]
			_piece(ci, it["kind"], it["colour"], wear_pos(slot, at, r), WEAR[slot][1] * r)
	draw_doll_marks(ci, at, r, feel)


## The doll without its clothes and without the marks of its feeling (under the clothes): draw_doll's first layer.
## (Game 5 shows its dolls as layers of kept pictures: this, each piece, then draw_doll_marks.)
static func draw_doll_body(ci: CanvasItem, at: Vector2, r: float, feel := "") -> void:
	var skin := SKIN.lerp(Color("f2a08a"), 0.22) if feel == "warm" else SKIN   # hot: a flushed face
	if FEEL_GLOW.has(feel):   # a soft glow behind the doll in its feeling's colour, easy to see from afar
		Items._ellipse(ci, at + Vector2(0, -0.08 * r), 0.8 * r, 1.12 * r, FEEL_GLOW[feel])
	if feel == "soggy":
		Items._ellipse(ci, at + Vector2(0, 0.98 * r), 0.74 * r, 0.15 * r, Color("8fc6ea", 0.85))   # a big puddle
	Items._ellipse(ci, at + Vector2(0, 0.97 * r), 0.42 * r, 0.08 * r, Color(0, 0, 0, 0.1))        # shadow
	for side in [-1.0, 1.0]:   # legs and feet
		ci.draw_line(at + Vector2(side * 0.13 * r, 0.4 * r), at + Vector2(side * 0.13 * r, 0.8 * r), skin, 0.14 * r)
		Items._ellipse(ci, at + Vector2(side * 0.15 * r, 0.84 * r), 0.11 * r, 0.07 * r, skin.darkened(0.05))
	for side in [-1.0, 1.0]:   # arms, with round hands (sleeves follow these: _sleeve)
		ci.draw_line(at + ARM_FROM * Vector2(side, 1) * r, at + ARM_TO * Vector2(side, 1) * r, skin, 0.12 * r)
		ci.draw_circle(at + (ARM_TO + Vector2(0.01, 0.02)) * Vector2(side, 1) * r, 0.075 * r, skin)
	Items._ellipse(ci, at + Vector2(0, 0.1 * r), 0.28 * r, 0.36 * r, VEST)                       # vest
	var head := at + Vector2(0, -0.5 * r)
	ci.draw_circle(head, 0.31 * r, HAIR)                                                          # hair behind
	ci.draw_circle(head + Vector2(0, 0.03 * r), 0.29 * r, skin)                                   # face
	var fringe := PackedVector2Array()                                                            # the hair on top
	for i in 13:
		var a := lerpf(PI + 0.15, TAU - 0.15, i / 12.0)
		fringe.append(head + Vector2(cos(a) * 0.31, sin(a) * 0.31) * r)
	for i in 5:   # a soft, wavy fringe across the forehead
		fringe.append(head + Vector2(0.24 - i * 0.12, -0.1 + (0.05 if i % 2 == 0 else 0.0)) * r)
	ci.draw_colored_polygon(fringe, HAIR)
	for side in [-1.0, 1.0]:   # plain round eyes (the user: the sparkly ones didn't suit the doll)
		ci.draw_circle(head + Vector2(side * 0.11 * r, 0.0), 0.045 * r, INK)
	var cheek := Color("ee7f7f", 0.85) if feel == "warm" or feel == "chilly" else Color("f29a9a", 0.5)
	for side in [-1.0, 1.0]:
		ci.draw_circle(head + Vector2(side * 0.19 * r, 0.09 * r), (0.075 if feel == "warm" else 0.06) * r, cheek)
	var mouth := head + Vector2(0, 0.13 * r)
	var line := maxf(1.5, 0.028 * r)
	match feel:
		"warm":     # hot: an open, puffing mouth
			Items._ellipse(ci, mouth + Vector2(0, 0.01 * r), 0.06 * r, 0.05 * r, Color("a8524a"))
		"chilly":   # cold: teeth chattering
			var zig := PackedVector2Array()
			for i in 5:
				zig.append(mouth + Vector2(-0.08 + i * 0.04, 0.02 if i % 2 == 0 else -0.02) * r)
			ci.draw_polyline(zig, INK, line)
		"soggy":    # wet: a small wavy mouth
			ci.draw_polyline(PackedVector2Array([mouth + Vector2(-0.06, 0.01) * r, mouth + Vector2(-0.02, -0.01) * r,
				mouth + Vector2(0.02, 0.01) * r, mouth + Vector2(0.06, -0.01) * r]), INK, line)
		_:          # just right: a smile
			ci.draw_arc(mouth + Vector2(0, -0.04 * r), 0.07 * r, 0.4, PI - 0.4, 8, INK, line)


## The marks of the doll's feeling, over its clothes, big enough to see across the table (the user, 29 Dec 2026:
## "theres not much indication of hot, cold or wet"). All still pictures, nothing shakes; they stay inside
## 0.9 r across and 1.25 r up and down (game 5 keeps them as pictures of that size).
static func draw_doll_marks(ci: CanvasItem, at: Vector2, r: float, feel: String) -> void:
	match feel:
		"warm":
			for side in [-1.0, 1.0]:
				_drop(ci, at + Vector2(side * 0.43 * r, -0.36 * r), 0.075 * r, Color("6fb6e6"))   # sweat drops
				for k in 2:   # wavy heat lines beside the body
					var x: float = side * (0.6 + k * 0.14) * r
					var wave := PackedVector2Array()
					for i in 7:
						wave.append(at + Vector2(x + sin(i * 1.4) * 0.035 * r, (-0.2 + i * 0.07) * r))
					ci.draw_polyline(wave, Color("f2a649"), maxf(1.5, 0.035 * r))
		"soggy":
			for d in [Vector2(-0.62, -0.1), Vector2(0.6, 0.12), Vector2(-0.54, 0.5), Vector2(0.62, 0.58),
					Vector2(-0.32, -0.22), Vector2(0.34, -0.2)]:
				_drop(ci, at + d * r, 0.07 * r, Color("5b97d0"))
			for i in 4:   # rain falling on the doll
				var top := at + Vector2((-0.36 + i * 0.24) * r, -1.18 * r)
				ci.draw_line(top, top + Vector2(-0.05, 0.16) * r, Color("5b97d0"), maxf(1.5, 0.035 * r))
		"chilly":
			for i in 3:   # a big puff of breath
				ci.draw_circle(at + Vector2((0.34 + i * 0.12) * r, (-0.4 - i * 0.06) * r), (0.06 + i * 0.02) * r, Color(1, 1, 1, 0.9))
			for side in [-1.0, 1.0]:   # shiver lines beside the body
				for k in 2:
					var x: float = side * (0.54 + k * 0.1) * r
					ci.draw_line(at + Vector2(x, -0.08 * r), at + Vector2(x, 0.3 * r), Color("5b97d0"), maxf(1.5, 0.035 * r))
			for c in [Vector2(-0.6, -0.78), Vector2(0.66, -0.98)]:   # snowflakes
				for k in 3:
					var d := Vector2.from_angle(k * PI / 3.0) * 0.1 * r
					ci.draw_line(at + c * r - d, at + c * r + d, Color("6fa6d6"), maxf(1.5, 0.03 * r))


## A water drop (a circle with a point on top).
static func _drop(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(at, r, col)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-r * 0.85, -r * 0.4), at + Vector2(0, -r * 2.2),
		at + Vector2(r * 0.85, -r * 0.4)]), col)


## How `worn` suits `weather`: "" when it suits, else the doll's feeling ("warm", "soggy", "chilly"). With
## `missing_counts` (the robot's test dolls) an empty slot is wrong too; the kids' doll only minds wrong pieces,
## so it doesn't look unhappy while it is still being dressed.
static func feel_for(worn: Dictionary, weather: String, missing_counts := true) -> String:
	for slot in SLOTS:
		var empty: bool = not worn.has(slot) or worn[slot] == null
		if (empty and missing_counts) or (not empty and weather_of(worn[slot]) != weather):
			return {"sun": "warm", "rain": "soggy", "snow": "chilly"}[weather]
	return ""


## Whether one slot holds something for the weather (empty is wrong).
static func slot_ok(worn: Dictionary, slot: String, weather: String) -> bool:
	return worn.has(slot) and worn[slot] != null and weather_of(worn[slot]) == weather


# ---------------------------------------------------------------- weather pictures

static func draw_weather(ci: CanvasItem, weather: String, at: Vector2, r: float) -> void:
	match weather:
		"sun":
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0)
				ci.draw_line(at + d * 0.62 * r, at + d * 0.9 * r, Color("f2b84b"), 0.12 * r)
			ci.draw_circle(at, 0.48 * r, Color("f7c948"))
			ci.draw_circle(at + Vector2(-0.15 * r, -0.15 * r), 0.12 * r, Color("fbe08a"))
		"rain":
			_cloud(ci, at + Vector2(0, -0.2 * r), r, Color("8e9cab"))
			for x in [-0.4, 0.0, 0.4]:
				_drop(ci, at + Vector2(x * r, 0.55 * r), 0.1 * r, Color("5f9fd6"))
		"snow":
			_cloud(ci, at + Vector2(0, -0.2 * r), r, Color("a9b6c4"))
			for x in [-0.4, 0.0, 0.4]:
				_flake(ci, at + Vector2(x * r, 0.55 * r), 0.14 * r)


static func _cloud(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(at + Vector2(-0.38 * r, 0.08 * r), 0.3 * r, col)
	ci.draw_circle(at + Vector2(0.05 * r, -0.12 * r), 0.4 * r, col)
	ci.draw_circle(at + Vector2(0.45 * r, 0.1 * r), 0.28 * r, col)
	ci.draw_rect(Rect2(at + Vector2(-0.38 * r, 0.05 * r), Vector2(0.83 * r, 0.33 * r)), col)
	ci.draw_circle(at + Vector2(-0.38 * r, 0.1 * r), 0.28 * r, col)


static func _flake(ci: CanvasItem, at: Vector2, r: float) -> void:
	for i in 3:
		var d := Vector2.from_angle(i * PI / 3.0) * r
		ci.draw_line(at - d, at + d, Color.WHITE, maxf(2.0, 0.28 * r))
	ci.draw_circle(at, 0.3 * r, Color("7fb0dc"))
