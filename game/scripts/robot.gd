class_name Robot
extends Node2D
## The robot in the centre: the pebble bot, the game's mascot (README section 8).
## It turns to face whoever touched last, looks at cards, and shows what it remembers as a ring of small
## pictures: apple examples on the apple-basket side (left), not-apple examples on the other side (right).

const BODY_R := 78.0
const MEMORY_R := 138.0
const SLOT_GAP := 0.34
const SLOTS_EACH := 3      # empty slots shown on each side: how many examples of each kind the robot wants

const IDLE_AFTER := 2.5   # seconds with nothing going on before the robot starts doing little things by itself

var learner: Learner
var look_at_pos := Vector2.ZERO:  # in level coordinates. Setting it means something happened, so idle actions stop.
	set(v):
		look_at_pos = v
		_stop_idle_act()
var highlight := -1               # index of the remembered example being compared
## The remembered example that fooled it (the user, 29 Dec 2026, from test shots: after a wrong serve the robot says
## "It looked like this one!"): that picture is highlighted, with a soft ring that glows slowly, for WHY_SECONDS.
var why: Variant = null
var why_left := 0.0
const WHY_SECONDS := 3.5
var want_pulse := [false, false]  # pulse the empty slots on the apple / not-apple side
var want_each := SLOTS_EACH       # how many examples of each kind it wants (the empty slots it shows)
var _face_target := 0.0
var _face := 0.0
var _mood := "idle"
var _mood_left := 0.0
var _after := "idle"              # the mood that follows when this one runs out
var _bounce := 0.0
var _t := 0.0
var _blink := 2.5
# Idle actions, so the table feels alive while nobody is playing with the robot.
var _quiet := 0.0          # seconds since anything happened to the robot
var _act := ""             # glance, hum, antenna, polish ("" = none)
var _act_left := 0.0
var _act_at := Vector2.ZERO   # glance: where it looks (level coordinates)
var _act_slot := -1           # polish: which remembered example it polishes
var _next_act := 0.0
# Hidden surprises: poke it many times quickly and it gets dizzy. (A finger held on it makes it purr: the level does that.)
const DIZZY_POKES := 5           # this many pokes within DIZZY_WINDOW seconds
const DIZZY_WINDOW := 2.5
var _pokes := []                 # times of recent pokes
## The round is over: the remembered pictures parade around the robot (the done screen has no words).
var celebrate := false
var _parade := 0.0
## Which mascot this robot is (scripts/mascots.gd). "" = chosen in _ready from the level it belongs to.
var design := ""
var _squash := Vector2.ONE   # this frame's squash and turn, for the body stamp
var _turn := 0.0
var _face_xf := Transform2D()  # where the face is drawn this frame (the pebble's body, or another mascot's screen)
var _base := Transform2D()     # the body's turn and squash, so the face can be drawn on top of it
var _wiggle := 0.0             # this frame's wiggle (worked out in _pose)
var _pix: Node2D               # the pixel look's body (real pixel art, see _draw_pixel_body), under the face
# Sounds for moods, so every level gets them. Moods not listed are quiet.
const MOOD_SOUNDS := {"giggle": "boop", "dizzy": "dizzy", "happy": "happy", "dance": "tada", "oops": "oops",
	"think": "think", "yawn": "yawn", "purr": "purr"}


func _ready() -> void:
	if design == "":
		design = Mascots.for_level(get_parent())
	_pix = Node2D.new()
	_pix.show_behind_parent = true   # under the face (and the memory pictures, which sit round the robot)
	PixelArt.layer(_pix)   # sharp square pixels (smooth sampling made it blurry: the user, 28 Dec 2026)
	_pix.draw.connect(_draw_pixel_body)
	add_child(_pix)
	if PixelScreen.on:
		MascotPixels.prepare(design)   # built now, while the level opens, not during play
		if _pixel_pebble():
			# The pebble bot's too: its armless body and arm were built the first time it swung its arms (the dance
			# as the robot's turn starts in the fruit shop), a ~105 ms hitch on the table (29 Dec 2026).
			for kind in ["full", "armless", "bare", "arm"]:
				_pebble_pixels(kind)
			for col in [SUN, PEACH, SKY, Color("cdb98f")]:
				_pebble_pixels("bulb " + col.to_html())
			for col in [SUN, SKY]:
				_pebble_pixels("belly " + col.to_html())


func face_toward(pos: Vector2) -> void:
	_stop_idle_act()
	if pos.distance_to(position) > 20.0:
		_face_target = (pos - position).angle() - PI / 2.0


