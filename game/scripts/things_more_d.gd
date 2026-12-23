class_name ThingsMoreD
extends RefCounted
## Six more kinds each for vehicles, plants, doodles and critters, so a game replayed three times shows different
## things on the same theme (the user, 23 Dec 2026). Same format as Things.KINDS; Things merges these kinds and
## sends their drawing here through draw_kind(). Same rules as Things: each piece fits in a circle of radius r round
## `at`, soft crayon palette, faces two dots at most, nothing random inside drawing (it would jitter).

## The KINDS entries for these pieces (set, colour, size, clues) live in Things.KINDS, with all the others.

const INK := Color("4a3b33")
const CREAM := Color("fffaf2")
const DARK := Color("6b5a50")
const GLASS := Color("eaf3f8")


## Draws `kind` if it is one of these; false if not. r is already scaled by the kind's size.
static func draw_kind(ci: CanvasItem, kind: String, at: Vector2, r: float, col: Color) -> bool:
	match kind:
		"helicopter": _helicopter(ci, at, r, col)
		"scooter": _scooter(ci, at, r, col)
		"firetruck": _firetruck(ci, at, r, col)
		"submarine": _submarine(ci, at, r, col)
		"hotair": _hotair(ci, at, r, col)
		"van": _van(ci, at, r, col)
		"rose": _rose(ci, at, r, col)
		"cactus": _cactus(ci, at, r, col)
		"clover": _clover(ci, at, r, col)
		"fern": _fern(ci, at, r, col)
		"bluebell": _bluebell(ci, at, r, col)
		"oakleaf": _oakleaf(ci, at, r, col)
		"sun": _sun(ci, at, r, col)
		"rainbow": _rainbow(ci, at, r, col)
		"hat": _hat(ci, at, r, col)
		"sock": _sock(ci, at, r, col)
		"book": _book(ci, at, r, col)
		"clock": _clock(ci, at, r, col)
		"flutter": _flutter(ci, at, r, col)
		"cyclops": _cyclops(ci, at, r, col)
		"springy": _springy(ci, at, r, col)
		"shelly": _shelly(ci, at, r, col)
		"tufty": _tufty(ci, at, r, col)
		"stripy": _stripy(ci, at, r, col)
		_: return false
	return true


static func _rect(ci: CanvasItem, at: Vector2, r: float, x0: float, y0: float, x1: float, y1: float, rad: float, col: Color) -> void:
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(x0, y0) * r, at + Vector2(x1, y0) * r,
		at + Vector2(x1, y1) * r, at + Vector2(x0, y1) * r]), rad * r, col)


static func _smile(ci: CanvasItem, c: Vector2, rr: float, col: Color, w: float) -> void:
	ci.draw_arc(c, rr, 0.3, PI - 0.3, 10, col, maxf(2.0, w))


# ---------------------------------------------------------------- vehicles

static func _helicopter(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.35)
	for x: float in [-0.34, 0.24]:                                                             # skids
		ci.draw_line(at + Vector2(x, 0.4) * r, at + Vector2(x, 0.62) * r, DARK, maxf(2.0, 0.06 * r))
	ci.draw_line(at + Vector2(-0.6, 0.62) * r, at + Vector2(0.48, 0.62) * r, DARK, maxf(3.0, 0.08 * r))
	ci.draw_line(at + Vector2(0.3, 0.06) * r, at + Vector2(0.86, -0.14) * r, col, 0.16 * r)     # tail
	ci.draw_circle(at + Vector2(0.86, -0.14) * r, 0.14 * r, col.darkened(0.12))                 # tail rotor hub
	ci.draw_line(at + Vector2(0.86, -0.32) * r, at + Vector2(0.86, 0.04) * r, dark, maxf(2.0, 0.05 * r))
	Items._ellipse(ci, at + Vector2(-0.08, 0.12) * r, 0.52 * r, 0.38 * r, col)                 # body
	Items._ellipse(ci, at + Vector2(-0.3, 0.04) * r, 0.22 * r, 0.2 * r, GLASS)                  # window
	ci.draw_line(at + Vector2(-0.06, -0.24) * r, at + Vector2(-0.06, -0.5) * r, DARK, maxf(3.0, 0.08 * r))   # mast
	ci.draw_line(at + Vector2(-0.9, -0.52) * r, at + Vector2(0.78, -0.52) * r, DARK, maxf(3.0, 0.08 * r))    # rotor
	ci.draw_circle(at + Vector2(-0.06, -0.52) * r, 0.08 * r, dark)
	Things._shine(ci, at + Vector2(0.05, 0.12) * r, r * 0.5)


