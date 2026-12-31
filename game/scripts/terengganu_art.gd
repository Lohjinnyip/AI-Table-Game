class_name TerengganuArt
extends RefCounted
## Pictures of Terengganu for the Jawi side, so its menu map and its three play spaces share one look (the user,
## 31 Dec 2026: the Jawi games, menu and map "doesnt seem impressive as the 15 worlds"; picked: a Terengganu map for
## the menu, and real places for the games: a wooden house, Pasar Payang, the beach at Batu Buruk).
## Songket bands, coconut palms, painted fishing boats (perahu), rocks, the wau bulan kite, kampung roofs, and the
## three landmark pictures the menu's buttons show.
## Static helpers that draw on any CanvasItem, drawn once into baked scenery or stamps (never every frame). They
## never call draw_set_transform (a caller may have one set): each takes where to draw (`at`), its turn (`rot`) and
## its size (`s`). "Up" (-y) is away from the kid who sees a picture upright; +y is towards them.

const GOLD := Color("e8b84a")
const MAROON := Color("8e3b46")
const WOOD := Color("b98552")
const WOOD_LIGHT := Color("dcb07a")
const WOOD_DARK := Color("8a5a36")
const LEAF := Color("6fa866")
const LEAF_LIGHT := Color("8cc084")
const LEAF_DARK := Color("4f8a55")
const SKY := Color("dcedf2")
const SEA := Color("8fcbd6")
const SAND := Color("f3e3bd")
const GRASS := Color("c4e0a4")
const ROOF := Color("9b4f3c")
const SHADOW := Color(0, 0, 0, 0.08)
const CREAM := Color("fffaf2")
const INK := Color("4a3b33")


## The point `r` from `c` at angle `a`.
static func polar(c: Vector2, r: float, a: float) -> Vector2:
	return c + Vector2.from_angle(a) * r


## A songket band: a ring of `base` cloth round `c` at radius r, w wide, woven with gold teeth (pucuk rebung, bamboo
## shoots) along both edges, n round the ring, and a gold thread at each edge.
static func songket_ring(ci: CanvasItem, c: Vector2, r: float, w: float, base: Color, gold: Color, n: int) -> void:
	var seg := maxi(96, n * 4)
	ci.draw_arc(c, r, 0, TAU, seg, base, w)
	var step := TAU / n
	var h := step * 0.4
	for k in n:
		var a := k * step
		var b := a + step / 2.0
		ci.draw_colored_polygon(PackedVector2Array([polar(c, r + w / 2.0 - 3.0, a - h), polar(c, r + w / 2.0 - 3.0, a + h),
			polar(c, r - w * 0.08, a)]), gold)
		ci.draw_colored_polygon(PackedVector2Array([polar(c, r - w / 2.0 + 3.0, b - h), polar(c, r - w / 2.0 + 3.0, b + h),
			polar(c, r + w * 0.08, b)]), gold)
	ci.draw_arc(c, r + w / 2.0 - 1.5, 0, TAU, seg, gold, 2.0)
	ci.draw_arc(c, r - w / 2.0 + 1.5, 0, TAU, seg, gold, 2.0)


## A straight songket strip in `rect` (under the transform `xf`): `base` cloth with gold teeth along both long edges.
static func songket_strip(ci: CanvasItem, xf: Transform2D, rect: Rect2, base: Color, gold: Color) -> void:
	var p := rect.position
	var e := rect.end
	ci.draw_colored_polygon(xf * PackedVector2Array([p, Vector2(e.x, p.y), e, Vector2(p.x, e.y)]), base)
	var n := maxi(2, int(rect.size.x / maxf(rect.size.y * 0.8, 6.0)))
	var step := rect.size.x / n
	var mid := p.y + rect.size.y / 2.0
	for k in n:
		var x := p.x + k * step
		ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x + step * 0.12, e.y - 2.0), Vector2(x + step * 0.88, e.y - 2.0),
			Vector2(x + step / 2.0, mid + 1.0)]), gold)
		if k < n - 1:
			ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x + step * 0.62, p.y + 2.0),
				Vector2(x + step * 1.38, p.y + 2.0), Vector2(x + step, mid - 1.0)]), gold)
	ci.draw_line(xf * Vector2(p.x, p.y + 1.5), xf * Vector2(e.x, p.y + 1.5), gold, 2.0)
	ci.draw_line(xf * Vector2(p.x, e.y - 1.5), xf * Vector2(e.x, e.y - 1.5), gold, 2.0)


