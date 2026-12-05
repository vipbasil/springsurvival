extends Control

## The outside map on the programming bench. Shows the shelter and the sites
## already discovered, and replays the tape being punched: a dry-run drone
## walks it from the shelter in a loop, over a faint line of the whole path.
## Nothing here changes the world.

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")

const STEP_SECONDS := 0.3
const END_PAUSE_SECONDS := 1.2

const PANEL_BORDER := Color(0.47, 0.40, 0.24)
const STEEL_DARK := Color(0.10, 0.10, 0.11)
const TAPE := Color(0.84, 0.78, 0.60)
const TAPE_SHADE := Color(0.68, 0.61, 0.42)
const TAPE_HOLE := Color(0.20, 0.18, 0.13)
const PATH_COLOR := Color(0.13, 0.27, 0.55, 0.45)
const WALKED_COLOR := Color(0.13, 0.27, 0.55, 0.95)
const DRONE_COLOR := Color(0.84, 0.43, 0.05)
const HOME_INK := Color(0.13, 0.27, 0.55, 0.88)
const OUT_INK := Color(0.70, 0.11, 0.09, 0.88)

var _steps: Array = []
var _end := "empty"
var _step_index := 0
var _timer := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_rows([])

## Re-run the dry run for these tape rows and restart the replay.
func set_rows(rows: Array) -> void:
	var result := GameState.simulate_tape_rows(rows)
	_steps = Array(result.get("steps", []))
	_end = str(result.get("end", "empty"))
	_step_index = 0
	_timer = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if _steps.size() <= 1:
		return
	_timer += delta
	var last := _steps.size() - 1
	var wait := END_PAUSE_SECONDS if _step_index >= last else STEP_SECONDS
	if _timer < wait:
		return
	_timer = 0.0
	_step_index = 0 if _step_index >= last else _step_index + 1
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, Color(0.32, 0.28, 0.22))
	draw_rect(rect.grow(-6.0), TAPE)
	draw_rect(rect.grow(-6.0), PANEL_BORDER, false, 2.0)
	var grid_size: Vector2 = GameState.grid_size
	var inner := rect.grow(-16.0)
	var cell := minf(inner.size.x / grid_size.x, inner.size.y / grid_size.y)
	var origin := inner.position + (inner.size - grid_size * cell) * 0.5
	for y in range(int(grid_size.y)):
		for x in range(int(grid_size.x)):
			var center := _cell_center(origin, cell, Vector2(x, y))
			draw_circle(center, cell * 0.10, Color(0.64, 0.58, 0.40, 0.45))
			draw_circle(center, cell * 0.05, TAPE_HOLE)
	_draw_sites(origin, cell)
	_draw_shelter(origin, cell)
	if _steps.is_empty():
		return
	var path: Array = []
	for step in _steps:
		var position := Vector2(Dictionary(step).get("position", Vector2.ZERO))
		if path.is_empty() or path[-1] != position:
			path.append(position)
	_draw_path(origin, cell, path, PATH_COLOR, 2.0)
	var walked: Array = []
	for index in range(mini(_step_index, _steps.size() - 1) + 1):
		var position := Vector2(Dictionary(_steps[index]).get("position", Vector2.ZERO))
		if walked.is_empty() or walked[-1] != position:
			walked.append(position)
	_draw_path(origin, cell, walked, WALKED_COLOR, 3.0)
	var step: Dictionary = _steps[mini(_step_index, _steps.size() - 1)]
	var drone_center := _cell_center(origin, cell, Vector2(step.get("position", Vector2.ZERO)))
	draw_circle(drone_center, cell * 0.26, STEEL_DARK)
	draw_circle(drone_center, cell * 0.20, DRONE_COLOR)
	draw_line(drone_center, drone_center + _facing_vector(str(step.get("facing", "north"))) * cell * 0.36, STEEL_DARK, 3.0)
	var op := str(step.get("op", ""))
	if not op.is_empty():
		var font := ThemeDB.fallback_font
		draw_string(font, drone_center + Vector2(-cell, -cell * 0.38), op, HORIZONTAL_ALIGNMENT_CENTER, cell * 2.0, 13, STEEL_DARK)
	if _end != "empty" and _step_index >= _steps.size() - 1:
		_draw_end_stamp(rect)