## Shows a mood. With seconds > 0 it lasts that long, then turns into `after` (e.g. "yawn" then "sleep").
## A "giggle" counts as a poke: the 5th quick poke makes the robot dizzy instead.
func set_mood(mood: String, seconds := 0.8, after := "idle") -> void:
	_stop_idle_act()
	if mood == "giggle":
		_pokes.append(_t)
		_pokes = _pokes.filter(func(at): return _t - at < DIZZY_WINDOW)
		if _pokes.size() >= DIZZY_POKES:
			_pokes.clear()
			mood = "dizzy"
			seconds = 2.2
	if mood == "giggle":
		# Press, press, press (docs/TOY-PLAY-IDEAS.md, D): each poke of a streak giggles a little higher and bounces
		# a little more, building up to the dizzy spell.
		Sfx.play("boop", 1.0 + 0.1 * (_pokes.size() - 1))
	elif mood != _mood and MOOD_SOUNDS.has(mood):
		Sfx.play(MOOD_SOUNDS[mood])
	_mood = mood
	_mood_left = seconds
	_after = after
	if mood in ["happy", "dance", "giggle"]:
		_bounce = 1.0
		_bounce_amount = 1.0 + (0.15 * (_pokes.size() - 1) if mood == "giggle" else 0.0)


# ---------------------------------------------------------------- the robot is a roly-poly toy (TOY-PLAY-IDEAS, H)
# A finger dragged on the robot tips it over, pivoting on its bottom like a roly-poly toy; let go and it rocks back
# upright, slowly, a few times less each time. Only the body's turn changes (no new pictures).
const LEAN_MAX := 0.42          # radians, as far as it tips
const LEAN_SPRING := 7.5        # rocks back at about 1.2 times a second ...
const LEAN_DAMP := 1.3          # ... settling in a couple of seconds
var _lean := 0.0
var _lean_vel := 0.0
var _lean_held := false
var _lean_to := 0.0
var _bounce_amount := 1.0


## A finger holding the robot is at `p` (level coordinates): it tips that way.
func lean_to(p: Vector2) -> void:
	var v := (p - position).rotated(-_face)   # in the robot's own frame: x is sideways
	_lean_to = clampf(v.x / (BODY_R * 2.0), -1.0, 1.0) * LEAN_MAX
	if not _lean_held:
		_lean_held = true
		_stop_idle_act()


## The finger let go: it rocks back upright.
func let_go() -> void:
	_lean_held = false


func lean() -> float:
	return _lean


func _process_lean(delta: float) -> void:
	if _lean_held:
		var k := 1.0 - exp(-10.0 * delta)
		var was := _lean
		_lean = lerpf(_lean, _lean_to, k)
		_lean_vel = (_lean - was) / maxf(delta, 0.001)
	elif _lean != 0.0 or _lean_vel != 0.0:
		_lean_vel += (-LEAN_SPRING * LEAN_SPRING * _lean - 2.0 * LEAN_DAMP * _lean_vel) * delta
		_lean += _lean_vel * delta
		if absf(_lean) < 0.002 and absf(_lean_vel) < 0.02:
			_lean = 0.0
			_lean_vel = 0.0


func mood() -> String:
	return _mood


## A poke on remembered picture i: it hops, and the robot looks at it.
func poke_memory(i: int) -> void:
	if learner == null or i < 0 or i >= learner.examples.size():
		return
	learner.examples[i]["poked"] = _t
	look_at_pos = position + memory_pos(i)
	Sfx.play("poke", 1.3)


## Which remembered picture is at `p` (level coordinates), or -1.
func memory_at(p: Vector2) -> int:
	if learner == null:
		return -1
	for i in learner.examples.size():
		if p.distance_to(position + memory_pos(i)) <= 28.0:
			return i
	return -1


func _process(delta: float) -> void:
	_t += delta
	_face = lerp_angle(_face, _face_target, 1.0 - exp(-4.0 * delta))
	_bounce = maxf(0.0, _bounce - delta * 2.5)
	_process_lean(delta)
	if _mood_left > 0.0:
		_mood_left -= delta
		if _mood_left <= 0.0:
			_mood = _after
	_blink -= delta
	if _blink < -0.12:
		_blink = randf_range(2.0, 4.5)
	_process_idle_act(delta)
	if why_left > 0.0:
		why_left -= delta
		if why_left <= 0.0:
			why = null
	_parade = _parade + delta * 0.9 if celebrate else 0.0
	_pose()
	queue_redraw()
	_pix.queue_redraw()


## The idle action the robot is doing right now ("" when none).
func idle_act() -> String:
	return _act


func _stop_idle_act() -> void:
	_quiet = 0.0
	_act = ""


func _process_idle_act(delta: float) -> void:
	_quiet += delta
	if _mood != "idle" or highlight >= 0:
		_stop_idle_act()
		return
	if _act != "":
		_act_left -= delta
		if _act == "polish" and (learner == null or _act_slot >= learner.examples.size()):
			_act_left = 0.0
		if _act_left <= 0.0:
			_act = ""
			_next_act = randf_range(2.0, 4.0)
		return
	if _quiet < IDLE_AFTER:
		return
	_next_act -= delta
	if _next_act <= 0.0:
		_start_idle_act()


func _start_idle_act() -> void:
	var acts := ["glance", "glance", "hum", "antenna"]
	if learner != null and not learner.examples.is_empty() and not celebrate:
		acts.append_array(["polish", "polish"])
	_act = acts.pick_random()
	match _act:
		"glance":
			# Turns to a random side of the table and looks at the belt there, so every side sees its face.
			_act_left = 1.8
			_act_at = position + Vector2.from_angle(randf() * TAU) * 380.0
			_face_target = (_act_at - position).angle() - PI / 2.0
		"hum":
			_act_left = 2.6
		"antenna":
			_act_left = 1.2
		"polish":
			_act_left = 1.8
			_act_slot = randi() % learner.examples.size()


