class_name Menu
extends Node2D
## The start screen: players choose which game (world) to play. Soft crayon look: a sky playground (see drawing).
##
## The worlds sit in two rings around the robot, each facing the nearest edge of the round table: the 5 core worlds
## on the inner ring, 10 more places on the outer ring. A world that isn't made yet is an empty dashed place: tapping
## it only makes it wiggle. Tapping a ready world starts it. Nothing scrolls: all 15 are always on the table.
## Like everywhere else, everything answers a poke: the robot giggles (and purrs if you rest a finger on it).

## A ready world was chosen (its id from WORLDS).
signal chosen(id: String)

## The worlds. The first INNER_COUNT are the core worlds of README section 4 (inner ring); the rest are places for
## more games (outer ring). `scene` is empty until the world is made. A world with no title in TEXT shows its number.
const WORLDS := [
	{"id": "rules", "scene": "res://world_rules.tscn"},       # 1: rules vs learning (rule tiles)
	{"id": "training", "scene": "res://main.tscn"},   # 2: training data (levels 1-3)
	{"id": "clues", "scene": "res://world_clues.tscn"},       # 3: patterns and features (busy board)
	{"id": "missing", "scene": "res://world_missing.tscn"},   # 4: bad or missing examples (garden hunt)
	{"id": "testing", "scene": "res://world_testing.tscn"},   # 5: testing and fixing (marble run)
	{"id": "next", "scene": "res://world_next.tscn"},   # 6: prediction (toy fruit train)
	{"id": "trying", "scene": "res://world_trying.tscn"},   # 7: learning by trying (playroom rug)
	{"id": "questions", "scene": "res://world_questions.tscn"},   # 8: yes/no questions (rock pool)
	{"id": "helpers", "scene": "res://world_helpers.tscn"},   # 9: tiny helpers vote (neural networks, ages 9-12)
	{"id": "mistakes", "scene": "res://world_mistakes.tscn"},   # 10: AI can be wrong; people are in charge
	{"id": "groups", "scene": "res://world_groups.tscn"},                    # 11: finding groups on its own (clustering)
	{"id": "draw", "scene": "res://world_draw.tscn"},                      # 12: draw and guess (recognising drawings)
	{"id": "make", "scene": "res://world_make.tscn"},                      # 13: making something new (generative)
	{"id": "suggest", "scene": "res://world_suggest.tscn"},                   # 14: suggestions (recommendations)
	{"id": "free", "scene": "res://world_free.tscn"},                         # 15: free play: train your own robot
]

const TEXT := {
	"en": {"rules": "Rules or learning?", "training": "Teach the robot", "clues": "Find the clues",
		"missing": "Missing examples", "testing": "Test and fix",
		"next": "What comes next?", "trying": "Learn by trying", "questions": "Yes or no?",
		"helpers": "Tiny helpers", "mistakes": "Spot the mistakes", "groups": "Find the groups",
		"draw": "Draw and guess", "make": "Make something new", "suggest": "You might like", "free": "Free play"},
	"ms": {"rules": "Peraturan atau belajar?", "training": "Ajar robot", "clues": "Cari petunjuk",
		"missing": "Contoh yang tiada", "testing": "Uji dan baiki",
		"next": "Apa seterusnya?", "trying": "Belajar dengan mencuba", "questions": "Ya atau tidak?",
		"helpers": "Pembantu kecil", "mistakes": "Cari kesilapan", "groups": "Cari kumpulan",
		"draw": "Lukis dan teka", "make": "Cipta benda baru", "suggest": "Mungkin kamu suka", "free": "Main bebas"},
	"zh": {"rules": "规则还是学习？", "training": "教机器人", "clues": "找线索",
		"missing": "缺少的例子", "testing": "测试和修正",
		"next": "接下来是什么？", "trying": "边试边学", "questions": "是还是不是？",
		"helpers": "小帮手", "mistakes": "找错误", "groups": "找分组",
		"draw": "画画猜猜", "make": "创造新东西", "suggest": "你可能喜欢", "free": "自由玩"},
}

