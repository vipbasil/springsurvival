extends Control

## The PAPER card on the programming bench. Drag it onto the machine's tape to
## glue a patch over the last punched row; each patch costs 1 PAPER. With no
## PAPER left the card is greyed out and cannot be picked up.

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")

signal dropped(global_drop_rect: Rect2)

var _home := Vector2.ZERO
var _dragging := false
var _grab_offset := Vector2.ZERO

func _ready() -> void:
	_home = position
	mouse_filter = Control.MOUSE_FILTER_STOP

func get_paper_count() -> int:
	return GameState.get_material_total("paper")

func refresh() -> void:
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and get_paper_count() > 0:
			_dragging = true
			_grab_offset = event.position
			move_to_front()
			accept_event()
		elif not event.pressed and _dragging:
			_dragging = false
			dropped.emit(get_global_rect())
			position = _home
			queue_redraw()
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		position += event.position - _grab_offset
		accept_event()

func _draw() -> void:
	var count := get_paper_count()
	var rect := Rect2(Vector2.ZERO, size)
	WorkshopArtData.draw_material_card(self, rect, {"type": "paper", "quantity": maxi(count, 1)})
	if count <= 0:
		draw_rect(rect, Color(0.10, 0.10, 0.11, 0.65))
		draw_string(ThemeDB.fallback_font, Vector2(0.0, rect.size.y * 0.55), "NO PAPER", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, Color(0.92, 0.89, 0.82))
