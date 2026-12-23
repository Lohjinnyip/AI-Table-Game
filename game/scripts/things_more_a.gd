class_name ThingsMoreA
extends RefCounted
## Six more kinds for the bugs, toys and shapes sets, so a game played three times shows different things on the
## same theme (the user, 23 Dec 2026). Same format and soft crayon look as Things: Things merges KINDS into its own
## table and calls draw_kind() for any kind it doesn't draw itself. Each piece fits in a circle of radius r round
## `at`. Nothing here is random, so nothing jitters when it is drawn every frame.

const INK := Color("4a3b33")
const CREAM := Color("fffaf2")
const WOOD := Color("c98a5a")

## The KINDS entries for these pieces (set, colour, size, clues) live in Things.KINDS, with all the others.


## Draws `kind` if it is one of these; returns false otherwise. `r` is already scaled by the item's size.
static func draw_kind(ci: CanvasItem, kind: String, at: Vector2, r: float, col: Color) -> bool:
	match kind:
		"ant": _ant(ci, at, r, col)
		"dragonfly": _dragonfly(ci, at, r, col)
		"grasshopper": _grasshopper(ci, at, r, col)
		"firefly": _firefly(ci, at, r, col)
		"spider": _spider(ci, at, r, col)
		"pillbug": _pillbug(ci, at, r, col)
		"yoyo": _yoyo(ci, at, r, col)
		"drum": _drum(ci, at, r, col)
		"jigsaw": _jigsaw(ci, at, r, col)
		"rockinghorse": _rockinghorse(ci, at, r, col)
		"balloon": _balloon(ci, at, r, col)
		"trumpet": _trumpet(ci, at, r, col)
		"diamond": _diamond(ci, at, r, col)
		"oval": _oval(ci, at, r, col)
		"hexagon": _hexagon(ci, at, r, col)
		"plus": _plus(ci, at, r, col)
		"arrow": _arrow(ci, at, r, col)
		"drop": _drop(ci, at, r, col)
		_: return false
	return true


# ---------------------------------------------------------------- bugs

## Side view: a big round back end, a small middle, a round head on the right; three bent legs and feelers.
static func _ant(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.25)
	var w := maxf(2.5, 0.085 * r)
	var mid := at + Vector2(0.0, 0.08 * r)
	for i in 3:   # legs from the middle, out and down
		var kx: float = (-0.3 + i * 0.3) * r
		var knee := at + Vector2(kx, -0.12 * r)
		ci.draw_line(mid, knee, dark, w)
		ci.draw_line(knee, at + Vector2(kx * 1.5, 0.62 * r), dark, w)
	var head := at + Vector2(0.52 * r, -0.1 * r)
	for s in [0.0, 1.0]:   # feelers, bent forward
		var bend := head + Vector2((0.06 + 0.12 * s) * r, -0.42 * r)
		ci.draw_line(head + Vector2(0.04 * r, -0.18 * r), bend, dark, maxf(2.0, 0.05 * r))
		ci.draw_line(bend, bend + Vector2(0.22 * r, -0.08 * r), dark, maxf(2.0, 0.05 * r))
	Items._ellipse(ci, at + Vector2(-0.5 * r, 0.12 * r), 0.42 * r, 0.35 * r, col, -0.15)   # back end
	Items._ellipse(ci, mid, 0.23 * r, 0.18 * r, col.darkened(0.08))                        # middle
	ci.draw_circle(head, 0.31 * r, col)                                                      # head
	ci.draw_circle(head + Vector2(0.1 * r, -0.04 * r), 0.06 * r, INK)                        # eye
	ci.draw_circle(head + Vector2(-0.04 * r, 0.1 * r), 0.06 * r, Color("f6b48f", 0.7))      # cheek
	Things._shine(ci, at + Vector2(-0.5 * r, 0.12 * r), r * 0.45)


