class_name ThingsMoreB
extends RefCounted
## Six more kinds for each of the pets, sea and farm sets, so a game played three times shows different things on
## the same theme (the user, 23 Dec 2026). Same format and style as Things: KINDS entries are merged into
## Things.KINDS, and Things.draw hands these kinds to draw_kind(). Each piece fits in a circle of radius r round
## `at`; nothing here is random, so nothing jitters.

const INK := Color("4a3b33")
const CREAM := Color("fffaf2")
const PINK := Color("f2b7a8")
const BEAK := Color("eeb050")

## The KINDS entries for these pieces (set, colour, size, clues) live in Things.KINDS, with all the others.


## Draws `kind` if it is one of these; false if not. `r` is already scaled by the item's size.
static func draw_kind(ci: CanvasItem, kind: String, at: Vector2, r: float, col: Color) -> bool:
	match kind:
		"hamster": _hamster(ci, at, r, col)
		"parrot": _parrot(ci, at, r, col)
		"mouse": _mouse(ci, at, r, col)
		"lizard": _lizard(ci, at, r, col)
		"frog": _frog(ci, at, r, col)
		"hedgehog": _hedgehog(ci, at, r, col)
		"seahorse": _seahorse(ci, at, r, col)
		"shell": _shell(ci, at, r, col)
		"dolphin": _dolphin(ci, at, r, col)
		"shrimp": _shrimp(ci, at, r, col)
		"pufferfish": _pufferfish(ci, at, r, col)
		"stingray": _stingray(ci, at, r, col)
		"goat": _goat(ci, at, r, col)
		"goose": _goose(ci, at, r, col)
		"donkey": _donkey(ci, at, r, col)
		"turkey": _turkey(ci, at, r, col)
		"rooster": _rooster(ci, at, r, col)
		"llama": _llama(ci, at, r, col)
		_: return false
	return true


static func _w(r: float, k: float, low := 2.0) -> float:
	return maxf(low, k * r)


# ---------------------------------------------------------------- pets

## Front view, one round chubby blob with stuffed cheeks and a seed in its paws.
static func _hamster(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var light := col.lightened(0.5)
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.4 * s, -0.5) * r, 0.17 * r, col.darkened(0.05))      # small round ears
		ci.draw_circle(at + Vector2(0.4 * s, -0.5) * r, 0.09 * r, PINK)
		Items._ellipse(ci, at + Vector2(0.28 * s, 0.74) * r, 0.14 * r, 0.07 * r, PINK)      # feet
	Items._ellipse(ci, at + Vector2(0, 0.08) * r, 0.72 * r, 0.66 * r, col)                 # body and head in one
	Items._ellipse(ci, at + Vector2(0, 0.34) * r, 0.44 * r, 0.36 * r, light)               # belly
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.4 * s, 0.0) * r, 0.2 * r, 0.17 * r, light)       # stuffed cheeks
	Items._ellipse(ci, at + Vector2(0, 0.28) * r, 0.08 * r, 0.11 * r, Color("d9a066"))     # a seed
	for s in [-1.0, 1.0]:
		ci.draw_circle(at + Vector2(0.11 * s, 0.24) * r, 0.075 * r, col.darkened(0.08))   # paws holding it
	Things._eyes(ci, at + Vector2(0, -0.2) * r, 0.2 * r, 0.065 * r)
	ci.draw_circle(at + Vector2(0, -0.06) * r, 0.05 * r, Color("e27d8c"))                  # nose
	Things._shine(ci, at + Vector2(0, -0.05) * r, r * 0.7)


## Side view on a perch: red, a blue and yellow wing, a long blue tail and a curved beak.
static func _parrot(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var blue := Color("6f8fc4")
	var yellow := Color("f5c242")
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.16, 0.3) * r, at + Vector2(0.06, 0.3) * r,
		at + Vector2(-0.12, 0.94) * r, at + Vector2(-0.34, 0.88) * r]), 0.05 * r, blue)    # long tail
	ci.draw_line(at + Vector2(-0.62, 0.6) * r, at + Vector2(0.62, 0.6) * r, Color("9c7b62"), _w(r, 0.1, 3.0))   # perch
	Items._ellipse(ci, at + Vector2(0, 0.08) * r, 0.36 * r, 0.48 * r, col, 0.15)           # body
	Items._ellipse(ci, at + Vector2(-0.14, 0.16) * r, 0.2 * r, 0.36 * r, blue, 0.2)        # wing
	Items._ellipse(ci, at + Vector2(-0.1, -0.06) * r, 0.17 * r, 0.12 * r, yellow, 0.2)
	for x in [-0.04, 0.14]:                                                                  # toes round the perch
		ci.draw_circle(at + Vector2(x, 0.56) * r, 0.07 * r, INK.lerp(col, 0.35))
	ci.draw_circle(at + Vector2(0.08, -0.46) * r, 0.3 * r, col)                            # head
	ci.draw_circle(at + Vector2(0.18, -0.5) * r, 0.12 * r, CREAM)                          # pale eye patch
	ci.draw_circle(at + Vector2(0.2, -0.5) * r, 0.055 * r, INK)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0.32, -0.56) * r, at + Vector2(0.58, -0.46) * r,
		at + Vector2(0.52, -0.22) * r, at + Vector2(0.34, -0.3) * r]), 0.04 * r, Color("efe3c8"))   # hooked beak
	Things._shine(ci, at + Vector2(0.08, -0.46) * r, r * 0.45)


