class_name ThingsMoreC
extends RefCounted
## Six more kinds each for the sweets, veg and food sets, so a game played three times can show different things
## on the same theme (the user, 23 Dec 2026). Same format and style as Things: KINDS entries are merged into
## Things.KINDS, and Things.draw hands any of these kinds to draw_kind(). r is already scaled by the kind's size.
## Nothing in here is random, so the pictures never jitter.

const INK := Color("4a3b33")
const CREAM := Color("fffaf2")
const STEM := Color("7a5236")
const LEAF := Color("6fa866")

## Clues, in the set's order (Things.CLUES):
##   sweets: round, hole, stick, sprinkles, cold
##   veg:    long, leaves, round, bumpy, underground
##   food:   bowl, bread, drink, cold, fruit
## The KINDS entries for these pieces (set, colour, size, clues) live in Things.KINDS, with all the others.


static func draw_kind(ci: CanvasItem, kind: String, at: Vector2, r: float, col: Color) -> bool:
	match kind:
		"cakeslice": _cakeslice(ci, at, r, col)
		"jelly": _jelly(ci, at, r, col)
		"macaron": _macaron(ci, at, r, col)
		"chocbar": _chocbar(ci, at, r, col)
		"candycane": _candycane(ci, at, r, col)
		"pancakes": _pancakes(ci, at, r, col)
		"potato": _potato(ci, at, r, col)
		"eggplant": _eggplant(ci, at, r, col)
		"onion": _onion(ci, at, r, col)
		"pepper": _pepper(ci, at, r, col)
		"cabbage": _cabbage(ci, at, r, col)
		"radish": _radish(ci, at, r, col)
		"pizza": _pizza(ci, at, r, col)
		"dumpling": _dumpling(ci, at, r, col)
		"satay": _satay(ci, at, r, col)
		"friedegg": _friedegg(ci, at, r, col)
		"milk": _milk(ci, at, r, col)
		"bun": _bun(ci, at, r, col)
		_: return false
	return true


static func _w(r: float, k: float, least := 2.0) -> float:
	return maxf(least, k * r)


# ---------------------------------------------------------------- sweets

## A wedge of layer cake seen from the front: sponge, a pink cream layer, pink icing on top, a strawberry.
static func _cakeslice(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var icing := Color("f2b7c6")
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.72, -0.2) * r, at + Vector2(0.8, 0.16) * r,
		at + Vector2(0.8, 0.56) * r, at + Vector2(-0.72, 0.56) * r]), 0.05 * r, col)              # sponge
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.7, 0.14) * r, at + Vector2(0.78, 0.32) * r,
		at + Vector2(0.78, 0.42) * r, at + Vector2(-0.7, 0.26) * r]), icing)                         # cream layer
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.74, -0.22) * r, at + Vector2(0.82, 0.14) * r,
		at + Vector2(-0.3, -0.52) * r]), 0.05 * r, icing)                                            # icing on top
	for i in 5:                                                                                     # drips over the edge
		var t := 0.1 + i * 0.2
		var q := (at + Vector2(-0.72, -0.2) * r).lerp(at + Vector2(0.8, 0.16) * r, t)
		ci.draw_circle(q + Vector2(0, 0.06) * r, (0.07 - 0.02 * (i % 2)) * r, icing)
	ci.draw_circle(at + Vector2(-0.3, -0.58) * r, 0.15 * r, Color("df5454"))                        # strawberry
	Items._ellipse(ci, at + Vector2(-0.26, -0.73) * r, 0.1 * r, 0.04 * r, LEAF, -0.3)
	ci.draw_circle(at + Vector2(-0.35, -0.62) * r, 0.04 * r, Color(1, 1, 1, 0.5))
	Things._shine(ci, at + Vector2(0.1, 0.35) * r, r * 0.6)


