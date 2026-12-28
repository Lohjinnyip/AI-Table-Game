class_name Sfx
extends Node
## Soft sounds for everything kids touch (Pok Pok: everything answers a poke). These are placeholders made in code
## from simple tones, so the game has sound before real sounds are made. Each sound is one entry in _ready():
## to swap one for a recording later, load the file there instead of calling _make().
##
## Anything can call Sfx.play("pop"). A level adds one Sfx node; with none in the tree, play() does nothing.
## The sounds are made once per app run (the first Sfx node makes them, the next ones reuse them).

const RATE := 22050
const VOICES := 12         # sounds that can play at the same time
const VOLUME_DB := -6.0

static var _inst: Sfx
static var last := ""      # the last sound asked for, and how many so far (for the checks)
static var count := 0
static var recent: Array[String] = []   # the last few sounds asked for, newest last (for the checks)
static var _made := {}                  # name -> sound, made once

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


## Plays a sound by name. Each play is a little higher or lower, so repeats don't sound mechanical.
static func play(sound: String, pitch := 1.0) -> void:
	last = sound
	count += 1
	recent.append(sound)
	if recent.size() > 40:
		recent.pop_front()
	if _inst != null and is_instance_valid(_inst):
		_inst._play(sound, pitch)


func _enter_tree() -> void:
	_inst = self


func _exit_tree() -> void:
	if _inst == self:
		_inst = null


func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.volume_db = VOLUME_DB
		add_child(p)
		_players.append(p)
	if _made.is_empty():
		_made = _make_all()
	_sounds = _made


func _make_all() -> Dictionary:
	# Each note: [start Hz, end Hz, seconds]. Notes play one after another, each fading out.
	var all := {
		"pop": _make([[500, 820, 0.08]], 0.45),                 # a card is picked up
		"drop": _make([[420, 250, 0.16]], 0.55),                # a card lands in a basket
		"back": _make([[330, 290, 0.07]], 0.3),                 # a card goes back to the belt
		"tap": _make([[900, 860, 0.04]], 0.15),                 # a tap on the empty table
		"poke": _make([[720, 560, 0.07]], 0.35),                # a poke on a card or a basket
		"boop": _make([[440, 680, 0.12]], 0.5, 0.03),           # the robot giggles
		"happy": _make([[784, 784, 0.1], [1047, 1047, 0.16]], 0.4),
		"tada": _make([[523, 523, 0.1], [659, 659, 0.1], [784, 784, 0.1], [1047, 1047, 0.3]], 0.4),
		"oops": _make([[520, 340, 0.3]], 0.45, 0.04),
		"think": _make([[880, 880, 0.05], [990, 990, 0.05]], 0.18),
		"dizzy": _make([[300, 900, 0.35], [900, 250, 0.45]], 0.4, 0.05),
		"purr": _make([[150, 140, 0.5]], 0.6, 0.25),
		"yawn": _make([[500, 260, 0.6]], 0.35),
	}
	# The sand tray's sounds (game 15): sand and water are soft noise, shaped (see _noise); toys are little tones.
	_rng.seed = 15
	var thump := _add(_noise(0.07, 70.0, 600.0), _tone(0.07, 120.0, 75.0), 0.6)
	all.merge({
		"sand": _wav(_noise(0.08, 900.0, 4500.0, -1.0, 0.5, 140.0, 0.012), 0.2),       # a finger scratching dry sand
		"squish": _wav(_add(_noise(0.11, 200.0, 1200.0, -1.0, 0.6, 50.0, 0.01), _tone(0.11, 190.0, 120.0), 0.3), 0.28),
		"rake": _wav(_cat([_noise(0.035, 1500.0, 6000.0, -1.0, 0.3), _quiet(0.025), _noise(0.035, 1500.0, 6000.0, -1.0, 0.3),
			_quiet(0.025), _noise(0.035, 1500.0, 6000.0, -1.0, 0.3)]), 0.17),           # three teeth ticking
		"smooth": _wav(_noise(0.16, 300.0, 1800.0, -1.0, 0.0, 90.0, 0.04, 1.0), 0.16),   # a soft hush
		"dig": _wav(_add(_noise(0.2, 150.0, 2500.0, 900.0, 0.8, 70.0), _tone(0.2, 140.0, 70.0), 0.35), 0.4),   # crunch
		"pat": _wav(_cat([thump, _quiet(0.06), thump]), 0.42),                          # the bucket: pat-pat
		"flag": _make([[1320, 1480, 0.05], [1760, 1760, 0.12]], 0.22),                  # a flag pops up: ting
		"crumble": _wav(_noise(0.38, 150.0, 2200.0, 500.0, 0.85, 45.0, 0.005, 1.2), 0.38),
		"bury": _wav(_noise(0.25, 300.0, 1500.0, 700.0, 0.0, 90.0, 0.08, 1.2), 0.24),   # shff
		"pour": _wav(_add(_bubbles(0.3, 5), _noise(0.3, 1000.0, 5000.0, -1.0, 0.3, 120.0, 0.05, 1.0), 0.3), 0.26),
		"plip": _make([[380, 1100, 0.07]], 0.3),                                        # water reaching a pool
		"splash": _wav(_add(_noise(0.32, 400.0, 6000.0, 1500.0, 0.4, 120.0, 0.003, 2.0), _bubbles(0.32, 4), 0.35), 0.4),
		"putt": _wav(_cat([_buzz(0.05, 95.0), _quiet(0.045), _buzz(0.05, 90.0), _quiet(0.045), _buzz(0.05, 92.0)]), 0.26),
		"honk": _wav(_cat([_tone(0.08, 587.0, 587.0, 0.4), _quiet(0.05), _tone(0.08, 587.0, 587.0, 0.4)]), 0.26),   # beep beep
		"bonk": _make([[330, 240, 0.08]], 0.38),                                        # the ball bumping
		"roll": _wav(_noise(0.2, 60.0, 400.0, -1.0, 0.5, 30.0, 0.05, 1.0), 0.22),      # the ball rumbling over sand
		"sparkle": _make([[1568, 1568, 0.06], [2093, 2093, 0.06], [2637, 2637, 0.18]], 0.2),   # something dug up
		"tink": _make([[1900, 1850, 0.05]], 0.16),                                      # rubbing near something buried
	})
	return all


