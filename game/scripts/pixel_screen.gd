class_name PixelScreen
extends Node
## The pixel look (the user, 28 Dec 2026: "the ui need to be more kids frendly, hi details pixelated, and cute"; their
## picks: everything, small pixels with lots of detail, then the robot and the main characters redrawn as pixel art).
## Everything in the game (menu, picker, worlds, house buttons) is drawn into `stage`, a view one pixel per art pixel
## (640 x 640 on the table's 1280 x 1280 screen) that uses the game's own 1080 x 1080 coordinates. `view` shows it
## on the whole screen, each art pixel a square of `block` x `block` screen pixels (2 x 2 on the table), with the
## colour boost (pixel.gdshader). The characters' and pieces' pixel art (PixelArt, Stamp) is drawn on that same grid.
## Why one pixel per art pixel (29 Dec 2026): first the stage was drawn at the screen's full size and then picked
## down to art pixels, so text stayed smooth; on the table's GPU that ran at 37 fps at best (it must hold 57). Drawn
## at art size it held 57 fps with a third of the GPU spare. The user picked this, with the menu's world names kept
## smooth: those are drawn in `top`, a layer over the view at the screen's full size (menu.gd).
## Touches and keys are passed on into the stage (game.gd), so levels see them exactly as before.
## With the look off (the crayon look) there is no stage: the game is drawn straight into the window, under `holder`,
## a plain node, as before the pixel look. Drawing it into a window-size stage and copying that onto the screen cost
## a full-screen pass every frame (31 Dec 2026: the crayon look ran at 49 to 54 fps in half the worlds on the table).
## On a PC, press P to switch the pixel look off and on to compare (off: the old crayon look and vector characters):
## the game starts again at the menu in the other look.

const GAME := Vector2i(1080, 1080)   # the game's coordinates (project.godot's viewport size)
const ART_PX := 640                  # art pixels across the table: 1280 / 2 (the user: small pixels)
const SHADER := preload("res://shaders/pixel.gdshader")

## Off (the user, 30 Dec 2026: "switch off the pixel texture and revert back to the soft crayon texture ... do not
## delete any assets"): the soft crayon look. The pixel art and its code stay, so it can come back by setting this true.
static var on := false               # the pixel look (false: the crayon look, vector characters)

## Every touch and drag, before anything in the game can mark it handled (the house buttons, the player picker and
## the gear buttons do): game.gd counts the time with no touches from this. With the look off the game is in the
## window itself, where a handled touch would never reach game.gd's own _input.
signal touched

static var top: Node2D               # over the view, at the screen's full size, in game coordinates (smooth words)

var holder: Node                     # where everything the game shows lives: the stage, or with the look off a plain
                                     # node, so it is drawn straight into the window
var stage: SubViewport               # the pixel look only: the game, one pixel per art pixel
var view: TextureRect                # the pixel look only: the stage in square art pixels, colours boosted (pixel.gdshader)
var crayon: CrayonLayer


func _ready() -> void:
	if on:
		_make_stage()
		holder = stage
	else:
		holder = Node.new()
		holder.name = "Game"
		add_child(holder)
	top = Node2D.new()
	add_child(top)
	crayon = CrayonLayer.new()   # the old soft crayon look, only with the pixel look off
	holder.add_child(crayon)
	var watch := _Watch.new()   # last child: it sees each touch first (see `touched`)
	watch.screen = self
	add_child(watch)
	get_window().size_changed.connect(_fit)
	_fit()


class _Watch:
	extends Node
	var screen: PixelScreen

	func _input(event: InputEvent) -> void:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			screen.touched.emit()


func _make_stage() -> void:
	stage = SubViewport.new()
	stage.disable_3d = true
	stage.size_2d_override = GAME
	stage.size_2d_override_stretch = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	view = TextureRect.new()
	view.texture = stage.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.size = Vector2(GAME)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # pixel.gdshader keeps the pixels square
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	view.material = mat
	add_child(view)


func _exit_tree() -> void:
	if top != null and top.get_parent() == self:
		top = null


## The stage is one pixel per art pixel (640 across on the table); the crayon look only with the look off.
## `force`: a screen size to use instead of the window's (shots at the table's size).
func _fit(force := Vector2i.ZERO) -> void:
	PixelArt.set_block(1.0)   # one pixel is one art pixel (in the stage; unused with the look off)
	crayon.visible = not on
	if stage == null:
		return   # the look off: the window shows the game as it is
	var w := force if force != Vector2i.ZERO else get_window().size
	w = Vector2i(maxi(w.x, 1), maxi(w.y, 1))
	var block := maxf(minf(w.x, w.y) / float(ART_PX), 1.0)   # screen pixels per art pixel (2 on the table)
	# Square, like the game shown in the window (the window's spare width or height is bars): a 1304 x 1280 PC
	# window would otherwise give 652 x 640, art pixels a little wider than tall.
	var side := ceili(minf(w.x, w.y) / block)
	stage.size = Vector2i(side, side)
	(view.material as ShaderMaterial).set_shader_parameter("block", block)
	(view.material as ShaderMaterial).set_shader_parameter("on", 1.0)


## Puts `n` where the game is shown (everything the game shows goes there).
func put(n: Node) -> void:
	holder.add_child(n)


## Passes a touch, drag, mouse or key event on into the stage, in the game's coordinates (as the root got it). With
## the look off the game is in the window itself, so it gets them already.
func pass_on(event: InputEvent) -> void:
	if stage != null:
		stage.push_input(event, true)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_P:
		on = not on
		Stamp.clear()   # pictures are made differently in each look
		get_tree().reload_current_scene.call_deferred()   # the game starts again, made for the other look
