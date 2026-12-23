class_name Menu
extends Node2D
## The start screen: players choose which game (world) to play. Placeholder look: the real design comes later.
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
	{"id": "rules", "scene": ""},                     # 1: rules vs learning
	{"id": "training", "scene": "res://main.tscn"},   # 2: training data (levels 1-3)
	{"id": "clues", "scene": ""},                     # 3: patterns and features
	{"id": "missing", "scene": ""},                   # 4: bad or missing examples
	{"id": "testing", "scene": ""},                   # 5: testing and fixing
	{"id": "next", "scene": ""},                      # 6: prediction
	{"id": "trying", "scene": ""},                    # 7: learning by trying (reward)
	{"id": "questions", "scene": ""},                 # 8: yes/no questions (decision trees)
	{"id": "helpers", "scene": ""},                   # 9: tiny helpers vote (neural networks, ages 9-12)
	{"id": "mistakes", "scene": ""},                  # 10: AI can be wrong; people are in charge
	{"id": "groups", "scene": ""},                    # 11: finding groups on its own (clustering)
	{"id": "draw", "scene": ""},                      # 12: draw and guess (recognising drawings)
	{"id": "make", "scene": ""},                      # 13: making something new (generative)
	{"id": "suggest", "scene": ""},                   # 14: suggestions (recommendations)
	{"id": "free", "scene": ""},                      # 15: free play: train your own robot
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
		"draw": "Lukis dan teka", "make": "Cipta benda baru", "suggest": "Mungkin anda suka", "free": "Main bebas"},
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


func _input(event: InputEvent) -> void:
	var e := event as InputEventScreenTouch
	if e == null:
		var d := event as InputEventScreenDrag
		if d != null and _touches.has(d.index) and d.position.distance_to(_touches[d.index]["pos"]) > 14.0:
			_touches[d.index] = {"pos": d.position, "since": _time}
		return
	if not e.pressed:
		_touches.erase(e.index)
		return
	if e.position.distance_to(CENTRE) > TABLE_R:
		return
	_touches[e.index] = {"pos": e.position, "since": _time}
	_tap(e.position)


func _tap(p: Vector2) -> void:
	robot.face_toward(p)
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
	# once a world is chosen.
	var want := 0.0 if not _touches.is_empty() or _picked >= 0 else SPIN_SPEED
	spin_speed = move_toward(spin_speed, want, SPIN_EASE * delta)
	spin = fmod(spin + spin_speed * delta, TAU)
	# A finger resting on the robot makes it purr.
	for t in _touches.values():
		if _time - t["since"] >= PURR_AFTER and (t["pos"] as Vector2).distance_to(CENTRE) <= Robot.BODY_R \
				and robot.mood() in ["idle", "giggle", "purr", "happy"]:
			robot.set_mood("purr", 0.3)
	queue_redraw()


# ---------------------------------------------------------------- drawing (placeholder look)

func _draw() -> void:
	draw_circle(CENTRE, TABLE_R, Color("f3e9dc"))
	draw_arc(CENTRE, INNER_R, 0, TAU, 128, Color("e6d6c1"), 6.0)
	draw_arc(CENTRE, OUTER_R, 0, TAU, 160, Color("ece0cf"), 5.0)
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
	draw_set_transform(p, rot, Vector2(1.0 + f, 1.0 - f))
	var r := tile_r(i)
	var font := ThemeDB.fallback_font
	if is_ready(i):
		draw_circle(Vector2.ZERO, r, Color("fffaf2"))
		draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color("4caf50"), 8.0)
		_draw_icon(WORLDS[i]["id"])
	else:
		# An empty place for a world that isn't made yet.
		var dots := 24 if i < INNER_COUNT else 20
		for j in dots:
			var a := j * TAU / dots
			draw_arc(Vector2.ZERO, r - 4, a, a + TAU / (dots * 2.0), 4, Color("cbb89f"), 5.0)
		var size := int(r * 0.55)
		draw_string(font, Vector2(-r, size * 0.35), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, size,
			Color("d9c8b0"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if TEXT[lang].has(WORLDS[i]["id"]):
		var title: String = TEXT[lang][WORLDS[i]["id"]]
		var inner := i < INNER_COUNT
		var size := TITLE_SIZE if inner else OUTER_TITLE_SIZE
		var least := TITLE_MIN if inner else OUTER_TITLE_MIN
		var widest := TITLE_W if inner else OUTER_TITLE_W
		while size > least and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > widest:
			size -= 1
		var col := Color("5d4037") if is_ready(i) else Color("b8a58c")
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


## A picture for each ready world (placeholder).
func _draw_icon(id: String) -> void:
	match id:
		"training":
			Items.draw(self, {"kind": "apple_red", "colour": Color("df5454"), "size": 1.0}, Vector2(-26, 6), 30.0)
			Items.draw(self, {"kind": "pear", "colour": Color("c9cf6a"), "size": 1.0}, Vector2(30, 6), 30.0)
