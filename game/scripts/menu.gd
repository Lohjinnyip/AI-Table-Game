class_name Menu
extends Node2D
## The game menu: players choose which game (world) to play. Soft crayon look: a sky playground (see drawing).
## It comes after the start screen (StartPick), where kids pick what to learn: AI (WORLDS) or Jawi (JAWI_WORLDS, one
## ring of 3); `side` says which. A house button at the rim (BackButton) goes back there.
##
## The worlds sit in two rings around the robot, each facing the nearest edge of the round table: the 5 core worlds
## on the inner ring, 10 more places on the outer ring. A world that isn't made yet is an empty dashed place: tapping
## it only makes it wiggle. Tapping a ready world starts it. Nothing scrolls: all 15 are always on the table.
## Like everywhere else, everything answers a poke: the robot giggles (and purrs if you rest a finger on it).

## A ready world was chosen (its id from worlds()).
signal chosen(id: String)
## A house button was tapped: back to the start screen.
signal back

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

## The Jawi side (the user, 31 Dec 2026: "JAWI > then go to another game screen same rounding but different games"):
## the three games of the "Misi Jawi Terengganu" page, made as play spaces (picked: open play, a hint hand, wishes that
## grow the world, no voice yet). One ring of three, bigger bubbles. `scene` is the play space's own script.
const JAWI_WORLDS := [
	{"id": "huruf", "scene": "res://scripts/play_jawi_huruf.gd"},   # letters: match the same Jawi letter (a school)
	{"id": "padan", "scene": "res://scripts/play_jawi_padan.gd"},   # words: a Jawi word tag for each thing (Pasar Payang)
	{"id": "susun", "scene": "res://scripts/play_jawi_susun.gd"},   # build a word from its parts (Pantai Batu Buruk)
]
const JAWI_TEXT := {
	"en": {"huruf": "Jawi letters", "padan": "Payang market", "susun": "Batu Buruk beach"},
	"ms": {"huruf": "Huruf Jawi", "padan": "Pasar Payang", "susun": "Pantai Batu Buruk"},
	"zh": {"huruf": "爪夷字母", "padan": "巴刹配对", "susun": "海边拼字"},
}
const JAWI_TILE := 104.0     # the Jawi side's three landmarks: bigger, a little further out, their titles outside them
const JAWI_R := 234.0
const JAWI_TITLE_R := 366.0
## Which menu shows: "ai" (WORLDS, two rings) or "jawi" (JAWI_WORLDS), as picked on the start screen. Static, so the
## house buttons in a game come back to the same menu.
static var side := "ai"


static func worlds() -> Array:
	return JAWI_WORLDS if side == "jawi" else WORLDS


## How many worlds are on the inner ring (the Jawi side has only that one).
static func inner_count() -> int:
	return JAWI_WORLDS.size() if side == "jawi" else INNER_COUNT


const TEXT := {
	"en": {"rules": "Two cooks", "training": "Fruit shop", "clues": "Bug hunt",
		"missing": "Robot gardener", "testing": "Dress the doll",
		"next": "Train ride", "trying": "Robot puppy", "questions": "Rock pool",
		"helpers": "Busy road", "mistakes": "Pet show", "groups": "Flower meadow",
		"draw": "Art table", "make": "Make a critter", "suggest": "Picnic", "free": "Toy room"},
	"ms": {"rules": "Dua tukang masak", "training": "Kedai buah", "clues": "Cari serangga",
		"missing": "Robot tukang kebun", "testing": "Pakaikan anak patung",
		"next": "Naik kereta api", "trying": "Anak anjing robot", "questions": "Kolam batu",
		"helpers": "Jalan sibuk", "mistakes": "Pertunjukan haiwan", "groups": "Padang bunga",
		"draw": "Meja lukisan", "make": "Cipta makhluk", "suggest": "Berkelah", "free": "Bilik mainan"},
	"zh": {"rules": "两个厨师", "training": "水果店", "clues": "找虫子",
		"missing": "机器人园丁", "testing": "给娃娃穿衣服",
		"next": "坐火车", "trying": "机器小狗", "questions": "海边水池",
		"helpers": "热闹的马路", "mistakes": "宠物秀", "groups": "花草地",
		"draw": "画画桌", "make": "做小动物", "suggest": "野餐", "free": "玩具房"},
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
const TITLES_SHADER := preload("res://shaders/menu_titles.gdshader")
const START_DELAY := 0.35    # a chosen tile squishes this long before its world starts
const PURR_AFTER := 0.8

## The language on the table: "en", "ms", "zh" or "jawi" (see Lang; picked with the gear buttons, SettingsButton). Static, so it stays
## when the menu is made again (after a game, or when the table has been idle). The table starts in Malay (it goes
## to Terengganu; the user, 30 Dec 2026).
static var lang := "ms"
static var _cjk_added := false
var settings: SettingsButton
var back_button: BackButton
var robot: Robot
var _time := 0.0
var _squish: Array[float] = []   # per tile: seconds of squish left
var _wobble: Array[float] = []   # per tile: seconds of wobble left
var _ripples: Array = []         # [pos, age]
var _touches := {}               # index -> {pos, since}
var _picked := -1
var spin := 0.0                  # how far the rings have turned (radians)
var spin_speed := SPIN_SPEED
var _bg: Baked                   # what never changes (see the drawing section)
var _rings: Baked                # the bubbles and titles, turned as one piece
var _titles: Baked               # with the pixel look: the titles on their own, smooth at the screen's full size over
                                 # the pixel view (PixelScreen.top; the user, 29 Dec 2026: "keep the menu titles
                                 # smooth"); the bubbles in _rings are pixel art
# With the pixel look, instead of _rings (see "Bubbles with the pixel look" below):
var _sheet: SubViewport          # every bubble's finished pixel picture, one texel per art pixel, made once
var _sheet_painter: Node2D
var _sheet_left := -1            # frames the sheet is still drawn (-1: until every bubble's picture is ready)
var _glide: Node2D               # draws the bubbles from the sheet, gliding, over the pixel view (PixelScreen.top)
var _glide_mat: ShaderMaterial
var _still: Node2D               # or in the pixel view, under the player picker (the rings have stopped by then)
var _bubble_paint: Array[Callable] = []   # per bubble: paints it for its picture
var _disc: Array[PackedVector2Array] = []   # per bubble: the disc it is shown on (round (0, 0), game pixels)
var _disc_uv: Array[PackedVector2Array] = []   # and where each corner is on the sheet
var _fx: Node2D                  # live bubbles and ripples, above the rings
var _live: Array[int] = []       # bubbles drawn live (squishing or wobbling), so left out of _rings
var _leaving := {}               # bubble -> frames it is still drawn live after it stopped (see _process)


static func is_ready(i: int) -> bool:
	var scene: String = worlds()[i]["scene"]
	return scene != "" and (not scene.ends_with(".gd") or ResourceLoader.exists(scene))


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("1b2a2f"))   # outside the round table, as in the levels
	add_child(Sfx.new())
	BeltLevel.shared_turn = 0.0   # the next visitors' game starts unturned
	BeltLevel.talked.clear()      # and the robot says each level's lines again (RobotTalk)
	for i in worlds().size():
		_squish.append(0.0)
		_wobble.append(0.0)
	_bg = Baked.new(_paint_background)
	_bg.ring = Vector2(0.0, 548.0)   # only the round table: the corners are off the round screen (GPU time)
	if side == "jawi" and not PixelScreen.on:   # under the turning map (_rings) only the middle and the rim show
		_bg.ring = Vector2(0.0, MAP_IN + 4.0)
		_bg.ring_also = Vector2(MAP_OUT - 4.0, 548.0)
	_bg.show_behind_parent = true   # under the clouds and birds (the menu's own drawing)
	add_child(_bg)
	if PixelScreen.on:
		_make_glide()
	else:
		_rings = Baked.new(_paint_rings, Rect2(0, 0, 1080, 1080), CENTRE)
		_rings.pixel_art = true
		# Only the band the bubbles are in (inner ones start at 128, outer ones end at 480, plus a little for shadows
		# and wobble), out to the outer titles, which curve outside the outer bubbles (OUTER_TITLE_R): every pixel shown
		# costs GPU time on the table, see-through ones too.
		_rings.ring = Vector2(INNER_R - INNER_TILE - 16.0, OUTER_TITLE_R + 12.0)
		if side == "jawi":   # the map turns with the landmarks, from the robot's cloud out to the rim
			_rings.ring = Vector2(MAP_IN, MAP_OUT)
		_rings.ring_centre = CENTRE
		add_child(_rings)
	if PixelScreen.on:
		_titles = Baked.new(_paint_titles, Rect2(0, 0, 1080, 1080), CENTRE)
		# Only the two thin bands the words are in (letters stand on the baseline, towards the middle): it is drawn at
		# the screen's full size, and every pixel shown costs GPU time on the table.
		_titles.ring = Vector2(title_r() - TITLE_SIZE - 10.0, title_r() + 12.0)
		_titles.ring_also = Vector2(OUTER_TITLE_R - OUTER_TITLE_SIZE - 10.0, OUTER_TITLE_R + 12.0)
		_titles.ring_centre = CENTRE
		var tm := ShaderMaterial.new()
		tm.shader = TITLES_SHADER
		_titles.show_material = tm
		if PixelScreen.top != null:
			PixelScreen.top.add_child(_titles)
		else:
			add_child(_titles)   # (checks that make a menu on its own)
	_fx = Node2D.new()
	_fx.draw.connect(func(): _draw_fx(_fx))
	add_child(_fx)
	robot = Robot.new()
	robot.position = CENTRE
	robot.look_at_pos = CENTRE + Vector2(0, 200)
	add_child(robot)
	add_chinese_font()
	Lang.setup_font()
	settings = SettingsButton.new()
	settings.language_changed.connect(func(_l): _rebake_rings())
	back_button = BackButton.new()
	back_button.settings = settings
	back_button.pressed.connect(func(): back.emit())
	add_child(back_button)
	add_child(settings)   # last child: it gets touches before the menu


