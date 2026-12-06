extends RefCounted

class_name ValleyRules

const BalanceData := preload("res://scripts/data/Balance.gd")

## The valley around the shelter is generated once per run: places sit at
## fixed spots on the map grid and a scan or a trip on foot discovers them.
## Each place keeps a stock of every good its scavenge table can give.
## Living goods (RENEWABLE) grow back a little every night; the rest thin out
## with each pickup until the place is picked clean. Creatures live at places
## too: one that follows a drone or the operator home leaves its place, and
## they come back over the nights. The WARDEN lives at the tower, alone, and
## does not come back.

static var SITE_COUNT: int = BalanceData.count("valley.site_count")
## Goods that grow back, one unit of stock per night: living things at the
## living places; molds and algae anywhere damp. Scrap bone or fiber at a
## dump does not grow back.
const RENEWABLE := ["biomass", "algae", "mushrooms", "bone", "hide", "fiber", "mealworms", "bacteria", "seeds"]
const LIVING_PLACES := ["pond", "field", "nest"]
const GROWS_ANYWHERE := ["mushrooms", "algae"]
## Places within this distance of the shelter, hand-picked so Act 1 can start.
static var NEAR_RADIUS: float = BalanceData.num("valley.near_radius")
const NEAR_TYPES := ["facility", "pond", "field", "dump"]
## The rest of the valley, by weight.
static var FAR_TYPES: Array = BalanceData.list("valley.far_types")
## How many creatures live at a place of each type.
static var RESIDENTS: Dictionary = BalanceData.table("valley.residents")
## One creature comes back every this many nights.
static var RESIDENT_RETURN_NIGHTS: int = BalanceData.count("valley.resident_return_nights")

## Places as {"type", "position"}; the caller names them and adds stock.
## keep: places already known (from a save made before the valley existed),
## kept where they are.
static func generate(seed_value: int, grid_size: Vector2, shelter: Vector2, keep: Array = []) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var sites: Array = []
	var taken := {_key(shelter): true}
	for kept_variant in keep:
		var kept: Dictionary = kept_variant
		sites.append(kept)
		taken[_key(Vector2(kept.get("position", Vector2.ZERO)))] = true
	var has_type := func(site_type: String) -> bool:
		for site_variant in sites:
			if str(Dictionary(site_variant).get("type", "")) == site_type:
				return true
		return false
	# The tower stands to the north, at the top edge of the map.
	if not has_type.call("tower"):
		var tower := _free_cell(rng, taken, grid_size, func(cell: Vector2) -> bool:
			return cell.y <= BalanceData.num("valley.tower_max_row") and absf(cell.x - shelter.x) <= BalanceData.num("valley.tower_max_column_offset"))
		if tower.x >= 0.0:
			sites.append({"type": "tower", "position": tower})
			taken[_key(tower)] = true
	# What a first week needs, within walking distance.
	for near_type in NEAR_TYPES:
		if has_type.call(near_type):
			continue
		var cell := _free_cell(rng, taken, grid_size, func(candidate: Vector2) -> bool:
			var distance := candidate.distance_to(shelter)
			return distance >= BalanceData.num("valley.near_min_distance") and distance <= NEAR_RADIUS)
		if cell.x >= 0.0:
			sites.append({"type": near_type, "position": cell})
			taken[_key(cell)] = true
	while sites.size() < SITE_COUNT:
		var far_type := _weighted_type(rng, FAR_TYPES)
		var rule := func(candidate: Vector2) -> bool:
			# Machines keep near the tower, in the north half.
			if far_type == "surveillance_zone" and candidate.y > shelter.y - 1.0:
				return false
			return candidate.distance_to(shelter) >= BalanceData.num("valley.far_min_distance")
		var cell := _free_cell(rng, taken, grid_size, rule)
		if cell.x < 0.0:
			break
		sites.append({"type": far_type, "position": cell})
		taken[_key(cell)] = true
	return sites

## Stock for a place of this type: one entry per line of its scavenge table.
static func stock_for(scavenge_table: Array, site_type: String) -> Dictionary:
	var stock := {}
	for entry_variant in scavenge_table:
		var entry: Dictionary = entry_variant
		var key := entry_key(entry)
		var kind := str(entry.get("kind", "material"))
		var amount := 1
		if kind == "material":
			amount = BalanceData.count("valley.stock_material_base") + floori(float(entry.get("weight", 0)) / BalanceData.num("valley.stock_material_weight_per_unit"))
		elif kind == "power":
			amount = BalanceData.count("valley.stock_power")
		var good := str(entry.get("type", ""))
		var renew := kind == "material" and (GROWS_ANYWHERE.has(good) or (LIVING_PLACES.has(site_type) and RENEWABLE.has(good)))
		stock[key] = {"left": amount, "max": amount, "renew": renew}
	return stock