static func _scooter(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.3)
	ci.draw_line(at + Vector2(0.4, 0.5) * r, at + Vector2(0.54, -0.68) * r, col.darkened(0.1), maxf(3.0, 0.11 * r))   # stem
	ci.draw_line(at + Vector2(0.3, -0.7) * r, at + Vector2(0.76, -0.66) * r, dark, maxf(3.0, 0.09 * r))   # handlebar
	ci.draw_circle(at + Vector2(0.3, -0.7) * r, 0.07 * r, Color("e27d8c"))                                 # grips
	ci.draw_circle(at + Vector2(0.76, -0.66) * r, 0.07 * r, Color("e27d8c"))
	_rect(ci, at, r, -0.74, 0.34, 0.46, 0.52, 0.07, col)                                                     # deck
	ci.draw_line(at + Vector2(-0.6, 0.38) * r, at + Vector2(0.3, 0.38) * r, col.lightened(0.35), maxf(2.0, 0.04 * r))
	Things._wheel(ci, at + Vector2(-0.56, 0.62) * r, 0.2 * r)
	Things._wheel(ci, at + Vector2(0.46, 0.62) * r, 0.2 * r)


static func _firetruck(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var rail := Color("f2e6d0")
	_rect(ci, at, r, -0.88, -0.32, 0.34, 0.36, 0.1, col)                                       # back
	_rect(ci, at, r, 0.3, -0.5, 0.88, 0.36, 0.12, col)                                         # cab
	_rect(ci, at, r, 0.44, -0.4, 0.76, -0.1, 0.04, GLASS)                                      # window
	ci.draw_circle(at + Vector2(0.6, -0.58) * r, 0.08 * r, Color("8fbfe0"))                    # the light (still)
	for y: float in [-0.46, -0.6]:                                                             # the ladder
		ci.draw_line(at + Vector2(-0.84, y) * r, at + Vector2(0.18, y) * r, rail, maxf(2.0, 0.05 * r))
	for i in 6:
		var x := -0.78 + i * 0.18
		ci.draw_line(at + Vector2(x, -0.46) * r, at + Vector2(x, -0.6) * r, rail, maxf(2.0, 0.04 * r))
	ci.draw_line(at + Vector2(-0.8, 0.08) * r, at + Vector2(0.8, 0.08) * r, CREAM, maxf(2.0, 0.06 * r))   # stripe
	for i in 3:                                                                                # a rolled hose
		ci.draw_line(at + Vector2(-0.68 + i * 0.28, -0.16) * r, at + Vector2(-0.68 + i * 0.28, -0.04) * r,
			col.darkened(0.2), maxf(2.0, 0.08 * r))
	for x: float in [-0.52, 0.56]:
		Things._wheel(ci, at + Vector2(x, 0.42) * r, 0.2 * r)


static func _submarine(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.3)
	ci.draw_line(at + Vector2(0.06, -0.42) * r, at + Vector2(0.06, -0.78) * r, DARK, maxf(3.0, 0.07 * r))   # periscope
	ci.draw_line(at + Vector2(0.04, -0.78) * r, at + Vector2(0.24, -0.78) * r, DARK, maxf(3.0, 0.07 * r))
	_rect(ci, at, r, -0.26, -0.48, 0.22, -0.08, 0.08, col.darkened(0.06))                    # tower
	for s: float in [-1.0, 1.0]:                                                               # propeller
		Items._ellipse(ci, at + Vector2(-0.86, 0.12 + 0.13 * s) * r, 0.06 * r, 0.12 * r, dark)
	Items._ellipse(ci, at + Vector2(0.0, 0.14) * r, 0.8 * r, 0.38 * r, col)                    # body
	for x: float in [-0.4, 0.0, 0.4]:                                                          # portholes
		ci.draw_circle(at + Vector2(x, 0.12) * r, 0.13 * r, dark)
		ci.draw_circle(at + Vector2(x, 0.12) * r, 0.09 * r, GLASS)
	var bubble := Color("bcdcef")
	ci.draw_circle(at + Vector2(0.78, -0.3) * r, 0.07 * r, bubble)
	ci.draw_circle(at + Vector2(0.88, -0.5) * r, 0.05 * r, bubble)
	Things._shine(ci, at + Vector2(-0.1, 0.1) * r, r * 0.6)


static func _hotair(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, -0.32) * r
	for x: float in [-0.18, 0.18]:                                                             # ropes
		ci.draw_line(c + Vector2(x, 0.62) * r, at + Vector2(x * 0.9, 0.58) * r, DARK, maxf(2.0, 0.04 * r))
	_rect(ci, at, r, -0.22, 0.56, 0.22, 0.88, 0.05, Color("c99566"))                           # basket
	ci.draw_line(at + Vector2(-0.18, 0.7) * r, at + Vector2(0.18, 0.7) * r, Color("a87a52"), maxf(2.0, 0.04 * r))
	for k: float in [1.0, 0.62, 0.22]:                                                         # balloon in three tones
		var pts := PackedVector2Array()
		for i in 21:
			var a := lerpf(PI * 0.8, PI * 2.2, i / 20.0)
			pts.append(c + Vector2(cos(a) * 0.6 * k, sin(a) * 0.6) * r)
		pts.append(c + Vector2(0.18 * k, 0.64) * r)
		pts.append(c + Vector2(-0.18 * k, 0.64) * r)
		var tone := col if k == 1.0 else (col.lightened(0.4) if k > 0.5 else col)
		ci.draw_colored_polygon(pts, tone)
	Things._shine(ci, c + Vector2(-0.1, 0.0) * r, r * 0.6)


static func _van(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.88, -0.5) * r, at + Vector2(0.46, -0.5) * r,
		at + Vector2(0.88, -0.06) * r, at + Vector2(0.88, 0.38) * r, at + Vector2(-0.88, 0.38) * r]), 0.12 * r, col)
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.46, -0.38) * r, at + Vector2(0.72, -0.08) * r,
		at + Vector2(0.46, -0.08) * r]), GLASS)                                                 # windscreen
	_rect(ci, at, r, -0.72, -0.38, -0.36, -0.1, 0.04, GLASS)                                   # side window
	_rect(ci, at, r, -0.24, -0.38, 0.32, -0.1, 0.04, GLASS)
	ci.draw_line(at + Vector2(0.38, -0.06) * r, at + Vector2(0.38, 0.32) * r, col.darkened(0.2), maxf(2.0, 0.04 * r))   # door
	ci.draw_line(at + Vector2(-0.84, 0.12) * r, at + Vector2(0.84, 0.12) * r, col.lightened(0.35), maxf(2.0, 0.07 * r))
	ci.draw_circle(at + Vector2(0.84, 0.2) * r, 0.06 * r, Color("fbe7a6"))
	for x: float in [-0.5, 0.52]:
		Things._wheel(ci, at + Vector2(x, 0.42) * r, 0.2 * r)


