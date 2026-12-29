class_name PixelScreen
extends Node
## The pixel look (the user, 28 Dec 2026: "the ui need to be more kids frendly, hi details pixelated, and cute"; their
## picks: everything, small pixels with lots of detail, then the robot and the main characters redrawn as pixel art).
## Everything in the game (menu, picker, worlds, house buttons) is drawn into `stage`, a view the window's size that
## uses the game's own 1080 x 1080 coordinates. `view` shows it on the whole screen in square art pixels, ART_PX
## across (2 x 2 screen pixels on the table), each one the drawn pixel at its corner, never a blend (pixel.gdshader).
## The characters' pixel art (PixelArt) is drawn on the same grid, so everything has the same pixel size.
## (First the stage itself was drawn 640 across and doubled: edges and text came out blurry. The user: "rest of the
## assets also pixel as well but try to be the same pixel value as the character and dont look blurry".)
## Touches and keys are passed on into the stage (game.gd), so levels see them exactly as before.
## On a PC, press P to switch the pixel look off and on to compare (off: the old crayon look and vector characters).

const GAME := Vector2i(1080, 1080)   # the game's coordinates (project.godot's viewport size)
const ART_PX := 640                  # art pixels across the table: 1280 / 2 (the user: small pixels)
const SHADER := preload("res://shaders/pixel.gdshader")
const PICK := preload("res://shaders/pixel_pick.gdshader")

static var on := true                # the pixel look (false: the crayon look, vector characters)

var stage: SubViewport               # the game, drawn at full size
var art: SubViewport                 # one pixel per art pixel: its colour and whether it holds fine detail
var pick: TextureRect                # draws the stage into `art` (pixel_pick.gdshader)
var view: TextureRect                # the screen: the stage in art pixels, fine detail at full size (pixel.gdshader)
var crayon: CrayonLayer


func _ready() -> void:
	# The stage sits inside `art`, so each frame it is drawn first and `art` then reads that same frame.
	art = SubViewport.new()
	art.disable_3d = true
	art.transparent_bg = true   # its alpha is the fine-detail mark
	add_child(art)
	stage = SubViewport.new()
	stage.disable_3d = true
	stage.size_2d_override = GAME
	stage.size_2d_override_stretch = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	art.add_child(stage)
	pick = TextureRect.new()
	pick.texture = stage.get_texture()
	pick.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pick.stretch_mode = TextureRect.STRETCH_SCALE
	pick.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pm := ShaderMaterial.new()
	pm.shader = PICK
	pm.set_shader_parameter("stage_smooth", stage.get_texture())
	pick.material = pm
	art.add_child(pick)
	view = TextureRect.new()
	view.texture = stage.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.size = Vector2(GAME)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("art", art.get_texture())
	mat.set_shader_parameter("art_smooth", art.get_texture())
	view.material = mat
	add_child(view)
	crayon = CrayonLayer.new()   # the old soft crayon look, only with the pixel look off
	stage.add_child(crayon)
	get_window().size_changed.connect(_fit)
	_fit()


## The stage is the window's own size; `art` is one pixel per art pixel (640 across on the table); the crayon look
## only with the pixel look off. `force`: a screen size to use instead of the window's (shots at the table's size).
func _fit(force := Vector2i.ZERO) -> void:
	var w := force if force != Vector2i.ZERO else get_window().size
	stage.size = Vector2i(maxi(w.x, 1), maxi(w.y, 1))
	var block := maxf(minf(w.x, w.y) / float(ART_PX), 1.0)   # screen pixels per art pixel (2 on the table)
	art.size = Vector2i(ceili(stage.size.x / block), ceili(stage.size.y / block))
	art.render_target_update_mode = SubViewport.UPDATE_ALWAYS   # also with the look off: the stage is inside it
	pick.size = Vector2(art.size)
	PixelArt.set_block(block)
	crayon.visible = not on
	(pick.material as ShaderMaterial).set_shader_parameter("block", block)
	(view.material as ShaderMaterial).set_shader_parameter("block", block)
	(view.material as ShaderMaterial).set_shader_parameter("on", 1.0 if on else 0.0)


## Puts `n` into the stage (everything the game shows goes there).
func put(n: Node) -> void:
	stage.add_child(n)


## Passes a touch, drag, mouse or key event on into the stage, in the game's coordinates (as the root got it).
func pass_on(event: InputEvent) -> void:
	stage.push_input(event, true)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_P:
		on = not on
		_fit()
		Stamp.clear()   # pictures are made differently in each look
