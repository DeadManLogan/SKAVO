class_name CollectionEntry
extends TextureButton
## One artifact in the collection grid: its sprite and how often it was found, or a silhouette until then.

# modulate multiplies, so black hides every detail and leaves only the sprite's shape.
const SILHOUETTE_COLOR := Color.BLACK

@onready var _count_label: Label = %CountLabel


# Call after add_child(): the label isn't available before that.
func show_artifact(artifact: Artifact, times_found: int) -> void:
	var is_found := times_found > 0
	texture_normal = artifact.sprite
	# self_modulate, not modulate, so the tint doesn't reach the label.
	self_modulate = Color.WHITE if is_found else SILHOUETTE_COLOR
	tooltip_text = artifact.name if is_found else ""
	disabled = not is_found
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_found else Control.CURSOR_ARROW
	_count_label.text = "×%d" % times_found
	_count_label.visible = times_found > 1