## The part of the circle (centre c, radius r) between y0 and y1 (y0 < y1), filled with `col`: layers of a round
## picture (sky, sea, sand) without drawing outside it.
static func disc_band(ci: CanvasItem, c: Vector2, r: float, y0: float, y1: float, col: Color) -> void:
	var rr := r * 0.9999
	y0 = clampf(y0, -rr, rr)
	y1 = clampf(y1, -rr, rr)
	if y1 - y0 < 0.5:
		return
	var a0 := asin(y0 / r)
	var a1 := asin(y1 / r)
	var pts := PackedVector2Array()
	for i in 13:
		var a := lerpf(a0, a1, i / 12.0)
		pts.append(c + Vector2(r * cos(a), r * sin(a)))
	for i in 13:
		var a := lerpf(a1, a0, i / 12.0)
		pts.append(c + Vector2(-r * cos(a), r * sin(a)))
	ci.draw_colored_polygon(pts, col)


## A lens (a boat's or a leaf's outline) along x: half_len long each way, half_w at its widest.
static func lens(half_len: float, half_w: float, n := 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var t := -1.0 + 2.0 * i / n
		pts.append(Vector2(t * half_len, -half_w * (1.0 - t * t)))
	for i in range(n - 1, 0, -1):
		var t := -1.0 + 2.0 * i / n
		pts.append(Vector2(t * half_len, half_w * (1.0 - t * t)))
	return pts


## A coconut palm seen from above: fronds round its crown, three coconuts, its shadow to one side.
static func palm(ci: CanvasItem, at: Vector2, rot: float, s := 1.0) -> void:
	var fronds := 8
	for shade in [true, false]:
		for k in fronds:
			var a := rot + k * TAU / fronds + 0.22 * sin(k * 2.3)
			var l := (52.0 + 9.0 * sin(k * 1.7)) * s
			var base: Vector2 = at + (Vector2(9, 11) * s if shade else Vector2.ZERO)
			var spine := _frond_spine(base, a, l)
			ci.draw_colored_polygon(_frond(spine, 12.0 * s), SHADOW if shade else (LEAF if k % 2 == 0 else LEAF_LIGHT))
			if not shade:
				ci.draw_polyline(spine, LEAF_DARK, 2.0 * s)
	for j in 3:
		ci.draw_circle(polar(at, 7.0 * s, rot + j * TAU / 3.0 + 0.5), 6.0 * s, Color("8a6a3e"))
	ci.draw_circle(at, 4.5 * s, Color("6b5233"))


static func _frond_spine(base: Vector2, a: float, l: float) -> PackedVector2Array:
	var d := Vector2.from_angle(a)
	var n := d.orthogonal()
	var pts := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		pts.append(base + d * l * t + n * sin(t * PI * 0.5) * l * 0.18)   # it bends a little to one side
	return pts


## A frond round its spine: a leaf with a saw edge (its leaflets), narrow at both ends.
static func _frond(spine: PackedVector2Array, w: float) -> PackedVector2Array:
	var left := PackedVector2Array([spine[0]])
	var right := PackedVector2Array()
	for i in range(1, spine.size() - 1):
		var t := i / float(spine.size() - 1)
		var n := (spine[i + 1] - spine[i - 1]).normalized().orthogonal()
		var half := w * sin(t * PI) * (1.0 - 0.3 * t) * (1.0 if i % 2 == 0 else 0.62)
		left.append(spine[i] + n * half)
		right.append(spine[i] - n * half)
	left.append(spine[spine.size() - 1])
	right.reverse()
	left.append_array(right)
	return left


## A Terengganu fishing boat (perahu) from above: pointed at both ends, a painted band round its edge, its wooden
## inside with two seats, and the carved posts at bow and stern. Along x, about 100 long at s = 1.
static func boat(ci: CanvasItem, at: Vector2, rot: float, s: float, body: Color, band: Color) -> void:
	var xf := Transform2D(rot, Vector2(s, s), 0.0, at)
	ci.draw_colored_polygon(xf * _moved(lens(48.0, 15.0), Vector2(4, 7)), SHADOW)
	ci.draw_colored_polygon(xf * lens(48.0, 15.0), body)
	ci.draw_colored_polygon(xf * lens(43.0, 11.5), band)
	ci.draw_colored_polygon(xf * lens(38.0, 8.0), Color("c99a64"))
	for x in [-14.0, 12.0]:
		ci.draw_line(xf * Vector2(x, -7.5), xf * Vector2(x, 7.5), WOOD_DARK, 3.0 * s)
	for side in [-1.0, 1.0]:   # the carved posts (bangau) at the ends
		ci.draw_circle(xf * Vector2(side * 47.0, 0), 5.0 * s, band)
		ci.draw_circle(xf * Vector2(side * 47.0, 0), 2.5 * s, body)
	ci.draw_line(xf * Vector2(-4, -11), xf * Vector2(-4, 11), Color(1, 1, 1, 0.35), 2.0 * s)


static func _moved(pts: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + by)
	return out


## A few rounded grey rocks together (Batu Buruk: "the rough rocks").
static func rocks(ci: CanvasItem, at: Vector2, s: float, seed_i: int) -> void:
	for pass_ in 2:
		for j in 4:
			var o := Vector2.ZERO if j == 0 else Vector2(cos(seed_i * 1.7 + j * 2.1), sin(seed_i * 2.3 + j * 1.9)) * 15.0 * s
			var r := (17.0 - j * 3.0) * s
			if pass_ == 0:
				ci.draw_circle(at + o + Vector2(3, 5) * s, r, SHADOW)
			else:
				ci.draw_circle(at + o, r, Color("aaa49b"))
				ci.draw_circle(at + o + Vector2(-r * 0.25, -r * 0.3), r * 0.55, Color("bdb7ae"))
				ci.draw_circle(at + o + Vector2(-r * 0.35, -r * 0.4), r * 0.2, Color(1, 1, 1, 0.35))


## A wau bulan, the moon kite of the east coast, from the front: a round head, wide wings, a crescent-moon tail,
## painted `body` with `trim` patterns and gold edges. About 150 wide at s = 1.
static func wau(ci: CanvasItem, at: Vector2, rot: float, s: float, body: Color, trim: Color) -> void:
	var xf := Transform2D(rot, Vector2(s, s), 0.0, at)
	var tail := PackedVector2Array()
	for i in 15:
		tail.append(Vector2(0, 14) + Vector2.from_angle(PI * 0.06 + i * PI * 0.88 / 14.0) * 44.0)
	for i in 15:
		tail.append(Vector2(0, 4) + Vector2.from_angle(PI * 0.94 - i * PI * 0.88 / 14.0) * 40.0)
	var wings := PackedVector2Array([Vector2(-74, -10), Vector2(-46, -28), Vector2(0, -20), Vector2(46, -28), Vector2(74, -10),
		Vector2(48, 8), Vector2(0, 2), Vector2(-48, 8)])
	var inner := PackedVector2Array([Vector2(-58, -10), Vector2(-42, -20), Vector2(0, -12), Vector2(42, -20), Vector2(58, -10),
		Vector2(40, 0), Vector2(0, -4), Vector2(-40, 0)])
	ci.draw_colored_polygon(xf * _moved(wings, Vector2(5, 8)), SHADOW)
	ci.draw_colored_polygon(xf * tail, body)
	ci.draw_colored_polygon(xf * wings, body)
	ci.draw_colored_polygon(xf * inner, trim)
	var edge := wings.duplicate()
	edge.append(wings[0])
	ci.draw_polyline(xf * edge, GOLD, 2.5 * s)
	for x in [-30.0, 30.0]:
		ci.draw_circle(xf * Vector2(x, -10), 5.0 * s, CREAM)
		ci.draw_circle(xf * Vector2(x, -10), 2.5 * s, body)
	ci.draw_line(xf * Vector2(0, -52), xf * Vector2(0, 56), Color("8d7a66"), 3.0 * s)   # the spine
	ci.draw_circle(xf * Vector2(0, -36), 14.0 * s, body)   # the head
	ci.draw_circle(xf * Vector2(0, -36), 8.0 * s, trim)
	ci.draw_circle(xf * Vector2(0, -36), 3.5 * s, GOLD)
	var bow := PackedVector2Array()   # the hummer bow over the head
	for i in 11:
		bow.append(Vector2(-34 + i * 6.8, -54 + 7.0 * sin(i / 10.0 * PI)))
	ci.draw_polyline(xf * bow, Color("8d7a66"), 2.0 * s)


## A kampung house seen from above: two roof slopes (one lit, one in shade), the ridge with a finial at each end,
## and carved boards at the gable ends. Along x, about 80 long at s = 1.
static func house_roof(ci: CanvasItem, at: Vector2, rot: float, s: float, roof: Color) -> void:
	var xf := Transform2D(rot, Vector2(s, s), 0.0, at)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-34, -18), Vector2(42, -18), Vector2(42, 30), Vector2(-34, 30)]),
		SHADOW)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-40, -24), Vector2(40, -24), Vector2(36, 0), Vector2(-36, 0)]),
		roof.lightened(0.12))
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-36, 0), Vector2(36, 0), Vector2(40, 24), Vector2(-40, 24)]),
		roof.darkened(0.08))
	for x in [-24.0, -12.0, 0.0, 12.0, 24.0]:   # roof tiles
		ci.draw_line(xf * Vector2(x, -22), xf * Vector2(x, 22), Color(1, 1, 1, 0.12), 2.0 * s)
	ci.draw_line(xf * Vector2(-38, 0), xf * Vector2(38, 0), roof.darkened(0.3), 3.0 * s)
	for side in [-1.0, 1.0]:
		ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(side * 40, -24), Vector2(side * 36, 0), Vector2(side * 40, 24),
			Vector2(side * 44, 0)]), WOOD_LIGHT)
		ci.draw_circle(xf * Vector2(side * 44, 0), 3.5 * s, GOLD)


