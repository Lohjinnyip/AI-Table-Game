extends "res://scripts/play_level.gd"
## Game 15: "Toy room", a SAND TRAY to play in (the user, 28 Dec 2026: "it doesnt feel like an actual sandbox that can
## play around creatively ... go research why irl sandbox is fun for kids", then picked ideas A to D). No levels, no
## goal, nothing to finish. The research (docs/DEVELOPMENT.md, 28 Dec): what makes a real sandbox fun is the sand
## itself, a material that changes and keeps the change (dig, pile, smooth, start again), and toys that turn it into
## stories; kids repeat carrying, walling in, rolling and hiding-and-finding. The earlier sandbox (things and the robot's
## loops only) is backed up in the scratchpad (catchup/before_sand).
##
## A. The sand:  a finger on open sand draws a soft groove with a little ridge each side, and the marks stay.
## B. Sand tools: every kid has a tray at their seat (the same tray, in the same order, upright for them): a bucket
##               (drop it: a sand castle, which soon gets a flag), a rake (drag: three thin lines), a spade (drop it: a
##               hole with a pile beside it) and a smoother (drag: the sand goes flat again). Tools stay in the tray:
##               a finger takes a copy, which goes back when let go.
## C. Hide and dig: a few things start buried (a small bump and a slow glint show where). Rub the sand there and the
##               thing comes up, joining the rest. A thing dropped into a spade hole is buried again, for a friend.
## D. Toys that use what you made: each tray also holds a car and a ball. A car put in a groove drives along it
##               (and turns round at the end); a ball rolls down slopes, along grooves and into holes. A finger, car,
##               ball or smoother through a castle knocks it down into a heap.
## E. Water (the user, 28 Dec: "add the water and sand sounds to the sandbox, also lots of sound effects"): each tray
##               also holds a watering can. Held over the sand it pours: the sand there goes dark (wet, and it stays
##               wet), and the water runs downhill, leaving a wet trail, into the hole or groove below, which fills
##               slowly and soaks away again over a minute. Castles from wet sand are a little taller and darker. Cars
##               wade slowly through water and balls slow down in it, with a splash.
## Sounds: everything in the tray makes its own (sand scratching under a finger, squelching when wet, the rake's
##               ticks, the smoother's hush, the spade's crunch, the bucket's pat-pat, a flag's ting, a castle's
##               crumble, pouring, plips and splashes, the cars' putt-putt and beep, the ball's bonk and roll, a
##               tink when rubbing near something buried and a sparkle when it comes up). They live in scripts/sfx.gd.
## The AI part stays: things that lie together AND look alike to the robot get a soft loop round them, and a reaction
## stone from round the robot dropped on a thing teaches it; the robot guesses the rest (nearest neighbour).
##
## Speed (README "Drawing rule", "No stutter during play"): the sand is a small height map (SAND_N x SAND_N bytes),
## changed only where a finger is, sent to the GPU at most once a frame and shaded by shaders/sand.gdshader: live
## while it changes, from a picture made once when it is still (see _make_sand_node). Its disc replaces the inside of the baked scenery (Baked.ring), so the table's middle is
## drawn once, not twice. Every picture (tools, castles, toys, glint, buried things) is made while the level opens.
## All motion is slow and calm (the user: no jittery motion).

const SETS_PER_RUN := 4
const KINDS_PER_SET := 2
const COPIES := 2
const FIELD_IN := 215.0            # things lie (and are put down) between these distances from the centre
const FIELD_OUT := 420.0
const THING_SCALE := 0.62
const THING_GAP := 92.0
const LINK := 165.0                # two things this close lie "together"
const ALIKE := 0.45                # feature distance under which the robot thinks two things look alike
const SET_APART := 1.0             # added to the distance between things from different sets (games)
const SPREAD_MAX := 1.2            # a thing copies a taught reaction only if it looks at least this much alike
const REGROUP_EVERY := 0.4
const SPREAD_STEP := 0.35          # seconds between the robot's guesses, one thing after another
const STONE_R := 150.0
const STONE_SIZE := 27.0
const REACTIONS := ["dance", "nap", "spin", "still"]
const STONE_ANGLES := [-150.0, -110.0, -70.0, -30.0, 30.0, 70.0, 110.0, 150.0]   # each reaction twice, both sides
const REACTION_COLOURS := {"dance": Color("e27d8c"), "nap": Color("8fa8e0"), "spin": Color("eeb050"), "still": Color("a8a29a")}
const LOOP_COLOURS := [Color("e27d8c"), Color("6f8fc4"), Color("eeb050"), Color("8cc084")]
const THEME := Color("eeb07a")     # world 15's peach (the start menu's bubble)
const BOARDS := Color("ead8bf")

## The sand tray: one of these sand colours each run (golden, pale, a little pink).
const SANDS := [Color("ecd9b0"), Color("efe2c4"), Color("eed6bd")]
const SAND_R := 462.0              # the sand's edge; wooden boards and the kids' trays lie between it and the rim
const CUSHION_R := 198.0           # the robot's cushion in the middle (drawn by the sand shader)
const SAND_N := 192                # the height map is SAND_N x SAND_N cells over the sand's square (4.8 px a cell)
const CELL := 2.0 * SAND_R / SAND_N
const BASE := 128                  # flat sand
const HIGH := 210
const HOLE_H := 60                 # deeper than this is a hole (only the spade digs one): a thing dropped in is buried
const GROOVE_H := 108              # deeper than this is a groove a car can drive along
const FINGER_R := 14.0
const FINGER_GAP := 7.0            # px between a stroke's stamps
const RAKE_GAP := 4.0              # (the rake's teeth are thin: closer, so its lines don't show gaps)
const RAKE_TEETH := [-13.0, 0.0, 13.0]
const SMOOTH_R := 30.0
const UNCOVER_R := 40.0            # rubbing this close to a buried thing digs it up a little
const DUG_AT := 0.3                # cover left when a buried thing pops up

## The kids' trays: at each seat, round the boards, the same for everyone. Tools stay; the car and ball start there.
const TRAY_R := 492.0
const SLOTS := ["bucket", "rake", "spade", "smoother", "can", "car", "ball"]
const SLOT_STEP := 0.1222          # 7 degrees between slots (seven slots: with 3 kids, 8 would reach a house button)
const TOOL_SIZE := 26.0
const TOOLS := ["bucket", "rake", "spade", "smoother", "can"]
const TOOL_COLOURS := {"bucket": Color("e27d8c"), "rake": Color("6f8fc4"), "spade": Color("eeb050"), "smoother": Color("8cc084"),
	"can": Color("5fb3c0")}
const MAX_CASTLES := 16
const CASTLE_HIT := 26.0           # a finger, car, ball or smoother this close knocks a castle down
const FLAG_AFTER := 1.0
## Toys.
const CAR_SPEED := 60.0            # px a second: calm
const CAR_LOOK := 20.0
const CAR_TURN := 2.2              # radians a second, turning round at a groove's end
const BALL_R := 15.0
const BALL_G := 60.0               # how hard a slope pulls the ball
const BALL_START := 40.0           # a resting ball only starts rolling on a slope at least this steep
const BALL_FRICTION := 1.5
const BALL_MAX := 170.0
const BALL_SETTLE := 0.4           # seconds rolling slowly before a ball settles
const BALL_KICK := 150.0           # a settled ball starts again only on a slope at least this steep
## Water. The water picture is a second small map (two bytes a cell: how wet, how deep the water), sent to the GPU
## like the heights. Water lies in pools: each fills the hole (or groove) round its lowest cell up to a level, found
## by a flood from that cell, at most a few times a second (one pool a frame).
const POUR_AT := Vector2(14.0, -40.0)   # where the water lands, from the held can (its spout, ahead of the finger)
const POUR := 900.0                # water a second (height units x cells): a spade hole fills in about 4 s
const POUR_EVERY := 0.1            # s between the trickles that find their way downhill
const WET_R := 22.0
const WALK_STEPS := 80             # cells a trickle runs downhill, at most
const MAX_POOLS := 12
const POOL_CELLS := 420            # a pool floods at most this many cells (a long groove fills part way)
const POOL_PAINT := 0.12           # s between redrawing a pool that is filling
const POOL_REST := 0.7             # ... and one that is only soaking away
const SOAK := 55.0                 # water a second soaking away from each pool (a full hole is gone in a minute)
const DEPTH_SCALE := 4.0           # water depth (height units) to the water picture's byte
const WET_CASTLE := 120            # sand at least this wet makes a wet castle
const WADE := 12                   # water deeper than this (the picture's byte) slows toys
const CAR_WADE := 0.5
const BALL_WADE := 3.0             # extra friction in water

const TEXT := {
	"en": {"learned": "We showed the robot a few things, and it guessed the rest by itself!"},
	"ms": {"learned": "Kita tunjuk robot beberapa benda, dan ia teka yang lain sendiri!"},
	"zh": {"learned": "我们教了机器人几样东西，它自己猜出了其余的！"},
}


## A thing on the sand, which may have a reaction (taught by a kid, or guessed by the robot), or be buried.
class ThingCard extends Card:
	var reaction := ""
	var taught := false
	var next_reaction := ""        # the robot's guess, shown when `guess_in` runs out
	var guess_in := -1.0
	var phase := 0.0
	var cover := 0.0               # buried: 1 = under the sand, 0 = on top
	var cover_to := 0.0            # where cover is heading (1 while being buried)

	func _look() -> Variant:
		return super() + [reaction, taught]

	func _draw() -> void:
		super()
		if reaction == "":
			return
		# its reaction badge: one picture (Stamp), drawn every frame on the table even when the card doesn't redraw
		Stamp.draw(self, "free badge %s %s" % [reaction, taught], Vector2(20, 20), _paint_badge,
			Vector2(SIZE / 2.0 - 10.0, -SIZE / 2.0 + 10.0))

	func _paint_badge(ci: CanvasItem) -> void:
		var col: Color = REACTION_COLOURS[reaction]
		ci.draw_circle(Vector2.ZERO, 19.0, Color.WHITE)
		ci.draw_circle(Vector2.ZERO, 16.0, col if taught else col.lerp(Color.WHITE, 0.45))
		if not taught:   # the robot's guess: a dotted ring
			for k in 10:
				ci.draw_arc(Vector2.ZERO, 18.0, k * TAU / 10.0, k * TAU / 10.0 + TAU / 20.0, 3, col.darkened(0.2), 2.0)
		Icons.draw(ci, reaction, Vector2.ZERO, 10.0, Color.WHITE)


## A reaction stone being carried to a thing.
class StoneCard extends Card:
	var reaction := ""

	func _look() -> Variant:
		return [lift, reaction]

	func _draw() -> void:
		draw_circle(Vector2(0, 4 + 10 * lift), STONE_SIZE, Color(0, 0, 0, 0.1 + 0.08 * lift))
		Stamp.draw(self, "free stone %s" % reaction, Vector2.ONE * STONE_SIZE, Icons.stone.bind(reaction, false),
			Vector2.ZERO)   # one picture (Stamp)