func _cell_center(origin: Vector2, cell: float, position: Vector2) -> Vector2:
	return origin + (position + Vector2.ONE * 0.5) * cell

func _draw_path(origin: Vector2, cell: float, path: Array, color: Color, width: float) -> void:
	for index in range(path.size()):
		var center := _cell_center(origin, cell, Vector2(path[index]))
		draw_circle(center, width + 1.5, color)
		if index > 0:
			draw_line(_cell_center(origin, cell, Vector2(path[index - 1])), center, color, width)

func _draw_shelter(origin: Vector2, cell: float) -> void:
	var center := _cell_center(origin, cell, GameState.get_shelter_position())
	var half := Vector2(cell * 0.30, cell * 0.24)
	draw_rect(Rect2(center - half, half * 2.0), STEEL_DARK)
	draw_rect(Rect2(center - half, half * 2.0).grow(-2.0), TAPE_SHADE)
	draw_line(center + Vector2(0.0, -half.y - 4.0), center + Vector2(0.0, half.y + 4.0), PANEL_BORDER, 1.5)

## Each discovered place, drawn with its location card's icon.
func _draw_sites(origin: Vector2, cell: float) -> void:
	for object_entry in GameState.get_discovered_outside_objects():
		var entry: Dictionary = object_entry
		var center := _cell_center(origin, cell, Vector2(entry.get("position", Vector2.ZERO)))
		var texture := WorkshopArtData.get_location_texture(str(entry.get("type", "")))
		if texture == null:
			draw_circle(center, cell * 0.16, TAPE_SHADE)
			draw_circle(center, cell * 0.07, TAPE_HOLE)
			continue
		var tile := Rect2(center - Vector2.ONE * cell * 0.47, Vector2.ONE * cell * 0.94)
		draw_rect(tile, Color(0.96, 0.91, 0.79))
		draw_rect(tile, TAPE_SHADE, false, 1.0)
		var icon_box := tile.grow(-2.0)
		var texture_size := texture.get_size()
		var scale := minf(icon_box.size.x / texture_size.x, icon_box.size.y / texture_size.y)
		var icon_size := texture_size * scale
		draw_texture_rect(texture, Rect2(icon_box.get_center() - icon_size * 0.5, icon_size), false)
		if bool(entry.get("depleted", false)):
			WorkshopArtData.draw_depleted_mark(self, tile)

## Rubber stamp at the end of each replay: did the drone come home?
func _draw_end_stamp(rect: Rect2) -> void:
	var home := _end == "home"
	var ink := HOME_INK if home else OUT_INK
	var text := "RETURNS HOME" if home else "STRANDED"
	var center := rect.get_center() + Vector2(0.0, rect.size.y * 0.30)
	draw_set_transform(center, deg_to_rad(-6.0), Vector2.ONE)
	var box := Rect2(Vector2(-110.0, -22.0), Vector2(220.0, 44.0))
	draw_rect(box, Color(0.95, 0.91, 0.82, 0.90))
	draw_rect(box, ink, false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(box.position.x, 8.0), text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 22, ink)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _facing_vector(facing: String) -> Vector2:
	match facing:
		"north":
			return Vector2(0.0, -1.0)
		"south":
			return Vector2(0.0, 1.0)
		"east":
			return Vector2(1.0, 0.0)
		"west":
			return Vector2(-1.0, 0.0)
		"northeast":
			return Vector2(1.0, -1.0).normalized()
		"southeast":
			return Vector2(1.0, 1.0).normalized()
		"southwest":
			return Vector2(-1.0, 1.0).normalized()
		"northwest":
			return Vector2(-1.0, -1.0).normalized()
	return Vector2.ZERO
