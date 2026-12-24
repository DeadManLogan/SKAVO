extends Node
## The game's mouse cursors, registered as the GameCursor autoload (no class_name: it would clash with that name).
## An autoload, so the cursor keeps following the window size in every scene.

const DEFAULT_CURSOR := preload("res://art/ui/cursor_default.png")
# The pixel that clicks, in unscaled art pixels: the tip of the trowel's blade.
const DEFAULT_HOTSPOT := Vector2.ZERO
# Shown over any Control whose Default Cursor Shape is Pointing Hand.
const POINTER_CURSOR := preload("res://art/ui/cursor_pointer.png")
# The tip of the glove's index finger.
const POINTER_HOTSPOT := Vector2(6, 0)


func _ready() -> void:
	get_window().size_changed.connect(_update_cursors)
	_update_cursors()


# The OS draws the cursor at its image's own size, outside the game's stretch scaling,
# so the image is enlarged here to keep its pixels the same size as the rest of the art.
func _update_cursors() -> void:
	var game_pixel_scale := maxi(1, roundi(get_window().get_final_transform().get_scale().x))
	_set_cursor(Input.CURSOR_ARROW, DEFAULT_CURSOR, DEFAULT_HOTSPOT, game_pixel_scale)
	_set_cursor(Input.CURSOR_POINTING_HAND, POINTER_CURSOR, POINTER_HOTSPOT, game_pixel_scale)


func _set_cursor(shape: Input.CursorShape, texture: Texture2D, hotspot: Vector2, pixel_scale: int) -> void:
	var image := texture.get_image()
	image.resize(image.get_width() * pixel_scale, image.get_height() * pixel_scale, Image.INTERPOLATE_NEAREST)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(image), shape, hotspot * pixel_scale)
