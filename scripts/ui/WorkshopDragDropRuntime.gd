extends RefCounted

class_name WorkshopDragDropRuntime

static func handle_cartridge_drop(
	cartridge_id: String,
	active_drag: Dictionary,
	drop_rect: Rect2,
	target_bot: int,
	in_tape_hand: bool,
	in_recycle_zone: bool,
	in_table_workspace: bool,
	load_cartridge_into_bot: Callable,
	unload_bot_cartridge: Callable,
	recycle_programmed_cartridge: Callable
) -> Dictionary:
	var result := {"handled": false, "message": "", "action": ""}
	if cartridge_id.is_empty():
		return result
	if target_bot != -1:
		var loaded := bool(load_cartridge_into_bot.call(target_bot, cartridge_id))
		result["handled"] = loaded
		if loaded:
			result["action"] = "loaded"
			result["target_bot"] = target_bot
			result["message"] = "loaded"
		return result
	if in_tape_hand and str(active_drag.get("source", "")) == "bot":
		var source_bot := int(active_drag.get("bot_index", -1))
		if bool(unload_bot_cartridge.call(source_bot)):
			result["handled"] = true
			result["action"] = "unloaded"
			result["source_bot"] = source_bot
			return result
	if in_recycle_zone:
		if str(active_drag.get("source", "")) == "bot":
			var recycle_source_bot := int(active_drag.get("bot_index", -1))
			if bool(unload_bot_cartridge.call(recycle_source_bot)) and bool(recycle_programmed_cartridge.call(cartridge_id)):
				result["handled"] = true
				result["action"] = "recycled"
				return result
		elif str(active_drag.get("source", "")) == "table":
			if bool(recycle_programmed_cartridge.call(cartridge_id)):
				result["handled"] = true
				result["action"] = "recycled"
				return result
	if in_table_workspace:
		result["handled"] = true
		result["action"] = "table_place"
	return result

static func handle_bot_drop(
	bot_index: int,
	drop_rect: Rect2,
	target_location: Dictionary,
	in_route_machine: bool,
	in_table_workspace: bool,
	get_bot_launch_blocker: Callable,
	launch_bot_to_location: Callable,
	can_recover_bot: Callable,
	launch_bot: Callable
) -> Dictionary:
	var result := {"handled": false, "message": "", "action": ""}
	if bot_index == -1:
		return result
	if not target_location.is_empty():
		var location_id := str(target_location.get("location_id", ""))
		var location_card: Dictionary = Dictionary(target_location.get("card_data", {}))
		var location_title := str(location_card.get("type", "site")).replace("_", " ").to_upper()
		var blocker := str(get_bot_launch_blocker.call(bot_index))
		result["handled"] = true
		result["target_bot"] = bot_index
		if blocker.is_empty():
			if bool(launch_bot_to_location.call(bot_index, location_id)):
				result["action"] = "dispatch_location"
				result["location_id"] = location_id
				result["message"] = "%s dispatched to %s" % [str(bot_index), location_title]
			return result
		result["action"] = "blocked"
		result["message"] = blocker
		return result
	if in_route_machine:
		result["handled"] = true
		result["target_bot"] = bot_index
		if bool(can_recover_bot.call(bot_index)):
			result["action"] = "recover_prompt"
			result["message"] = "Place operator on the empty drone card to attempt recovery"
			return result
		var route_blocker := str(get_bot_launch_blocker.call(bot_index))
		if route_blocker.is_empty():
			if bool(launch_bot.call(bot_index)):
				result["action"] = "launched"
				result["message"] = "%s launched" % str(bot_index)
			return result
		result["action"] = "blocked"
		result["message"] = route_blocker
		return result
	if in_table_workspace:
		result["handled"] = true
		result["action"] = "table_place"
	return result

static func handle_blank_drop(in_table_workspace: bool, blank_index: int) -> Dictionary:
	var result := {"handled": false, "action": ""}
	if blank_index == -1:
		return result
	if in_table_workspace:
		result["handled"] = true
		result["action"] = "table_place"
	return result

