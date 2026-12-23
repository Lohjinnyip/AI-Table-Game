extends SceneTree
## Art check: draws every item kind on a card, with the crayon layer on top, so the art can be looked at in one place.
## Run from the game folder (a window opens; press Esc or close it to quit):
##   godot --path . --script res://tools/item_gallery.gd
## To save it as pictures instead:
##   godot --path . --script res://tools/item_gallery.gd --fixed-fps 30 --quit-after 30 --write-movie <folder>/g.png


class Gallery extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1080, 1080), Color("f3e9dc"))
		var kinds: Array = Items.KINDS.keys()
		for i in kinds.size():
			var p := Vector2(150 + (i % 5) * 195, 170 + (i / 5) * 260)
			draw_rect(Rect2(p - Vector2(70, 70), Vector2(140, 140)), Color("fffaf2"))
			var k: Dictionary = Items.KINDS[kinds[i]]
			Items.draw(self, {"kind": kinds[i], "colour": k["colour"], "size": k["size"]}, p, 46.0)
			draw_string(ThemeDB.fallback_font, p + Vector2(-70, 100), kinds[i], HORIZONTAL_ALIGNMENT_CENTER, 140, 18,
				Color("4a3b33"))


func _initialize() -> void:
	root.add_child(Gallery.new())
	root.add_child(CrayonLayer.new())
