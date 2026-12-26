extends Control
## The title screen: the game's name, how to play, and the way into a run or the collection.

# A path, not a preload: main.tscn leads back here, and two scenes that preload each other can fail to load.
const DIG_SCENE_PATH := "res://scenes/main.tscn"
const COLLECTION_SCENE := preload("res://scenes/collection_screen.tscn")


func _ready() -> void:
	# Integer scaling can't go below 1x, so a window smaller than the viewport crops the game
	# and clicks stop lining up with what's drawn. content_scale_size is the 640x360 viewport size.
	# Set once here, in the first scene: it belongs to the window, so it stays after a scene change.
	get_window().min_size = get_window().content_scale_size


func _on_play_button_pressed() -> void:
	# Sfx is an autoload, so the click keeps playing through the scene change.
	Sfx.play_click()
	get_tree().change_scene_to_file(DIG_SCENE_PATH)


# The screen covers the menu and frees itself on Close.
func _on_collection_button_pressed() -> void:
	Sfx.play_click()
	add_child(COLLECTION_SCENE.instantiate())