## A sand tool taken from a tray (a copy: the tray keeps its own), working the sand while it is held.
class ToolCard extends Card:
	var kind := ""
	var pouring := false           # a can held over the sand: tipped, pouring
	var pour_t := 0.0              # water poured since the last trickle (seconds)

	func _look() -> Variant:
		return [lift, kind, pouring]

	func _draw() -> void:
		draw_circle(Vector2(0, 4 + 10 * lift), TOOL_SIZE * 0.8, Color(0, 0, 0, 0.08 + 0.08 * lift))
		Stamp.draw(self, "free tool " + kind, Vector2.ONE * (TOOL_SIZE + 4.0), Toys.tool.bind(kind), Vector2.ZERO,
			0.35 if pouring else 0.0)   # a pouring can tips toward its spout


## A car or a ball: it starts in its kid's tray, and once put on the sand it drives along grooves (car) or rolls
## down slopes (ball).
class ToyCard extends Card:
	var kind := ""                 # car, ball
	var colour := 0
	var seat := 0
	var out := false               # put on the sand (only then it drives or rolls)
	var vel := Vector2.ZERO        # ball
	var heading := 0.0             # car: the way it drives (radians)
	var roll := 0.0                # ball: how far it has turned, rolling
	var resting := false           # ball: settled, until the sand under it gets steeper
	var slow := 0.0                # ball: how long it has been rolling slowly
	var turning := false           # car: turning round at a groove's end (it beeps as it starts)
	var wading := false            # in water (it splashes as it goes in)
	var sound_in := 0.0            # car: till its next putt; ball: till its next rolling rumble

	func _look() -> Variant:
		return [lift, kind, colour]

	## A quick tap on a car beeps, on a ball it bonks; both hop a little (Card.toy_poke's look, their own sound).
	func toy_poke() -> String:
		if tweened or not is_inside_tree():
			return ""
		scale *= 1.12
		squish(0.9)
		Sfx.play("honk" if kind == "car" else "bonk", 1.0 + 0.08 * colour)
		return "hop"

	func _draw() -> void:
		var sh := 1.0 + lift
		if kind == "car":
			Items._ellipse(self, Vector2(0, 3 + 8 * lift), 14.0 * sh, 20.0 * sh, Color(0, 0, 0, 0.1 + 0.06 * lift))
		else:
			draw_circle(Vector2(0, 3 + 8 * lift), BALL_R * sh, Color(0, 0, 0, 0.1 + 0.06 * lift))
		Stamp.draw(self, "free %s %d" % [kind, colour], Vector2(22, 24), Toys.toy.bind(kind, colour), Vector2.ZERO)


## The pictures for the tools, toys, castles and the buried things' glint. Each is drawn centred on (0, 0), upright
## (its top toward the middle of the table), with no draw_set_transform, so it can be a stamp.
class Toys:
	static func tool(ci: CanvasItem, kind: String) -> void:
		var col: Color = TOOL_COLOURS[kind]
		var wood := Color("c8a27a")
		match kind:
			"bucket":   # a pail: a handle over the top, a rim, wider at the top
				ci.draw_arc(Vector2(0, -12), 15.0, PI, TAU, 12, col.darkened(0.3), 3.0)
				Things._soft_poly(ci, PackedVector2Array([Vector2(-17, -12), Vector2(17, -12), Vector2(12, 19),
					Vector2(-12, 19)]), 3.0, col)
				Things._soft_poly(ci, PackedVector2Array([Vector2(-19, -16), Vector2(19, -16), Vector2(19, -9),
					Vector2(-19, -9)]), 3.0, col.darkened(0.12))
				ci.draw_line(Vector2(-9, 3), Vector2(9, 3), Color(1, 1, 1, 0.4), 3.0)
			"rake":   # a handle and a head with five teeth
				ci.draw_line(Vector2(0, 23), Vector2(0, -8), wood, 5.0)
				ci.draw_line(Vector2(-19, -9), Vector2(19, -9), col, 6.0)
				for k in 5:
					var x := -16.0 + k * 8.0
					ci.draw_line(Vector2(x, -10), Vector2(x, -21), col, 3.5)
			"spade":   # a handle with a grip and a rounded blade
				ci.draw_line(Vector2(0, 21), Vector2(0, 0), wood, 5.0)
				ci.draw_line(Vector2(-8, 21), Vector2(8, 21), wood, 5.0)
				Things._soft_poly(ci, PackedVector2Array([Vector2(-12, 1), Vector2(12, 1), Vector2(11, -14),
					Vector2(0, -23), Vector2(-11, -14)]), 3.0, col)
				ci.draw_line(Vector2(-5, -6), Vector2(-6, -14), Color(1, 1, 1, 0.4), 2.5)
			"smoother":   # a flat paddle with a knob to hold
				Things._soft_poly(ci, PackedVector2Array([Vector2(-21, -2), Vector2(21, -2), Vector2(21, 14),
					Vector2(-21, 14)]), 6.0, col)
				ci.draw_line(Vector2(0, -2), Vector2(0, -13), wood, 5.0)
				ci.draw_circle(Vector2(0, -16), 6.0, wood)
				ci.draw_line(Vector2(-15, 9), Vector2(15, 9), Color(1, 1, 1, 0.35), 2.5)
			"can":   # a watering can: a round body, a spout up to the right with a rose, a handle at the back
				ci.draw_line(Vector2(6, 0), Vector2(17, -19), col.darkened(0.15), 5.0)
				ci.draw_circle(Vector2(18, -21), 5.5, col.darkened(0.15))
				ci.draw_arc(Vector2(-13, 6), 9.0, PI * 0.5, PI * 1.5, 10, col.darkened(0.3), 3.5)
				Things._soft_poly(ci, PackedVector2Array([Vector2(-14, -8), Vector2(12, -8), Vector2(12, 20),
					Vector2(-14, 20)]), 7.0, col)
				ci.draw_line(Vector2(-10, -6), Vector2(8, -6), col.lightened(0.25), 3.0)
				ci.draw_line(Vector2(-8, 2), Vector2(-8, 13), Color(1, 1, 1, 0.4), 2.5)

	static func toy(ci: CanvasItem, kind: String, colour: int) -> void:
		var col: Color = LOOP_COLOURS[colour % LOOP_COLOURS.size()]
		if kind == "car":   # from above, pointing up: wheels, the body, a windscreen, headlights
			for s in [-1.0, 1.0]:
				for y in [-10.0, 10.0]:
					ci.draw_rect(Rect2(s * 12.5 - 3.0, y - 5.0, 6.0, 10.0), Color("5b5350"))
			Things._soft_poly(ci, PackedVector2Array([Vector2(-11, -19), Vector2(11, -19), Vector2(11, 19),
				Vector2(-11, 19)]), 6.0, col)
			Things._soft_poly(ci, PackedVector2Array([Vector2(-8, -9), Vector2(8, -9), Vector2(7, -2),
				Vector2(-7, -2)]), 2.0, Color("e3f2fa"))
			ci.draw_rect(Rect2(-6, 2, 12, 9), col.lightened(0.22))
			ci.draw_circle(Vector2(-6, -17), 2.2, Color("fff4c2"))
			ci.draw_circle(Vector2(6, -17), 2.2, Color("fff4c2"))
		else:   # a beach ball: white with three coloured wedges
			ci.draw_circle(Vector2.ZERO, BALL_R, Color.WHITE)
			var other: Color = LOOP_COLOURS[(colour + 1) % LOOP_COLOURS.size()]
			for k in 3:
				var pts := PackedVector2Array([Vector2.ZERO])
				for j in 7:
					pts.append(Vector2.from_angle(k * TAU / 3.0 + j * TAU / 36.0) * (BALL_R - 0.5))
				ci.draw_colored_polygon(pts, col if k != 1 else other)
			ci.draw_circle(Vector2.ZERO, 3.5, Color.WHITE)
			ci.draw_arc(Vector2.ZERO, BALL_R, 0, TAU, 24, Color(0.35, 0.3, 0.25, 0.35), 1.5)

	## A sand castle from a bucket, seen from the side, with a flag in `flag` (-1: none yet).
	static func castle(ci: CanvasItem, flag: int) -> void:
		var s := Color("dcc08f")
		var dark := s.darkened(0.2)
		Items._ellipse(ci, Vector2(0, 21), 27.0, 7.0, Color(0.3, 0.22, 0.1, 0.16))
		Things._soft_poly(ci, PackedVector2Array([Vector2(-23, 21), Vector2(23, 21), Vector2(18, -10),
			Vector2(-18, -10)]), 3.0, s)
		ci.draw_line(Vector2(-21, 12), Vector2(21, 12), dark, 2.0)
		ci.draw_line(Vector2(-19, 1), Vector2(19, 1), dark, 2.0)
		for x in [-13.0, 0.0, 13.0]:
			Things._soft_poly(ci, PackedVector2Array([Vector2(x - 5.0, -19), Vector2(x + 5.0, -19), Vector2(x + 5.0, -9),
				Vector2(x - 5.0, -9)]), 2.0, s)
		ci.draw_circle(Vector2(0, 14), 6.0, dark)
		ci.draw_rect(Rect2(-6, 14, 12, 7), dark)
		ci.draw_line(Vector2(-15, -7), Vector2(-19, 17), s.lightened(0.18), 3.0)
		if flag >= 0:
			ci.draw_line(Vector2(0, -19), Vector2(0, -37), Color("8a6a4a"), 2.0)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -37), Vector2(15, -32), Vector2(0, -27)]),
				LOOP_COLOURS[flag % LOOP_COLOURS.size()])

	## A soft glint over a buried thing.
	static func glint(ci: CanvasItem) -> void:
		ci.draw_line(Vector2(-8, 0), Vector2(8, 0), Color(1, 1, 1, 0.85), 2.5)
		ci.draw_line(Vector2(0, -8), Vector2(0, 8), Color(1, 1, 1, 0.85), 2.5)
		ci.draw_circle(Vector2.ZERO, 3.0, Color.WHITE)


