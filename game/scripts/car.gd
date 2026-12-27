extends Card
## A little fruit cart for "copy me" (world 2, level 4), seen from above, front pointing up. The kids' cart is
## blue; the robot's is peach like the robot, with an antenna. Soft crayon style (README section 3).

const LENGTH := 70.0
const WIDTH := 44.0

var robot_cart := false
var bumpy := 0.0   # > 0 while on the grass: the cart jiggles


static func body_colour(is_robot: bool) -> Color:
	return Color("f0a27e") if is_robot else Color("5d9fd6")


func _process(delta: float) -> void:
	super(delta)
	bumpy = maxf(0.0, bumpy - delta)


## The cart jiggles by itself on the grass, and grows a little as it is lifted.
func _look() -> Variant:
	return null if bumpy > 0.0 else super() + [lift, robot_cart]


func _draw() -> void:
	var jig := Vector2(sin(_t * 47.0), cos(_t * 39.0)) * 2.5 * minf(bumpy * 4.0, 1.0)
	var s := 1.0 + 0.08 * lift
	# Two pictures drawn once (Stamp): the shadow, which slides and darkens as the cart is lifted, and the cart.
	Stamp.draw(self, "cart shadow", Vector2(LENGTH, LENGTH) * 0.6, _paint_shadow, jig + Vector2(0, 10.0 * lift) * s, 0.0,
		Color(1, 1, 1, (0.16 + 0.06 * lift) / 0.22), Vector2(s, s))
	Stamp.draw(self, "cart %s" % robot_cart, Vector2(WIDTH / 2.0 + 6.0, LENGTH / 2.0 + 22.0), _paint_cart, jig, 0.0,
		Color.WHITE, Vector2(s, s))


## The shadow at its darkest (lifted all the way), centred where it falls when the cart is on the ground.
func _paint_shadow(ci: CanvasItem) -> void:
	_rounded(ci, Rect2(-WIDTH / 2.0 - 2, -LENGTH / 2.0 + 4, WIDTH + 4, LENGTH), 12.0, Color(0, 0, 0, 0.22))


## The cart itself, centred on (0, 0), front pointing up.
func _paint_cart(ci: CanvasItem) -> void:
	var col := body_colour(robot_cart)
	var hl := LENGTH / 2.0
	var hw := WIDTH / 2.0
	for y in [-hl + 14.0, hl - 16.0]:   # wheels, with a lighter hub
		for x in [-hw - 3.0, hw - 7.0]:
			_rounded(ci, Rect2(x, y - 8.0, 10.0, 16.0), 4.0, Color("6b5a50"))
			ci.draw_circle(Vector2(x + 5.0, y), 2.5, Color("a8968a"))
	_rounded(ci, Rect2(-hw, -hl, WIDTH, LENGTH), 12.0, col)
	_rounded(ci, Rect2(-hw + 4, -hl + 3, 6, LENGTH - 14), 3.0, col.lightened(0.25))   # a soft shine down one side
	_rounded(ci, Rect2(-hw + 6, -hl + 6, WIDTH - 12, 16), 6.0, Color("eaf3f8"))   # windscreen
	ci.draw_circle(Vector2(-hw + 6, -hl + 3), 3.5, Color("fff4e2"))   # headlights
	ci.draw_circle(Vector2(hw - 6, -hl + 3), 3.5, Color("fff4e2"))
	_rounded(ci, Rect2(-hw + 5, -hl + 27, WIDTH - 10, LENGTH - 33), 6.0, col.darkened(0.15))   # the cargo bed
	# Fruit in the back (crayon palette, as in items.gd).
	ci.draw_circle(Vector2(-8, 4), 8.0, Color("df5454"))
	ci.draw_circle(Vector2(8, 8), 8.0, Color("f2a649"))
	ci.draw_circle(Vector2(-2, 19), 8.0, Color("9ccb69"))
	ci.draw_circle(Vector2(10, 22), 6.0, Color("f7d46b"))
	ci.draw_line(Vector2(-8, -4), Vector2(-6, -8), Color("7a5236"), 2.0)   # the apple's stem
	ci.draw_circle(Vector2(-10, 1), 2.5, Color(1, 1, 1, 0.6))
	if robot_cart:
		ci.draw_line(Vector2(0, -hl + 2), Vector2(0, -hl - 12), Color("6b5a50"), 3.0)
		ci.draw_circle(Vector2(0, -hl - 14), 5.0, Color("f7d46b"))


func _rounded(ci: CanvasItem, r: Rect2, radius: float, c: Color) -> void:
	radius = minf(radius, minf(r.size.x, r.size.y) / 2.0)
	ci.draw_rect(Rect2(r.position + Vector2(radius, 0), r.size - Vector2(radius * 2, 0)), c)
	ci.draw_rect(Rect2(r.position + Vector2(0, radius), r.size - Vector2(0, radius * 2)), c)
	for p in [r.position + Vector2(radius, radius), r.position + Vector2(r.size.x - radius, radius),
			r.position + Vector2(radius, r.size.y - radius), r.position + r.size - Vector2(radius, radius)]:
		ci.draw_circle(p, radius, c)