## Chinese letters: the built-in font has none, so the system's Chinese font is added once as its fallback (Android
## has Noto Sans CJK; Windows has Microsoft YaHei). Nothing is bundled. Every draw_string and draw_char with
## ThemeDB.fallback_font then shows Chinese, in the menu and in the levels.
static func add_chinese_font() -> void:
	if _cjk_added:
		return
	_cjk_added = true
	var cjk := SystemFont.new()
	cjk.font_names = PackedStringArray(["Noto Sans CJK SC", "Noto Sans SC", "Source Han Sans SC", "Microsoft YaHei",
		"PingFang SC", "sans-serif"])
	var base := ThemeDB.fallback_font
	var fb := base.fallbacks
	fb.append(cjk)
	base.fallbacks = fb


## Where tile `i` is when the rings have turned by `turn`.
static func ring_pos(i: int, turn := 0.0) -> Vector2:
	if side == "jawi":
		return CENTRE + Vector2.from_angle(INNER_START + turn + i * TAU / inner_count()) * JAWI_R
	if i < inner_count():
		return CENTRE + Vector2.from_angle(INNER_START + turn + i * TAU / inner_count()) * INNER_R
	var outer := worlds().size() - inner_count()
	return CENTRE + Vector2.from_angle(OUTER_START + turn + (i - inner_count()) * TAU / outer) * OUTER_R


## The inner titles' baseline (the Jawi side's are further out, past its bigger landmarks).
static func title_r() -> float:
	return JAWI_TITLE_R if side == "jawi" else TITLE_R


static func tile_r(i: int) -> float:
	if side == "jawi":
		return JAWI_TILE
	return INNER_TILE if i < inner_count() else OUTER_TILE


## Where tile `i` is now.
func tile_pos(i: int) -> Vector2:
	return ring_pos(i, spin)


## Which tile is at `p` now, or -1.
func tile_at(p: Vector2) -> int:
	for i in worlds().size():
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
	create_tween().tween_callback(func(): chosen.emit(worlds()[i]["id"])).set_delay(START_DELAY)


func _exit_tree() -> void:
	if _titles != null and _titles.get_parent() != self:
		_titles.queue_free()   # it lives in PixelScreen.top, outside the menu
		_titles = null
	if _glide != null and _glide.get_parent() != self:
		_glide.queue_free()   # (the same)
		_glide = null


func _process(delta: float) -> void:
	_time += delta
	for i in worlds().size():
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
	# Bubbles squishing or wobbling are drawn live; the rest stay in the turning picture (_rings).
	var live: Array[int] = []
	for i in worlds().size():
		if _squish[i] > 0.0 or _wobble[i] > 0.0:
			live.append(i)
	if _rings == null:
		_update_glide()   # (the pixel look: every bubble glides from the sheet, squishing ones too)
	elif live != _live:
		for i in _live:
			if not live.has(i):
				_leaving[i] = 2   # its baked copy shows from the next frame: draw it live till then, so it never blinks
		_live = live
		_rings.rebake()   # (titles never move on their own: _titles keeps them all)
	for i in _leaving.keys():
		_leaving[i] -= 1
		if _leaving[i] < 0:
			_leaving.erase(i)
	if _rings != null:
		_rings.rotation = spin
	if _titles != null:
		_titles.rotation = spin
		_cover_titles()
	queue_redraw()
	_fx.queue_redraw()


# ---------------------------------------------------------------- drawing: a soft crayon "sky playground"
# The worlds float like bubbles in a soft sky round the robot, which sits on a cloud. In the background, clouds
# drift slowly round the table and a few little birds glide by. All motion is slow and gentle, never flickering
# (strong or fast flicker hurts to look at): a cloud takes minutes to go round, and the wings beat about twice in
# 4 seconds.

## Each built world's bubble rim, in its own theme's colour (README section 3: one theme per world).
const THEME_RIM := {"training": Color("e58f6a"), "missing": Color("6fa866"), "testing": Color("c9a27a"),
	"clues": Color("b39ddb"), "next": Color("df5454"), "rules": Color("9cc9e8"), "groups": Color("8cc084"), "draw": Color("8fbfe0"), "make": Color("c497d6"), "suggest": Color("f2a649"), "free": Color("eeb07a"), "trying": Color("eeb050"), "questions": Color("6fb7c4"), "helpers": Color("f5c242"), "mistakes": Color("e27d8c"),
	"huruf": Color("2f8f7a"), "padan": Color("e58f6a"), "susun": Color("6fb7c4")}
## Clouds: [distance from the centre, where it starts (radians), size]. They sit between and outside the rings.
const CLOUDS := [[318.0, 0.3, 1.0], [318.0, 2.5, 0.85], [318.0, 4.4, 0.9],
	[492.0, 1.1, 0.75], [492.0, 3.4, 0.85], [492.0, 5.3, 0.7]]
const CLOUD_SPEED := TAU / 240.0   # one lap in 4 minutes, a little slower than the rings
## Birds: [distance from the centre, where it starts (radians)].
const BIRDS := [[372.0, 0.8], [262.0, 3.0], [455.0, 4.9]]
const BIRD_SPEED := TAU / 150.0
const SKY := Color("d8e9f2")
const SKY_MIDDLE := Color("f8f1e6")


# Speed (measured on the real table, 24 Dec 2026): drawing all of this every frame took ~90 ms of GDScript, so the
# menu ran at 8 fps. Now the parts that don't change are drawn once into textures (Baked) and only moved:
# - _bg: the sky, rim, bubble trails and the robot's cloud, which never change;
# - _rings: every world bubble and title, drawn unturned; the whole picture turns with `spin` (the rings turn as
#   one piece). A bubble that is squishing or wobbling is left out of it and drawn live (_draw_fx) until it stops.
#   With the pixel look, instead: each bubble's pixel picture made once (_sheet) and drawn gliding over the pixel
#   view every frame (_glide; see "bubbles with the pixel look").
# Only the clouds and birds (_draw) and the live bubbles and ripples (_draw_fx) are drawn every frame.

## The menu's own drawing, between the background and the rings: the drifting clouds and gliding birds.
func _draw() -> void:
	if side != "jawi":   # (the Jawi side's map covers the whole table: its kites and birds fly in _fx, over it)
		for c in CLOUDS:
			_draw_cloud(self, c[0] + 4.0 * sin(_time * 0.4 + c[1] * 3.0), c[1] + _time * CLOUD_SPEED, c[2])
		for b in BIRDS:
			_draw_bird(self, b[0], b[1] + _time * BIRD_SPEED, b[1])