## Side view: big round ears, a pointed nose and a long curly pink tail (the hamster has none).
static func _mouse(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var tail := PackedVector2Array()
	for i in 12:
		var t := i / 11.0
		tail.append(at + Vector2(-0.38 - 0.46 * t, 0.42 - 0.5 * t + 0.16 * sin(t * 5.5)) * r)
	ci.draw_polyline(tail, Color("e8a0a8"), _w(r, 0.06))
	for x in [-0.24, 0.16]:
		Items._ellipse(ci, at + Vector2(x, 0.64) * r, 0.11 * r, 0.06 * r, PINK)             # feet
	ci.draw_circle(at + Vector2(-0.02, -0.3) * r, 0.24 * r, col.darkened(0.1))              # far ear
	Items._ellipse(ci, at + Vector2(-0.1, 0.32) * r, 0.48 * r, 0.34 * r, col)              # body
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0.12, -0.12) * r, at + Vector2(0.76, 0.18) * r,
		at + Vector2(0.14, 0.4) * r]), 0.1 * r, col)                                         # pointed head
	ci.draw_circle(at + Vector2(0.2, -0.34) * r, 0.27 * r, col)                             # near ear, big and round
	ci.draw_circle(at + Vector2(0.2, -0.34) * r, 0.17 * r, PINK)
	ci.draw_circle(at + Vector2(0.72, 0.18) * r, 0.065 * r, Color("e27d8c"))                # nose
	ci.draw_circle(at + Vector2(0.4, 0.06) * r, 0.055 * r, INK)
	for k in [-1.0, 1.0]:
		ci.draw_line(at + Vector2(0.62, 0.22) * r, at + Vector2(0.88, 0.2 + 0.1 * k) * r, Color(INK, 0.45), maxf(1.5, 0.025 * r))
	Things._shine(ci, at + Vector2(-0.1, 0.3) * r, r * 0.45)


## Seen from above: a wiggly S body, four splayed legs, a long tapering tail and light spots.
static func _lizard(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var leg := col.darkened(0.12)
	var spine := PackedVector2Array()
	var rad := PackedFloat32Array()
	for i in 25:
		var t := i / 24.0
		spine.append(at + Vector2(0.2 * sin(t * 5.2 - 0.4), -0.6 + 1.44 * t) * r)
		rad.append((0.17 if t < 0.5 else lerpf(0.17, 0.035, (t - 0.5) / 0.5)) * r)
	for k in [5, 12]:                                                                       # legs, from two points
		var p: Vector2 = spine[k]
		for s in [-1.0, 1.0]:
			var knee := p + Vector2(0.3 * s, -0.04) * r
			var foot := knee + Vector2(0.1 * s, (0.16 if k == 12 else -0.16)) * r
			ci.draw_line(p, knee, leg, _w(r, 0.08, 3.0))
			ci.draw_line(knee, foot, leg, _w(r, 0.08, 3.0))
			for a in [-0.6, 0.0, 0.6]:                                                       # toes
				ci.draw_circle(foot + Vector2.from_angle((PI / 2 if k == 12 else -PI / 2) + a * s) * 0.06 * r, 0.035 * r, leg)
	for i in range(24, -1, -1):
		ci.draw_circle(spine[i], rad[i], col)
	Items._ellipse(ci, spine[0] + Vector2(0, -0.06) * r, 0.2 * r, 0.24 * r, col)          # head
	for k in [6, 9, 12]:
		ci.draw_circle(spine[k], 0.06 * r, col.lightened(0.35))                             # spots down the back
	Things._eyes(ci, spine[0] + Vector2(0, -0.12) * r, 0.11 * r, 0.05 * r)
	Things._shine(ci, spine[6], r * 0.4)


## Front view, sitting: wide body, eyes on bumps at the top, a big smile.
static func _frog(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.15)
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.48 * s, 0.5) * r, 0.26 * r, 0.2 * r, dark)        # folded back legs
		Items._ellipse(ci, at + Vector2(0.6 * s, 0.76) * r, 0.2 * r, 0.08 * r, dark)        # feet
		ci.draw_circle(at + Vector2(0.3 * s, -0.32) * r, 0.23 * r, col)                     # eye bumps
	Items._ellipse(ci, at + Vector2(0, 0.18) * r, 0.62 * r, 0.48 * r, col)                 # body
	Items._ellipse(ci, at + Vector2(0, 0.4) * r, 0.34 * r, 0.24 * r, col.lightened(0.4))   # belly
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.2 * s, 0.66) * r, 0.11 * r, 0.07 * r, dark)      # hands
		ci.draw_circle(at + Vector2(0.3 * s, -0.34) * r, 0.13 * r, CREAM)
		ci.draw_circle(at + Vector2(0.3 * s, -0.33) * r, 0.07 * r, INK)
		ci.draw_circle(at + Vector2(0.4 * s, 0.08) * r, 0.07 * r, Color("e27d8c", 0.45))   # cheeks
	ci.draw_arc(at + Vector2(0, -0.08) * r, 0.3 * r, 0.45, PI - 0.45, 14, INK.lerp(col, 0.3), _w(r, 0.05))   # smile
	Things._shine(ci, at + Vector2(0, 0.1) * r, r * 0.65)