## Where remembered example number i is drawn, relative to the robot.
func memory_pos(i: int) -> Vector2:
	var label: bool = learner.examples[i]["label"]
	var rank := 0
	var total := 0
	for j in learner.examples.size():
		if learner.examples[j]["label"] == label:
			if j < i:
				rank += 1
			total += 1
	return _slot_pos(label, rank, maxi(total, want_each))


func _slot_pos(label: bool, rank: int, total: int) -> Vector2:
	var centre_angle := PI if label else 0.0
	var a := centre_angle + (rank - (total - 1) / 2.0) * SLOT_GAP
	return Vector2.from_angle(a) * MEMORY_R


## This frame's wiggle, squash and turn (the face and the pixel body both use them).
func _pose() -> void:
	var wiggle := 0.0
	if _mood == "dance":
		wiggle = sin(_t * 9.0) * 0.25
	elif _mood == "giggle":
		wiggle = sin(_t * 22.0) * 0.12
	elif _mood in ["sleep", "stir"]:
		wiggle = sin(_t * 1.2) * 0.04
	elif _mood == "yawn":
		wiggle = sin(_t * 3.0) * 0.08
	elif _act == "hum":
		wiggle = sin(_t * 4.0) * 0.07
	elif _mood == "dizzy":
		wiggle = sin(_t * 7.0) * 0.35 * minf(1.0, _mood_left)
	elif _mood == "purr":
		wiggle = sin(_t * 2.5) * 0.06
	var squash := sin(_bounce * PI) * 0.12 * _bounce_amount
	_squash = Vector2(1.0 + squash, 1.0 - squash)
	_turn = _face + wiggle + _lean
	# Tipped (see lean_to): it turns about its bottom, not its middle, so it rocks like a roly-poly toy.
	var pivot := Vector2(0, BODY_R * 0.85).rotated(_face)
	_base = Transform2D(_turn, Vector2(1.0 + squash, 1.0 - squash), 0.0, pivot - pivot.rotated(_lean))
	_wiggle = wiggle


func _draw() -> void:
	_draw_memory()
	draw_set_transform_matrix(_base)
	_draw_body(_wiggle)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


var _mem_first: Variant = null   # the first remembered example when the memory pictures were last made (see below)


func _draw_memory() -> void:
	if learner == null:
		return
	var remembered := learner.examples.size()
	if remembered > 0 and not is_same(learner.examples[0], _mem_first):
		_mem_first = learner.examples[0]
		if remembered > 1:
			# A new round's examples, set all at once (as the round starts, where a hitch is allowed): each one's
			# picture and its highlighted one are made now, not when the robot first points at it during play (a
			# missed frame on the table, 29 Dec 2026).
			Stamp.allow_more(2 * remembered)
			for e in learner.examples:
				for hl in [false, true]:
					var pic := memory_pic(e["item"], e["label"], hl)
					if not Stamp.has(pic[0]):
						Stamp.draw(self, pic[0], pic[1], pic[2], Vector2.ZERO, 0.0, Color(1, 1, 1, 0))
					Stamp.keep(pic[0], self)
	for label in [true, false]:
		var n := learner.count(label)
		for s in range(n, want_each):   # empty slots still to fill
			var p := _slot_pos(label, s, want_each)
			var pulse: bool = want_pulse[0 if label else 1]
			var alpha := 0.35 + (0.3 * (0.5 + 0.5 * sin(_t * 5.0)) if pulse else 0.0)
			var side := _side_colour(label)   # one picture per colour, faded (Stamp)
			Stamp.draw(self, "robot slot %s" % side.to_html(), Vector2.ONE * 26.0, _paint_slot.bind(side), p, 0.0,
				Color(1, 1, 1, alpha))
	for i in learner.examples.size():
		var e: Dictionary = learner.examples[i]
		var p := memory_pos(i)
		if celebrate:
			# Parade: the pictures circle the robot, each hopping a little after the one before.
			p = p.rotated(_parade) * (1.0 + 0.08 * maxf(0.0, sin(_t * 8.0 - i * 0.7)))
		var age: float = e.get("age", 0.0)
		e["age"] = age + get_process_delta_time()
		var pop := clampf(age / 0.3, 0.0, 1.0)
		var poked := _t - float(e.get("poked", -9.0))
		var hop := sin(poked / 0.4 * PI) * 0.3 if poked < 0.4 else 0.0
		var is_why := why != null and is_same(e, why)
		var hl := i == highlight or is_why
		var r := 24.0 * (0.6 + 0.4 * pop) * (1.25 if hl else 1.0) * (1.0 + hop)
		# One picture a frame (Stamp), made at its full size and scaled while it pops in or hops.
		var pic := memory_pic(e["item"], e["label"], hl)
		Stamp.draw(self, pic[0], pic[1], pic[2], p, 0.0, Color.WHITE, Vector2.ONE * (r / (30.0 if hl else 24.0)))
		if is_why:
			# Slow (about one glow every 2 s, never a flicker), fading out over its last half second.
			var glow := (0.55 + 0.45 * (0.5 + 0.5 * sin(_t * 3.0))) * clampf(why_left / 0.5, 0.0, 1.0)
			Stamp.draw(self, WHY_RING_KEY, Vector2.ONE * (WHY_RING_R + 4.0), paint_why_ring, p, 0.0, Color(1, 1, 1, glow))
		# Whose it is (2 to 4 players): a dot in the colour of the kid who taught it (Players.COLOURS).
		var seat: int = e.get("seat", -1)
		if seat >= 0 and Players.count > 1:
			Stamp.draw(self, seat_dot_key(seat), Vector2.ONE * (SEAT_DOT_R + 3.0), paint_seat_dot.bind(seat),
				p + Vector2(0.7071, 0.7071) * r, 0.0, Color(1, 1, 1, pop))
		if _act == "polish" and i == _act_slot:
			# A twinkle moves across the picture the robot is polishing.
			var k := clampf(1.0 - _act_left / 1.8, 0.0, 1.0)
			_sparkle(p + Vector2(-r * 0.6 + k * r * 1.2, -r * 0.5), 9.0 + sin(_t * 14.0) * 3.0)