## A round tree from above: a clump of leafy circles with a shadow.
static func tree(ci: CanvasItem, at: Vector2, s: float, col := LEAF) -> void:
	ci.draw_circle(at + Vector2(6, 8) * s, 24.0 * s, SHADOW)
	for b in [Vector3(-10, 4, 16), Vector3(10, 6, 15), Vector3(0, -8, 17), Vector3(2, 4, 18)]:
		ci.draw_circle(at + Vector2(b.x, b.y) * s, b.z * s, col)
	ci.draw_circle(at + Vector2(-5, -8) * s, 8.0 * s, col.lightened(0.15))


## A paddy field from above: a rounded green plot with rows of rice, `w` by `h`, along x.
static func paddy(ci: CanvasItem, at: Vector2, rot: float, w: float, h: float, col: Color) -> void:
	var xf := Transform2D(rot, Vector2.ONE, 0.0, at)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-w / 2, -h / 2), Vector2(w / 2, -h / 2), Vector2(w / 2, h / 2),
		Vector2(-w / 2, h / 2)]), Color("b9d78f").darkened(0.06))
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-w / 2 + 4, -h / 2 + 4), Vector2(w / 2 - 4, -h / 2 + 4),
		Vector2(w / 2 - 4, h / 2 - 4), Vector2(-w / 2 + 4, h / 2 - 4)]), col)
	var y := -h / 2.0 + 10.0
	while y < h / 2.0 - 6.0:
		ci.draw_line(xf * Vector2(-w / 2 + 8, y), xf * Vector2(w / 2 - 8, y), col.darkened(0.12), 2.0)
		y += 9.0


