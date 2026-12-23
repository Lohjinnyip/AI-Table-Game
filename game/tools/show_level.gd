extends SceneTree
## Art check: opens the game straight at one level, with the crayon look, so it can be looked at or saved as pictures.
## Run from the game folder (LEVEL = 1, 2, 3 ...):
##   godot --path . --script res://tools/show_level.gd -- 3
## To save pictures instead:
##   godot --path . --script res://tools/show_level.gd --fixed-fps 30 --quit-after 60 --write-movie <folder>/l.png -- 3


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 1
	var world: Node = load("res://main.tscn").instantiate()
	root.add_child(world)
	# The crayon layer may be added by the game around the world (the start menu) rather than by the world itself.
	if world.get_children().filter(func(c): return c is CrayonLayer).is_empty():
		root.add_child(CrayonLayer.new())
	world.call_deferred("_start", clampi(n - 1, 0, world.LEVELS.size() - 1))
