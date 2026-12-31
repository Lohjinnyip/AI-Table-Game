class_name RobotTalk
extends Node2D
## What the robot says about the AI idea of each level (the user, 29 Dec 2026, from a review: "ai driven, very brief
## context, what is the point, does the kid learn what is the game about, then what does the images to sharpen it, what
## the game is about mostly and add text"). Their picks: a short goal line as each level opens and a short lesson line
## when it is won; the robot says it in a speech bubble at every seat, facing that kid; a thought bubble by the robot
## shows what it learned, made from what the kids just did; every level has its own lines. The words are in
## TalkLines; a level only says which line and gives the picture (BeltLevel.talk_goal / talk_lesson).
##
## Calm and never in the way: nothing to tap, nothing blocks play, it fades in and out gently, and kids keep playing
## while it shows. The bubbles sit close round the robot (R; the user: "make the dialog stick closer to the robot"),
## each with a long tail pointing at it. The thought bubble goes where no speech bubble is (_cloud_spot).
##
## Speed (README "Drawing rule"): each line is one stamp per language, the same picture at every seat (only turned),
## made as the level opens (pictures(), for BeltLevel.early_pics) so none is made during play. The thought bubble is
## a few circles and the level's picture.

## Each bubble's middle, from the robot (where it stood as the line began): close round it (its body reaches 78 from
## its middle). With 4 players the bubbles sit 90° apart; at this distance, with words no wider than WRAP, their
## corners never meet. A bubble that would leave the table comes in towards the robot (_bubble_at).
const R := 225.0
const FONT_SIZE := 24
const LINE_H := 30.0
const WRAP := 270.0               # words wrap at this width at most (lines are evened out: see _wrap)
const PAD := Vector2(20.0, 12.0)
const FILL := Color("fffdf7")
const LINE := Color("c79a6b")
const INK := Color("4d3a2c")
const FADE := 0.35
const TAIL := 120.0               # how far the tail reaches towards the robot (long, so it plainly points at it:
                                  # the user, "the dialog must be pointing toward the robot")
const TAIL_GAP := 22.0            # the tail stops this far short of the robot's body
const THOUGHT_R := 78.0           # the thought bubble's size (the cloud round the picture)
## How long a line stays: time to read it (slower for younger kids), within these bounds.
const MIN_SECONDS := 3.5
const MAX_SECONDS := 7.0

## Off in headless runs, so the checks don't wait for words (as BeltLevel.demos).
static var on := DisplayServer.get_name() != "headless"

var lang := "en"
## How far from the robot the bubbles sit (R; a level whose own things sit there moves them in or out).
var r := R
## Where the robot is (level coordinates): the bubbles' tails point here, and the thought bubble floats beside it.
var speaker := Vector2(540, 540)
## Where the thought bubble's middle is (level coordinates); INF: worked out from `speaker` and the seats (_cloud_spot).
var thought_at := Vector2.INF
## What the bubbles should not cover: a Callable giving [[middle, radius], ...] (level coordinates), asked once per
## line. A level whose things sit where the bubbles go (a wish cloud above the robot, stalls in line with the seats)
## gives it; then each bubble slides in or out along its seat's line to where it covers least (_places). Without it
## the bubbles sit at `r`, as before.
var keep_clear := Callable()
var a := 0.0                      # how visible the current line is
var _queue: Array = []            # lines still to say: {text, thought, seconds}
var _cur := {}
var _t := 0.0
var _thought: Node2D              # the thought bubble, faded as one piece (its own node: see _draw_thought)


func _init() -> void:
	z_index = 57   # over the level, under "How to play" (58) and the tutorial hand (60)
	_thought = Node2D.new()
	_thought.draw.connect(_draw_thought)
	add_child(_thought)


## Say `text` (one language's words: TalkLines gives them). `thought`: a Callable(ci, centre, radius) that draws the
## robot's thought picture inside the thought bubble, or none. Lines queue up and are said one after another.
## `seconds`: stay at least this long (a thought picture that plays out, like the intro's).
func say(text: String, thought := Callable(), seconds := 0.0) -> void:
	if not on or text == "":
		return
	_queue.append({"text": text, "thought": thought, "seconds": maxf(read_time(text), seconds)})


## Whether a line is showing or waiting (the level waits for the lesson before moving on: BeltLevel._done).
func busy() -> bool:
	return not _cur.is_empty() or not _queue.is_empty()


