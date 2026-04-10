extends RefCounted

class_name WorkshopUnitInteractionsRuntime

static func get_drop_location_target(cards: Array, drop_rect: Rect2, has_meaningful_overlap: Callable) -> Dictionary:
	for card_info_variant in cards:
		if typeof(card_info_variant) != TYPE_DICTIONARY:
			continue
		var card_info: Dictionary = Dictionary(card_info_variant)
		if str(card_info.get("kind", "")) != "location":
			continue
		if bool(has_meaningful_overlap.call(Rect2(card_info.get("rect", Rect2())), drop_rect, 0.30)):
			return card_info
	return {}

static func get_drop_drone_index(slots: Array, drop_rect: Rect2, card_size: Vector2, drop_overlap_ratio: float) -> int:
	var best_index := -1
	var best_area := 0.0
	var min_overlap := card_size.x * card_size.y * drop_overlap_ratio
	for slot_variant in slots:
		if typeof(slot_variant) != TYPE_DICTIONARY:
			continue
		var slot: Dictionary = Dictionary(slot_variant)
		if not bool(slot.get("available_in_workshop", false)):
			continue
		var overlap := Rect2(slot.get("rect", Rect2())).intersection(drop_rect)
		var overlap_area := overlap.size.x * overlap.size.y
		if overlap_area >= min_overlap and overlap_area > best_area:
			best_area = overlap_area
			best_index = int(slot.get("index", -1))
	return best_index

static func get_occupied_equipment_slot_hit(root_point: Vector2, slots: Array, slot_rects: Array) -> Dictionary:
	for slot_index in range(mini(slots.size(), slot_rects.size())):
		var slot_rect: Rect2 = Rect2(slot_rects[slot_index])
		if not slot_rect.has_point(root_point):
			continue
		if typeof(slots[slot_index]) != TYPE_DICTIONARY:
			continue
		var slot_data: Dictionary = Dictionary(slots[slot_index])
		if str(slot_data.get("item_type", "")).is_empty():
			return {}
		return {
			"slot_index": slot_index,
			"slot_rect": slot_rect,
			"slot_data": slot_data,
		}
	return {}

static func get_drone_equipment_slot_hit(root_point: Vector2, drone_data: Array) -> Dictionary:
	for drone_slot_variant in drone_data:
		if typeof(drone_slot_variant) != TYPE_DICTIONARY:
			continue
		var drone_slot: Dictionary = Dictionary(drone_slot_variant)
		if not bool(drone_slot.get("available_in_workshop", false)):
			continue
		var hit := get_occupied_equipment_slot_hit(
			root_point,
			Array(drone_slot.get("equipment_slots", [])),
			Array(drone_slot.get("equipment_slot_rects", []))
		)
		if hit.is_empty():
			continue
		hit["bot_index"] = int(drone_slot.get("index", -1))
		hit["card_rect"] = Rect2(drone_slot.get("rect", Rect2()))
		return hit
	return {}

static func get_dog_equipment_slot_hit(root_point: Vector2, dog_data: Array) -> Dictionary:
	for dog_slot_variant in dog_data:
		if typeof(dog_slot_variant) != TYPE_DICTIONARY:
			continue
		var dog_slot: Dictionary = Dictionary(dog_slot_variant)
		var hit := get_occupied_equipment_slot_hit(
			root_point,
			Array(dog_slot.get("equipment_slots", [])),
			Array(dog_slot.get("equipment_slot_rects", []))
		)
		if hit.is_empty():
			continue
		hit["dog_id"] = str(dog_slot.get("dog_id", ""))
		hit["card_rect"] = Rect2(dog_slot.get("rect", Rect2()))
		return hit
	return {}

static func has_occupied_equipment_slot_at_point(
	root_point: Vector2,
	operator_slots: Array,
	operator_slot_rects: Array,
	drone_data: Array,
	dog_data: Array
) -> bool:
	if not get_occupied_equipment_slot_hit(root_point, operator_slots, operator_slot_rects).is_empty():
		return true
	if not get_drone_equipment_slot_hit(root_point, drone_data).is_empty():
		return true
	return not get_dog_equipment_slot_hit(root_point, dog_data).is_empty()

static func extract_equipment_at_point(
	root_point: Vector2,
	operator_slots: Array,
	operator_slot_rects: Array,
	drone_data: Array,
	dog_data: Array,
	get_operator_equipment_totals: Callable,
	unequip_equipment_on_operator: Callable,
	get_bot_equipment_totals: Callable,
	unequip_equipment_on_bot: Callable,
	get_dog_combat_totals: Callable,
	unequip_equipment_on_dog: Callable
) -> Dictionary:
	var operator_hit := get_occupied_equipment_slot_hit(root_point, operator_slots, operator_slot_rects)
	if not operator_hit.is_empty():
		var operator_before: Dictionary = Dictionary(get_operator_equipment_totals.call())
		var operator_result: Dictionary = Dictionary(unequip_equipment_on_operator.call(int(operator_hit.get("slot_index", -1))))
		return {
			"handled": true,
			"target_kind": "operator",
			"target_id": 0,
			"before_totals": operator_before,
			"result": operator_result,
		}
	var drone_hit := get_drone_equipment_slot_hit(root_point, drone_data)
	if not drone_hit.is_empty():
		var bot_index := int(drone_hit.get("bot_index", -1))
		var bot_before: Dictionary = Dictionary(get_bot_equipment_totals.call(bot_index))
		var drone_result: Dictionary = Dictionary(unequip_equipment_on_bot.call(bot_index, int(drone_hit.get("slot_index", -1))))
		return {
			"handled": true,
			"target_kind": "bot",
			"target_id": bot_index,
			"before_totals": bot_before,
			"result": drone_result,
			"card_rect": Rect2(drone_hit.get("card_rect", Rect2())),
		}
	var dog_hit := get_dog_equipment_slot_hit(root_point, dog_data)
	if dog_hit.is_empty():
		return {"handled": false}
	var dog_id := str(dog_hit.get("dog_id", ""))
	var dog_before: Dictionary = Dictionary(get_dog_combat_totals.call(dog_id))
	var dog_result: Dictionary = Dictionary(unequip_equipment_on_dog.call(dog_id, int(dog_hit.get("slot_index", -1))))
	return {
		"handled": true,
		"target_kind": "dog",
		"target_id": dog_id,
		"before_totals": dog_before,
		"result": dog_result,
		"card_rect": Rect2(dog_hit.get("card_rect", Rect2())),
	}