static func entry_key(entry: Dictionary) -> String:
	var kind := str(entry.get("kind", "material"))
	if kind == "power":
		return "power"
	return "%s:%s" % [kind, str(entry.get("type", ""))]

## The scavenge table cut to what the place still has.
static func available_entries(scavenge_table: Array, stock: Dictionary) -> Array:
	var entries: Array = []
	for entry_variant in scavenge_table:
		var entry: Dictionary = entry_variant
		if int(Dictionary(stock.get(entry_key(entry), {})).get("left", 0)) > 0:
			entries.append(entry)
	return entries

static func take(stock: Dictionary, entry: Dictionary) -> Dictionary:
	var next := stock.duplicate(true)
	var key := entry_key(entry)
	var line: Dictionary = Dictionary(next.get(key, {}))
	line["left"] = maxi(int(line.get("left", 0)) - 1, 0)
	next[key] = line
	return next

## 0..1 of the stock left; a place's finds thin out with it.
static func richness(stock: Dictionary) -> float:
	var left := 0
	var most := 0
	for line_variant in stock.values():
		var line: Dictionary = line_variant
		left += int(line.get("left", 0))
		most += int(line.get("max", 0))
	if most <= 0:
		return 0.0
	return float(left) / float(most)

## Picked clean: nothing left that does not grow back. A place that only
## holds living goods is picked clean when they are all gone (until they
## regrow).
static func is_depleted(stock: Dictionary) -> bool:
	var has_finite := false
	for line_variant in stock.values():
		var line: Dictionary = line_variant
		if bool(line.get("renew", false)):
			continue
		has_finite = true
		if int(line.get("left", 0)) > 0:
			return false
	if has_finite:
		return true
	for line_variant in stock.values():
		if int(Dictionary(line_variant).get("left", 0)) > 0:
			return false
	return true

## Anything living left to pick, even at a picked-clean place.
static func has_living_left(stock: Dictionary) -> bool:
	for line_variant in stock.values():
		var line: Dictionary = line_variant
		if bool(line.get("renew", false)) and int(line.get("left", 0)) > 0:
			return true
	return false

static func has_renewable(stock: Dictionary) -> bool:
	for line_variant in stock.values():
		if bool(Dictionary(line_variant).get("renew", false)):
			return true
	return false

## One night: living goods grow back by one; every RESIDENT_RETURN_NIGHTS a
## creature comes home.
static func regrow(site: Dictionary, night: int) -> Dictionary:
	var next := site.duplicate(true)
	var stock: Dictionary = Dictionary(next.get("stock", {}))
	for key in stock.keys():
		var line: Dictionary = Dictionary(stock[key])
		if bool(line.get("renew", false)):
			line["left"] = mini(int(line.get("left", 0)) + BalanceData.count("valley.regrow_per_night"), int(line.get("max", 0)))
			stock[key] = line
	next["stock"] = stock
	if night % RESIDENT_RETURN_NIGHTS == 0:
		next["residents"] = mini(int(next.get("residents", 0)) + 1, int(next.get("max_residents", 0)))
	return next

static func _free_cell(rng: RandomNumberGenerator, taken: Dictionary, grid_size: Vector2, rule: Callable) -> Vector2:
	for _attempt in range(400):
		var cell := Vector2(rng.randi_range(0, int(grid_size.x) - 1), rng.randi_range(0, int(grid_size.y) - 1))
		if taken.has(_key(cell)) or not bool(rule.call(cell)):
			continue
		# Keep places apart: no two side by side.
		var crowded := false
		for offset in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			if taken.has(_key(cell + offset)) and not (cell + offset).is_equal_approx(Vector2(floori(grid_size.x * 0.5), floori(grid_size.y * 0.5))):
				crowded = true
				break
		if crowded:
			continue
		return cell
	return Vector2(-1, -1)

static func _weighted_type(rng: RandomNumberGenerator, table: Array) -> String:
	var total := 0
	for entry_variant in table:
		total += int(Dictionary(entry_variant).get("weight", 0))
	var roll := rng.randi_range(1, maxi(total, 1))
	for entry_variant in table:
		var entry: Dictionary = entry_variant
		roll -= int(entry.get("weight", 0))
		if roll <= 0:
			return str(entry.get("type", "field"))
	return "field"

static func _key(cell: Vector2) -> String:
	return "%d,%d" % [int(cell.x), int(cell.y)]