## Whether the current line is still being read (fading out counts as done: the level may go on under it).
func reading() -> bool:
	return not _queue.is_empty() or (not _cur.is_empty() and _t < _cur["seconds"])


## Stop talking at once (a restart, or the level is closing).
func clear() -> void:
	_queue.clear()
	_cur = {}
	a = 0.0
	queue_redraw()


## Seconds to show `text`: long enough to read it out to a five-year-old.
func read_time(text: String) -> float:
	var per := 0.16 if lang == "zh" else 0.07 if Lang.rtl(lang) else 0.055   # a Chinese character says about as much
	# as three letters; Jawi leaves most vowels out, so a letter says a little more
	return clampf(1.8 + text.length() * per, MIN_SECONDS, MAX_SECONDS)


## The pictures to make as the level opens (BeltLevel.early_pics): one per line it may say.
func pictures(texts: Array) -> Array:
	var out := []
	for t in texts:
		if t is String and t != "":
			out.append([_key(t), _half(t), _paint.bind(t)])
	# The thought cloud and every size of its puffs (see _draw_thought).
	out.append([CLOUD_KEY, Vector2.ONE * (CLOUD_OUT + 1.0), _paint_cloud])
	var sizes := {}
	for n in range(2, 7):
		for j in n:
			sizes[_puff_r(j, n)] = true
	for pr: float in sizes:
		out.append([_puff_key(pr), Vector2.ONE * (pr + 1.0), _paint_puff.bind(pr)])
	return out


func _process(delta: float) -> void:
	if _cur.is_empty():
		if _queue.is_empty():
			return
		_cur = _queue.pop_front()
		_cur["ring"] = speaker   # the bubbles stay put round where the robot was, even if it walks on
		_t = 0.0
	_t += delta
	var want := 1.0 if _t < _cur["seconds"] else 0.0
	a = move_toward(a, want, delta / FADE)
	if want == 0.0 and a <= 0.0:
		_cur = {}
	queue_redraw()
	_thought.modulate.a = a * a * (3.0 - 2.0 * a)
	_thought.queue_redraw()


func _key(text: String) -> String:
	return "robot talk %s %s" % [lang, text]


## The lines `text` wraps into: as few as fit in WRAP, then made as even as they can be (no lone last word).
func _wrap(text: String) -> PackedStringArray:
	var key := lang + " " + text
	if not _wrapped.has(key):   # worked out once (it measures the words many times; GDScript is slow on the table)
		_wrapped[key] = _even_wrap(text)
	return _wrapped[key]


static var _wrapped := {}


func _even_wrap(text: String) -> PackedStringArray:
	var lines := _wrap_at(text, WRAP)
	if lines.size() < 2:
		return lines
	var lo := 40.0
	var hi := WRAP
	for i in 10:   # the narrowest width that still needs no more lines
		var mid := (lo + hi) / 2.0
		if _wrap_at(text, mid).size() > lines.size():
			lo = mid
		else:
			hi = mid
	return _wrap_at(text, hi)


## `text` wrapped greedily at `width`. Chinese has no spaces: it may wrap between any two characters (but a mark such
## as "！" or "，" stays with the character before it). Other languages wrap between words.
func _wrap_at(text: String, width: float) -> PackedStringArray:
	var font := ThemeDB.fallback_font
	var out := PackedStringArray()
	var line := ""
	var parts := PackedStringArray()
	if lang == "zh":
		for ch in text:
			if parts.size() > 0 and ch in "，。！？、：；）”":
				parts[parts.size() - 1] += ch
			else:
				parts.append(ch)
	else:
		parts = text.split(" ")
	var sep := "" if lang == "zh" else " "
	for w in parts:
		var next := w if line == "" else line + sep + w
		if line != "" and font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x > width:
			out.append(line)
			line = w
		else:
			line = next
	if line != "":
		out.append(line)
	return out


func _half(text: String) -> Vector2:
	var font := ThemeDB.fallback_font
	var w := 0.0
	var lines := _wrap(text)
	for l in lines:
		w = maxf(w, font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x)
	return Vector2(w / 2.0, lines.size() * LINE_H / 2.0) + PAD + Vector2(4, 4)


