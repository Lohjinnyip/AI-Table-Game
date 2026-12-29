class_name Team
extends Node2D
## Team play between tables (the user, 28 Dec 2026: "team goal, tables will be in a school"; picked: same game, a
## shared count, a star jar, turned on by itself). Tables on the same Wi-Fi that play the same game fill one star jar
## together: every goal a level reaches (BeltLevel.goal_reached) puts a star in, in that table's colour. When the jar
## is full, every table in the team sees it glow and hears a "tada"; then a new jar starts.
##
## No host and no server: each table sends one tiny packet a second to everyone on its network (UDP broadcast):
## "aitt1|table id|game|jar number|my stars". Each table adds up the stars itself. A table that is ahead (a higher jar
## number) wins, so all tables agree after a second. With no other table in the same game, the jar is hidden and
## nothing is drawn. Off in headless runs (the checks, the speed probe's PC runs) unless TEAM_TEST is set.
##
## game.gd puts one Team on the screen and tells it which game is open (set_game). Two small jars sit at the rim
## spots the house buttons leave free, facing out, so kids on every side can see one.
## School Wi-Fi that keeps devices apart ("client isolation") stops the packets: then use a small router of your own.

## Team play on or off for the whole app (off: no network at all, nothing drawn; a speed run can rule it out).
const ENABLED := true
const PORT := 47231
const PORT_COUNT := 5        # a port already taken (another copy on the same computer, as a PC trying it out with
                             # two windows) makes it listen on the next one; every table sends to all of them
const MAGIC := "aitt1"
const SEND_EVERY := 1.0      # seconds between packets (and one at once after a change)
const READ_EVERY := 0.1      # seconds between looks at the network (kept off the per-frame path)
const GONE_AFTER := 4.0      # a table not heard from this long has left the team
const JAR_FULL := 20         # stars in a full jar
const STAR_GAP := 0.5        # seconds: a burst of goals on one table is one star
const FALL_SECONDS := 0.8    # a new star drifts down into the jar
const FULL_SECONDS := 4.0    # the full jar glows, then empties
const FRESH_SECONDS := 2.0   # just opened a game: catch up with the team without a celebration
const CENTRE := Vector2(540, 540)
const SPOT_R := 486.0   # near the rim, like the house buttons (492), so belt cards pass inside it
const SPOT_ANGLES := [PI * 0.25, -PI * 0.75]   # the rim spots the house buttons leave free (HomeButton.SPOT_ANGLES)
const COLOURS := [Color("ef8a6f"), Color("5fb3ad"), Color("e9b949"), Color("a58bd3")]   # each table's stars
const GLASS := Color("e6f2f5")
const LID := Color("c79a6b")
const GLOW := Color("f7d46b")

static var _inst: Team

var table_id := 0
var game := ""            # the open game (its scene path); "" at the menu
var jar := 0              # which jar is being filled: counts up each time one is full
var mine := 0             # stars this table put in that jar
var peers := {}           # table id -> {"game", "jar", "stars", "seen"}
var _udp: PacketPeerUDP
var _targets: Array[String] = []
var _port := PORT
var _send_ports: Array[int] = []
var _outbox: Array = []        # [address, port] the latest packet still goes to (see _send)
var _msg := PackedByteArray()
const SENDS_PER_FRAME := 2
var _start_stars := 0          # stars a new jar starts with (TEAM_START_STARS, to try a nearly full jar on a PC)
var _clock := 0.0
var _send_in := 0.0
var _read_in := 0.0
var _star_at := -10.0
var _game_at := 0.0
var _order: Array[int] = []    # the stars in the jar: which table put each one there, in the order they came
var _ages: Array[float] = []   # each star's age, for the drift down
var _counts := {}              # table id -> its stars already in _order
var _full_t := -1.0            # seconds since the jar filled, while it glows; -1 otherwise
var _team: Array[int] = []     # team(), kept from the last look at the network (so a frame does no list work)
var _drawn: Variant = null
var _send_warned := false


