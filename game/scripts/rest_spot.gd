class_name RestSpot
## Where a thing let go on the open table comes to rest, for the "stays put" rule (the user, 24 Dec 2026: kids are
## small and the table is big, so a thing let go anywhere that isn't a target stays there, and anyone can pick it up
## again and carry it on: kids relay things through the middle, which also makes them work together). It rests
## where it was let go, pushed just clear of the spots that take taps, and kept on the table.

const CENTRE := Vector2(540, 540)
const EDGE := 540.0 - 60.0   # a resting thing's middle stays this near the middle at most (it stays on the table)


## `blocks`: [[spot: Vector2, radius: float], ...]. A thing inside one is pushed straight out of it (away from the
## spot's middle), a few passes so it ends clear of all of them.
static func clear(p: Vector2, blocks: Array, edge := EDGE) -> Vector2:
	var q := p
	for pass_i in 8:
		var moved := false
		for b in blocks:
			var at: Vector2 = b[0]
			var r: float = b[1]
			var off := q - at
			if off.length() < r:
				var dir := off.normalized()
				if off.length() < 1.0:
					dir = (at - CENTRE).normalized() if at.distance_to(CENTRE) > 1.0 else Vector2.DOWN
				q = at + dir * r
				moved = true
		if q.distance_to(CENTRE) > edge:
			q = CENTRE + (q - CENTRE).normalized() * edge
			moved = true
		if not moved:
			break
	return q