## Side view: a dome of brown spikes, a cream face with a pointy nose.
static func _hedgehog(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(-0.12, 0.3) * r
	var face := Color("f0dcc0")
	for x in [-0.36, 0.12]:
		Items._ellipse(ci, at + Vector2(x, 0.72) * r, 0.1 * r, 0.07 * r, INK.lerp(col, 0.4))   # feet
	var spikes := PackedVector2Array()
	var n := 15
	for i in n:
		var a := lerpf(PI - 0.05, TAU - 0.55, i / float(n - 1))
		spikes.append(c + Vector2.from_angle(a) * (0.78 if i % 2 == 0 else 0.56) * r)
	spikes.append(c + Vector2(0.3, 0.38) * r)
	spikes.append(c + Vector2(-0.7, 0.38) * r)
	ci.draw_colored_polygon(spikes, col.darkened(0.15))
	Items._ellipse(ci, c + Vector2(0, 0.06) * r, 0.62 * r, 0.42 * r, col)                 # body under the spikes
	for p in [Vector2(-0.3, -0.1), Vector2(0.0, -0.22), Vector2(-0.4, 0.14), Vector2(-0.1, 0.06)]:
		ci.draw_line(c + p * r, c + (p + Vector2(-0.06, -0.12)) * r, col.lightened(0.25), _w(r, 0.04))   # spike marks
	Items._ellipse(ci, at + Vector2(0.4, 0.36) * r, 0.3 * r, 0.26 * r, face, 0.2)         # face
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0.56, 0.24) * r, at + Vector2(0.86, 0.42) * r,
		at + Vector2(0.56, 0.52) * r]), 0.05 * r, face)                                      # pointy nose
	ci.draw_circle(at + Vector2(0.84, 0.42) * r, 0.06 * r, INK)
	ci.draw_circle(at + Vector2(0.48, 0.28) * r, 0.055 * r, INK)
	ci.draw_circle(at + Vector2(0.42, 0.46) * r, 0.06 * r, Color("e27d8c", 0.45))
	Things._shine(ci, c, r * 0.55)


# ---------------------------------------------------------------- sea animals

## Side view: a curved S body with a long snout, a fin on its back and a curly tail.
static func _seahorse(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.15)
	Items._ellipse(ci, at + Vector2(-0.3, 0.02) * r, 0.14 * r, 0.24 * r, col.lightened(0.35), -0.2)   # back fin
	var tail := PackedVector2Array([at + Vector2(0.0, 0.42) * r, at + Vector2(-0.1, 0.6) * r, at + Vector2(-0.08, 0.78) * r,
		at + Vector2(0.06, 0.86) * r, at + Vector2(0.18, 0.78) * r, at + Vector2(0.14, 0.66) * r, at + Vector2(0.04, 0.68) * r])
	ci.draw_polyline(tail, col, _w(r, 0.12, 3.0))
	for p in tail:
		ci.draw_circle(p, 0.06 * r, col)
	for p in [Vector2(-0.22, -0.4), Vector2(-0.26, -0.16), Vector2(-0.22, 0.1), Vector2(-0.14, 0.32)]:
		ci.draw_circle(at + p * r, 0.08 * r, dark)                                          # bumps down the back
	ci.draw_line(at + Vector2(0.18, -0.5) * r, at + Vector2(0.56, -0.42) * r, col, _w(r, 0.15, 3.0))   # snout
	ci.draw_circle(at + Vector2(0.56, -0.42) * r, 0.075 * r, col)
	for p in [[Vector2(0.02, -0.56), 0.24], [Vector2(-0.04, -0.3), 0.2], [Vector2(0.04, -0.05), 0.27],
			[Vector2(0.06, 0.2), 0.25], [Vector2(0.0, 0.4), 0.16]]:
		ci.draw_circle(at + (p[0] as Vector2) * r, (p[1] as float) * r, col)                # head, neck, chest, belly
	for y in [-0.1, 0.04, 0.18]:                                                             # belly ridges
		ci.draw_line(at + Vector2(0.1, y) * r, at + Vector2(0.28, y + 0.02) * r, col.lightened(0.35), _w(r, 0.04))
	for x in [-0.08, 0.04, 0.16]:
		ci.draw_circle(at + Vector2(x, -0.8) * r, 0.065 * r, dark)                          # little crown
	ci.draw_circle(at + Vector2(0.1, -0.6) * r, 0.055 * r, INK)
	Things._shine(ci, at + Vector2(0.02, -0.1) * r, r * 0.45)


