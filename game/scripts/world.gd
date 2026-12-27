extends Node
## Runs the levels of world 2 (training data) in order. When a level finishes, the next one starts. After the last
## one comes stage 6, a harder magic moves (level_weather.gd with `hard`), played again and again (the user,
## 24 Dec 2026: after the last stage the game gets harder, then "keep going until the user is inactive for 10 min or
## return to home"). When nobody has touched the table for 10 minutes, it goes back to level 1 for the next
## visitors (and game.gd goes back to the menu).
## On a PC, the number keys jump straight to a level (1, 2, ..., 6 for the harder stage) for testing.

const LEVELS := [
	"res://scripts/level_shop.gd",    # 1: the fruit shop (teach the robot apples)
	"res://scripts/level_shop_more.gd",   # 2: more examples, better robot (two shop helpers)
	"res://scripts/level_shop_rule.gd",   # 3: you pick the rule (what the shop sells)
	"res://scripts/level_drive.gd",   # 4: copy me (driving)
	"res://scripts/level_weather.gd", # 5: magic moves (weather)
]

var index := 0
var level: BeltLevel
var hard := false   # stage 6: the last level, harder, again and again
var _top_runs := 0  # how many times stage 6 has started in a row (the first gets the newest parasol)
var _parasol := 0   # stage 6's parasol colours (level_weather.gd PARASOLS)


func _ready() -> void:
	if get_parent() == get_tree().root:   # run on its own; inside the game, game.gd adds the crayon layer
		add_child(CrayonLayer.new())   # the soft crayon look over everything (press C on a PC to compare)
	_start(0)


## The stage the kids are on: 1 to 5, then 6 for the harder last level.
func stage_no() -> int:
	return LEVELS.size() + 1 if hard else index + 1


func _start(i: int, harder := false) -> void:
	if level != null:
		remove_child(level)
		level.queue_free()
	index = i
	hard = harder
	level = load(LEVELS[i]).new()
	if hard:
		level.hard = true
		_top_runs += 1
		var count: int = level.PARASOLS.size()
		_parasol = Looks.pick(count, count, _top_runs > 1, _parasol)
		level.set("parasol", _parasol)
	else:
		_top_runs = 0
	level.finished.connect(func(): _next.call_deferred())
	level.idle.connect(_on_idle)
	level.look = i   # each level has its own look of the world's fruit-stall theme (belt_level.gd)
	add_child(level)


## A level is won: the next one; after the last, its harder version (stage 6), and that again and again.
func _next() -> void:
	if index + 1 < LEVELS.size():
		_start(index + 1)
	else:
		_start(LEVELS.size() - 1, true)


func _on_idle() -> void:
	if index == 0:
		level.restart()
	else:
		_start.call_deferred(0)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo:
		var n := k.keycode - KEY_1
		if n >= 0 and n < LEVELS.size():
			_start(n)
		elif n == LEVELS.size():
			_start(LEVELS.size() - 1, true)   # 6: the harder stage 6