## A wobbly jelly on a plate: ridges down its sides and a cherry on top.
static func _jelly(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0, 0.62) * r, 0.84 * r, 0.2 * r, Color("cfe3f2"))              # plate
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.66, 0.6) * r, at + Vector2(0.66, 0.6) * r,
		at + Vector2(0.44, -0.42) * r, at + Vector2(-0.44, -0.42) * r]), 0.16 * r, col)
	for x in [-0.36, 0.0, 0.36]:                                                                    # moulded ridges
		ci.draw_line(at + Vector2(x * 0.75, -0.3) * r, at + Vector2(x, 0.5) * r, col.lightened(0.22), _w(r, 0.07))
	Items._ellipse(ci, at + Vector2(0, -0.4) * r, 0.36 * r, 0.1 * r, col.lightened(0.3))           # the top
	ci.draw_line(at + Vector2(0.02, -0.56) * r, at + Vector2(0.14, -0.8) * r, STEM, _w(r, 0.04))
	ci.draw_circle(at + Vector2(0, -0.52) * r, 0.14 * r, Color("df5454"))                           # cherry
	ci.draw_circle(at + Vector2(-0.05, -0.56) * r, 0.04 * r, Color(1, 1, 1, 0.5))
	ci.draw_line(at + Vector2(-0.42, -0.1) * r, at + Vector2(-0.5, 0.3) * r, Color(1, 1, 1, 0.45), _w(r, 0.08))   # wet shine


## Two macarons, a rose one in front of a mint one: flat smooth shells, a thin cream filling, frilly feet.
static func _macaron(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	_one_macaron(ci, at + Vector2(0.22, -0.26) * r, 0.7 * r, Color("a8dcc0"))
	_one_macaron(ci, at + Vector2(-0.06, 0.14) * r, 0.86 * r, col)


static func _one_macaron(ci: CanvasItem, c: Vector2, s: float, col: Color) -> void:
	var top := PackedVector2Array()
	for i in 21:
		var a := lerpf(PI, TAU, i / 20.0)
		top.append(c + Vector2(0, -0.06) * s + Vector2(cos(a) * 0.78, sin(a) * 0.32) * s)
	ci.draw_colored_polygon(top, col)
	var bottom := PackedVector2Array()
	for i in 21:
		var a := lerpf(0.0, PI, i / 20.0)
		bottom.append(c + Vector2(0, 0.14) * s + Vector2(cos(a) * 0.76, sin(a) * 0.22) * s)
	ci.draw_colored_polygon(bottom, col.darkened(0.05))
	Things._soft_poly(ci, PackedVector2Array([c + Vector2(-0.68, -0.06) * s, c + Vector2(0.68, -0.06) * s,
		c + Vector2(0.68, 0.14) * s, c + Vector2(-0.68, 0.14) * s]), 0.05 * s, Color("fdf3e2"))   # filling
	for y in [-0.08, 0.16]:                                                                         # frilly feet
		for i in 9:
			ci.draw_circle(c + Vector2(-0.66 + i * 0.165, y) * s, 0.05 * s, col.darkened(0.12))
	Things._shine(ci, c + Vector2(0.05, -0.2) * s, s * 0.8)


## A chocolate bar, half unwrapped: the squares on top, a red wrapper with a foil edge below.
static func _chocbar(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var tilt := 0.3
	var p := func(x: float, y: float) -> Vector2:
		return at + Vector2(x, y).rotated(tilt) * r
	Things._soft_poly(ci, PackedVector2Array([p.call(-0.4, -0.82), p.call(0.4, -0.82), p.call(0.4, 0.4),
		p.call(-0.4, 0.4)]), 0.06 * r, col)
	for row in 3:                                                                                   # the squares
		for k in 2:
			var cx := -0.19 + k * 0.38
			var cy := -0.64 + row * 0.25
			Things._soft_poly(ci, PackedVector2Array([p.call(cx - 0.14, cy - 0.1), p.call(cx + 0.14, cy - 0.1),
				p.call(cx + 0.14, cy + 0.1), p.call(cx - 0.14, cy + 0.1)]), 0.03 * r, col.lightened(0.14))
	var foil := PackedVector2Array()                                                                # foil, zigzag
	for i in 9:
		foil.append(p.call(-0.44 + i * 0.11, -0.06 if i % 2 == 0 else 0.02))
	foil.append(p.call(0.44, 0.12))
	foil.append(p.call(-0.44, 0.12))
	ci.draw_colored_polygon(foil, Color("d9d6e2"))
	Things._soft_poly(ci, PackedVector2Array([p.call(-0.45, 0.06), p.call(0.45, 0.06), p.call(0.45, 0.86),
		p.call(-0.45, 0.86)]), 0.06 * r, Color("df5454"))                                         # wrapper
	ci.draw_colored_polygon(PackedVector2Array([p.call(-0.45, 0.34), p.call(0.45, 0.34), p.call(0.45, 0.52),
		p.call(-0.45, 0.52)]), Color("f7d46b"))                                                     # label stripe
	Things._shine(ci, p.call(0.0, -0.4), r * 0.6)


## A candy cane: a thick hook with red stripes round it.
static func _candycane(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var path := PackedVector2Array()
	for i in 8:                                                                                     # the straight part
		path.append(at + Vector2(0.22, lerpf(0.82, -0.22, i / 7.0)) * r)
	for i in range(1, 17):                                                                          # the hook
		var a := lerpf(0.0, -PI, i / 16.0)
		path.append(at + Vector2(-0.14, -0.22) * r + Vector2.from_angle(a) * 0.36 * r)
	for i in range(1, 4):
		path.append(at + Vector2(-0.5, lerpf(-0.22, 0.02, i / 3.0)) * r)
	var w := 0.26 * r
	var base := Color("f8e8e6")
	ci.draw_polyline(path, base, w)
	ci.draw_circle(path[0], w * 0.5, base)
	ci.draw_circle(path[path.size() - 1], w * 0.5, base)
	for i in range(1, path.size() - 1, 2):                                                          # stripes, slanted
		var tang := (path[i + 1] - path[i - 1]).normalized()
		var d := tang.rotated(PI / 4.0) * w * 0.5
		ci.draw_line(path[i] - d, path[i] + d, col, w * 0.34)
	var shine := PackedVector2Array()
	for i in range(0, 8):
		shine.append(path[i] + Vector2(-0.07, 0) * r)
	ci.draw_polyline(shine, Color(1, 1, 1, 0.4), _w(r, 0.04))


## A stack of three pancakes on a plate, with syrup and a pat of butter.
static func _pancakes(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0, 0.62) * r, 0.86 * r, 0.2 * r, Color("cfe3f2"))              # plate
	for i in 3:
		var y := 0.42 - i * 0.24
		Items._ellipse(ci, at + Vector2(0, y) * r, 0.72 * r, 0.2 * r, col.darkened(0.16))          # the side
		Items._ellipse(ci, at + Vector2(0, y - 0.07) * r, 0.7 * r, 0.16 * r, col)                  # the top
	var syrup := Color("c97a3a")
	Items._ellipse(ci, at + Vector2(0, -0.14) * r, 0.46 * r, 0.1 * r, syrup)
	for x in [-0.36, 0.1, 0.4]:                                                                     # drips down the side
		ci.draw_line(at + Vector2(x, -0.12) * r, at + Vector2(x, 0.06 + 0.08 * absf(x)) * r, syrup, _w(r, 0.08))
		ci.draw_circle(at + Vector2(x, 0.06 + 0.08 * absf(x)) * r, 0.05 * r, syrup)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.14, -0.3) * r, at + Vector2(0.14, -0.3) * r,
		at + Vector2(0.14, -0.12) * r, at + Vector2(-0.14, -0.12) * r]), 0.03 * r, Color("f9e7a0"))   # butter
	Things._shine(ci, at + Vector2(0.2, 0.05) * r, r * 0.6)