# ---------------------------------------------------------------- leaves and flowers

static func _rose(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Things._stem(ci, at, r, -0.1)
	Items._ellipse(ci, at + Vector2(-0.2, 0.36) * r, 0.2 * r, 0.08 * r, Color("8cc084"), 0.5)
	var c := at + Vector2(0, -0.3) * r
	for i in 6:                                                                                # outer petals
		ci.draw_circle(c + Vector2.from_angle(i * TAU / 6.0 + 0.3) * 0.28 * r, 0.22 * r, col)
	ci.draw_circle(c, 0.36 * r, col)
	var dark := col.darkened(0.22)
	ci.draw_arc(c + Vector2(0.02, 0.02) * r, 0.26 * r, 0.6, TAU - 0.4, 20, dark, maxf(2.0, 0.05 * r))   # the swirl
	ci.draw_arc(c + Vector2(-0.02, 0.0) * r, 0.15 * r, 2.0, TAU + 1.2, 16, dark, maxf(2.0, 0.05 * r))
	ci.draw_circle(c + Vector2(0.02, -0.02) * r, 0.05 * r, dark)
	Things._shine(ci, c, r * 0.5)


static func _cactus(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var w := 0.2 * r
	ci.draw_polyline(PackedVector2Array([at + Vector2(-0.18, 0.02) * r, at + Vector2(-0.5, 0.02) * r,
		at + Vector2(-0.5, -0.36) * r]), col, w)                                                # left arm
	ci.draw_circle(at + Vector2(-0.5, 0.02) * r, w / 2, col)
	ci.draw_circle(at + Vector2(-0.5, -0.36) * r, w / 2, col)
	ci.draw_polyline(PackedVector2Array([at + Vector2(0.18, 0.16) * r, at + Vector2(0.48, 0.16) * r,
		at + Vector2(0.48, -0.16) * r]), col, w)                                                # right arm
	ci.draw_circle(at + Vector2(0.48, 0.16) * r, w / 2, col)
	ci.draw_circle(at + Vector2(0.48, -0.16) * r, w / 2, col)
	_rect(ci, at, r, -0.22, -0.74, 0.22, 0.46, 0.18, col)                                      # trunk
	ci.draw_line(at + Vector2(0, -0.58) * r, at + Vector2(0, 0.38) * r, col.darkened(0.15), maxf(2.0, 0.04 * r))
	for p: Vector2 in [Vector2(-0.1, -0.4), Vector2(0.1, -0.16), Vector2(-0.1, 0.1), Vector2(0.1, 0.3), Vector2(-0.5, -0.14)]:
		ci.draw_circle(at + p * r, 0.03 * r, CREAM)                                            # soft spines
	ci.draw_circle(at + Vector2(0, -0.78) * r, 0.1 * r, Color("f2b7c6"))                       # a little flower
	_rect(ci, at, r, -0.42, 0.42, 0.42, 0.56, 0.04, Color("c98a62"))                           # pot rim
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.36, 0.54) * r, at + Vector2(0.36, 0.54) * r,
		at + Vector2(0.28, 0.92) * r, at + Vector2(-0.28, 0.92) * r]), 0.05 * r, Color("e0a27a"))   # pot