## A scallop shell: a fan with ridges and a bumpy edge.
static func _shell(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0, 0.55) * r
	var a0 := -PI + 0.75
	var a1 := -0.75
	var fan := PackedVector2Array([c])
	for i in 17:
		fan.append(c + Vector2.from_angle(lerpf(a0, a1, i / 16.0)) * 1.1 * r)
	ci.draw_colored_polygon(fan, col)
	for i in 7:                                                                              # bumpy edge
		ci.draw_circle(c + Vector2.from_angle(lerpf(a0 + 0.08, a1 - 0.08, i / 6.0)) * 1.04 * r, 0.13 * r, col)
	for i in 6:                                                                              # ridges
		var a := lerpf(a0 + 0.17, a1 - 0.17, i / 5.0)
		ci.draw_line(c + Vector2.from_angle(a) * 0.2 * r, c + Vector2.from_angle(a) * 1.0 * r, col.darkened(0.14), _w(r, 0.05))
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.26, 0.46) * r, at + Vector2(0.26, 0.46) * r,
		at + Vector2(0.2, 0.72) * r, at + Vector2(-0.2, 0.72) * r]), 0.05 * r, col.darkened(0.06))   # the hinge
	Things._shine(ci, at + Vector2(0, -0.05) * r, r * 0.6)


## Side view, leaping: an arched body with a beak, a fin on top, tail flukes and a smile.
static func _dolphin(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.12)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.16, -0.12) * r, at + Vector2(-0.2, -0.46) * r,
		at + Vector2(0.1, -0.2) * r]), 0.04 * r, dark)                                       # fin on top, leaning back
	ci.draw_line(at + Vector2(-0.46, 0.26) * r, at + Vector2(-0.68, 0.46) * r, col, _w(r, 0.16, 3.0))   # tail
	Items._ellipse(ci, at + Vector2(-0.8, 0.4) * r, 0.17 * r, 0.07 * r, col, 1.0)         # flukes
	Items._ellipse(ci, at + Vector2(-0.68, 0.6) * r, 0.17 * r, 0.07 * r, col, -0.1)
	Items._ellipse(ci, at + Vector2(0, 0.05) * r, 0.6 * r, 0.3 * r, col, -0.4)            # body
	ci.draw_circle(at + Vector2(0.34, -0.16) * r, 0.22 * r, col)                           # round forehead
	Items._ellipse(ci, at + Vector2(0.58, -0.2) * r, 0.12 * r, 0.075 * r, col, -0.2)      # short beak
	Items._ellipse(ci, at + Vector2(0.1, 0.15) * r, 0.42 * r, 0.13 * r, col.lightened(0.45), -0.4)   # pale belly
	Items._ellipse(ci, at + Vector2(0.0, 0.3) * r, 0.16 * r, 0.065 * r, dark, 0.7)        # flipper
	ci.draw_circle(at + Vector2(0.38, -0.2) * r, 0.055 * r, INK)
	ci.draw_arc(at + Vector2(0.52, -0.22) * r, 0.1 * r, 0.7, 2.0, 8, INK.lerp(col, 0.3), _w(r, 0.035))   # smile
	Things._shine(ci, at + Vector2(0.05, -0.02) * r, r * 0.5)


