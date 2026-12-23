class_name Card
extends Node2D
## One picture card. The level sets where it should be (target_*); the card glides there smoothly.
## While a tween moves it (flying into a basket), set `tweened` so it stops gliding on its own.

const SIZE := 120.0

const LIFT_STEPS := 6   # the shadow grows in a few steps as a card is picked up (one shared style per step)

static var _style: StyleBoxFlat
static var _lift_styles: Array[StyleBoxFlat] = []

var item: Dictionary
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


func _ready() -> void:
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
	lift = move_toward(lift, 1.0 if lifted else 0.0, delta * 6.0)
	rotation = _base_rot + sin(_t * 26.0) * 0.16 * minf(wobble, 1.0)
	queue_redraw()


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


func snap_rotation(r: float) -> void:
	_base_rot = r
	target_rot = r
	rotation = r


func _draw() -> void:
	var h := SIZE / 2.0
	if _squish > 0.0:
		var k := 1.0 - _squish / SQUISH_SECONDS
		var f := sin(k * TAU) * 0.13 * _squish_amount * (1.0 - k)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0 + f, 1.0 - f))
	if glow > 0.0:
		draw_circle(Vector2.ZERO, h * 1.25, Color(0.5, 0.95, 0.5, 0.35 * minf(glow, 1.0)))
	var step := roundi(lift * LIFT_STEPS)
	var style := _style if step == 0 else _lift_styles[step - 1]
	style.draw(get_canvas_item(), Rect2(-h, -h, SIZE, SIZE))
	Items.draw(self, item, Vector2(0, 4), 40.0)
	if question:
		var p := Vector2(h - 8, -h + 8)
		draw_circle(p, 22, Color("ff9f45"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-20, 11), "?", HORIZONTAL_ALIGNMENT_CENTER, 40, 32, Color.WHITE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
