class_name RunSummary
extends ColorRect
## Full-screen blurred backdrop with the run's results. Like ArtifactPopup, Mouse Filter = Stop
## keeps clicks from reaching the dig site while it's open.

# Passed on from the buttons, so Main can react without reaching into this scene's children.
signal dig_again_pressed
signal collection_pressed
signal menu_pressed

const SPRITE_SIZE := Vector2(64, 64)

@onready var _count_label: Label = %CountLabel
@onready var _finds: HFlowContainer = %Finds


func _ready() -> void:
	# Resizing the window can change the integer scale, even while the summary is open.
	get_viewport().size_changed.connect(_update_blur_scale)
	_update_blur_scale()


func show_summary(found: Array[Artifact], buried_count: int) -> void:
	_count_label.text = _count_text(found.size(), buried_count)
	_clear_finds()
	for artifact in found:
		_finds.add_child(_make_find_icon(artifact))
	_finds.visible = not found.is_empty()
	show()
	Sfx.play_run_end()


func _on_dig_again_button_pressed() -> void:
	# Sfx is an autoload, so the click keeps playing through Main's scene reload.
	Sfx.play_click()
	dig_again_pressed.emit()


func _on_collection_button_pressed() -> void:
	Sfx.play_click()
	collection_pressed.emit()


func _on_menu_button_pressed() -> void:
	Sfx.play_click()
	menu_pressed.emit()


func _count_text(found_count: int, buried_count: int) -> String:
	if found_count == 0:
		return "Nothing found this time."
	var unit := "artifact" if buried_count == 1 else "artifacts"
	return "You found %d of %d %s" % [found_count, buried_count, unit]


# Removes the preview icons saved in the scene (and, later, a previous run's finds).
func _clear_finds() -> void:
	for child in _finds.get_children():
		# remove_child first, so the old icons don't take part in this frame's layout.
		_finds.remove_child(child)
		child.queue_free()


func _make_find_icon(artifact: Artifact) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = artifact.sprite
	icon.custom_minimum_size = SPRITE_SIZE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.tooltip_text = artifact.name
	return icon


# Same as ArtifactPopup: the blur samples in screen pixels, so it's scaled by the stretch factor.
func _update_blur_scale() -> void:
	var game_pixel_scale := get_viewport().get_final_transform().get_scale().x
	(material as ShaderMaterial).set_shader_parameter("game_pixel_scale", game_pixel_scale)