## One remembered example's picture: [key, half size, paint(ci)], in its side's colour, or bigger and yellow while
## highlighted. Its plain look (Items.look): one picture per kind, not one per example. A level can make these as it
## opens (LevelShop._early_fruit_cards), so teaching a new kind doesn't make one during play.
func memory_pic(item: Dictionary, label: bool, hl: bool) -> Array:
	var look := Items.look(item)
	var full := 30.0 if hl else 24.0
	var col := Color("f7d46b") if hl else _side_colour(label)
	return ["robot memory %d %s %s" % [look.hash(), col.to_html(), hl], Vector2.ONE * (full + 3.0),
		_paint_memory.bind(look, full, col, 5.0 if hl else 3.0)]


## One memory picture, centred on (0, 0): a cream disc with a ring in its side's colour, and the thing it saw.
func _paint_memory(ci: CanvasItem, item: Dictionary, r: float, col: Color, w: float) -> void:
	ci.draw_circle(Vector2.ZERO, r, Color("fffaf2"))
	ci.draw_arc(Vector2.ZERO, r, 0, TAU, 32, col, w)
	Items.draw(ci, item, Vector2(0, 1), r * 0.62)


## Whose memory it is: a dot in the colour of the kid (seat) who taught it, with a cream rim, centred on (0, 0).
const SEAT_DOT_R := 9.0
static func seat_dot_key(seat: int) -> String:
	return "robot seat dot %s" % Players.colour(seat).to_html()


static func paint_seat_dot(ci: CanvasItem, seat: int) -> void:
	ci.draw_circle(Vector2.ZERO, SEAT_DOT_R, Color("fffaf2"))
	ci.draw_circle(Vector2.ZERO, SEAT_DOT_R - 2.0, Players.colour(seat))


## The soft ring round the memory that fooled it (see `why`), centred on (0, 0).
const WHY_RING_R := 40.0
const WHY_RING_KEY := "robot why ring"
static func paint_why_ring(ci: CanvasItem) -> void:
	ci.draw_arc(Vector2.ZERO, WHY_RING_R, 0.0, TAU, 48, Color(1.0, 0.85, 0.35), 5.0)


## An empty memory slot, centred on (0, 0).
func _paint_slot(ci: CanvasItem, col: Color) -> void:
	ci.draw_arc(Vector2.ZERO, 22, 0, TAU, 32, col, 3.0)


## One of the pebble bot's open eyes, centred on (0, 0).
func _paint_eye(ci: CanvasItem) -> void:
	Items._ellipse(ci, Vector2.ZERO, 7.5, 10.0, GLOW)


## A four-pointed twinkle.
func _sparkle(at: Vector2, size: float) -> void:
	var pts := PackedVector2Array()
	for j in 8:
		pts.append(at + Vector2.from_angle(j * PI / 4.0 - PI / 2.0) * (size if j % 2 == 0 else size * 0.3))
	draw_colored_polygon(pts, SUN)


func _side_colour(label: bool) -> Color:
	return Color("6fa866") if label else Color("e27d8c")


## The pebble bot's colours (soft crayon palette, README section 3).
const PEACH := Color("f6b48f")
const PEACH_DARK := Color("e58f6a")
const SCREEN := Color("4a3b33")
const GLOW := Color("fff4e2")       # eyes and mouth, glowing on the screen
const SCREEN_OFF := Color("6b5a50")
const SUN := Color("f7d46b")
const SKY := Color("9cc9e8")
const CHEEK := Color("f28b82")
const INK := Color(0.29, 0.23, 0.2)