# ---------------------------------------------------------------- the menu's three landmarks
# Each fills a circle of radius r round (0, 0), seen from the front, upright for the kid below it.

## Huruf Jawi: a Terengganu wooden house on stilts, its carved gable (tebar layar) and curled eave boards facing us,
## in a kampung garden, with a letter tile on the grass.
static func house_front(ci: CanvasItem, r: float) -> void:
	var k := r / 80.0
	var xf := Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO)
	disc_band(ci, Vector2.ZERO, r, -r, 34.0 * k, SKY)
	disc_band(ci, Vector2.ZERO, r, 34.0 * k, r, GRASS)
	ci.draw_circle(xf * Vector2(46, -48), 11.0 * k, Color("f7d46b"))   # the sun
	tree(ci, xf * Vector2(-62, 18), 0.8 * k, LEAF)
	tree(ci, xf * Vector2(64, 14), 0.75 * k, LEAF_LIGHT)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-50, 50), Vector2(50, 50), Vector2(44, 56), Vector2(-44, 56)]),
		SHADOW)
	for x in [-40.0, -16.0, 16.0, 40.0]:   # the stilts
		ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x - 3, 18), Vector2(x + 3, 18), Vector2(x + 3, 52),
			Vector2(x - 3, 52)]), WOOD_DARK)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-50, 14), Vector2(50, 14), Vector2(50, 21), Vector2(-50, 21)]),
		WOOD_DARK)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-44, -14), Vector2(44, -14), Vector2(44, 14), Vector2(-44, 14)]),
		WOOD)
	for x in range(-40, 44, 8):   # wall planks
		ci.draw_line(xf * Vector2(x, -12), xf * Vector2(x, 13), WOOD.darkened(0.12), 1.5 * k)
	for x in [-30.0, 30.0]:   # windows with their shutters open
		ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x - 7, -8), Vector2(x + 7, -8), Vector2(x + 7, 8),
			Vector2(x - 7, 8)]), Color("5a3e2b"))
		for sd in [-1.0, 1.0]:
			ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x + sd * 7, -8), Vector2(x + sd * 13, -6), Vector2(x + sd * 13, 10),
				Vector2(x + sd * 7, 8)]), WOOD_LIGHT)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-7, -9), Vector2(7, -9), Vector2(7, 14), Vector2(-7, 14)]),
		Color("6b4a33"))   # the door
	for j in 3:   # the steps up to it
		ci.draw_line(xf * Vector2(-9 - j * 2, 25 + j * 9), xf * Vector2(9 + j * 2, 25 + j * 9), WOOD_DARK, 3.0 * k)
	ci.draw_line(xf * Vector2(-10, 21), xf * Vector2(-15, 50), WOOD_DARK, 2.5 * k)
	ci.draw_line(xf * Vector2(10, 21), xf * Vector2(15, 50), WOOD_DARK, 2.5 * k)
	# The roof: the carved gable (tebar layar, a sunburst of slats) under curled eave boards (pemeleh), finials on top.
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-46, -13), Vector2(0, -58), Vector2(46, -13)]), WOOD_LIGHT)
	for j in 7:
		var t := (j + 1) / 8.0
		ci.draw_line(xf * Vector2(0, -15), xf * Vector2(lerpf(-40, 40, t), -15 - 40 * (1.0 - absf(t - 0.5) * 2.0) - 4),
			WOOD.darkened(0.05), 1.5 * k)
	ci.draw_circle(xf * Vector2(0, -15), 5.0 * k, WOOD_DARK)
	for sd in [-1.0, 1.0]:
		ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(0, -64), Vector2(sd * 58, -10), Vector2(sd * 52, -8),
			Vector2(0, -55)]), ROOF)
		ci.draw_circle(xf * Vector2(sd * 58, -14), 4.5 * k, ROOF)   # the curled ends (sulur bayung)
		ci.draw_circle(xf * Vector2(sd * 58, -14), 2.0 * k, GOLD)
	ci.draw_line(xf * Vector2(0, -64), xf * Vector2(0, -74), GOLD, 3.0 * k)
	ci.draw_circle(xf * Vector2(0, -75), 3.5 * k, GOLD)
	# A letter tile resting on the grass.
	var tile := Transform2D(-0.18, Vector2(k, k), 0.0, xf * Vector2(42, 52))
	ci.draw_colored_polygon(tile * PackedVector2Array([Vector2(-14, -14), Vector2(16, -12), Vector2(16, 18), Vector2(-14, 16)]),
		SHADOW)
	ci.draw_colored_polygon(tile * PackedVector2Array([Vector2(-15, -15), Vector2(15, -15), Vector2(15, 15), Vector2(-15, 15)]),
		CREAM)
	ci.draw_polyline(tile * PackedVector2Array([Vector2(-15, -15), Vector2(15, -15), Vector2(15, 15), Vector2(-15, 15),
		Vector2(-15, -15)]), Color("2f8f7a"), 2.5 * k)
	var at := tile * Vector2(0, -2)
	StartPick._centred(ci, "ب", at, int(22 * k), Color("2f6f60"))