const CENTRE := Vector2(540, 540)
const TABLE_R := 540.0
const INNER_COUNT := 5
const INNER_R := 210.0       # inner ring: the core worlds
const INNER_TILE := 82.0
const INNER_START := -PI / 4.0
const OUTER_R := 410.0       # outer ring: more games
const OUTER_TILE := 70.0
# Each outer tile starts halfway between two inner ones. The rings never touch at any turn (and the house buttons
# are hidden on the menu), so the rings can turn freely.
const OUTER_START := INNER_START - PI / 10.0
const SPIN_SPEED := TAU / 120.0   # the rings turn slowly together: one full turn in 2 minutes
const SPIN_EASE := 0.25           # how fast the turning stops (while a finger is down) and starts again, in rad/s²
const DRAG_START := 16.0          # a finger that moves this far is turning the rings, not tapping
const DRAG_MIN_R := 60.0          # nearer the middle than this, a drag doesn't turn them (the angle jumps about)
const FLING_MAX := TAU / 8.0      # the fastest they glide after a fling: an eighth of a turn a second (calm)
const FLING_EASE := 0.5           # how fast a fling slows back to the slow turn, in rad/s²
# Inner titles curve along the clear band between the rings (inner tiles end at 296, outer bubbles start at 340).
const TITLE_R := 326.0       # the titles' baseline
const TITLE_W := 330.0       # longest a title may be (along the curve); longer ones get a smaller font
const TITLE_SIZE := 24
const TITLE_MIN := 16
# Outer titles curve just outside the outer bubbles (which end at 480), inside the rim.
const OUTER_TITLE_R := 506.0
const OUTER_TITLE_W := 250.0  # a tenth of the circle at that radius is 318 px; leave a gap between titles
const OUTER_TITLE_SIZE := 20
const OUTER_TITLE_MIN := 14
const START_DELAY := 0.35    # a chosen tile squishes this long before its world starts
const PURR_AFTER := 0.8

var lang := "en"
var robot: Robot
var _time := 0.0
var _squish: Array[float] = []   # per tile: seconds of squish left
var _wobble: Array[float] = []   # per tile: seconds of wobble left
var _ripples: Array = []         # [pos, age]
var _touches := {}               # index -> {pos, since}
var _picked := -1
var spin := 0.0                  # how far the rings have turned (radians)
var spin_speed := SPIN_SPEED


static func is_ready(i: int) -> bool:
	return WORLDS[i]["scene"] != ""


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("1b2a2f"))   # outside the round table, as in the levels
	add_child(Sfx.new())
	BeltLevel.shared_turn = 0.0   # the next visitors' game starts unturned
	for i in WORLDS.size():
		_squish.append(0.0)
		_wobble.append(0.0)
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)


## Where tile `i` is when the rings have turned by `turn`.
static func ring_pos(i: int, turn := 0.0) -> Vector2:
	if i < INNER_COUNT:
		return CENTRE + Vector2.from_angle(INNER_START + turn + i * TAU / INNER_COUNT) * INNER_R
	var outer := WORLDS.size() - INNER_COUNT
	return CENTRE + Vector2.from_angle(OUTER_START + turn + (i - INNER_COUNT) * TAU / outer) * OUTER_R


static func tile_r(i: int) -> float:
	return INNER_TILE if i < INNER_COUNT else OUTER_TILE


## Where tile `i` is now.
func tile_pos(i: int) -> Vector2:
	return ring_pos(i, spin)


## Which tile is at `p` now, or -1.
func tile_at(p: Vector2) -> int:
	for i in WORLDS.size():
		if p.distance_to(tile_pos(i)) <= tile_r(i):
			return i
	return -1


