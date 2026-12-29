class_name Card
extends Node2D
## One picture card. The level sets where it should be (target_*); the card glides there smoothly.
## While a tween moves it (flying into a basket), set `tweened` so it stops gliding on its own.

const SIZE := 120.0

const LIFT_STEPS := 6   # the shadow grows in a few steps as a card is picked up (one shared style per step)

static var _style: StyleBoxFlat
static var _lift_styles: Array[StyleBoxFlat] = []
static var _face_style: StyleBoxFlat   # the card without its shadow (its face stamp goes over the blank card)

var item: Dictionary
## What the picture shows, when not `item` (empty: `item`). Dress for the weather shows each shelf piece in its plain
## colour while `item` keeps its small random change (the robot reads that): a few pictures, all made when the
## level opens, instead of a new one for every piece dealt during play (a hitch on the table).
var shown := {}
var lifted := false      # a finger is holding it: it rises, and its shadow grows and softens
var lift := 0.0          # 0 = on the table, 1 = fully picked up
var state := "belt"   # belt, held, flying, test, fix
var belt_angle := 0.0
var target_pos := Vector2.ZERO
var target_rot := 0.0
var target_scale := 1.0
var follow := 12.0
var tweened := false
var wobble := 0.0        # seconds of wobble left
var question := false    # show a "?" bubble
var glow := 0.0          # green sparkle when the robot got it right
var _squish := 0.0       # squash and stretch: seconds left, and how strong
var _squish_amount := 1.0
var _base_rot := 0.0
var _t := 0.0
var _drawn: Variant = []  # what the last drawing showed (see _look)


func _ready() -> void:
	_make_styles()


static func _make_styles() -> void:
	if _style == null:
		_style = StyleBoxFlat.new()
		_style.bg_color = Color("fffaf2")
		_style.set_corner_radius_all(26)
		_style.shadow_color = Color(0, 0, 0, 0.18)
		_style.shadow_size = 8
		_style.shadow_offset = Vector2(0, 4)
		_style.border_color = Color("e8dccb")
		_style.set_border_width_all(3)
		for i in LIFT_STEPS:
			var k := (i + 1.0) / LIFT_STEPS
			var s := _style.duplicate() as StyleBoxFlat
			s.shadow_color = Color(0, 0, 0, lerpf(0.18, 0.26, k))
			s.shadow_size = int(lerpf(8.0, 30.0, k))
			s.shadow_offset = Vector2(0, lerpf(4.0, 22.0, k))   # "down" points at the edge the card faces
			_lift_styles.append(s)
		_face_style = _style.duplicate() as StyleBoxFlat
		_face_style.shadow_size = 0


func _process(delta: float) -> void:
	_t += delta
	if not tweened:
		var k := 1.0 - exp(-follow * delta)
		position = position.lerp(target_pos, k)
		_base_rot = lerp_angle(_base_rot, target_rot, k)
		scale = scale.lerp(Vector2.ONE * target_scale, k)
	wobble = maxf(0.0, wobble - delta)
	glow = maxf(0.0, glow - delta)
	_squish = maxf(0.0, _squish - delta)
	_sway = maxf(0.0, _sway - delta)
	var was_spinning := _spin > 0.0
	_spin = maxf(0.0, _spin - delta)
	lift = move_toward(lift, 1.0 if lifted else 0.0, delta * 6.0)
	rotation = _base_rot + sin(_t * 26.0) * 0.16 * minf(wobble, 1.0) + _toy_turn()
	# Moving, turning and scaling don't need a redraw (Godot moves the finished picture). A card only redraws when
	# what it shows changes: measured on the real table (24 Dec 2026), 8 cards redrawing every frame cost ~12 ms.
	var look: Variant = _look()
	if look == null or _squish > 0.0 or glow > 0.0 or was_spinning or look != _drawn:
		_drawn = look
		queue_redraw()


