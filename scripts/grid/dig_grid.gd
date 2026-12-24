class_name DigGrid
extends RefCounted

# Returned by closest_unfound_distance() when every buried artifact has been dug up.
const NO_ARTIFACT := -1

var width: int
var height: int
var dig_limit: int

# Used as a set: a cell is dug if it's a key. Undug cells aren't stored.
var _dug: Dictionary[Vector2i, bool] = {}
# Per-run burial: cell -> artifact. The same Artifact can be buried in several cells.
var _buried: Dictionary[Vector2i, Artifact] = {}


func _init(p_width: int, p_height: int, p_dig_limit: int) -> void:
	width = p_width
	height = p_height
	dig_limit = p_dig_limit


func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < width and cell.y >= 0 and cell.y < height


func is_dug(cell: Vector2i) -> bool:
	return _dug.has(cell)


# Every dug cell used one dig, so the count comes from _dug instead of a separate counter.
func digs_left() -> int:
	return dig_limit - _dug.size()


func can_dig(cell: Vector2i) -> bool:
	return digs_left() > 0 and is_in_bounds(cell) and not is_dug(cell)


# Returns false when nothing was dug, so the caller only reacts to real digs.
func dig(cell: Vector2i) -> bool:
	if not can_dig(cell):
		return false
	_dug[cell] = true
	return true


func artifact_at(cell: Vector2i) -> Artifact:
	return _buried.get(cell)


func buried_count() -> int:
	return _buried.size()


# One entry per find, in dig order (Dictionary keeps insertion order), so duplicates appear twice.
func found_artifacts() -> Array[Artifact]:
	var found: Array[Artifact] = []
	for cell in _dug:
		var artifact := artifact_at(cell)
		if artifact:
			found.append(artifact)
	return found


# Chebyshev distance (diagonals count as 1), so distance N is the square ring N cells out.
# Unfound artifacts are buried cells that aren't dug, so no separate found set is needed.
func closest_unfound_distance(from: Vector2i) -> int:
	var closest := NO_ARTIFACT
	for cell in _buried:
		if is_dug(cell):
			continue
		var distance := _chebyshev_distance(from, cell)
		if closest == NO_ARTIFACT or distance < closest:
			closest = distance
	return closest


# Buries `count` artifacts in distinct random undug cells. Each one is an independent
# random pick from `artifacts`, so duplicates are allowed.
func bury(artifacts: Array[Artifact], count: int) -> void:
	if artifacts.is_empty():
		push_warning("No artifacts to bury.")
		return
	var cells := _undug_cells()
	if count > cells.size():
		push_warning("Asked to bury %d artifacts but only %d cells are free." % [count, cells.size()])
	cells.shuffle()
	for i in mini(count, cells.size()):
		var artifact: Artifact = artifacts.pick_random()
		_buried[cells[i]] = artifact


func _chebyshev_distance(a: Vector2i, b: Vector2i) -> int:
	var delta := (a - b).abs()
	return maxi(delta.x, delta.y)


func _undug_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in height:
		for x in width:
			var cell := Vector2i(x, y)
			if not is_dug(cell):
				cells.append(cell)
	return cells