## The Jawi side: wau kites drifting slowly round over the map, and the birds.
func _draw_sky(ci: CanvasItem) -> void:
	if side == "jawi":
		for k in KITES.size():
			var c: Array = KITES[k]
			var a: float = c[1] + _time * CLOUD_SPEED
			var p: Vector2 = CENTRE + Vector2.from_angle(a) * (c[0] + 5.0 * sin(_time * 0.5 + k * 2.0))
			Stamp.draw(ci, "menu wau %d" % k, Vector2(84, 74), _paint_wau.bind(k), p, a - PI / 2.0 + 0.12 * sin(_time * 0.7 + k),
				Color.WHITE, Vector2.ONE * c[2])
		for b in [[430.0, 0.8], [505.0, 3.0], [445.0, 4.9]]:   # (out past the landmarks and their titles)
			_draw_bird(ci, b[0], b[1] + _time * BIRD_SPEED, b[1])


## The parts that never change (baked once into _bg).
func _paint_background(ci: CanvasItem) -> void:
	# The sky: cream round the robot, fading to a soft blue at the edge.
	for k in 20:
		var t := k / 20.0
		ci.draw_circle(CENTRE, TABLE_R * (1.0 - t), SKY.lerp(SKY_MIDDLE, smoothstep(0.0, 0.8, t)))
	for i in 48:   # the wooden rim, as in the levels
		var a0 := i * TAU / 48.0
		ci.draw_arc(CENTRE, TABLE_R - 10.0, a0, a0 + TAU / 48.0 + 0.005, 6, Color("e0bf94") if i % 2 == 0 else Color("d8b488"), 20.0)
	if side == "jawi":
		if PixelScreen.on:
			_paint_map(ci)   # (the pixel look has no turning picture: the map stays still and the landmarks glide)
		return   # (the map draws the robot's cloud too)
	# Trails of little bubbles along the two rings the worlds float round.
	for ring in [[INNER_R, 60], [OUTER_R, 96]]:
		for j in ring[1]:
			ci.draw_circle(CENTRE + Vector2.from_angle(j * TAU / ring[1]) * ring[0], 3.5, Color(1, 1, 1, 0.6))
	# The robot's cloud: a puffy ring it sits on.
	ci.draw_circle(CENTRE, 94.0, Color("fffaf2"))
	for j in 14:
		ci.draw_circle(CENTRE + Vector2.from_angle(j * TAU / 14.0) * 94.0, 20.0 + 3.0 * sin(j * 2.1), Color("fffaf2"))


## Every bubble and title that isn't moving on its own, unturned (baked into _rings, which turns them all). With the
## pixel look, the titles are in _titles instead.
func _paint_rings(ci: CanvasItem) -> void:
	if side == "jawi":
		_paint_map(ci)
	for i in worlds().size():
		if not _live.has(i):
			_draw_tile(ci, i, 0.0, 1 if _titles != null else 0)


## Every bubble's title, unturned (the pixel look: baked into _titles; a title never squishes or wobbles).
func _paint_titles(ci: CanvasItem) -> void:
	for i in worlds().size():
		_draw_tile(ci, i, 0.0, 2)


## _titles is drawn over the whole pixel view, so what the menu shows over the titles cuts a hole in them or fades
## them (menu_titles.gdshader): the gear buttons, the open settings panel and its veil, the player picker's veil.
func _cover_titles() -> void:
	_titles.visible = is_visible_in_tree()
	var gears := settings.spots()
	var fade := 1.0
	var panel := 0.0
	var rot := 0.0
	if settings.is_open():
		panel = smoothstep(0.0, 1.0, settings._fade)
		rot = settings.panel_rot()
		fade = 1.0 - 0.35 * panel   # its veil
	var picker_up := false
	for n in get_parent().get_children():
		var picker := n as PlayerPicker
		if picker != null:
			picker_up = true
			var k := clampf(picker.time / PlayerPicker.FADE_IN, 0.0, 1.0)
			fade = minf(fade, 1.0 - 0.88 * k * k * (3.0 - 2.0 * k))   # its veil (player_picker.gd's _draw)
	if _glide != null:
		# The bubbles are over the pixel view too, covered the same way; under the player picker, in the view.
		_glide.visible = _titles.visible and not picker_up
		_still.visible = picker_up
	for m: ShaderMaterial in [_titles.show_material, _glide_mat]:
		if m == null:
			continue
		m.set_shader_parameter("gear_a", gears[0])
		m.set_shader_parameter("gear_b", gears[1])
		m.set_shader_parameter("gear_r", SettingsButton.R + 7.0)
		if panel > 0.0:
			m.set_shader_parameter("panel_at", settings.panel_pos() + Vector2(0, 4).rotated(rot))   # with its shadow
			m.set_shader_parameter("panel_rot", rot)
			m.set_shader_parameter("panel_half", SettingsButton.PANEL / 2.0 + Vector2(0, 4))
		m.set_shader_parameter("panel_k", panel)
		m.set_shader_parameter("fade", fade)


func _rebake_rings() -> void:
	if _rings != null:
		_rings.rebake()
	if _titles != null:
		_titles.rebake()


## Drawn every frame above the rings: bubbles squishing or wobbling (their titles too, unless _titles has them), and
## tap ripples.
func _draw_fx(ci: CanvasItem) -> void:
	_draw_sky(ci)
	var tiles: Array = _live.duplicate()
	tiles.append_array(_leaving.keys())
	for i in tiles:
		_draw_tile(ci, i, spin, 1 if _titles != null else 0)
	for r in _ripples:
		var k: float = r[1] / 0.6
		ci.draw_arc(r[0], 20 + 50 * k, 0, TAU, 32, Color(1, 1, 1, 0.7 * (1.0 - k)), 4.0)


## Bubble `i` (and its title) as it is when the rings have turned by `turn`.
func _draw_tile(ci: CanvasItem, i: int, turn: float, part := 0) -> void:
	var p := ring_pos(i, turn)
	if part != 2:
		_draw_bubble(ci, i, p)
	if part != 1:
		_draw_title(ci, i, p)


## Bubble `i` at `p` (part of _draw_tile).
func _draw_bubble(ci: CanvasItem, i: int, p: Vector2) -> void:
	var rot := _bubble_rot(i, p)
	var r := tile_r(i)
	if is_ready(i):   # a soft shadow below the bubble, towards the player
		ci.draw_circle(p + (p - CENTRE).normalized() * 7.0, r, BUBBLE_SHADOW)
	ci.draw_set_transform(p, rot, _bubble_squish(i))
	_paint_face(ci, i)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


const BUBBLE_SHADOW := Color(0.3, 0.35, 0.42, 0.12)


## How bubble `i` at `p` is turned: upright for the player at the nearest edge, plus its wobble.
func _bubble_rot(i: int, p: Vector2) -> float:
	return (p - CENTRE).angle() - PI / 2.0 + sin(_wobble[i] * 30.0) * 0.12 * _wobble[i]


## How bubble `i` is stretched as it squishes (chosen), in its own frame.
func _bubble_squish(i: int) -> Vector2:
	var f := 0.0
	if _squish[i] > 0.0:
		var k := 1.0 - _squish[i] / START_DELAY
		f = sin(k * TAU) * 0.12 * (1.0 - k)
	return Vector2(1.0 + f, 1.0 - f)


# ---------------------------------------------------------------- bubbles with the pixel look
# The user, 29 Dec 2026: turned as one picture of both rings on the art-pixel grid, the bubbles rippled ("maybe its due
# to the speed and the amount of pixels within the art that causes the wave": each bubble landed between art pixels
# anew every frame, so its rim, road and bus re-stepped about 13 times a second). Kept on the grid instead, they
# jumped a whole art pixel at a time ("shaking uncontroblle and iss not smooth anymore"). On a grid of art pixels a
# moving picture can only do one or the other, so the bubbles aren't on it: each bubble's finished pixel picture is
# made once (_sheet, one texel per art pixel, outline and all) and drawn from there at the screen's full size over
# the pixel view (_glide, menu_bubbles.gdshader), so its pixels glide and turn with it like a sticker and never
# re-step. A tapped bubble squishes as the same picture (drawn live, it showed the crayon look for a moment: the
# user, "i can briefly see the crayon version").

