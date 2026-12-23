extends Node
## The game's sound effects, registered as the Sfx autoload (no class_name: it would clash with that name).
## An autoload, not part of main.tscn, so a sound started just before reload_current_scene() keeps playing.
## Volume, pitch variation and polyphony are set on the players in sfx.tscn.

# Index 0 is always Master. Muting it silences everything, music included if it's ever added.
const MASTER_BUS := 0

@onready var _dig: AudioStreamPlayer = $Dig	
@onready var _find: AudioStreamPlayer = $Find
@onready var _run_end: AudioStreamPlayer = $RunEnd
@onready var _click: AudioStreamPlayer = $Click


func play_dig() -> void:
	_dig.play()


func play_find() -> void:
	_find.play()


func play_run_end() -> void:
	_run_end.play()


func play_click() -> void:
	_click.play()


# The mute state lives in AudioServer, which is global, so it survives the scene reload on Dig again.
func is_muted() -> bool:
	return AudioServer.is_bus_mute(MASTER_BUS)


func set_muted(muted: bool) -> void:
	AudioServer.set_bus_mute(MASTER_BUS, muted)