## Curled up: striped segments in a C, a fan tail, long feelers and little legs inside the curve.
static func _shrimp(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0.08, 0.06) * r
	var a0 := -PI / 2 - 0.2
	var a1 := PI / 2 + 0.75
	var dark := col.darkened(0.2)
	for i in range(1, 5):                                                                    # legs inside the curve
		var p := c + Vector2.from_angle(lerpf(a0, a1, i / 6.0)) * 0.42 * r
		ci.draw_line(p, p.lerp(c, 0.55), dark, _w(r, 0.04))
	var tip := c + Vector2.from_angle(a1 + 0.3) * 0.42 * r                                   # fan tail
	for k in [-0.5, 0.0, 0.5]:
		Items._ellipse(ci, tip + Vector2.from_angle(a1 + 0.3 + PI / 2 + k) * 0.12 * r, 0.16 * r, 0.07 * r,
			col.darkened(0.08), a1 + 0.3 + PI / 2 + k)
	for i in range(6, -1, -1):                                                               # segments, tail first
		var t := i / 6.0
		var p := c + Vector2.from_angle(lerpf(a0, a1, t)) * 0.44 * r
		ci.draw_circle(p, lerpf(0.27, 0.13, t) * r, col if i % 2 == 0 else col.lightened(0.2))
	var head := c + Vector2.from_angle(a0) * 0.44 * r + Vector2(-0.1, -0.02) * r
	Items._ellipse(ci, head, 0.3 * r, 0.22 * r, col, -0.15)                                  # head
	for k in [0.0, 1.0]:                                                                     # feelers
		var line := PackedVector2Array()
		for j in 8:
			var t := j / 7.0
			line.append(head + Vector2(-0.2 - 0.6 * t, -0.1 - 0.45 * sin(t * 2.2) - 0.12 * k + 0.2 * t * k) * r)
		ci.draw_polyline(line, dark, maxf(1.5, 0.03 * r))
	ci.draw_circle(head + Vector2(-0.08, -0.06) * r, 0.06 * r, INK)
	Things._shine(ci, c + Vector2(0.3, 0.0) * r, r * 0.4)


## A round spiky ball with a little tail, one big eye and an "o" mouth.
static func _pufferfish(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var c := at + Vector2(0.04, 0.0) * r
	var spike := col.darkened(0.2)
	Things._soft_poly(ci, PackedVector2Array([c + Vector2(-0.5, 0.0) * r, c + Vector2(-0.92, -0.3) * r,
		c + Vector2(-0.92, 0.3) * r]), 0.06 * r, col.darkened(0.1))                          # tail
	for i in 14:
		var a := i * TAU / 14.0 + 0.2
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(a - 0.14) * 0.5 * r,
			c + Vector2.from_angle(a) * 0.82 * r, c + Vector2.from_angle(a + 0.14) * 0.5 * r]), spike)
	ci.draw_circle(c, 0.6 * r, col)                                                          # body
	Items._ellipse(ci, c + Vector2(0.04, 0.26) * r, 0.4 * r, 0.24 * r, col.lightened(0.45))   # pale belly
	for p in [Vector2(-0.3, -0.3), Vector2(-0.05, -0.42), Vector2(-0.36, 0.0)]:
		ci.draw_circle(c + p * r, 0.06 * r, spike)                                          # spots
	Items._ellipse(ci, c + Vector2(-0.06, 0.06) * r, 0.14 * r, 0.07 * r, col.darkened(0.12), 0.5)   # side fin
	ci.draw_circle(c + Vector2(0.28, -0.14) * r, 0.13 * r, CREAM)                           # one big eye
	ci.draw_circle(c + Vector2(0.31, -0.14) * r, 0.065 * r, INK)
	ci.draw_arc(c + Vector2(0.56, 0.08) * r, 0.06 * r, 0, TAU, 12, Color("e27d8c"), _w(r, 0.035))   # "o" mouth
	Things._shine(ci, c, r * 0.6)


## Seen from above: wide diamond wings, a long thin tail and two eyes.
static func _stingray(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var tail := PackedVector2Array([at + Vector2(0, 0.3) * r, at + Vector2(0.08, 0.56) * r,
		at + Vector2(-0.04, 0.76) * r, at + Vector2(0.06, 0.92) * r])
	ci.draw_polyline(tail, col.darkened(0.15), _w(r, 0.06))
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.14 * s, 0.4) * r, 0.1 * r, 0.07 * r, col.darkened(0.1))   # small back fins
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0, -0.66) * r, at + Vector2(0.9, 0.02) * r,
		at + Vector2(0.2, 0.36) * r, at + Vector2(0, 0.42) * r, at + Vector2(-0.2, 0.36) * r,
		at + Vector2(-0.9, 0.02) * r]), 0.1 * r, col)                                        # wings
	Items._ellipse(ci, at + Vector2(0, -0.04) * r, 0.22 * r, 0.36 * r, col.darkened(0.06))   # middle
	for p in [Vector2(-0.48, 0.02), Vector2(0.48, 0.02), Vector2(-0.3, 0.16), Vector2(0.3, 0.16), Vector2(0, 0.14)]:
		ci.draw_circle(at + p * r, 0.06 * r, col.lightened(0.3))                            # spots
	Things._eyes(ci, at + Vector2(0, -0.28) * r, 0.13 * r, 0.055 * r)
	Things._shine(ci, at + Vector2(0, -0.05) * r, r * 0.6)


# ---------------------------------------------------------------- farm animals

