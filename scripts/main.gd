extends Node2D

# A path, not a preload: the menu leads here, and two scenes that preload each other can fail to load.
const MENU_SCENE_PATH := "res://scenes/title_menu.tscn"
const COLLECTION_SCENE := preload("res://scenes/collection_screen.tscn")

@onready var _dig_site: DigSite = $DigSite
@onready var _digs_label: Label = %DigsLabel
@onready var _run_over_label: Label = %RunOverLabel
@onready var _hint_label: Label = %HintLabel
@onready var _mute_button: Button = $MuteButton
@onready var _artifact_popup: ArtifactPopup = $PopupLayer/ArtifactPopup
@onready var _run_summary: RunSummary = $PopupLayer/RunSummary


func _ready() -> void:
	# Children are ready before their parent, so DigSite's grid already exists here.
	_show_digs_left(_dig_site.grid.digs_left())
	# After Dig again, the button is new but the mute state isn't. No signal, so no click on load.
	_mute_button.set_pressed_no_signal(Sfx.is_muted())
	_show_mute_state(Sfx.is_muted())


func _on_dig_site_digs_left_changed(digs_left: int) -> void:
	_show_digs_left(digs_left)


func _on_dig_site_run_ended() -> void:
	_run_over_label.show()
	# A find on the last dig opens the popup just before run_ended, so wait until the player
	# has read it instead of stacking the summary on top.
	if _artifact_popup.visible:
		await _artifact_popup.closed
	var grid := _dig_site.grid
	_run_summary.show_summary(grid.found_artifacts(), grid.buried_count())


# Rebuilding the scene runs every _ready() again (new grid and burial, fresh tiles and labels),
# so there's no per-node reset code to keep in sync as the run gains state.
func _on_run_summary_dig_again_pressed() -> void:
	get_tree().reload_current_scene()


# The screen covers the summary and frees itself on Close, which uncovers the summary again.
func _on_run_summary_collection_pressed() -> void:
	add_child(COLLECTION_SCENE.instantiate())


func _on_run_summary_menu_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE_PATH)


func _on_dig_site_artifact_found(artifact: Artifact, _cell: Vector2i) -> void:
	SaveGame.record_find(artifact)
	# Already counted above, so the first find ever has a count of 1.
	var is_new: bool = SaveGame.times_found(artifact) == 1
	_artifact_popup.show_artifact(artifact, is_new)


func _on_dig_site_hint_changed(distance: int) -> void:
	_hint_label.text = _hint_text(distance)


# Pressed means muted.
func _on_mute_button_toggled(toggled_on: bool) -> void:
	# Click before muting, so unmuting is confirmed by sound. Muting cuts its own click off at once.
	Sfx.play_click()
	Sfx.set_muted(toggled_on)
	SaveGame.save_muted(toggled_on)
	_show_mute_state(toggled_on)


func _show_mute_state(muted: bool) -> void:
	_mute_button.text = "Sound: Off" if muted else "Sound: On"


func _show_digs_left(digs_left: int) -> void:
	_digs_label.text = "Digs left: %d" % digs_left


func _hint_text(distance: int) -> String:
	if distance == DigGrid.NO_ARTIFACT:
		return "Nothing left to find"
	var unit := "tile" if distance == 1 else "tiles"
	return "Nearest artifact: %d %s away" % [distance, unit]
