extends Node
## The player's saved progress, registered as the SaveGame autoload (no class_name: it would clash with that name).
## An autoload, so it outlives the scene reload on Dig again and every scene can read it.

const SAVE_PATH := "user://save.cfg"
# One key per artifact found at least once, holding how many times it was found.
const FINDS_SECTION := "finds"
const AUDIO_SECTION := "audio"
const MUTED_KEY := "muted"

var _config := ConfigFile.new()


func _ready() -> void:
	var error := _config.load(SAVE_PATH)
	# No file yet just means a first launch.
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Couldn't load %s: %s" % [SAVE_PATH, error_string(error)])
	# Pushed to Sfx from here, so it doesn't matter which of the two autoloads is ready first.
	Sfx.set_muted(_config.get_value(AUDIO_SECTION, MUTED_KEY, false))


# Written right away, not on quit: a browser tab can close without the game getting a chance to save.
func record_find(artifact: Artifact) -> void:
	_config.set_value(FINDS_SECTION, _artifact_key(artifact), times_found(artifact) + 1)
	_save()


func times_found(artifact: Artifact) -> int:
	return _config.get_value(FINDS_SECTION, _artifact_key(artifact), 0)


func save_muted(muted: bool) -> void:
	_config.set_value(AUDIO_SECTION, MUTED_KEY, muted)
	_save()


func _save() -> void:
	var error := _config.save(SAVE_PATH)
	if error != OK:
		push_warning("Couldn't save %s: %s" % [SAVE_PATH, error_string(error)])


# The .tres file name without its extension, for example "oil_lamp".
# Renaming an artifact's file makes players lose their finds of it.
func _artifact_key(artifact: Artifact) -> String:
	return artifact.resource_path.get_file().get_basename()