## Touches: a tap (down and up without moving) chooses a world, when the finger lifts. Press and drag turns both
## rings with the finger, round the robot (the user: "if the user press and drag on the menu screen, the games will
## rotate"); let go while moving and they glide on gently (FLING_MAX), then ease back to their slow turn.
## A touch on the robot reacts straight away (a giggle, a purr when a finger rests there).
func _input(event: InputEvent) -> void:
	var e := event as InputEventScreenTouch
	if e == null:
		var d := event as InputEventScreenDrag
		if d != null and _touches.has(d.index):
			_drag(_touches[d.index], d.position)
		return
	if not e.pressed:
		if _touches.has(e.index):
			var t: Dictionary = _touches[e.index]
			_touches.erase(e.index)
			if t["dragging"]:
				# A fling: keep the finger's last speed (none if it stopped before lifting), never fast.
				var v: float = t["vel"] if _time - t["moved"] < 0.12 else 0.0
				spin_speed = clampf(v, -FLING_MAX, FLING_MAX)
			elif not t["robot"]:
				_tap(t["start"])
		return
	if e.position.distance_to(CENTRE) > TABLE_R:
		return
	var on_robot := e.position.distance_to(CENTRE) <= Robot.BODY_R + 10
	_touches[e.index] = {"pos": e.position, "since": _time, "start": e.position, "robot": on_robot, "dragging": false,
		"angle": (e.position - CENTRE).angle(), "moved": _time, "vel": 0.0}
	robot.face_toward(e.position)
	if on_robot:
		_tap(e.position)


## A finger moved: past DRAG_START it turns the rings (by the angle it moved round the centre).
func _drag(t: Dictionary, p: Vector2) -> void:
	if p.distance_to(t["pos"]) > 14.0:   # for the purr: a resting finger is one that hasn't moved
		t["pos"] = p
		t["since"] = _time
	if t["robot"] or _picked >= 0:
		return
	if not t["dragging"]:
		if p.distance_to(t["start"]) < DRAG_START:
			return
		t["dragging"] = true   # and it turns them from where the finger first pressed, so the bubble stays under it
		t["angle"] = (Vector2(t["start"]) - CENTRE).angle()
	if p.distance_to(CENTRE) < DRAG_MIN_R:
		return   # too near the middle: the angle jumps about
	var a := (p - CENTRE).angle()
	var da := wrapf(a - float(t["angle"]), -PI, PI)
	spin = fmod(spin + da, TAU)
	var dt := maxf(_time - float(t["moved"]), 1.0 / 60.0)
	t["vel"] = lerpf(float(t["vel"]), da / dt, 0.5)
	t["angle"] = a
	t["moved"] = _time


func _tap(p: Vector2) -> void:
	if p.distance_to(CENTRE) <= Robot.BODY_R + 10:
		robot.set_mood("giggle", 0.6)
		return
	var i := tile_at(p)
	if i < 0:
		_ripples.append([p, 0.0])
		Sfx.play("tap")
		return
	robot.look_at_pos = tile_pos(i)
	if not is_ready(i):
		_wobble[i] = 0.5    # not made yet: it only wiggles
		Sfx.play("poke", 0.7)
		return
	if _picked >= 0:
		return
	_picked = i
	_squish[i] = START_DELAY
	robot.set_mood("happy", 0.6)
	Sfx.play("pop")
	create_tween().tween_callback(func(): chosen.emit(WORLDS[i]["id"])).set_delay(START_DELAY)


func _process(delta: float) -> void:
	_time += delta
	for i in WORLDS.size():
		_squish[i] = maxf(0.0, _squish[i] - delta)
		_wobble[i] = maxf(0.0, _wobble[i] - delta)
	for r in _ripples:
		r[1] += delta
	_ripples = _ripples.filter(func(r): return r[1] < 0.6)
	# The rings turn slowly; they ease to a stop while a finger is down (so a moving bubble is easy to hit) and
	# once a world is chosen. A finger dragging them moves them itself (_drag); after a fling they ease back.
	var dragging := _touches.values().any(func(t): return t["dragging"])
	var want := 0.0 if not _touches.is_empty() or _picked >= 0 else SPIN_SPEED
	var rate := SPIN_EASE if absf(spin_speed) <= SPIN_SPEED + 0.001 else FLING_EASE
	spin_speed = 0.0 if dragging else move_toward(spin_speed, want, rate * delta)
	spin = fmod(spin + spin_speed * delta, TAU)
	# A finger resting on the robot makes it purr.
	for t in _touches.values():
		if _time - t["since"] >= PURR_AFTER and (t["pos"] as Vector2).distance_to(CENTRE) <= Robot.BODY_R \
				and robot.mood() in ["idle", "giggle", "purr", "happy"]:
			robot.set_mood("purr", 0.3)
	queue_redraw()