const SHEET_COLS := 4
const SHEET_CELL := 112   # art pixels: the biggest bubble with its shadow and outline (2 x 93 game pixels = 110)


func _make_glide() -> void:
	for i in worlds().size():
		_bubble_paint.append(_paint_bubble.bind(i))
		Stamp.keep("menu bubble %s %d" % [side, i], self)   # made once: never freed for going unused while the menu is there
	var rows := ceili(worlds().size() / float(SHEET_COLS))
	_sheet = SubViewport.new()
	_sheet.size = Vector2i(SHEET_COLS, rows) * SHEET_CELL
	_sheet.transparent_bg = true
	_sheet.disable_3d = true
	_sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_sheet_painter = Node2D.new()
	_sheet_painter.draw.connect(_paint_sheet)
	_sheet.add_child(_sheet_painter)
	add_child(_sheet)
	_sheet.canvas_transform = Transform2D(0.0, Vector2.ONE * PixelArt.ART, 0.0, Vector2.ZERO)   # game pixels -> art pixels
	# (set once it is in the tree)
	var sheet_size := Vector2(_sheet.size)
	for i in worlds().size():
		var r := tile_r(i) + 9.0   # the bubble, its shadow (7 down) and its outline
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		for k in 40:
			var p := Vector2.from_angle(k * TAU / 40.0) * r
			pts.append(p)
			uvs.append((_sheet_middle(i) + p * PixelArt.ART) / sheet_size)
		_disc.append(pts)
		_disc_uv.append(uvs)
	_glide = Node2D.new()
	_glide.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # (menu_bubbles.gdshader keeps the pixels square)
	_glide_mat = ShaderMaterial.new()
	_glide_mat.shader = preload("res://shaders/menu_bubbles.gdshader")
	_glide.material = _glide_mat
	_glide.draw.connect(func(): _draw_glide(_glide))
	# While the player picker is up its veil and buttons must be over the bubbles, so they are drawn in the pixel
	# view instead (where _rings would be). The rings stop turning once a world is picked, so nothing moves there.
	_still = Node2D.new()
	_still.visible = false
	_still.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var premul := CanvasItemMaterial.new()
	premul.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA   # (the sheet holds colours times alpha)
	_still.material = premul
	_still.draw.connect(func(): _draw_glide(_still))
	add_child(_still)
	if PixelScreen.top != null:
		PixelScreen.top.add_child(_glide)   # (under _titles, added after it)
	else:
		add_child(_glide)   # (checks that make a menu on its own)


## The middle of bubble `i`'s place on the sheet, in art pixels: the middle of an art pixel, so its pixel picture (a
## whole number of art pixels and a half each way) lands texel for texel.
func _sheet_middle(i: int) -> Vector2:
	return Vector2(i % SHEET_COLS, i / SHEET_COLS) * SHEET_CELL + Vector2.ONE * (SHEET_CELL / 2 + 0.5)


## Every bubble, unturned, on the sheet (only until they are all made: then the sheet keeps the picture).
func _paint_sheet() -> void:
	if not Stamp.has("menu bubble %s %d" % [side, worlds().size() - 1]):
		Stamp.allow_more(worlds().size())   # all made in one frame as the menu opens (a hitch is allowed there)
	for i in worlds().size():
		var key := "menu bubble %s %d" % [side, i]
		# Nothing until it is made (drawn directly meanwhile, it would be the crayon drawing).
		Stamp.draw(_sheet_painter, key, Vector2.ONE * (tile_r(i) + 8.0), _bubble_paint[i],
			_sheet_middle(i) / PixelArt.ART, 0.0, Color.WHITE if Stamp.is_ready(key) else Color(1, 1, 1, 0))


## Once a frame: draws the sheet until every picture is made (and a couple of frames more), then stops; the bubbles
## glide every frame.
func _update_glide() -> void:
	var made := true
	for i in worlds().size():
		if not Stamp.is_ready("menu bubble %s %d" % [side, i]):
			made = false
			break
	if not made:
		_sheet_left = -1
	elif _sheet_left < 0:
		_sheet_left = 3
	if _sheet_left != 0:
		_sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		_sheet_painter.queue_redraw()
		if _sheet_left > 0:
			_sheet_left -= 1
	else:
		_sheet.render_target_update_mode = SubViewport.UPDATE_DISABLED
	(_still if _still.visible else _glide).queue_redraw()   # (which one: _cover_titles)


## Every bubble from the sheet, into `ci` (_glide or _still).
func _draw_glide(ci: CanvasItem) -> void:
	if _sheet_left < 0 or _sheet_left > 2:
		return   # the sheet isn't drawn yet
	var tex := _sheet.get_texture()
	var white := PackedColorArray([Color.WHITE])
	for i in worlds().size():
		var p := tile_pos(i)
		var xf := Transform2D(_bubble_rot(i, p), _bubble_squish(i), 0.0, p)
		ci.draw_polygon(xf * _disc[i], white, _disc_uv[i], tex)


## Bubble `i` centred on (0, 0), facing up, with its shadow (towards the player: down), for its picture.
func _paint_bubble(ci: CanvasItem, i: int) -> void:
	if is_ready(i):
		ci.draw_circle(Vector2(0, 7), tile_r(i), BUBBLE_SHADOW)
	_paint_face(ci, i)


## Bubble `i` itself, centred on (0, 0), facing up.
func _paint_face(ci: CanvasItem, i: int) -> void:
	var r := tile_r(i)
	var font := ThemeDB.fallback_font
	if side == "jawi" and is_ready(i):
		# A Jawi game: its landmark (TerengganuArt), framed in its theme's colour.
		var ring: Color = THEME_RIM.get(worlds()[i]["id"], Color("9cc9e8"))
		ci.draw_circle(Vector2.ZERO, r, Color("fffaf2"))
		match worlds()[i]["id"]:
			"huruf":
				TerengganuArt.house_front(ci, r - 8.0)
			"padan":
				TerengganuArt.market_front(ci, r - 8.0)
			"susun":
				TerengganuArt.beach_front(ci, r - 8.0)
		ci.draw_arc(Vector2.ZERO, r - 4, 0, TAU, 64, ring, 9.0)
		ci.draw_arc(Vector2.ZERO, r - 9.5, 0, TAU, 64, Color(1, 1, 1, 0.75), 2.5)
		ci.draw_arc(Vector2.ZERO, r - 15, -2.55, -1.75, 16, Color(1, 1, 1, 0.7), 5.0)   # shine
		return
	if is_ready(i):
		# A world you can play: a cream bubble with a rim in its theme's colour, a shine and its picture.
		var rim: Color = THEME_RIM.get(worlds()[i]["id"], Color("9cc9e8"))
		ci.draw_circle(Vector2.ZERO, r, Color("fffaf2"))
		ci.draw_arc(Vector2.ZERO, r - 4, 0, TAU, 64, rim, 9.0)
		ci.draw_arc(Vector2.ZERO, r - 16, 0, TAU, 64, rim.lerp(Color("fffaf2"), 0.75), 4.0)
		_draw_icon(ci, worlds()[i]["id"])
		ci.draw_arc(Vector2.ZERO, r - 15, -2.55, -1.75, 16, Color(1, 1, 1, 0.85), 5.0)   # shine
	else:
		# An empty place for a world that isn't made yet: a see-through bubble with a dashed rim and its number.
		ci.draw_circle(Vector2.ZERO, r, Color(1, 1, 1, 0.3))
		var dots := 24 if i < inner_count() else 20
		for j in dots:
			var a := j * TAU / dots
			ci.draw_arc(Vector2.ZERO, r - 4, a, a + TAU / (dots * 2.0), 4, Color("b6cad6"), 5.0)
		ci.draw_arc(Vector2.ZERO, r - 14, -2.55, -1.85, 12, Color(1, 1, 1, 0.8), 4.0)   # shine
		var size := int(r * 0.55)
		ci.draw_string(font, Vector2(-r, size * 0.35), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, size,
			Color("bfb1a2"))