static func handle_enemy_capture_start(
	enemy_id: String,
	enemy_card: Dictionary,
	cage_target: Dictionary,
	capture_active: bool
) -> Dictionary:
	var result := {"handled": false, "ok": false, "message": ""}
	if enemy_id.is_empty() or cage_target.is_empty():
		return result
	result["handled"] = true
	if capture_active:
		result["message"] = "Capture already in progress"
		return result
	result["ok"] = true
	result["cage_id"] = str(cage_target.get("structure_id", ""))
	result["cage_rect"] = Rect2(cage_target.get("rect", Rect2()))
	result["enemy_id"] = enemy_id
	result["enemy_card"] = enemy_card.duplicate(true)
	return result

static func handle_empty_cage_capture_start(
	structure_id: String,
	enemy_target: Dictionary,
	is_enemy_cage: bool,
	is_occupied: bool,
	capture_active: bool
) -> Dictionary:
	var result := {"handled": false, "ok": false, "message": ""}
	if structure_id.is_empty() or not is_enemy_cage or is_occupied or enemy_target.is_empty():
		return result
	result["handled"] = true
	if capture_active:
		result["message"] = "Capture already in progress"
		return result
	result["ok"] = true
	result["structure_id"] = structure_id
	result["enemy_id"] = str(enemy_target.get("enemy_id", ""))
	result["enemy_rect"] = Rect2(enemy_target.get("rect", Rect2()))
	result["enemy_card"] = Dictionary(enemy_target.get("card_data", {})).duplicate(true)
	return result

static func handle_equipment_drop(
	equipment_id: String,
	drop_rect: Rect2,
	operator_rect: Rect2,
	drone_slots: Array,
	dog_slots: Array,
	has_meaningful_overlap: Callable,
	get_operator_equipment_totals: Callable,
	equip_equipment_on_operator: Callable,
	get_bot_equipment_totals: Callable,
	equip_equipment_on_bot: Callable,
	get_dog_combat_totals: Callable,
	equip_equipment_on_dog: Callable
) -> Dictionary:
	var result := {"handled": false, "ok": false, "message": "Equipment handled"}
	if equipment_id.is_empty():
		return result
	if bool(has_meaningful_overlap.call(operator_rect, drop_rect, 0.30)):
		var before_totals: Dictionary = Dictionary(get_operator_equipment_totals.call())
		var equip_result: Dictionary = Dictionary(equip_equipment_on_operator.call(equipment_id))
		result["handled"] = true
		result["ok"] = bool(equip_result.get("ok", false))
		result["message"] = str(equip_result.get("message", "Equipment handled"))
		result["target_kind"] = "operator"
		result["target_id"] = 0
		result["before_totals"] = before_totals
		return result
	for drone_slot_variant in drone_slots:
		var drone_slot: Dictionary = Dictionary(drone_slot_variant)
		if not bool(drone_slot.get("available_in_workshop", false)):
			continue
		if not bool(has_meaningful_overlap.call(Rect2(drone_slot.get("rect", Rect2())), drop_rect, 0.30)):
			continue
		var bot_index := int(drone_slot.get("index", -1))
		var bot_before: Dictionary = Dictionary(get_bot_equipment_totals.call(bot_index))
		var bot_result: Dictionary = Dictionary(equip_equipment_on_bot.call(equipment_id, bot_index))
		result["handled"] = true
		result["ok"] = bool(bot_result.get("ok", false))
		result["message"] = str(bot_result.get("message", "Equipment handled"))
		result["target_kind"] = "bot"
		result["target_id"] = bot_index
		result["before_totals"] = bot_before
		# Fitting an engine into a drone that had one returns the old one.
		result["engine_card"] = Dictionary(bot_result.get("engine_card", {}))
		result["card_rect"] = Rect2(drone_slot.get("rect", Rect2()))
		return result
	for dog_slot_variant in dog_slots:
		var dog_slot: Dictionary = Dictionary(dog_slot_variant)
		if not bool(has_meaningful_overlap.call(Rect2(dog_slot.get("rect", Rect2())), drop_rect, 0.30)):
			continue
		var dog_id := str(dog_slot.get("dog_id", ""))
		var dog_before: Dictionary = Dictionary(get_dog_combat_totals.call(dog_id))
		var dog_result: Dictionary = Dictionary(equip_equipment_on_dog.call(equipment_id, dog_id))
		result["handled"] = true
		result["ok"] = bool(dog_result.get("ok", false))
		result["message"] = str(dog_result.get("message", "Equipment handled"))
		result["target_kind"] = "dog"
		result["target_id"] = dog_id
		result["before_totals"] = dog_before
		return result
	return result