## From above: a long thin tail, a round head with two dots, four long clear wings.
static func _dragonfly(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wing := Color("c6e0ef")
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.44 * s * r, -0.3 * r), 0.44 * r, 0.16 * r, wing, -0.18 * s)
		Items._ellipse(ci, at + Vector2(0.4 * s * r, 0.0), 0.4 * r, 0.15 * r, wing.lightened(0.2), 0.22 * s)
	var tail := PackedVector2Array([at + Vector2(0, -0.1 * r), at + Vector2(0, 0.9 * r)])
	ci.draw_polyline(tail, col, maxf(3.0, 0.18 * r))
	ci.draw_circle(at + Vector2(0, 0.9 * r), 0.09 * r, col)
	for i in 3:   # rings along the tail
		ci.draw_circle(at + Vector2(0, (0.25 + i * 0.2) * r), 0.095 * r, col.darkened(0.2))
	Items._ellipse(ci, at + Vector2(0, -0.22 * r), 0.15 * r, 0.22 * r, col)   # middle
	ci.draw_circle(at + Vector2(0, -0.56 * r), 0.22 * r, col.darkened(0.06))  # head
	Things._eyes(ci, at + Vector2(0, -0.6 * r), 0.1 * r, 0.065 * r)
	Things._shine(ci, at + Vector2(0, -0.56 * r), r * 0.35)


## Side view: a long body, a big bent back leg, long feelers swept back.
static func _grasshopper(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.35)
	var w := maxf(2.5, 0.08 * r)
	for x in [0.05, 0.3]:   # small front legs
		var fx: float = x
		ci.draw_line(at + Vector2(fx * r, 0.12 * r), at + Vector2((fx + 0.08) * r, 0.5 * r), dark, w)
	var head := at + Vector2(0.58 * r, -0.08 * r)
	ci.draw_line(head + Vector2(-0.02 * r, -0.18 * r), at + Vector2(0.1 * r, -0.86 * r), dark, maxf(2.0, 0.045 * r))
	ci.draw_line(head + Vector2(0.06 * r, -0.18 * r), at + Vector2(0.32 * r, -0.9 * r), dark, maxf(2.0, 0.045 * r))
	Items._ellipse(ci, at + Vector2(-0.12 * r, 0.04 * r), 0.64 * r, 0.29 * r, col, -0.08)    # body
	Items._ellipse(ci, at + Vector2(-0.2 * r, -0.08 * r), 0.5 * r, 0.15 * r, dark.lightened(0.25), -0.1)   # folded wing
	var hip := at + Vector2(-0.12 * r, 0.05 * r)
	var knee := at + Vector2(-0.32 * r, -0.46 * r)
	ci.draw_line(hip, knee, col.darkened(0.1), maxf(3.0, 0.2 * r))       # big back leg: thigh up
	ci.draw_circle(knee, 0.1 * r, col.darkened(0.1))
	ci.draw_line(knee, at + Vector2(-0.72 * r, 0.5 * r), dark, maxf(2.5, 0.09 * r))   # and the shin down
	ci.draw_circle(head, 0.29 * r, col)                                    # head
	ci.draw_circle(head + Vector2(0.09 * r, -0.05 * r), 0.065 * r, INK)    # eye
	Things._shine(ci, at + Vector2(-0.05 * r, 0.04 * r), r * 0.5)


