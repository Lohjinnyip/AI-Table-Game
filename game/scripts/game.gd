extends Node
## The whole game (the start scene, game.tscn): the start screen first (StartPick: learn AI or Jawi); then that side's
## menu (Menu.side); then, when a world is chosen, the player picker (how many kids, 1 to 4, and where they stand:
## docs/PLAYERS-PLAN.md); then the world. Back to the menu when someone holds a house button, and from the menu back
## to the start screen with its house buttons. When nobody has touched the table for IDLE_TO_MENU seconds it goes back
## to the start screen, so new visitors always start there. On a PC, Escape goes back one screen.

const IDLE_TO_MENU := 600.0   # 10 minutes (the user: "put it around like 10 min")

var start: StartPick
var menu: Menu
var world: Node
var picker: PlayerPicker
var home: HomeButton
var team: Team            # team play: a star jar shared with other tables in the same game (scripts/team.gd)
var screen: PixelScreen   # everything is drawn under its holder (the pixel look's stage, or straight into the window)
var _idle := 0.0


func _ready() -> void:
	screen = PixelScreen.new()
	add_child(screen)
	screen.touched.connect(func(): _idle = 0.0)
	team = Team.new()
	screen.put(team)
	home = HomeButton.new()
	home.pressed.connect(func(): show_menu.call_deferred())
	screen.put(home)
	show_start()


## The start screen: what to learn. Everything else is put away.
func show_start() -> void:
	_close_all()
	if start == null:
		start = StartPick.new()
		start.chosen.connect(func(side: String):
			Menu.side = side
			show_menu.call_deferred())
		screen.put(start)
	home.visible = false
	_idle = 0.0


## Takes away the world, the picker, the menu and the start screen.
func _close_all() -> void:
	Players.reset()
	Team.set_game("")
	_close_picker()
	if world != null:
		screen.holder.remove_child(world)
		world.queue_free()
		world = null
	if menu != null:
		screen.holder.remove_child(menu)
		menu.queue_free()
		menu = null
	_close_start()


func _close_start() -> void:
	if start != null:
		screen.holder.remove_child(start)
		start.queue_free()
		start = null


func show_menu() -> void:
	Players.reset()   # one player at the bottom until the next pick
	Team.set_game("")
	_close_picker()
	if world != null:
		screen.holder.remove_child(world)
		world.queue_free()
		world = null
	if menu != null:   # back from the picker: a fresh menu (the old one is still waiting on the world it chose)
		screen.holder.remove_child(menu)
		menu.queue_free()
		menu = null
	_close_start()
	if menu == null:
		menu = Menu.new()
		menu.chosen.connect(_on_chosen)
		menu.back.connect(func(): show_start.call_deferred())
		screen.put(menu)
	home.visible = false
	screen.holder.move_child(home, -1)   # last child: it gets touches before the level underneath
	_idle = 0.0


## A world was chosen on the menu: ask how many players first (the picker sits on top of the menu).
func _on_chosen(id: String) -> void:
	var scene := ""
	for w in Menu.worlds():
		if w["id"] == id:
			scene = w["scene"]
	if scene == "" or picker != null:
		return
	picker = PlayerPicker.new()
	picker.picked.connect(func(n: int, a: float): _open.call_deferred(scene, n, a))
	screen.put(picker)
	home.visible = true   # the house button takes the kids back to the menu from the picker too
	screen.holder.move_child(home, -1)
	_idle = 0.0


## The players are picked: turn the game so seat 1 faces the kid who tapped, and open the world.
func _open(scene: String, n: int, tap_angle: float) -> void:
	Players.setup(n, tap_angle)
	BeltLevel.shared_turn = Players.turn
	_close_picker()
	if menu != null:
		screen.holder.remove_child(menu)
		menu.queue_free()
		menu = null
	world = _play_space(scene)
	if world == null:
		world = load(scene).instantiate()
	screen.put(world)
	Team.set_game(scene)
	screen.holder.move_child(team, -1)   # the jar above the world, the house buttons above both
	home.visible = true
	screen.holder.move_child(home, -1)
	_idle = 0.0


## The play spaces (the user, 30 Dec 2026: every world "like sandbox but with tasks that is like up for the user to
## figureout with a little guide"; docs/PLAY-SPACES.md): a world whose play space is made (scripts/play_<id>.gd, a
## level made with .new()) opens it instead of its levels. World 2 (main.tscn) picks its own (world.gd play_space).
## `play_spaces` off opens the levels, as before.
static var play_spaces := true


static func play_space_path(scene: String) -> String:
	if scene.ends_with(".gd"):   # (a world that is only a play space: the Jawi side's)
		return scene
	for w in Menu.WORLDS:
		if w["scene"] == scene:
			return "res://scripts/play_%s.gd" % w["id"]
	return ""


func _play_space(scene: String) -> Node:
	var path := play_space_path(scene)
	if not play_spaces or path == "" or not ResourceLoader.exists(path):
		return null
	return load(path).new()


func _close_picker() -> void:
	if picker != null:
		screen.holder.remove_child(picker)
		picker.queue_free()
		picker = null


func _input(event: InputEvent) -> void:
	screen.pass_on(event)   # into the stage, where the menu and worlds are


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
		if world != null or picker != null:
			show_menu()
		elif menu != null:
			show_start()


func _process(delta: float) -> void:
	if start != null:
		return
	_idle += delta
	if _idle > IDLE_TO_MENU:
		show_start()