## Bubble `i`'s title, round the ring by `p` (part of _draw_tile).
func _draw_title(ci: CanvasItem, i: int, p: Vector2) -> void:
	var font := ThemeDB.fallback_font
	if title_words(worlds()[i]["id"]).has("en"):
		var title := Lang.pick(title_words(worlds()[i]["id"]), lang)
		var inner := i < inner_count()
		var size := TITLE_SIZE if inner else OUTER_TITLE_SIZE
		var least := TITLE_MIN if inner else OUTER_TITLE_MIN
		var widest := TITLE_W if inner else OUTER_TITLE_W
		while size > least and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > widest:
			size -= 1
		var col := Color("4a3b33") if is_ready(i) else Color("a3958a")
		if side == "jawi":   # on the map, each title is on a cream ribbon, so it reads over land and sea
			var line := TextLine.new()
			line.add_string(title, font, size)
			var rr := title_r() - size * 0.36
			var half := (line.get_line_width() / 2.0 + 18.0) / rr
			var mid := (p - CENTRE).angle()
			var wide := size + 16.0
			var rim: Color = THEME_RIM.get(worlds()[i]["id"], Color("9cc9e8"))
			for pass_ in 2:
				var c := Color(0, 0, 0, 0.08) if pass_ == 0 else Color("fffaf2")
				var at := CENTRE + Vector2.from_angle(mid) * (3.0 if pass_ == 0 else 0.0)
				ci.draw_arc(at, rr, mid - half, mid + half, 32, c, wide)
				for e in [mid - half, mid + half]:
					ci.draw_circle(at + Vector2.from_angle(e) * rr, wide / 2.0, c)
			for e in [-1.0, 1.0]:
				ci.draw_arc(CENTRE, rr + e * (wide / 2.0 - 3.0), mid - half, mid + half, 32, Color(rim, 0.55), 2.5)
		_arc_text(ci, title, title_r() if inner else OUTER_TITLE_R, (p - CENTRE).angle(), size, col)