## Cute side view, facing right (redrawn 29 Dec 2026, so it reads as a goat from a distance): a body on four thin
## legs, a short tail up, a head held high with big horns curving back, an ear out sideways and a pointed beard.
static func _goat(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var horn := Color("8a7458")
	var hoof := col.darkened(0.4)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.5, -0.02) * r, at + Vector2(-0.66, -0.26) * r,
		at + Vector2(-0.44, -0.12) * r]), 0.03 * r, col.darkened(0.1))                      # short tail up
	for x in [-0.4, -0.24, 0.16, 0.32]:                                                    # thin legs
		ci.draw_line(at + Vector2(x, 0.3) * r, at + Vector2(x, 0.74) * r, col.darkened(0.06), 0.1 * r)
		Items._ellipse(ci, at + Vector2(x, 0.78) * r, 0.06 * r, 0.05 * r, hoof)
	Items._ellipse(ci, at + Vector2(-0.06, 0.14) * r, 0.52 * r, 0.28 * r, col)           # body
	ci.draw_line(at + Vector2(0.3, 0.08) * r, at + Vector2(0.48, -0.28) * r, col, 0.24 * r)   # neck
	ci.draw_polyline(PackedVector2Array([at + Vector2(0.46, -0.5) * r, at + Vector2(0.36, -0.74) * r,
		at + Vector2(0.18, -0.82) * r, at + Vector2(0.06, -0.72) * r]), horn, _w(r, 0.11, 3.0))   # big horns back
	ci.draw_circle(at + Vector2(0.06, -0.72) * r, _w(r, 0.055, 1.5), horn)
	Items._ellipse(ci, at + Vector2(0.56, -0.36) * r, 0.24 * r, 0.19 * r, col, 0.35)     # head
	Items._ellipse(ci, at + Vector2(0.36, -0.36) * r, 0.17 * r, 0.06 * r, col.darkened(0.12), -0.2)   # ear out
	Items._ellipse(ci, at + Vector2(0.74, -0.24) * r, 0.1 * r, 0.09 * r, col.lightened(0.3))   # muzzle
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0.62, -0.18) * r, at + Vector2(0.76, -0.16) * r,
		at + Vector2(0.66, 0.08) * r]), 0.03 * r, col.darkened(0.3))                         # pointed beard
	Things._side_face(ci, at + Vector2(0.58, -0.42) * r, 0.07 * r, at + Vector2(0.68, -0.27) * r, 0.045 * r)
	Things._shine(ci, at + Vector2(-0.1, 0.06) * r, r * 0.5)


## Side view: white, a long S neck, an orange beak and orange feet (the hen is round with a red comb).
static func _goose(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var orange := Color("f2a649")
	var grey := col.darkened(0.16)
	for x in [-0.12, 0.1]:
		ci.draw_line(at + Vector2(x, 0.56) * r, at + Vector2(x, 0.8) * r, orange, _w(r, 0.06, 2.5))
		Things._soft_poly(ci, PackedVector2Array([at + Vector2(x - 0.02, 0.76) * r, at + Vector2(x + 0.18, 0.86) * r,
			at + Vector2(x - 0.04, 0.88) * r]), 0.02 * r, orange)                              # webbed feet
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.56, 0.12) * r, at + Vector2(-0.84, -0.04) * r,
		at + Vector2(-0.6, 0.34) * r]), 0.05 * r, col)                                       # tail point
	Items._ellipse(ci, at + Vector2(-0.16, 0.3) * r, 0.54 * r, 0.32 * r, col, -0.12)      # body
	Items._ellipse(ci, at + Vector2(-0.22, 0.26) * r, 0.34 * r, 0.16 * r, grey, -0.2)     # wing
	var neck := PackedVector2Array([at + Vector2(0.2, 0.2) * r, at + Vector2(0.32, -0.06) * r,
		at + Vector2(0.28, -0.34) * r, at + Vector2(0.34, -0.56) * r])
	ci.draw_polyline(neck, col, 0.2 * r)
	for p in neck:
		ci.draw_circle(p, 0.1 * r, col)
	ci.draw_circle(at + Vector2(0.38, -0.6) * r, 0.17 * r, col)                            # head
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(0.48, -0.68) * r, at + Vector2(0.78, -0.56) * r,
		at + Vector2(0.5, -0.5) * r]), 0.03 * r, orange)                                      # beak
	ci.draw_circle(at + Vector2(0.42, -0.65) * r, 0.045 * r, INK)
	Things._shine(ci, at + Vector2(-0.1, 0.28) * r, r * 0.5)