# ---------------------------------------------------------------- vegetables

## A lumpy potato with little eyes.
static func _potato(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 36:
		var a := i * TAU / 36.0
		var rr := 1.0 + 0.06 * sin(3.0 * a + 0.5) + 0.04 * sin(5.0 * a)
		pts.append(at + Vector2(cos(a) * 0.8 * rr, sin(a) * 0.56 * rr).rotated(-0.25) * r)
	ci.draw_colored_polygon(pts, col)
	var dark := col.darkened(0.28)
	for p in [Vector2(-0.42, -0.08), Vector2(0.06, -0.28), Vector2(0.4, 0.06), Vector2(-0.12, 0.26), Vector2(0.5, -0.32)]:
		ci.draw_line(at + (p + Vector2(-0.06, 0.0)) * r, at + (p + Vector2(0.06, -0.02)) * r, dark, _w(r, 0.04))
		ci.draw_circle(at + (p + Vector2(0.0, 0.05)) * r, 0.025 * r, dark)
	Things._shine(ci, at + Vector2(-0.1, -0.05) * r, r * 0.75)


## An eggplant: a long purple body curving down, a green cap and stem.
static func _eggplant(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0.12, 0.18) * r, 0.5 * r, 0.6 * r, col, -0.6)                   # the big end
	Items._ellipse(ci, at + Vector2(-0.2, -0.22) * r, 0.3 * r, 0.4 * r, col, -0.6)                  # the neck
	var green := Color("6fa866")
	var axis := Vector2(0, 1).rotated(-0.6)
	var across := Vector2(1, 0).rotated(-0.6)
	var cap := at + Vector2(-0.3, -0.38) * r
	for s in [-1.0, 0.0, 1.0]:                                                                      # pointy sepals
		var root: Vector2 = cap + across * s * 0.2 * r
		ci.draw_colored_polygon(PackedVector2Array([root - across * 0.1 * r, root + across * 0.1 * r,
			root + axis * (0.3 - 0.06 * absf(s)) * r + across * s * 0.06 * r]), green)
	Items._ellipse(ci, cap, 0.3 * r, 0.12 * r, green, -0.6)
	ci.draw_line(cap, cap - axis * 0.32 * r, green.darkened(0.15), _w(r, 0.11, 3.0))               # stem
	Things._shine(ci, at + Vector2(0.18, 0.2) * r, r * 0.55)