## From above: a round body under two folded wings, and a glowing yellow tail with a soft halo (still, not blinking).
static func _firefly(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var glow := Color("f7e27a")
	var dark := INK.lerp(col, 0.2)
	ci.draw_circle(at + Vector2(0, 0.52 * r), 0.44 * r, Color(glow, 0.35))      # halo
	ci.draw_circle(at + Vector2(0, 0.54 * r), 0.3 * r, glow)                  # the glowing tail
	for s in [-1.0, 1.0]:   # little legs
		ci.draw_line(at + Vector2(0.3 * s * r, 0.0), at + Vector2(0.62 * s * r, 0.16 * r), dark, maxf(2.5, 0.07 * r))
		ci.draw_line(at + Vector2(0.06 * s * r, -0.72 * r), at + Vector2(0.26 * s * r, -0.95 * r), dark, maxf(2.0, 0.05 * r))
	Items._ellipse(ci, at + Vector2(0, 0.04 * r), 0.42 * r, 0.5 * r, col)    # body
	for s in [-1.0, 1.0]:   # folded wings
		Items._ellipse(ci, at + Vector2(0.18 * s * r, 0.0), 0.2 * r, 0.46 * r, col.lightened(0.3), 0.18 * s)
	ci.draw_circle(at + Vector2(0, -0.56 * r), 0.24 * r, dark)                 # head
	Things._eyes(ci, at + Vector2(0, -0.6 * r), 0.08 * r, 0.05 * r, CREAM)
	Things._shine(ci, at + Vector2(0, 0.06 * r), r * 0.45)


## A round, friendly spider hanging from its thread: one soft body, eight arched legs, two dot eyes and cheeks.
static func _spider(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.3)
	ci.draw_line(at + Vector2(0, -0.4 * r), at + Vector2(0, -1.0 * r), Color(INK, 0.45), maxf(1.5, 0.03 * r))   # thread
	for s in [-1.0, 1.0]:
		for i in 4:
			var leg := PackedVector2Array([
				at + Vector2(0.3 * s * r, (-0.1 + 0.12 * i) * r),
				at + Vector2((0.68 - 0.04 * i) * s * r, (-0.42 + 0.2 * i) * r),
				at + Vector2((0.86 - 0.08 * i) * s * r, (-0.1 + 0.25 * i) * r)])
			ci.draw_polyline(leg, dark, maxf(2.0, 0.07 * r))
	ci.draw_circle(at + Vector2(0, 0.06 * r), 0.48 * r, col)    # body
	Things._eyes(ci, at + Vector2(0, -0.02 * r), 0.15 * r, 0.07 * r)
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.26 * s * r, 0.14 * r), 0.07 * r, col.darkened(0.12))   # cheeks
	Things._shine(ci, at + Vector2(0, 0.06 * r), r * 0.55)