## The bubble, centred on (0, 0), words upright for someone at the bottom edge.
func _paint(ci: CanvasItem, text: String) -> void:
	var half := _half(text) - Vector2(4, 4)
	var sb := StyleBoxFlat.new()
	sb.bg_color = FILL
	sb.border_color = LINE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(int(minf(half.y, 26.0)))
	sb.anti_aliasing = true
	ci.draw_style_box(sb, Rect2(-half, half * 2.0))
	var font := ThemeDB.fallback_font
	var lines := _wrap(text)
	var asc := font.get_ascent(FONT_SIZE)
	var desc := font.get_descent(FONT_SIZE)
	var top := -lines.size() * LINE_H / 2.0
	for i in lines.size():
		var w := font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var y := top + (i + 0.5) * LINE_H + (asc - desc) / 2.0
		ci.draw_string(font, Vector2(-w / 2.0, y), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)


func _draw() -> void:
	if _cur.is_empty() or a <= 0.0:
		return
	var k := a * a * (3.0 - 2.0 * a)
	var text: String = _cur["text"]
	var key := _key(text)
	var half := _half(text)
	for s in Players.seats:
		var dir := Vector2.from_angle(s)
		var at := _bubble_at(s, half)
		_draw_tail(at - dir * (half.y - 6.0), k)
		Stamp.draw(self, key, half, _paint.bind(text), at, s - PI / 2.0, Color(1, 1, 1, k))


## The middle of the bubble facing the seat at angle `s`: `r` out from the robot that way, or nearer if it would
## leave the table there; with `keep_clear`, where along that line it covers least (_places, once per line).
func _bubble_at(s: float, half: Vector2) -> Vector2:
	if keep_clear.is_valid() and not _cur.is_empty():
		if not _cur.has("at"):
			_cur["at"] = _places(half)
		return _cur["at"].get(s, _plain_at(s, half))
	return _plain_at(s, half)


func _plain_at(s: float, half: Vector2) -> Vector2:
	var ring: Vector2 = _cur.get("ring", speaker)
	var dir := Vector2.from_angle(s)
	var room := 520.0 - half.length()
	var d := r
	while d > Robot.BODY_R + half.y and (ring + dir * d).distance_to(BeltLevel.CENTRE) > room:
		d -= 6.0
	return ring + dir * d


## What this line's bubbles keep off (keep_clear, asked once per line).
func _spots() -> Array:
	if not keep_clear.is_valid():
		return []
	if _cur.is_empty():
		return keep_clear.call()
	if not _cur.has("spots"):
		_cur["spots"] = keep_clear.call()
	return _cur["spots"]


## Every seat's bubble, kept off the level's things (keep_clear) and off the bubbles placed before it: each slides
## along its seat's line, from just clear of the robot out to the table's edge, to where it covers least (how far a
## thing reaches into it), and when two spots cover as little, the one nearer `r`.
func _places(half: Vector2) -> Dictionary:
	var spots := _spots().duplicate()
	var ring: Vector2 = _cur.get("ring", speaker)
	var room := 520.0 - half.length()
	var out := {}
	for s in Players.seats:
		var dir := Vector2.from_angle(s)
		var best := _plain_at(s, half)
		var best_score := INF
		var d := Robot.BODY_R + half.y
		while (ring + dir * d).distance_to(BeltLevel.CENTRE) <= room:
			var at := ring + dir * d
			var cover := 0.0
			for sp in spots:
				var local: Vector2 = ((sp[0] as Vector2) - at).rotated(-(s - PI / 2.0))   # in the bubble's own frame
				cover += maxf(0.0, (sp[1] as float) - local.distance_to(local.clamp(-half, half)))
			var score := cover + absf(d - r) * 0.05
			if score < best_score:
				best_score = score
				best = at
			d += 10.0
		out[s] = best
		# The bubble now there, as three circles along it, for the next seats' bubbles to keep off.
		var along := dir.orthogonal() * maxf(half.x - half.y, 0.0)
		for p in [best - along, best, best + along]:
			spots.append([p, half.y + 6.0])
	return out


## The bubble's tail: a long, narrowing soft triangle from its inner edge (`base`) pointing at the robot.
func _draw_tail(base: Vector2, k: float) -> void:
	var to := speaker - base
	if to.length() < 1.0:
		return
	var d := to.normalized()
	var reach := minf(TAIL, to.length() - Robot.BODY_R - TAIL_GAP)
	if reach < 12.0:
		return
	var side := d.orthogonal() * 14.0
	var tip := base + d * reach
	var pts := PackedVector2Array([base + side, tip, base - side])
	draw_colored_polygon(pts, Color(LINE, k))
	var inner := PackedVector2Array([base + side * 0.76 - d * 2.0, tip - d * 11.0, base - side * 0.76 - d * 2.0])
	draw_colored_polygon(inner, Color(FILL, k))


