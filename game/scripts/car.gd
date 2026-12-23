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


func _draw() -> void:
	var jig := Vector2(sin(_t * 47.0), cos(_t * 39.0)) * 2.5 * minf(bumpy * 4.0, 1.0)
	var s := 1.0 + 0.08 * lift
	draw_set_transform(jig, 0.0, Vector2(s, s))
	var col := body_colour(robot_cart)
	var hl := LENGTH / 2.0
	var hw := WIDTH / 2.0
	_rounded(Rect2(-hw - 2, -hl + 4 + 10 * lift, WIDTH + 4, LENGTH), 12.0, Color(0, 0, 0, 0.16 + 0.06 * lift))   # shadow
	for y in [-hl + 14.0, hl - 16.0]:   # wheels, with a lighter hub
		for x in [-hw - 3.0, hw - 7.0]:
			_rounded(Rect2(x, y - 8.0, 10.0, 16.0), 4.0, Color("6b5a50"))
			draw_circle(Vector2(x + 5.0, y), 2.5, Color("a8968a"))
	_rounded(Rect2(-hw, -hl, WIDTH, LENGTH), 12.0, col)
	_rounded(Rect2(-hw + 4, -hl + 3, 6, LENGTH - 14), 3.0, col.lightened(0.25))   # a soft shine down one side
	_rounded(Rect2(-hw + 6, -hl + 6, WIDTH - 12, 16), 6.0, Color("eaf3f8"))   # windscreen
	draw_circle(Vector2(-hw + 6, -hl + 3), 3.5, Color("fff4e2"))   # headlights
	draw_circle(Vector2(hw - 6, -hl + 3), 3.5, Color("fff4e2"))
	_rounded(Rect2(-hw + 5, -hl + 27, WIDTH - 10, LENGTH - 33), 6.0, col.darkened(0.15))   # the cargo bed
	# Fruit in the back (crayon palette, as in items.gd).
	draw_circle(Vector2(-8, 4), 8.0, Color("df5454"))
	draw_circle(Vector2(8, 8), 8.0, Color("f2a649"))
	draw_circle(Vector2(-2, 19), 8.0, Color("9ccb69"))
	draw_circle(Vector2(10, 22), 6.0, Color("f7d46b"))
	draw_line(Vector2(-8, -4), Vector2(-6, -8), Color("7a5236"), 2.0)   # the apple's stem
	draw_circle(Vector2(-10, 1), 2.5, Color(1, 1, 1, 0.6))
	if robot_cart:
		draw_line(Vector2(0, -hl + 2), Vector2(0, -hl - 12), Color("6b5a50"), 3.0)
		draw_circle(Vector2(0, -hl - 14), 5.0, Color("f7d46b"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _rounded(r: Rect2, radius: float, c: Color) -> void:
	radius = minf(radius, minf(r.size.x, r.size.y) / 2.0)
	draw_rect(Rect2(r.position + Vector2(radius, 0), r.size - Vector2(radius * 2, 0)), c)
	draw_rect(Rect2(r.position + Vector2(0, radius), r.size - Vector2(0, radius * 2)), c)
	for p in [r.position + Vector2(radius, radius), r.position + Vector2(r.size.x - radius, radius),
			r.position + Vector2(radius, r.size.y - radius), r.position + r.size - Vector2(radius, radius)]:
		draw_circle(p, radius, c)