## Pasar Payang: the market hall with its tiered roofs and a sign, striped stalls in front heaped with fruit.
static func market_front(ci: CanvasItem, r: float) -> void:
	var k := r / 80.0
	var xf := Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO)
	disc_band(ci, Vector2.ZERO, r, -r, 20.0 * k, SKY)
	disc_band(ci, Vector2.ZERO, r, 20.0 * k, r, Color("efe2c8"))
	for x in [-60.0, -30.0, 0.0, 30.0, 60.0]:   # floor tiles
		ci.draw_line(xf * Vector2(x, 22), xf * Vector2(x * 1.4, 80), Color("e0cfae"), 1.5 * k)
	tree(ci, xf * Vector2(-66, 8), 0.7 * k, LEAF)
	palm_side(ci, xf * Vector2(68, 24), 0.55 * k)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-56, -22), Vector2(56, -22), Vector2(56, 24), Vector2(-56, 24)]),
		Color("f2c45a"))   # the hall
	for x in [-40.0, -14.0, 14.0, 40.0]:   # its arches
		var arch := PackedVector2Array()
		for j in 9:
			arch.append(Vector2(x, -2) + Vector2.from_angle(PI + j * PI / 8.0) * 8.0)
		arch.append(Vector2(x + 8, 22))
		arch.append(Vector2(x - 8, 22))
		ci.draw_colored_polygon(xf * arch, Color("c98f4a"))
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-68, -20), Vector2(68, -20), Vector2(52, -38), Vector2(-52, -38)]),
		Color("c8553d"))   # the lower roof
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-36, -36), Vector2(36, -36), Vector2(24, -56), Vector2(-24, -56)]),
		Color("b0442f"))   # the upper roof
	for x in [-44.0, -22.0, 0.0, 22.0, 44.0]:
		ci.draw_line(xf * Vector2(x, -22), xf * Vector2(x * 0.78, -36), Color(1, 1, 1, 0.15), 1.5 * k)
	ci.draw_line(xf * Vector2(0, -56), xf * Vector2(0, -66), GOLD, 3.0 * k)
	ci.draw_circle(xf * Vector2(0, -67), 3.5 * k, GOLD)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-30, -34), Vector2(30, -34), Vector2(30, -22), Vector2(-30, -22)]),
		CREAM)   # the sign
	StartPick._centred(ci, "ڤاسر", xf * Vector2(0, -28), int(12 * k), Color("8e3b46"))
	var awn := [Color("e58f6a"), Color("2f8f7a"), Color("df5454")]
	for j in 3:   # three stalls in front
		var x := -40.0 + j * 40.0
		var a: Color = awn[j]
		for st in 4:
			ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x - 18 + st * 9, 12), Vector2(x - 9 + st * 9, 12),
				Vector2(x - 9 + st * 9, 22), Vector2(x - 18 + st * 9, 22)]), a if st % 2 == 0 else CREAM)
		for st in 4:
			ci.draw_circle(xf * Vector2(x - 13.5 + st * 9, 22), 4.5 * k, a if st % 2 == 0 else CREAM)
		ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(x - 17, 36), Vector2(x + 17, 36), Vector2(x + 17, 42),
			Vector2(x - 17, 42)]), WOOD)
		var heap: Color = [Color("f2a649"), Color("f7d46b"), Color("8cc084")][j]
		for b in [Vector2(-9, 31), Vector2(0, 30), Vector2(9, 31), Vector2(-4.5, 25), Vector2(4.5, 25)]:
			ci.draw_circle(xf * (Vector2(x, 0) + b), 5.0 * k, heap)
			ci.draw_circle(xf * (Vector2(x, 0) + b + Vector2(-1.5, -1.5)), 1.6 * k, Color(1, 1, 1, 0.45))
	ci.draw_line(xf * Vector2(-62, 48), xf * Vector2(62, 48), SHADOW, 3.0 * k)