static func on() -> bool:
	return ENABLED and (DisplayServer.get_name() != "headless" or OS.get_environment("TEAM_TEST") != "")


## A game was opened (its scene path), or "" for the menu. A new game starts with an empty jar and catches up with
## the team from their packets.
static func set_game(id: String) -> void:
	if _inst == null or not is_instance_valid(_inst):
		return
	_inst._set_game(id)


## A level reached a goal: one star from this table, if it plays with others.
static func star() -> void:
	if _inst == null or not is_instance_valid(_inst):
		return
	_inst._star()


## How many tables play this game together, this one included (1 = alone, no jar).
static func size() -> int:
	return maxi(_inst._team.size(), 1) if _inst != null and is_instance_valid(_inst) else 1


func _enter_tree() -> void:
	_inst = self


func _exit_tree() -> void:
	if _inst == self:
		_inst = null
	if _udp != null:
		_udp.close()
		_udp = null


func _ready() -> void:
	visible = false
	if not on():
		set_process(false)
		return
	table_id = randi() % 1000000000 + 1
	if OS.get_environment("TEAM_TEST") != "" and OS.get_environment("TEAM_PORT") == "":
		return   # a check: it picks the ports (use_ports)
	_start_stars = clampi(OS.get_environment("TEAM_START_STARS").to_int(), 0, JAR_FULL - 1)
	for i in PORT_COUNT:
		_send_ports.append(PORT + i)
	var p := OS.get_environment("TEAM_PORT")   # or a port of its own ...
	if p != "":
		_port = p.to_int()
	var s := OS.get_environment("TEAM_SEND")   # ... and the ports to send to
	if s != "":
		_send_ports.clear()
		for x in s.split(","):
			_send_ports.append(x.to_int())
	_open()


func _open() -> void:
	for i in PORT_COUNT:
		_udp = PacketPeerUDP.new()
		_udp.set_broadcast_enabled(true)
		if _udp.bind(_port + i, "0.0.0.0") == OK:   # IPv4 only: Android can't broadcast from a dual IPv4/IPv6 socket
			_port += i
			break
		_udp = null
	if _udp == null:
		push_warning("team: can't listen on ports %d to %d" % [_port, _port + PORT_COUNT - 1])
		return
	_targets = ["255.255.255.255", "127.0.0.1"]   # this computer too (another copy of the game on it)
	if OS.has_feature("android"):
		_targets.erase("127.0.0.1")   # a table runs one copy: 5 fewer sends a round (see _send)
	for a in IP.get_local_addresses():   # also each network's own broadcast address (some routers drop the first)
		var parts := a.split(".")
		if parts.size() == 4 and not a.begins_with("127.") and not a.begins_with("169.254."):
			var b := "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
			if not _targets.has(b):
				_targets.append(b)


## For the checks: two tables in one run. Listen on `port` and send only to `send_ports` on this computer (nothing
## goes out on the real network).
func use_ports(port: int, send_ports: Array[int]) -> void:
	if _udp != null:
		_udp.close()
		_udp = null
	_port = port
	_send_ports = send_ports.duplicate()
	_open()
	_targets = ["127.0.0.1"]


# ---------------------------------------------------------------- the team

func _set_game(id: String) -> void:
	if id == game:
		return
	game = id
	jar = 0
	mine = _start_stars if id != "" else 0
	_game_at = _clock
	_full_t = -1.0
	_clear_jar()
	_team = team()
	_send_in = 0.0


func _star() -> void:
	if game == "" or _full_t >= 0.0 or _team.size() < 2 or _clock - _star_at < STAR_GAP:
		return
	_star_at = _clock
	mine += 1
	_send_in = 0.0
	_after_news()


## The tables in this game now (ids, sorted, so every table gives each the same colour).
func team() -> Array[int]:
	var out: Array[int] = []
	if game == "" or table_id == 0:
		return out
	out.append(table_id)
	for id in peers:
		var q: Dictionary = peers[id]
		if q["game"] == game and _clock - q["seen"] < GONE_AFTER:
			out.append(id)
	out.sort()
	return out