## A golden onion: round with a pointy top, stripes, a green sprout and little roots.
static func _onion(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, 0.16) * r
	ci.draw_line(at + Vector2(0, -0.7) * r, at + Vector2(0.1, -0.92) * r, LEAF, _w(r, 0.07))       # sprout
	ci.draw_line(at + Vector2(0, -0.7) * r, at + Vector2(-0.08, -0.88) * r, LEAF, _w(r, 0.06))
	for x in [-0.12, 0.0, 0.12]:                                                                    # roots
		ci.draw_line(at + Vector2(0, 0.74) * r, at + Vector2(x, 0.92) * r, Color("b89a74"), _w(r, 0.035))
	var pts := PackedVector2Array([at + Vector2(0, -0.78) * r])
	for i in 25:
		var a := lerpf(-PI / 2.0 + 0.75, -PI / 2.0 - 0.75 + TAU, i / 24.0)
		pts.append(c + Vector2.from_angle(a) * 0.62 * r)
	ci.draw_colored_polygon(pts, col)
	for s in [-0.6, -0.25, 0.25, 0.6]:                                                              # papery stripes
		var line := PackedVector2Array()
		for k in 11:
			var t := k / 10.0
			line.append(at + Vector2(s * 0.62 * sin(t * PI), lerpf(-0.66, 0.76, t)) * r)
		ci.draw_polyline(line, col.darkened(0.14), _w(r, 0.04))
	Things._shine(ci, c + Vector2(0, -0.05) * r, r * 0.6)