## Pantai Batu Buruk: sky, the sea with a painted fishing boat, a leaning palm, rocks, a wau bulan in the sky and a
## word board stuck in the sand.
static func beach_front(ci: CanvasItem, r: float) -> void:
	var k := r / 80.0
	var xf := Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO)
	disc_band(ci, Vector2.ZERO, r, -r, -12.0 * k, SKY)
	disc_band(ci, Vector2.ZERO, r, -12.0 * k, 16.0 * k, SEA)
	disc_band(ci, Vector2.ZERO, r, 16.0 * k, r, SAND)
	disc_band(ci, Vector2.ZERO, r, 16.0 * k, 22.0 * k, SAND.darkened(0.07))
	ci.draw_circle(xf * Vector2(-40, -44), 10.0 * k, Color("f7d46b"))
	for w in [Vector2(-50, -4), Vector2(-10, 6), Vector2(40, -2)]:
		ci.draw_arc(xf * w, 6.0 * k, PI * 1.15, PI * 1.85, 8, Color(1, 1, 1, 0.7), 2.0 * k)
	var foam := PackedVector2Array()
	for j in 17:
		var x := -80.0 + j * 10.0
		foam.append(Vector2(x, 16.0 + 2.0 * sin(j * 1.3)))
	var inside := PackedVector2Array()
	for p in foam:
		if p.length() < 78.0:
			inside.append(xf * p)
	if inside.size() > 1:
		ci.draw_polyline(inside, Color(1, 1, 1, 0.9), 3.0 * k)
	# The boat, from the side: a deep hull painted in stripes, its tall curled bow.
	var hull := PackedVector2Array([Vector2(-30, -4), Vector2(28, -4), Vector2(20, 7), Vector2(-24, 7)])
	ci.draw_colored_polygon(xf * hull, Color("2f8f7a"))
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-29, -4), Vector2(27, -4), Vector2(25, -1), Vector2(-27, -1)]),
		Color("f7d46b"))
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-26, 1), Vector2(23, 1), Vector2(22, 3), Vector2(-25, 3)]),
		Color("df5454"))
	ci.draw_line(xf * Vector2(28, -4), xf * Vector2(34, -18), Color("df5454"), 3.5 * k)
	ci.draw_circle(xf * Vector2(34, -19), 3.0 * k, Color("f7d46b"))
	ci.draw_line(xf * Vector2(-30, -4), xf * Vector2(-34, -13), Color("df5454"), 3.0 * k)
	ci.draw_line(xf * Vector2(-2, -4), xf * Vector2(-2, -26), WOOD_DARK, 2.0 * k)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(0, -26), Vector2(16, -8), Vector2(0, -8)]), CREAM)
	palm_side(ci, xf * Vector2(-54, 34), 0.75 * k)
	rocks(ci, xf * Vector2(56, 24), 0.55 * k, 2)
	wau(ci, xf * Vector2(34, -46), 0.18, 0.24 * k, Color("df5454"), Color("f7d46b"))
	ci.draw_line(xf * Vector2(34, -33), xf * Vector2(10, 40), Color(0.42, 0.35, 0.31, 0.5), 1.2 * k)
	# The word board stuck in the sand, its two boxes read right to left.
	ci.draw_line(xf * Vector2(12, 48), xf * Vector2(12, 64), WOOD_DARK, 3.0 * k)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-8, 30), Vector2(34, 30), Vector2(34, 50), Vector2(-8, 50)]), WOOD)
	ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-5, 33), Vector2(31, 33), Vector2(31, 47), Vector2(-5, 47)]), CREAM)
	StartPick._centred(ci, "بولا", xf * Vector2(13, 39), int(12 * k), Color("2f6f60"))