## Side view: a domed, banded back on little legs, with a small head and feelers on the right.
static func _pillbug(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := INK.lerp(col, 0.35)
	var base := 0.42 * r
	for i in 5:   # legs under the dome
		var x: float = (-0.5 + i * 0.25) * r
		ci.draw_line(at + Vector2(x, base), at + Vector2(x - 0.04 * r, base + 0.14 * r), dark, maxf(2.5, 0.07 * r))
	var head := at + Vector2(0.74 * r, 0.3 * r)
	ci.draw_line(head, head + Vector2(0.14 * r, -0.36 * r), dark, maxf(2.0, 0.045 * r))
	ci.draw_line(head, head + Vector2(0.24 * r, -0.2 * r), dark, maxf(2.0, 0.045 * r))
	ci.draw_circle(head, 0.2 * r, col.darkened(0.2))
	var rx := 0.82 * r
	var ry := 0.82 * r
	var dome := PackedVector2Array()
	for i in 21:   # the top half of an ellipse, flat underneath
		var a := lerpf(PI, TAU, i / 20.0)
		dome.append(at + Vector2(-0.05 * r, base) + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(dome, col)
	for i in 5:   # the bands across the back
		var x: float = (-0.48 + i * 0.24) * r
		var top: float = base - ry * sqrt(maxf(0.0, 1.0 - pow((x + 0.05 * r) / rx, 2))) + 0.05 * r
		ci.draw_line(at + Vector2(x, base - 0.02 * r), at + Vector2(x, top), col.darkened(0.18), maxf(2.0, 0.06 * r))
	ci.draw_circle(head + Vector2(0.05 * r, -0.03 * r), 0.045 * r, CREAM)   # eye
	Things._shine(ci, at + Vector2(-0.05 * r, 0.0), r * 0.6)


# ---------------------------------------------------------------- toys

## A yo-yo seen face on, with its string and finger loop going up.
static func _yoyo(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, 0.18 * r)
	ci.draw_line(c, at + Vector2(0, -0.74 * r), Things.STEM, maxf(2.0, 0.05 * r))                     # string
	ci.draw_arc(at + Vector2(0, -0.84 * r), 0.11 * r, 0.0, TAU, 20, Things.STEM, maxf(2.0, 0.05 * r))  # loop
	ci.draw_circle(c + Vector2(0.07 * r, 0.06 * r), 0.64 * r, col.darkened(0.22))   # the other half, behind
	ci.draw_circle(c, 0.64 * r, col)
	ci.draw_arc(c, 0.42 * r, 0.0, TAU, 32, col.lightened(0.35), maxf(2.0, 0.09 * r))   # a ring
	ci.draw_circle(c, 0.15 * r, col.darkened(0.18))                                     # hub
	Things._shine(ci, c, r * 0.75)


## A side-on drum: red rims, a cream zigzag cord and a cream top, with two sticks resting on it.
static func _drum(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var rim := Color("df5454")
	var skin := Color("f3e6d0")
	var stick := Color("d9a066")
	var top := -0.24 * r
	var bot := 0.52 * r
	var rx := 0.66 * r
	Items._ellipse(ci, at + Vector2(0, bot), rx, 0.18 * r, col.darkened(0.12))                     # round bottom
	ci.draw_rect(Rect2(at + Vector2(-rx, top), Vector2(2 * rx, bot - top)), col)                     # shell
	var zig := PackedVector2Array()
	for i in 7:
		zig.append(at + Vector2(lerpf(-0.58, 0.58, i / 6.0) * r, (top if i % 2 == 0 else bot) + (0.1 if i % 2 == 0 else -0.1) * r))
	ci.draw_polyline(zig, skin, maxf(2.0, 0.06 * r))
	ci.draw_rect(Rect2(at + Vector2(-rx - 0.02 * r, bot - 0.1 * r), Vector2(2 * rx + 0.04 * r, 0.13 * r)), rim)   # bottom rim
	Items._ellipse(ci, at + Vector2(0, bot + 0.03 * r), rx + 0.02 * r, 0.1 * r, rim)
	ci.draw_rect(Rect2(at + Vector2(-rx - 0.02 * r, top - 0.02 * r), Vector2(2 * rx + 0.04 * r, 0.13 * r)), rim)  # top rim
	Items._ellipse(ci, at + Vector2(0, top), rx + 0.02 * r, 0.22 * r, rim)
	Items._ellipse(ci, at + Vector2(0, top - 0.02 * r), rx - 0.04 * r, 0.17 * r, skin)                       # drum skin
	for s in [-1.0, 1.0]:   # sticks
		var tip := at + Vector2(0.62 * s * r, -0.72 * r)
		ci.draw_line(at + Vector2(0.12 * s * r, -0.2 * r), tip, stick, maxf(2.0, 0.07 * r))
		ci.draw_circle(tip, 0.1 * r, stick.darkened(0.1))
	Things._shine(ci, at + Vector2(-0.2 * r, 0.2 * r), r * 0.5)


## One jigsaw piece: two knobs out (top, right) and one hole in (bottom).
static func _jigsaw(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(-0.08 * r, 0.06 * r)
	var s := 0.55 * r
	var tl := c + Vector2(-s, -s)
	var tr := c + Vector2(s, -s)
	var br := c + Vector2(s, s)
	var bl := c + Vector2(-s, s)
	var pts := PackedVector2Array()
	_jig_edge(pts, tl, tr, Vector2.UP, 1.0, r)
	_jig_edge(pts, tr, br, Vector2.RIGHT, 1.0, r)
	_jig_edge(pts, br, bl, Vector2.DOWN, -1.0, r)
	_jig_edge(pts, bl, tl, Vector2.LEFT, 0.0, r)
	ci.draw_colored_polygon(pts, col)
	ci.draw_circle(c + Vector2(-0.2 * r, -0.2 * r), 0.12 * r, col.lightened(0.3))   # a dot of picture on it
	ci.draw_circle(c + Vector2(0.18 * r, 0.12 * r), 0.09 * r, col.darkened(0.12))
	Things._shine(ci, c, r * 0.7)


## Adds one jigsaw edge from a towards b: a round knob out (bump 1), a round hole in (bump -1) or straight (0).
static func _jig_edge(pts: PackedVector2Array, a: Vector2, b: Vector2, out: Vector2, bump: float, r: float) -> void:
	pts.append(a)
	if bump == 0.0:
		return
	var mid := (a + b) / 2.0
	var along := (b - a).normalized()
	var kr := 0.22 * r
	var d := 0.12 * r
	var c := mid + out * bump * d
	var half := sqrt(kr * kr - d * d)
	var a0 := (mid - along * half - c).angle()
	var a1 := (mid + along * half - c).angle()
	var sweep := wrapf(a1 - a0, -PI, PI)   # the short way runs inside the edge; take the long way round
	sweep = sweep - TAU if sweep > 0.0 else sweep + TAU
	for i in 17:
		pts.append(c + Vector2.from_angle(a0 + sweep * i / 16.0) * kr)


## A rocking horse from the side: a wooden rocker, a mint body, a pink mane and a red saddle.
static func _rockinghorse(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var mane := Color("e27d8c")
	var leg := col.darkened(0.12)
	var rocker := PackedVector2Array()
	for i in 17:
		var x := lerpf(-0.84, 0.84, i / 16.0)
		rocker.append(at + Vector2(x, 0.72 - 0.32 * pow(x / 0.84, 2)) * r)
	for x in [-0.42, -0.24, 0.2, 0.38]:   # legs down to the rocker
		var lx: float = x
		var ly: float = 0.72 - 0.32 * pow(lx / 0.84, 2)
		ci.draw_line(at + Vector2(lx * 0.85, 0.0) * r, at + Vector2(lx, ly - 0.04) * r, leg, maxf(3.0, 0.11 * r))
	ci.draw_polyline(rocker, WOOD, maxf(3.0, 0.11 * r))
	ci.draw_polyline(PackedVector2Array([at + Vector2(-0.5, -0.12) * r, at + Vector2(-0.72, 0.0) * r,
		at + Vector2(-0.76, 0.24) * r]), mane, maxf(3.0, 0.1 * r))   # tail
	Items._ellipse(ci, at + Vector2(-0.04 * r, -0.04 * r), 0.5 * r, 0.24 * r, col)   # body
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.18, -0.16) * r, at + Vector2(0.4, -0.62) * r,
		at + Vector2(0.62, -0.5) * r, at + Vector2(0.44, -0.02) * r]), col)          # neck
	Items._ellipse(ci, at + Vector2(0.6 * r, -0.54 * r), 0.27 * r, 0.16 * r, col, 0.35)   # head
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.4, -0.66) * r, at + Vector2(0.44, -0.9) * r,
		at + Vector2(0.54, -0.68) * r]), col.darkened(0.08))                         # ear
	for i in 4:   # mane down the neck
		ci.draw_circle(at + Vector2(0.36 - 0.06 * i, -0.62 + 0.15 * i) * r, 0.09 * r, mane)
	_saddle(ci, at + Vector2(-0.08 * r, -0.24 * r), r)
	ci.draw_circle(at + Vector2(0.62 * r, -0.6 * r), 0.055 * r, INK)                 # eye
	Things._shine(ci, at + Vector2(-0.1 * r, 0.0), r * 0.45)


