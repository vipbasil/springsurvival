extends RefCounted

class_name WorkshopStateTableRuntime

static func place_generated_state_card(
	kind: String,
	card_id: String,
	source_rect: Rect2,
	workspace: Rect2,
	card_size: Vector2,
	clamp_table_position: Callable,
	set_state_table_card_position: Callable,
	before_place: Callable = Callable()
) -> bool:
	if card_id.is_empty():
		return false
	var generated_position := Vector2.ZERO
	match kind:
		"location", "material":
			generated_position = Vector2(source_rect.position.x + source_rect.size.x + 12.0, source_rect.position.y + 12.0)
		"enemy":
			generated_position = Vector2(source_rect.position.x + source_rect.size.x + 12.0, source_rect.position.y + source_rect.size.y - 28.0)
		"blueprint":
			generated_position = Vector2(source_rect.position.x + source_rect.size.x + 12.0, source_rect.position.y + 32.0)
		"mechanism", "structure", "equipment", "dog":
			generated_position = Vector2(source_rect.position.x + source_rect.size.x + 12.0, source_rect.position.y + 18.0)
		_:
			return false
	generated_position = Vector2(clamp_table_position.call(generated_position, card_size, workspace))
	var generated_rect := Rect2(generated_position, card_size)
	if before_place.is_valid() and bool(before_place.call(kind, card_id, generated_rect)):
		return true
	set_state_table_card_position.call(kind, card_id, generated_position)
	return true