## `text` bent along the circle of `radius` around CENTRE, centred on `angle`, upright for the player at the
## nearest edge (as in the levels). The band between the rings is clear all the way round, so a long title
## curves past the outer bubbles instead of running into them.
func _arc_text(ci: CanvasItem, text: String, radius: float, angle: float, size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	if Lang.rtl(lang):
		_arc_shaped(ci, text, radius, angle, size, col)
		return
	var total := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var a := angle + total / radius / 2.0
	for ch in text:
		var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var mid := a - w / 2.0 / radius
		ci.draw_set_transform(CENTRE + Vector2.from_angle(mid) * radius, mid - PI / 2.0, Vector2.ONE)
		ci.draw_char(font, Vector2(-w / 2.0, 0), ch, size, col)
		a -= w / radius
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## World `id`'s title as {en, ms, zh} words (for Lang.pick).
static func title_words(id: String) -> Dictionary:
	var out := {}
	for texts in [TEXT, JAWI_TEXT]:
		for l in texts:
			if texts[l].has(id):
				out[l] = texts[l][id]
	return out


## As _arc_text, for Jawi: its letters join, so the line is shaped as a whole and each joined glyph is set on the
## curve (drawing letter by letter would break the joins and the right-to-left order).
func _arc_shaped(ci: CanvasItem, text: String, radius: float, angle: float, size: int, col: Color) -> void:
	var font := ThemeDB.fallback_font
	var line := TextLine.new()
	line.add_string(text, font, size)
	var ts := TextServerManager.get_primary_interface()
	var total := line.get_line_width()
	var x := 0.0
	for g: Dictionary in ts.shaped_text_get_glyphs(line.get_rid()):   # (left to right, as shown)
		var adv: float = g["advance"]
		var mid := angle + total / radius / 2.0 - (x + adv / 2.0) / radius
		ci.draw_set_transform(CENTRE + Vector2.from_angle(mid) * radius, mid - PI / 2.0, Vector2.ONE)
		if g["font_rid"] != RID():
			ts.font_draw_glyph(g["font_rid"], ci.get_canvas_item(), g["font_size"], Vector2(-adv / 2.0, 0) + g["offset"],
				g["index"], col)
		x += adv * g.get("repeat", 1)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A picture for each ready world, in the same style as the world itself.
func _draw_icon(ci: CanvasItem, id: String) -> void:
	match id:
		"huruf":
			# A school slate with a chalk ب, and a letter tile that matches it.
			ci.draw_rect(Rect2(-46, -40, 66, 52), Color("c98f58"))
			ci.draw_rect(Rect2(-41, -35, 56, 42), Color("3d6b5a"))
			StartPick._centred(ci, "ب", Vector2(-13, -16), 40, Color("f3efe2"))
			ci.draw_rect(Rect2(6, 8, 38, 38), Color(0.3, 0.35, 0.42, 0.15))
			ci.draw_rect(Rect2(4, 4, 38, 38), Color("fffaf2"))
			ci.draw_rect(Rect2(4, 4, 38, 38), Color("2f8f7a"), false, 3.0)
			StartPick._centred(ci, "ب", Vector2(23, 21), 30, Color("2f8f7a"))
		"padan":
			# A banana on the market stall with its Jawi word tag.
			Items.draw(ci, Items.plain("banana"), Vector2(-12, -12), 26.0)
			ci.draw_line(Vector2(6, 2), Vector2(14, 14), Color("b8946a"), 2.0)   # the tag's string
			ci.draw_rect(Rect2(-6, 12, 52, 28), Color("fffaf2"))
			ci.draw_rect(Rect2(-6, 12, 52, 28), Color("e58f6a"), false, 3.0)
			StartPick._centred(ci, "ڤيسڠ", Vector2(20, 25), 20, Color("4a3b33"))
		"susun":
			# The beach: two word parts side by side make بولا, and the ball they make.
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-50, 22), Vector2(50, 22), Vector2(36, 44), Vector2(-36, 44)]),
				Color("f2dcae"))
			Items.draw(ci, Items.plain("ball"), Vector2(0, -24), 18.0)
			for k in 2:
				var c := Vector2(20 - 40 * k, 14)
				ci.draw_circle(c, 19.0, Color("fffaf2"))
				ci.draw_arc(c, 19.0, 0, TAU, 28, Color("6fb7c4"), 3.0)
				StartPick._centred(ci, ["بو", "لا"][k], c, 20, Color("4a3b33"))
		"next":
			# Game 6's train pattern: star, moon, star, and a "?" wagon for what comes next.
			for k in 3:
				var c := Vector2(-30 + 30 * k, 6)
				ci.draw_rect(Rect2(c + Vector2(-13, -11), Vector2(26, 22)), Color("df5454") if k < 2 else Color("9cc9e8"))
				ci.draw_circle(c + Vector2(-7, 13), 4.0, Color("4a3b33"))
				ci.draw_circle(c + Vector2(7, 13), 4.0, Color("4a3b33"))
			Things.draw(ci, Things.plain("star"), Vector2(-30, -10), 11.0)
			Things.draw(ci, Things.plain("moon"), Vector2(0, -10), 11.0)
			ci.draw_string(ThemeDB.fallback_font, Vector2(22, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 16, 20, Color("4a3b33"))
		"trying":
			# Game 7's tiles: small arrows the pup learned, leading to the treat.
			for k in 2:
				var c := Vector2(-30 + 24 * k, 10 - 18 * k)
				ci.draw_line(c, c + Vector2(14, -8), Color("6b5a50"), 4.0)
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(19, -11), c + Vector2(8, -10), c + Vector2(14, -1)]), Color("6b5a50"))
			ci.draw_circle(Vector2(22, -16), 17.0, Color("e8b46a"))
			ci.draw_circle(Vector2(22, -16), 13.0, Color("efc685"))
			for d in [Vector2(17, -21), Vector2(27, -19), Vector2(21, -10)]:
				ci.draw_circle(d, 2.5, Color("8a5a3c"))
			ci.draw_circle(Vector2(-30, 22), 9.0, Color("eeb050"))   # the pup's start
		"questions":
			# Game 8's rock pool: teal water in a ring of round rocks, a fish and a crab in it, a starfish on a rock.
			Items._ellipse(ci, Vector2(0, 4), 36.0, 28.0, Color("8fcfd8"))
			Items._ellipse(ci, Vector2(-8, -6), 16.0, 7.0, Color("b5e0e6"))   # a shine on the water
			for k in 12:
				var a := k * TAU / 12.0 + 0.2
				var rr := 8.0 + 2.0 * float(k % 3 == 0)
				var c := Vector2(4, 4) + Vector2(cos(a) * 37.0, sin(a) * 29.0)
				ci.draw_circle(c, rr, Color("cdc3b6") if k % 2 == 0 else Color("ddd5ca"))
			Things.draw(ci, Things.plain("fish"), Vector2(-12, 6), 12.0)
			Things.draw(ci, Things.plain("crab"), Vector2(14, 14), 11.0)
			Things.draw(ci, Things.plain("starfish"), Vector2(30, -22), 9.0)
		"helpers":
			# Game 9's road: a grey road with a yellow kerb and a dashed middle, a bus on it and a plane above.
			var band := PackedVector2Array()
			for y in [-2.0, 6.0, 14.0, 22.0, 28.0]:
				band.append(Vector2(-sqrt(46.0 * 46.0 - y * y), y))
			for y in [28.0, 22.0, 14.0, 6.0, -2.0]:
				band.append(Vector2(sqrt(46.0 * 46.0 - y * y), y))
			ci.draw_colored_polygon(band, Color("a9a29c"))
			ci.draw_line(Vector2(-45, -2), Vector2(45, -2), Color("f5c242"), 4.0)
			ci.draw_line(Vector2(-37, 28), Vector2(37, 28), Color("f5c242"), 4.0)
			for k in 5:
				ci.draw_line(Vector2(-38 + 17 * k, 13), Vector2(-30 + 17 * k, 13), Color("fffaf2"), 3.0)
			Things.draw(ci, Things.plain("bus"), Vector2(-8, 4), 17.0)
			Things.draw(ci, Things.plain("plane"), Vector2(22, -28), 11.0)
		"mistakes":
			# Game 10: a cat wearing a bunny tag, and the pink "!" of a mistake spotted.
			Things.draw(ci, {"kind": "cat", "colour": Color("b9b1c9"), "size": 1.0}, Vector2(-12, 6), 22.0)
			ci.draw_circle(Vector2(22, -14), 13.0, Color("fbf3e4"))
			ci.draw_arc(Vector2(22, -14), 13.0, 0, TAU, 24, Color("b8946a"), 2.0)
			Things.draw(ci, {"kind": "bunny", "colour": Color("dcc8b0"), "size": 1.0}, Vector2(22, -13), 9.0)
			ci.draw_circle(Vector2(26, 18), 10.0, Color("e27d8c"))
			ci.draw_line(Vector2(26, 12), Vector2(26, 19), Color.WHITE, 3.0)
			ci.draw_circle(Vector2(26, 23), 1.6, Color.WHITE)
		"free":
			# Game 15's toy room: stacked blocks, a ball, and a teddy peeking out of a wooden toy box.
			ci.draw_rect(Rect2(-36, 14, 16, 16), Color("8fbfe0"))
			ci.draw_rect(Rect2(-20, 14, 16, 16), Color("f2b7c6"))
			ci.draw_rect(Rect2(-28, -2, 16, 16), Color("f7d46b"))
			for b in [Rect2(-36, 14, 16, 16), Rect2(-20, 14, 16, 16), Rect2(-28, -2, 16, 16)]:
				ci.draw_rect(b, Color("c9b8a4"), false, 2.0)
			Things.draw(ci, Things.plain("teddy"), Vector2(18, -6), 15.0)
			ci.draw_rect(Rect2(0, 4, 36, 26), Color("c98f58"))
			ci.draw_rect(Rect2(0, 4, 36, 6), Color("e0aa72"))   # the box's lip
			ci.draw_line(Vector2(2, 20), Vector2(34, 20), Color("a9795a"), 2.0)   # wooden planks
			ci.draw_line(Vector2(18, 10), Vector2(18, 30), Color("a9795a"), 2.0)
			ci.draw_circle(Vector2(-2, 30), 6.5, Color("e27d8c"))
			ci.draw_arc(Vector2(-2, 30), 6.5, -1.2, 0.6, 8, Color("fffaf2"), 2.0)
		"suggest":
			# A picnic mat from game 14 with a rice ball on it, a heart, and the robot's suggestion beside it.
			ci.draw_circle(Vector2(-10, 4), 28.0, Color("fffaf2"))
			ci.draw_arc(Vector2(-10, 4), 28.0, 0, TAU, 32, Color("e27d8c"), 4.0)
			Things.draw(ci, {"kind": "riceball", "colour": Color("e6dccb"), "size": 1.0}, Vector2(-10, 6), 16.0)
			Things.draw(ci, {"kind": "noodles", "colour": Color("8fbfe0"), "size": 1.0}, Vector2(34, -14), 13.0)
			ci.draw_circle(Vector2(-16, -26), 5.0, Color("e27d8c"))
			ci.draw_circle(Vector2(-8, -26), 5.0, Color("e27d8c"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-21, -24), Vector2(-3, -24), Vector2(-12, -15)]), Color("e27d8c"))
		"make":
			# Two critters from game 13 and the new mix they hatch between them, in its egg.
			Things.draw(ci, {"kind": "blob", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(-30, 10), 16.0)
			Things.draw(ci, {"kind": "spiky", "colour": Color("8fbfe0"), "size": 1.0}, Vector2(30, 10), 16.0)
			Items._ellipse(ci, Vector2(0, -2), 17.0, 21.0, Color("fbf6ea"))
			Things.draw(ci, {"kind": "spiky", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(0, 0), 15.0)
		"draw":
			# A paper pad from game 12 with a crayon house drawn on it, and a crayon beside it.
			ci.draw_rect(Rect2(-30, -30, 52, 56), Color("fffaf2"))
			ci.draw_rect(Rect2(-30, -30, 52, 56), Color("c9b8a4"), false, 2.0)
			ci.draw_polyline(PackedVector2Array([Vector2(-18, 0), Vector2(-18, 18), Vector2(10, 18), Vector2(10, 0), Vector2(-18, 0),
				Vector2(-4, -16), Vector2(10, 0)]), Color("4a3b33"), 3.5)
			ci.draw_line(Vector2(32, 22), Vector2(40, -20), Color("df5454"), 8.0)
		"groups":
			# Game 11: a hand-drawn loop round two daisies; a leaf left outside it.
			_draw_loop_icon(ci, Vector2(-10, 0), 30.0, Color("e27d8c"))
			Things.draw(ci, {"kind": "daisy", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(-22, 4), 15.0)
			Things.draw(ci, {"kind": "daisy", "colour": Color("f2b7c6"), "size": 1.0}, Vector2(2, -6), 15.0)
			Things.draw(ci, {"kind": "longleaf", "colour": Color("6fa866"), "size": 1.0}, Vector2(36, 18), 12.0)
		"rules":
			# World 1's two cooks: a recipe card (three steps) beside the sandwich the robot learned to make.
			ci.draw_rect(Rect2(-40, -26, 30, 44), Color("fffaf2"))
			ci.draw_rect(Rect2(-40, -26, 30, 44), Color("c9b8a4"), false, 2.0)
			for j in 3:
				ci.draw_circle(Vector2(-25, -14 + j * 13), 4.5, [Color("d9a866"), Color("8cc084"), Color("df5454")][j])
			Items._ellipse(ci, Vector2(20, 16), 24.0, 7.0, Color("d9a866"))
			Items._ellipse(ci, Vector2(20, 9), 25.0, 5.0, Color("df5454"))
			Items._ellipse(ci, Vector2(20, 3), 27.0, 5.0, Color("8cc084"))
			Items._ellipse(ci, Vector2(20, -5), 24.0, 9.0, Color("e8bf7d"))
		"clues":
			# Two clue switches from world 3's busy board: colour off (faded), stem on (green ring).
			for k in 2:
				var c := Vector2(-24 + 48 * k, 0)
				ci.draw_circle(c, 22.0, Color("fbf0dc"))
				ci.draw_arc(c, 20.0, 0, TAU, 28, Color("6fa866") if k == 1 else Color("cbb89f"), 4.0)
			ci.draw_circle(Vector2(-30, 2), 5.0, Color("df5454"))
			ci.draw_circle(Vector2(-18, 2), 5.0, Color("9cc9e8"))
			ci.draw_circle(Vector2(-24, -7), 5.0, Color("f7d46b"))
			ci.draw_line(Vector2(22, 10), Vector2(27, -10), Color("7a5236"), 5.0)
		"testing":
			# World 5, dress for the weather: a snowy window over a little doll in a wool hat.
			ci.draw_rect(Rect2(-42, -40, 34, 34), Color("cfe3f2"))
			ci.draw_rect(Rect2(-42, -40, 34, 34), Color("a9795a"), false, 3.0)
			Clothes.draw_weather(ci, "snow", Vector2(-25, -23), 14.0)
			Clothes.draw_doll(ci, Vector2(14, 8), 30.0, {"head": Clothes.plain("woolhat")})
		"training":
			Items.draw(ci, {"kind": "apple_red", "colour": Color("df5454"), "size": 1.0}, Vector2(-24, 6), 30.0)
			Items.draw(ci, {"kind": "pear", "colour": Color("bccb62"), "size": 1.0}, Vector2(28, 6), 30.0)
		"missing":
			# World 4, the robot gardener: a drooping plant in its pot and a watering can with a drop.
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-36, 14), Vector2(-12, 14), Vector2(-16, 34), Vector2(-32, 34)]),
				Color("c98f58"))
			ci.draw_polyline(PackedVector2Array([Vector2(-24, 14), Vector2(-24, -6), Vector2(-18, -16), Vector2(-8, -14)]), Color("7fae76"), 4.0)
			Items._ellipse(ci, Vector2(-6, -8), 9.0, 5.0, Color("8cc084"), 1.1)
			Items._ellipse(ci, Vector2(-34, -2), 8.0, 4.5, Color("8cc084"), 0.6)
			ci.draw_rect(Rect2(8, -4, 30, 26), Color("8fa8e0"))
			ci.draw_line(Vector2(8, 4), Vector2(-4, -12), Color("8fa8e0"), 5.0)
			ci.draw_arc(Vector2(23, -4), 11.0, PI, TAU, 12, Color("6f8fc4"), 4.0)
			Items._ellipse(ci, Vector2(-8, -1), 3.0, 4.5, Color("9cc9e8"))

