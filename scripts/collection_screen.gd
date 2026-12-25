class_name CollectionScreen
extends CanvasLayer
## Every artifact in the game, found or not. Made fresh each time it's opened and freed on Close,
## so _ready() always shows the current finds.

const ENTRY_SCENE := preload("res://scenes/collection_entry.tscn")

@onready var _found_label: Label = %FoundLabel
@onready var _entries: GridContainer = %Entries
@onready var _artifact_popup: ArtifactPopup = $ArtifactPopup


func _ready() -> void:
	var artifacts := Artifact.load_all()
	var found_count := 0
	for artifact in artifacts:
		var times_found: int = SaveGame.times_found(artifact)
		if times_found > 0:
			found_count += 1
		_add_entry(artifact, times_found)
	_found_label.text = "Found %d of %d" % [found_count, artifacts.size()]


func _on_close_button_pressed() -> void:
	Sfx.play_click()
	queue_free()


func _on_entry_pressed(artifact: Artifact) -> void:
	Sfx.play_click()
	_artifact_popup.show_artifact(artifact, false)


func _add_entry(artifact: Artifact, times_found: int) -> void:
	var entry := ENTRY_SCENE.instantiate() as CollectionEntry
	_entries.add_child(entry)
	entry.show_artifact(artifact, times_found)
	# Connected in code because entries only exist at runtime. bind() adds the artifact to the call,
	# since pressed itself doesn't say which entry was clicked.
	entry.pressed.connect(_on_entry_pressed.bind(artifact))