static func _clover(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, -0.16) * r
	var stem := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		stem.append(c.lerp(at + Vector2(0.2, 0.92) * r, t) + Vector2(0.08 * sin(t * PI), 0) * r)
	ci.draw_polyline(stem, col.darkened(0.2), maxf(3.0, 0.07 * r))
	for k in 3:                                                                                # three heart leaves
		var d := Vector2.from_angle(-PI / 2 + k * TAU / 3.0)
		var n := d.orthogonal()
		var tip := c + d * 0.42 * r
		ci.draw_circle(tip + n * 0.16 * r, 0.22 * r, col)
		ci.draw_circle(tip - n * 0.16 * r, 0.22 * r, col)
		ci.draw_colored_polygon(PackedVector2Array([c, tip + n * 0.34 * r + d * 0.04 * r, tip - n * 0.34 * r + d * 0.04 * r]), col)
		ci.draw_line(c, tip + d * 0.06 * r, col.darkened(0.15), maxf(2.0, 0.035 * r))
	ci.draw_circle(c, 0.06 * r, col.darkened(0.15))
	Things._shine(ci, c + Vector2(-0.1, -0.2) * r, r * 0.5)


static func _fern(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var spine := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		spine.append(at + Vector2(-0.3 + 0.5 * t - 0.16 * sin(t * PI), 0.92 - 1.8 * t) * r)
	for i in range(1, 12):                                                                     # leaflets, smaller to the tip
		var t := i / 12.0
		var p: Vector2 = spine[i]
		var dir := (spine[i + 1] - spine[i - 1]).normalized()
		var n := dir.orthogonal()
		var len_ := (0.34 - 0.24 * t) * r
		for s: float in [-1.0, 1.0]:
			var out := (n * s + dir * 0.45).normalized()
			Items._ellipse(ci, p + out * len_ * 0.9, len_, 0.075 * r, col if s < 0 else col.lightened(0.1), out.angle())
	ci.draw_polyline(spine, col.darkened(0.2), maxf(2.0, 0.05 * r))
	Things._shine(ci, at + Vector2(0, 0.0) * r, r * 0.5)


static func _bluebell(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var green := Color("6fa866")
	Items._ellipse(ci, at + Vector2(-0.46, 0.5) * r, 0.36 * r, 0.09 * r, Color("8cc084"), -1.1)    # leaf
	var curve := PackedVector2Array()
	var p0 := Vector2(-0.3, 0.95)
	var p1 := Vector2(-0.3, -1.0)
	var p2 := Vector2(0.56, -0.56)
	for i in 17:
		var t := i / 16.0
		curve.append(at + (p0 * (1 - t) * (1 - t) + p1 * 2 * t * (1 - t) + p2 * t * t) * r)
	ci.draw_polyline(curve, green, maxf(3.0, 0.07 * r))
	for i: int in [6, 10, 15]:                                                                 # three hanging bells
		var q: Vector2 = curve[i] + Vector2(0, 0.1) * r
		ci.draw_line(curve[i], q, green, maxf(2.0, 0.05 * r))
		var k := 1.2 + 0.12 * (i - 7) / 4.0
		var bell := PackedVector2Array()
		for p: Vector2 in [Vector2(-0.09, 0.0), Vector2(0.09, 0.0), Vector2(0.15, 0.18), Vector2(0.22, 0.34),
				Vector2(0.1, 0.3), Vector2(0.0, 0.36), Vector2(-0.1, 0.3), Vector2(-0.22, 0.34), Vector2(-0.15, 0.18)]:
			bell.append(q + p * k * r)
		ci.draw_colored_polygon(bell, col)
		ci.draw_circle(q + Vector2(-0.04, 0.12) * k * r, 0.03 * r, Color(1, 1, 1, 0.45))


static func _oakleaf(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var rot := -0.45
	var c := at + Vector2(0, -0.06) * r
	ci.draw_line(c + Vector2(0, 0.7).rotated(rot) * r, c + Vector2(0, 0.98).rotated(rot) * r, Color("9c7b62"), maxf(3.0, 0.07 * r))
	var pts := PackedVector2Array()
	for i in 48:
		var a := i * TAU / 48.0
		var m := 0.84 + 0.16 * cos(10.0 * a)                                                  # wavy lobes
		var taper := 1.0 - 0.25 * maxf(0.0, sin(a))                                           # narrower at the stalk end
		pts.append(c + Vector2(cos(a) * 0.46 * m * taper, sin(a) * 0.8 * m).rotated(rot) * r)
	ci.draw_colored_polygon(pts, col)
	var dark := col.darkened(0.2)
	ci.draw_line(c + Vector2(0, 0.72).rotated(rot) * r, c + Vector2(0, -0.62).rotated(rot) * r, dark, maxf(2.0, 0.045 * r))
	for y: float in [-0.3, 0.0, 0.3]:
		for s: float in [-1.0, 1.0]:
			ci.draw_line(c + Vector2(0, y).rotated(rot) * r, c + Vector2(0.26 * s, y - 0.18).rotated(rot) * r, dark, maxf(2.0, 0.03 * r))
	Things._shine(ci, c, r * 0.6)


# ---------------------------------------------------------------- doodle things

static func _sun(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var ray := col.lerp(Color("f2a649"), 0.35)
	for i in 10:
		var d := Vector2.from_angle(i * TAU / 10.0 - PI / 2)
		ci.draw_line(at + d * 0.58 * r, at + d * 0.86 * r, ray, maxf(3.0, 0.11 * r))
		ci.draw_circle(at + d * 0.86 * r, maxf(1.5, 0.055 * r), ray)
	ci.draw_circle(at, 0.48 * r, col)
	Things._eyes(ci, at + Vector2(0, -0.06) * r, 0.16 * r, 0.06 * r)
	_smile(ci, at + Vector2(0, 0.06) * r, 0.16 * r, INK.lerp(col, 0.3), 0.045 * r)
	ci.draw_circle(at + Vector2(-0.28, 0.1) * r, 0.07 * r, Color("e27d8c", 0.4))
	ci.draw_circle(at + Vector2(0.28, 0.1) * r, 0.07 * r, Color("e27d8c", 0.4))
	Things._shine(ci, at, r * 0.6)


static func _rainbow(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, 0.36) * r
	var bands := [col, Color("f2a649"), Color("f7d46b"), Color("9ccb69"), Color("8fbfe0")]
	for i in bands.size():
		ci.draw_arc(c, (0.8 - i * 0.11) * r, PI, TAU, 36, bands[i], 0.12 * r)
	var cloud := Color("e3ebf2")
	for s: float in [-1.0, 1.0]:                                                               # a cloud at each end
		var b := c + Vector2(0.58 * s, 0.06) * r
		ci.draw_circle(b + Vector2(-0.14, 0.04) * r, 0.15 * r, cloud)
		ci.draw_circle(b + Vector2(0.14, 0.04) * r, 0.15 * r, cloud)
		ci.draw_circle(b + Vector2(0.0, -0.06) * r, 0.18 * r, cloud)
		Items._ellipse(ci, b + Vector2(0, 0.1) * r, 0.3 * r, 0.1 * r, cloud)


static func _hat(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0, 0.36) * r, 0.92 * r, 0.3 * r, col.darkened(0.08))        # brim
	var dome := PackedVector2Array()
	for i in 19:
		var a := lerpf(PI, TAU, i / 18.0)
		dome.append(at + Vector2(0, 0.36) * r + Vector2(cos(a) * 0.52, sin(a) * 0.9) * r)
	ci.draw_colored_polygon(dome, col)
	_rect(ci, at, r, -0.5, 0.12, 0.5, 0.32, 0.03, Color("e27d8c"))                            # ribbon
	for s: float in [-1.0, 1.0]:                                                               # a bow
		ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.28, 0.22) * r, at + Vector2(0.28 + 0.18 * s, 0.1) * r,
			at + Vector2(0.28 + 0.18 * s, 0.34) * r]), Color("e27d8c").darkened(0.08))
	ci.draw_circle(at + Vector2(0.28, 0.22) * r, 0.06 * r, Color("e27d8c").darkened(0.15))
	for i in 3:                                                                                # straw weave
		var y := -0.24 + i * 0.13
		ci.draw_line(at + Vector2(-0.34 + i * 0.03, y) * r, at + Vector2(0.34 - i * 0.03, y) * r,
			col.darkened(0.1), maxf(2.0, 0.03 * r))
	Things._shine(ci, at + Vector2(0, -0.1) * r, r * 0.5)