## The pebble bot (the mascot, README section 8): a round peach body with a dark screen face.
## Its eyes and mouth glow cream on the screen and change with its mood. The crayon outlines come from
## the crayon layer (crayon_layer.gd), so nothing here draws outlines.
func _draw_body(wiggle: float) -> void:
	# Arms and feet first, so the body covers where they join. Arms swing with the robot's wiggle.
	var swing := _swing(wiggle)
	var bulb := _bulb()
	if _pixel_pebble():   # the pixel look: the body is real pixel art, on its own layer (_draw_pixel_body)
		_face_xf = _base
		_draw_face(wiggle)
		return
	if _pixel_mascot():   # the same for the other mascots: only the face is drawn here, on the design's screen
		var fit: float = Mascots.FIT.get(design, 1.0)
		var f: Array = Mascots.FACE[design]
		var k: float = f[2] / 70.0
		_face_xf = _base * Transform2D(0.0, Vector2(fit, fit), 0.0, Vector2.ZERO) \
			* Transform2D(0.0, Vector2(k, k), 0.0, f[0] + Vector2(0, 11.0 * k))
		draw_set_transform_matrix(_face_xf)
		_draw_face(wiggle)
		draw_set_transform_matrix(_base)
		return
	if _bulbs_made != design:
		_make_bulbs()
	if design != "" and design != "pebble" and Mascots.FACE.has(design):
		# Another mascot: its own body and screen, then the same face, moved and scaled onto that screen.
		var fit: float = Mascots.FIT.get(design, 1.0)   # shrunk to stay clear of the level dots
		var body := _base * Transform2D(0.0, Vector2(fit, fit), 0.0, Vector2.ZERO)
		if swing == 0.0:   # still arms: the whole body is one picture a frame (Stamp)
			Stamp.draw(self, "mascot %s %s" % [design, bulb.to_html()], Vector2(150, 160),
				_paint_mascot.bind(design, bulb), _base.origin, _turn, Color.WHITE, _squash * fit)
			draw_set_transform_matrix(body)
		else:
			draw_set_transform_matrix(body)
			Mascots.draw_body(self, design, swing, bulb)
			Mascots.draw_screen(self, design)
		var f: Array = Mascots.FACE[design]
		var k: float = f[2] / 70.0
		_face_xf = body * Transform2D(0.0, Vector2(k, k), 0.0, f[0] + Vector2(0, 11.0 * k))
		draw_set_transform_matrix(_face_xf)
		_draw_face(wiggle)
		draw_set_transform_matrix(_base)
		return
	var tip := Vector2(0, -BODY_R - 24)
	if _act == "antenna":
		tip.x += sin(_t * 18.0) * 9.0
	if swing == 0.0 and _act != "antenna":   # still arms and antenna: the body is one picture a frame (Stamp)
		Stamp.draw(self, "pebble %s" % bulb.to_html(), Vector2(104, 120), _paint_pebble.bind(swing, tip, bulb),
			_base.origin, _turn, Color.WHITE, _squash)
		draw_set_transform_matrix(_base)
	else:   # swinging arms or antenna: each arm is a small turned picture, the body one picture (Stamp)
		for sx in [-1.0, 1.0]:
			Stamp.draw_xf(self, "pebble arm", Vector2(19, 28), _paint_arm,
				_base * Transform2D(sx * (0.35 + swing), Vector2.ONE, 0.0, Vector2(sx * BODY_R * 0.93, 12)))
		var wag := _act == "antenna"
		draw_set_transform_matrix(_base)
		if wag:   # the wagging antenna drawn as it moves, behind the body
			_paint_antenna(self, tip, bulb)
		Stamp.draw_xf(self, "pebble bare" if wag else "pebble armless %s" % bulb.to_html(), Vector2(104, 120),
			_paint_pebble.bind(swing, tip, bulb, false, not wag), _base)
		draw_set_transform_matrix(_base)
	draw_circle(Vector2(0, 54), 9.0, SUN if _mood == "think" and fmod(_t, 0.4) < 0.2 else SKY)   # belly light
	_face_xf = _base
	_draw_face(wiggle)


func _swing(wiggle: float) -> float:
	return wiggle * 2.5 + (sin(_t * 4.0) * 0.15 if _act == "hum" else 0.0)


## The antenna bulb's colour now: blinks peach while thinking, dim while sleepy, all colours while it wags.
func _bulb() -> Color:
	if _mood == "think" and fmod(_t, 0.4) < 0.2:
		return PEACH
	if _mood in ["sleep", "stir", "yawn"]:
		return Color("cdb98f")
	if _act == "antenna":
		return [SUN, PEACH, SKY][int(_t * 8.0) % 3]
	return SUN


# ---------------------------------------------------------------- the pixel look's pebble bot (real pixel art)

static var _pix_tex := {}   # the pebble bot's pixel pictures, made once (see _pebble_pixels)


