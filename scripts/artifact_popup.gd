class_name ArtifactPopup
extends ColorRect
## Full-screen backdrop that blurs the game behind it and, with Mouse Filter = Stop,
## swallows clicks so nothing underneath can be dug while the artifact window is open.

signal closed

@onready var _sprite: TextureRect = %Sprite
@onready var _sprite_placeholder: ColorRect = %SpritePlaceholder
@onready var _name_label: Label = %NameLabel
@onready var _era_label: Label = %EraLabel
@onready var _blurb_label: Label = %BlurbLabel
@onready var _new_label: Label = %NewLabel


func _ready() -> void:
	# Resizing the window can change the integer scale, even while the popup is open.
	get_viewport().size_changed.connect(_update_blur_scale)
	_update_blur_scale()


func show_artifact(artifact: Artifact, is_new: bool) -> void:
	_sprite.texture = artifact.sprite
	# Fallback for an artifact whose sprite hasn't been assigned yet.
	_sprite_placeholder.visible = artifact.sprite == null
	_name_label.text = artifact.name
	_era_label.text = artifact.era
	_blurb_label.text = artifact.blurb
	_new_label.visible = is_new
	show()


func _on_close_button_pressed() -> void:
	Sfx.play_click()
	hide()
	closed.emit()


# The blur samples in screen pixels. In canvas_items stretch mode one game pixel covers several
# screen pixels, so without this the blur would get narrower as the window grows.
func _update_blur_scale() -> void:
	var game_pixel_scale := get_viewport().get_final_transform().get_scale().x
	(material as ShaderMaterial).set_shader_parameter("game_pixel_scale", game_pixel_scale)