static func _saddle(ci: CanvasItem, at: Vector2, r: float) -> void:
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.2, -0.05) * r, at + Vector2(0.2, -0.05) * r,
		at + Vector2(0.18, 0.12) * r, at + Vector2(-0.18, 0.12) * r]), 0.05 * r, Color("df5454"))


## A party balloon: an egg shape, a little knot, and a wavy string.
static func _balloon(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, -0.22 * r)
	var thread := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		thread.append(at + Vector2(0.06 * sin(t * TAU * 1.5), lerpf(0.46, 0.98, t)) * r)
	ci.draw_polyline(thread, Things.STEM, maxf(1.5, 0.04 * r))
	var pts := PackedVector2Array()
	for i in 32:   # an egg: wider at the top, narrower at the bottom
		var a := i * TAU / 32.0
		var rx := 0.56 * r * (1.0 - 0.12 * maxf(0.0, sin(a)))
		pts.append(c + Vector2(cos(a) * rx, sin(a) * 0.62 * r))
	ci.draw_colored_polygon(pts, col)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, 0.58 * r), c + Vector2(0.1 * r, 0.72 * r),
		c + Vector2(-0.1 * r, 0.72 * r)]), col.darkened(0.12))   # knot
	Items._ellipse(ci, c + Vector2(-0.24 * r, -0.26 * r), 0.09 * r, 0.17 * r, Color(1, 1, 1, 0.5), 0.4)   # big shine