## The other 14 mascots in pixel art (MascotPixels): the body with resting arms, or without them and each arm
## turned on its own while they swing; blinking antenna bulbs on top.
func _draw_pixel_mascot() -> void:
	var swing := _swing(_wiggle)
	if swing == 0.0 or not MascotPixels.ARMS.has(design):
		_pix.draw_set_transform_matrix(_base)
		PixelArt.draw(_pix, MascotPixels.picture(design, "full"))
	else:
		for sx in [-1.0, 1.0]:
			_pix.draw_set_transform_matrix(_base * Transform2D(sx * (0.35 + swing), Vector2.ONE, 0.0,
				MascotPixels.arm_at(design, sx)))
			PixelArt.draw(_pix, MascotPixels.arm(design))
		_pix.draw_set_transform_matrix(_base)
		PixelArt.draw(_pix, MascotPixels.picture(design, "armless"))
	var fit: float = Mascots.FIT.get(design, 1.0)
	for b in MascotPixels.bulbs(design):
		PixelArt.draw(_pix, MascotPixels.bulb(_bulb(), b[1] * fit), b[0] * fit)
	_pix.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _pixel_mascot() -> bool:
	return PixelScreen.on and MascotPixels.has(design)


func _pixel_pebble() -> bool:
	return PixelScreen.on and (design == "" or design == "pebble")


## The pebble bot in pixel art (the pixel look, 28 Dec 2026): the same shapes and colours as _paint_pebble, built
## pixel by pixel (PixelArt) with hard edges, soft coloured outlines, light from the top left, a shine on the body
## and a glassy screen. Drawn on its own layer (_pix) with sharp pixels; the glowing face stays on top as before.
func _draw_pixel_body() -> void:
	if _pixel_mascot():
		_draw_pixel_mascot()
		return
	if not _pixel_pebble():
		return
	var swing := _swing(_wiggle)
	var bulb := _bulb()
	var wag := _act == "antenna"
	var tip := Vector2(0, -BODY_R - 24) + (Vector2(sin(_t * 18.0) * 9.0, 0) if wag else Vector2.ZERO)
	if swing == 0.0 and not wag:
		_pix.draw_set_transform_matrix(_base)
		PixelArt.draw(_pix, _pebble_pixels("full"))
	else:   # swinging arms or a wagging antenna: the arms turn on their own, the body without them
		for sx in [-1.0, 1.0]:
			_pix.draw_set_transform_matrix(_base * Transform2D(sx * (0.35 + swing), Vector2.ONE, 0.0,
				Vector2(sx * BODY_R * 0.93, 12)))
			PixelArt.draw(_pix, _pebble_pixels("arm"))
		_pix.draw_set_transform_matrix(_base)
		if wag:
			_pix.draw_line(Vector2(0, -BODY_R + 6), tip, SCREEN, 5.0)
		PixelArt.draw(_pix, _pebble_pixels("bare" if wag else "armless"))
	PixelArt.draw(_pix, _pebble_pixels("bulb " + bulb.to_html()), tip + Vector2(0, -4))
	var belly := SUN if _mood == "think" and fmod(_t, 0.4) < 0.2 else SKY
	PixelArt.draw(_pix, _pebble_pixels("belly " + belly.to_html()), Vector2(0, 54))
	_pix.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## One of the pebble bot's pixel pictures: "full" (arms and antenna), "armless", "bare" (no arms, no antenna),
## "arm", "bulb <colour>", "belly <colour>". Made the first time it is asked for, then kept for every robot.
static func _pebble_pixels(kind: String) -> Texture2D:
	if _pix_tex.has(kind):
		return _pix_tex[kind]
	var pa: PixelArt
	if kind.begins_with("bulb ") or kind.begins_with("belly "):
		var col := Color(kind.get_slice(" ", 1))
		var r := 10.0 if kind.begins_with("bulb ") else 9.0
		pa = PixelArt.new(Vector2.ONE * (r + 2.0))
		pa.circle(Vector2.ZERO, r, PixelArt.tones(col), true)
	elif kind == "arm":
		pa = PixelArt.new(Vector2(17, 26))
		pa.ellipse(Vector2.ZERO, 15, 24, PixelArt.tones(PEACH_DARK))
	else:
		pa = PixelArt.new(Vector2(104, 120))
		var limb := PixelArt.tones(PEACH_DARK)
		for sx in [-1.0, 1.0]:
			if kind == "full":
				pa.ellipse(Vector2(sx * BODY_R * 0.93, 12), 15, 24, limb, sx * 0.35)
			pa.ellipse(Vector2(sx * 27, BODY_R * 0.97), 19, 12, limb)
		if kind != "bare":
			pa.line(Vector2(0, -BODY_R + 6), Vector2(0, -BODY_R - 24), 5.0, SCREEN.lightened(0.12), SCREEN.darkened(0.3))
		pa.ellipse(Vector2.ZERO, BODY_R * 0.96, BODY_R, PixelArt.tones(PEACH), 0.0, true)
		# The screen: dark glass with a lighter rim on the top left and two small glints.
		pa.rrect(Rect2(-48, -46, 96, 70), 26.0, [SCREEN.lightened(0.07), SCREEN, SCREEN.darkened(0.08), SCREEN.darkened(0.45)])
		for j in 4:   # glints on the glass, top left
			pa.dot(Vector2(-37 + j * 1.7, -31 - j * 1.7), Color(1, 1, 1, 0.3))
			pa.dot(Vector2(-31 + j * 1.7, -33 - j * 1.7) + Vector2(0, -1), Color(1, 1, 1, 0.18))
		for sx in [-1.0, 1.0]:   # rosy cheeks, each with a tiny light spot
			pa.ellipse(Vector2(sx * 50, 34), 8.0, 6.5, CHEEK.lerp(PEACH, 0.15))
			pa.dot(Vector2(sx * 50 - 3, 32), CHEEK.lightened(0.45))
	var tex := pa.texture()
	_pix_tex[kind] = tex
	return tex