## The little pictures for the reactions.
class Icons:
	## A reaction stone centred on (0, 0): its shadow (if `shadow`), the stone, a shine and its picture.
	static func stone(ci: CanvasItem, what: String, shadow: bool) -> void:
		if shadow:
			ci.draw_circle(Vector2(0, 4), STONE_SIZE, Color(0, 0, 0, 0.08))
		ci.draw_circle(Vector2.ZERO, STONE_SIZE, REACTION_COLOURS[what])
		ci.draw_circle(Vector2(-8, -9), 6.0, Color(1, 1, 1, 0.3))
		draw(ci, what, Vector2.ZERO, 14.0, Color.WHITE)


	## The little picture for each reaction: a music note, a "z", a turning arrow, a resting dot.
	static func draw(ci: CanvasItem, what: String, at: Vector2, r: float, col: Color) -> void:
		var w := maxf(2.0, r * 0.22)
		match what:
			"dance":
				Items._ellipse(ci, at + Vector2(-r * 0.25, r * 0.55), r * 0.38, r * 0.3, col, -0.4)
				ci.draw_line(at + Vector2(r * 0.1, r * 0.5), at + Vector2(r * 0.1, -r * 0.75), col, w)
				ci.draw_line(at + Vector2(r * 0.1, -r * 0.75), at + Vector2(r * 0.6, -r * 0.4), col, w)
			"nap":
				ci.draw_polyline(PackedVector2Array([at + Vector2(-r * 0.55, -r * 0.6), at + Vector2(r * 0.55, -r * 0.6),
					at + Vector2(-r * 0.55, r * 0.6), at + Vector2(r * 0.55, r * 0.6)]), col, w)
			"spin":
				ci.draw_arc(at, r * 0.65, -PI * 0.2, PI * 1.3, 16, col, w)
				var tip := at + Vector2.from_angle(-PI * 0.2) * r * 0.65
				ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-r * 0.1, -r * 0.45), tip + Vector2(r * 0.42, r * 0.12),
					tip + Vector2(-r * 0.4, r * 0.2)]), col)
			_:
				ci.draw_circle(at, r * 0.35, col)
				ci.draw_arc(at, r * 0.75, 0, TAU, 20, col, w * 0.8)


var things: Array[Card] = []
var stones: Array[Card] = []       # stones being carried
var tools_held: Array[Card] = []   # tools being carried
var toys: Array[Card] = []         # every kid's car and ball
var buried: Array[Card] = []       # things under the sand
var castles: Array = []            # {pos, rot, flag (-1 until it shows), colour, flag_in, age}
var sets: Array = []               # this run's sets
var floor_col: Color = SANDS[0]    # this run's sand
var loops_shown := {}              # the robot's loops: key -> {centre, radius, alpha, alive, colour}
var regroup_in := 0.0
var played := false                # anyone moved, drew, built or taught anything (for the idle reset)
var stone_wobble: Array[float] = []
var tray_off := 0.0                # how far every tray is turned from its seat (clear of the house buttons)
## The sand: heights (0-255, BASE flat) in cells, the picture the GPU shades, and whether it changed this frame.
var hm := PackedByteArray()
var _img: Image
var _tex: ImageTexture
var _sand: Polygon2D               # shows the shaded sand (_sand_vp's picture)
var _sand_mat: ShaderMaterial
var _sand_vp: SubViewport          # the sand shaded (sand.gdshader) into a picture, made again only when it changes
var _sand_shade: Polygon2D         # the disc in _sand_vp that the shader draws
var _sand_still := 0               # frames since the sand or water last changed (-1: shown from its picture)
var _sand_uv_live := PackedVector2Array()   # the disc's uv on the heights (shaded live) and on the picture
var _sand_uv_pic := PackedVector2Array()
var _sand_dirty := false
## The water: per cell how wet the sand is and how deep the water on it (two bytes, interleaved: the RG picture the
## shader reads), the pools, and which pool (id + 1) each cell's water belongs to.
var ww := PackedByteArray()
var _wimg: Image
var _wtex: ImageTexture
var _water_dirty := false
var pools: Array = []              # {id, cell (its lowest), level, vol, cells, paint_in, centre, reach, filled}
var _pool_of := PackedByteArray()
var _sfx_gate := {}                # sound -> when it may play again (so four kids drawing don't drown everything)
var _origin := CENTRE - Vector2.ONE * SAND_R
var _warmed := false               # the tools', castles' and toys' pictures are being made (level opening)
var _premake := true               # the buried things' pictures still need making
var _demo_path: Array = []         # the guided round's first stroke in the sand (worked out when the level starts)


func _ready() -> void:
	super()
	if get_parent() == get_tree().root:
		add_child(CrayonLayer.new())


func level_count() -> int:
	return 1


## A sandbox: no levels to climb, so no top stage.
func has_top() -> bool:
	return false


func _start_level(_n: int) -> void:
	stage = "play"
	for ch in get_children():
		if ch is Card:
			ch.queue_free()
	things.clear()
	stones.clear()
	tools_held.clear()
	toys.clear()
	buried.clear()
	castles.clear()
	loops_shown.clear()
	played = false
	_premake = true
	stone_wobble.resize(STONE_ANGLES.size())
	stone_wobble.fill(0.0)
	floor_col = SANDS.pick_random()
	tray_off = _tray_offset()
	_reset_sand()
	var all: Array = Things.SETS.keys()
	all.shuffle()
	sets = all.slice(0, SETS_PER_RUN)
	var picked := []
	for s in sets:
		var ks: Array = Things.SETS[s].duplicate()
		ks.shuffle()
		picked.append_array(ks.slice(0, KINDS_PER_SET))
	picked.shuffle()
	# 1 player: everything round the whole sand. 2 to 4: each kid gets their own kinds (both copies of each, so a
	# loop can happen right in front of them), scattered in their own slice (docs/PLAYERS-PLAN.md). Each kid also has
	# buried_each() things hidden in their slice: a third copy of one of their own kinds, so digging finds a twin.
	var share := Players.share(picked.size())
	var at := 0
	for seat in Players.count:
		var own: Array = picked.slice(at, at + share[seat])
		at += share[seat]
		var mine := []
		for k in own:
			for c in COPIES:
				mine.append(k)
		mine.shuffle()
		var hide := []
		for j in buried_each():
			hide.append(own[j % own.size()])
		var kinds: Array = mine + hide
		var spots := scatter(kinds.size(), seat if Players.count > 1 else -1, kinds if Players.count > 1 else [])
		for i in kinds.size():
			var c := _new_thing(kinds[i], spots[i])
			if i >= mine.size():
				_bury(c, true)
	for seat in Players.count:
		for k in [SLOTS.find("car"), SLOTS.find("ball")]:
			var t := ToyCard.new()
			t.kind = SLOTS[k]
			t.seat = seat
			t.colour = (seat + (0 if t.kind == "car" else 2)) % LOOP_COLOURS.size()
			t.item = {"kind": ""}
			t.state = "toy"
			_to_tray(t, false)
			add_child(t)
			toys.append(t)
	regroup_in = 0.0
	_demo_path = _find_demo_path()


func _new_thing(kind: String, p: Vector2) -> ThingCard:
	var c := ThingCard.new()
	c.item = Things.make(kind)   # made once: a little tint of its own, never re-rolled
	c.position = p
	c.target_pos = p
	c.snap_rotation(facing(p))
	c.state = "thing"
	c.scale = Vector2.ONE * 0.1
	c.target_scale = THING_SCALE
	c.phase = randf() * TAU
	add_child(c)
	things.append(c)
	return c


## How many things each kid finds buried: 3 alone, 2 each for two kids, 1 each for three or four.
static func buried_each() -> int:
	return 3 if Players.count == 1 else (2 if Players.count == 2 else 1)


## `n` places round the sand, apart from each other: anywhere, or (seat >= 0) inside that kid's slice, clear of its
## edges. Given the kinds that will lie there (in order), twins start apart if there is room, so the robot's loop
## appears when a kid puts them together, not before.
func scatter(n: int, seat := -1, kinds := []) -> Array:
	var out := []
	var guard := 0
	while out.size() < n and guard < 8000:
		guard += 1
		var a := randf() * TAU
		if seat >= 0:
			a = Players.seats[seat] + randf_range(-PI, PI) / Players.count
		var q := CENTRE + Vector2.from_angle(a) * sqrt(randf_range(FIELD_IN * FIELD_IN, FIELD_OUT * FIELD_OUT))
		if seat >= 0 and not in_slice(q, seat, THING_GAP * 0.5):
			continue
		if not kinds.is_empty() and guard < 6000 and range(out.size()).any(
				func(j): return kinds[j] == kinds[out.size()] and out[j].distance_to(q) < LINK + 10.0):
			continue
		if out.all(func(o): return o.distance_to(q) >= THING_GAP):
			out.append(q)
	while out.size() < n:   # (never needed in practice) a row across the middle of the field
		var at := Players.seats[seat] if seat >= 0 else 0.0
		var spread := 0.9 * TAU / maxi(Players.count, 1) if seat >= 0 else TAU
		out.append(CENTRE + Vector2.from_angle(at + (out.size() + 0.5 - n / 2.0) * spread / n) * (FIELD_IN + FIELD_OUT) / 2.0)
	return out


## Is p inside kid `seat`'s slice, at least `pad` from its edges? (Always, with 1 player.)
static func in_slice(p: Vector2, seat: int, pad: float) -> bool:
	if Players.count == 1:
		return true
	var off := absf(angle_difference(Players.seats[seat], (p - CENTRE).angle()))
	return off < PI / Players.count and p.distance_to(CENTRE) * sin(PI / Players.count - off) >= pad


func stone_pos(i: int) -> Vector2:
	return CENTRE + Vector2.from_angle(deg_to_rad(STONE_ANGLES[i])) * STONE_R


func stone_reaction(i: int) -> String:
	return REACTIONS[i % REACTIONS.size()]


func stone_at(p: Vector2) -> int:
	for i in STONE_ANGLES.size():
		if p.distance_to(stone_pos(i)) <= STONE_SIZE + 10.0:
			return i
	return -1


func basket_at(_p: Vector2) -> int:
	return -1


func _flick_target(_p: Vector2, _vel: Vector2) -> int:
	return -1


# ---------------------------------------------------------------- the trays

## Where slot `k` of kid `seat`'s tray is.
func slot_pos(seat: int, k: int) -> Vector2:
	return CENTRE + Vector2.from_angle(_slot_angle(seat, k, tray_off)) * TRAY_R


static func _slot_angle(seat: int, k: int, off: float) -> float:
	return Players.seats[seat] + off + (k - (SLOTS.size() - 1) / 2.0) * SLOT_STEP


## The smallest turn (whole degrees) that keeps every tray slot clear of the two house buttons, the same for every
## kid so their trays stay alike ("same corner each"). With 3 kids one seat is near a button, so all trays shift a bit.
static func _tray_offset() -> float:
	var need := (HomeButton.R + TOOL_SIZE + 8.0) / TRAY_R
	for k in 61:
		var o := deg_to_rad(float(int((k + 1) / 2.0)) * (1.0 if k % 2 == 1 else -1.0))
		var ok := true
		for s in Players.count:
			for j in SLOTS.size():
				for h in HomeButton.SPOT_ANGLES:
					if absf(angle_difference(_slot_angle(s, j, o), h)) < need:
						ok = false
		if ok:
			return o
	return 0.0


## The tool slot (seat * 10 + tool) at p, or -1.
func tool_at(p: Vector2) -> int:
	for s in Players.count:
		for k in TOOLS.size():
			if p.distance_to(slot_pos(s, k)) <= TOOL_SIZE + 6.0:
				return s * 10 + k
	return -1