# ---------------------------------------------------------------- drawing: a soft crayon "sky playground"
# The worlds float like bubbles in a soft sky round the robot, which sits on a cloud. In the background, clouds
# drift slowly round the table and a few little birds glide by. All motion is slow and gentle, never flickering
# (strong or fast flicker hurts to look at): a cloud takes minutes to go round, and the wings beat about twice in
# 4 seconds.

## Each built world's bubble rim, in its own theme's colour (README section 3: one theme per world).
const THEME_RIM := {"training": Color("e58f6a"), "missing": Color("6fa866"), "testing": Color("c9a27a"),
	"clues": Color("b39ddb"), "next": Color("df5454"), "rules": Color("9cc9e8"), "groups": Color("8cc084"), "draw": Color("8fbfe0"), "make": Color("c497d6"), "suggest": Color("f2a649"), "free": Color("eeb07a"), "trying": Color("eeb050"), "questions": Color("6fb7c4"), "helpers": Color("f5c242"), "mistakes": Color("e27d8c")}
## Clouds: [distance from the centre, where it starts (radians), size]. They sit between and outside the rings.
const CLOUDS := [[318.0, 0.3, 1.0], [318.0, 2.5, 0.85], [318.0, 4.4, 0.9],
	[492.0, 1.1, 0.75], [492.0, 3.4, 0.85], [492.0, 5.3, 0.7]]
const CLOUD_SPEED := TAU / 240.0   # one lap in 4 minutes, a little slower than the rings
## Birds: [distance from the centre, where it starts (radians)].
const BIRDS := [[372.0, 0.8], [262.0, 3.0], [455.0, 4.9]]
const BIRD_SPEED := TAU / 150.0
const SKY := Color("d8e9f2")
const SKY_MIDDLE := Color("f8f1e6")


func _draw() -> void:
	# The sky: cream round the robot, fading to a soft blue at the edge.
	for k in 20:
		var t := k / 20.0
		draw_circle(CENTRE, TABLE_R * (1.0 - t), SKY.lerp(SKY_MIDDLE, smoothstep(0.0, 0.8, t)))
	for i in 48:   # the wooden rim, as in the levels
		var a0 := i * TAU / 48.0
		draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	for c in CLOUDS:
		_draw_cloud(c[0] + 4.0 * sin(_time * 0.4 + c[1] * 3.0), c[1] + _time * CLOUD_SPEED, c[2])
	for b in BIRDS:
		_draw_bird(b[0], b[1] + _time * BIRD_SPEED, b[1])
	# Trails of little bubbles along the two rings the worlds float round.
	for ring in [[INNER_R, 60], [OUTER_R, 96]]:
		for j in ring[1]:
			draw_circle(CENTRE + Vector2.from_angle(j * TAU / ring[1]) * ring[0], 3.5, Color(1, 1, 1, 0.6))
	# The robot's cloud: a puffy ring it sits on.
	draw_circle(CENTRE, 94.0, Color("fffaf2"))
	for j in 14:
		draw_circle(CENTRE + Vector2.from_angle(j * TAU / 14.0) * 94.0, 20.0 + 3.0 * sin(j * 2.1), Color("fffaf2"))
	for i in WORLDS.size():
		_draw_tile(i)
	for r in _ripples:
		var k: float = r[1] / 0.6
		draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