## A bell pepper: three tall lobes, a green cap and a curly green stem.
static func _pepper(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var green := Color("6fa866")
	ci.draw_line(at + Vector2(0, -0.46) * r, at + Vector2(0.04, -0.74) * r, green, _w(r, 0.12, 3.0))   # stem
	ci.draw_line(at + Vector2(0.04, -0.74) * r, at + Vector2(0.2, -0.84) * r, green, _w(r, 0.1, 3.0))
	Items._ellipse(ci, at + Vector2(-0.3, 0.14) * r, 0.34 * r, 0.62 * r, col.darkened(0.1))       # lobes
	Items._ellipse(ci, at + Vector2(0.3, 0.14) * r, 0.34 * r, 0.62 * r, col.darkened(0.1))
	Items._ellipse(ci, at + Vector2(0, -0.28) * r, 0.58 * r, 0.24 * r, col.darkened(0.04))        # shoulders
	Items._ellipse(ci, at + Vector2(0, 0.18) * r, 0.32 * r, 0.62 * r, col)
	Items._ellipse(ci, at + Vector2(0, -0.44) * r, 0.26 * r, 0.1 * r, green)                       # cap
	ci.draw_line(at + Vector2(-0.12, -0.1) * r, at + Vector2(-0.1, 0.4) * r, Color(1, 1, 1, 0.4), _w(r, 0.07))   # shine


## A round cabbage: outer leaves folded round, a paler middle and leaf veins.
static func _cabbage(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, 0.04) * r
	Items._ellipse(ci, c + Vector2(-0.4, 0.1) * r, 0.4 * r, 0.6 * r, col.darkened(0.14), 0.4)      # outer leaves
	Items._ellipse(ci, c + Vector2(0.4, 0.1) * r, 0.4 * r, 0.6 * r, col.darkened(0.14), -0.4)
	ci.draw_circle(c, 0.64 * r, col)
	Items._ellipse(ci, c + Vector2(0, -0.08) * r, 0.42 * r, 0.44 * r, col.lightened(0.16))         # the heart
	var vein := col.lightened(0.4)
	var base := c + Vector2(0, 0.56) * r
	for tip in [Vector2(-0.46, -0.26), Vector2(0.0, -0.5), Vector2(0.46, -0.26)]:
		var line := PackedVector2Array()
		for k in 9:
			var t := k / 8.0
			var q: Vector2 = base.lerp(c + tip * r, t)
			line.append(q + Vector2(tip.x * 0.25 * sin(t * PI), 0.0) * r)
		ci.draw_polyline(line, vein, _w(r, 0.045))
	for s in [-1.0, 1.0]:                                                                           # outer leaf edges
		ci.draw_arc(c, 0.62 * r, PI / 2.0 - s * 0.5, PI / 2.0 - s * 1.5, 10, col.darkened(0.2), _w(r, 0.04))
	Things._shine(ci, c + Vector2(0, -0.1) * r, r * 0.6)


## A radish: a round pink root with a pale tail and leaves on top.
static func _radish(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var green := Color("6fa866")
	var base := at + Vector2(0, -0.16) * r
	for a in [-0.55, 0.0, 0.55]:                                                                    # leaves on stems
		var dir := Vector2.from_angle(-PI / 2.0 + a)
		ci.draw_line(base, base + dir * 0.34 * r, green.darkened(0.1), _w(r, 0.05))
		Items._ellipse(ci, base + dir * 0.46 * r, 0.15 * r, 0.24 * r, green if a != 0.0 else green.lightened(0.1), a)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.18, 0.58) * r, at + Vector2(0.18, 0.58) * r,
		at + Vector2(0.03, 0.94) * r]), 0.03 * r, Color("f4dfe4"))                                 # the tail
	ci.draw_circle(at + Vector2(0, 0.24) * r, 0.48 * r, col)
	var low := PackedVector2Array()                                                                 # pale bottom
	for i in 13:
		var a := lerpf(0.55, PI - 0.55, i / 12.0)
		low.append(at + Vector2(0, 0.24) * r + Vector2.from_angle(a) * 0.48 * r)
	ci.draw_colored_polygon(low, col.lightened(0.45))
	Things._shine(ci, at + Vector2(0, 0.16) * r, r * 0.5)


# ---------------------------------------------------------------- picnic food

