class_name Tile
extends Sprite2D
## One grid cell's look. The texture is art/terrain/terrain.png, a horizontal strip of SIZE x SIZE frames.

const SIZE := 32
# Strip layout: the fixed frames come first, so any number of dirt variants can be appended.
const DUG_FRAME := 0
const FIND_FRAME := 1
const FIRST_DIRT_FRAME := 2

@export var flash_duration := 0.15


func _ready() -> void:
	# Count the frames from the strip's width, so a new dirt variant only means re-exporting the PNG.
	@warning_ignore("integer_division")
	hframes = texture.get_width() / SIZE
	frame = randi_range(FIRST_DIRT_FRAME, hframes - 1)


func set_dug(has_find: bool) -> void:
	frame = FIND_FRAME if has_find else DUG_FRAME
	_flash()


# The material is Local To Scene in tile.tscn, so each tile has its own copy and only this one flashes.
func _flash() -> void:
	material.set_shader_parameter("flash_amount", 1.0)
	create_tween().tween_property(material, "shader_parameter/flash_amount", 0.0, flash_duration)
