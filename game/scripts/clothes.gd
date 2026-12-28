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
const VEST := Color("fbf6ee")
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
	_piece(ci, item["kind"], item["colour"], at, r * 1.05)


static func _piece(ci: CanvasItem, kind: String, col: Color, at: Vector2, s: float) -> void:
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
## weather: "" (just right), "warm" (too warm: rosy and a drop of sweat), "soggy" (wet: drips and a puddle) or
## "chilly" (cold: a little pale, with a puff of breath). All still pictures, nothing shakes.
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
	var skin := SKIN.lerp(Color("cfe0f0"), 0.45) if feel == "chilly" else SKIN
	if feel == "soggy":
		Items._ellipse(ci, at + Vector2(0, 0.98 * r), 0.62 * r, 0.12 * r, Color("9cc9e8", 0.7))   # puddle
	Items._ellipse(ci, at + Vector2(0, 0.97 * r), 0.42 * r, 0.08 * r, Color(0, 0, 0, 0.1))        # shadow
	for side in [-1.0, 1.0]:   # legs and feet
		ci.draw_line(at + Vector2(side * 0.13 * r, 0.4 * r), at + Vector2(side * 0.13 * r, 0.8 * r), skin, 0.14 * r)
		Items._ellipse(ci, at + Vector2(side * 0.15 * r, 0.84 * r), 0.11 * r, 0.07 * r, skin.darkened(0.05))
	for side in [-1.0, 1.0]:   # arms
		ci.draw_line(at + Vector2(side * 0.24 * r, -0.12 * r), at + Vector2(side * 0.4 * r, 0.32 * r), skin, 0.12 * r)
	Items._ellipse(ci, at + Vector2(0, 0.1 * r), 0.28 * r, 0.36 * r, VEST)                       # vest
	ci.draw_circle(at + Vector2(0, -0.5 * r), 0.3 * r, skin)                                      # head
	ci.draw_circle(at + Vector2(-0.1 * r, -0.52 * r), 0.035 * r, INK)                             # dot eyes
	ci.draw_circle(at + Vector2(0.1 * r, -0.52 * r), 0.035 * r, INK)
	ci.draw_arc(at + Vector2(0, -0.44 * r), 0.07 * r, 0.3, PI - 0.3, 8, INK, maxf(1.5, 0.025 * r))
	var cheek := Color("f29a9a", 0.75 if feel == "warm" else 0.35)
	ci.draw_circle(at + Vector2(-0.18 * r, -0.44 * r), (0.07 if feel == "warm" else 0.05) * r, cheek)
	ci.draw_circle(at + Vector2(0.18 * r, -0.44 * r), (0.07 if feel == "warm" else 0.05) * r, cheek)


## The marks of the doll's feeling, over its clothes (a drop of sweat, drips, a puff of breath): draw_doll's last layer.
static func draw_doll_marks(ci: CanvasItem, at: Vector2, r: float, feel: String) -> void:
	match feel:
		"warm":
			_drop(ci, at + Vector2(0.36 * r, -0.62 * r), 0.07 * r, Color("8fc6ea"))
		"soggy":
			for d in [Vector2(-0.48, 0.1), Vector2(0.5, 0.35), Vector2(-0.38, 0.62)]:
				_drop(ci, at + d * r, 0.06 * r, Color("6fa6d6"))
		"chilly":
			for i in 3:   # a puff of breath
				ci.draw_circle(at + Vector2((0.36 + i * 0.1) * r, (-0.42 - i * 0.04) * r), (0.05 + i * 0.015) * r, Color(1, 1, 1, 0.85))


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