static func _sock(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var o := at + Vector2(-0.2, 0.0) * r
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(-0.24, -0.82), Vector2(0.28, -0.82), Vector2(0.28, 0.16), Vector2(0.58, 0.3),
			Vector2(0.74, 0.46), Vector2(0.72, 0.66), Vector2(0.56, 0.78), Vector2(0.0, 0.8), Vector2(-0.2, 0.72),
			Vector2(-0.28, 0.5), Vector2(-0.24, 0.2)]:
		pts.append(o + p * r)
	ci.draw_colored_polygon(pts, col)
	var stripe := Color("e27d8c")
	for y: float in [-0.44, -0.18]:
		_rect(ci, o, r, -0.24, y, 0.28, y + 0.1, 0.0, stripe)
	ci.draw_circle(o + Vector2(-0.1, 0.6) * r, 0.14 * r, col.darkened(0.12))                  # heel
	ci.draw_circle(o + Vector2(0.58, 0.58) * r, 0.14 * r, col.darkened(0.12))                 # toe
	_rect(ci, o, r, -0.28, -0.86, 0.32, -0.66, 0.05, col.lightened(0.4))                      # cuff
	Things._shine(ci, o + Vector2(0.06, -0.1) * r, r * 0.5)


static func _book(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, -0.04) * r
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.36) * r, c + Vector2(-0.92, -0.54) * r,
		c + Vector2(-0.92, 0.5) * r, c + Vector2(0, 0.68) * r, c + Vector2(0.92, 0.5) * r, c + Vector2(0.92, -0.54) * r]), col)   # cover
	var page := Color("f7efe3")
	for s: float in [-1.0, 1.0]:
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.44) * r, c + Vector2(0.84 * s, -0.6) * r,
			c + Vector2(0.84 * s, 0.4) * r, c + Vector2(0, 0.56) * r]), page)
		for i in 4:                                                                            # lines of text
			var y := -0.3 + i * 0.2
			ci.draw_line(c + Vector2(0.14 * s, y) * r, c + Vector2(0.68 * s, y - 0.1) * r, Color("c9b8a4"), maxf(2.0, 0.04 * r))
	ci.draw_line(c + Vector2(0, -0.44) * r, c + Vector2(0, 0.56) * r, col.darkened(0.2), maxf(2.0, 0.05 * r))   # the fold
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.3, 0.46) * r, c + Vector2(0.42, 0.44) * r,
		c + Vector2(0.42, 0.84) * r, c + Vector2(0.36, 0.76) * r, c + Vector2(0.3, 0.86) * r]), Color("f5c242"))   # bookmark


