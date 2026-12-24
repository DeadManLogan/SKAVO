class_name DigSite
extends Node2D

signal digs_left_changed(digs_left: int)
signal run_ended
signal artifact_found(artifact: Artifact, cell: Vector2i)
# Distance from the cell just dug to the closest unfound artifact, or DigGrid.NO_ARTIFACT.
signal hint_changed(distance: int)

# The side-panel layout in main.tscn assumes a 256 px grid, so this isn't exported yet.
const GRID_SIZE := Vector2i(8, 8)
const TILE_SCENE := preload("res://scenes/tile.tscn")
# Tiles are spawned row by row, so these neighbours already exist when a tile is placed:
# left, up-left, up, up-right.
const PLACED_NEIGHBOURS: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]

@export var dig_limit := 12
@export var artifacts_per_run := 10

var grid: DigGrid

var _tiles: Dictionary[Vector2i, Tile] = {}
# True while a tile's dig animation plays. The hint for the next dig only arrives at its end,
# and blocking keeps two finds from racing to open the popup.
var _digging := false

@onready var _highlight: Sprite2D = $Highlight


func _ready() -> void:
	grid = DigGrid.new(GRID_SIZE.x, GRID_SIZE.y, dig_limit)
	grid.bury(Artifact.load_all(), artifacts_per_run)
	_spawn_tiles()
	# No motion event arrives when the mouse leaves the window, so the highlight would stay on its last cell.
	get_window().mouse_exited.connect(_highlight.hide)


# _unhandled_input, not _input, so UI on top (the popup, the summary) gets mouse events first and blocks them.
func _unhandled_input(event: InputEvent) -> void:
	var button_event := event as InputEventMouseButton
	if button_event and button_event.pressed and button_event.button_index == MOUSE_BUTTON_LEFT:
		_try_dig(_event_cell(button_event))
	elif event is InputEventMouseMotion:
		_update_highlight(_event_cell(event as InputEventMouse))


func cell_to_local(cell: Vector2i) -> Vector2:
	return Vector2(cell * Tile.SIZE)


func local_to_cell(local_pos: Vector2) -> Vector2i:
	# floor, not truncation, so positions just left of or above the grid map to -1 and fail is_in_bounds.
	return Vector2i((local_pos / Tile.SIZE).floor())


# Use the event's own position, transformed into DigSite space, rather than polling the mouse separately.
func _event_cell(event: InputEventMouse) -> Vector2i:
	var local_event := make_input_local(event) as InputEventMouse
	return local_to_cell(local_event.position)


# Only on cells a click would dig right now, so it never points at a dug cell, mid-dig or after the last dig.
func _update_highlight(cell: Vector2i) -> void:
	_highlight.visible = not _digging and grid.can_dig(cell)
	if _highlight.visible:
		_highlight.position = cell_to_local(cell)


# The dig is spent at once, and its result (find, hint, run end) comes when the animation ends.
func _try_dig(cell: Vector2i) -> void:
	if _digging or not grid.dig(cell):
		return
	_digging = true
	_update_highlight(cell)
	var artifact := grid.artifact_at(cell)
	var tile := _tiles[cell]
	tile.play_dig(artifact != null)
	Sfx.play_dig()
	digs_left_changed.emit(grid.digs_left())
	await tile.dig_finished
	_digging = false
	_reveal(cell, artifact)


func _reveal(cell: Vector2i, artifact: Artifact) -> void:
	# Emitted before run_ended, so a find on the last dig is reported while the run is still on.
	if artifact:
		Sfx.play_find()
		artifact_found.emit(artifact, cell)
	else:
		# The mouse may have moved to another cell during the animation, while the highlight was hidden.
		# After a find, the popup is open, so the highlight waits for the next mouse move.
		_update_highlight(local_to_cell(get_local_mouse_position()))
	hint_changed.emit(grid.closest_unfound_distance(cell))
	if grid.digs_left() == 0:
		run_ended.emit()


func _spawn_tiles() -> void:
	var variants: Dictionary[Vector2i, int] = {}
	for y in grid.height:
		for x in grid.width:
			var cell := Vector2i(x, y)
			var tile := TILE_SCENE.instantiate() as Tile
			tile.position = cell_to_local(cell)
			add_child(tile)
			variants[cell] = _pick_dirt_variant(cell, variants, tile.dirt_variant_count())
			tile.set_dirt_variant(variants[cell])
			_tiles[cell] = tile


# No variant touches itself, diagonals included, so the same stone never sits side by side.
# Needs at least 5 variants. With fewer, it falls back to any variant.
func _pick_dirt_variant(cell: Vector2i, placed: Dictionary[Vector2i, int], count: int) -> int:
	var choices: Array[int] = []
	for variant in count:
		choices.append(variant)
	for offset in PLACED_NEIGHBOURS:
		choices.erase(placed.get(cell + offset, -1))
	if choices.is_empty():
		return randi_range(0, count - 1)
	return choices.pick_random()