## The thought bubble (on _thought, which fades it as one piece): a soft cloud beside the robot, little puffs
## leading back to it, and the level's picture inside.
func _draw_thought() -> void:
	if _cur.is_empty() or not (_cur["thought"] as Callable).is_valid():
		return
	var ci := _thought
	if not _cur.has("cloud"):   # worked out once per line
		_cur["cloud"] = thought_at if thought_at != Vector2.INF else _cloud_spot(_half(_cur["text"]))
	var c: Vector2 = _cur["cloud"]
	# The cloud and its puffs are pictures (Stamp), made as the level opens (pictures()): drawn as ~27 circles every
	# frame they cost ~5 ms on the table, slow frames with 4 players (30 Dec 2026).
	Stamp.draw(ci, CLOUD_KEY, Vector2.ONE * (CLOUD_OUT + 1.0), _paint_cloud, c)
	var d := (speaker - c).normalized()
	var gap := c.distance_to(speaker) - CLOUD_OUT - Robot.BODY_R
	var n := clampi(int(gap / 30.0), 2, 6)   # the little puffs back to the robot, smaller as they go
	for j in n:
		var f := (j + 0.5) / n
		var p := c + d * (CLOUD_OUT + 4.0 + f * maxf(gap - 8.0, 20.0))
		var pr := _puff_r(j, n)
		Stamp.draw(ci, _puff_key(pr), Vector2.ONE * (pr + 1.0), _paint_puff.bind(pr), p)
	(_cur["thought"] as Callable).call(ci, c, THOUGHT_R * 0.8)


const CLOUD_KEY := "robot talk cloud"


## The thought cloud, centred on (0, 0): the puffy edge, then the middle over it.
static func _paint_cloud(ci: CanvasItem) -> void:
	for i in 9:
		ci.draw_circle(Vector2.from_angle(i * TAU / 9.0) * THOUGHT_R * 0.86, THOUGHT_R * 0.3 + 3.0, LINE)
	for i in 9:
		ci.draw_circle(Vector2.from_angle(i * TAU / 9.0) * THOUGHT_R * 0.86, THOUGHT_R * 0.3, FILL)
	ci.draw_circle(Vector2.ZERO, THOUGHT_R * 0.92, FILL)


## Puff `j` of `n` back to the robot: its radius, smaller as they go.
static func _puff_r(j: int, n: int) -> float:
	return lerpf(12.5, 5.0, (j + 0.5) / n)


static func _puff_key(pr: float) -> String:
	return "robot talk puff %.2f" % pr


static func _paint_puff(ci: CanvasItem, pr: float) -> void:
	ci.draw_circle(Vector2.ZERO, pr, LINE)
	ci.draw_circle(Vector2.ZERO, pr - 2.5, FILL)


## How far the thought cloud reaches from its middle (its puffy edge).
const CLOUD_OUT := THOUGHT_R * 0.86 + THOUGHT_R * 0.3 + 3.0


## Where the thought cloud goes when the level doesn't say: as near the robot as it can be without touching any speech
## bubble (of size `half`) or leaving the table. Above the robot when that is free (one player); else in a gap between
## the seats, further out if it must be. Worked out once per line (24 ways round, a few steps out each).
func _cloud_spot(half: Vector2) -> Vector2:
	var near := Robot.BODY_R + CLOUD_OUT + 10.0
	var best := speaker + Vector2(0, -near)
	var best_score := INF
	for i in 24:
		var dir := Vector2.from_angle(-PI / 2.0 + i * TAU / 24.0)
		var dist := near
		while dist <= 440.0:
			var c := speaker + dir * dist
			if c.distance_to(BeltLevel.CENTRE) + CLOUD_OUT > 520.0:
				break
			if _cloud_clear(c, half):
				var score := dist + minf(i, 24 - i) * 2.0   # nearest first; when as near, the one more above
				if score < best_score:
					best_score = score
					best = c
				break
			dist += 8.0
	return best


func _cloud_clear(c: Vector2, half: Vector2) -> bool:
	for sp in _spots():
		if c.distance_to(sp[0]) < CLOUD_OUT + (sp[1] as float):
			return false
	for s in Players.seats:
		var local := (c - _bubble_at(s, half)).rotated(-(s - PI / 2.0))   # in the bubble's own frame
		var near := local.clamp(-half - Vector2(10, 10), half + Vector2(10, 10))
		if local.distance_to(near) < CLOUD_OUT:
			return false
	return true