## A coconut palm seen from the side, leaning a little: a curved trunk and drooping fronds. Its foot at `at`.
static func palm_side(ci: CanvasItem, at: Vector2, s: float) -> void:
	var trunk := PackedVector2Array()
	for j in 9:
		var t := j / 8.0
		trunk.append(at + Vector2(14.0 * t * t, -78.0 * t) * s)
	ci.draw_polyline(trunk, Color("9c7a52"), 6.0 * s)
	for j in range(1, 8):
		ci.draw_line(trunk[j] + Vector2(-3, 0) * s, trunk[j] + Vector2(3, 0) * s, Color("80613e"), 1.5 * s)
	var top := trunk[8]
	for f in 6:
		var a := -PI / 2.0 + (f - 2.5) * 0.62
		var spine := PackedVector2Array()
		for j in 7:
			var t := j / 6.0
			spine.append(top + (Vector2.from_angle(a) * 38.0 * t + Vector2(0, 26.0 * t * t)) * s)
		ci.draw_colored_polygon(_frond(spine, 8.0 * s), LEAF if f % 2 == 0 else LEAF_LIGHT)
		ci.draw_polyline(spine, LEAF_DARK, 1.5 * s)
	for c in [Vector2(-4, 4), Vector2(4, 5), Vector2(0, 8)]:
		ci.draw_circle(top + c * s, 4.0 * s, Color("8a6a3e"))