## Puts a car or ball back in its tray slot (gliding there, or at once).
func _to_tray(t: ToyCard, glide := true) -> void:
	var p := slot_pos(t.seat, SLOTS.find(t.kind))
	t.out = false
	t.vel = Vector2.ZERO
	t.target_pos = p
	t.target_scale = 1.0
	if glide:
		t.target_rot = facing(p)
	else:
		t.position = p
		t.snap_rotation(facing(p))


# ---------------------------------------------------------------- the sand

func _reset_sand() -> void:
	if hm.size() != SAND_N * SAND_N:
		hm.resize(SAND_N * SAND_N)
	hm.fill(BASE)
	if ww.size() != SAND_N * SAND_N * 2:
		ww.resize(SAND_N * SAND_N * 2)
		_pool_of.resize(SAND_N * SAND_N)
	ww.fill(0)
	_pool_of.fill(0)
	pools.clear()
	if _img == null:
		_img = Image.create_from_data(SAND_N, SAND_N, false, Image.FORMAT_R8, hm)
		_tex = ImageTexture.create_from_image(_img)
		_wimg = Image.create_from_data(SAND_N, SAND_N, false, Image.FORMAT_RG8, ww)
		_wtex = ImageTexture.create_from_image(_wimg)
		_make_sand_node()
	_sand_dirty = true
	_water_dirty = true
	_sand_mat.set_shader_parameter("sand", floor_col)
	_shade_sand()


## The sand's disc: one textured polygon under everything the level draws, over the baked scenery, which now only
## keeps the ring outside the sand (boards, trays, rim).
## Speed (31 Dec 2026: Free play ran at 53-55 fps on the table, the GPU at its limit): the shader (five texture reads
## a pixel) used to shade the whole disc every frame. Now, while the sand or the water is changing, the disc is shaded
## live as before; once nothing has changed for SAND_STILL frames, the shader shades it once into a picture (_sand_vp,
## at SAND_BAKE of the screen's size: the heights are only 192 cells across, so it looks the same) and the disc shows
## that picture (one read a pixel) until the sand changes again. Still frames are cheap; digging frames cost what they
## did. (Making the picture in every changing frame was tried first: it cost a little more than shading live while
## one finger kept digging.)
const SAND_BAKE := 0.75
const SAND_PAD := 4.0              # game pixels of sand shaded past the disc's edge, so its edge pixels have sand
const SAND_STILL := 20             # frames with no change before the sand is shown from its picture (a third of a second)
## The table's GPU driver stalls once, for a whole frame (16 ms), when a texture that sat still starts changing
## every frame: the sand's at the first groove, the water's at the first pour (31 Dec 2026, timed on the table). So
## both are sent to the GPU every frame for the first SAND_WARM frames, while the place opens (a hitch there is fine);
## after that they changed often enough and the driver doesn't stall in play.
const SAND_WARM := 40
var _sand_warm := SAND_WARM

func _make_sand_node() -> void:
	_sand_vp = SubViewport.new()
	_sand_vp.disable_3d = true
	_sand_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED   # made when the sand is still (_process)
	add_child(_sand_vp)
	_sand_shade = Polygon2D.new()
	_sand_shade.texture = _tex
	_sand_shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 96:
		var p := CENTRE + Vector2.from_angle(i * TAU / 96.0) * (SAND_R + SAND_PAD)
		pts.append(p)
		uv.append((p - _origin) / CELL)
	_sand_shade.polygon = pts
	_sand_shade.uv = uv
	_sand_mat = ShaderMaterial.new()
	_sand_mat.shader = preload("res://shaders/sand.gdshader")
	_sand_mat.set_shader_parameter("texel", 1.0 / SAND_N)
	_sand_mat.set_shader_parameter("cushion_r", CUSHION_R)
	_sand_mat.set_shader_parameter("sand_r", SAND_R)
	_sand_mat.set_shader_parameter("water", _wtex)
	_sand_shade.material = _sand_mat
	_sand_vp.add_child(_sand_shade)
	_sand = Polygon2D.new()
	_sand.show_behind_parent = true
	_sand.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var disc := PackedVector2Array()
	_sand_uv_live.clear()
	for i in 96:
		var p := CENTRE + Vector2.from_angle(i * TAU / 96.0) * SAND_R
		disc.append(p)
		_sand_uv_live.append((p - _origin) / CELL)
	_sand.polygon = disc
	add_child(_sand)
	move_child(_sand, scenery.get_index() + 1)
	scenery.ring = Vector2(SAND_R - 2.0, 548.0)
	scenery.rebake()
	get_viewport().size_changed.connect(_size_sand)
	_size_sand()


## The sand's picture at SAND_BAKE of the screen's real pixels (the window's, or the pixel look's art pixels).
func _size_sand() -> void:
	var win := get_viewport().get_visible_rect().size   # the game's size (1080 x 1080)
	var screen := Vector2(get_viewport().get_texture().get_size())
	var k := maxf(0.25, minf(screen.x / win.x, screen.y / win.y)) * SAND_BAKE   # picture pixels per game pixel
	var side := 2.0 * (SAND_R + SAND_PAD)
	_sand_vp.size = Vector2i.ONE * ceili(side * k)
	var corner := CENTRE - Vector2.ONE * (SAND_R + SAND_PAD)
	_sand_vp.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, -corner * k)
	_sand_uv_pic.clear()
	for p in _sand.polygon:
		_sand_uv_pic.append((p - corner) * k)   # Polygon2D's uv is in the texture's pixels
	_shade_sand()


## The sand or the water changed: shade the disc live until it has been still for SAND_STILL frames.
func _shade_sand() -> void:
	_sand_still = 0
	if _sand != null and _sand.material == null:
		_show_sand(true)


## The disc shaded live (the heights through the shader) or shown from its picture.
func _show_sand(live: bool) -> void:
	_sand.texture = _tex if live else _sand_vp.get_texture()
	_sand.material = _sand_mat if live else null
	_sand.uv = _sand_uv_live if live else _sand_uv_pic


func _process(delta: float) -> void:
	if _sand_warm > 0 and _tex != null:   # (see SAND_WARM)
		_sand_warm -= 1
		_tex.update(_img)
		_wtex.update(_wimg)
		_shade_sand()
	super(delta)
	if _sand_vp != null and _sand_still >= 0:
		_sand_still += 1
		if _sand_still >= SAND_STILL:
			# The picture is made this frame, before the screen is drawn (Godot draws a SubViewport first), so the disc
			# shows it from this frame on.
			_sand_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
			_show_sand(false)
			_sand_still = -1


## Whether p is on open sand (off the cushion and the frame), `pad` in from both.
static func on_sand(p: Vector2, pad := 0.0) -> bool:
	var r := p.distance_to(CENTRE)
	return r > CUSHION_R + pad and r < SAND_R - pad


func height_at(p: Vector2) -> int:
	var c := (p - _origin) / CELL
	return hm[clampi(int(c.y), 0, SAND_N - 1) * SAND_N + clampi(int(c.x), 0, SAND_N - 1)]


## How the sand slopes at p (height per px, uphill).
func slope_at(p: Vector2) -> Vector2:
	var c := (p - _origin) / CELL
	var x := clampi(int(c.x), 1, SAND_N - 2)
	var y := clampi(int(c.y), 1, SAND_N - 2)
	var i := y * SAND_N + x
	return Vector2(hm[i + 1] - hm[i - 1], hm[i + SAND_N] - hm[i - SAND_N]) / (2.0 * CELL)


# ---------------------------------------------------------------- the water

const NEAR4 := [-1, 1, -SAND_N, SAND_N]
const NEAR8 := [-1, 1, -SAND_N, SAND_N, -SAND_N - 1, -SAND_N + 1, SAND_N - 1, SAND_N + 1]


## The height map's cell at p (clamped to the map), and the middle of cell i.
func cell_at(p: Vector2) -> int:
	var c := (p - _origin) / CELL
	return clampi(int(c.y), 0, SAND_N - 1) * SAND_N + clampi(int(c.x), 0, SAND_N - 1)


func cell_pos(i: int) -> Vector2:
	return _origin + Vector2(i % SAND_N + 0.5, i / SAND_N + 0.5) * CELL


## How wet the sand at p is (0 dry .. 255).
func wet_at(p: Vector2) -> int:
	return ww[cell_at(p) * 2]


## How deep the water at p is (the water picture's byte: 0 none .. 255).
func water_at(p: Vector2) -> int:
	return ww[cell_at(p) * 2 + 1]


## Wets the sand round p (radius r), up to `add` wetter in the middle.
func _wet(p: Vector2, r: float, add: int) -> void:
	var c := (p - _origin) / CELL
	var rc := r / CELL
	var rc2 := rc * rc
	for y in range(maxi(0, int(c.y - rc)), mini(SAND_N - 1, int(c.y + rc)) + 1):
		var dy := y + 0.5 - c.y
		var row := y * SAND_N
		for x in range(maxi(0, int(c.x - rc)), mini(SAND_N - 1, int(c.x + rc)) + 1):
			var dx := x + 0.5 - c.x
			var d2 := dx * dx + dy * dy
			if d2 < rc2:
				var j := (row + x) * 2
				ww[j] = mini(255, ww[j] + int(add * (1.0 - d2 / rc2)) + 1)
	_water_dirty = true


## Water poured at p finds its way: downhill cell by cell (leaving a wet trail) into the pool it reaches, or a new
## pool at the bottom of a hole or groove. On flat sand it just soaks in, wetting a wider patch.
func _flow(p: Vector2, amount: float) -> void:
	var i := cell_at(p)
	var spread := 0
	for s in WALK_STEPS:
		ww[i * 2] = maxi(ww[i * 2], 230)
		if _pool_of[i] != 0:
			break
		var x := i % SAND_N
		var y := i / SAND_N
		if x < 2 or y < 2 or x > SAND_N - 3 or y > SAND_N - 3:
			break
		var best := i
		var best_h: int = hm[i]
		for o in NEAR8:
			if hm[i + o] < best_h:
				best_h = hm[i + o]
				best = i + o
		if best == i and spread < 3:   # level here: the water spreads a little (2 cells round) and runs on if it can
			spread += 1
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var j := i + dy * SAND_N + dx
					if hm[j] < best_h:
						best_h = hm[j]
						best = j
		if best == i:
			break
		i = best
	_water_dirty = true
	var pl := _pool(_pool_of[i])
	if pl.is_empty():
		if hm[i] >= BASE - 6 or pools.size() >= MAX_POOLS or not on_sand(cell_pos(i), 6.0):
			_wet(cell_pos(i), 26.0, 50)   # nowhere to collect: it soaks in
			return
		pl = {"id": _new_pool_id(), "cell": i, "level": hm[i] + 0.5, "vol": 0.0, "cells": PackedInt32Array(),
			"paint_in": 0.0, "fed": 0.0, "centre": cell_pos(i), "reach": CELL * 2.0, "filled": false}
		pools.append(pl)
	pl["vol"] += amount
	pl["fed"] = 0.3
	pl["paint_in"] = minf(pl["paint_in"], POOL_PAINT)
	_sfx("plip", 0.9 + 0.3 * randf(), 0.4)