static func handle_blueprint_drop(
	blueprint_id: String,
	tank_target: Dictionary,
	insert_card_into_tank: Callable
) -> Dictionary:
	var result := {"handled": false, "ok": false, "message": ""}
	if blueprint_id.is_empty() or tank_target.is_empty():
		return result
	var tank_id := str(tank_target.get("mechanism_id", ""))
	if tank_id.is_empty():
		return result
	var tank_result: Dictionary = Dictionary(insert_card_into_tank.call(tank_id, "blueprint", blueprint_id))
	result["handled"] = true
	result["ok"] = bool(tank_result.get("ok", false))
	result["message"] = str(tank_result.get("message", "Tank loaded"))
	return result

static func handle_structure_drop(
	structure_id: String,
	drop_rect: Rect2,
	operator_rect: Rect2,
	dog_slots: Array,
	has_meaningful_overlap: Callable,
	use_crafted_card_on_operator: Callable,
	use_crafted_card_on_dog: Callable
) -> Dictionary:
	var result := {"handled": false, "ok": false, "message": ""}
	if structure_id.is_empty():
		return result
	if bool(has_meaningful_overlap.call(operator_rect, drop_rect, 0.30)):
		var operator_result: Dictionary = Dictionary(use_crafted_card_on_operator.call(structure_id))
		result["handled"] = true
		result["ok"] = bool(operator_result.get("ok", false))
		result["removed"] = bool(operator_result.get("ok", false))
		result["message"] = str(operator_result.get("message", "Operator supply used"))
		return result
	for dog_slot_variant in dog_slots:
		var dog_slot: Dictionary = Dictionary(dog_slot_variant)
		if not bool(has_meaningful_overlap.call(Rect2(dog_slot.get("rect", Rect2())), drop_rect, 0.30)):
			continue
		var dog_id := str(dog_slot.get("dog_id", ""))
		if dog_id.is_empty():
			continue
		var dog_result: Dictionary = Dictionary(use_crafted_card_on_dog.call(structure_id, dog_id))
		result["handled"] = true
		result["ok"] = bool(dog_result.get("ok", false))
		result["removed"] = bool(dog_result.get("ok", false))
		result["message"] = str(dog_result.get("message", "Dog supply used"))
		return result
	return result

static func handle_material_drop(
	material_id: String,
	material_card: Dictionary,
	drop_rect: Rect2,
	operator_rect: Rect2,
	drone_slots: Array,
	dog_slots: Array,
	tank_target: Dictionary,
	taming_target: Dictionary,
	dog_taming_active: bool,
	has_meaningful_overlap: Callable,
	use_material_card_on_bot: Callable,
	insert_card_into_tank: Callable,
	use_material_card_on_operator: Callable,
	use_material_card_on_dog: Callable
) -> Dictionary:
	var result := {"handled": false, "ok": false, "message": ""}
	if material_id.is_empty():
		return result
	for drone_slot_variant in drone_slots:
		var drone_slot: Dictionary = Dictionary(drone_slot_variant)
		if not bool(drone_slot.get("available_in_workshop", false)):
			continue
		if not bool(has_meaningful_overlap.call(Rect2(drone_slot.get("rect", Rect2())), drop_rect, 0.30)):
			continue
		var bot_index := int(drone_slot.get("index", -1))
		if bot_index == -1:
			continue
		var bot_result: Dictionary = Dictionary(use_material_card_on_bot.call(material_id, bot_index))
		result["handled"] = true
		result["ok"] = bool(bot_result.get("ok", false))
		result["removed"] = bool(bot_result.get("removed", false))
		result["message"] = str(bot_result.get("message", "Drone charge failed"))
		result["target_kind"] = "bot"
		result["target_id"] = bot_index
		result["charged"] = int(bot_result.get("charged", 0))
		result["material_type"] = str(material_card.get("type", ""))
		return result
	if not tank_target.is_empty():
		var tank_id := str(tank_target.get("mechanism_id", ""))
		if not tank_id.is_empty():
			var tank_result: Dictionary = Dictionary(insert_card_into_tank.call(tank_id, "material", material_id))
			result["handled"] = true
			result["ok"] = bool(tank_result.get("ok", false))
			result["removed"] = bool(tank_result.get("ok", false))
			result["message"] = str(tank_result.get("message", "Tank loaded"))
			result["action"] = "tank"
			return result
	if str(material_card.get("type", "")) == "bone" and not taming_target.is_empty():
		result["handled"] = true
		result["ok"] = not dog_taming_active
		result["action"] = "tame"
		result["message"] = "Taming already in progress" if dog_taming_active else ""
		result["taming_cage_id"] = str(taming_target.get("structure_id", ""))
		result["taming_cage_rect"] = Rect2(taming_target.get("rect", Rect2()))
		return result
	if bool(has_meaningful_overlap.call(operator_rect, drop_rect, 0.30)):
		var operator_result: Dictionary = Dictionary(use_material_card_on_operator.call(material_id))
		result["handled"] = true
		result["ok"] = bool(operator_result.get("ok", false))
		result["removed"] = bool(operator_result.get("removed", false))
		result["message"] = str(operator_result.get("message", "Operator supply used"))
		result["action"] = "operator"
		return result
	for dog_slot_variant in dog_slots:
		var dog_slot: Dictionary = Dictionary(dog_slot_variant)
		if not bool(has_meaningful_overlap.call(Rect2(dog_slot.get("rect", Rect2())), drop_rect, 0.30)):
			continue
		var dog_id := str(dog_slot.get("dog_id", ""))
		if dog_id.is_empty():
			continue
		var dog_result: Dictionary = Dictionary(use_material_card_on_dog.call(material_id, dog_id))
		result["handled"] = true
		result["ok"] = bool(dog_result.get("ok", false))
		result["removed"] = bool(dog_result.get("removed", false))
		result["message"] = str(dog_result.get("message", "Dog supply used"))
		result["action"] = "dog"
		return result
	return result

