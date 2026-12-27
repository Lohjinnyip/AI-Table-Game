class_name RuleToken
extends Card
## A big round rule token for level 3. Tokens ride the belt; a kid drags one into the robot to choose what it
## should learn: red things, round things, or things with a leaf. Pictures only, no words.

const R := 60.0

var rule := "red"


## Soft crayon palette (README section 3): the same red as the apples, a blue a little deeper than the sky so it
## shows on cream, and the same green as the fruit leaves.
static func colour(r: String) -> Color:
	match r:
		"red":
			return Color("df5454")
		"round":
			return Color("5d9fd6")
	return Color("6fa866")


## The rule's picture, about 70 * s wide: a red crayon blob, a bold blue ring, or a leaf. No outlines (the crayon
## look has none), so each picture reads by its shape and a lighter or darker part of its own colour.
static func draw_icon(ci: CanvasItem, r: String, p: Vector2, s: float) -> void:
	match r:
		"red":
			# A soft, gently wavy blob of red, like a patch coloured in with a red crayon, plus two little dabs.
			var col := colour("red")
			var blob := PackedVector2Array()
			for i in 40:
				var a := i * TAU / 40.0
				blob.append(p + Vector2.from_angle(a) * (26.0 + 2.5 * sin(3.0 * a + 0.4) + 1.5 * sin(5.0 * a + 1.3)) * s)
			ci.draw_colored_polygon(blob, col)
			ci.draw_circle(p + Vector2(31, -20) * s, 5 * s, col)
			ci.draw_circle(p + Vector2(-28, 19) * s, 4 * s, col)
			Items._ellipse(ci, p + Vector2(-10, -10) * s, 7 * s, 4 * s, Color(1, 0.98, 0.94, 0.55), -0.7)
		"round":
			# A bold ring, with a light gleam along its top left so it looks like a solid round thing.
			var col := colour("round")
			ci.draw_arc(p, 24 * s, 0, TAU, 48, col, 12 * s)
			ci.draw_arc(p, 25 * s, -2.5, -1.5, 12, col.lightened(0.45), 4 * s)
		_:
			# A leaf: pointed at both ends, a lighter top half, a midrib with small veins, and a stem.
			var col := colour("leaf")
			var rot := -0.5
			var top := PackedVector2Array()
			var bottom := PackedVector2Array()
			for i in 17:
				var t := i / 16.0
				var x := -30.0 + 60.0 * t
				var w := 16.0 * pow(sin(t * PI), 0.8)
				top.append(p + Vector2(x, -w).rotated(rot) * s)
				bottom.append(p + Vector2(x, w * 0.9).rotated(rot) * s)
			var whole := top.duplicate()
			var back := bottom.duplicate()
			back.reverse()
			whole.append_array(back.slice(1, back.size() - 1))
			ci.draw_colored_polygon(whole, col)
			var upper := top.duplicate()   # the lighter top half, from tip to tip along the midrib
			ci.draw_colored_polygon(upper, col.lightened(0.18))
			var rib := col.darkened(0.3)
			ci.draw_line(p + Vector2(-30, 0).rotated(rot) * s, p + Vector2(26, 0).rotated(rot) * s, rib, 3 * s)
			for v in [-14.0, 0.0, 13.0]:
				ci.draw_line(p + Vector2(v, 0).rotated(rot) * s, p + Vector2(v + 7, -7).rotated(rot) * s, rib, 2 * s)
				ci.draw_line(p + Vector2(v, 0).rotated(rot) * s, p + Vector2(v + 7, 6).rotated(rot) * s, rib, 2 * s)
			ci.draw_line(p + Vector2(-30, 0).rotated(rot) * s, p + Vector2(-41, 5).rotated(rot) * s, Color("7a5236"), 4 * s)


## The shadow follows the lift smoothly.
func _look() -> Variant:
	return super() + [lift, rule]


func _draw() -> void:
	draw_circle(Vector2(0, 5 + 14 * lift), R, Color(0, 0, 0, 0.14 + 0.08 * lift))   # shadow grows as it is lifted
	draw_circle(Vector2.ZERO, R, Color("fffaf2"))
	# A soft rim in a pale tint of the rule's colour (a full-colour rim made the blue ring look like a target).
	draw_arc(Vector2.ZERO, R - 5, 0, TAU, 48, colour(rule).lerp(Color("fffaf2"), 0.45), 10.0)
	draw_icon(self, rule, Vector2.ZERO, 1.0)
