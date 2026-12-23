class_name CrayonLayer
extends CanvasLayer
## Puts the soft crayon look (shaders/crayon.gdshader) over everything drawn below it.
## It only changes how things look: touches pass straight through it.
## On a PC, press C to switch it off and on to compare.

const SHADER := preload("res://shaders/crayon.gdshader")

var _rect: ColorRect


func _ready() -> void:
	layer = 100
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	_rect.material = mat
	add_child(_rect)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_C:
		_rect.visible = not _rect.visible