## Cute side view, facing right (redrawn 29 Dec 2026): grey, a body on four legs with a pale belly, a tail with a
## dark tuft, a dark mane along the neck, very long upright ears and a pale muzzle.
static func _donkey(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var dark := col.darkened(0.4)
	var pale := Color("ece4d8")
	ci.draw_line(at + Vector2(-0.6, 0.0) * r, at + Vector2(-0.72, 0.3) * r, col.darkened(0.1), maxf(2.0, 0.05 * r))   # tail
	Items._ellipse(ci, at + Vector2(-0.73, 0.36) * r, 0.05 * r, 0.09 * r, dark)
	for x in [-0.42, -0.24, 0.14, 0.3]:                                                    # legs
		ci.draw_line(at + Vector2(x, 0.3) * r, at + Vector2(x, 0.72) * r, col.darkened(0.05), 0.13 * r)
		Items._ellipse(ci, at + Vector2(x, 0.76) * r, 0.07 * r, 0.05 * r, dark)
	Items._ellipse(ci, at + Vector2(-0.08, 0.12) * r, 0.56 * r, 0.3 * r, col)            # body
	Items._ellipse(ci, at + Vector2(-0.08, 0.3) * r, 0.36 * r, 0.1 * r, pale)            # pale belly
	ci.draw_line(at + Vector2(0.26, 0.06) * r, at + Vector2(0.44, -0.26) * r, col, 0.26 * r)   # neck
	for i in 4:
		ci.draw_circle(at + Vector2(0.2 + i * 0.07, -0.02 - i * 0.12) * r, 0.07 * r, dark)   # mane along the neck
	for k in [0.0, 1.0]:                                                                    # very long ears
		var base := at + Vector2(0.46 + k * 0.08, -0.46) * r
		Items._ellipse(ci, base + Vector2(-0.06, -0.24) * r, 0.07 * r, 0.24 * r, col.darkened(0.06 * (1.0 - k)), -0.25)
		Items._ellipse(ci, base + Vector2(-0.06, -0.22) * r, 0.03 * r, 0.15 * r, PINK, -0.25)
		ci.draw_circle(base + Vector2(-0.12, -0.44) * r, 0.045 * r, dark)
	Items._ellipse(ci, at + Vector2(0.58, -0.3) * r, 0.27 * r, 0.2 * r, col, 0.4)        # head
	Items._ellipse(ci, at + Vector2(0.76, -0.16) * r, 0.13 * r, 0.12 * r, pale)          # pale muzzle
	ci.draw_circle(at + Vector2(0.82, -0.18) * r, 0.025 * r, dark)
	Things._side_face(ci, at + Vector2(0.6, -0.36) * r, 0.07 * r, at + Vector2(0.72, -0.08) * r, 0.045 * r)
	Things._shine(ci, at + Vector2(-0.1, 0.05) * r, r * 0.5)


## Front view: a round brown body in front of a big fan of coloured tail feathers.
static func _turkey(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var fan := [Color("f2a649"), Color("df5454"), Color("f5c242"), Color("b07d55")]
	var c := at + Vector2(0, 0.18) * r
	for i in 7:
		var a := lerpf(-PI + 0.3, -0.3, i / 6.0)
		Items._ellipse(ci, c + Vector2.from_angle(a) * 0.5 * r, 0.15 * r, 0.32 * r, fan[i % 4], a + PI / 2)
	for i in 7:
		var a := lerpf(-PI + 0.3, -0.3, i / 6.0)
		ci.draw_circle(c + Vector2.from_angle(a) * 0.68 * r, 0.06 * r, CREAM)               # feather tips
	for s in [-1.0, 1.0]:
		ci.draw_line(at + Vector2(0.12 * s, 0.66) * r, at + Vector2(0.14 * s, 0.86) * r, BEAK, _w(r, 0.06, 2.5))   # legs
	Items._ellipse(ci, at + Vector2(0, 0.3) * r, 0.38 * r, 0.42 * r, col)                 # body
	Items._ellipse(ci, at + Vector2(0, 0.42) * r, 0.22 * r, 0.24 * r, col.lightened(0.2))   # chest
	ci.draw_circle(at + Vector2(0, -0.12) * r, 0.18 * r, Color("e8c7b0"))                  # head
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-0.05, -0.08) * r, at + Vector2(0.05, -0.08) * r,
		at + Vector2(0, 0.02) * r]), BEAK)
	Items._ellipse(ci, at + Vector2(0.06, 0.06) * r, 0.05 * r, 0.11 * r, Color("df5454"))  # wattle
	Things._eyes(ci, at + Vector2(0, -0.16) * r, 0.08 * r, 0.04 * r)
	Things._shine(ci, at + Vector2(0, 0.3) * r, r * 0.5)


