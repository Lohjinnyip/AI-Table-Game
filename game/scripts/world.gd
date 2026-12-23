extends Node
## Runs the levels of world 2 (training data) in order. When a level finishes, the next one starts, and after
## the last one it goes back to the first. When nobody has touched the table for a while, it goes back to
## level 1 for the next visitors.
## On a PC, the number keys jump straight to a level (1, 2, ...) for testing.

const LEVELS := [
	"res://scripts/level_shop.gd",    # 1: the fruit shop (teach the robot apples)
	"res://scripts/level_shop_more.gd",   # 2: more examples, better robot (two shop helpers)
	"res://scripts/level_shop_rule.gd",   # 3: you pick the rule (what the shop sells)
	"res://scripts/level_drive.gd",   # 4: copy me (driving)
	"res://scripts/level_weather.gd", # 5: magic moves (weather)
]

var index := 0
var level: BeltLevel


func _ready() -> void:
	if get_parent() == get_tree().root:   # run on its own; inside the game, game.gd adds the crayon layer
		add_child(CrayonLayer.new())   # the soft crayon look over everything (press C on a PC to compare)
	_start(0)


func _start(i: int) -> void:
	if level != null:
		remove_child(level)
		level.queue_free()
	index = i
	level = load(LEVELS[i]).new()
	level.finished.connect(func(): _start.call_deferred((index + 1) % LEVELS.size()))
	level.idle.connect(_on_idle)
	level.look = i   # each level has its own look of the world's fruit-stall theme (belt_level.gd)
	add_child(level)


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
