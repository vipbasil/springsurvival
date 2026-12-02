extends RefCounted

class_name WorkshopTablePlacement

## Finds where a new card should land on the workshop table so it does not
## pile on top of existing cards.
##
## Prefers the free spot closest to `preferred`. If the table is full, falls
## back to the spot with the least overlap (still nearest on ties), so a card
## is never fully hidden behind another.

const SEARCH_STEP := 24.0
const CARD_GAP := 6.0

static func find_free_position(preferred: Vector2, card_size: Vector2, workspace: Rect2, occupied: Array) -> Vector2:
	var max_x := workspace.end.x - card_size.x
	var max_y := workspace.end.y - card_size.y
	var start := Vector2(
		clampf(preferred.x, workspace.position.x, max_x),
		clampf(preferred.y, workspace.position.y, max_y)
	)
	var padded: Array = []
	for rect_variant in occupied:
		padded.append(Rect2(rect_variant).grow(CARD_GAP))

	var best := start
	var best_overlap := _overlap_area(Rect2(start, card_size), padded)
	if best_overlap <= 0.0:
		return start
	var best_distance := 0.0

	# Candidate grid anchored on the preferred point, so the preferred spot
	# and spots aligned with it are always tried.
	var x_min := -floori((start.x - workspace.position.x) / SEARCH_STEP)
	var x_max := floori((max_x - start.x) / SEARCH_STEP)
	var y_min := -floori((start.y - workspace.position.y) / SEARCH_STEP)
	var y_max := floori((max_y - start.y) / SEARCH_STEP)
	for gy in range(y_min, y_max + 1):
		for gx in range(x_min, x_max + 1):
			var candidate := start + Vector2(float(gx), float(gy)) * SEARCH_STEP
			var distance := candidate.distance_squared_to(start)
			if best_overlap <= 0.0 and distance >= best_distance:
				continue
			var overlap := _overlap_area(Rect2(candidate, card_size), padded)
			if overlap < best_overlap or (is_equal_approx(overlap, best_overlap) and distance < best_distance):
				best = candidate
				best_overlap = overlap
				best_distance = distance
	return best

static func _overlap_area(rect: Rect2, occupied: Array) -> float:
	var total := 0.0
	for other_variant in occupied:
		var other: Rect2 = other_variant
		if rect.intersects(other):
			total += rect.intersection(other).get_area()
	return total