func _pool(id: int) -> Dictionary:
	if id != 0:
		for pl in pools:
			if pl["id"] == id:
				return pl
	return {}


func _new_pool_id() -> int:
	var used := pools.map(func(pl): return pl["id"])
	for id in range(1, 256):
		if not id in used:
			return id
	return 255


## The sand changed round p: pools near it are redrawn soon (the water finds its new shape).
func _sand_changed(p: Vector2, r: float) -> void:
	for pl in pools:
		if p.distance_to(pl["centre"]) < r + float(pl["reach"]):
			pl["paint_in"] = minf(pl["paint_in"], 0.1)


## Rolls from cell i down to the lowest cell near it (the sand under a pool may have changed).
func _settle(i: int) -> int:
	for s in 12:
		var x := i % SAND_N
		var y := i / SAND_N
		if x < 1 or y < 1 or x > SAND_N - 2 or y > SAND_N - 2:
			return i
		var best := i
		for o in NEAR8:
			if hm[i + o] < hm[best]:
				best = i + o
		if best == i:
			return i
		i = best
	return i


## Redraws one pool: floods from its lowest cell over every connected cell under its level (meeting another pool, it
## takes it in), then moves the level toward holding its water. Full to the brim, the rest soaks in. Gone once its
## water has soaked away. Loops only, no calls a cell (GDScript on the table is slow).
func _paint_pool(pl: Dictionary) -> void:
	var id: int = pl["id"]
	for i in pl["cells"]:
		if _pool_of[i] == id:
			_pool_of[i] = 0
			ww[i * 2 + 1] = 0
	_water_dirty = true
	var m := _settle(pl["cell"])
	pl["cell"] = m
	var other := _pool(_pool_of[m])
	if not other.is_empty():   # it ran into another pool: one pool now
		other["vol"] += pl["vol"]
		other["paint_in"] = 0.0
		pools.erase(pl)
		return
	if pl["vol"] <= 0.0 or hm[m] >= BASE - 2:   # soaked away, or the hole is filled in
		pools.erase(pl)
		return
	var level: float = maxf(pl["level"], hm[m] + 0.5)
	var cells := PackedInt32Array([m])
	_pool_of[m] = id
	var cap := 0.0
	var full := false
	var k := 0
	var nn := SAND_N * SAND_N
	while k < cells.size():
		var i := cells[k]
		k += 1
		cap += level - hm[i]
		var x := i % SAND_N
		for o in NEAR4:
			if (o == -1 and x == 0) or (o == 1 and x == SAND_N - 1):
				continue
			var j: int = i + o
			if j < 0 or j >= nn or hm[j] >= level:
				continue
			var q: int = _pool_of[j]
			if q == id:
				continue
			if q != 0:   # another pool's water: it joins this one
				var op := _pool(q)
				for c in op["cells"]:
					if _pool_of[c] == q:
						_pool_of[c] = 0
						ww[c * 2 + 1] = 0
				pl["vol"] += op["vol"]
				pools.erase(op)
			if cells.size() >= POOL_CELLS:
				full = true
				continue
			_pool_of[j] = id
			cells.append(j)
	var x0 := SAND_N
	var x1 := 0
	var y0 := SAND_N
	var y1 := 0
	for i in cells:
		ww[i * 2 + 1] = mini(255, int((level - hm[i]) * DEPTH_SCALE))
		ww[i * 2] = 255
		var x := i % SAND_N
		var y := i / SAND_N
		x0 = mini(x0, x)
		x1 = maxi(x1, x)
		y0 = mini(y0, y)
		y1 = maxi(y1, y)
	var err: float = pl["vol"] - cap
	if err > 0.0 and (full or level >= BASE - 1.0):
		pl["vol"] = cap   # full to the brim: the rest soaks into the sand round it
		pl["filled"] = true
	else:
		level = clampf(level + clampf(err / maxf(cells.size(), 6.0), -2.0, 2.5), hm[m] + 0.5, BASE - 1.0)
	pl["level"] = level
	pl["cells"] = cells
	pl["centre"] = _origin + Vector2(x0 + x1 + 1, y0 + y1 + 1) * CELL * 0.5
	pl["reach"] = Vector2(x1 - x0 + 1, y1 - y0 + 1).length() * CELL * 0.5 + CELL
	pl["paint_in"] = POOL_PAINT if pl["fed"] > 0.0 or absf(err) > cells.size() * 2.0 else POOL_REST


## Every frame: held cans pour, pools soak away, and one pool (the most overdue) is redrawn.
func _step_water(delta: float) -> void:
	for c in tools_held:
		var tc := c as ToolCard
		if tc.kind != "can":
			continue
		var p := pour_spot(tc)
		var pour := tc.lifted and not tc.tweened and on_sand(p, 8.0)
		tc.pouring = pour   # (the card redraws itself when this changes: it is in its look)
		if not pour:
			continue
		played = true
		tc.pour_t += delta
		_wet(p, WET_R, int(700.0 * delta) + 1)
		if tc.pour_t >= POUR_EVERY:
			_flow(p, POUR * tc.pour_t)
			tc.pour_t = 0.0
		_sfx("pour", 0.9 + 0.2 * randf(), 0.22)
	var due: Dictionary = {}
	for pl in pools:
		pl["vol"] = maxf(0.0, pl["vol"] - SOAK * delta)
		pl["fed"] -= delta
		pl["paint_in"] -= delta
		if pl["paint_in"] <= 0.0 and (due.is_empty() or pl["paint_in"] < due["paint_in"]):
			due = pl
	if not due.is_empty():
		_paint_pool(due)


## Where a held can's water lands: ahead of its spout (the can is drawn with its top toward the middle).
func pour_spot(tc: Card) -> Vector2:
	return tc.position + POUR_AT.rotated(tc.rotation)


## Plays a sound, but not again within `gap` seconds (four kids drawing at once would otherwise be a roar).
func _sfx(sound: String, pitch := 1.0, gap := 0.05) -> void:
	if time < float(_sfx_gate.get(sound, -1.0)):
		return
	_sfx_gate[sound] = time + gap
	Sfx.play(sound, pitch)


## Digs a soft round bowl at p (radius r, its middle `low`, at most `step` deeper a stamp) and pushes the sand into a
## ridge round it (up to `ridge` higher a stamp, only on sand that isn't dug already, so a groove isn't filled back).
func _dig(p: Vector2, r: float, low: int, step: int, ridge: int) -> void:
	if not on_sand(p):
		return
	var c := (p - _origin) / CELL
	var rc := r / CELL
	var outer := rc * (1.9 if ridge > 0 else 1.0)
	var rc2 := rc * rc
	var o2 := outer * outer
	var x0 := maxi(0, int(c.x - outer))
	var x1 := mini(SAND_N - 1, int(c.x + outer))
	var y0 := maxi(0, int(c.y - outer))
	var y1 := mini(SAND_N - 1, int(c.y + outer))
	for y in range(y0, y1 + 1):
		var dy := y + 0.5 - c.y
		var row := y * SAND_N
		for x in range(x0, x1 + 1):
			var dx := x + 0.5 - c.x
			var d2 := dx * dx + dy * dy
			if d2 >= o2:
				continue
			var i := row + x
			var v: int = hm[i]
			if d2 < rc2:
				var floor_h := low + int((BASE - low) * d2 / rc2)
				if v > floor_h:
					v = maxi(floor_h, v - step)
			elif ridge > 0 and v >= BASE - 8:
				v = mini(HIGH, v + int(ridge * (1.0 - (sqrt(d2) - rc) / (outer - rc)) + 0.5))
			hm[i] = v
	_sand_dirty = true
	_sand_changed(p, r * 1.9)


## Raises a soft heap at p (radius r, `amount` higher in the middle).
func _pile(p: Vector2, r: float, amount: int) -> void:
	_shape(p, r, amount, 0.0)


## Brings the sand at p back toward flat (radius r, `strength` 0-1 of the way a stamp).
func _smooth(p: Vector2, r: float, strength: float) -> void:
	_shape(p, r, 0, strength)


## Every cell within r of p (k: 1 in the middle .. 0 at the edge): raised by amount * k, or (amount 0) brought
## `strength` of the way to flat (fully over the middle three quarters). One loop, no calls per cell: GDScript on the
## table is about 12x slower than on the PC.
func _shape(p: Vector2, r: float, amount: int, strength: float) -> void:
	var c := (p - _origin) / CELL
	var rc := r / CELL
	var rc2 := rc * rc
	for y in range(maxi(0, int(c.y - rc)), mini(SAND_N - 1, int(c.y + rc)) + 1):
		var dy := y + 0.5 - c.y
		var row := y * SAND_N
		for x in range(maxi(0, int(c.x - rc)), mini(SAND_N - 1, int(c.x + rc)) + 1):
			var dx := x + 0.5 - c.x
			var d2 := dx * dx + dy * dy
			if d2 >= rc2:
				continue
			var k := 1.0 - d2 / rc2
			var v: int = hm[row + x]
			if amount != 0:
				hm[row + x] = mini(HIGH, v + int(amount * k))
			else:
				hm[row + x] = v + int((BASE - v) * strength * minf(1.0, k * 2.0))
	_sand_dirty = true
	_sand_changed(p, r)


## One stamp of `tool` at p, moving along `dir`: what it does to the sand, castles and buried things there.
func _work(tool: String, p: Vector2, dir: Vector2) -> void:
	match tool:
		"finger":
			_dig(p, FINGER_R, 74, 30, 8)
			_touch_things(p, 0.05)
		"rake":
			if dir == Vector2.ZERO:
				return
			var side := dir.orthogonal()
			for o in RAKE_TEETH:
				_dig(p + side * o, 4.5, 96, 20, 3)
			_touch_things(p, 0.06)
		"smoother":
			_smooth(p, SMOOTH_R, 0.35)
			_touch_things(p, 0.05)


## A finger or tool passing p: castles right there are knocked down, and buried things near it come up a little.
func _touch_things(p: Vector2, dig: float) -> void:
	for cs in castles.duplicate():
		if p.distance_to(cs["pos"]) < CASTLE_HIT:
			_crumble(cs)
	for c in buried:
		var t := c as ThingCard
		if t.cover_to < 1.0 or t.cover >= 0.999:
			if p.distance_to(t.position) < UNCOVER_R:
				t.cover_to = maxf(0.0, minf(t.cover_to, t.cover) - dig)
				t.cover = minf(t.cover, t.cover_to + 0.05)
				_sfx("tink", 1.0 + (1.0 - t.cover_to) * 0.6, 0.2)   # higher as it comes nearer the top


