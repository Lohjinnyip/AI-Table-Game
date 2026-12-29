class_name Players
extends RefCounted
## Who is playing: how many kids (1 to 4) and where they stand round the table (docs/PLAYERS-PLAN.md).
## The player picker sets this each time a game is chosen. Seat 1 (index 0) is the edge nearest the kid who tapped the
## count, and the other seats are spread evenly round the table (the user's choice). Data only, no drawing.
## Angles are in radians from the table's centre, Godot style: 0 = right edge, PI / 2 = bottom edge.
##
## Two frames:
## - `seats` are in the LEVEL's own frame. The game is turned (`turn`, which goes into BeltLevel.shared_turn) so that
##   seat 1 is always at the bottom: seats[0] = PI / 2, and the others are at fixed places from there (180°, ±120° or
##   ±90°). So every level lays out for the same few seat sets, and 1 player looks exactly as it does today.
## - `table_seat(i)` is where seat i really is on the table (for seat 1: the side nearest the picker's tap, a whole quarter turn).

const CENTRE := Vector2(540, 540)
const MAX := 4

static var count := 1
static var seats: Array[float] = [PI / 2.0]
## How far the game is turned so seat 1 faces the kid who tapped (radians; give it to BeltLevel.shared_turn).
static var turn := 0.0


## Sets the number of players, and the turn that puts seat 1 on the side nearest where the kid tapped (tap_angle,
## on the table). The turn is always a whole quarter turn, so the game sits square on the table, never crooked.
static func setup(n: int, tap_angle: float) -> void:
	count = clampi(n, 1, MAX)
	turn = wrapf(snappedf(tap_angle - PI / 2.0, PI / 2.0), -PI, PI)
	seats.clear()
	for i in count:
		seats.append(wrapf(PI / 2.0 + i * TAU / count, -PI, PI))


## Where seat i really is on the table (screen angle), after the turn.
static func table_seat(i: int) -> float:
	return wrapf(seats[i] + turn, -PI, PI)


## Can kids turn the whole game by holding the rim? Only with 1 player: with more, a turn would move every slice
## away from its kid (the user, 24 Dec: "yes that is ok").
static func can_turn() -> bool:
	return count == 1


## One player at the bottom edge: what a game uses when nobody picked (the checks, a world opened on its own).
static func reset() -> void:
	setup(1, PI / 2.0)


## The seat (0 to count - 1) whose slice holds a point (in the level's own frame, like a card's position).
static func seat_of(pos: Vector2) -> int:
	if count == 1 or pos.distance_to(CENTRE) < 1.0:
		return 0
	var a := (pos - CENTRE).angle()
	var best := 0
	var nearest := INF
	for i in count:
		var d := absf(angle_difference(a, seats[i]))
		if d < nearest:
			nearest = d
			best = i
	return best


## Player i's slice as (from, to) angles, to > from, centred on their seat. One player has the whole table.
static func slice(i: int) -> Vector2:
	var half := PI / count
	return Vector2(seats[i] - half, seats[i] + half)


## The rotation that makes a thing upright for player i (its bottom towards their edge).
static func facing(i: int) -> float:
	return seats[i] - PI / 2.0


## n places spread across player i's slice, all r from the centre, keeping `margin` (a share of the slice) clear at
## each side so piles of neighbouring players don't touch. One player: n places evenly round the whole table,
## starting at their seat.
static func spots(n: int, i: int, r: float, margin := 0.12) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if n <= 0:
		return out
	if count == 1:
		for k in n:
			out.append(CENTRE + Vector2.from_angle(seats[i] + k * TAU / n) * r)
		return out
	var s := slice(i)
	var span := s.y - s.x
	for k in n:
		var u := margin + (1.0 - 2.0 * margin) * (k + 0.5) / n
		out.append(CENTRE + Vector2.from_angle(s.x + span * u) * r)
	return out


## Deals n things out to the players as evenly as it can: how many each seat gets (the first seats get one more
## when n doesn't divide).
static func share(n: int) -> Array[int]:
	var out: Array[int] = []
	for i in count:
		out.append(n / count + (1 if i < n % count else 0))
	return out


## Team play (2 to 4 players, the user, 24 Dec 2026: "both"): when a shared goal is split into one part per kid, each
## kid gets a small steady light at their seat, lit once their part is in; the robot goes when all are lit. Every game
## draws them the same way with this, in the level's own frame (call from the level's _draw). `lit[i]` is seat i's.
## Steady (no pulsing): lit is a warm yellow with a soft halo, unlit a pale empty lamp.
const LIGHT_R := 15.0
const LIGHT_ON := Color("f7d46b")
const LIGHT_OFF := Color("f6efe4")
const LIGHT_RIM := Color("c9b8a5")

## Each seat's own colour (2 to 4 players; the user, 29 Dec 2026, from test shots: "go with seat colours"): a level
## that shows whose example the robot remembers marks each memory with the colour of the kid who taught it, and shows
## the same colour at that kid's edge. Soft, apart from each other and from the robot's green (apple) and pink sides.
const COLOURS: Array[Color] = [Color("5b9bd5"), Color("b07cd8"), Color("f0a04b"), Color("4fb3a5")]


static func colour(i: int) -> Color:
	return COLOURS[posmod(i, COLOURS.size())]


static func light_pos(i: int, r: float) -> Vector2:
	return CENTRE + Vector2.from_angle(seats[i]) * r


## The same lights, each one picture (Stamp), for drawing live: a light that goes on during play must not be in the
## scenery (drawing the whole scenery again was a stutter on the table).
static func stamp_part_lights(ci: CanvasItem, lit: Array, r := 300.0) -> void:
	if count < 2:
		return
	for i in count:
		var on: bool = i < lit.size() and lit[i]
		Stamp.draw(ci, "part light %s" % on, Vector2.ONE * (LIGHT_R * 1.9 + 2.0), _paint_part_light.bind(on), light_pos(i, r))


static func _paint_part_light(ci: CanvasItem, on: bool) -> void:
	if on:
		ci.draw_circle(Vector2.ZERO, LIGHT_R * 1.9, Color(LIGHT_ON, 0.25))
	ci.draw_circle(Vector2.ZERO, LIGHT_R, LIGHT_ON if on else LIGHT_OFF)
	ci.draw_arc(Vector2.ZERO, LIGHT_R, 0.0, TAU, 32, LIGHT_RIM, 3.0, true)


static func draw_part_lights(ci: CanvasItem, lit: Array, r := 300.0) -> void:
	if count < 2:
		return
	for i in count:
		var p := light_pos(i, r)
		var on: bool = i < lit.size() and lit[i]
		if on:
			ci.draw_circle(p, LIGHT_R * 1.9, Color(LIGHT_ON, 0.25))
		ci.draw_circle(p, LIGHT_R, LIGHT_ON if on else LIGHT_OFF)
		ci.draw_arc(p, LIGHT_R, 0.0, TAU, 32, LIGHT_RIM, 3.0, true)
