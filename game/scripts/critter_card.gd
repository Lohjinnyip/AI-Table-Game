extends Card
## A picture card for game 13 ("Make something new"): a critter (Things set "critters") that may wear a hat.
## The item has "hat": "none", "party", "flower" or "bow".


func _draw() -> void:
	super()
	var h := SIZE / 2.0
	draw_hat(self, str(item.get("hat", "none")), Vector2(0, -h * 0.45), 0.9)


## Draws a hat centred at `at` (its brim at `at`), `s` times its normal size. Shared with the game's own drawing.
static func draw_hat(ci: CanvasItem, hat: String, at: Vector2, s: float) -> void:
	match hat:
		"party":
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-13, 4) * s, at + Vector2(13, 4) * s,
				at + Vector2(0, -24) * s]), Color("e27d8c"))
			ci.draw_line(at + Vector2(-7, -7) * s, at + Vector2(7, -7) * s, Color("fffaf2"), 3.0 * s)
			ci.draw_circle(at + Vector2(-4, -1) * s, 1.8 * s, Color("f7d46b"))
			ci.draw_circle(at + Vector2(4, -14) * s, 1.8 * s, Color("8fbfe0"))
			ci.draw_circle(at + Vector2(0, -25) * s, 5.0 * s, Color("f7d46b"))
			ci.draw_circle(at + Vector2(-1.5, -26.5) * s, 1.6 * s, Color(1, 1, 1, 0.7))
		"flower":
			for k in 5:
				ci.draw_circle(at + Vector2(0, -6) * s + Vector2.from_angle(k * TAU / 5.0) * 7.0 * s, 5.5 * s, Color("fffaf2"))
			ci.draw_circle(at + Vector2(0, -6) * s, 4.5 * s, Color("eeb050"))
			ci.draw_circle(at + Vector2(-1.5, -7.5) * s, 1.4 * s, Color(1, 1, 1, 0.6))
		"bow":
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4) * s, at + Vector2(-15, -12) * s,
				at + Vector2(-15, 4) * s]), Color("6f8fc4"))
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4) * s, at + Vector2(15, -12) * s,
				at + Vector2(15, 4) * s]), Color("6f8fc4"))
			ci.draw_circle(at + Vector2(0, -4) * s, 4.5 * s, Color("4f6fa4"))
			ci.draw_line(at + Vector2(-12, -8) * s, at + Vector2(-6, -6) * s, Color(1, 1, 1, 0.45), 2.0 * s)
