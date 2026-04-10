extends RefCounted

class_name WorkshopUnitRuntime

static func get_table_card_center(
	kind: String,
	identifier,
	operator_position: Vector2,
	drone_positions: Dictionary,
	dog_positions: Dictionary,
	enemy_positions: Dictionary,
	material_positions: Dictionary,
	card_size: Vector2
) -> Vector2:
	match kind:
		"operator":
			return Rect2(operator_position, card_size).get_center()
		"bot":
			return Rect2(Vector2(drone_positions.get(int(identifier), Vector2.ZERO)), card_size).get_center()
		"dog":
			return Rect2(Vector2(dog_positions.get(str(identifier), Vector2.ZERO)), card_size).get_center()
		"enemy":
			return Rect2(Vector2(enemy_positions.get(str(identifier), Vector2.ZERO)), card_size).get_center()
		"material":
			return Rect2(Vector2(material_positions.get(str(identifier), Vector2.ZERO)), card_size).get_center()
	return Vector2.ZERO

static func get_charge_machine_target_bot_index(
	drone_slots: Array,
	charge_position: Vector2,
	card_size: Vector2,
	default_capacity: int,
	has_meaningful_overlap: Callable
) -> int:
	var charge_rect := Rect2(charge_position, card_size)
	for slot_variant in drone_slots:
		if typeof(slot_variant) != TYPE_DICTIONARY:
			continue
		var slot: Dictionary = Dictionary(slot_variant)
		if not bool(slot.get("available_in_workshop", false)):
			continue
		if not bool(has_meaningful_overlap.call(charge_rect, Rect2(slot.get("rect", Rect2())), 0.30)):
			continue
		var bot_index := int(slot.get("index", -1))
		if bot_index == -1:
			continue
		var power_charge := int(slot.get("power_charge", 0))
		var max_power_charge := int(slot.get("max_power_charge", default_capacity))
		if power_charge >= max_power_charge:
			continue
		return bot_index
	return -1

static func get_bot_recovery_duration(distance: int, base_interval: float, per_tile_interval: float) -> float:
	return base_interval + float(maxi(distance, 1)) * per_tile_interval

static func get_active_bot_recovery_candidate(
	operator_position: Vector2,
	drone_slots: Array,
	has_meaningful_overlap: Callable,
	can_operator_retrieve_bot: Callable,
	get_bot_recovery_distance: Callable,
	get_bot_recovery_energy_cost: Callable,
	get_bot_recovery_duration: Callable
) -> Dictionary:
	var operator_rect := Rect2(operator_position, Vector2.ZERO)
	for slot_variant in drone_slots:
		if typeof(slot_variant) != TYPE_DICTIONARY:
			continue
		var slot: Dictionary = Dictionary(slot_variant)
		var bot_index := int(slot.get("index", -1))
		if bot_index == -1:
			continue
		if bool(slot.get("available_in_workshop", false)):
			continue
		if not bool(can_operator_retrieve_bot.call(bot_index)):
			continue
		var drone_rect := Rect2(slot.get("rect", Rect2()))
		if not bool(has_meaningful_overlap.call(drone_rect, Rect2(operator_position, drone_rect.size), 0.30)):
			continue
		var distance := int(get_bot_recovery_distance.call(bot_index))
		return {
			"bot_index": bot_index,
			"rect": drone_rect,
			"distance": distance,
			"energy_cost": int(get_bot_recovery_energy_cost.call(bot_index)),
			"duration": float(get_bot_recovery_duration.call(distance)),
			"retrieval_from_active": str(slot.get("outside_status", "cabinet")) == "active",
		}
	return {}