## The pebble bot's body without its face and belly light, in its own frame.
func _paint_pebble(ci: CanvasItem, swing: float, tip: Vector2, bulb: Color, arms := true, antenna := true) -> void:
	for sx in [-1.0, 1.0]:
		if arms:
			Items._ellipse(ci, Vector2(sx * BODY_R * 0.93, 12), 15, 24, PEACH_DARK, sx * (0.35 + swing))
		Items._ellipse(ci, Vector2(sx * 27, BODY_R * 0.97), 19, 12, PEACH_DARK)
	if antenna:
		_paint_antenna(ci, tip, bulb)
	Items._ellipse(ci, Vector2.ZERO, BODY_R * 0.96, BODY_R, PEACH)   # a pebble: a little narrower than tall
	_round_rect(ci, Rect2(-48, -46, 96, 70), 26.0, SCREEN)
	for sx in [-1.0, 1.0]:
		ci.draw_circle(Vector2(sx * 50, 34), 7.0, Color(CHEEK, 0.85))


## The pebble bot's antenna and its bulb.
func _paint_antenna(ci: CanvasItem, tip: Vector2, bulb: Color) -> void:
	ci.draw_line(Vector2(0, -BODY_R + 6), tip, SCREEN, 5.0)
	ci.draw_circle(tip + Vector2(0, -4), 10.0, bulb)


## One of the pebble bot's arms, centred on (0, 0), unturned.
func _paint_arm(ci: CanvasItem) -> void:
	Items._ellipse(ci, Vector2.ZERO, 15, 24, PEACH_DARK)


## Another mascot's body and screen (still arms), in its own frame at full size.
var _bulbs_made := "-"   # the design whose bulb pictures are all made (see _make_bulbs)


## Each bulb colour makes the robot's still body a picture of its own (Stamp), and the bulb blinks peach while the
## robot thinks: the first think made that picture during play, a stutter on the table (game 5's test runs, 28 Dec
## 2026). So every bulb colour's picture is made, unseen, when the robot first shows (as a level opens), and kept
## while the robot is there. (Leaves the transform reset: call it before drawing.)
func _make_bulbs() -> void:
	var mascot := design != "" and design != "pebble" and Mascots.FACE.has(design)
	var all_made := true
	for b in [SUN, PEACH, Color("cdb98f"), SKY]:
		var key := "mascot %s %s" % [design, b.to_html()] if mascot else "pebble %s" % b.to_html()
		if not Stamp.has(key):
			Stamp.keep(key, self)
			if mascot:
				Stamp.draw(self, key, Vector2(150, 160), _paint_mascot.bind(design, b), Vector2.ZERO, 0.0, Color(1, 1, 1, 0))
			else:
				Stamp.draw(self, key, Vector2(104, 120), _paint_pebble.bind(0.0, Vector2(0, -BODY_R - 24), b),
					Vector2.ZERO, 0.0, Color(1, 1, 1, 0))
		all_made = all_made and Stamp.has(key)
	if all_made:
		_bulbs_made = design


func _paint_mascot(ci: CanvasItem, kind: String, bulb: Color) -> void:
	Mascots.draw_body(ci, kind, 0.0, bulb)
	Mascots.draw_screen(ci, kind)