## Stars in the jar now: this table's and every team table's for the same jar (one that left keeps its stars).
func total() -> int:
	var n := mine
	for id in peers:
		var q: Dictionary = peers[id]
		if q["game"] == game and q["jar"] == jar:
			n += q["stars"]
	return n


func colour_of(id: int) -> Color:
	var i := _team.find(id)
	return COLOURS[i % COLOURS.size()] if i >= 0 else COLOURS[0].lerp(GLASS, 0.5)


func _after_news() -> void:
	if game == "":
		return
	var ahead := jar
	for id in peers:
		var q: Dictionary = peers[id]
		if q["game"] == game and _clock - q["seen"] < GONE_AFTER:
			ahead = maxi(ahead, q["jar"])
	if ahead > jar:   # another table is on a later jar: the one we fill was filled there
		var fresh := _clock - _game_at < FRESH_SECONDS or ahead > jar + 1
		jar = ahead
		mine = 0
		_send_in = 0.0
		if fresh:
			_clear_jar()
		else:
			_fill()
		return
	if _full_t < 0.0:
		_sync_order()
		if _team.size() >= 2 and total() >= JAR_FULL:
			jar += 1
			mine = 0
			_send_in = 0.0
			_fill()


func _fill() -> void:
	_full_t = 0.0
	Sfx.play("tada")


func _clear_jar() -> void:
	_order.clear()
	_ages.clear()
	_counts.clear()


## Brings the stars in the jar up to date with each table's count: new ones drift in at the end, in the order heard.
func _sync_order() -> void:
	var want := {table_id: mine}
	for id in peers:
		var q: Dictionary = peers[id]
		if q["game"] == game and q["jar"] == jar:
			want[id] = q["stars"]
	for id in _counts.keys():
		if not want.has(id) or want[id] < _counts[id]:   # gone back (or left this game): take its stars out
			for i in range(_order.size() - 1, -1, -1):
				if _order[i] == id:
					_order.remove_at(i)
					_ages.remove_at(i)
			_counts.erase(id)
	for id in want:
		var have: int = _counts.get(id, 0)
		for k in want[id] - have:
			_order.append(id)
			_ages.append(0.0)
		_counts[id] = want[id]


# ---------------------------------------------------------------- the network

## The packet goes to every address on every port (15 to 20 in all), SENDS_PER_FRAME a frame: all in one frame took
## ~10 ms of game code on the table once a second, a missed frame now and then in every world (29 Dec 2026).
func _send() -> void:
	if _udp == null:
		return
	_msg = ("%s|%d|%s|%d|%d" % [MAGIC, table_id, game, jar, mine]).to_utf8_buffer()
	_outbox.clear()
	for addr in _targets:
		for port in _send_ports:
			_outbox.append([addr, port])
	_send_some()


func _send_some() -> void:
	var n := 0
	while not _outbox.is_empty() and n < SENDS_PER_FRAME and _udp != null:
		var to: Array = _outbox.pop_front()
		_udp.set_dest_address(to[0], to[1])
		var err := _udp.put_packet(_msg)
		if err != OK and not _send_warned:
			_send_warned = true
			push_warning("team: can't send to %s:%d (error %d)" % [to[0], to[1], err])
		n += 1


func _read() -> bool:
	var news := false
	while _udp != null and _udp.get_available_packet_count() > 0:
		var parts := _udp.get_packet().get_string_from_utf8().split("|")
		if parts.size() != 5 or parts[0] != MAGIC:
			continue
		var id := parts[1].to_int()
		if id == table_id or id <= 0:
			continue
		peers[id] = {"game": parts[2], "jar": parts[3].to_int(), "stars": maxi(parts[4].to_int(), 0), "seen": _clock}
		news = true
	return news