static func _clock(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.3)
	for s: float in [-1.0, 1.0]:
		ci.draw_line(at + Vector2(0.34 * s, 0.6) * r, at + Vector2(0.5 * s, 0.86) * r, dark, maxf(3.0, 0.08 * r))   # legs
		ci.draw_circle(at + Vector2(0.44 * s, -0.56) * r, 0.2 * r, col.darkened(0.12))       # bells
	ci.draw_circle(at + Vector2(0, -0.66) * r, 0.07 * r, dark)
	ci.draw_circle(at + Vector2(0, 0.08) * r, 0.64 * r, col)
	ci.draw_circle(at + Vector2(0, 0.08) * r, 0.5 * r, CREAM)
	for i in 12:
		var d := Vector2.from_angle(i * TAU / 12.0)
		ci.draw_circle(at + Vector2(0, 0.08) * r + d * 0.4 * r, (0.045 if i % 3 == 0 else 0.025) * r, Color("c9b8a4"))
	ci.draw_line(at + Vector2(0, 0.08) * r, at + Vector2(0, -0.24) * r, INK, maxf(2.0, 0.06 * r))   # hands
	ci.draw_line(at + Vector2(0, 0.08) * r, at + Vector2(0.24, 0.12) * r, INK, maxf(2.0, 0.06 * r))
	ci.draw_circle(at + Vector2(0, 0.08) * r, 0.06 * r, col.darkened(0.2))
	Things._shine(ci, at + Vector2(0, 0.08) * r, r * 0.7)


# ---------------------------------------------------------------- made-up critters

