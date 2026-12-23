extends Node
## The whole game (the start scene, game.tscn): the menu first; the world the players choose; and back to the menu
## when someone holds a house button, or when nobody has touched the table for IDLE_TO_MENU seconds, so new
## visitors always start at the menu. On a PC, Escape goes back to the menu.

const IDLE_TO_MENU := 600.0   # 10 minutes (the user: "put it around like 10 min")

var menu: Menu
var world: Node
var home: HomeButton
var _idle := 0.0


func _ready() -> void:
	add_child(CrayonLayer.new())   # the soft crayon look over the menu and every world
	home = HomeButton.new()
	home.pressed.connect(func(): show_menu.call_deferred())
	add_child(home)
	show_menu()


func show_menu() -> void:
	if world != null:
		remove_child(world)
		world.queue_free()
		world = null
	if menu == null:
		menu = Menu.new()
		menu.chosen.connect(_on_chosen)
		add_child(menu)
	home.visible = false
	move_child(home, -1)   # last child: it gets touches before the level underneath
	_idle = 0.0


func _on_chosen(id: String) -> void:
	var scene := ""
	for w in Menu.WORLDS:
		if w["id"] == id:
			scene = w["scene"]
	if scene == "":
		return
	if menu != null:
		remove_child(menu)
		menu.queue_free()
		menu = null
	world = load(scene).instantiate()
	add_child(world)
	home.visible = true
	move_child(home, -1)
	_idle = 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_idle = 0.0


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE and world != null:
		show_menu()


func _process(delta: float) -> void:
	if world == null:
		return
	_idle += delta
	if _idle > IDLE_TO_MENU:
		show_menu()