func _draw_tile(i: int) -> void:
	var p := tile_pos(i)
	var rot := (p - CENTRE).angle() - PI / 2.0   # upright for the player at the nearest edge
	rot += sin(_wobble[i] * 30.0) * 0.12 * _wobble[i]
	var f := 0.0
	if _squish[i] > 0.0:
		var k := 1.0 - _squish[i] / START_DELAY
		f = sin(k * TAU) * 0.12 * (1.0 - k)
	var r := tile_r(i)
	var font := ThemeDB.fallback_font
	if is_ready(i):   # a soft shadow below the bubble, towards the player
		draw_circle(p + (p - CENTRE).normalized() * 7.0, r, Color(0.3, 0.35, 0.42, 0.12))
	draw_set_transform(p, rot, Vector2(1.0 + f, 1.0 - f))
	if is_ready(i):
		# A world you can play: a cream bubble with a rim in its theme's colour, a shine and its picture.
		var rim: Color = THEME_RIM.get(WORLDS[i]["id"], Color("9cc9e8"))
		draw_circle(Vector2.ZERO, r, Color("fffaf2"))
		draw_arc(Vector2.ZERO, r - 4, 0, TAU, 64, rim, 9.0)
		draw_arc(Vector2.ZERO, r - 16, 0, TAU, 64, rim.lerp(Color("fffaf2"), 0.75), 4.0)
		_draw_icon(WORLDS[i]["id"])
		draw_arc(Vector2.ZERO, r - 15, -2.55, -1.75, 16, Color(1, 1, 1, 0.85), 5.0)   # shine
	else:
		# An empty place for a world that isn't made yet: a see-through bubble with a dashed rim and its number.
		draw_circle(Vector2.ZERO, r, Color(1, 1, 1, 0.3))
		var dots := 24 if i < INNER_COUNT else 20
		for j in dots:
			var a := j * TAU / dots
			draw_arc(Vector2.ZERO, r - 4, a, a + TAU / (dots * 2.0), 4, Color("b6cad6"), 5.0)
		draw_arc(Vector2.ZERO, r - 14, -2.55, -1.85, 12, Color(1, 1, 1, 0.8), 4.0)   # shine
		var size := int(r * 0.55)
		draw_string(font, Vector2(-r, size * 0.35), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, size,
			Color("bfb1a2"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if TEXT[lang].has(WORLDS[i]["id"]):
		var title: String = TEXT[lang][WORLDS[i]["id"]]
		var inner := i < INNER_COUNT
		var size := TITLE_SIZE if inner else OUTER_TITLE_SIZE
		var least := TITLE_MIN if inner else OUTER_TITLE_MIN
		var widest := TITLE_W if inner else OUTER_TITLE_W
		while size > least and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > widest:
			size -= 1
		var col := Color("4a3b33") if is_ready(i) else Color("a3958a")
		_arc_text(title, TITLE_R if inner else OUTER_TITLE_R, (p - CENTRE).angle(), size, col)


## `text` bent along the circle of `radius` around CENTRE, centred on `angle`, upright for the player at the
## nearest edge (as in the levels). The band between the rings is clear all the way round, so a long title
## curves past the outer bubbles instead of running into them.
func _arc_text(text: String, radius: float, angle: float, size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var total := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var a := angle + total / radius / 2.0
	for ch in text:
		var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var mid := a - w / 2.0 / radius
		draw_set_transform(CENTRE + Vector2.from_angle(mid) * radius, mid - PI / 2.0, Vector2.ONE)
		draw_char(font, Vector2(-w / 2.0, 0), ch, size, col)
		a -= w / radius
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A picture for each ready world, in the same style as the world itself.
func _draw_icon(id: String) -> void:
	match id:
		"next":
			# Game 6's train pattern: star, moon, star, and a "?" wagon for what comes next.
			for k in 3:
				var c := Vector2(-30 + 30 * k, 6)
				draw_rect(Rect2(c + Vector2(-13, -11), Vector2(26, 22)), Color("df5454") if k < 2 else Color("9cc9e8"))
				draw_circle(c + Vector2(-7, 13), 4.0, Color("4a3b33"))
				draw_circle(c + Vector2(7, 13), 4.0, Color("4a3b33"))
			Things.draw(self, Things.plain("star"), Vector2(-30, -10), 11.0)
			Things.draw(self, Things.plain("moon"), Vector2(0, -10), 11.0)
			draw_string(ThemeDB.fallback_font, Vector2(22, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 16, 20, Color("4a3b33"))
		"trying":
			# Game 7's tiles: small arrows the pup learned, leading to the treat.
			for k in 2:
				var c := Vector2(-30 + 24 * k, 10 - 18 * k)
				draw_line(c, c + Vector2(14, -8), Color("6b5a50"), 4.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(19, -11), c + Vector2(8, -10), c + Vector2(14, -1)]), Color("6b5a50"))
			draw_circle(Vector2(22, -16), 17.0, Color("e8b46a"))
			draw_circle(Vector2(22, -16), 13.0, Color("efc685"))
			for d in [Vector2(17, -21), Vector2(27, -19), Vector2(21, -10)]:
				draw_circle(d, 2.5, Color("8a5a3c"))
			draw_circle(Vector2(-30, 22), 9.0, Color("eeb050"))   # the pup's start
		"questions":
			# Game 8's fork: a question stone (fins?) sends a fish one way and a crab the other.
			draw_line(Vector2(0, -10), Vector2(-24, 14), Color("9ccfd8"), 6.0)
			draw_line(Vector2(0, -10), Vector2(24, 14), Color("9ccfd8"), 6.0)
			draw_circle(Vector2(0, -18), 13.0, Color("fffaf2"))
			draw_arc(Vector2(0, -18), 13.0, 0, TAU, 24, Color("c9b8a4"), 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(-6, -12), Vector2(0, -26), Vector2(6, -12)]), Color("6f8fc4"))
			Things.draw(self, {"kind": "fish", "colour": Color("f2a649"), "size": 1.0}, Vector2(-26, 20), 12.0)
			Things.draw(self, {"kind": "crab", "colour": Color("df5454"), "size": 1.0}, Vector2(26, 20), 12.0)
		"helpers":
			# Game 9's tiny network: three lamps wired to a helper that lights up.
			for k in 3:
				var c := Vector2(-26 + 26 * k, -20)
				draw_line(c, Vector2(0, 18), Color("6fa866") if k != 2 else Color("e27d8c"), 6.0 if k == 0 else 3.5)
			for k in 3:
				var c := Vector2(-26 + 26 * k, -20)
				draw_circle(c, 9.0, Color("f7d46b") if k < 2 else Color("fffaf2"))
				draw_arc(c, 9.0, 0, TAU, 20, Color("c9b8a4"), 2.0)
			draw_circle(Vector2(0, 18), 15.0, Color("f7d46b"))
			draw_circle(Vector2(-5, 15), 2.5, Color("4a3b33"))
			draw_circle(Vector2(5, 15), 2.5, Color("4a3b33"))
			draw_arc(Vector2(0, 19), 5.0, 0.3, PI - 0.3, 8, Color("4a3b33"), 2.0)
		"mistakes":
			# Game 10: a cat wearing a bunny tag, and the pink "!" of a mistake spotted.
			Things.draw(self, {"kind": "cat", "colour": Color("b9b1c9"), "size": 1.0}, Vector2(-12, 6), 22.0)
			draw_circle(Vector2(22, -14), 13.0, Color("fbf3e4"))
			draw_arc(Vector2(22, -14), 13.0, 0, TAU, 24, Color("b8946a"), 2.0)
			Things.draw(self, {"kind": "bunny", "colour": Color("dcc8b0"), "size": 1.0}, Vector2(22, -13), 9.0)
			draw_circle(Vector2(26, 18), 10.0, Color("e27d8c"))
			draw_line(Vector2(26, 12), Vector2(26, 19), Color.WHITE, 3.0)
			draw_circle(Vector2(26, 23), 1.6, Color.WHITE)
		"free":
			# Game 15's sandbox: two ducks in the robot's loop, one dancing (its badge), and a dance stone.
			_draw_loop_icon(Vector2(-8, 4), 30.0, Color("6f8fc4"))
			Things.draw(self, {"kind": "duck", "colour": Color("f7d46b"), "size": 1.0}, Vector2(-22, 8), 12.0)
			Things.draw(self, {"kind": "duck", "colour": Color("f7d46b"), "size": 1.0}, Vector2(6, 0), 12.0)
			draw_circle(Vector2(36, -22), 13.0, Color("e27d8c"))
			draw_circle(Vector2(33, -17), 3.5, Color.WHITE)
			draw_line(Vector2(36, -17), Vector2(36, -29), Color.WHITE, 2.5)
			draw_line(Vector2(36, -29), Vector2(41, -26), Color.WHITE, 2.5)
		"suggest":
			# A picnic mat from game 14 with a rice ball on it, a heart, and the robot's suggestion beside it.
			draw_circle(Vector2(-10, 4), 28.0, Color("fffaf2"))
			draw_arc(Vector2(-10, 4), 28.0, 0, TAU, 32, Color("e27d8c"), 4.0)
			Things.draw(self, {"kind": "riceball", "colour": Color("e6dccb"), "size": 1.0}, Vector2(-10, 6), 16.0)
			Things.draw(self, {"kind": "noodles", "colour": Color("8fbfe0"), "size": 1.0}, Vector2(34, -14), 13.0)
			draw_circle(Vector2(-16, -26), 5.0, Color("e27d8c"))
			draw_circle(Vector2(-8, -26), 5.0, Color("e27d8c"))
			draw_colored_polygon(PackedVector2Array([Vector2(-21, -24), Vector2(-3, -24), Vector2(-12, -15)]), Color("e27d8c"))
		"make":
			# Two critters from game 13 and the new mix they hatch between them, in its egg.
			Things.draw(self, {"kind": "blob", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(-30, 10), 16.0)
			Things.draw(self, {"kind": "spiky", "colour": Color("8fbfe0"), "size": 1.0}, Vector2(30, 10), 16.0)
			Items._ellipse(self, Vector2(0, -2), 17.0, 21.0, Color("fbf6ea"))
			Things.draw(self, {"kind": "spiky", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(0, 0), 15.0)
		"draw":
			# A paper pad from game 12 with a crayon house drawn on it, and a crayon beside it.
			draw_rect(Rect2(-30, -30, 52, 56), Color("fffaf2"))
			draw_rect(Rect2(-30, -30, 52, 56), Color("c9b8a4"), false, 2.0)
			draw_polyline(PackedVector2Array([Vector2(-18, 0), Vector2(-18, 18), Vector2(10, 18), Vector2(10, 0), Vector2(-18, 0),
				Vector2(-4, -16), Vector2(10, 0)]), Color("4a3b33"), 3.5)
			draw_line(Vector2(32, 22), Vector2(40, -20), Color("df5454"), 8.0)
		"groups":
			# Game 11: a hand-drawn loop round two daisies; a leaf left outside it.
			_draw_loop_icon(Vector2(-10, 0), 30.0, Color("e27d8c"))
			Things.draw(self, {"kind": "daisy", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(-22, 4), 15.0)
			Things.draw(self, {"kind": "daisy", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(2, -6), 15.0)
			Things.draw(self, {"kind": "longleaf", "colour": Color("6fa866"), "size": 1.0}, Vector2(36, 18), 12.0)
		"rules":
			# World 1's two cooks: a recipe card (three steps) beside the sandwich the robot learned to make.
			draw_rect(Rect2(-40, -26, 30, 44), Color("fffaf2"))
			draw_rect(Rect2(-40, -26, 30, 44), Color("c9b8a4"), false, 2.0)
			for j in 3:
				draw_circle(Vector2(-25, -14 + j * 13), 4.5, [Color("d9a866"), Color("8cc084"), Color("df5454")][j])
			Items._ellipse(self, Vector2(20, 16), 24.0, 7.0, Color("d9a866"))
			Items._ellipse(self, Vector2(20, 9), 25.0, 5.0, Color("df5454"))
			Items._ellipse(self, Vector2(20, 3), 27.0, 5.0, Color("8cc084"))
			Items._ellipse(self, Vector2(20, -5), 24.0, 9.0, Color("e8bf7d"))
		"clues":
			# Two clue switches from world 3's busy board: colour off (faded), stem on (green ring).
			for k in 2:
				var c := Vector2(-24 + 48 * k, 0)
				draw_circle(c, 22.0, Color("fbf0dc"))
				draw_arc(c, 20.0, 0, TAU, 28, Color("6fa866") if k == 1 else Color("cbb89f"), 4.0)
			draw_circle(Vector2(-30, 2), 5.0, Color("df5454"))
			draw_circle(Vector2(-18, 2), 5.0, Color("9cc9e8"))
			draw_circle(Vector2(-24, -7), 5.0, Color("f7d46b"))
			draw_line(Vector2(22, 10), Vector2(27, -10), Color("7a5236"), 5.0)
		"testing":
			# World 5, dress for the weather: a snowy window over a little doll in a wool hat.
			draw_rect(Rect2(-42, -40, 34, 34), Color("cfe3f2"))
			draw_rect(Rect2(-42, -40, 34, 34), Color("a9795a"), false, 3.0)
			Clothes.draw_weather(self, "snow", Vector2(-25, -23), 14.0)
			Clothes.draw_doll(self, Vector2(14, 8), 30.0, {"head": Clothes.plain("woolhat")})
		"training":
			Items.draw(self, {"kind": "apple_red", "colour": Color("df5454"), "size": 1.0}, Vector2(-24, 6), 30.0)
			Items.draw(self, {"kind": "pear", "colour": Color("bccb62"), "size": 1.0}, Vector2(28, 6), 30.0)
		"missing":
			# World 4, the robot gardener: a drooping plant in its pot and a watering can with a drop.
			draw_colored_polygon(PackedVector2Array([Vector2(-36, 14), Vector2(-12, 14), Vector2(-16, 34), Vector2(-32, 34)]),
				Color("c98f58"))
			draw_polyline(PackedVector2Array([Vector2(-24, 14), Vector2(-24, -6), Vector2(-18, -16), Vector2(-8, -14)]), Color("7fae76"), 4.0)
			Items._ellipse(self, Vector2(-6, -8), 9.0, 5.0, Color("8cc084"), 1.1)
			Items._ellipse(self, Vector2(-34, -2), 8.0, 4.5, Color("8cc084"), 0.6)
			draw_rect(Rect2(8, -4, 30, 26), Color("8fa8e0"))
			draw_line(Vector2(8, 4), Vector2(-4, -12), Color("8fa8e0"), 5.0)
			draw_arc(Vector2(23, -4), 11.0, PI, TAU, 12, Color("6f8fc4"), 4.0)
			Items._ellipse(self, Vector2(-8, -1), 3.0, 4.5, Color("9cc9e8"))

## A loop drawn by hand (games 11 and 15): a slightly uneven ring.
func _draw_loop_icon(at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var a := i * TAU / 32.0
		pts.append(at + Vector2.from_angle(a) * r * (1.0 + 0.06 * sin(a * 3.0 + 1.0)))
	draw_polyline(pts, col, 3.5, true)


## A puffy cloud at `dist` from the centre and angle `a`, upright for the kids at the nearest edge.
func _draw_cloud(dist: float, a: float, size: float) -> void:
	var p := CENTRE + Vector2.from_angle(a) * dist
	draw_set_transform(p, a - PI / 2.0, Vector2.ONE * size * 1.2)
	var col := Color(1.0, 0.99, 0.96, 0.9)
	Items._ellipse(self, Vector2(0, 16), 52, 9, Color(0.55, 0.65, 0.72, 0.12))   # a faint shadow under it
	for b in [Vector3(-34, 4, 20), Vector3(-12, -8, 26), Vector3(16, -12, 30), Vector3(40, 2, 20), Vector3(4, 6, 24)]:
		draw_circle(Vector2(b.x, b.y), b.z, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A little bird gliding round the table, its wings beating slowly.
func _draw_bird(dist: float, a: float, phase: float) -> void:
	var p := CENTRE + Vector2.from_angle(a) * (dist + 6.0 * sin(_time * 0.6 + phase))
	draw_set_transform(p, a - PI / 2.0, Vector2.ONE)   # upright for the kids at the nearest edge
	var flap := 4.0 * sin(_time * 3.0 + phase * 2.0)   # the wing tips rise and fall a little
	var col := Color("7d6e64")
	# A doodled bird: two curved wings meeting in the middle, like a soft "m".
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for j in 7:
		var t := j / 6.0
		var y := -sin(t * PI) * (10.0 + flap) + t * 4.0
		left.append(Vector2(-24.0 + t * 24.0, y + (1.0 - t) * flap))
		right.append(Vector2(24.0 - t * 24.0, y + (1.0 - t) * flap))
	draw_polyline(left, col, 4.0)
	draw_polyline(right, col, 4.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