## Side view, standing tall: a big red comb, golden neck feathers and long dark arching tail feathers.
static func _rooster(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var red := Color("df5454")
	var gold := Color("f2a649")
	var tails := [Color("2f5a4a"), Color("3f5f7a"), Color("3f6b5a")]
	for k in 3:                                                                              # arching tail feathers
		ci.draw_arc(at + Vector2(-0.44, 0.14) * r, (0.22 + 0.12 * k) * r, -0.2, -PI + 0.25, 16, tails[k], _w(r, 0.1, 3.0))
	for x in [-0.08, 0.12]:
		ci.draw_line(at + Vector2(x, 0.5) * r, at + Vector2(x, 0.84) * r, BEAK, _w(r, 0.06, 2.5))   # legs
		ci.draw_line(at + Vector2(x - 0.08, 0.86) * r, at + Vector2(x + 0.12, 0.86) * r, BEAK, _w(r, 0.05, 2.0))
	Items._ellipse(ci, at + Vector2(-0.04, 0.22) * r, 0.42 * r, 0.34 * r, col, -0.35)     # body
	Items._ellipse(ci, at + Vector2(-0.1, 0.26) * r, 0.26 * r, 0.14 * r, col.darkened(0.18), -0.25)   # wing
	Items._ellipse(ci, at + Vector2(0.22, -0.16) * r, 0.2 * r, 0.3 * r, gold, 0.3)         # golden neck
	for p in [Vector2(0.14, -0.66), Vector2(0.24, -0.74), Vector2(0.34, -0.74), Vector2(0.43, -0.66)]:
		ci.draw_circle(at + p * r, 0.1 * r, red)                                             # big comb
	ci.draw_circle(at + Vector2(0.3, -0.44) * r, 0.2 * r, gold.lightened(0.1))             # head
	ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0.46, -0.5) * r, at + Vector2(0.68, -0.42) * r,
		at + Vector2(0.46, -0.36) * r]), BEAK)                                               # beak
	Items._ellipse(ci, at + Vector2(0.44, -0.24) * r, 0.06 * r, 0.12 * r, red)            # wattle
	ci.draw_circle(at + Vector2(0.34, -0.48) * r, 0.05 * r, INK)
	Things._shine(ci, at + Vector2(-0.04, 0.2) * r, r * 0.5)


## Front view: a tall woolly neck, banana ears with pompoms and a bright blanket.
static func _llama(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var wool := col.darkened(0.06)
	var pom := Color("e27d8c")
	for s in [-1.0, 1.0]:
		ci.draw_line(at + Vector2(0.26 * s, 0.66) * r, at + Vector2(0.28 * s, 0.9) * r, wool.darkened(0.1), _w(r, 0.1, 3.0))   # legs
	Items._ellipse(ci, at + Vector2(0, 0.62) * r, 0.44 * r, 0.24 * r, col)                 # woolly body
	for i in 5:
		ci.draw_circle(at + Vector2(-0.32 + i * 0.16, 0.44) * r, 0.1 * r, col)
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.22, 0.58) * r, at + Vector2(-0.2, -0.3) * r,
		at + Vector2(0.2, -0.3) * r, at + Vector2(0.22, 0.58) * r]), 0.08 * r, col)        # long neck
	for y in [-0.1, 0.12, 0.34]:
		for s in [-1.0, 1.0]:
			ci.draw_circle(at + Vector2(0.21 * s, y) * r, 0.07 * r, wool)                    # wool down the neck
	Things._soft_poly(ci, PackedVector2Array([at + Vector2(-0.34, 0.38) * r, at + Vector2(0.34, 0.38) * r,
		at + Vector2(0.3, 0.56) * r, at + Vector2(-0.3, 0.56) * r]), 0.04 * r, pom)          # blanket
	for i in 4:
		ci.draw_line(at + Vector2(-0.22 + i * 0.15, 0.4) * r, at + Vector2(-0.22 + i * 0.15, 0.54) * r,
			Color("8fbfe0"), _w(r, 0.04))
	for s in [-1.0, 1.0]:
		Items._ellipse(ci, at + Vector2(0.18 * s, -0.7) * r, 0.07 * r, 0.18 * r, col, 0.25 * s)    # banana ears
		Items._ellipse(ci, at + Vector2(0.18 * s, -0.68) * r, 0.03 * r, 0.11 * r, PINK, 0.25 * s)
		ci.draw_circle(at + Vector2(0.22 * s, -0.54) * r, 0.06 * r, pom)                    # pompoms
	Items._ellipse(ci, at + Vector2(0, -0.4) * r, 0.25 * r, 0.24 * r, col)                 # head
	for x in [-0.08, 0.0, 0.08]:
		ci.draw_circle(at + Vector2(x, -0.6) * r, 0.08 * r, wool)                            # fringe
	Items._ellipse(ci, at + Vector2(0, -0.28) * r, 0.15 * r, 0.11 * r, col.lightened(0.25))   # snout
	ci.draw_circle(at + Vector2(-0.045, -0.3) * r, 0.03 * r, INK)
	ci.draw_circle(at + Vector2(0.045, -0.3) * r, 0.03 * r, INK)
	Things._eyes(ci, at + Vector2(0, -0.44) * r, 0.12 * r, 0.045 * r)
	Things._shine(ci, at + Vector2(0, 0.1) * r, r * 0.4)
