extends Node
## The whole game (the start scene, game.tscn): the menu first; then, when a world is chosen, the player picker
## (how many kids, 1 to 4, and where they stand: docs/PLAYERS-PLAN.md); then the world. Back to the menu when someone
## holds a house button, or when nobody has touched the table for IDLE_TO_MENU seconds, so new visitors always start
## at the menu. On a PC, Escape goes back to the menu.

const IDLE_TO_MENU := 600.0   # 10 minutes (the user: "put it around like 10 min")

var menu: Menu
var world: Node
var picker: PlayerPicker
var home: HomeButton
var _idle := 0.0


func _ready() -> void:
	add_child(CrayonLayer.new())   # the soft crayon look over the menu and every world
	home = HomeButton.new()
	home.pressed.connect(func(): show_menu.call_deferred())
	add_child(home)
	show_menu()


func show_menu() -> void:
	Players.reset()   # one player at the bottom until the next pick
	_close_picker()
	if world != null:
		remove_child(world)
		world.queue_free()
		world = null
	if menu != null:   # back from the picker: a fresh menu (the old one is still waiting on the world it chose)
		remove_child(menu)
		menu.queue_free()
		menu = null
	if menu == null:
		menu = Menu.new()
		menu.chosen.connect(_on_chosen)
		add_child(menu)
	home.visible = false
	move_child(home, -1)   # last child: it gets touches before the level underneath
	_idle = 0.0


## A world was chosen on the menu: ask how many players first (the picker sits on top of the menu).
func _on_chosen(id: String) -> void:
	var scene := ""
	for w in Menu.WORLDS:
		if w["id"] == id:
			scene = w["scene"]
	if scene == "" or picker != null:
		return
	picker = PlayerPicker.new()
	picker.picked.connect(func(n: int, a: float): _open.call_deferred(scene, n, a))
	add_child(picker)
	home.visible = true   # the house button takes the kids back to the menu from the picker too
	move_child(home, -1)
	_idle = 0.0


## The players are picked: turn the game so seat 1 faces the kid who tapped, and open the world.
func _open(scene: String, n: int, tap_angle: float) -> void:
	Players.setup(n, tap_angle)
	BeltLevel.shared_turn = Players.turn
	_close_picker()
	if menu != null:
		remove_child(menu)
		menu.queue_free()
		menu = null
	world = load(scene).instantiate()
	add_child(world)
	home.visible = true
	move_child(home, -1)
	_idle = 0.0


func _close_picker() -> void:
	if picker != null:
		remove_child(picker)
		picker.queue_free()
		picker = null


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_idle = 0.0


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE and (world != null or picker != null):
		show_menu()


func _process(delta: float) -> void:
	if world == null and picker == null:
		return
	_idle += delta
	if _idle > IDLE_TO_MENU:
		show_menu()