## A slice of pizza, point down: golden crust, cheese, round pepperoni and a few green bits.
static func _pizza(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var crust := Color("dc9a55")
	var arc := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		arc.append(at + Vector2(lerpf(-0.68, 0.68, t), -0.44 - 0.22 * sin(t * PI)) * r)
	var slice := arc.duplicate()
	slice.append(at + Vector2(0, 0.86) * r)
	ci.draw_colored_polygon(slice, Color("e8664f"))                                                # the sauce edge
	var cheese := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		cheese.append(at + Vector2(lerpf(-0.56, 0.56, t), -0.36 - 0.18 * sin(t * PI)) * r)
	cheese.append(at + Vector2(0, 0.76) * r)
	ci.draw_colored_polygon(cheese, col)
	ci.draw_polyline(arc, crust, _w(r, 0.2, 4.0))                                                   # crust
	ci.draw_circle(arc[0], 0.1 * r, crust)
	ci.draw_circle(arc[arc.size() - 1], 0.1 * r, crust)
	for p in [Vector2(-0.26, -0.28), Vector2(0.22, -0.3), Vector2(0.0, 0.08), Vector2(0.04, 0.44)]:
		ci.draw_circle(at + p * r, 0.12 * r * (0.8 if p.y > 0.3 else 1.0), Color("d9534f"))         # pepperoni
	for p in [Vector2(-0.1, -0.12), Vector2(0.28, -0.08), Vector2(-0.14, 0.26)]:
		Items._ellipse(ci, at + p * r, 0.06 * r, 0.03 * r, LEAF, p.x * 4.0)
	Things._shine(ci, at + Vector2(0, -0.1) * r, r * 0.6)


## A pleated dumpling sitting on a little blue plate.
static func _dumpling(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at + Vector2(0, 0.52) * r, 0.88 * r, 0.26 * r, Color("a9c8ea"))            # plate
	Items._ellipse(ci, at + Vector2(0, 0.5) * r, 0.66 * r, 0.16 * r, Color("c3d9f0"))
	var c := at + Vector2(0, 0.42) * r
	var dome := PackedVector2Array()
	for i in 21:
		var a := lerpf(PI, TAU, i / 20.0)
		dome.append(c + Vector2(cos(a) * 0.74, sin(a) * 0.74) * r)
	ci.draw_colored_polygon(dome, col)
	ci.draw_line(c + Vector2(-0.68, -0.02) * r, c + Vector2(0.68, -0.02) * r, col.darkened(0.28), _w(r, 0.11))   # crisp base
	var pleat := col.darkened(0.22)
	for k in 5:                                                                                     # pleats from the seam
		var a := lerpf(PI + 0.55, TAU - 0.55, k / 4.0)
		ci.draw_line(c + Vector2.from_angle(a) * 0.72 * r, c + Vector2.from_angle(a + 0.12) * 0.4 * r, pleat, _w(r, 0.06))
	for k in 11:                                                                                    # frilly seam
		var a := lerpf(PI + 0.3, TAU - 0.3, k / 10.0)
		ci.draw_circle(c + Vector2.from_angle(a) * 0.74 * r, 0.075 * r, col.darkened(0.1 if k % 2 == 0 else 0.0))
	Things._shine(ci, c + Vector2(0.05, -0.3) * r, r * 0.6)


## Two satay sticks of grilled meat, with a little dish of peanut sauce.
static func _satay(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var a := at + Vector2(-0.62, 0.5) * r
	var b := at + Vector2(0.5, -0.62) * r
	var d := (b - a).normalized()
	var n := d.orthogonal()
	Items._ellipse(ci, at + Vector2(0.44, 0.5) * r, 0.32 * r, 0.2 * r, Color("a9c8ea"))           # sauce dish
	Items._ellipse(ci, at + Vector2(0.44, 0.48) * r, 0.24 * r, 0.12 * r, Color("c98a4a"))
	ci.draw_circle(at + Vector2(0.38, 0.45) * r, 0.03 * r, Color("e6b47a"))
	for s in [-1.0, 1.0]:
		var off: Vector2 = n * s * 0.17 * r
		ci.draw_line(a - d * 0.12 * r + off, b + d * 0.12 * r + off, Color("d9b98a"), _w(r, 0.05))   # stick
		for k in 3:
			var c: Vector2 = a + (b - a) * (0.36 + k * 0.2) + off
			var h := 0.14 * r
			var tone := col if k % 2 == 0 else col.darkened(0.12)
			Things._soft_poly(ci, PackedVector2Array([c - d * h - n * h, c + d * h - n * h, c + d * h + n * h,
				c - d * h + n * h]), 0.04 * r, tone)
			ci.draw_line(c - n * h * 0.7 - d * h * 0.3, c + n * h * 0.7 - d * h * 0.3, col.darkened(0.3), _w(r, 0.035))   # grill mark
		Things._shine(ci, a + (b - a) * 0.56 + off, r * 0.3)


## A fried egg in a small pan.
static func _friedegg(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pan := Color("6e7c8e")
	ci.draw_line(at + Vector2(0.4, 0.38) * r, at + Vector2(0.74, 0.58) * r, Color("9c7b62"), _w(r, 0.13, 3.0))   # handle
	ci.draw_circle(at + Vector2(0.74, 0.58) * r, 0.065 * r, Color("9c7b62"))
	ci.draw_circle(at + Vector2(-0.1, -0.08) * r, 0.7 * r, pan)
	ci.draw_circle(at + Vector2(-0.1, -0.08) * r, 0.6 * r, pan.lightened(0.12))
	var white := PackedVector2Array()
	for i in 30:
		var a := i * TAU / 30.0
		var rr := 0.48 * (1.0 + 0.09 * sin(3.0 * a + 1.0) + 0.05 * sin(5.0 * a))
		white.append(at + Vector2(-0.12, -0.08) * r + Vector2.from_angle(a) * rr * r)
	ci.draw_colored_polygon(white, Color("fffdf6"))
	ci.draw_circle(at + Vector2(-0.06, -0.12) * r, 0.2 * r, col)                                   # yolk
	ci.draw_circle(at + Vector2(-0.12, -0.18) * r, 0.05 * r, Color(1, 1, 1, 0.6))


## A carton of milk: a blue carton with a peaked top and a white label with a drop on it.
static func _milk(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.3, -0.84) * r, at + Vector2(0.3, -0.84) * r,
		at + Vector2(0.3, -0.66) * r, at + Vector2(-0.3, -0.66) * r]), 0.03 * r, col.darkened(0.12))   # top fin
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.44, -0.32) * r, at + Vector2(-0.3, -0.68) * r,
		at + Vector2(0.3, -0.68) * r, at + Vector2(0.44, -0.32) * r]), col.darkened(0.06))         # the roof
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.44, -0.34) * r, at + Vector2(0.44, -0.34) * r,
		at + Vector2(0.44, 0.86) * r, at + Vector2(-0.44, 0.86) * r]), 0.06 * r, col)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.3, -0.12) * r, at + Vector2(0.3, -0.12) * r,
		at + Vector2(0.3, 0.56) * r, at + Vector2(-0.3, 0.56) * r]), 0.06 * r, Color("fffdf6"))   # label
	var drop := PackedVector2Array([at + Vector2(0, -0.02) * r])                                    # a milk drop
	for i in 13:
		var a := lerpf(-0.6, PI + 0.6, i / 12.0)
		drop.append(at + Vector2(0, 0.26) * r + Vector2(cos(a) * 0.15, sin(a) * 0.15) * r)
	ci.draw_colored_polygon(drop, col.lightened(0.1))
	ci.draw_line(at + Vector2(-0.36, -0.2) * r, at + Vector2(-0.36, 0.7) * r, Color(1, 1, 1, 0.35), _w(r, 0.05))