static func handle_state_card_storage_drop(
	kind: String,
	source_card_id: String,
	storage_target: Dictionary,
	store_card_in_crafted_storage: Callable,
	remove_state_table_card_from_table: Callable
) -> Dictionary:
	var result := {"handled": false, "message": ""}
	var storage_id := str(storage_target.get("structure_id", ""))
	if storage_id.is_empty() or source_card_id.is_empty():
		return result
	var storage_result: Dictionary = Dictionary(store_card_in_crafted_storage.call(storage_id, kind, source_card_id))
	if not bool(storage_result.get("ok", false)):
		return result
	remove_state_table_card_from_table.call(kind, source_card_id)
	result["handled"] = true
	result["message"] = str(storage_result.get("message", "Stored"))
	return result

static func handle_state_card_workspace_drop(
	kind: String,
	state_card_id: String,
	active_card_data: Dictionary,
	live_material_card: Dictionary,
	clamped: Vector2,
	card_size: Vector2,
	get_material_merge_target: Callable,
	merge_material_cards: Callable,
	remove_state_table_card_from_table: Callable,
	set_state_table_card_position: Callable
) -> Dictionary:
	var result := {"handled": false, "merged": false, "message": ""}
	if state_card_id.is_empty():
		return result
	if kind == "material":
		var material_card := active_card_data.duplicate(true)
		if material_card.is_empty() and not live_material_card.is_empty():
			material_card = live_material_card.duplicate(true)
		var source_material_type := str(material_card.get("type", ""))
		if source_material_type.is_empty():
			source_material_type = str(live_material_card.get("type", ""))
		var added_quantity := maxi(int(material_card.get("quantity", 0)), 0)
		if added_quantity <= 0:
			added_quantity = maxi(int(live_material_card.get("quantity", 0)), 0)
		var merge_target := Dictionary(get_material_merge_target.call(state_card_id, source_material_type, Rect2(clamped, card_size)))
		if not merge_target.is_empty():
			var target_material_id := str(merge_target.get("material_id", ""))
			var merged: Dictionary = Dictionary(merge_material_cards.call(state_card_id, target_material_id))
			if not merged.is_empty():
				remove_state_table_card_from_table.call("material", state_card_id)
				result["handled"] = true
				result["merged"] = true
				result["target_material_id"] = target_material_id
				result["added_quantity"] = added_quantity
				result["merged_card"] = merged
				return result
	set_state_table_card_position.call(kind, state_card_id, clamped)
	result["handled"] = true
	return result