# ---------------------------------------------------------------- the Jawi side's map of Terengganu
# The user, 31 Dec 2026: the Jawi menu "doesnt seem impressive as the 15 worlds"; picked: a Terengganu map, the three
# games as landmarks on it. A kampung with paddy fields and wooden houses (by the Huruf Jawi house), the town across
# the river (by Pasar Payang) and the sea at Batu Buruk with fishing boats (by the beach). It is baked with the
# landmarks (_rings) and turns with them, slowly, like the AI side's rings; wau kites drift round over it.

const MAP_IN := 100.0     # the map: from under the robot's cloud ...
const MAP_OUT := 522.0    # ... to the wooden rim
const MAP_LAND := Color("d3e7b6")
## Kites: [distance from the centre, where it starts (radians), size].
const KITES := [[468.0, 0.6, 0.62], [458.0, 2.8, 0.56], [474.0, 4.7, 0.6]]
const KITE_COLS := [[Color("df5454"), Color("f7d46b")], [Color("2f8f7a"), Color("f2c45a")], [Color("4f7fc4"), Color("f6b48f")]]


## The landmark angle of Jawi game `i` when the map is unturned.
static func map_angle(i: int) -> float:
	return INNER_START + i * TAU / JAWI_WORLDS.size()


func _paint_map(ci: CanvasItem) -> void:
	var a_h := map_angle(0)   # Huruf Jawi: the kampung
	var a_p := map_angle(1)   # Pasar Payang: the town by the river
	var a_s := map_angle(2)   # Batu Buruk: the sea
	ci.draw_circle(CENTRE, MAP_OUT + 2.0, MAP_LAND)
	for j in 30:   # soft patches in the grass
		var p := CENTRE + Vector2.from_angle(j * 2.39) * (150.0 + fmod(j * 97.0, 360.0))
		ci.draw_circle(p, 22.0 + fmod(j * 13.0, 24.0), MAP_LAND.darkened(0.035) if j % 2 == 0 else MAP_LAND.lightened(0.06))
	# The kampung: paddy fields, wooden houses, trees and palms.
	for j in 6:
		var a := a_h - 0.72 + j * 0.29
		TerengganuArt.paddy(ci, CENTRE + Vector2.from_angle(a) * (452.0 + 22.0 * (j % 2)), a + PI / 2.0, 74.0, 46.0,
			Color("a9cf7c") if j % 2 == 0 else Color("bcdc8c"))
	for h in [[392.0, a_h - 0.62], [418.0, a_h - 0.3], [412.0, a_h + 0.34], [404.0, a_h + 0.72], [500.0, a_h + 0.98]]:
		TerengganuArt.house_roof(ci, CENTRE + Vector2.from_angle(h[1]) * h[0], h[1] + PI / 2.0, 0.55,
			TerengganuArt.ROOF if int(h[0]) % 2 == 0 else Color("a8613f"))
	for t in [[350.0, a_h - 0.85], [330.0, a_h + 0.62], [418.0, a_h + 0.02], [500.0, a_h - 1.0], [372.0, a_h + 0.95],
			[300.0, a_h - 0.55]]:
		TerengganuArt.tree(ci, CENTRE + Vector2.from_angle(t[1]) * t[0], 0.9)
	# The road round the landmarks, and two that go out to the rim (one over the river, on a bridge).
	var road := Color("efe2c4")
	ci.draw_arc(CENTRE, JAWI_R, 0, TAU, 160, road.darkened(0.08), 34.0)
	ci.draw_arc(CENTRE, JAWI_R, 0, TAU, 160, road, 28.0)
	for a in [a_p - 0.62, a_h - 1.05]:
		var from := CENTRE + Vector2.from_angle(a) * (JAWI_R + 10.0)
		var to := CENTRE + Vector2.from_angle(a) * (MAP_OUT + 4.0)
		ci.draw_line(from, to, road.darkened(0.08), 26.0)
		ci.draw_line(from, to, road, 20.0)
	for j in 64:   # the road's dashed middle line
		var a := j * TAU / 64.0
		ci.draw_arc(CENTRE, JAWI_R, a, a + TAU / 160.0, 3, Color(1, 1, 1, 0.8), 2.5)
	# The river: in from the rim, round behind the market, out into the sea.
	var river := PackedVector2Array()
	for j in 41:
		var t := j / 40.0
		var a := lerpf(a_p - 1.0, a_p + 1.08, t)
		var r := 404.0 + 8.0 * sin(t * 9.0)
		r = lerpf(MAP_OUT + 8.0, r, smoothstep(0.0, 0.2, t))
		r = lerpf(r, 505.0, smoothstep(0.78, 1.0, t))
		river.append(CENTRE + Vector2.from_angle(a) * r)
	ci.draw_polyline(river, Color("7fbccb"), 40.0, true)
	ci.draw_polyline(river, TerengganuArt.SEA, 32.0, true)
	ci.draw_polyline(river, TerengganuArt.SEA.lightened(0.2), 6.0, true)
	var ba := a_p - 0.62   # the bridge
	var bp := CENTRE + Vector2.from_angle(ba) * 406.0
	var bx := Transform2D(ba, bp)
	ci.draw_colored_polygon(bx * PackedVector2Array([Vector2(-30, -16), Vector2(30, -16), Vector2(30, 16), Vector2(-30, 16)]),
		Color("c99a64"))
	for e in [-1.0, 1.0]:
		ci.draw_line(bx * Vector2(-30, e * 15), bx * Vector2(30, e * 15), TerengganuArt.WOOD_DARK, 4.0)
	# The town across the river: rows of shophouses with tiled roofs, and a few palms.
	var roofs := [Color("d06a4a"), Color("e08a54"), Color("c8553d"), Color("d9a05a")]
	for j in 9:
		var a := a_p - 0.5 + j * 0.13
		if absf(angle_difference(a, ba)) < 0.1:
			continue
		for row in 2:
			var c := CENTRE + Vector2.from_angle(a) * (456.0 + row * 42.0)
			if (j + row * 2) % 5 == 3:
				TerengganuArt.tree(ci, c, 0.7, TerengganuArt.LEAF_LIGHT if row == 0 else TerengganuArt.LEAF)
				continue
			var xf := Transform2D(a + PI / 2.0, Vector2(0.8, 0.8), 0.0, c)
			var col: Color = roofs[(j + row) % roofs.size()]
			ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-22, -16), Vector2(26, -12), Vector2(26, 22),
				Vector2(-22, 18)]), TerengganuArt.SHADOW)
			ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-24, -20), Vector2(24, -20), Vector2(24, 0),
				Vector2(-24, 0)]), col.lightened(0.1))
			ci.draw_colored_polygon(xf * PackedVector2Array([Vector2(-24, 0), Vector2(24, 0), Vector2(24, 18),
				Vector2(-24, 18)]), col.darkened(0.06))
			ci.draw_line(xf * Vector2(-24, 0), xf * Vector2(24, 0), col.darkened(0.25), 2.5)
	for a in [a_p - 0.8, a_p + 0.66]:
		TerengganuArt.palm(ci, CENTRE + Vector2.from_angle(a) * 330.0, a, 0.55)
	# The sea at Batu Buruk: a bay with a wavy shore, a sandy beach, foam, boats, rocks and palms.
	var shore := func(a: float) -> float:
		var d := absf(angle_difference(a, a_s)) / 1.25
		return 362.0 + 175.0 * d * d + 6.0 * sin(a * 23.0)
	var n := 72
	for j in n:
		var a0 := a_s - 1.25 + j * 2.5 / n
		var a1 := a_s - 1.25 + (j + 1) * 2.5 / n
		var s0: float = shore.call(a0)
		var s1: float = shore.call(a1)
		var quad := func(r0a: float, r0b: float, r1a: float, r1b: float, col: Color):
			if r1a - r0a < 0.5 or r1b - r0b < 0.5:
				return   # (nothing of it on the map)
			ci.draw_colored_polygon(PackedVector2Array([CENTRE + Vector2.from_angle(a0) * r0a, CENTRE + Vector2.from_angle(a1) * r0b,
				CENTRE + Vector2.from_angle(a1) * r1b, CENTRE + Vector2.from_angle(a0) * r1a]), col)
		quad.call(s0 - 42.0, s1 - 42.0, s0 + 2.0, s1 + 2.0, TerengganuArt.SAND)
		quad.call(s0 - 8.0, s1 - 8.0, s0 + 2.0, s1 + 2.0, TerengganuArt.SAND.darkened(0.07))
		quad.call(s0, s1, maxf(s0, MAP_OUT + 4.0), maxf(s1, MAP_OUT + 4.0), TerengganuArt.SEA)
		quad.call(s0, s1, minf(s0 + 16.0, MAP_OUT + 4.0), minf(s1 + 16.0, MAP_OUT + 4.0), TerengganuArt.SEA.lightened(0.18))
		var deep := 480.0
		if s0 < deep:
			quad.call(maxf(s0 + 60.0, deep), maxf(s1 + 60.0, deep), MAP_OUT + 4.0, MAP_OUT + 4.0, TerengganuArt.SEA.darkened(0.07))
	var foam := PackedVector2Array()
	for j in n + 1:
		var a := a_s - 1.25 + j * 2.5 / n
		foam.append(CENTRE + Vector2.from_angle(a) * (float(shore.call(a)) + 3.0))
	ci.draw_polyline(foam, Color(1, 1, 1, 0.85), 4.0, true)
	for w in [[430.0, a_s - 0.3], [470.0, a_s + 0.12], [450.0, a_s + 0.45], [500.0, a_s - 0.6], [415.0, a_s + 0.05],
			[505.0, a_s + 0.75], [485.0, a_s - 0.15]]:   # little waves
		var c: Vector2 = CENTRE + Vector2.from_angle(w[1]) * w[0]
		var rot: float = w[1] + PI / 2.0
		ci.draw_arc(c, 9.0, rot + PI * 1.15, rot + PI * 1.85, 8, Color(1, 1, 1, 0.65), 2.5)
	TerengganuArt.boat(ci, CENTRE + Vector2.from_angle(a_s - 0.32) * 462.0, a_s - 0.32 + PI / 2.0 + 0.3, 0.62, Color("2f8f7a"),
		Color("f7d46b"))
	TerengganuArt.boat(ci, CENTRE + Vector2.from_angle(a_s + 0.3) * 474.0, a_s + 0.3 + PI / 2.0 - 0.4, 0.58, Color("df5454"),
		Color("f2c45a"))
	TerengganuArt.boat(ci, CENTRE + Vector2.from_angle(a_s - 0.02) * 500.0, a_s + PI / 2.0 + 0.1, 0.5, Color("4f7fc4"),
		Color("f6b48f"))
	TerengganuArt.rocks(ci, CENTRE + Vector2.from_angle(a_s + 0.66) * float(shore.call(a_s + 0.66)), 0.8, 1)
	TerengganuArt.rocks(ci, CENTRE + Vector2.from_angle(a_s - 0.7) * float(shore.call(a_s - 0.7)), 0.7, 3)
	for a in [a_s - 0.95, a_s + 0.92, a_s - 0.5, a_s + 0.52]:
		TerengganuArt.palm(ci, CENTRE + Vector2.from_angle(a) * (float(shore.call(a)) - 40.0), a, 0.55)
	# The robot's cloud: a puffy ring it sits on (in the middle of the map, turning with it).
	ci.draw_circle(CENTRE, 94.0, Color("fffaf2"))
	for j in 14:
		ci.draw_circle(CENTRE + Vector2.from_angle(j * TAU / 14.0) * 94.0, 20.0 + 3.0 * sin(j * 2.1), Color("fffaf2"))


