class_name Tile
extends Sprite2D
## One grid cell's look. The texture is art/terrain/terrain.png, a horizontal strip of SIZE x SIZE frames.

signal dig_finished

const SIZE := 32
# Strip layout: the fixed frames come first, so any number of dirt variants can be appended.
const DUG_FRAME := 0
const FIND_FRAME := 1
const FIRST_DIRT_FRAME := 2

# Soil-clearing frames played before the dug or find frame. Timed to the dig sound (0.44 s).
@export var dig_strip: Texture2D
@export var dig_duration := 0.44

var _terrain: Texture2D


func _ready() -> void:
	_terrain = texture
	hframes = _frame_count(_terrain)


func dirt_variant_count() -> int:
	return _frame_count(texture) - FIRST_DIRT_FRAME


# Call after the tile is in the tree: _ready() sets hframes, and frame can't exceed it.
func set_dirt_variant(variant: int) -> void:
	frame = FIRST_DIRT_FRAME + variant


# Plays the dig strip, then shows the dug or find frame, so a find is only revealed at the end.
# Emits dig_finished at that moment.
func play_dig(has_find: bool) -> void:
	_show_strip(dig_strip)
	var tween := create_tween()
	tween.tween_method(_show_dig_frame, 0.0, float(hframes), dig_duration)
	tween.tween_callback(_finish_dig.bind(has_find))


# Each frame of the strip gets an equal share of dig_duration.
func _show_dig_frame(progress: float) -> void:
	frame = mini(int(progress), hframes - 1)


func _finish_dig(has_find: bool) -> void:
	_show_strip(_terrain)
	frame = FIND_FRAME if has_find else DUG_FRAME
	dig_finished.emit()


func _show_strip(strip: Texture2D) -> void:
	# Frame 0 exists in every strip. Without this, a frame past the new strip's end is out of range.
	frame = 0
	texture = strip
	hframes = _frame_count(strip)


# Counted from the strip's width, so new frames only mean re-exporting the PNG.
func _frame_count(strip: Texture2D) -> int:
	@warning_ignore("integer_division")
	return strip.get_width() / SIZE