## Kept small for the table: a look at the network 10 times a second, a packet once a second, and nothing else
## (no lists, no strings, no drawing) while the jar is hidden.
func _process(delta: float) -> void:
	_clock += delta
	_read_in -= delta
	if _read_in <= 0.0:
		_read_in = READ_EVERY
		var news := _read()
		if game != "" and (news or not peers.is_empty()):
			var t := team()
			if news or t != _team:
				_team = t
				_after_news()
	_send_in -= delta
	if _send_in <= 0.0:
		_send_in = SEND_EVERY
		_send()
	elif not _outbox.is_empty():
		_send_some()
	if _full_t >= 0.0:
		_full_t += delta
		if _full_t >= FULL_SECONDS:
			_full_t = -1.0
			_clear_jar()
			_after_news()
	var show := game != "" and _team.size() >= 2
	if show != visible:
		visible = show
		_drawn = null
	if not show:
		return
	var moving := _full_t >= 0.0
	for i in _ages.size():
		if _ages[i] < FALL_SECONDS:
			_ages[i] += delta
			moving = true
	var look := [BeltLevel.shared_turn, _order.size(), _team.size()]
	if moving or look != _drawn:
		_drawn = look
		queue_redraw()


# ---------------------------------------------------------------- the jar

func spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for a in SPOT_ANGLES:
		out.append(CENTRE + Vector2.from_angle(a + BeltLevel.shared_turn) * SPOT_R)
	return out


## Where star i sits in the jar: four across, five up, filling from the bottom.
static func star_spot(i: int) -> Vector2:
	return Vector2(-16.5 + (i % 4) * 11.0, 21.0 - (i / 4) * 11.0)


func _draw() -> void:
	var k := clampf(_full_t / FULL_SECONDS, 0.0, 1.0) if _full_t >= 0.0 else -1.0
	var stars_a := 1.0 if k < 0.8 else (1.0 - k) / 0.2   # the full jar empties gently at the end
	var t := _team
	for p in spots():
		draw_set_transform(p, (p - CENTRE).angle() - PI / 2.0, Vector2.ONE)
		if k >= 0.0:   # one slow, soft glow (no flashing)
			var g := GLOW
			g.a = sin(k * PI) * 0.45
			draw_circle(Vector2(0, -4), 54.0 + 8.0 * sin(k * PI), g)
		_round_rect(Rect2(-30, -30, 60, 62), 14.0, GLASS)
		var shine := Color.WHITE
		shine.a = 0.7
		_round_rect(Rect2(-24, -22, 7, 40), 3.5, shine)
		for i in mini(_order.size(), JAR_FULL):
			var to := star_spot(i)
			var at := to
			var a := stars_a
			if _ages[i] < FALL_SECONDS:
				var f := _ages[i] / FALL_SECONDS
				at = Vector2(to.x, lerpf(-62.0, to.y, 1.0 - pow(1.0 - f, 3.0)))
				a *= minf(f * 3.0, 1.0)
			var c := colour_of(_order[i])
			c.a = a
			_star_shape(at, 6.2, c)
		_round_rect(Rect2(-34, -42, 68, 14), 5.0, LID)
		for j in t.size():   # a dot on the lid for each table in the team
			var x := (j - (t.size() - 1) / 2.0) * 13.0
			draw_circle(Vector2(x, -35), 4.5 if t[j] != table_id else 5.5, COLOURS[j % COLOURS.size()])
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _round_rect(r: Rect2, rad: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var corners := [r.position + Vector2(r.size.x - rad, rad), r.end - Vector2(rad, rad),
		Vector2(r.position.x + rad, r.end.y - rad), r.position + Vector2(rad, rad)]
	for c in 4:
		for s in 5:
			pts.append(corners[c] + Vector2.from_angle(-PI / 2.0 + (c + s / 4.0) * PI / 2.0) * rad)
	draw_colored_polygon(pts, col)


func _star_shape(at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		pts.append(at + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (r if i % 2 == 0 else r * 0.48))
	draw_colored_polygon(pts, col)