## The eyes and mouth glowing on the screen (in the pebble bot's screen coordinates; other mascots move and scale
## them onto their own screen).
func _draw_face(wiggle: float) -> void:
	# Eyes look toward look_at_pos (turned into the robot's own frame).
	var look_target := look_at_pos
	if _act == "glance":
		look_target = _act_at
	elif _act == "polish" and learner != null and _act_slot < learner.examples.size():
		look_target = position + memory_pos(_act_slot)
	var look := (look_target - position).rotated(-(_face + wiggle))
	var pupil := look.normalized() * 5.0 if look.length() > 1.0 else Vector2.ZERO
	if _mood == "think":
		pupil = Vector2.from_angle(_t * 6.0) * 5.0
	for sx in [-22.0, 22.0]:
		var eye := Vector2(sx, -14)
		if _mood in ["happy", "dance", "giggle", "purr"]:
			draw_arc(eye + Vector2(0, 4), 9, PI * 1.1, PI * 1.9, 12, GLOW, 5.0)
		elif _mood == "dizzy":
			for j in 3:   # spinning spiral eyes
				var a0 := _t * 9.0 * signf(sx) + j * 2.1
				draw_arc(eye, 3.0 + j * 3.5, a0, a0 + PI * 1.2, 10, GLOW, 2.5)
		elif _mood == "sleep" or (_mood == "stir" and sx < 0.0):
			draw_arc(eye + Vector2(0, -4), 9, PI * 0.1, PI * 0.9, 12, GLOW, 4.0)
		elif _mood == "yawn":
			draw_line(eye + Vector2(-9, 0), eye + Vector2(9, 0), GLOW, 4.0)
		elif _mood == "stir":
			draw_circle(eye, 5.5, GLOW)   # one sleepy eye peeks open
		elif _blink < 0.0:
			draw_line(eye + Vector2(-9, 0), eye + Vector2(9, 0), GLOW, 4.0)
		elif _mood == "oops":
			Items._ellipse(self, eye + pupil * 0.6, 10.0, 13.0, GLOW)   # wide eyes
		else:
			# The eyes move to look at things (one small picture each, see Stamp).
			Stamp.draw_xf(self, "robot eye", Vector2(11, 14), _paint_eye, _face_xf.translated_local(eye + pupil * 0.8))
			draw_set_transform_matrix(_face_xf)

	match _mood:
		"happy", "dance", "giggle":
			draw_arc(Vector2(0, 2), 15, PI * 0.15, PI * 0.85, 16, GLOW, 4.5)
		"oops":
			draw_circle(Vector2(0, 10), 6, GLOW)
			Items._ellipse(self, Vector2(BODY_R * 0.62, -BODY_R * 0.55), 7, 11, SKY)
		"sleep", "stir":
			draw_circle(Vector2(0, 10), 3.5, GLOW)
			# Zs float up out of the robot's head.
			for i in 3:
				var k := fmod(_t * 0.45 + i / 3.0, 1.0)
				var zp := Vector2(BODY_R * 0.55 + k * 40.0, -BODY_R * 0.7 - k * 70.0)
				draw_string(ThemeDB.fallback_font, zp, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 + k * 18),
					Color(INK, 0.85 * (1.0 - k)))
		"yawn":
			Items._ellipse(self, Vector2(0, 8), 12, 14, GLOW)
			Items._ellipse(self, Vector2(0, 10), 7, 9, SCREEN)
		"think":
			for i in 3:
				var on := int(_t * 3.0) % 3 >= i
				draw_circle(Vector2(-12 + i * 12, 10), 4, GLOW if on else SCREEN_OFF)
		"dizzy":
			var wave := PackedVector2Array()
			for i in 9:
				wave.append(Vector2(-16 + i * 4, 8 + sin(i * 1.4 + _t * 10.0) * 3.0))
			draw_polyline(wave, GLOW, 4.0)
			# Little stars circle the robot's head.
			for i in 3:
				var a := _t * 3.0 + i * TAU / 3.0
				_sparkle(Vector2(cos(a) * 46.0, -BODY_R - 8 + sin(a) * 12.0), 9.0)
		"purr":
			draw_arc(Vector2(0, 2), 11, PI * 0.2, PI * 0.8, 12, GLOW, 4.0)
			_draw_hearts()
		_:
			if _act == "hum":
				draw_circle(Vector2(0, 10), 5.0 + sin(_t * 8.0) * 1.5, GLOW)
				_draw_notes()
			else:
				draw_arc(Vector2(0, 2), 12, PI * 0.25, PI * 0.75, 12, GLOW, 4.0)


## A filled rectangle with round corners (the robot's screen).
func _round_rect(ci: CanvasItem, r: Rect2, radius: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var corners := [r.position + Vector2(r.size.x - radius, radius), r.position + r.size - Vector2(radius, radius),
		r.position + Vector2(radius, r.size.y - radius), r.position + Vector2(radius, radius)]
	for c in 4:
		for j in 7:
			var a := c * PI / 2.0 - PI / 2.0 + j * (PI / 2.0) / 6.0
			pts.append(corners[c] + Vector2.from_angle(a) * radius)
	ci.draw_colored_polygon(pts, col)


## Little hearts float up while a finger rests on the robot.
func _draw_hearts() -> void:
	for i in 3:
		var k := fmod(_t * 0.5 + i / 3.0, 1.0)
		var hp := Vector2(BODY_R * 0.45 + k * 30.0 + sin(k * 8.0 + i) * 8.0, -BODY_R * 0.6 - k * 75.0)
		var col := Color(CHEEK, 1.0 - k)
		var s := 6.0 + k * 3.0
		draw_circle(hp + Vector2(-s * 0.5, 0), s * 0.6, col)
		draw_circle(hp + Vector2(s * 0.5, 0), s * 0.6, col)
		draw_colored_polygon(PackedVector2Array([hp + Vector2(-s * 1.05, s * 0.2), hp + Vector2(s * 1.05, s * 0.2),
			hp + Vector2(0, s * 1.3)]), col)


## Little music notes float up while the robot hums.
func _draw_notes() -> void:
	for i in 3:
		var k := fmod(_t * 0.6 + i / 3.0, 1.0)
		var np := Vector2(-BODY_R * 0.5 - k * 36.0 + sin(k * 9.0) * 8.0, -BODY_R * 0.6 - k * 72.0)
		var col := Color(INK, 0.85 * (1.0 - k))
		Items._ellipse(self, np, 7, 5.5, col)
		draw_line(np + Vector2(6, 0), np + Vector2(6, -20), col, 3.0)
		draw_line(np + Vector2(6, -20), np + Vector2(13, -14), col, 3.0)