## A stroke of `tool` (finger, rake, smoother) from where its last stamp was to p: stamps every FINGER_GAP px
## (RAKE_GAP for the rake).
func _stroke(t: Dictionary, p: Vector2, tool: String) -> void:
	var last: Vector2 = t["sand"]
	var d := last.distance_to(p)
	var gap := RAKE_GAP if tool == "rake" else FINGER_GAP
	if d < gap:
		return
	var dir := (p - last) / d
	for i in int(d / gap):
		last += dir * gap
		_work(tool, last, dir)
	t["sand"] = last
	played = true
	robot.look_at_pos = p
	if time >= float(t.get("sound_at", 0.0)):   # its scratching sound, a few times a second while it moves
		t["sound_at"] = time + (0.09 if tool == "finger" else 0.13)
		match tool:
			"finger":
				if water_at(p) > WADE:
					_sfx("splash", 1.5 + 0.2 * randf(), 0.12)
				elif wet_at(p) > WET_CASTLE:
					_sfx("squish", 1.0, 0.03)
				else:
					_sfx("sand", 1.0, 0.03)
			"rake":
				_sfx("rake", 1.0, 0.05)
			"smoother":
				_sfx("smooth", 1.0, 0.05)


func _spade(p: Vector2) -> void:
	_dig(p, 22.0, 26, 255, 0)
	var out := (p - CENTRE).normalized()
	_pile(p + out.orthogonal() * 46.0, 24.0, 70)
	for cs in castles.duplicate():
		if p.distance_to(cs["pos"]) < 34.0:
			_crumble(cs)
	for c in buried.duplicate():
		if p.distance_to(c.position) < UNCOVER_R:
			(c as ThingCard).cover_to = 0.0
	_sfx("dig", 0.85 if wet_at(p) > WET_CASTLE else 1.0)


func _bucket(p: Vector2) -> void:
	if castles.size() >= MAX_CASTLES:
		_crumble(castles[0])
	var wet := wet_at(p) >= WET_CASTLE and water_at(p) <= WADE   # wet sand (not under water) makes a better castle
	_smooth(p, 24.0, 1.0)
	castles.append({"pos": p, "rot": facing(p), "flag": -1, "colour": randi() % LOOP_COLOURS.size(),
		"flag_in": FLAG_AFTER, "age": 0.0, "wet": wet})
	_sfx("pat", 0.85 if wet else 1.0)
	robot.look_at_pos = p


## A castle falls into a heap of sand.
func _crumble(cs: Dictionary) -> void:
	castles.erase(cs)
	_pile(cs["pos"], 26.0, 55)
	ripples.append([cs["pos"], 0.0])
	_sfx("crumble", 0.9 + 0.2 * randf(), 0.08)


## Puts `c` under the sand at its place: at once (a level opening) or sinking in (dropped into a hole).
func _bury(c: ThingCard, now := false) -> void:
	things.erase(c)
	buried.append(c)
	c.state = "buried"
	c.cover_to = 1.0
	_smooth(c.target_pos, 26.0, 1.0)
	_pile(c.target_pos, 20.0, 26)
	_premake = true
	if now:
		c.cover = 1.0
		c.visible = false
		c.scale = Vector2.ONE * THING_SCALE


## A buried thing has been dug out: it pops up and joins the things on the sand.
func _dig_up(c: ThingCard) -> void:
	buried.erase(c)
	things.append(c)
	c.state = "thing"
	c.cover = 0.0
	c.cover_to = 0.0
	c.visible = true
	c.modulate = Color.WHITE
	c.scale = Vector2.ONE * THING_SCALE * 0.6
	c.target_scale = THING_SCALE
	c.squish(1.4)
	_smooth(c.target_pos, 22.0, 0.8)
	_sfx("sparkle", 1.0, 0.1)
	robot.look_at_pos = c.target_pos
	robot.set_mood("giggle", 0.6)
	regroup_in = minf(regroup_in, 0.15)
	played = true


## How unalike two things look to the robot: their features (colour, size, the set's clues), and further apart if
## they come from different games.
static func unlike(a: Dictionary, b: Dictionary) -> float:
	var fa := Things.features(a)
	var fb := Things.features(b)
	var s := 0.0
	for i in mini(fa.size(), fb.size()):
		s += (fa[i] - fb[i]) * (fa[i] - fb[i])
	var d := sqrt(s)
	if Things.KINDS[a["kind"]]["set"] != Things.KINDS[b["kind"]]["set"]:
		d += SET_APART
	return d


func thing_at(p: Vector2, except: Card = null) -> Card:
	var best: Card = null
	var best_d := Card.SIZE * THING_SCALE * 0.75
	for c in things:
		if c != except and c.position.distance_to(p) < best_d:
			best_d = c.position.distance_to(p)
			best = c
	return best


# ---------------------------------------------------------------- touches

## How near a finger must be to pick each up: close, so a finger on the sand between things draws instead.
func _grab_r(c: Card) -> float:
	if c is ThingCard:
		return Card.SIZE * THING_SCALE * 0.5 + 12.0
	if c is ToyCard:
		return 34.0
	return 40.0


func _card_at(p: Vector2) -> Card:
	var held := []
	for t in touches.values():
		if t["card"] != null:
			held.append(t["card"])
	var best: Card = null
	var best_d := INF
	for c in _grabbable():
		if c in held or c.tweened:
			continue
		var d := p.distance_to(c.position)
		if d <= _grab_r(c) and d < best_d:
			best_d = d
			best = c
	return best


## A poke only lands right on something: on open sand the finger draws.
func _poke_at(p: Vector2) -> bool:
	if on_sand(p) and not get_children().any(func(n): return n is Card and n.visible and n.position.distance_to(p) < 46.0):
		return false
	return super(p)


func _touch_down(index: int, p: Vector2) -> void:
	var i := stone_at(p)
	if i >= 0 and stage == "play":
		var s := StoneCard.new()   # a stone to carry: the one round the robot stays for the next player
		s.reaction = stone_reaction(i)
		s.item = {"kind": ""}
		s.position = p   # right under the finger, so it is always the one picked up
		s.target_pos = p
		s.snap_rotation(facing(p))
		s.state = "stone"
		s.target_scale = 1.0
		add_child(s)
		stones.append(s)
		stone_wobble[i] = 0.3
	var tl := tool_at(p)
	if tl >= 0 and stage == "play":
		var tc := ToolCard.new()   # a copy of the tool: the tray keeps its own
		tc.kind = TOOLS[tl % 10]
		tc.item = {"kind": ""}
		tc.position = p
		tc.target_pos = p
		tc.snap_rotation(facing(p))
		tc.state = "tool"
		add_child(tc)
		tools_held.append(tc)
	super(index, p)
	var t: Dictionary = touches.get(index, {})
	if t.is_empty():
		return
	if t.get("free", false) and on_sand(p, 4.0) and stage == "play":
		# a finger on open sand: it draws (no tap ripple: the groove is the answer)
		if not ripples.is_empty():
			ripples.pop_back()
		t["sand"] = p
		_work("finger", p, Vector2.ZERO)
		played = true
	elif t["card"] is ToolCard:
		t["sand"] = p


func _touch_move(index: int, p: Vector2) -> void:
	super(index, p)
	var t: Dictionary = touches.get(index, {})
	if t.is_empty() or t["ignored"] or not t.has("sand"):
		return
	var c: Card = t["card"]
	if c == null:
		_stroke(t, p, "finger")
	elif c is ToolCard and is_instance_valid(c) and c.kind in ["rake", "smoother"]:
		_stroke(t, p, c.kind)


func _touch_up(index: int, p: Vector2, canceled: bool) -> void:
	var t: Dictionary = touches.get(index, {})
	var c: Variant = t.get("card")
	if c is ToyCard and is_instance_valid(c) and c.kind == "ball" and time - float(t["vel_at"]) < 0.12:
		c.vel = (t["vel"] as Vector2).limit_length(BALL_MAX * 3.0) * 0.3   # a little throw
	super(index, p, canceled)


func _grabbable() -> Array[Card]:
	var out: Array[Card] = []
	for c in stones:
		if not c.tweened:
			out.append(c)
	for c in tools_held:
		if not c.tweened:
			out.append(c)
	for c in things:
		if not c.tweened:
			out.append(c)
	for c in toys:
		if not c.tweened:
			out.append(c)
	return out


func _on_hold(p: Vector2) -> void:
	robot.look_at_pos = p


func _drop(c: Card, _b: int) -> void:
	played = true
	if c is StoneCard:
		stones.erase(c)
		var t := thing_at(c.target_pos)
		if t != null:
			teach(t, c.reaction)
		else:
			Sfx.play("back", 0.9)
		_vanish(c)
		return
	if c is ToolCard:
		tools_held.erase(c)
		var p := c.target_pos
		if on_sand(p, 24.0):
			if c.kind == "bucket":
				_bucket(p)
			elif c.kind == "spade":
				_spade(p)
		if c.kind in ["rake", "smoother", "can"]:
			Sfx.play("back", 1.1)
		_vanish(c)
		return
	if c is ToyCard:
		var toy := c as ToyCard
		var r := toy.target_pos.distance_to(CENTRE)
		if r > SAND_R - 8.0:   # let go over the boards: back to its tray
			_to_tray(toy)
			Sfx.play("back", 1.0)
			return
		var d := toy.target_pos - CENTRE
		toy.target_pos = CENTRE + d.normalized() * clampf(r, CUSHION_R + 26.0, SAND_R - 26.0)
		toy.out = true
		toy.resting = false
		toy.slow = 0.0
		toy.turning = false
		toy.wading = water_at(toy.target_pos) > WADE
		if toy.wading:
			_sfx("splash", 1.0, 0.15)
		toy.heading = toy.rotation - PI / 2.0
		if toy.kind == "car" and height_at(toy.target_pos) <= GROOVE_H:
			toy.heading = _groove_way(toy.target_pos, toy.heading)
			Sfx.play("boop", 1.3)
		return
	var tc := c as ThingCard
	tc.state = "thing"
	if on_sand(tc.target_pos, 8.0) and height_at(tc.target_pos) < HOLE_H:   # dropped into a hole: buried
		_bury(tc)
		_sfx("bury")
		return
	var dd := tc.target_pos - CENTRE
	tc.target_pos = CENTRE + dd.normalized() * clampf(dd.length(), FIELD_IN - 15.0, FIELD_OUT + 20.0)
	tc.target_rot = facing(tc.target_pos)
	tc.target_scale = THING_SCALE
	regroup_in = minf(regroup_in, 0.15)


## A carried stone or tool goes once it is let go (the one in the tray, or round the robot, stays).
func _vanish(c: Card) -> void:
	var tw := create_tween()
	c.tweened = true
	tw.tween_property(c, "scale", Vector2.ONE * 0.05, 0.2)
	tw.tween_callback(c.queue_free)


