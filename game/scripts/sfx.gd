class_name Sfx
extends Node
## Soft sounds for everything kids touch (Pok Pok: everything answers a poke). These are placeholders made in code
## from simple tones, so the game has sound before real sounds are made. Each sound is one entry in _ready():
## to swap one for a recording later, load the file there instead of calling _make().
##
## Anything can call Sfx.play("pop"). A level adds one Sfx node; with none in the tree, play() does nothing.

const RATE := 22050
const VOICES := 8          # sounds that can play at the same time
const VOLUME_DB := -6.0

static var _inst: Sfx
static var last := ""      # the last sound asked for, and how many so far (for the checks)
static var count := 0

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


## Plays a sound by name. Each play is a little higher or lower, so repeats don't sound mechanical.
static func play(sound: String, pitch := 1.0) -> void:
	last = sound
	count += 1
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
	# Each note: [start Hz, end Hz, seconds]. Notes play one after another, each fading out.
	_sounds = {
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


func _play(sound: String, pitch: float) -> void:
	if not _sounds.has(sound):
		return
	var p := _players[_next]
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
