class_name WishCloud
extends RefCounted
## The robot's wish in every play space (docs/PLAY-SPACES.md; the user, 30 Dec 2026: the robot's tasks as "a picture in
## its thought bubble ... simple as a picture book"): a thought cloud over the robot with a picture of what it wishes
## for, a small "?" and a dot for each step done. No words. The same look in every world.
##
## A level draws it as a stamp (BeltLevel.stamp / early_pics) with a key that names the picture and `done`, e.g.
##   stamp("wish banana %d" % done, WishCloud.HALF, func(): WishCloud.paint(cv, my_picture, done, 3), CENTRE + WishCloud.AT)
## and makes each `done` state's picture as the level opens or grows (early_pics), never during play.

## How much bigger than its first size the whole cloud is drawn, picture and all (the user, 30 Dec 2026: the wish
## picture was too small to read on the table). paint() draws in the first size's units, so a level's picture
## Callable keeps drawing as before (about PICTURE_R big round `at`) and comes out SCALE bigger.
const SCALE := 1.45
const HALF := Vector2(66, 66) * SCALE
## Over the robot in the middle (level frame, from CENTRE), clear of its memory ring at the sides and of its head.
const AT := Vector2(0, -178)
const PICTURE_R := 23.0
const SWELL_SECONDS := 0.6


## The cloud round (0, 0): `picture` is Callable(ci: CanvasItem, at: Vector2, r: float) drawing the wish about r big;
## `done` of `total` dots filled (total 0: no dots); `ask` adds the "?".
static func paint(ci: CanvasItem, picture: Callable, done: int, total: int, ask := true) -> void:
	var old := Stamp.push_paint_transform(ci, Transform2D.IDENTITY.scaled(Vector2(SCALE, SCALE)))
	_paint(ci, picture, done, total, ask)
	Stamp.pop_paint_transform(ci, old)


static func _paint(ci: CanvasItem, picture: Callable, done: int, total: int, ask: bool) -> void:
	var puffs := [[Vector2(-30, 2), 26.0], [Vector2(30, 2), 26.0], [Vector2(0, -12), 34.0], [Vector2(-14, 14), 26.0],
		[Vector2(14, 14), 26.0]]
	for p in puffs:
		ci.draw_circle(p[0] + Vector2(0, 4), p[1], Color(0, 0, 0, 0.07))
	for p in [[Vector2(-6, 50), 8.0], [Vector2(-1, 62), 5.0]]:   # the little puffs back down to the robot
		ci.draw_circle(p[0] + Vector2(0, 2), p[1], Color(0, 0, 0, 0.07))
		ci.draw_circle(p[0], p[1], Color("fffaf2"))
	for p in puffs:
		ci.draw_circle(p[0], p[1], Color("fffaf2"))
	picture.call(ci, Vector2(0, -10 if total > 0 else -4), PICTURE_R)
	if ask:
		var q := Vector2(34, -26)
		ci.draw_circle(q, 13.0, Color("ff9f45"))
		ci.draw_string(ThemeDB.fallback_font, q + Vector2(-13, 8), "?", HORIZONTAL_ALIGNMENT_CENTER, 26, 22, Color.WHITE)
	for i in total:
		var d := Vector2((i - (total - 1) / 2.0) * 20.0, 28)
		if i < done:
			ci.draw_circle(d, 7.0, Color("8cc084"))
		else:
			ci.draw_arc(d, 6.0, 0, TAU, 16, Color(0.42, 0.35, 0.31, 0.4), 2.5)


## How the cloud shows `since` seconds after its wish came true: [scale, alpha] (it swells and fades), or [] once gone.
static func swell(since: float) -> Array:
	if since < 0.0 or since >= SWELL_SECONDS:
		return []
	var k := since / SWELL_SECONDS
	return [1.0 + 0.5 * k, 1.0 - k]


## A gentle float up and down (pixels) at `time`, for the cloud's place.
static func bob(time: float) -> float:
	return sin(time * 1.3) * 3.0