func _play(sound: String, pitch: float) -> void:
	if not _sounds.has(sound):
		return
	var p := _players[_next]   # a voice that is free, else the next in turn
	for q in _players:
		if not q.playing:
			p = q
			break
	_next = (_next + 1) % VOICES
	p.stream = _sounds[sound]
	p.pitch_scale = pitch * randf_range(0.94, 1.06)
	p.play()


## A soft tone: a sine with a little second harmonic, a quick start and a fade, gliding from one pitch to another.
## `wobble` adds a vibrato (a fraction of the pitch).
func _make(notes: Array, vol: float, wobble := 0.0) -> AudioStreamWAV:
	var total := 0
	for n in notes:
		total += int(n[2] * RATE)
	var data := PackedByteArray()
	data.resize(total * 2)
	var at := 0
	var phase := 0.0
	for n in notes:
		var len_n := int(n[2] * RATE)
		for i in len_n:
			var k := float(i) / len_n
			var f: float = lerpf(n[0], n[1], k) * (1.0 + wobble * sin(TAU * 9.0 * i / RATE))
			phase += TAU * f / RATE
			var env := minf(1.0, i / (0.005 * RATE)) * pow(1.0 - k, 1.6)
			var s := (sin(phase) + 0.25 * sin(phase * 2.0)) / 1.25 * env * vol
			data.encode_s16(at, int(clampf(s, -1.0, 1.0) * 32767.0))
			at += 2
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w


# ---------------------------------------------------------------- shaped noise and tones, as samples (-1..1)
# Built as plain sample lists, joined and mixed, then made into a sound by _wav (scaled so its loudest is `vol`).

var _rng := RandomNumberGenerator.new()