## A gold trumpet lying sideways: mouthpiece, three valves, a loop of tube and a wide bell.
static func _trumpet(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.2)
	var w := maxf(3.0, 0.16 * r)
	var y := -0.04 * r
	var loop := PackedVector2Array([at + Vector2(-0.4 * r, y), at + Vector2(-0.4 * r, 0.3 * r),
		at + Vector2(0.24 * r, 0.3 * r), at + Vector2(0.24 * r, y)])   # the loop of tube under the valves
	ci.draw_polyline(loop, dark, w)
	for p in loop:
		ci.draw_circle(p, w / 2.0, dark)
	for i in 3:   # valves
		var x: float = (-0.24 + i * 0.17) * r
		ci.draw_rect(Rect2(at + Vector2(x - 0.06 * r, -0.4 * r), Vector2(0.12 * r, 0.36 * r)), dark)
		ci.draw_circle(at + Vector2(x, -0.43 * r), 0.09 * r, col.lightened(0.2))
	ci.draw_line(at + Vector2(-0.8 * r, y), at + Vector2(0.4 * r, y), col, w)          # main tube
	Items._ellipse(ci, at + Vector2(-0.84 * r, y), 0.05 * r, 0.11 * r, dark)            # mouthpiece
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.3 * r, y - 0.07 * r), at + Vector2(0.88 * r, y - 0.48 * r),
		at + Vector2(0.88 * r, y + 0.48 * r), at + Vector2(0.3 * r, y + 0.07 * r)]), col)   # bell
	Items._ellipse(ci, at + Vector2(0.88 * r, y), 0.1 * r, 0.48 * r, dark)
	Things._shine(ci, at + Vector2(0.62 * r, y - 0.02 * r), r * 0.4)


# ---------------------------------------------------------------- shapes

static func _diamond(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0, -0.92) * r, at + Vector2(0.64, 0) * r,
		at + Vector2(0, 0.92) * r, at + Vector2(-0.64, 0) * r]), 0.1 * r, col)
	Things._shine(ci, at + Vector2(0.05 * r, 0.0), r * 0.7)


static func _oval(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Items._ellipse(ci, at, 0.9 * r, 0.56 * r, col)
	Things._shine(ci, at, r * 0.9)


static func _hexagon(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 6:
		pts.append(at + Vector2.from_angle(i * TAU / 6.0) * 0.9 * r)
	Things._soft_poly(ci, pts, 0.1 * r, col)
	Things._shine(ci, at, r * 0.9)


## A plus: two soft bars across each other.
static func _plus(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var a := 0.86 * r
	var b := 0.28 * r
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-a, -b), at + Vector2(a, -b), at + Vector2(a, b),
		at + Vector2(-a, b)]), 0.1 * r, col)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-b, -a), at + Vector2(b, -a), at + Vector2(b, a),
		at + Vector2(-b, a)]), 0.1 * r, col)
	Things._shine(ci, at + Vector2(0.1 * r, 0.1 * r), r * 0.6)


## An arrow pointing right: a soft bar and a soft triangle head.
static func _arrow(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.86, -0.2) * r, at + Vector2(0.2, -0.2) * r,
		at + Vector2(0.2, 0.2) * r, at + Vector2(-0.86, 0.2) * r]), 0.08 * r, col)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0.0, -0.64) * r, at + Vector2(0.92, 0.0) * r,
		at + Vector2(0.0, 0.64) * r]), 0.1 * r, col)
	Things._shine(ci, at + Vector2(0.2 * r, 0.05 * r), r * 0.6)


## A water drop: a round bottom rising to a point.
static func _drop(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var tip := at + Vector2(0, -0.92 * r)
	var c := at + Vector2(0, 0.24 * r)
	var rad := 0.6 * r
	var off := acos(rad / tip.distance_to(c))   # where the straight sides touch the round bottom
	var pts := PackedVector2Array()
	for i in 25:
		pts.append(c + Vector2.from_angle(lerpf(-PI / 2 + off, 3.0 * PI / 2 - off, i / 24.0)) * rad)
	pts.append(tip)
	ci.draw_colored_polygon(pts, col)
	Things._shine(ci, c, r * 0.75)