static func _flutter(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wing := Color("cfe6f2")
	for s: float in [-1.0, 1.0]:                                                               # little wings
		Items._ellipse(ci, at + Vector2(0.56 * s, -0.16) * r, 0.32 * r, 0.22 * r, Color("9cc9e8"), -0.5 * s)
		Items._ellipse(ci, at + Vector2(0.55 * s, -0.17) * r, 0.25 * r, 0.16 * r, wing, -0.5 * s)
		Items._ellipse(ci, at + Vector2(0.2 * s, 0.7) * r, 0.12 * r, 0.07 * r, col.darkened(0.25))   # feet
	for x: float in [-0.1, 0.0, 0.1]:                                                          # a soft tuft
		ci.draw_circle(at + Vector2(x, -0.48 + absf(x) * 0.6) * r, 0.1 * r, col.darkened(0.08))
	ci.draw_circle(at + Vector2(0, 0.14) * r, 0.54 * r, col)
	Things._eyes(ci, at + Vector2(0, 0.06) * r, 0.18 * r, 0.07 * r)
	_smile(ci, at + Vector2(0, 0.2) * r, 0.1 * r, col.darkened(0.4), 0.04 * r)
	ci.draw_circle(at + Vector2(-0.32, 0.22) * r, 0.07 * r, Color("e27d8c", 0.45))
	ci.draw_circle(at + Vector2(0.32, 0.22) * r, 0.07 * r, Color("e27d8c", 0.45))
	Things._shine(ci, at + Vector2(0, 0.1) * r, r * 0.7)


static func _cyclops(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.25)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.1, -0.5) * r, at + Vector2(0.0, -0.86) * r,
		at + Vector2(0.1, -0.5) * r]), 0.04 * r, Color("f7e3b5"))                               # one horn
	for s: float in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.2 * s, 0.82) * r, 0.14 * r, 0.07 * r, dark)        # feet
		Items._ellipse(ci, at + Vector2(0.5 * s, 0.26) * r, 0.14 * r, 0.08 * r, dark, 0.8 * s)   # arms
	var body := PackedVector2Array()                                                           # a tall bean, wider below
	for i in 28:
		var a := i * TAU / 28.0
		var w := 0.4 + 0.08 * sin(a)
		body.append(at + Vector2(0, 0.16) * r + Vector2(cos(a) * w, sin(a) * 0.66) * r)
	ci.draw_colored_polygon(body, col)
	ci.draw_circle(at + Vector2(0, -0.08) * r, 0.24 * r, CREAM)                                # the one big eye
	ci.draw_circle(at + Vector2(0.03, -0.05) * r, 0.12 * r, INK)
	ci.draw_circle(at + Vector2(-0.01, -0.1) * r, 0.04 * r, Color(1, 1, 1, 0.8))
	_smile(ci, at + Vector2(0, 0.28) * r, 0.12 * r, col.darkened(0.4), 0.045 * r)
	Things._shine(ci, at + Vector2(0, 0.24) * r, r * 0.6)


static func _springy(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0, 0.8) * r, 0.32 * r, 0.1 * r, col.darkened(0.25))        # the foot
	var coil := PackedVector2Array()                                                           # the spring
	for i in 9:
		coil.append(at + Vector2(0.2 if i % 2 == 1 else -0.2, 0.74 - i * 0.075) * r)
	coil[0] = at + Vector2(0, 0.76) * r
	coil[8] = at + Vector2(0, 0.14) * r
	ci.draw_polyline(coil, Color("a99fbf"), maxf(3.0, 0.07 * r))
	var head := at + Vector2(0, -0.22) * r
	for i in 5:                                                                                # a pom-pom on top
		ci.draw_circle(head + Vector2(-0.1 + i * 0.05, -0.46 - 0.04 * sin(i * PI / 4.0)) * r, 0.09 * r, col.lightened(0.3))
	ci.draw_circle(head, 0.46 * r, col)
	Things._eyes(ci, head + Vector2(0, -0.04) * r, 0.17 * r, 0.07 * r)
	_smile(ci, head + Vector2(0, 0.1) * r, 0.12 * r, col.darkened(0.4), 0.045 * r)
	Things._shine(ci, head, r * 0.6)