## Kite `k` drifting over the map (a stamp): a wau bulan, with a little string trailing down.
func _paint_wau(ci: CanvasItem, k: int) -> void:
	var c: Array = KITE_COLS[k % KITE_COLS.size()]
	ci.draw_line(Vector2(0, 54), Vector2(-10, 74), Color(0.42, 0.35, 0.31, 0.5), 2.0)
	TerengganuArt.wau(ci, Vector2(0, 4), 0.0, 0.9, c[0], c[1])


## A loop drawn by hand (games 11 and 15): a slightly uneven ring.
func _draw_loop_icon(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var a := i * TAU / 32.0
		pts.append(at + Vector2.from_angle(a) * r * (1.0 + 0.06 * sin(a * 3.0 + 1.0)))
	ci.draw_polyline(pts, col, 3.5, true)


## A puffy cloud at `dist` from the centre and angle `a`, upright for the kids at the nearest edge.
func _draw_cloud(ci: CanvasItem, dist: float, a: float, size: float) -> void:
	var p := CENTRE + Vector2.from_angle(a) * dist
	Stamp.draw(ci, "menu cloud", Vector2(62, 46), _paint_cloud, p, a - PI / 2.0, Color.WHITE, Vector2.ONE * size * 1.2)


## One cloud, centred on (0, 0) (drawn once, as a stamp, then moved round the table).
func _paint_cloud(ci: CanvasItem) -> void:
	var col := Color(1.0, 0.99, 0.96, 0.9)
	Items._ellipse(ci, Vector2(0, 16), 52, 9, Color(0.55, 0.65, 0.72, 0.12))   # a faint shadow under it
	for b in [Vector3(-34, 4, 20), Vector3(-12, -8, 26), Vector3(16, -12, 30), Vector3(40, 2, 20), Vector3(4, 6, 24)]:
		ci.draw_circle(Vector2(b.x, b.y), b.z, col)


## A little bird gliding round the table, its wings beating slowly.
func _draw_bird(ci: CanvasItem, dist: float, a: float, phase: float) -> void:
	var p := CENTRE + Vector2.from_angle(a) * (dist + 6.0 * sin(_time * 0.6 + phase))
	ci.draw_set_transform(p, a - PI / 2.0, Vector2.ONE)   # upright for the kids at the nearest edge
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
	ci.draw_polyline(left, col, 4.0)
	ci.draw_polyline(right, col, 4.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
