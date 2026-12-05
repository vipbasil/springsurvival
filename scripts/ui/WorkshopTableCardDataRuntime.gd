extends RefCounted

class_name WorkshopTableCardDataRuntime

static func build_table_drone_data(
	bot_loadouts: Array,
	drone_positions: Dictionary,
	default_workspace_position: Vector2,
	card_size: Vector2,
	default_capacity: int,
	get_bot_drone_type: Callable,
	is_bot_available_in_workshop: Callable,
	get_equipment_slot_rects_for_card: Callable,
	get_bot_loaded_cartridge: Callable,
	get_bot_equipment_totals: Callable
) -> Array:
	var slots: Array = []
	for drone_index in range(bot_loadouts.size()):
		var bot_state: Dictionary = Dictionary(bot_loadouts[drone_index])
		var drone_type := str(get_bot_drone_type.call(drone_index))
		var drone_rect := Rect2(Vector2(drone_positions.get(drone_index, default_workspace_position)), card_size)
		var tape_badge_rect := Rect2(
			Vector2(drone_rect.position.x + 14.0, drone_rect.position.y + 22.0),
			Vector2(48.0, 16.0)
		)
		var available_in_workshop := bool(is_bot_available_in_workshop.call(drone_index))
		var control_y := drone_rect.end.y + 10.0
		slots.append({
			"index": drone_index,
			"drone_type": drone_type,
			"rect": drone_rect,
			"body_hotspot": drone_rect,
			"tape_badge_rect": tape_badge_rect,
			"equipment_slot_rects": Array(get_equipment_slot_rects_for_card.call(drone_rect)),
			"loaded_cartridge": get_bot_loaded_cartridge.call(drone_index),
			"power_charge": int(bot_state.get("power_charge", 0)),
			"power_card_count": int(bot_state.get("power_card_count", 0)),
			"max_power_charge": int(bot_state.get("max_power_charge", default_capacity)),
			"outside_status": str(bot_state.get("outside_status", "cabinet")),
			"equipment_slots": Array(bot_state.get("equipment_slots", [])).duplicate(true),
			"engine": Dictionary(bot_state.get("engine", {})).duplicate(true),
			"equipment_totals": Dictionary(get_bot_equipment_totals.call(drone_index)),
			"available_in_workshop": available_in_workshop,
			"play_hotspot": Rect2(Vector2(drone_rect.position.x + 24.0, control_y), Vector2(drone_rect.size.x - 48.0, 20.0)),
		})
	return slots

static func build_table_dog_data(
	dog_cards: Array,
	dog_positions: Dictionary,
	default_position: Vector2,
	card_size: Vector2,
	get_equipment_slot_rects_for_card: Callable,
	get_dog_combat_totals: Callable
) -> Array:
	var slots: Array = []
	for dog_card_variant in dog_cards:
		if typeof(dog_card_variant) != TYPE_DICTIONARY:
			continue
		var dog_card: Dictionary = Dictionary(dog_card_variant).duplicate(true)
		var dog_id := str(dog_card.get("id", ""))
		if dog_id.is_empty():
			continue
		var dog_rect := Rect2(Vector2(dog_positions.get(dog_id, default_position)), card_size)
		slots.append({
			"dog_id": dog_id,
			"rect": dog_rect,
			"card_data": dog_card,
			"equipment_slots": Array(dog_card.get("equipment_slots", [])).duplicate(true),
			"equipment_slot_rects": Array(get_equipment_slot_rects_for_card.call(dog_rect)),
			"equipment_totals": Dictionary(get_dog_combat_totals.call(dog_id)),
		})
	return slots