## A steamed bun (bao) sitting high in a low bamboo steamer: the bun is the big shape, shaded so it shows on a cream card.
static func _bun(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var bamboo := Color("c9a27a")
	Items._ellipse(ci, at + Vector2(0, 0.4) * r, 0.68 * r, 0.14 * r, bamboo.darkened(0.25))       # inside of the steamer
	var c := at + Vector2(0, 0.42) * r
	var dome := func(rx: float, ry: float, off: Vector2, tone: Color) -> void:
		var pts := PackedVector2Array()
		for i in 21:
			var a := lerpf(PI, TAU, i / 20.0)
			pts.append(c + off * r + Vector2(cos(a) * rx, sin(a) * ry) * r)
		ci.draw_colored_polygon(pts, tone)
	dome.call(0.64, 0.86, Vector2.ZERO, col.darkened(0.12))                                         # shaded side
	dome.call(0.56, 0.8, Vector2(-0.05, 0.0), col)
	var top := c + Vector2(0, -0.8) * r
	for k in 5:                                                                                     # the twist on top
		var a := lerpf(PI + 0.55, TAU - 0.55, k / 4.0)
		var q := c + Vector2(cos(a) * 0.34, sin(a) * 0.5) * r
		ci.draw_line(top, q, col.darkened(0.2), _w(r, 0.04))
	ci.draw_circle(top + Vector2(0, 0.03) * r, 0.07 * r, Color("e8828c"))                           # a pink dot
	Things._shine(ci, c + Vector2(0.0, -0.42) * r, r * 0.55)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.7, 0.38) * r, at + Vector2(0.7, 0.38) * r,
		at + Vector2(0.66, 0.66) * r, at + Vector2(-0.66, 0.66) * r]), 0.05 * r, bamboo)           # steamer front
	ci.draw_line(at + Vector2(-0.66, 0.52) * r, at + Vector2(0.66, 0.52) * r, bamboo.darkened(0.15), _w(r, 0.035))   # woven band
	ci.draw_line(at + Vector2(-0.68, 0.38) * r, at + Vector2(0.68, 0.38) * r, bamboo.lightened(0.2), _w(r, 0.06))