## Noise through a band (lo..hi Hz, hi gliding to `hi_to` if given), crunchy if `grain` (0-1: random loudness steps,
## `grain_hz` a second), starting over `attack` s and fading out (`curve`: how fast).
func _noise(secs: float, lo: float, hi: float, hi_to := -1.0, grain := 0.0, grain_hz := 90.0, attack := 0.004,
		curve := 1.6) -> PackedFloat32Array:
	var n := int(secs * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var a_lo := 1.0 - exp(-TAU * lo / RATE)
	var a_hi := 1.0 - exp(-TAU * hi / RATE)
	var y_lo := 0.0
	var y_hi := 0.0
	var g := 1.0
	var every := maxi(1, int(RATE / grain_hz))
	for i in n:
		var k := float(i) / n
		if hi_to > 0.0 and i % 64 == 0:
			a_hi = 1.0 - exp(-TAU * lerpf(hi, hi_to, k) / RATE)
		y_hi += a_hi * (_rng.randf() * 2.0 - 1.0 - y_hi)
		y_lo += a_lo * (y_hi - y_lo)
		if grain > 0.0 and i % every == 0:
			g = 1.0 - grain * _rng.randf()
		out[i] = (y_hi - y_lo) * g * minf(1.0, i / (attack * RATE)) * pow(1.0 - k, curve)
	return _norm(out)


## A soft tone gliding from f0 to f1 Hz, fading out.
func _tone(secs: float, f0: float, f1: float, curve := 1.6) -> PackedFloat32Array:
	var n := int(secs * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var k := float(i) / n
		phase += TAU * lerpf(f0, f1, k) / RATE
		out[i] = (sin(phase) + 0.25 * sin(phase * 2.0)) / 1.25 * minf(1.0, i / (0.004 * RATE)) * pow(1.0 - k, curve)
	return out


## A low buzz (a toy motor's putt): a tone with a few harmonics, quick to start and stop.
func _buzz(secs: float, f: float) -> PackedFloat32Array:
	var n := int(secs * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var ph := TAU * f * i / RATE
		var k := float(i) / n
		out[i] = (sin(ph) + 0.5 * sin(ph * 2.0) + 0.3 * sin(ph * 3.0)) / 1.8 * minf(1.0, i / (0.006 * RATE)) * (1.0 - k)
	return out


## Water bubbles: `count` little rising blips spread over `secs`.
func _bubbles(secs: float, count: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(secs * RATE))
	for b in count:
		var at := int(_rng.randf_range(0.0, secs - 0.05) * RATE)
		var f0 := _rng.randf_range(350.0, 650.0)
		var blip := _tone(_rng.randf_range(0.025, 0.045), f0, f0 * 2.2, 2.0)
		for i in blip.size():
			if at + i < out.size():
				out[at + i] += blip[i] * _rng.randf_range(0.5, 1.0)
	return _norm(out)


func _quiet(secs: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(secs * RATE))
	return out


func _cat(parts: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for p in parts:
		out.append_array(p)
	return out


## a with b mixed in (b's share `wb`), as long as the longer.
func _add(a: PackedFloat32Array, b: PackedFloat32Array, wb: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(maxi(a.size(), b.size()))
	for i in out.size():
		out[i] = (a[i] if i < a.size() else 0.0) * (1.0 - wb) + (b[i] if i < b.size() else 0.0) * wb
	return out


## Scaled so its loudest sample is 1.
func _norm(a: PackedFloat32Array) -> PackedFloat32Array:
	var peak := 0.0001
	for v in a:
		peak = maxf(peak, absf(v))
	for i in a.size():
		a[i] /= peak
	return a


## Samples (-1..1) as a sound whose loudest sample is `vol`.
func _wav(a: PackedFloat32Array, vol: float) -> AudioStreamWAV:
	a = _norm(a)
	var data := PackedByteArray()
	data.resize(a.size() * 2)
	for i in a.size():
		data.encode_s16(i * 2, int(clampf(a[i] * vol, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