## Everything the drawing depends on, apart from moving, turning and scaling the whole card (squish and glow always
## redraw while they last). The card redraws when this changes. A kind of card with its own drawing adds what its
## drawing reads to super(), or returns null to redraw every frame (for a drawing that animates by itself).
func _look() -> Variant:
	return [roundi(lift * LIFT_STEPS), question, _pic().duplicate()]


## The item the picture shows (see `shown`).
## Without `shown`, a piece is shown in its plain colour and size (Items.look, 29 Dec 2026): so a dealt card's
## picture is one already made for its kind, not a new one made during play.
func _pic() -> Dictionary:
	return Items.look(item) if shown.is_empty() else shown


const SQUISH_SECONDS := 0.35

## Squash and stretch, like something soft: when picked up, put down, or poked.
func squish(amount := 1.0) -> void:
	_squish = SQUISH_SECONDS
	_squish_amount = amount


## A poke on a card that can't be picked up right now: it squishes and wiggles, and nothing else happens.
func poke() -> void:
	squish(1.3)
	wobble = maxf(wobble, 0.35)


func is_squishing() -> bool:
	return _squish > 0.0


# ---------------------------------------------------------------- toy pokes (docs/TOY-PLAY-IDEAS.md, C and D)
# The user, 28 Dec 2026: "small toys everywhere". A quick tap on any piece makes it answer in its own way (a hop for
# animals, bugs, critters, toys and vehicles; a jelly squish for food; a slow sway for plants, shapes and doodles),
# each tap of a streak a little bigger, and the third tap in a row pops: a slow happy spin with a few soft stars.
# Only the picture's rotation and scale wobble for a moment: never where the card is going (target_*), so a level
# that steers its pieces keeps steering them. Everything is slow and calm (no flicker).
const TOY_STREAK := 1.6        # seconds between taps that still count as one streak
const TOY_POP_TAPS := 3        # the tap that pops
const SWAY_SECONDS := 0.9
const SPIN_SECONDS := 1.0
const HOP_SETS := ["bugs", "pets", "sea", "farm", "critters", "toys", "vehicles"]
const SWAY_SETS := ["plants", "shapes", "doodles"]
var _toy_streak := 0
var _toy_at := -10.0
var _sway := 0.0               # seconds of sway left
var _sway_amount := 1.0
var _spin := 0.0               # seconds of the pop's spin left (stars drawn meanwhile)


## A quick tap on this piece (see above). Returns the reaction: "hop", "jelly", "sway" or "pop" ("" if it can't now).
func toy_poke() -> String:
	if tweened or not is_inside_tree():   # flying away, or a copy vanishing: leave it be
		return ""
	if _t - _toy_at > TOY_STREAK:
		_toy_streak = 0
	_toy_streak += 1
	_toy_at = _t
	var more := 1.0 + 0.25 * (_toy_streak - 1)   # each tap of a streak a little bigger
	if _toy_streak >= TOY_POP_TAPS:
		_toy_streak = 0
		_spin = SPIN_SECONDS
		squish(1.2)
		Sfx.play("happy", 1.15)
		return "pop"
	var how := toy_kind()
	match how:
		"hop":
			scale *= 1.0 + 0.12 * more
			squish(0.9 * more)
			Sfx.play("boop", 1.35 + 0.12 * _toy_streak)
		"sway":
			_sway = SWAY_SECONDS
			_sway_amount = more
			squish(0.5)
			Sfx.play("poke", 1.25 + 0.12 * _toy_streak)
		_:
			scale *= 1.0 + 0.06 * more
			squish(1.6 * more)
			Sfx.play("boop", 1.05 + 0.12 * _toy_streak)
	return how


## How this piece answers a poke, from its set (see HOP_SETS, SWAY_SETS); fruit, food and anything else: "jelly".
func toy_kind() -> String:
	var k: Variant = item.get("kind", "")
	if k is String and Things.KINDS.has(k):
		var s: String = Things.KINDS[k].get("set", "")
		if s in HOP_SETS:
			return "hop"
		if s in SWAY_SETS:
			return "sway"
	return "jelly"


