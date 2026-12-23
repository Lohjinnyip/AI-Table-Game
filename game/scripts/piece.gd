extends Card
## A draggable game piece that isn't a picture card (a treat, a puddle, a token, ...). The game gives it a
## `painter`: a Callable(piece, lift) that draws it around (0, 0). Used by games 6–15.

var kind := ""
var painter: Callable
var home := Vector2.ZERO   # where it goes back to when it is let go somewhere it can't stay
var slot := -1             # game-defined: e.g. the grid cell it sits on


func _draw() -> void:
	var s := 1.0
	if is_squishing():
		s = 1.0 + 0.08 * sin(_t * 30.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	if painter.is_valid():
		painter.call(self, lift)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