# ---------------------------------------------------------------- teaching reactions

## A kid gives `t` a reaction. The robot then guesses for every thing nobody taught: the reaction of the taught
## thing it looks most like, if that one looks alike enough (else no reaction).
func teach(t: ThingCard, what: String) -> void:
	t.reaction = what
	t.taught = true
	goal_reached()
	t.next_reaction = ""
	t.guess_in = -1.0
	t.squish(1.2)
	Sfx.play("happy", 1.0)
	robot.set_mood("think", 0.8)
	robot.look_at_pos = t.position
	var taught: Array = things.filter(func(c): return c.taught)
	if taught.size() >= 3:   # never won, so the robot's lesson comes once the kids have taught it a few things
		var shown: Array = taught.slice(0, 4).map(func(c): return c.item)
		talk_lesson(talk_key(), func(ci: CanvasItem, at: Vector2, r: float):
			for i in shown.size():
				Items.stamp(ci, shown[i], at + Vector2.from_angle(-PI / 2.0 + i * TAU / shown.size()) * r * 0.48, r * 0.24))
	var changes := []
	for c in things:
		if c.taught:
			continue
		var best := ""
		var best_d := SPREAD_MAX
		for e in taught:
			var d := unlike(c.item, e.item)
			if d < best_d:
				best_d = d
				best = e.reaction
		if best != c.reaction or c.guess_in >= 0.0:
			changes.append([best_d, c, best])
	changes.sort_custom(func(a, b): return a[0] < b[0])   # the most alike first
	for i in changes.size():
		var c: ThingCard = changes[i][1]
		c.next_reaction = changes[i][2]
		c.guess_in = 0.6 + i * SPREAD_STEP


## The robot's guess for `c` (what teach() worked out), for checks.
func guess_for(c: ThingCard) -> String:
	return c.next_reaction if c.guess_in >= 0.0 else c.reaction


# ---------------------------------------------------------------- the robot's live loops

## Groups of things that lie together and look alike: connected pieces of "near and alike" (each at least two).
func live_groups() -> Array:
	var free: Array = things.filter(func(c): return not c.lifted and not c.tweened)
	var seen := {}
	var out := []
	for c in free:
		if seen.has(c):
			continue
		var group := [c]
		seen[c] = true
		var k := 0
		while k < group.size():
			var a: Card = group[k]
			k += 1
			for b in free:
				if not seen.has(b) and a.target_pos.distance_to(b.target_pos) <= LINK and unlike(a.item, b.item) < ALIKE:
					seen[b] = true
					group.append(b)
		if group.size() >= 2:
			out.append(group)
	return out


func _regroup() -> void:
	for key in loops_shown:
		loops_shown[key]["alive"] = false
	for g in live_groups():
		var ids := []
		var mid := Vector2.ZERO
		for c in g:
			ids.append(c.get_instance_id())
			mid += c.target_pos / g.size()
		ids.sort()
		var key := str(ids)
		var r := 0.0
		for c in g:
			r = maxf(r, c.target_pos.distance_to(mid))
		r += Card.SIZE * THING_SCALE * 0.5 + 22.0
		var set_name: String = Things.KINDS[g[0].item["kind"]]["set"]
		if not loops_shown.has(key):
			loops_shown[key] = {"centre": mid, "radius": r * 0.85, "alpha": 0.0,
				"colour": LOOP_COLOURS[maxi(0, sets.find(set_name)) % LOOP_COLOURS.size()]}
			if played:
				Sfx.play("pop", 0.7)
				robot.look_at_pos = mid
		loops_shown[key]["alive"] = true
		loops_shown[key]["to_centre"] = mid
		loops_shown[key]["to_radius"] = r


func _play_progress() -> bool:
	return played


## The tutorial hand helps until the kids have taught a reaction once. The guided round (BeltLevel.GUIDE_QUIET):
## first a finger drawing a gentle wave in the sand in front of the first kid (until anyone plays with anything), then
## the nearest stone carried onto the nearest thing; once a reaction is taught the robot copies it, and the hand is
## done.
func _hand_ready() -> bool:
	return super() and stage == "play" and not things.any(func(c): return c.taught)


func _guide_taught() -> bool:
	return things.any(func(c): return c.taught)


func _tutorial_move() -> Dictionary:
	if not played and not _demo_path.is_empty():
		return {"path": _demo_path}
	if not stones.is_empty():
		return {}
	var best := {}
	var best_d := INF
	for i in STONE_ANGLES.size():
		for c in things:
			if c.lifted or c.tweened:
				continue
			var d := stone_pos(i).distance_to(c.position)
			if d < best_d:
				best_d = d
				best = {"from": stone_pos(i), "to": c.position, "carry": _tut_stone.bind(i)}
	return best


## The guided round's first step: a gentle wave in the sand in front of the first kid, on open sand.
func _find_demo_path() -> Array:
	var seat: float = Players.seats[0]
	for r in [300.0, 340.0, 260.0, 380.0]:
		for k in [0, 1, -1, 2, -2, 3, -3]:
			var mid: float = seat + k * 0.14
			var pts := []
			for j in 7:
				var u := (j / 6.0 - 0.5) * 0.5
				pts.append(CENTRE + Vector2.from_angle(mid + u) * (r + 16.0 * sin(j * PI / 3.0)))
			var clear := true
			for p in pts:
				for c in things + buried:
					if (p as Vector2).distance_to(c.target_pos) < 58.0:
						clear = false
			if clear:
				return pts
	return []


## A faded stone for the tutorial hand to carry (the same as the one a finger takes from stone `i`).
func _tut_stone(i: int) -> Card:
	var s := StoneCard.new()
	s.reaction = stone_reaction(i)
	s.item = {"kind": ""}
	s.state = "stone"
	s.snap_rotation(facing(stone_pos(i)))
	return s


func _play_step(delta: float) -> void:
	for i in stone_wobble.size():
		stone_wobble[i] = maxf(0.0, stone_wobble[i] - delta)
	regroup_in -= delta
	if regroup_in <= 0.0:
		regroup_in = REGROUP_EVERY
		_regroup()
	var k := 1.0 - exp(-5.0 * delta)
	for key in loops_shown.keys():
		var lp: Dictionary = loops_shown[key]
		if lp["alive"]:
			lp["centre"] = (lp["centre"] as Vector2).lerp(lp["to_centre"], k)
			lp["radius"] = lerpf(lp["radius"], lp["to_radius"], k)
		lp["alpha"] = move_toward(lp["alpha"], 1.0 if lp["alive"] else 0.0, delta * 2.5)
		if not lp["alive"] and lp["alpha"] <= 0.0:
			loops_shown.erase(key)
	# The robot's guesses appear one by one; and every thing does its reaction, slowly.
	for c in things:
		var t := c as ThingCard
		if t.guess_in >= 0.0:
			t.guess_in -= delta
			if t.guess_in < 0.0:
				t.reaction = t.next_reaction
				t.squish(0.8)
				Sfx.play("pop", 1.2)
				robot.look_at_pos = t.position
		if t.lifted or t.tweened:
			continue
		var base := facing(t.target_pos)
		var s := THING_SCALE
		match t.reaction:
			"dance":
				base += 0.18 * sin(time * TAU * 0.6 + t.phase)
			"spin":
				base += fmod(time * TAU / 5.0 + t.phase, TAU)
			"nap":
				base += 0.15
				s *= 1.0 + 0.03 * sin(time * 1.5 + t.phase)
		t.target_rot = base
		t.target_scale = s
	_step_buried(delta)
	_step_castles(delta)
	for c in toys:
		var toy := c as ToyCard
		if toy.out and not toy.lifted and not toy.tweened:
			if toy.kind == "car":
				_drive(toy, delta)
			else:
				_roll(toy, delta)
	_step_water(delta)
	if _sand_dirty:   # the sand changed: send it to the GPU, once a frame
		_sand_dirty = false
		_img.set_data(SAND_N, SAND_N, false, Image.FORMAT_R8, hm)
		_tex.update(_img)
		_shade_sand()
	if _water_dirty:   # and the water
		_water_dirty = false
		_wimg.set_data(SAND_N, SAND_N, false, Image.FORMAT_RG8, ww)
		_wtex.update(_wimg)
		_shade_sand()


## Buried things: sinking in, or coming up as the sand over them is rubbed away (seen through the sand, faintly).
func _step_buried(delta: float) -> void:
	for c in buried.duplicate():
		var t := c as ThingCard
		t.cover = move_toward(t.cover, t.cover_to, delta * (2.0 if t.cover_to >= 1.0 else 3.0))
		if t.cover_to < 1.0 and t.cover <= DUG_AT:
			_dig_up(t)
			continue
		var a := clampf((1.0 - t.cover) * 1.3, 0.0, 1.0)
		t.visible = a > 0.02
		t.modulate = Color(floor_col.lerp(Color.WHITE, a * 0.6), a * 0.85)


func _step_castles(delta: float) -> void:
	for cs in castles:
		cs["age"] += delta
		if cs["flag"] < 0:
			cs["flag_in"] -= delta
			if cs["flag_in"] <= 0.0:
				cs["flag"] = cs["colour"]
				_sfx("flag", 0.95 + 0.1 * randf(), 0.05)


## A car in a groove drives along it, steering toward the deepest way ahead; where the groove ends it turns round,
## slowly. Off a groove it rests.
func _drive(t: ToyCard, delta: float) -> void:
	var p := t.target_pos
	if height_at(p) > GROOVE_H:
		return
	var best_a := t.heading
	var best_h := 999
	for o in [0.0, -0.35, 0.35, -0.7, 0.7]:
		var q := p + Vector2.from_angle(t.heading + o) * CAR_LOOK
		if not on_sand(q, 12.0):
			continue
		var h := height_at(q) + int(absf(o) * 12.0)   # straight on, if it's as good
		if h < best_h:
			best_h = h
			best_a = t.heading + o
	var ahead := t.heading
	if best_h <= GROOVE_H:
		ahead = lerp_angle(t.heading, best_a, 1.0 - exp(-6.0 * delta))
	var wade := _wade(t)
	var np := p + Vector2.from_angle(ahead) * CAR_SPEED * (CAR_WADE if wade else 1.0) * delta
	if best_h > GROOVE_H or height_at(np) > GROOVE_H - 4:   # the groove ends (or bends too sharply): turn round
		t.heading += CAR_TURN * delta
		if not t.turning:
			t.turning = true
			_sfx("honk", 0.9 + 0.08 * t.colour, 0.3)   # beep beep, turning round
	else:
		t.turning = false
		t.heading = ahead
		t.target_pos = np
		_bump_castles(np)
	t.target_rot = t.heading + PI / 2.0
	t.sound_in -= delta
	if t.sound_in <= 0.0:   # a soft putt-putt as it goes
		t.sound_in = 0.75
		_sfx("putt", (0.85 + 0.07 * t.colour) * (0.85 if wade else 1.0), 0.12)