## The extra turn of a toy poke this frame (a slow sway, or the pop's one easy turn).
func _toy_turn() -> float:
	var r := 0.0
	if _sway > 0.0:
		var k := 1.0 - _sway / SWAY_SECONDS
		r += sin(k * TAU * 1.5) * 0.2 * _sway_amount * (1.0 - k)
	if _spin > 0.0:
		var k := 1.0 - _spin / SPIN_SECONDS
		r += TAU * (k * k * (3.0 - 2.0 * k))   # smoothstep: starts and ends slowly
	return r


## The pop's stars: six small ones drift out all round the card and fade (drawn upright, whatever the card's turn).
func _draw_pop_stars() -> void:
	var k := 1.0 - _spin / SPIN_SECONDS
	draw_set_transform(Vector2.ZERO, -rotation, Vector2.ONE / maxf(scale.x, 0.01))
	var a := sin(k * PI) * 0.9
	for i in 6:
		var dir := Vector2.from_angle(i * TAU / 6.0 + 0.3)
		var at := dir * (SIZE * 0.5 + 40.0 * k)
		_star(at, 11.0 - 3.0 * k, Color(Color("f7d46b"), a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _star(at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for j in 10:
		pts.append(at + Vector2.from_angle(-PI / 2.0 + j * PI / 5.0) * (r if j % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, col)


func snap_rotation(r: float) -> void:
	_base_rot = r
	target_rot = r
	rotation = r


func _draw() -> void:
	_make_blanks(self)
	var h := SIZE / 2.0
	var stretch := Vector2.ONE
	if _squish > 0.0:
		var k := 1.0 - _squish / SQUISH_SECONDS
		var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
		stretch = Vector2(1.0 + f, 1.0 - f)
	if glow > 0.0:
		draw_set_transform(Vector2.ZERO, 0.0, stretch)
		draw_circle(Vector2.ZERO, h * 1.25, Color(0.5, 0.95, 0.5, 0.35 * minf(glow, 1.0)))
	# A resting card is one stamp (see Stamp): the card with its small shadow and its picture. Every pixel drawn costs
	# the table's GPU, and two pictures on top of each other for every card held the card worlds under 57 fps.
	# A lifted card is two: the blank card with its shadow for this lift step (the same for every card, made when the
	# level opens) and the face without a shadow (the same at every lift step). So picking a card up needs at most
	# one new picture, its face (making one per lift step was a stutter on the table).
	if _spin > 0.0:
		_draw_pop_stars()
	var step := roundi(lift * LIFT_STEPS)
	var what := _what()
	if step == 0:
		Stamp.draw(self, "card rest " + what, _rest_half(), _paint_rest.bind(question), Vector2.ZERO, 0.0, Color.WHITE,
			stretch)
		# Its lifted face is made while it rests, on a quiet frame, so the first pick-up makes no picture (a hitch).
		Stamp.warm(self, "card face " + what, _face_half(), _paint_card.bind(0, question))
		return
	Stamp.draw(self, "card blank %d" % step, _blank_half(step), _paint_blank.bind(step), Vector2.ZERO, 0.0,
		Color.WHITE, stretch)
	Stamp.draw(self, "card face " + what, _face_half(), _paint_card.bind(0, question), Vector2.ZERO, 0.0, Color.WHITE,
		stretch)


## What names this card's pictures (its stamps' keys).
func _what() -> String:
	return "%s %s %s" % [get_script().resource_path, question, _pic()]


func _rest_half() -> Vector2:
	return Vector2(SIZE / 2.0 + 16.0, SIZE / 2.0 + 16.0) if question else _blank_half(0)


func _face_half() -> Vector2:
	var h := SIZE / 2.0
	return Vector2(h + 16.0, h + 16.0) if question else Vector2(h + 3.0, h + 3.0)


var _pre_keys: Array[String] = []   # premake's two stamp keys, worked out once (a dictionary to text is slow there)


## Starts making this card's pictures (resting, and its lifted face), see-through, from inside `ci`'s _draw, and
## keeps them (while `owner` is there; with none, for good): for a level that knows which cards it will deal during
## play. Returns how many pictures it started (0-2; Stamp makes at most MAKE_PER_FRAME a frame). The card needn't be
## shown or in the tree, but must stay until premade() (its pictures are painted then).
func premake(ci: CanvasItem, owner: Object = null) -> int:
	_make_styles()
	var started := 0
	for i in 2:
		var key: String = _premake_keys()[i]
		if not Stamp.has(key):
			Stamp.keep(key, owner)
			if i == 0:
				Stamp.draw(ci, key, _rest_half(), _paint_rest.bind(question), Vector2.ZERO, 0.0, Color(1, 1, 1, 0))
			else:
				Stamp.draw(ci, key, _face_half(), _paint_card.bind(0, question), Vector2.ZERO, 0.0, Color(1, 1, 1, 0))
			if Stamp.has(key):
				started += 1
	return started


## Whether premake's pictures are finished.
func premade() -> bool:
	return Stamp.is_ready(_premake_keys()[0]) and Stamp.is_ready(_premake_keys()[1])


func _premake_keys() -> Array[String]:
	if _pre_keys.is_empty():
		var what := _what()
		_pre_keys = ["card rest " + what, "card face " + what]
	return _pre_keys


## A resting card: its blank card with the resting shadow, then its face (see _paint_card).
func _paint_rest(ci: CanvasItem, ask: bool) -> void:
	_paint_blank_step(ci, 0)
	_paint_card(ci, 0, ask)


## The blank card and its shadow (bigger and softer at higher lift steps), centred on (0, 0).
func _paint_blank(ci: CanvasItem, step: int) -> void:
	_paint_blank_step(ci, step)


## The box a lift step's blank card and shadow fit in (the shadow reaches shadow_size past the card, pushed down by its
## offset). Each step's own size: a resting card's box was the lifted one's, and the see-through rest of it still cost
## the GPU for every card on the table.
static func _blank_half(step: int) -> Vector2:
	var st: StyleBoxFlat = _style if step == 0 else _lift_styles[step - 1]
	var h := SIZE / 2.0
	return Vector2(h + st.shadow_size + 2.0, h + st.shadow_size + absf(st.shadow_offset.y) + 2.0)


static func _paint_blank_step(ci: CanvasItem, step: int) -> void:
	var h := SIZE / 2.0
	(_style if step == 0 else _lift_styles[step - 1]).draw(ci.get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))


## The blank card of every lift step is made when cards first show (a level opening), not on the first pick-up: that
## made a new picture in each frame of the lift, a stutter on the table. They are kept, so a long pause doesn't free
## them. Drawn see-through while being made (nothing shows); once made, nothing more is drawn here.
static func _make_blanks(ci: CanvasItem) -> void:
	for step in range(1, LIFT_STEPS + 1):   # (a resting card has its own stamp)
		var key := "card blank %d" % step
		if not Stamp.has(key):
			Stamp.keep(key)
			Stamp.draw(ci, key, _blank_half(step), _paint_blank_step.bind(step),
				Vector2.ZERO, 0.0, Color(1, 1, 1, 0))


## The whole stamp: the card (see _paint_face), and the "?" bubble on its corner when it asks a question.
func _paint_card(ci: CanvasItem, step: int, ask: bool) -> void:
	_paint_face(ci, step)
	if ask:
		var h := SIZE / 2.0
		var p := Vector2(h - 8, -h + 8)
		ci.draw_circle(p, 22, Color("ff9f45"))
		ci.draw_string(ThemeDB.fallback_font, p + Vector2(-20, 11), "?", HORIZONTAL_ALIGNMENT_CENTER, 40, 32, Color.WHITE)


## The card's face (no shadow: that is on the blank card under it) and its picture, centred on (0, 0). `step` is
## no longer used (the face is the same at every lift step); kinds of card add to the face by overriding this.
func _paint_face(ci: CanvasItem, _step: int) -> void:
	var h := SIZE / 2.0
	_face_style.draw(ci.get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))
	Items.draw(ci, _pic(), Vector2(0, 4), 40.0)
