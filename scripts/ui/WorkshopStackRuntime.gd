extends RefCounted

class_name WorkshopStackRuntime

## Stack rules for the workshop table.
##
## A stack is a tidy column: each card sits STACK_OFFSET below the card under
## it, so every card's title strip stays visible. Cards in a stack still
## overlap, so overlap-driven processes (research, crafting, fights, capture)
## work on stacks as they do on loose overlaps.
##
## These helpers only compute; workshop_main.gd owns positions and saving.

# Shift between cards in a stack: enough to keep each card's title strip visible.
const STACK_OFFSET := Vector2(0.0, 24.0)
# How close a card must be to a column slot to count as sitting in it.
const SLOT_TOLERANCE := 8.0
const CONTROL_CARD_KINDS := ["bench_card", "route_card", "charge_card", "journal_card", "operator", "trash_card", "satellite_card"]

static func get_visual_card_identifier(card_info: Dictionary):
	var kind := str(card_info.get("kind", ""))
	match kind:
		"cartridge":
			return str(card_info.get("cartridge_id", ""))
		"blank":
			return int(card_info.get("blank_index", -1))
		"bot":
			return int(card_info.get("bot_index", -1))
		_:
			if CONTROL_CARD_KINDS.has(kind):
				return 0
			return str(card_info.get("%s_id" % kind, ""))

static func get_drag_identifier(drag_state: Dictionary):
	var kind := str(drag_state.get("kind", ""))
	match kind:
		"blank", "bot":
			return int(drag_state.get("identifier", -1))
		_:
			if CONTROL_CARD_KINDS.has(kind):
				return 0
			return str(drag_state.get("identifier", ""))

## Cards stacked on top of the dragged card, in column order. Each entry has
## kind, identifier, card_info and offset (from the dragged card). The chain
## stops at a card locked by an active process.
static func collect_followers(cards: Array, drag_state: Dictionary, is_card_locked: Callable) -> Array:
	var followers: Array = []
	var lead_rect := Rect2(drag_state.get("rect", Rect2()))
	if lead_rect == Rect2():
		return followers
	var lead_kind := str(drag_state.get("kind", ""))
	var lead_id = get_drag_identifier(drag_state)
	var next_position := lead_rect.position + STACK_OFFSET
	for _step in range(cards.size()):
		var next_card := _get_card_at_slot(cards, next_position)
		if next_card.is_empty():
			break
		var kind := str(next_card.get("kind", ""))
		var identifier = get_visual_card_identifier(next_card)
		if kind == lead_kind and str(identifier) == str(lead_id):
			break
		if bool(is_card_locked.call(kind, identifier)):
			break
		followers.append({
			"kind": kind,
			"identifier": identifier,
			"card_info": next_card,
			"offset": Rect2(next_card["rect"]).position - lead_rect.position,
		})
		next_position = Rect2(next_card["rect"]).position + STACK_OFFSET
	return followers

static func is_follower(followers: Array, kind: String, identifier) -> bool:
	for follower in followers:
		if str(follower.get("kind", "")) == kind and str(follower.get("identifier")) == str(identifier):
			return true
	return false

## Where a card dropped at `position` should land. The target is the card the
## drop covers most (on a tie, the one drawn on top; cards are sorted
## bottom-to-top). The card goes to the first free slot of the target's column.
## Returns `position` unchanged when the drop is not on a card. Not clamped.
static func find_stack_position(cards: Array, position: Vector2, card_size: Vector2, has_meaningful_overlap: Callable) -> Vector2:
	var drop_rect := Rect2(position, card_size)
	var target_rect := Rect2()
	var found := false
	var best_area := 0.0
	for card_info in cards:
		var card_rect := Rect2(card_info.get("rect", Rect2()))
		if not bool(has_meaningful_overlap.call(card_rect, drop_rect)):
			continue
		var area := card_rect.intersection(drop_rect).get_area()
		if area >= best_area:
			best_area = area
			target_rect = card_rect
			found = true
	if not found:
		return position
	var snapped := target_rect.position + STACK_OFFSET
	for _step in range(cards.size()):
		if _get_card_at_slot(cards, snapped).is_empty():
			break
		snapped += STACK_OFFSET
	return snapped

## Positions for `count` cards that start as one column at `anchor`, moved up
## just enough for the whole column to fit in `workspace`. Not clamped.
static func build_column_positions(anchor: Vector2, count: int, card_size: Vector2, workspace: Rect2) -> Array:
	var positions: Array = []
	if count <= 0:
		return positions
	var column_height := STACK_OFFSET.y * float(count - 1)
	var start_y := maxf(minf(anchor.y, workspace.end.y - card_size.y - column_height), workspace.position.y)
	for column_index in range(count):
		positions.append(Vector2(anchor.x, start_y) + STACK_OFFSET * float(column_index))
	return positions

## True when the two rects are in one tidy column with a card in every slot
## between them, i.e. one is stacked (maybe deep) on the other. Deep in a tall
## column a card no longer covers the base card much, but it still belongs to
## its stack. `card_positions` are the top-left corners of the table's cards.
static func is_in_same_column(card_positions: Array, rect_a: Rect2, rect_b: Rect2) -> bool:
	if absf(rect_a.position.x - rect_b.position.x) >= SLOT_TOLERANCE:
		return false
	var upper := rect_a.position if rect_a.position.y <= rect_b.position.y else rect_b.position
	var lower := rect_b.position if upper == rect_a.position else rect_a.position
	var steps := roundi((lower.y - upper.y) / STACK_OFFSET.y)
	if steps < 1 or absf(upper.y + float(steps) * STACK_OFFSET.y - lower.y) >= SLOT_TOLERANCE:
		return false
	for step in range(1, steps):
		var slot := upper + STACK_OFFSET * float(step)
		var filled := false
		for position in card_positions:
			if Vector2(position).distance_to(slot) < SLOT_TOLERANCE:
				filled = true
				break
		if not filled:
			return false
	return true

## A copy of a visual card moved by `delta`, including a drone card's slot rects.
static func shift_visual_card(card_info: Dictionary, delta: Vector2) -> Dictionary:
	var moved := card_info.duplicate(true)
	var rect := Rect2(card_info.get("rect", Rect2()))
	moved["rect"] = Rect2(rect.position + delta, rect.size)
	if moved.has("slot"):
		var slot: Dictionary = Dictionary(moved["slot"])
		for key in ["rect", "body_hotspot", "tape_badge_rect"]:
			if slot.has(key):
				var slot_rect := Rect2(slot[key])
				slot[key] = Rect2(slot_rect.position + delta, slot_rect.size)
		moved["slot"] = slot
	return moved

static func _get_card_at_slot(cards: Array, slot_position: Vector2) -> Dictionary:
	var found: Dictionary = {}
	for card_info in cards:
		if Rect2(card_info.get("rect", Rect2())).position.distance_to(slot_position) < SLOT_TOLERANCE:
			found = card_info
	return found