static func _shelly(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var skin := Color("a8dcc0")
	var body := PackedVector2Array()                                                           # a low blob with a head at one end
	for i in 24:
		var a := i * TAU / 24.0
		body.append(at + Vector2(0, 0.56) * r + Vector2(cos(a) * 0.82, sin(a) * 0.22) * r)
	ci.draw_colored_polygon(body, skin)
	ci.draw_circle(at + Vector2(0.56, 0.28) * r, 0.28 * r, skin)
	Things._eyes(ci, at + Vector2(0.58, 0.22) * r, 0.1 * r, 0.05 * r)
	_smile(ci, at + Vector2(0.6, 0.32) * r, 0.07 * r, skin.darkened(0.45), 0.035 * r)
	var c := at + Vector2(-0.12, 0.06) * r
	for i in 5:                                                                                # little ridges on the shell
		var d := Vector2.from_angle(lerpf(PI * 1.15, PI * 1.85, i / 4.0))
		ci.draw_circle(c + d * 0.5 * r, 0.09 * r, col.darkened(0.15))
	ci.draw_circle(c, 0.52 * r, col)
	var spiral := PackedVector2Array()
	for i in 25:
		var t := i / 24.0
		spiral.append(c + Vector2.from_angle(t * TAU * 1.6) * (0.4 - 0.34 * t) * r)
	ci.draw_polyline(spiral, col.darkened(0.25), maxf(2.0, 0.05 * r))
	Things._shine(ci, c, r * 0.6)


static func _tufty(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var horn := Color("f7e3b5")
	for s: float in [-1.0, 1.0]:                                                               # two curved horns
		var h := PackedVector2Array()
		for i in 7:
			var t := i / 6.0
			h.append(at + Vector2((0.34 + 0.26 * t) * s, -0.28 - 0.4 * t + 0.16 * t * t) * r)
		ci.draw_polyline(h, horn, maxf(4.0, 0.15 * r))
		ci.draw_circle(h[0], 0.08 * r, horn)
		ci.draw_circle(h[6], 0.06 * r, horn)
		Items._ellipse(ci, at + Vector2(0.24 * s, 0.76) * r, 0.14 * r, 0.07 * r, col.darkened(0.25))   # feet
	for i in 3:                                                                                # the hair tuft
		var a := -PI / 2 + (i - 1) * 0.45
		var base := at + Vector2(0, -0.4) * r
		ci.draw_colored_polygon(PackedVector2Array([base + Vector2(-0.12, 0.06) * r, base + Vector2.from_angle(a) * 0.5 * r,
			base + Vector2(0.12, 0.06) * r]), col.darkened(0.15))
	ci.draw_circle(at + Vector2(0, 0.14) * r, 0.58 * r, col)
	Items._ellipse(ci, at + Vector2(0, 0.4) * r, 0.3 * r, 0.2 * r, col.lightened(0.3))         # tummy
	Things._eyes(ci, at + Vector2(0, -0.02) * r, 0.2 * r, 0.07 * r)
	_smile(ci, at + Vector2(0, 0.1) * r, 0.12 * r, col.darkened(0.45), 0.045 * r)
	Things._shine(ci, at + Vector2(0, 0.1) * r, r * 0.7)


static func _stripy(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.22)
	var tail := PackedVector2Array()                                                           # a long curly tail
	for i in 14:
		var t := i / 13.0
		tail.append(at + Vector2(0.4 + 0.36 * t + 0.1 * sin(t * PI * 1.5), 0.36 - 0.9 * t) * r)
	ci.draw_polyline(tail, col, maxf(3.0, 0.13 * r))
	ci.draw_circle(tail[13], 0.1 * r, dark)
	for x: float in [-0.4, -0.1, 0.2]:
		ci.draw_line(at + Vector2(x, 0.5) * r, at + Vector2(x, 0.74) * r, dark, maxf(3.0, 0.1 * r))   # legs
	var c := at + Vector2(-0.12, 0.2) * r
	var rx := 0.6 * r
	var ry := 0.42 * r
	for s: float in [-1.0, 1.0]:                                                               # two ear points
		Things._soft_poly(ci, PackedVector2Array([c + Vector2(-0.26 + 0.18 * s, -0.3) * r, c + Vector2(-0.26 + 0.26 * s, -0.62) * r,
			c + Vector2(-0.26 + 0.34 * s, -0.24) * r]), 0.03 * r, col)
	Items._ellipse(ci, c, rx, ry, col)
	for x: float in [0.02, 0.22, 0.42]:                                                        # stripes on the back half
		Things._band(ci, c, rx, ry, (x - 0.06) * r, (x + 0.04) * r, dark)
	Things._eyes(ci, c + Vector2(-0.3, -0.04) * r, 0.12 * r, 0.06 * r)
	_smile(ci, c + Vector2(-0.3, 0.06) * r, 0.08 * r, col.darkened(0.45), 0.04 * r)
	Things._shine(ci, c + Vector2(-0.1, 0.0) * r, r * 0.6)