## Whether toy t is in water now: going in, it splashes.
func _wade(t: ToyCard) -> bool:
	var w := water_at(t.target_pos) > WADE
	if w and not t.wading:
		_sfx("splash", 1.1 if t.kind == "car" else 1.3, 0.15)
	t.wading = w
	return w


## The way along the groove at p for a car just put down: of 16 ways round, the deepest one ahead, the nearest to
## the way it faces if two are as deep.
func _groove_way(p: Vector2, facing_a: float) -> float:
	var best := facing_a
	var best_h := INF
	for k in 16:
		var a := k * TAU / 16.0
		var q := p + Vector2.from_angle(a) * CAR_LOOK
		if not on_sand(q, 12.0):
			continue
		var h := height_at(q) + absf(angle_difference(a, facing_a)) * 4.0
		if h < best_h:
			best_h = h
			best = a
	return best


## A ball rolls down the slope it is on (grooves, heaps, holes), slowing down, and bounces softly off the frame and
## the cushion. Slow for a moment, it settles (the sand is in cells, so the bottom of a hole is never quite flat) and
## stays put until the sand under it gets clearly steeper (a kid digs beside it).
func _roll(t: ToyCard, delta: float) -> void:
	var p := t.target_pos
	var acc := -slope_at(p) * BALL_G
	if t.resting:
		if acc.length() < BALL_KICK:
			return
		t.resting = false
	if t.vel.length() < 6.0 and acc.length() < BALL_START:
		t.vel = Vector2.ZERO
		t.resting = true
		return
	t.slow = t.slow + delta if t.vel.length() < 12.0 else 0.0
	if t.slow > BALL_SETTLE:
		t.vel = Vector2.ZERO
		t.slow = 0.0
		t.resting = true
		return
	var wade := _wade(t)
	t.vel = (t.vel + acc * delta) * exp(-(BALL_FRICTION + (BALL_WADE if wade else 0.0)) * delta)
	t.vel = t.vel.limit_length(BALL_MAX)
	var np := p + t.vel * delta
	var d := np - CENTRE
	var r := d.length()
	var n := d / maxf(r, 0.001)
	if r > SAND_R - BALL_R - 4.0 and t.vel.dot(n) > 0.0:
		if t.vel.dot(n) > 25.0:
			_sfx("bonk", 0.9 + 0.08 * t.colour, 0.12)
		t.vel -= 1.6 * t.vel.dot(n) * n
		np = CENTRE + n * (SAND_R - BALL_R - 4.0)
	elif r < CUSHION_R + BALL_R + 4.0 and t.vel.dot(n) < 0.0:
		if t.vel.dot(n) < -25.0:
			_sfx("bonk", 1.0 + 0.08 * t.colour, 0.12)
		t.vel -= 1.6 * t.vel.dot(n) * n
		np = CENTRE + n * (CUSHION_R + BALL_R + 4.0)
	t.sound_in -= delta
	if t.sound_in <= 0.0 and t.vel.length() > 50.0 and not wade:   # rolling fast: a soft rumble on the sand
		t.sound_in = 0.3
		_sfx("roll", 0.8 + t.vel.length() / BALL_MAX * 0.5, 0.1)
	t.target_pos = np
	t.roll += t.vel.length() * delta / BALL_R
	t.target_rot = facing(np) + t.roll
	_bump_castles(np)


func _bump_castles(p: Vector2) -> void:
	for cs in castles.duplicate():
		if p.distance_to(cs["pos"]) < CASTLE_HIT + 6.0:
			_crumble(cs)


# ---------------------------------------------------------------- drawing

## The still scenery, drawn once per look (BeltLevel.scenery): the table, the floorboards, the sand tray's wooden
## frame and every kid's tray with its tools. The sand inside is its own layer (_sand), so the baked picture is only
## the ring outside it.
func _paint_scenery() -> void:
	draw_table(Color("f3e9dc"))
	# Floorboards between the sand and the rim: plank seams that point at the centre, and the odd short joint.
	cv.draw_arc(CENTRE, (SAND_R + TABLE_R - 20.0) / 2.0, 0, TAU, 160, BOARDS, TABLE_R - 20.0 - SAND_R + 2.0)
	for k in 40:
		var a := k * TAU / 40.0
		cv.draw_line(CENTRE + Vector2.from_angle(a) * (SAND_R + 2.0), CENTRE + Vector2.from_angle(a) * (TABLE_R - 20.0), BOARDS.darkened(0.07), 2.0)
		var rj := SAND_R + 18.0 + 22.0 * absf(sin(k * 2.7))
		cv.draw_arc(CENTRE, rj, a, a + TAU / 40.0, 4, BOARDS.darkened(0.06), 2.0)
	cv.draw_arc(CENTRE, TABLE_R - 24.0, 0, TAU, 160, Color(THEME, 0.55), 4.0)   # world 15's peach, inside the rim
	# The sand tray's frame: a wooden edge round the sand.
	cv.draw_arc(CENTRE, SAND_R + 4.0, 0, TAU, 160, Color("d6b48a"), 12.0)
	cv.draw_arc(CENTRE, SAND_R + 10.0, 0, TAU, 160, Color("c29f76"), 2.0)
	# Every kid's tray: a wooden board with a hollow for each slot, the tools lying in the first four.
	for s in Players.count:
		var a0 := _slot_angle(s, 0, tray_off) - SLOT_STEP * 0.55
		var a1 := _slot_angle(s, SLOTS.size() - 1, tray_off) + SLOT_STEP * 0.55
		cv.draw_arc(CENTRE, TRAY_R, a0, a1, 32, Color("dcc09a"), 62.0)
		cv.draw_circle(CENTRE + Vector2.from_angle(a0) * TRAY_R, 31.0, Color("dcc09a"))
		cv.draw_circle(CENTRE + Vector2.from_angle(a1) * TRAY_R, 31.0, Color("dcc09a"))
		for k in SLOTS.size():
			var p := slot_pos(s, k)
			cv.draw_circle(p, TOOL_SIZE + 2.0, Color("cfb18a"))
			if k < TOOLS.size():
				cv.draw_set_transform(p, facing(p), Vector2.ONE)
				Toys.tool(cv, TOOLS[k])
				cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The scenery also follows the run's sand colour and where the trays are.
func _scenery_key() -> Array:
	return super() + [floor_col, tray_off]


## What moves, every frame, over the sand: castles, glints over buried things, the robot's loops, the reaction stones
## (they wobble) and ripples. The first frames also make the pictures needed later in play (see _warm_pictures).
func _draw() -> void:
	if not _warmed or _premake:
		_warm_pictures()
	for cs in castles:   # each castle one picture (Stamp), popping up as it is made
		var pop := minf(1.0, 0.6 + float(cs["age"]) * 1.6)
		var wet: bool = cs.get("wet", false)
		Stamp.draw(cv, "free castle %d" % cs["flag"], Vector2(30, 40), Toys.castle.bind(cs["flag"]), cs["pos"],
			cs["rot"], Color(0.86, 0.8, 0.74) if wet else Color.WHITE, Vector2.ONE * pop * (1.35 if wet else 1.2))
	for c in buried:   # a slow, soft glint where something is buried (no flicker)
		var t := c as ThingCard
		if t.cover > 0.6:
			var a := 0.45 + 0.3 * sin(time * 2.0 + t.phase)
			Stamp.draw(cv, "free glint", Vector2(10, 10), Toys.glint, t.position + Vector2(18, -14).rotated(facing(t.position)),
				0.0, Color(1, 1, 1, a))
	for c in tools_held:   # a pouring can: a few drops falling from its spout to where the water lands
		var tc := c as ToolCard
		if tc.pouring:
			var from := tc.position + Vector2(17, -21).rotated(tc.rotation)
			var to := pour_spot(tc)
			for k in 3:
				var f := fposmod(time * 1.6 + k / 3.0, 1.0)
				cv.draw_circle(from.lerp(to, f), 3.0 - f, Color(0.62, 0.82, 0.9, 0.9 - 0.5 * f))
	for key in loops_shown:
		var lp: Dictionary = loops_shown[key]
		if lp["alpha"] > 0.0:
			_draw_soft_loop(lp["centre"], lp["radius"], Color(lp["colour"], 0.8 * float(lp["alpha"])), key.hash())
	for i in STONE_ANGLES.size():   # each stone one picture a frame (Stamp), wobbling as a whole
		var p := stone_pos(i)
		var what := stone_reaction(i)
		var w := sin(stone_wobble[i] * 24.0) * 0.2 * minf(stone_wobble[i], 1.0)
		Stamp.draw(cv, "free stone shadow %s" % what, Vector2(STONE_SIZE, STONE_SIZE + 4.0),
			Icons.stone.bind(what, true), p, facing(p) + w)
	draw_ripples()


## While the level opens: makes (see-through, kept) every picture play will need, so nothing is made during play (a
## hitch on the table): the held tools, castles with and without each flag, the glint, and the buried things' cards.
func _warm_pictures() -> void:
	Stamp.allow_more(24)
	if not _warmed:
		_warmed = true
		var clear := Color(1, 1, 1, 0)
		for k in TOOLS:
			_keep("free tool " + k, Vector2.ONE * (TOOL_SIZE + 4.0), Toys.tool.bind(k), clear)
		for f in range(-1, LOOP_COLOURS.size()):
			_keep("free castle %d" % f, Vector2(30, 40), Toys.castle.bind(f), clear)
		_keep("free glint", Vector2(10, 10), Toys.glint, clear)
		for c in REACTIONS:
			_keep("free stone %s" % c, Vector2.ONE * STONE_SIZE, Icons.stone.bind(c, false), clear)
	if _premake:
		_premake = false
		for c in buried:
			c.premake(self, c)


func _keep(key: String, half: Vector2, paint: Callable, clear: Color) -> void:
	Stamp.keep(key, self)
	if not Stamp.has(key):
		Stamp.draw(cv, key, half, paint, CENTRE, 0.0, clear)


var _loop_shapes := {}   # seed_no % 7 -> the loop's wobbly ring at radius 1 round (0, 0), made once


func _draw_soft_loop(c: Vector2, r: float, col: Color, seed_no: int) -> void:
	var sn := seed_no % 7
	if not _loop_shapes.has(sn):
		var unit := PackedVector2Array()
		for i in 49:
			var a := i * TAU / 48.0
			unit.append(Vector2.from_angle(a) * (1.0 + 0.035 * sin(a * 3.0 + sn * 1.3)))
		_loop_shapes[sn] = unit
	# moved and sized in one go (the line's width stays 7)
	cv.draw_polyline(Transform2D(0.0, Vector2(r, r), 0.0, c) * (_loop_shapes[sn] as PackedVector2Array), col, 7.0, true)
