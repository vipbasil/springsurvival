extends RefCounted

class_name WorkshopArt

const BalanceData := preload("res://scripts/data/Balance.gd")
const EngineRulesData = preload("res://scripts/data/EngineRules.gd")

const TAPE := Color(0.84, 0.78, 0.60)
const TAPE_SHADE := Color(0.68, 0.61, 0.42)
const STEEL_DARK := Color(0.10, 0.10, 0.11)
const SHADOW := Color(0.0, 0.0, 0.0, 0.24)
const ACCENT := Color(0.80, 0.66, 0.27)
const ACCENT_DIM := Color(0.53, 0.43, 0.18)
const PANEL_BORDER := Color(0.47, 0.40, 0.24)
const STEEL := Color(0.20, 0.21, 0.24)
const STEEL_LIGHT := Color(0.30, 0.31, 0.35)
const PANEL_INNER := Color(0.16, 0.17, 0.19)
const BLUEPRINT_NAVY := Color(0.14, 0.22, 0.38)
const BLUEPRINT_HEADER := Color(0.42, 0.50, 0.64)
const MACHINE_CARD := Color(0.44, 0.17, 0.15)
const MACHINE_CARD_LIGHT := Color(0.55, 0.23, 0.20)
const MACHINE_CARD_SHADE := Color(0.26, 0.11, 0.10)
const TEXT := Color(0.92, 0.89, 0.82)
const TAPE_HOLE := Color(0.20, 0.18, 0.13)
const BIO_ENERGY := Color(0.24, 0.75, 0.44)
const DANGER := Color(0.56, 0.23, 0.17)
const PAPER_PANEL := Color(0.86, 0.80, 0.67)
const PAPER_PANEL_SHADE := Color(0.74, 0.67, 0.49)
const FONT_SIZE_CARD_TITLE := 8
const FONT_SIZE_CARD_META := 6
const FONT_SIZE_CARD_VALUE := 9
const FONT_SIZE_VALUE := 12
const FONT_SIZE_STAT_VALUE := 12
const STAT_ICON_SIZE := 18.0
const STAT_ICON_GAP := 3.0
const CARD_VARIANTS := {
	"machine": {
		"card_class": "machine",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": ACCENT_DIM,
	},
	"tape_programmed": {
		"card_class": "medium",
		"face_fill": TAPE,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": null,
	},
	"tape_blank": {
		"card_class": "medium",
		"face_fill": Color(0.22, 0.23, 0.25),
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": null,
	},
	"power": {
		"card_class": "charge",
		"face_fill": TAPE,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.68, 0.60, 0.40),
	},
	"operator": {
		"card_class": "agent",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": null,
	},
	"location": {
		"card_class": "place",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.42, 0.38, 0.24),
	},
	"enemy": {
		"card_class": "threat",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.48, 0.20, 0.18),
	},
	"material": {
		"card_class": "material",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.55, 0.49, 0.31),
	},
	"equipment": {
		"card_class": "material",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.48, 0.41, 0.24),
	},
	"blueprint": {
		"card_class": "medium",
		"face_fill": BLUEPRINT_NAVY,
		"band_fill": BLUEPRINT_HEADER,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.53, 0.60, 0.74),
	},
	"structure": {
		"card_class": "material",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": Color(0.55, 0.49, 0.31),
	},
	"mechanism": {
		"card_class": "machine",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": ACCENT_DIM,
	},
	"drone": {
		"card_class": "agent",
		"face_fill": null,
		"art_fill": PAPER_PANEL,
		"art_border": PANEL_BORDER,
		"info_rule_color": null,
	},
}
const BLUEPRINT_MACHINE_TOKENS := {
	"BENCH": "bench",
	"ROUTE TABLE": "route",
	"CHARGE MACHINE": "charge",
	"JOURNAL": "journal",
	"TRASH": "trash",
}
const BLUEPRINT_MATERIAL_TOKENS := {
	"METAL": "metal",
	"SPRING": "spring",
	"BIOMASS": "biomass",
	"FIBER": "fiber",
	"HIDE": "hide",
	"BONE": "bone",
	"PAPER": "paper",
	"ALGAE": "algae",
	"BACTERIA": "bacteria",
	"MEALWORMS": "mealworms",
	"MUSHROOMS": "mushrooms",
	"GROWTH MEDIUM": "growth_medium",
	"DRY RATIONS": "dry_rations",
	"ALGAE CAKE": "algae_cake",
	"MEDICINE": "medicine",
	"MOULD": "mould",
	"VEGETABLES": "vegetables",
	"PRESERVES": "preserves",
	"WASTE": "waste",
	"SEEDS": "seeds",
	"STEEPING JAR": "steeping_jar",
	"BARK TEA": "bark_tea",
	"FERTILISER": "fertiliser",
}
const BLUEPRINT_ENEMY_TOKENS := {
	"SURVEILLANCE DRONE": "surveillance_drone",
	"INFANTRY DRONE": "infantry_drone",
	"STALKER": "stalker",
	"GRIZZLY": "grizzly",
	"WOLF PACK": "wolf_pack",
	"WARDEN": "warden",
}
const BLUEPRINT_LOCATION_TOKENS := {
	"POND": "pond",
	"CRATER": "crater",
	"TOWER": "tower",
	"SURVEILLANCE ZONE": "surveillance_zone",
	"FACILITY": "facility",
	"BUNKER": "bunker",
	"CACHE": "cache",
	"FIELD": "field",
	"GARDEN": "garden",
	"DUMP": "dump",
	"NEST": "nest",
	"RUIN": "ruin",
}
const BLUEPRINT_SPECIAL_TOKENS := {
	"OPERATOR": {"kind": "operator"},
	"PROGRAMMED TAPE": {"kind": "tape", "value": true},
	"BLANK TAPE": {"kind": "tape", "value": false},
	"SPRING CHARGE": {"kind": "material", "value": "power_unit"},
	"POWER UNIT": {"kind": "material", "value": "power_unit"},
	"SPIDER DRONE": {"kind": "drone", "value": "spider"},
	"BUTTERFLY DRONE": {"kind": "drone", "value": "butterfly"},
	"MANTIS DRONE": {"kind": "drone", "value": "mantis"},
	"TANK": {"kind": "crafted", "value": "tank"},
	"MUSHROOM BED": {"kind": "crafted", "value": "mushroom_bed"},
	"FERMENTING JAR": {"kind": "crafted", "value": "fermenting_jar"},
	"ROOM": {"kind": "crafted", "value": "room"},
	"TOOL CHEST": {"kind": "crafted", "value": "tool_chest"},
	"BROOD CAGE": {"kind": "crafted", "value": "brood_cage"},
	"ARCHIVE SHELF": {"kind": "crafted", "value": "archive_shelf"},
	"SHELTER PANEL": {"kind": "crafted", "value": "shelter_panel"},
	"KNIFE": {"kind": "equipment", "value": "knife"},
	"SHOVEL": {"kind": "equipment", "value": "shovel"},
	"BOW": {"kind": "equipment", "value": "bow"},
	"MACHETE": {"kind": "equipment", "value": "machete"},
	"HIDE CLOAK": {"kind": "equipment", "value": "hide_cloak"},
	"RIFLE": {"kind": "equipment", "value": "rifle"},
	"SHOCK BATON": {"kind": "equipment", "value": "shock_baton"},
	"PLATE MAIL": {"kind": "equipment", "value": "plate_mail"},
	"SCRAP VEST": {"kind": "equipment", "value": "scrap_vest"},
	"TOOL KIT": {"kind": "equipment", "value": "tool_kit"},
	"RIOT GEAR": {"kind": "equipment", "value": "riot_gear"},
}

static var _spider_bot_art: Texture2D = null
static var _butterfly_bot_art: Texture2D = null
static var _mantis_bot_art: Texture2D = null
static var _spring_icon_art: Texture2D = null
static var _tape_device_art: Texture2D = null
static var _bench_machine_art: Texture2D = null
static var _trash_machine_art: Texture2D = null
static var _charge_machine_art: Texture2D = null
static var _journal_machine_art: Texture2D = null
static var _enemy_grizzly_art: Texture2D = null
static var _enemy_infantry_drone_art: Texture2D = null
static var _enemy_stalker_art: Texture2D = null
static var _enemy_surveillance_drone_art: Texture2D = null
static var _enemy_wolf_pack_art: Texture2D = null
static var _enemy_warden_art: Texture2D = null
static var _dog_unit_art: Texture2D = null
static var _material_hide_art: Texture2D = null
static var _material_biomass_art: Texture2D = null
static var _material_bone_art: Texture2D = null
static var _material_waste_art: Texture2D = null
static var _equipment_clockwork_engine_art: Texture2D = null
static var _equipment_loop_engine_art: Texture2D = null
static var _equipment_drum_engine_art: Texture2D = null
static var _equipment_whisker_art: Texture2D = null
static var _equipment_scent_tube_art: Texture2D = null
static var _equipment_light_cell_art: Texture2D = null
static var _equipment_spring_scale_art: Texture2D = null
static var _equipment_tension_gauge_art: Texture2D = null
static var _equipment_lodestone_art: Texture2D = null
static var _material_dry_rations_art: Texture2D = null
static var _material_medicine_art: Texture2D = null
static var _material_growth_medium_art: Texture2D = null
static var _material_algae_art: Texture2D = null
static var _material_bacteria_art: Texture2D = null
static var _material_mealworms_art: Texture2D = null
static var _material_fertiliser_art: Texture2D = null
static var _material_fiber_art: Texture2D = null
static var _material_paper_art: Texture2D = null
static var _material_metal_art: Texture2D = null
static var _material_mushrooms_art: Texture2D = null
static var _material_mould_art: Texture2D = null
static var _material_vegetables_art: Texture2D = null
static var _material_seeds_art: Texture2D = null
static var _location_garden_formula_art: Texture2D = null
static var _material_bark_tea_art: Texture2D = null
static var _equipment_knife_art: Texture2D = null
static var _equipment_bow_art: Texture2D = null
static var _equipment_plate_mail_art: Texture2D = null
static var _equipment_hide_cloak_art: Texture2D = null
static var _equipment_tool_kit_art: Texture2D = null
static var _equipment_machete_art: Texture2D = null
static var _equipment_scrap_vest_art: Texture2D = null
static var _equipment_shock_baton_art: Texture2D = null
static var _equipment_rifle_art: Texture2D = null
static var _equipment_riot_gear_art: Texture2D = null
static var _crafted_tank_art: Texture2D = null
static var _crafted_mushroom_bed_art: Texture2D = null
static var _crafted_fermenting_jar_art: Texture2D = null
static var _crafted_room_art: Texture2D = null
static var _equipment_shovel_art: Texture2D = null
static var _material_preserves_art: Texture2D = null
static var _crafted_tool_chest_art: Texture2D = null
static var _crafted_brood_cage_art: Texture2D = null
static var _crafted_archive_shelf_art: Texture2D = null
static var _crafted_shelter_panel_art: Texture2D = null
static var _attack_stat_icon_art: Texture2D = null
static var _armor_stat_icon_art: Texture2D = null
static var _hp_stat_icon_art: Texture2D = null
static var _sick_icon_art: Texture2D = null
static var _utility_stat_icon_art: Texture2D = null
static var _operator_id_art: Texture2D = null
static var _location_bunker_formula_art: Texture2D = null
static var _location_cache_formula_art: Texture2D = null
static var _location_pond_formula_art: Texture2D = null
static var _location_crater_formula_art: Texture2D = null
static var _location_tower_formula_art: Texture2D = null
static var _location_surveillance_formula_art: Texture2D = null
static var _location_facility_formula_art: Texture2D = null
static var _location_field_formula_art: Texture2D = null
static var _location_dump_formula_art: Texture2D = null
static var _location_nest_formula_art: Texture2D = null
static var _location_ruin_formula_art: Texture2D = null

static func _load_imported_texture(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as Texture2D

static func load_svg_texture(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		# Exported builds (e.g. web) ship only the imported texture, not the raw file.
		return _load_imported_texture(path)
	var svg_text: String = FileAccess.get_file_as_string(path)
	if svg_text.is_empty():
		return null
	var image := Image.new()
	var err := image.load_svg_from_string(svg_text)
	if err != OK:
		return null
	return ImageTexture.create_from_image(image)

static func load_texture_asset(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		# Exported builds (e.g. web) ship only the imported texture, not the raw file.
		return _load_imported_texture(path)
	var image := Image.new()
	var err := image.load(path)
	if err != OK:
		return null
	return ImageTexture.create_from_image(image)

static func draw_room_shell(canvas: Control, size: Vector2, wall_dark: Color, wall_mid: Color, wall_band: Color, floor: Color, floor_seam: Color) -> void:
	var wall_rect := Rect2(Vector2.ZERO, Vector2(size.x, size.y * 0.72))
	var floor_rect := Rect2(Vector2(0.0, wall_rect.end.y), Vector2(size.x, size.y - wall_rect.end.y))
	canvas.draw_rect(wall_rect, wall_dark)
	canvas.draw_rect(Rect2(Vector2(0.0, 96.0), Vector2(size.x, wall_rect.size.y - 96.0)), wall_mid)
	canvas.draw_rect(Rect2(Vector2(0.0, wall_rect.end.y - 36.0), Vector2(size.x, 36.0)), wall_band)
	canvas.draw_rect(floor_rect, floor)
	for seam_index in range(12):
		var seam_x := floor_rect.position.x + seam_index * (floor_rect.size.x / 11.0)
		canvas.draw_line(
			Vector2(seam_x, floor_rect.position.y + 8.0),
			Vector2(seam_x - 18.0, floor_rect.end.y),
			floor_seam,
			2.0
		)

static func draw_location_glyph(canvas: Control, rect: Rect2, location_type: String, image_seed: int, bunker_texture: Texture2D, cache_texture: Texture2D, pond_texture: Texture2D, crater_texture: Texture2D, tower_texture: Texture2D, surveillance_texture: Texture2D, facility_texture: Texture2D, field_texture: Texture2D, dump_texture: Texture2D, nest_texture: Texture2D, ruin_texture: Texture2D) -> void:
	var location_texture := _get_location_texture(location_type, bunker_texture, cache_texture, pond_texture, crater_texture, tower_texture, surveillance_texture, facility_texture, field_texture, dump_texture, nest_texture, ruin_texture)
	if _draw_texture_fit(canvas, location_texture, rect, 1.0):
		return
	_draw_art_label(canvas, rect, location_type)

static func _get_location_texture(location_type: String, bunker_texture: Texture2D, cache_texture: Texture2D, pond_texture: Texture2D, crater_texture: Texture2D, tower_texture: Texture2D, surveillance_texture: Texture2D, facility_texture: Texture2D, field_texture: Texture2D, dump_texture: Texture2D, nest_texture: Texture2D, ruin_texture: Texture2D) -> Texture2D:
	match location_type:
		"tower":
			return tower_texture
		"surveillance_zone":
			return surveillance_texture
		"cache":
			return cache_texture
		"bunker":
			return bunker_texture
		"pond":
			return pond_texture
		"crater":
			return crater_texture
		"facility":
			return facility_texture
		"field":
			return field_texture
		"dump":
			return dump_texture
		"nest":
			return nest_texture
		"ruin":
			return ruin_texture
		_:
			return _get_formula_location_texture(location_type)

## The location card's art (the SVG icon) for a location type, or null.
static func get_location_texture(location_type: String) -> Texture2D:
	return _get_formula_location_texture(location_type)

static func _get_formula_location_texture(location_type: String) -> Texture2D:
	match location_type:
		"bunker":
			if _location_bunker_formula_art == null:
				_location_bunker_formula_art = load_svg_texture("res://assets/cards/location_bunker.svg")
			return _location_bunker_formula_art
		"cache":
			if _location_cache_formula_art == null:
				_location_cache_formula_art = load_svg_texture("res://assets/cards/location_cache.svg")
			return _location_cache_formula_art
		"pond":
			if _location_pond_formula_art == null:
				_location_pond_formula_art = load_svg_texture("res://assets/cards/location_pond.svg")
			return _location_pond_formula_art
		"crater":
			if _location_crater_formula_art == null:
				_location_crater_formula_art = load_svg_texture("res://assets/cards/location_crater.svg")
			return _location_crater_formula_art
		"tower":
			if _location_tower_formula_art == null:
				_location_tower_formula_art = load_svg_texture("res://assets/cards/location_tower.svg")
			return _location_tower_formula_art
		"surveillance_zone":
			if _location_surveillance_formula_art == null:
				_location_surveillance_formula_art = load_svg_texture("res://assets/cards/location_surveillance_zone.svg")
			return _location_surveillance_formula_art
		"facility":
			if _location_facility_formula_art == null:
				_location_facility_formula_art = load_svg_texture("res://assets/cards/location_facility.svg")
			return _location_facility_formula_art
		"garden":
			if _location_garden_formula_art == null:
				_location_garden_formula_art = load_texture_asset("res://assets/cards/location_garden.png")
			return _location_garden_formula_art
		"field":
			if _location_field_formula_art == null:
				_location_field_formula_art = load_svg_texture("res://assets/cards/location_field.svg")
			return _location_field_formula_art
		"dump":
			if _location_dump_formula_art == null:
				_location_dump_formula_art = load_svg_texture("res://assets/cards/location_dump.svg")
			return _location_dump_formula_art
		"nest":
			if _location_nest_formula_art == null:
				_location_nest_formula_art = load_svg_texture("res://assets/cards/location_nest.svg")
			return _location_nest_formula_art
		"ruin":
			if _location_ruin_formula_art == null:
				_location_ruin_formula_art = load_svg_texture("res://assets/cards/location_ruin.svg")
			return _location_ruin_formula_art
		_:
			return null

static func _draw_art_label(canvas: Control, rect: Rect2, label: String, fill: Variant = null, border: Variant = null, font_size: int = FONT_SIZE_CARD_META, color: Color = STEEL_DARK) -> void:
	if fill != null:
		_draw_framed_panel(canvas, rect, 0.0, fill, border if border != null else PANEL_BORDER)
	_draw_text_token(canvas, rect, label, font_size, color)

static func _draw_text_token(canvas: Control, rect: Rect2, label: String, font_size: int = FONT_SIZE_CARD_META, color: Color = STEEL_DARK) -> void:
	var text := label.strip_edges().replace("_", " ").replace("-", " ").to_upper()
	if text.is_empty():
		return
	var font := ThemeDB.fallback_font
	var baseline := rect.position.y + (rect.size.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size)
	canvas.draw_string(font, Vector2(rect.position.x, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size, color)

static func _draw_equipment_slot_row(canvas: Control, rect: Rect2, slots: Array) -> void:
	if rect.size.x <= 12.0 or rect.size.y <= 8.0:
		return
	var slot_count: int = 3
	var gap: float = 4.0
	var cell_side: float = floor(minf(rect.size.y, (rect.size.x - gap * float(slot_count - 1)) / float(slot_count)))
	if cell_side < 8.0:
		return
	var row_width: float = cell_side * float(slot_count) + gap * float(slot_count - 1)
	var start: Vector2 = Vector2(rect.position.x + (rect.size.x - row_width) * 0.5, rect.position.y + (rect.size.y - cell_side) * 0.5)
	for slot_index in range(slot_count):
		var cell_rect := Rect2(start + Vector2(float(slot_index) * (cell_side + gap), 0.0), Vector2.ONE * cell_side)
		canvas.draw_rect(cell_rect, Color(0.90, 0.85, 0.73, 0.92))
		canvas.draw_rect(cell_rect, PANEL_BORDER, false, 1.0)
		var slot_item_type := ""
		var slot_display_name := ""
		if slot_index < slots.size() and typeof(slots[slot_index]) == TYPE_DICTIONARY:
			var slot_data: Dictionary = slots[slot_index]
			slot_item_type = str(slot_data.get("item_type", ""))
			slot_display_name = str(slot_data.get("display_name", ""))
		if slot_item_type.is_empty():
			canvas.draw_rect(cell_rect.grow(-2.0), Color(0.63, 0.57, 0.43, 0.18))
			continue
		var item_label := slot_display_name if not slot_display_name.is_empty() else slot_item_type
		if not _draw_texture_fit(canvas, _get_equipment_texture(slot_item_type), cell_rect, 1.0):
			_draw_text_token(canvas, cell_rect, _get_equipment_slot_label(item_label), FONT_SIZE_CARD_META, STEEL_DARK)

static func _get_equipment_slot_label(item_name: String) -> String:
	var normalized := item_name.strip_edges().to_upper()
	if normalized.is_empty():
		return ""
	var words := normalized.split(" ", false)
	if words.size() >= 2:
		return "%s%s" % [words[0].substr(0, 1), words[1].substr(0, 1)]
	return normalized.substr(0, mini(normalized.length(), 2))

static func _get_machine_card_title(kind: String) -> String:
	match kind:
		"bench":
			return "BENCH"
		"route":
			return "ROUTE TABLE"
		"charge":
			return "CHARGE"
		"journal":
			return "JOURNAL"
		"trash":
			return "TRASH"
		_:
			return kind.replace("_", " ").to_upper()

static func _get_drone_card_title(slot: Dictionary) -> String:
	var explicit_type := str(slot.get("drone_type", ""))
	match explicit_type:
		"spider":
			return "SPIDER DRONE"
		"butterfly":
			return "BUTTERFLY"
		"mantis":
			return "MANTIS DRONE"
		_:
			return explicit_type.replace("_", " ").to_upper() if not explicit_type.is_empty() else "DRONE"

static func _get_band_title_rect(face_rect: Rect2) -> Rect2:
	return Rect2(Vector2(face_rect.position.x + 8.0, face_rect.position.y + 1.0), Vector2(face_rect.size.x - 16.0, 10.0))

static func _draw_band_title(canvas: Control, face_rect: Rect2, label: String, color: Color) -> void:
	var title := _trim_card_label(label.to_upper(), 18)
	if title.is_empty():
		return
	_draw_card_text(canvas, _get_band_title_rect(face_rect), title, "title_center", color)

static func _get_stat_icon_texture(stat_name: String) -> Texture2D:
	match stat_name:
		"energy":
			if _spring_icon_art == null:
				_spring_icon_art = load_svg_texture("res://assets/cards/power_icon.svg")
			return _spring_icon_art
		"attack":
			if _attack_stat_icon_art == null:
				_attack_stat_icon_art = load_svg_texture("res://assets/cards/swordicon.svg")
			return _attack_stat_icon_art
		"armor":
			if _armor_stat_icon_art == null:
				_armor_stat_icon_art = load_svg_texture("res://assets/cards/shieldicon.svg")
			return _armor_stat_icon_art
		"hp":
			if _hp_stat_icon_art == null:
				_hp_stat_icon_art = load_svg_texture("res://assets/cards/hearticon.svg")
			return _hp_stat_icon_art
		"utility":
			if _utility_stat_icon_art == null:
				_utility_stat_icon_art = load_svg_texture("res://assets/cards/book_icon.svg")
			return _utility_stat_icon_art
		_:
			return null

static func _draw_stat_icon(canvas: Control, rect: Rect2, stat_icon: String, color: Color) -> void:
	if _draw_texture_fit(canvas, _get_stat_icon_texture(stat_icon), rect):
		return
	match stat_icon:
		"stealth":
			_draw_stealth_stat_icon(canvas, rect, color)
		_:
			_draw_text_token(canvas, rect, stat_icon, FONT_SIZE_CARD_META, color)

static func _draw_stealth_stat_icon(canvas: Control, rect: Rect2, color: Color) -> void:
	var inset := maxf(1.0, floor(minf(rect.size.x, rect.size.y) * 0.12))
	var icon_rect := rect.grow(-inset)
	var center := icon_rect.get_center()
	var left := Vector2(icon_rect.position.x, center.y)
	var top := Vector2(center.x, icon_rect.position.y)
	var right := Vector2(icon_rect.end.x, center.y)
	var bottom := Vector2(center.x, icon_rect.end.y)
	canvas.draw_line(left, top, color, 1.2)
	canvas.draw_line(top, right, color, 1.2)
	canvas.draw_line(right, bottom, color, 1.2)
	canvas.draw_line(bottom, left, color, 1.2)
	canvas.draw_circle(center, maxf(minf(icon_rect.size.x, icon_rect.size.y) * 0.16, 1.2), color)

static func _draw_stat_icon_value(canvas: Control, rect: Rect2, stat_icon: String, value_text: String, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var font_size := FONT_SIZE_CARD_VALUE
	var icon_side := minf(rect.size.y - 1.0, 9.0)
	var gap := 2.0
	var text_width := font.get_string_size(value_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
	var group_width := icon_side + gap + text_width
	var group_start_x := rect.position.x + (rect.size.x - group_width) * 0.5
	var icon_rect := Rect2(Vector2(group_start_x, rect.position.y + (rect.size.y - icon_side) * 0.5), Vector2(icon_side, icon_side))
	_draw_stat_icon(canvas, icon_rect, stat_icon, color)
	var value_rect := Rect2(Vector2(icon_rect.end.x + gap, rect.position.y), Vector2(text_width + 2.0, rect.size.y))
	var baseline := value_rect.position.y + (value_rect.size.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size)
	canvas.draw_string(font, Vector2(value_rect.position.x, baseline), value_text, HORIZONTAL_ALIGNMENT_LEFT, value_rect.size.x, font_size, color)

static func _draw_stat_icon_pair_row(canvas: Control, rect: Rect2, left_icon: String, left_value: String, right_icon: String, right_value: String, color: Color) -> void:
	var half_width := rect.size.x * 0.5
	_draw_stat_icon_value(canvas, Rect2(rect.position, Vector2(half_width, rect.size.y)), left_icon, left_value, color)
	_draw_stat_icon_value(canvas, Rect2(Vector2(rect.position.x + half_width, rect.position.y), Vector2(half_width, rect.size.y)), right_icon, right_value, color)

static func _draw_stat_icon_single_row(canvas: Control, rect: Rect2, stat_icon: String, value_text: String, color: Color) -> void:
	_draw_stat_icon_value(canvas, rect, stat_icon, value_text, color)

static func _draw_operator_meta_row(canvas: Control, rect: Rect2, energy: int, hp: int, color: Color) -> void:
	var half_width := rect.size.x * 0.5
	_draw_stat_icon_value(canvas, Rect2(rect.position, Vector2(half_width, rect.size.y)), "energy", str(energy), color)
	_draw_stat_icon_value(canvas, Rect2(Vector2(rect.position.x + half_width, rect.position.y), Vector2(half_width, rect.size.y)), "hp", str(hp), color)

static func _draw_unit_stat_cell(canvas: Control, rect: Rect2, stat_icon: String, value_text: String, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var font_size := FONT_SIZE_STAT_VALUE
	var icon_side := STAT_ICON_SIZE
	var gap := STAT_ICON_GAP
	var text_width := font.get_string_size(value_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
	var group_width := icon_side + gap + text_width
	var start_x := rect.position.x + (rect.size.x - group_width) * 0.5
	var icon_rect := Rect2(Vector2(start_x, rect.position.y + (rect.size.y - icon_side) * 0.5), Vector2(icon_side, icon_side))
	_draw_stat_icon(canvas, icon_rect, stat_icon, color)
	var value_rect := Rect2(Vector2(icon_rect.end.x + gap, rect.position.y), Vector2(text_width + 1.0, rect.size.y))
	var baseline := value_rect.position.y + (value_rect.size.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size)
	canvas.draw_string(font, Vector2(value_rect.position.x, baseline), value_text, HORIZONTAL_ALIGNMENT_LEFT, value_rect.size.x, font_size, color)

static func _draw_operator_stat_grid(canvas: Control, rect: Rect2, operator_state: Dictionary, color: Color) -> void:
	var gap: float = 1.0
	var cell_width: float = floor((rect.size.x - gap) * 0.5)
	var cell_height: float = floor((rect.size.y - gap) * 0.5)
	var left_x: float = rect.position.x
	var right_x: float = rect.end.x - cell_width
	var top_y: float = rect.position.y
	var bottom_y: float = rect.end.y - cell_height
	var totals: Dictionary = Dictionary(operator_state.get("combat_totals", operator_state.get("equipment_totals", {})))
	_draw_unit_stat_cell(canvas, Rect2(Vector2(left_x, top_y), Vector2(cell_width, cell_height)), "energy", str(int(operator_state.get("energy", 0))), color)
	_draw_unit_stat_cell(canvas, Rect2(Vector2(right_x, top_y), Vector2(cell_width, cell_height)), "hp", str(int(operator_state.get("hp", 0))), color)
	_draw_unit_stat_cell(canvas, Rect2(Vector2(left_x, bottom_y), Vector2(cell_width, cell_height)), "attack", str(int(totals.get("attack", 0))), color)
	_draw_unit_stat_cell(canvas, Rect2(Vector2(right_x, bottom_y), Vector2(cell_width, cell_height)), "armor", str(int(totals.get("armor", 0))), color)

static func _draw_drone_stat_strip(canvas: Control, rect: Rect2, power_charge: int, totals: Dictionary, color: Color) -> void:
	var gap: float = 4.0
	var cell_width: float = floor((rect.size.x - gap * 2.0) / 3.0)
	var row_width: float = cell_width * 3.0 + gap * 2.0
	var start_x: float = rect.position.x + (rect.size.x - row_width) * 0.5
	_draw_unit_stat_cell(canvas, Rect2(Vector2(start_x, rect.position.y), Vector2(cell_width, rect.size.y)), "energy", str(maxi(power_charge, 0)), color)
	_draw_unit_stat_cell(canvas, Rect2(Vector2(start_x + cell_width + gap, rect.position.y), Vector2(cell_width, rect.size.y)), "attack", str(int(totals.get("attack", 0))), color)
	_draw_unit_stat_cell(canvas, Rect2(Vector2(start_x + (cell_width + gap) * 2.0, rect.position.y), Vector2(cell_width, rect.size.y)), "armor", str(int(totals.get("armor", 0))), color)

static func _get_location_blueprint_token_label(location_type: String) -> String:
	match location_type:
		"surveillance_zone":
			return "SCAN"
		_:
			return location_type

static func _get_machine_token_label(kind: String) -> String:
	match kind:
		"bench":
			return "BENCH"
		"route":
			return "ROUTE"
		"charge":
			return "POWER"
		"journal":
			return "LOG"
		"trash":
			return "TRASH"
		_:
			return kind

static func _get_drone_token_label(drone_type: String) -> String:
	match drone_type:
		"spider":
			return "SPIDER"
		"butterfly":
			return "WING"
		"mantis":
			return "MANTIS"
		_:
			return drone_type

static func _get_blueprint_token_text(token_name: String) -> String:
	var spec := _get_blueprint_token_spec(token_name)
	match str(spec.get("kind", "")):
		"operator":
			return "OP"
		"machine":
			return _get_machine_token_label(str(spec.get("value", "")))
		"material":
			return str(spec.get("value", ""))
		"tape":
			return "TAPE" if bool(spec.get("value", false)) else "BLANK"
		"power":
			return "PWR"
		"drone":
			return _get_drone_token_label(str(spec.get("value", "")))
		"enemy":
			return str(spec.get("value", ""))
		"location":
			return _get_location_blueprint_token_label(str(spec.get("value", "")))
		_:
			return token_name

static func _draw_poly_outline(canvas: Control, points: PackedVector2Array, color: Color, width: float) -> void:
	if points.size() < 2:
		return
	for index in range(points.size()):
		var a: Vector2 = points[index]
		var b: Vector2 = points[(index + 1) % points.size()]
		canvas.draw_line(a, b, color, width)

static func _fit_rect(rect: Rect2, inset: float = 0.0) -> Rect2:
	return rect.grow(-inset)

static func _draw_texture_fit(canvas: Control, texture: Texture2D, rect: Rect2, inset: float = 0.0) -> bool:
	if texture == null:
		return false
	var fit_rect := _fit_rect(rect, inset)
	var texture_size := texture.get_size()
	if texture_size.x > 0.0 and texture_size.y > 0.0:
		var scale := minf(fit_rect.size.x / texture_size.x, fit_rect.size.y / texture_size.y)
		var draw_size := texture_size * scale
		var draw_rect := Rect2(fit_rect.position + (fit_rect.size - draw_size) * 0.5, draw_size)
		canvas.draw_texture_rect(texture, draw_rect, false)
		return true
	canvas.draw_texture_rect(texture, fit_rect, false)
	return true

static func _draw_framed_panel(canvas: Control, rect: Rect2, inset: float, fill: Color, border: Color = PANEL_BORDER) -> Rect2:
	var panel_rect := _fit_rect(rect, inset)
	canvas.draw_rect(panel_rect, fill)
	canvas.draw_rect(panel_rect, border, false, 1.0)
	return panel_rect

static func _get_machine_texture(kind: String) -> Texture2D:
	match kind:
		"bench":
			if _bench_machine_art == null:
				_bench_machine_art = load_svg_texture("res://assets/cards/bench_fixed_v2.svg")
			return _bench_machine_art
		"journal":
			if _journal_machine_art == null:
				_journal_machine_art = load_svg_texture("res://assets/cards/journal.svg")
			return _journal_machine_art
		"trash":
			if _trash_machine_art == null:
				_trash_machine_art = load_svg_texture("res://assets/cards/trash_.svg")
			return _trash_machine_art
		"charge":
			if _charge_machine_art == null:
				_charge_machine_art = load_svg_texture("res://assets/cards/power.svg")
			return _charge_machine_art
		_:
			return null

static func _get_enemy_texture(enemy_type: String) -> Texture2D:
	match enemy_type:
		"grizzly":
			if _enemy_grizzly_art == null:
				_enemy_grizzly_art = load_svg_texture("res://assets/cards/grizzly.svg")
			return _enemy_grizzly_art
		"infantry_drone":
			if _enemy_infantry_drone_art == null:
				_enemy_infantry_drone_art = load_svg_texture("res://assets/cards/infantery_drone.svg")
			return _enemy_infantry_drone_art
		"stalker":
			if _enemy_stalker_art == null:
				_enemy_stalker_art = load_svg_texture("res://assets/cards/stalkerk.svg")
			return _enemy_stalker_art
		"surveillance_drone":
			if _enemy_surveillance_drone_art == null:
				_enemy_surveillance_drone_art = load_svg_texture("res://assets/cards/surveillance_drone.svg")
			return _enemy_surveillance_drone_art
		"wolf_pack":
			if _enemy_wolf_pack_art == null:
				_enemy_wolf_pack_art = load_svg_texture("res://assets/cards/woolfspack.svg")
			return _enemy_wolf_pack_art
		"warden":
			if _enemy_warden_art == null:
				_enemy_warden_art = load_svg_texture("res://assets/cards/warden.svg")
			return _enemy_warden_art
		_:
			return null

static func _get_dog_texture() -> Texture2D:
	if _dog_unit_art == null:
		_dog_unit_art = load_svg_texture("res://assets/cards/dog.svg")
	return _dog_unit_art

static func _get_material_texture(material_type: String) -> Texture2D:
	match material_type:
		"spring", "power_unit":
			if _spring_icon_art == null:
				_spring_icon_art = load_svg_texture("res://assets/cards/power_icon.svg")
			return _spring_icon_art
		"hide":
			if _material_hide_art == null:
				_material_hide_art = load_svg_texture("res://assets/cards/hide.svg")
			return _material_hide_art
		"biomass":
			if _material_biomass_art == null:
				_material_biomass_art = load_svg_texture("res://assets/cards/biomass-1.svg")
			return _material_biomass_art
		"waste":
			if _material_waste_art == null:
				_material_waste_art = load_svg_texture("res://assets/cards/waste.svg")
			return _material_waste_art
		"bone":
			if _material_bone_art == null:
				_material_bone_art = load_svg_texture("res://assets/cards/bone.svg")
			return _material_bone_art
		"dry_rations":
			if _material_dry_rations_art == null:
				_material_dry_rations_art = load_svg_texture("res://assets/cards/drymeal.svg")
			return _material_dry_rations_art
		"algae":
			if _material_algae_art == null:
				_material_algae_art = load_svg_texture("res://assets/cards/algaes.svg")
			return _material_algae_art
		"fiber":
			if _material_fiber_art == null:
				_material_fiber_art = load_svg_texture("res://assets/cards/fiber.svg")
			return _material_fiber_art
		"medicine":
			if _material_medicine_art == null:
				_material_medicine_art = load_svg_texture("res://assets/cards/medicine.svg")
			return _material_medicine_art
		"growth_medium":
			if _material_growth_medium_art == null:
				_material_growth_medium_art = load_svg_texture("res://assets/cards/substrat.svg")
			return _material_growth_medium_art
		"bacteria":
			if _material_bacteria_art == null:
				_material_bacteria_art = load_svg_texture("res://assets/cards/bacteria.svg")
			return _material_bacteria_art
		"mealworms":
			if _material_mealworms_art == null:
				_material_mealworms_art = load_svg_texture("res://assets/cards/mealworms.svg")
			return _material_mealworms_art
		"fertiliser":
			if _material_fertiliser_art == null:
				_material_fertiliser_art = load_texture_asset("res://assets/cards/fertiliser.png")
			return _material_fertiliser_art
		"paper":
			if _material_paper_art == null:
				_material_paper_art = load_svg_texture("res://assets/cards/paper.svg")
			return _material_paper_art
		"metal":
			if _material_metal_art == null:
				_material_metal_art = load_svg_texture("res://assets/cards/metal.svg")
			return _material_metal_art
		"mushrooms":
			if _material_mushrooms_art == null:
				_material_mushrooms_art = load_svg_texture("res://assets/cards/moushrooms.svg")
			return _material_mushrooms_art
		"preserves":
			if _material_preserves_art == null:
				_material_preserves_art = load_texture_asset("res://assets/cards/preserves.png")
			return _material_preserves_art
		"vegetables":
			if _material_vegetables_art == null:
				_material_vegetables_art = load_texture_asset("res://assets/cards/vegetables.png")
			return _material_vegetables_art
		"seeds":
			if _material_seeds_art == null:
				_material_seeds_art = load_texture_asset("res://assets/cards/seeds.png")
			return _material_seeds_art
		"mould":
			if _material_mould_art == null:
				_material_mould_art = load_texture_asset("res://assets/cards/mould.png")
			return _material_mould_art
		"bark_tea", "steeping_jar":
			if _material_bark_tea_art == null:
				_material_bark_tea_art = load_texture_asset("res://assets/cards/bark_tea.png")
			return _material_bark_tea_art
		_:
			return null

static func _get_drone_texture(drone_type: String) -> Texture2D:
	match drone_type:
		"spider":
			if _spider_bot_art == null:
				_spider_bot_art = load_svg_texture("res://assets/cards/spider_optimized_trace.svg")
			return _spider_bot_art
		"butterfly":
			if _butterfly_bot_art == null:
				_butterfly_bot_art = load_svg_texture("res://assets/cards/butterfly_from_image_vectorized.svg")
			return _butterfly_bot_art
		"mantis":
			if _mantis_bot_art == null:
				_mantis_bot_art = load_svg_texture("res://assets/cards/mantis_drone.svg")
			return _mantis_bot_art
		_:
			return null

static func _get_equipment_texture(equipment_type: String) -> Texture2D:
	match equipment_type:
		"shovel":
			if _equipment_shovel_art == null:
				_equipment_shovel_art = load_texture_asset("res://assets/cards/shovel.png")
			return _equipment_shovel_art
		"lodestone":
			if _equipment_lodestone_art == null:
				_equipment_lodestone_art = load_svg_texture("res://assets/cards/lodestone.svg")
			return _equipment_lodestone_art
		"tension_gauge":
			if _equipment_tension_gauge_art == null:
				_equipment_tension_gauge_art = load_svg_texture("res://assets/cards/tension_gauge.svg")
			return _equipment_tension_gauge_art
		"spring_scale":
			if _equipment_spring_scale_art == null:
				_equipment_spring_scale_art = load_svg_texture("res://assets/cards/spring_scale.svg")
			return _equipment_spring_scale_art
		"light_cell":
			if _equipment_light_cell_art == null:
				_equipment_light_cell_art = load_svg_texture("res://assets/cards/light_cell.svg")
			return _equipment_light_cell_art
		"scent_tube":
			if _equipment_scent_tube_art == null:
				_equipment_scent_tube_art = load_svg_texture("res://assets/cards/scent_tube.svg")
			return _equipment_scent_tube_art
		"whisker":
			if _equipment_whisker_art == null:
				_equipment_whisker_art = load_svg_texture("res://assets/cards/whisker.svg")
			return _equipment_whisker_art
		"drum_engine":
			if _equipment_drum_engine_art == null:
				_equipment_drum_engine_art = load_svg_texture("res://assets/cards/drum_engine.svg")
			return _equipment_drum_engine_art
		"loop_engine":
			if _equipment_loop_engine_art == null:
				_equipment_loop_engine_art = load_svg_texture("res://assets/cards/loop_engine.svg")
			return _equipment_loop_engine_art
		"clockwork_engine":
			if _equipment_clockwork_engine_art == null:
				_equipment_clockwork_engine_art = load_svg_texture("res://assets/cards/clockwork_engine.svg")
			return _equipment_clockwork_engine_art
		"knife":
			if _equipment_knife_art == null:
				_equipment_knife_art = load_svg_texture("res://assets/cards/knife.svg")
			return _equipment_knife_art
		"bow":
			if _equipment_bow_art == null:
				_equipment_bow_art = load_svg_texture("res://assets/cards/bow.svg")
			return _equipment_bow_art
		"plate_mail":
			if _equipment_plate_mail_art == null:
				_equipment_plate_mail_art = load_svg_texture("res://assets/cards/platemail.svg")
			return _equipment_plate_mail_art
		"hide_cloak":
			if _equipment_hide_cloak_art == null:
				_equipment_hide_cloak_art = load_svg_texture("res://assets/cards/hide_cloak.svg")
			return _equipment_hide_cloak_art
		"tool_kit":
			if _equipment_tool_kit_art == null:
				_equipment_tool_kit_art = load_svg_texture("res://assets/cards/tools.svg")
			return _equipment_tool_kit_art
		"machete":
			if _equipment_machete_art == null:
				_equipment_machete_art = load_svg_texture("res://assets/cards/machete.svg")
			return _equipment_machete_art
		"scrap_vest":
			if _equipment_scrap_vest_art == null:
				_equipment_scrap_vest_art = load_svg_texture("res://assets/cards/scrap_vest.svg")
			return _equipment_scrap_vest_art
		"shock_baton":
			if _equipment_shock_baton_art == null:
				_equipment_shock_baton_art = load_svg_texture("res://assets/cards/shock_baton.svg")
			return _equipment_shock_baton_art
		"rifle":
			if _equipment_rifle_art == null:
				_equipment_rifle_art = load_svg_texture("res://assets/cards/rifle.svg")
			return _equipment_rifle_art
		"riot_gear":
			if _equipment_riot_gear_art == null:
				_equipment_riot_gear_art = load_svg_texture("res://assets/cards/riot_gear.svg")
			return _equipment_riot_gear_art
		_:
			return null

static func draw_machine_card(canvas: Control, rect: Rect2, kind: String, route_overlay: Callable = Callable()) -> void:
	var shell := _draw_card_variant(canvas, rect, "machine")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var machine_art_rect := _fit_rect(art_rect, 6.0)
	_draw_band_title(canvas, face_rect, _get_machine_card_title(kind), TEXT)
	match kind:
		"bench":
			_draw_programming_bench_art(canvas, machine_art_rect)
		"route":
			_draw_route_table_card_art(canvas, art_rect.grow(-3.0), route_overlay)
		"charge":
			_draw_charge_machine_art(canvas, machine_art_rect)
		"journal":
			_draw_journal_machine_art(canvas, machine_art_rect)
		"trash":
			_draw_trash_machine_art(canvas, machine_art_rect)

static func draw_trash_card(canvas: Control, rect: Rect2, active: bool) -> void:
	draw_machine_card(canvas, rect, "trash")
	if active:
		var shell := _draw_card_shell(canvas, rect, "machine", false, false)
		var info_rect: Rect2 = shell["info_rect"]
		var active_rect := Rect2(
			Vector2(info_rect.position.x + 10.0, info_rect.end.y - 5.0),
			Vector2(info_rect.size.x - 20.0, 3.0)
		)
		canvas.draw_rect(active_rect, Color(0.55, 0.22, 0.18))

const ARK_CARD_ART_PATHS := {
	"earth": "res://assets/cards/ark_earth.svg",
	"ark": "res://assets/cards/ark_station.svg",
	"exit": "res://assets/cards/ark_exit.svg",
}
static var _ark_card_art := {}

## Draws the generated art for EARTH / ARK / EXIT if its file exists.
## Returns false when it does not, so the card falls back to its drawn art.
static func _draw_ark_card_art(canvas: Control, key: String, art_rect: Rect2) -> bool:
	if not _ark_card_art.has(key):
		var path := str(ARK_CARD_ART_PATHS.get(key, ""))
		_ark_card_art[key] = load_svg_texture(path) if ResourceLoader.exists(path) or FileAccess.file_exists(path) else null
	var texture: Texture2D = _ark_card_art[key]
	if texture == null:
		return false
	canvas.draw_rect(art_rect, PAPER_PANEL)
	return _draw_texture_fit(canvas, texture, _fit_rect(art_rect, 4.0))

## EARTH: the Ark's drop zone, the watched planet.
static func draw_earth_card(canvas: Control, rect: Rect2, active: bool) -> void:
	var shell := _draw_card_variant(canvas, rect, "location", active)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	_draw_band_title(canvas, face_rect, "EARTH", Color(0.14, 0.16, 0.20))
	if _draw_ark_card_art(canvas, "earth", art_rect):
		canvas.draw_string(ThemeDB.fallback_font, Vector2(info_rect.position.x, info_rect.position.y + 15.0), "DROP ZONE", HORIZONTAL_ALIGNMENT_CENTER, info_rect.size.x, 9, Color(0.30, 0.27, 0.18))
		return
	canvas.draw_rect(art_rect, Color(0.06, 0.07, 0.10))
	for star in [Vector2(0.12, 0.18), Vector2(0.86, 0.12), Vector2(0.78, 0.86), Vector2(0.18, 0.80), Vector2(0.92, 0.55)]:
		canvas.draw_rect(Rect2(art_rect.position + art_rect.size * star, Vector2(2.0, 2.0)), Color(0.85, 0.84, 0.76))
	var center := art_rect.get_center()
	var radius := minf(art_rect.size.x, art_rect.size.y) * 0.5 - 6.0
	var cell := 4.0
	var steps := int(ceil(radius * 2.0 / cell))
	for gy in range(steps):
		for gx in range(steps):
			var offset := Vector2(-radius + (float(gx) + 0.5) * cell, -radius + (float(gy) + 0.5) * cell)
			if offset.length() > radius:
				continue
			var land := _earth_land_noise(gx, gy) > 0.56
			var shade := offset.dot(Vector2(0.6, 0.5)) / radius
			var color := Color(0.30, 0.47, 0.30) if land else Color(0.19, 0.36, 0.55)
			if gy <= 1 or gy >= steps - 2:
				color = Color(0.86, 0.88, 0.86)
			color = color.darkened(clampf(shade, 0.0, 1.0) * 0.45)
			canvas.draw_rect(Rect2(center + offset - Vector2(cell, cell) * 0.5, Vector2(cell, cell)), color)
	canvas.draw_arc(center, radius + 1.0, 0.0, TAU, 48, Color(0.55, 0.70, 0.82, 0.8), 1.5)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(info_rect.position.x, info_rect.position.y + 15.0), "DROP ZONE", HORIZONTAL_ALIGNMENT_CENTER, info_rect.size.x, 9, Color(0.30, 0.27, 0.18))

## ARK (the satellite card): the orbital refuge itself, on the workshop table.
## Stack the operator on it to report to the Ark and return to the Ark table.
static func draw_satellite_card(canvas: Control, rect: Rect2, active: bool) -> void:
	var shell := _draw_card_variant(canvas, rect, "location", active)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	_draw_band_title(canvas, face_rect, "ARK", Color(0.14, 0.16, 0.20))
	if _draw_ark_card_art(canvas, "ark", art_rect):
		canvas.draw_string(ThemeDB.fallback_font, Vector2(info_rect.position.x, info_rect.position.y + 15.0), "REPORT IN", HORIZONTAL_ALIGNMENT_CENTER, info_rect.size.x, 9, Color(0.30, 0.27, 0.18))
		return
	canvas.draw_rect(art_rect, Color(0.06, 0.07, 0.10))
	for star in [Vector2(0.10, 0.20), Vector2(0.84, 0.14), Vector2(0.72, 0.84), Vector2(0.22, 0.76), Vector2(0.90, 0.60), Vector2(0.46, 0.10)]:
		canvas.draw_rect(Rect2(art_rect.position + art_rect.size * star, Vector2(2.0, 2.0)), Color(0.85, 0.84, 0.76))
	# A sliver of Earth below, the satellite above it.
	canvas.draw_arc(art_rect.get_center() + Vector2(0.0, art_rect.size.y * 1.15), art_rect.size.y * 0.80, PI * 1.32, PI * 1.68, 24, Color(0.19, 0.36, 0.55), 6.0)
	var c := art_rect.get_center() + Vector2(0.0, -4.0)
	var u := 4.0
	var panel := Color(0.24, 0.34, 0.58)
	var panel_line := Color(0.50, 0.62, 0.82)
	var body := Color(0.80, 0.70, 0.40)
	for side in [-1.0, 1.0]:
		var panel_rect := Rect2(c + Vector2(side * u * 2.5 - (u * 6.0 if side < 0.0 else 0.0), -u * 1.5), Vector2(u * 6.0, u * 3.0))
		canvas.draw_rect(panel_rect, panel)
		for i in range(1, 3):
			var x := panel_rect.position.x + panel_rect.size.x * float(i) / 3.0
			canvas.draw_line(Vector2(x, panel_rect.position.y), Vector2(x, panel_rect.end.y), panel_line, 1.0)
		canvas.draw_rect(panel_rect, panel_line, false, 1.0)
		canvas.draw_line(c + Vector2(side * u * 1.5, 0.0), c + Vector2(side * u * 2.5, 0.0), body, 2.0)
	canvas.draw_rect(Rect2(c - Vector2(u * 1.5, u * 2.0), Vector2(u * 3.0, u * 4.0)), body)
	canvas.draw_rect(Rect2(c - Vector2(u * 1.5, u * 2.0), Vector2(u * 3.0, u * 4.0)), Color(0.45, 0.38, 0.20), false, 1.0)
	canvas.draw_line(c + Vector2(0.0, u * 2.0), c + Vector2(0.0, u * 3.5), body, 2.0)
	canvas.draw_arc(c + Vector2(0.0, u * 4.5), u * 1.2, 0.0, PI, 8, body, 2.0)
	if active:
		for ring in range(1, 3):
			canvas.draw_arc(c + Vector2(0.0, -u * 2.0), u * (1.5 + float(ring) * 1.4), PI * 1.15, PI * 1.85, 10, Color(0.94, 0.86, 0.50, 0.9), 1.0)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(info_rect.position.x, info_rect.position.y + 15.0), "REPORT IN", HORIZONTAL_ALIGNMENT_CENTER, info_rect.size.x, 9, Color(0.30, 0.27, 0.18))

## EXIT: a door. Stack an operator on it to save and close the game.
static func draw_exit_card(canvas: Control, rect: Rect2, active: bool) -> void:
	var shell := _draw_card_variant(canvas, rect, "machine", active)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	_draw_band_title(canvas, face_rect, "EXIT", TEXT)
	if _draw_ark_card_art(canvas, "exit", art_rect):
		return
	canvas.draw_rect(art_rect, PAPER_PANEL)
	var frame := Rect2(art_rect.get_center() - Vector2(22.0, 36.0), Vector2(44.0, 72.0))
	canvas.draw_rect(frame, Color(0.12, 0.16, 0.27))
	canvas.draw_rect(frame.grow(-5.0), Color(0.95, 0.91, 0.85))
	var leaf_width := 18.0 if active else 34.0
	canvas.draw_rect(Rect2(frame.position + Vector2(5.0, 5.0), Vector2(leaf_width, frame.size.y - 10.0)), Color(0.12, 0.16, 0.27))
	canvas.draw_rect(Rect2(frame.position + Vector2(5.0 + leaf_width - 7.0, frame.size.y * 0.5), Vector2(4.0, 4.0)), Color(0.85, 0.51, 0.17))

static func _earth_land_noise(x: int, y: int) -> float:
	# Smooth value noise from a few hashed lattice points: continents, not static.
	var fx := float(x) / 3.0
	var fy := float(y) / 3.0
	var ix := int(floor(fx))
	var iy := int(floor(fy))
	var tx := fx - float(ix)
	var ty := fy - float(iy)
	var a := lerpf(_earth_hash(ix, iy), _earth_hash(ix + 1, iy), tx)
	var b := lerpf(_earth_hash(ix, iy + 1), _earth_hash(ix + 1, iy + 1), tx)
	return lerpf(a, b, ty)

static func _earth_hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h % 1000) / 1000.0

static func draw_tape_card(canvas: Control, rect: Rect2, programmed: bool, label: String, selected: bool) -> void:
	var shell := _draw_card_variant(canvas, rect, "tape_programmed" if programmed else "tape_blank", selected)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var side_strip := Rect2(face_rect.position + Vector2(5.0, 8.0), Vector2(4.0, face_rect.size.y - 16.0))
	var suit_rect := _fit_rect(art_rect, 8.0)
	var band_label := "BLANK TAPE"
	canvas.draw_rect(side_strip, ACCENT if programmed else STEEL_LIGHT)
	if _tape_device_art == null:
		_tape_device_art = load_svg_texture("res://assets/cards/device_pixelperfect_fixed.svg")
	if not _draw_texture_fit(canvas, _tape_device_art, suit_rect):
		_draw_art_label(canvas, art_rect, "programmed tape" if programmed else "blank tape")
	if programmed and not label.is_empty():
		band_label = _trim_card_label(label, 18).to_upper()
	# A blank tape is a dark card: its title is light.
	_draw_band_title(canvas, face_rect, band_label, STEEL_DARK if programmed else Color("#F6E8C9"))
	if not programmed:
		canvas.draw_line(
			Vector2(info_rect.position.x + 4.0, info_rect.position.y + 10.0),
			Vector2(info_rect.end.x - 4.0, info_rect.position.y + 10.0),
			Color(0.55, 0.57, 0.60),
			1.0
		)

static func draw_power_card(canvas: Control, rect: Rect2, charge: int, max_charge: int, selected: bool) -> void:
	var shell := _draw_card_variant(canvas, rect, "power", selected)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var fill_ratio := clampf(float(charge) / float(maxi(max_charge, 1)), 0.0, 1.0)
	var number_text := str(maxi(charge, 0))
	var suit_rect := _fit_rect(art_rect, 8.0)
	var meter_rect := Rect2(Vector2(info_rect.position.x, info_rect.end.y - 2.0), Vector2(info_rect.size.x, 3.0))
	var fill_rect := Rect2(meter_rect.position, Vector2(meter_rect.size.x * fill_ratio, meter_rect.size.y))
	_draw_band_title(canvas, face_rect, "POWER UNIT", STEEL_DARK)
	if not _draw_texture_fit(canvas, _get_material_texture("power_unit"), suit_rect):
		_draw_art_label(canvas, art_rect, "power unit")
	_draw_card_text(canvas, _get_info_slot(info_rect, "value"), number_text, "value_right", STEEL_DARK)
	if fill_rect.size.x > 0.0:
		canvas.draw_rect(fill_rect, ACCENT)
	if charge <= 0:
		_draw_disabled_hatch(canvas, face_rect)

static func draw_preview_tape(canvas: Control, rect: Rect2, visible_rows: int, active_row: int) -> void:
	_draw_preview_tape(canvas, rect, visible_rows, active_row)

static func draw_power_suit(canvas: Control, rect: Rect2, charged: bool, line_width: float = 1.5) -> void:
	_draw_power_suit(canvas, rect, charged, line_width)

static func draw_disabled_hatch(canvas: Control, rect: Rect2) -> void:
	_draw_disabled_hatch(canvas, rect)

static func draw_operator_card(canvas: Control, rect: Rect2, operator_state: Dictionary, operator_name: String, focus: String, photo: Texture2D) -> void:
	var shell := _draw_card_variant(canvas, rect, "operator")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var dossier_rect := _draw_framed_panel(canvas, art_rect, 8.0, TAPE, Color(0.58, 0.50, 0.30))
	_draw_texture_fit(canvas, photo, dossier_rect)
	_draw_equipment_slot_row(canvas, Rect2(Vector2(art_rect.position.x + 18.0, art_rect.end.y - 30.0), Vector2(art_rect.size.x - 36.0, 24.0)), Array(operator_state.get("equipment_slots", [])))
	var clip_rect := Rect2(Vector2(dossier_rect.end.x - 18.0, dossier_rect.position.y + 8.0), Vector2(8.0, 18.0))
	canvas.draw_rect(clip_rect, ACCENT_DIM)
	canvas.draw_rect(clip_rect.grow(-1.0), ACCENT)
	_draw_band_title(canvas, face_rect, operator_name, TAPE)
	_draw_operator_stat_grid(canvas, info_rect, operator_state, TAPE)
	if bool(operator_state.get("sick", false)):
		draw_sick_tag(canvas, dossier_rect)

## Illness (#19): an ochre SICK tag across the top of the operator's photo.
## Sick: a queasy-face badge on the photo's top-left corner (assets/cards/sick_icon.png).
static func draw_sick_tag(canvas: CanvasItem, photo_rect: Rect2) -> void:
	if _sick_icon_art == null:
		_sick_icon_art = load_texture_asset("res://assets/cards/sick_icon.png")
	# Sits on the photo's top-left corner, half on the frame, clear of the face.
	var side := minf(26.0, photo_rect.size.x * 0.3)
	var badge := Rect2(photo_rect.position - Vector2(side * 0.4, side * 0.4), Vector2(side, side))
	if _sick_icon_art != null:
		canvas.draw_texture_rect(_sick_icon_art, badge, false)
		return
	canvas.draw_circle(badge.get_center(), side * 0.5, Color("#02273D"))
	canvas.draw_circle(badge.get_center(), side * 0.5 - 2.0, Color("#F6E8C9"))

static func draw_dog_card(canvas: Control, rect: Rect2, dog_state: Dictionary) -> void:
	var shell := _draw_card_variant(canvas, rect, "operator")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var portrait_rect := _draw_framed_panel(canvas, art_rect, 8.0, TAPE, Color(0.58, 0.50, 0.30))
	_draw_texture_fit(canvas, _get_dog_texture(), portrait_rect)
	_draw_equipment_slot_row(canvas, Rect2(Vector2(art_rect.position.x + 18.0, art_rect.end.y - 30.0), Vector2(art_rect.size.x - 36.0, 24.0)), Array(dog_state.get("equipment_slots", [])))
	_draw_band_title(canvas, face_rect, _trim_card_label(str(dog_state.get("display_name", "DOG")).to_upper(), 18), TAPE)
	_draw_operator_stat_grid(canvas, info_rect, dog_state, TAPE)

static func draw_location_card(canvas: Control, rect: Rect2, card_data: Dictionary, bunker_texture: Texture2D, cache_texture: Texture2D, pond_texture: Texture2D, crater_texture: Texture2D, tower_texture: Texture2D, surveillance_texture: Texture2D, facility_texture: Texture2D, field_texture: Texture2D, dump_texture: Texture2D, nest_texture: Texture2D, ruin_texture: Texture2D) -> void:
	var shell := _draw_card_variant(canvas, rect, "location")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var location_type := str(card_data.get("type", "site"))
	var type_label := location_type.replace("_", " ")
	var image_seed := int(card_data.get("image_seed", 0))
	var pos: Dictionary = card_data.get("position", {"x": 0, "y": 0})
	var coords := Vector2(int(pos.get("x", 0)), int(pos.get("y", 0)))
	draw_location_glyph(canvas, _fit_rect(art_rect, 4.0), location_type, image_seed, bunker_texture, cache_texture, pond_texture, crater_texture, tower_texture, surveillance_texture, facility_texture, field_texture, dump_texture, nest_texture, ruin_texture)
	_draw_band_title(canvas, face_rect, _trim_card_label(type_label.to_upper(), 18), STEEL_DARK)
	var meta := "(%d,%d)" % [int(coords.x), int(coords.y)]
	if location_type == "garden":
		var garden: Dictionary = Dictionary(card_data.get("garden", {}))
		match str(garden.get("state", "")):
			"growing":
				meta = "GROWING %d/%d" % [int(garden.get("nights", 0)), BalanceData.count("garden.crop_nights")]
			"ripe":
				meta = "RIPE"
			_:
				meta = "BARE"
	_draw_card_text(canvas, _get_info_slot(info_rect, "meta"), meta, "meta_center", Color(0.24, 0.26, 0.30))
	# How much the place still holds: a stock bar; picked clean, a cross.
	if card_data.has("richness"):
		var bar := Rect2(Vector2(info_rect.position.x + 6.0, info_rect.position.y + 2.0), Vector2(info_rect.size.x - 12.0, 3.0))
		canvas.draw_rect(bar, Color(STEEL_DARK, 0.25))
		var fill_color := Color("#678B9F") if bool(card_data.get("regrows", false)) else Color("#D56E0C")
		canvas.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(card_data.get("richness", 1.0)), 0.0, 1.0), bar.size.y)), fill_color)
	if bool(card_data.get("depleted", false)):
		draw_depleted_mark(canvas, art_rect, bool(card_data.get("regrows", false)))

## Picked clean: a navy cross over the place and the word DEPLETED.
static func draw_depleted_mark(canvas: CanvasItem, rect: Rect2, regrows: bool = false) -> void:
	var ink := Color("#02273D")
	var box := rect.grow(-rect.size.x * 0.12)
	canvas.draw_rect(rect, Color(0.96, 0.91, 0.79, 0.45))
	canvas.draw_line(box.position, box.end, ink, maxf(rect.size.x * 0.05, 2.0))
	canvas.draw_line(Vector2(box.end.x, box.position.y), Vector2(box.position.x, box.end.y), ink, maxf(rect.size.x * 0.05, 2.0))
	if rect.size.x >= 48.0:
		var font := ThemeDB.fallback_font
		var label_rect := Rect2(Vector2(rect.position.x, rect.get_center().y - 7.0), Vector2(rect.size.x, 14.0))
		canvas.draw_rect(label_rect, Color(0.96, 0.91, 0.79))
		canvas.draw_string(font, Vector2(rect.position.x, label_rect.end.y - 3.0), "DEPLETED", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 9, ink)
		if regrows:
			var regrow_rect := Rect2(Vector2(rect.position.x, label_rect.end.y + 2.0), Vector2(rect.size.x, 12.0))
			canvas.draw_rect(regrow_rect, Color("#678B9F"))
			canvas.draw_string(font, Vector2(rect.position.x, regrow_rect.end.y - 3.0), "REGROWS", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, Color(0.96, 0.91, 0.79))

static func draw_enemy_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	var shell := _draw_card_variant(canvas, rect, "enemy")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var enemy_type := str(card_data.get("type", "hostile_creature"))
	var display_name := str(card_data.get("display_name", enemy_type.replace("_", " ")))
	var threat_level := int(card_data.get("threat_level", 1))
	var enemy_armor := int(card_data.get("armor", 0))
	var enemy_hp := int(card_data.get("hp", 1))
	var art_inset := 2.0 if enemy_type == "warden" else 8.0
	_draw_enemy_glyph(canvas, _fit_rect(art_rect, art_inset), enemy_type)
	_draw_band_title(canvas, face_rect, _trim_card_label(display_name.to_upper(), 18), TAPE)
	if enemy_armor > 0:
		_draw_unit_stat_cell(canvas, Rect2(Vector2(info_rect.position.x, info_rect.position.y + 8.0), Vector2(floor((info_rect.size.x - 8.0) / 3.0), 12.0)), "attack", str(threat_level), Color(0.93, 0.78, 0.54))
		_draw_unit_stat_cell(canvas, Rect2(Vector2(info_rect.position.x + floor((info_rect.size.x - 8.0) / 3.0) + 4.0, info_rect.position.y + 8.0), Vector2(floor((info_rect.size.x - 8.0) / 3.0), 12.0)), "hp", str(enemy_hp), Color(0.93, 0.78, 0.54))
		_draw_unit_stat_cell(canvas, Rect2(Vector2(info_rect.end.x - floor((info_rect.size.x - 8.0) / 3.0), info_rect.position.y + 8.0), Vector2(floor((info_rect.size.x - 8.0) / 3.0), 12.0)), "armor", str(enemy_armor), Color(0.93, 0.78, 0.54))
	else:
		_draw_stat_icon_pair_row(canvas, Rect2(Vector2(info_rect.position.x, info_rect.position.y + 10.0), Vector2(info_rect.size.x, 10.0)), "attack", str(threat_level), "hp", str(enemy_hp), Color(0.93, 0.78, 0.54))

static func draw_material_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	var shell := _draw_card_variant(canvas, rect, "material")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var material_type := str(card_data.get("type", "metal"))
	var display_name := str(card_data.get("display_name", material_type.replace("_", " ").capitalize()))
	var quantity := maxi(int(card_data.get("quantity", 1)), 1)
	match material_type:
		"energy_bar":
			_draw_crafted_energy_bar_art(canvas, art_rect)
		_:
			_draw_material_glyph(canvas, _fit_rect(art_rect, 6.0), material_type)
	_draw_band_title(canvas, face_rect, _trim_card_label(display_name.to_upper(), 18), STEEL_DARK)
	_draw_card_text(canvas, _get_info_slot(info_rect, "qty_label"), "QTY", "meta_center", TAPE_SHADE)
	_draw_card_text(canvas, _get_info_slot(info_rect, "qty_value"), str(quantity), "value_right", STEEL_DARK)
	# A culture that went unfed keeps its hunger (#13): one more night and it dies.
	var hungry_nights := int(card_data.get("hungry_nights", 0))
	if hungry_nights > 0:
		var tag := Rect2(Vector2(art_rect.position.x + 4.0, art_rect.position.y + 4.0), Vector2(52.0, 13.0))
		canvas.draw_rect(tag, Color("#D56E0C"))
		canvas.draw_rect(tag, STEEL_DARK, false, 1.0)
		_draw_card_text(canvas, tag.grow(-1.0), "HUNGRY", "meta_center", Color(0.96, 0.92, 0.84))

static func draw_equipment_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	var shell := _draw_card_variant(canvas, rect, "equipment")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var equipment_type := str(card_data.get("type", "equipment"))
	var display_name := str(card_data.get("display_name", equipment_type.replace("_", " ").capitalize()))
	var stats := _resolve_equipment_stats(card_data)
	_draw_framed_panel(canvas, art_rect, 8.0, Color(0.90, 0.84, 0.69))
	if not _draw_texture_fit(canvas, _get_equipment_texture(equipment_type), _fit_rect(art_rect, 6.0)):
		_draw_art_label(canvas, Rect2(Vector2(art_rect.position.x + 16.0, art_rect.position.y + 20.0), Vector2(art_rect.size.x - 32.0, 42.0)), _get_equipment_token_text(equipment_type), null, null, FONT_SIZE_CARD_TITLE + 2)
	_draw_band_title(canvas, face_rect, _trim_card_label(display_name.to_upper(), 18), STEEL_DARK)
	if EngineRulesData.is_engine_card_type(equipment_type):
		var engine: Dictionary = EngineRulesData.normalize_engine(card_data.get("engine", {}))
		var tier_id := EngineRulesData.tier_of_card_type(equipment_type)
		_draw_card_text(canvas, _get_info_slot(info_rect, "title"), "TAPES %d/%d" % [EngineRulesData.loaded_tapes(engine).size(), EngineRulesData.tape_slots(tier_id)], "meta_center", STEEL_DARK)
		_draw_card_text(canvas, _get_info_slot(info_rect, "meta"), "SENSORS %d/%d" % [EngineRulesData.fitted_sensors(engine).size(), EngineRulesData.sensor_slots(tier_id)], "meta_center", STEEL_DARK)
		return
	if EngineRulesData.is_sensor_card_type(equipment_type):
		_draw_card_text(canvas, _get_info_slot(info_rect, "title"), "PASSIVE SENSOR", "meta_center", STEEL_DARK)
		_draw_card_text(canvas, _get_info_slot(info_rect, "meta"), "fits in an engine", "meta_center", STEEL_DARK)
		return
	_draw_equipment_stat_impact_panel(canvas, info_rect, stats)

static func draw_blueprint_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	var shell := _draw_card_variant(canvas, rect, "blueprint")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var result_name := str(card_data.get("display_name", card_data.get("result", "Blueprint"))).to_upper()
	var result_label := _trim_card_label(result_name, 18)
	_draw_band_title(canvas, face_rect, result_label, STEEL_DARK)
	draw_formula_token_chips(canvas, art_rect.grow(-2.0), Array(card_data.get("formula_parts", [])))

static func _draw_blueprint_formula(canvas: Control, rect: Rect2, formula_parts: Array) -> void:
	var tokens: Array = _parse_blueprint_formula_tokens(formula_parts)
	if tokens.is_empty():
		return
	var grid_size: int = 2 if tokens.size() <= 4 else 3
	var visible_count: int = mini(tokens.size(), grid_size * grid_size)
	var gap: float = 4.0 if grid_size == 2 else 3.0
	var cell_side: float = floor(minf(
		(rect.size.x - gap * float(grid_size - 1)) / float(grid_size),
		(rect.size.y - gap * float(grid_size - 1)) / float(grid_size)
	))
	if cell_side <= 8.0:
		return
	var grid_pixel_size: float = cell_side * float(grid_size) + gap * float(grid_size - 1)
	var grid_origin: Vector2 = rect.position + (rect.size - Vector2(grid_pixel_size, grid_pixel_size)) * 0.5
	for cell_index in range(grid_size * grid_size):
		var column: int = cell_index % grid_size
		var row: int = cell_index / grid_size
		var cell_rect: Rect2 = Rect2(
			grid_origin + Vector2(float(column) * (cell_side + gap), float(row) * (cell_side + gap)),
			Vector2.ONE * cell_side
		)
		if cell_index >= visible_count:
			canvas.draw_rect(cell_rect, Color(0.89, 0.83, 0.69, 0.18))
			canvas.draw_rect(cell_rect, Color(0.55, 0.49, 0.33, 0.35), false, 1.0)
			continue
		_draw_blueprint_formula_cell(canvas, cell_rect, Dictionary(tokens[cell_index]))

static func draw_formula_token_chips(canvas: Control, rect: Rect2, formula_parts: Array, location_textures: Dictionary = {}) -> void:
	var tokens: Array = _parse_blueprint_formula_tokens(formula_parts)
	if tokens.is_empty():
		return
	var gap: float = 6.0
	var max_columns: int = mini(tokens.size(), 5)
	var best_columns: int = 1
	var best_rows: int = tokens.size()
	var best_side: float = 0.0
	for candidate_columns in range(1, max_columns + 1):
		var candidate_rows: int = maxi(int(ceili(float(tokens.size()) / float(candidate_columns))), 1)
		var candidate_width: float = floor((rect.size.x - gap * float(candidate_columns - 1)) / float(candidate_columns))
		var candidate_height: float = floor((rect.size.y - gap * float(candidate_rows - 1)) / float(candidate_rows))
		var candidate_side: float = floor(minf(candidate_width, candidate_height))
		if candidate_side > best_side:
			best_side = candidate_side
			best_columns = candidate_columns
			best_rows = candidate_rows
		elif is_equal_approx(candidate_side, best_side) and candidate_columns > best_columns:
			best_columns = candidate_columns
			best_rows = candidate_rows
	var columns: int = best_columns
	var rows: int = best_rows
	var cell_side: float = best_side
	if cell_side < 20.0:
		_draw_blueprint_formula(canvas, rect, formula_parts)
		return
	var row_width: float = cell_side * float(columns) + gap * float(columns - 1)
	var total_height: float = cell_side * float(rows) + gap * float(rows - 1)
	var origin := rect.position + (rect.size - Vector2(row_width, total_height)) * 0.5
	for token_index in range(tokens.size()):
		var column := token_index % columns
		var row := token_index / columns
		var row_item_count := mini(columns, tokens.size() - row * columns)
		var current_row_width: float = cell_side * float(row_item_count) + gap * float(maxi(row_item_count - 1, 0))
		var row_start_x := rect.position.x + (rect.size.x - current_row_width) * 0.5
		var cell_rect := Rect2(
			Vector2(row_start_x + float(column) * (cell_side + gap), origin.y + float(row) * (cell_side + gap)),
			Vector2.ONE * cell_side
		)
		_draw_formula_token_chip(canvas, cell_rect, Dictionary(tokens[token_index]), location_textures)

static func _parse_blueprint_formula_tokens(formula_parts: Array) -> Array:
	var tokens: Array = []
	for part_variant in formula_parts:
		var part := str(part_variant).strip_edges().to_upper()
		if part == "BLUEPRINT" or part.is_empty():
			continue
		var quantity := 1
		var token_name := part
		if token_name.contains(" X"):
			var pieces := token_name.split(" X")
			if pieces.size() == 2:
				token_name = str(pieces[0]).strip_edges()
				quantity = maxi(int(str(pieces[1]).to_int()), 1)
		tokens.append({
			"name": token_name,
			"quantity": quantity,
		})
	return tokens

static func _draw_blueprint_formula_cell(canvas: Control, cell_rect: Rect2, token: Dictionary) -> void:
	canvas.draw_rect(cell_rect, Color(0.90, 0.84, 0.70))
	canvas.draw_rect(cell_rect.grow(-1.0), Color(0.94, 0.89, 0.76))
	canvas.draw_rect(cell_rect, PANEL_BORDER, false, 1.0)
	var quantity := maxi(int(token.get("quantity", 1)), 1)
	var qty_height := clampf(cell_rect.size.y * 0.24, 10.0, 15.0)
	var qty_rect := Rect2(cell_rect.position + Vector2(3.0, 2.0), Vector2(cell_rect.size.x - 6.0, qty_height))
	var qty_font_size := mini(FONT_SIZE_CARD_VALUE + 1, maxi(FONT_SIZE_CARD_META + 1, int(round(cell_rect.size.y * 0.16))))
	_draw_text_token(canvas, qty_rect, "%dx" % quantity, qty_font_size, STEEL_DARK)
	var icon_inset := maxf(4.0, floor(cell_rect.size.x * 0.10))
	var icon_rect := Rect2(
		Vector2(cell_rect.position.x + icon_inset, cell_rect.position.y + qty_height + 2.0),
		Vector2(cell_rect.size.x - icon_inset * 2.0, cell_rect.size.y - qty_height - 6.0)
	)
	_draw_blueprint_token_icon(canvas, icon_rect, str(token.get("name", "")))

static func _draw_formula_token_chip(canvas: Control, cell_rect: Rect2, token: Dictionary, location_textures: Dictionary) -> void:
	canvas.draw_rect(cell_rect, Color(0.90, 0.84, 0.70))
	canvas.draw_rect(cell_rect.grow(-1.0), Color(0.95, 0.90, 0.77))
	canvas.draw_rect(cell_rect, PANEL_BORDER, false, 1.0)
	var quantity := maxi(int(token.get("quantity", 1)), 1)
	if quantity > 1:
		var qty_rect := Rect2(Vector2(cell_rect.end.x - 19.0, cell_rect.position.y + 3.0), Vector2(16.0, 10.0))
		canvas.draw_rect(qty_rect, Color(0.76, 0.70, 0.54))
		canvas.draw_rect(qty_rect, PANEL_BORDER, false, 1.0)
		_draw_text_token(canvas, qty_rect, str(quantity), FONT_SIZE_CARD_META, STEEL_DARK)
	var icon_rect := Rect2(cell_rect.position + Vector2(4.0, 4.0), cell_rect.size - Vector2(8.0, 8.0))
	_draw_formula_token_icon(canvas, icon_rect, str(token.get("name", "")), location_textures)

static func _draw_formula_token_icon(canvas: Control, rect: Rect2, token_name: String, location_textures: Dictionary) -> void:
	var spec := _get_blueprint_token_spec(token_name)
	var kind := str(spec.get("kind", ""))
	match kind:
		"operator":
			if _operator_id_art == null:
				_operator_id_art = load_svg_texture("res://assets/cards/operator_id_photo.svg")
			if not _draw_texture_fit(canvas, _operator_id_art, rect, 1.0):
				_draw_text_token(canvas, rect, "OP", FONT_SIZE_CARD_META + 1, STEEL_DARK)
			return
		"machine":
			if not _draw_texture_fit(canvas, _get_machine_texture(str(spec.get("value", ""))), rect, 1.0):
				_draw_text_token(canvas, rect, _get_machine_token_label(str(spec.get("value", ""))), FONT_SIZE_CARD_META, STEEL_DARK)
			return
		"material":
			if not _draw_texture_fit(canvas, _get_material_texture(str(spec.get("value", ""))), rect, 1.0):
				_draw_material_glyph(canvas, rect, str(spec.get("value", "")))
			return
		"tape":
			if _tape_device_art == null:
				_tape_device_art = load_svg_texture("res://assets/cards/device_pixelperfect_fixed.svg")
			if not _draw_texture_fit(canvas, _tape_device_art, rect, 1.0):
				_draw_text_token(canvas, rect, "TAPE" if bool(spec.get("value", false)) else "BLANK", FONT_SIZE_CARD_META, STEEL_DARK)
			return
		"drone":
			if not _draw_texture_fit(canvas, _get_drone_texture(str(spec.get("value", ""))), rect, 1.0):
				_draw_text_token(canvas, rect, _get_drone_token_label(str(spec.get("value", ""))), FONT_SIZE_CARD_META, STEEL_DARK)
			return
		"enemy":
			if not _draw_texture_fit(canvas, _get_enemy_texture(str(spec.get("value", ""))), rect, 1.0):
				_draw_enemy_glyph(canvas, rect, str(spec.get("value", "")))
			return
		"equipment":
			if not _draw_texture_fit(canvas, _get_equipment_texture(str(spec.get("value", ""))), rect, 1.0):
				_draw_text_token(canvas, rect, _get_equipment_token_text(str(spec.get("value", ""))), FONT_SIZE_CARD_META, STEEL_DARK)
			return
		"crafted":
			if not _draw_texture_fit(canvas, _get_crafted_texture(str(spec.get("value", ""))), rect, 1.0):
				_draw_text_token(canvas, rect, _get_blueprint_token_text(token_name), FONT_SIZE_CARD_META, STEEL_DARK)
			return
		"location":
			var location_type := str(spec.get("value", ""))
			var location_texture: Texture2D = location_textures.get(location_type, null)
			if location_texture == null:
				location_texture = _get_formula_location_texture(location_type)
			if not _draw_texture_fit(canvas, location_texture, rect, 1.0):
				_draw_text_token(canvas, rect, _get_location_blueprint_token_label(location_type), FONT_SIZE_CARD_META, STEEL_DARK)
			return
	_draw_text_token(canvas, rect, _get_blueprint_token_text(token_name), FONT_SIZE_CARD_META, STEEL_DARK)

static func _draw_blueprint_token_icon(canvas: Control, rect: Rect2, token_name: String) -> void:
	# Same art as the journal's recipe chips (this used to draw text labels only).
	_draw_formula_token_icon(canvas, rect, token_name, {})

static func _get_blueprint_token_spec(token_name: String) -> Dictionary:
	if BLUEPRINT_SPECIAL_TOKENS.has(token_name):
		return Dictionary(BLUEPRINT_SPECIAL_TOKENS[token_name])
	if BLUEPRINT_MACHINE_TOKENS.has(token_name):
		return {"kind": "machine", "value": str(BLUEPRINT_MACHINE_TOKENS[token_name])}
	if BLUEPRINT_MATERIAL_TOKENS.has(token_name):
		return {"kind": "material", "value": str(BLUEPRINT_MATERIAL_TOKENS[token_name])}
	if BLUEPRINT_ENEMY_TOKENS.has(token_name):
		return {"kind": "enemy", "value": str(BLUEPRINT_ENEMY_TOKENS[token_name])}
	if BLUEPRINT_LOCATION_TOKENS.has(token_name):
		return {"kind": "location", "value": str(BLUEPRINT_LOCATION_TOKENS[token_name])}
	return {}

static func _draw_structure_like_card(canvas: Control, rect: Rect2, card_data: Dictionary, variant_name: String) -> void:
	var shell := _draw_card_variant(canvas, rect, variant_name)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	var crafted_type := str(card_data.get("type", ""))
	var result_name := str(card_data.get("display_name", card_data.get("result", "Crafted Item"))).to_upper()
	if crafted_type == "room":
		result_name = str(card_data.get("room_name", "ROOM")).to_upper()  # the player's name for it
	var result_label := _trim_card_label(result_name, 16)
	var crafted_texture := _get_crafted_texture(crafted_type)
	if crafted_type == "brood_cage":
		_draw_brood_cage_art(canvas, art_rect, Dictionary(card_data.get("captive_enemy", {})))
	elif crafted_texture != null:
		_draw_texture_fit(canvas, crafted_texture, _fit_rect(art_rect, 6.0))
	elif result_name == "ENERGY BAR":
		_draw_crafted_energy_bar_art(canvas, art_rect)
	elif result_name == "MEDICINE":
		_draw_crafted_medicine_art(canvas, art_rect)
	else:
		_draw_crafted_generic_art(canvas, art_rect)
	_draw_band_title(canvas, face_rect, result_label, STEEL_DARK)
	var meta_text := ""
	if crafted_type in ["tool_chest", "archive_shelf"]:
		meta_text = "STORAGE %d" % Array(card_data.get("stored_cards", [])).size()
	elif crafted_type == "tank":
		meta_text = _get_tank_meta_text(card_data)
	elif crafted_type == "mushroom_bed":
		meta_text = _get_bed_meta_text(card_data)
	elif crafted_type == "room":
		meta_text = "DOOR · DROP TO ENTER" if not str(card_data.get("id", "")).is_empty() else "DOOR · OUT"
	elif crafted_type == "fermenting_jar":
		var jar_slots: Dictionary = Dictionary(card_data.get("tank_slots", {}))
		var jar_food: Dictionary = Dictionary(jar_slots.get("food", {}))
		meta_text = ("STARTER " if not Dictionary(jar_slots.get("culture", {})).is_empty() else "NO STARTER ") + ("%s %d" % [str(jar_food.get("type", "")).to_upper().left(4), int(jar_food.get("quantity", 0))] if not jar_food.is_empty() else "EMPTY")
	elif crafted_type.contains("cage"):
		var captive_enemy: Dictionary = Dictionary(card_data.get("captive_enemy", {}))
		meta_text = "OCCUPIED" if not captive_enemy.is_empty() else "EMPTY CAGE"
	if not meta_text.is_empty():
		_draw_card_text(canvas, _get_info_slot(info_rect, "meta"), meta_text, "meta_center", TAPE_SHADE)

static func draw_structure_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	_draw_structure_like_card(canvas, rect, card_data, "structure")

static func draw_mechanism_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	if str(card_data.get("type", "")) == "leak_detector":
		_draw_leak_detector_card(canvas, rect, card_data)
		return
	_draw_structure_like_card(canvas, rect, card_data, "mechanism")
	# A tank whose culture has no meal for tonight says what it needs.
	var feed_warning := str(card_data.get("feed_warning", ""))
	if not feed_warning.is_empty():
		var font := ThemeDB.fallback_font
		var width := font.get_string_size(feed_warning, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE_CARD_META + 2).x + 10.0
		var tag := Rect2(Vector2(rect.get_center().x - width * 0.5, rect.position.y + 22.0), Vector2(width, 13.0))
		canvas.draw_rect(tag, Color("#D56E0C"))
		canvas.draw_rect(tag, STEEL_DARK, false, 1.0)
		canvas.draw_string(font, Vector2(tag.position.x, tag.position.y + 10.0), feed_warning, HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, FONT_SIZE_CARD_META + 2, Color(0.96, 0.92, 0.84))

static func _draw_leak_detector_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	var shell := _draw_card_variant(canvas, rect, "mechanism")
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	_draw_band_title(canvas, face_rect, "LEAK DETECTOR", STEEL_DARK)
	_draw_leak_detector_panel(canvas, art_rect, Dictionary(card_data.get("shelter_leaks", {})))
	_draw_card_text(canvas, _get_info_slot(info_rect, "meta"), _get_leak_profile_text(Dictionary(card_data.get("shelter_leaks", {}))), "meta_center", TAPE_SHADE)

static func _draw_leak_detector_panel(canvas: Control, art_rect: Rect2, shelter_leaks: Dictionary) -> void:
	var panel_rect := _draw_framed_panel(canvas, _fit_rect(art_rect, 4.0), 0.0, Color(0.83, 0.76, 0.58))
	canvas.draw_rect(panel_rect.grow(-3.0), Color(0.91, 0.86, 0.72))
	var dial_size := Vector2((panel_rect.size.x - 12.0) * 0.5, (panel_rect.size.y - 12.0) * 0.5)
	var channels := [
		{"label": "TRACE", "rect": Rect2(panel_rect.position + Vector2(3.0, 3.0), dial_size)},
		{"label": "NOISE", "rect": Rect2(panel_rect.position + Vector2(9.0 + dial_size.x, 3.0), dial_size)},
		{"label": "WASTE", "rect": Rect2(panel_rect.position + Vector2(3.0, 9.0 + dial_size.y), dial_size)},
		{"label": "HEAT", "rect": Rect2(panel_rect.position + Vector2(9.0 + dial_size.x, 9.0 + dial_size.y), dial_size)},
	]
	for dial_variant in channels:
		var dial: Dictionary = dial_variant
		var channel_name := str(dial.get("label", "")).to_lower()
		_draw_leak_detector_dial(canvas, Rect2(dial.get("rect", Rect2())), str(dial.get("label", "")), clampf(float(shelter_leaks.get(channel_name, 0.0)), 0.0, 100.0))

static func _draw_leak_detector_dial(canvas: Control, rect: Rect2, label: String, value: float) -> void:
	var dial_rect := _draw_framed_panel(canvas, rect, 0.0, Color(0.89, 0.84, 0.70))
	var center := Vector2(dial_rect.position.x + dial_rect.size.x * 0.5, dial_rect.position.y + dial_rect.size.y * 0.58)
	var radius := minf(dial_rect.size.x, dial_rect.size.y) * 0.28
	var start_angle := PI * 1.10
	var end_angle := PI * 1.90
	var safe_end := lerpf(start_angle, end_angle, 0.25)
	var warn_end := lerpf(start_angle, end_angle, 0.50)
	var danger_end := lerpf(start_angle, end_angle, 0.75)
	canvas.draw_arc(center, radius, start_angle, safe_end, 20, BIO_ENERGY, 2.0)
	canvas.draw_arc(center, radius, safe_end, warn_end, 12, ACCENT, 2.0)
	canvas.draw_arc(center, radius, warn_end, danger_end, 12, Color(0.84, 0.47, 0.20), 2.0)
	canvas.draw_arc(center, radius, danger_end, end_angle, 12, DANGER, 2.0)
	canvas.draw_circle(center, radius * 0.12, STEEL_DARK)
	var needle_angle := lerpf(start_angle, end_angle, clampf(value / 100.0, 0.0, 1.0))
	var needle_tip := center + Vector2(cos(needle_angle), sin(needle_angle)) * (radius - 2.0)
	canvas.draw_line(center, needle_tip, STEEL_DARK, 2.0)
	_draw_card_text(canvas, Rect2(Vector2(dial_rect.position.x, dial_rect.position.y + 2.0), Vector2(dial_rect.size.x, 8.0)), label, "meta_center", STEEL_DARK)
	_draw_card_text(canvas, Rect2(Vector2(dial_rect.position.x, dial_rect.end.y - 10.0), Vector2(dial_rect.size.x, 8.0)), _get_leak_band_label(value), "meta_center", TAPE_SHADE)

static func _get_leak_band_label(value: float) -> String:
	if value >= 75.0:
		return "DANGER"
	if value >= 50.0:
		return "WARN"
	if value >= 25.0:
		return "WATCH"
	return "SAFE"

static func _get_leak_profile_text(shelter_leaks: Dictionary) -> String:
	var max_value := 0.0
	for channel in ["trace", "noise", "waste", "heat"]:
		max_value = maxf(max_value, float(shelter_leaks.get(channel, 0.0)))
	if max_value >= 75.0:
		return "PROFILE: CRITICAL"
	if max_value >= 50.0:
		return "PROFILE: RISING"
	if max_value >= 25.0:
		return "PROFILE: WATCHED"
	return "PROFILE: CALM"

static func _get_tank_slot_token(slot_name: String, slot_data: Dictionary) -> String:
	if slot_data.is_empty():
		return "---"
	match slot_name:
		"culture":
			match str(slot_data.get("type", "")):
				"algae":
					return "ALG"
				"bacteria":
					return "BAC"
				"mealworms":
					return "WRM"
		"feed":
			match str(slot_data.get("type", "")):
				"growth_medium":
					return "SUB"
				"biomass":
					return "BIO"
		"recipe":
			match str(slot_data.get("result", "")).to_upper():
				"FIBER":
					return "FIB"
				"MEDICINE":
					return "MED"
				"DRY RATIONS":
					return "RAT"
	return "???"

static func _get_tank_meta_text(card_data: Dictionary) -> String:
	var tank_slots := Dictionary(card_data.get("tank_slots", {}))
	var culture_token := _get_tank_slot_token("culture", Dictionary(tank_slots.get("culture", {})))
	var feed_token := _get_tank_slot_token("feed", Dictionary(tank_slots.get("feed", {})))
	var recipe_token := _get_tank_slot_token("recipe", Dictionary(tank_slots.get("recipe", {})))
	var status_token := "RUN" if not Dictionary(card_data.get("tank_batch", {})).is_empty() else "IDLE"
	return "%s %s %s %s" % [culture_token, feed_token, recipe_token, status_token]

## SPAWN · fed nights left · FEED · FERTILISER, e.g. "SPAWN FED2 WST3 FRT2".
static func _get_bed_meta_text(card_data: Dictionary) -> String:
	var slots := Dictionary(card_data.get("tank_slots", {}))
	var culture := Dictionary(slots.get("culture", {}))
	var feed := Dictionary(slots.get("feed", {}))
	var fertiliser := Dictionary(slots.get("fertiliser", {}))
	var parts: PackedStringArray = []
	parts.append("SPAWN" if not culture.is_empty() else "NO SPAWN")
	if not culture.is_empty() and int(card_data.get("feed_nights_left", 0)) > 0:
		parts.append("FED%d" % int(card_data.get("feed_nights_left", 0)))
	if not feed.is_empty():
		parts.append("%s%d" % ["WST" if str(feed.get("type", "")) == "waste" else "BIO", int(feed.get("quantity", 1))])
	if not fertiliser.is_empty():
		parts.append("FRT%d" % int(fertiliser.get("quantity", 0)))
	return " ".join(parts)

static func draw_crafted_card(canvas: Control, rect: Rect2, card_data: Dictionary) -> void:
	draw_structure_card(canvas, rect, card_data)

static func _draw_crafted_banner(canvas: Control, art_rect: Rect2) -> void:
	canvas.draw_rect(Rect2(Vector2(art_rect.position.x + 12.0, art_rect.position.y + 12.0), Vector2(art_rect.size.x - 24.0, 18.0)), ACCENT_DIM)

static func _draw_crafted_energy_bar_art(canvas: Control, art_rect: Rect2) -> void:
	var wrapper_rect := Rect2(Vector2(art_rect.position.x + 18.0, art_rect.position.y + 48.0), Vector2(art_rect.size.x - 36.0, 24.0))
	var bar_rect := Rect2(Vector2(wrapper_rect.position.x + 8.0, wrapper_rect.position.y + 6.0), Vector2(wrapper_rect.size.x - 16.0, 12.0))
	canvas.draw_rect(wrapper_rect, STEEL_DARK)
	canvas.draw_rect(wrapper_rect.grow(-1.0), Color(0.22, 0.19, 0.14))
	canvas.draw_rect(bar_rect, Color(0.70, 0.58, 0.33))
	canvas.draw_rect(bar_rect.grow(-2.0), TAPE)
	canvas.draw_line(Vector2(wrapper_rect.position.x + 14.0, wrapper_rect.end.y - 4.0), Vector2(wrapper_rect.end.x - 14.0, wrapper_rect.end.y - 4.0), ACCENT, 1.4)
	_draw_card_text(canvas, Rect2(Vector2(art_rect.position.x, art_rect.position.y + 16.0), Vector2(art_rect.size.x, 10.0)), "FOOD", "title_center", TAPE)

static func _draw_crafted_medicine_art(canvas: Control, art_rect: Rect2) -> void:
	var bottle_rect := Rect2(Vector2(art_rect.position.x + art_rect.size.x * 0.5 - 14.0, art_rect.position.y + 44.0), Vector2(28.0, 36.0))
	var cap_rect := Rect2(Vector2(bottle_rect.position.x + 6.0, bottle_rect.position.y - 8.0), Vector2(16.0, 10.0))
	canvas.draw_rect(bottle_rect, Color(0.70, 0.62, 0.44))
	canvas.draw_rect(bottle_rect.grow(-2.0), TAPE)
	canvas.draw_rect(cap_rect, STEEL_DARK)
	canvas.draw_rect(cap_rect.grow(-1.0), STEEL)
	var cross_h := Rect2(Vector2(bottle_rect.position.x + 6.0, bottle_rect.position.y + 14.0), Vector2(16.0, 5.0))
	var cross_v := Rect2(Vector2(bottle_rect.position.x + 11.5, bottle_rect.position.y + 9.0), Vector2(5.0, 16.0))
	canvas.draw_rect(cross_h, DANGER)
	canvas.draw_rect(cross_v, DANGER)
	_draw_card_text(canvas, Rect2(Vector2(art_rect.position.x, art_rect.position.y + 16.0), Vector2(art_rect.size.x, 10.0)), "AID", "title_center", TAPE)

static func _draw_material_dry_rations_art(canvas: Control, art_rect: Rect2) -> void:
	var pouch_rect := Rect2(Vector2(art_rect.position.x + 18.0, art_rect.position.y + 42.0), Vector2(art_rect.size.x - 36.0, 42.0))
	canvas.draw_rect(pouch_rect, Color(0.68, 0.58, 0.36))
	canvas.draw_rect(pouch_rect.grow(-2.0), Color(0.87, 0.81, 0.66))
	canvas.draw_rect(Rect2(pouch_rect.position, Vector2(pouch_rect.size.x, 12.0)), ACCENT_DIM)
	canvas.draw_rect(Rect2(Vector2(pouch_rect.position.x + 10.0, pouch_rect.position.y + 18.0), Vector2(pouch_rect.size.x - 20.0, 8.0)), STEEL_DARK)
	canvas.draw_rect(Rect2(Vector2(pouch_rect.position.x + 14.0, pouch_rect.position.y + 30.0), Vector2(pouch_rect.size.x - 28.0, 4.0)), ACCENT)
	_draw_card_text(canvas, Rect2(Vector2(art_rect.position.x, art_rect.position.y + 16.0), Vector2(art_rect.size.x, 10.0)), "RATIONS", "title_center", TAPE)

static func _draw_material_growth_medium_art(canvas: Control, art_rect: Rect2) -> void:
	var tray_rect := Rect2(Vector2(art_rect.position.x + 18.0, art_rect.position.y + 48.0), Vector2(art_rect.size.x - 36.0, 26.0))
	canvas.draw_rect(tray_rect, STEEL_DARK)
	canvas.draw_rect(tray_rect.grow(-2.0), Color(0.32, 0.29, 0.17))
	canvas.draw_rect(Rect2(Vector2(tray_rect.position.x + 6.0, tray_rect.position.y + 8.0), Vector2(tray_rect.size.x - 12.0, 10.0)), Color(0.56, 0.49, 0.22))
	canvas.draw_circle(Vector2(tray_rect.position.x + 18.0, tray_rect.position.y + 13.0), 3.0, TAPE)
	canvas.draw_circle(Vector2(tray_rect.position.x + 34.0, tray_rect.position.y + 14.0), 2.0, TAPE)
	canvas.draw_circle(Vector2(tray_rect.end.x - 18.0, tray_rect.position.y + 13.0), 3.0, TAPE)
	_draw_card_text(canvas, Rect2(Vector2(art_rect.position.x, art_rect.position.y + 16.0), Vector2(art_rect.size.x, 10.0)), "MEDIUM", "title_center", TAPE)

static func _draw_crafted_generic_art(canvas: Control, art_rect: Rect2) -> void:
	_draw_framed_panel(canvas, Rect2(Vector2(art_rect.position.x + 16.0, art_rect.position.y + 42.0), Vector2(art_rect.size.x - 32.0, art_rect.size.y - 58.0)), 0.0, Color(0.83, 0.76, 0.58))
	_draw_card_text(canvas, Rect2(Vector2(art_rect.position.x, art_rect.position.y + 16.0), Vector2(art_rect.size.x, 10.0)), "MADE", "title_center", TAPE)

static func _draw_brood_cage_art(canvas: Control, art_rect: Rect2, captive_enemy: Dictionary) -> void:
	var art_target := Rect2(
		Vector2(art_rect.position.x + 1.0, art_rect.position.y + 2.0),
		Vector2(art_rect.size.x - 2.0, art_rect.size.y - 4.0)
	)
	var captive_type := str(captive_enemy.get("type", "")).strip_edges()
	if not captive_type.is_empty():
		var enemy_texture := _get_enemy_texture(captive_type)
		if enemy_texture != null:
			_draw_texture_fit(canvas, enemy_texture, art_target, 16.0)
	var cage_texture := _get_crafted_texture("brood_cage")
	if cage_texture != null:
		_draw_texture_fit(canvas, cage_texture, art_target)
	else:
		_draw_crafted_generic_art(canvas, art_rect)

static func _get_crafted_texture(crafted_type: String) -> Texture2D:
	match crafted_type:
		"tank":
			if _crafted_tank_art == null:
				_crafted_tank_art = load_svg_texture("res://assets/cards/tank.svg")
			return _crafted_tank_art
		"room":
			if _crafted_room_art == null:
				_crafted_room_art = load_texture_asset("res://assets/cards/room.png")
			return _crafted_room_art
		"fermenting_jar":
			if _crafted_fermenting_jar_art == null:
				_crafted_fermenting_jar_art = load_texture_asset("res://assets/cards/fermenting_jar.png")
			return _crafted_fermenting_jar_art
		"mushroom_bed":
			if _crafted_mushroom_bed_art == null:
				_crafted_mushroom_bed_art = load_texture_asset("res://assets/cards/mushroom_bed.png")
			return _crafted_mushroom_bed_art
		"tool_chest":
			if _crafted_tool_chest_art == null:
				_crafted_tool_chest_art = load_svg_texture("res://assets/cards/tool_chest.svg")
			return _crafted_tool_chest_art
		"brood_cage":
			if _crafted_brood_cage_art == null:
				_crafted_brood_cage_art = load_svg_texture("res://assets/cards/brood_cage.svg")
			return _crafted_brood_cage_art
		"shelter_panel":
			if _crafted_shelter_panel_art == null:
				_crafted_shelter_panel_art = load_texture_asset("res://assets/cards/shelter_panel.png")
			return _crafted_shelter_panel_art
		"archive_shelf":
			if _crafted_archive_shelf_art == null:
				_crafted_archive_shelf_art = load_svg_texture("res://assets/cards/archive_shelf.svg")
			return _crafted_archive_shelf_art
		_:
			return null

static func _get_equipment_token_text(equipment_type: String) -> String:
	if EngineRulesData.is_engine_card_type(equipment_type):
		return EngineRulesData.title(EngineRulesData.tier_of_card_type(equipment_type))
	if EngineRulesData.is_sensor_card_type(equipment_type):
		return EngineRulesData.sensor_title(EngineRulesData.sensor_of_card_type(equipment_type))
	match equipment_type:
		"knife":
			return "KNF"
		"bow":
			return "BOW"
		"plate_mail":
			return "PLT"
		"hide_cloak":
			return "HIDE"
		"tool_kit":
			return "TOOLS"
		"machete":
			return "MACH"
		"scrap_vest":
			return "VEST"
		"shock_baton":
			return "BATON"
		"rifle":
			return "RFL"
		"riot_gear":
			return "RIOT"
		_:
			return equipment_type.replace("_", " ").to_upper()

static func _draw_equipment_stat_impact_panel(canvas: Control, rect: Rect2, stats: Dictionary) -> void:
	var entries := _build_equipment_stat_entries(stats)
	if entries.is_empty():
		_draw_card_text(canvas, _get_info_slot(rect, "meta"), "EQUIPMENT", "meta_center", TAPE_SHADE)
		return
	var rows: int = 1 if entries.size() <= 2 else 2
	var columns: int = mini(entries.size(), 2)
	var outer_rect: Rect2 = Rect2(rect.position + Vector2(1.0, 1.0), rect.size - Vector2(2.0, 2.0))
	var column_gap: float = 4.0
	var row_gap: float = 2.0
	var cell_width: float = floorf((outer_rect.size.x - column_gap * float(columns - 1)) / float(columns))
	var cell_height: float = floorf((outer_rect.size.y - row_gap * float(rows - 1)) / float(rows))
	var total_height: float = cell_height * float(rows) + row_gap * float(rows - 1)
	var start_y: float = outer_rect.position.y + (outer_rect.size.y - total_height) * 0.5
	for entry_index in range(entries.size()):
		var row: int = int(entry_index / columns)
		var column: int = entry_index % columns
		var current_row_count: int = columns if row < rows - 1 else mini(columns, entries.size() - row * columns)
		var current_row_width: float = cell_width * float(current_row_count) + column_gap * float(maxi(current_row_count - 1, 0))
		var row_start_x: float = outer_rect.position.x + (outer_rect.size.x - current_row_width) * 0.5
		var cell_rect: Rect2 = Rect2(
			Vector2(row_start_x + float(column) * (cell_width + column_gap), start_y + float(row) * (cell_height + row_gap)),
			Vector2(cell_width, cell_height)
		)
		_draw_equipment_stat_chip(canvas, cell_rect, Dictionary(entries[entry_index]))

static func _draw_equipment_stat_chip(canvas: Control, rect: Rect2, entry: Dictionary) -> void:
	var value := int(entry.get("value", 0))
	var positive := value > 0
	var fill := Color(0.86, 0.89, 0.76) if positive else Color(0.90, 0.78, 0.72)
	var border := Color(0.39, 0.51, 0.24) if positive else Color(0.56, 0.23, 0.17)
	var text_color := Color(0.20, 0.30, 0.12) if positive else Color(0.39, 0.16, 0.12)
	canvas.draw_rect(rect, fill)
	canvas.draw_rect(rect, border, false, 1.0)
	_draw_stat_icon_value(canvas, rect, str(entry.get("icon", "")), _format_signed_stat(value), text_color)

static func _build_equipment_stat_entries(stats: Dictionary) -> Array:
	var entries: Array = []
	for stat_name in ["attack", "armor", "stealth", "utility"]:
		var value := int(stats.get(stat_name, 0))
		if value == 0:
			continue
		entries.append({
			"icon": stat_name,
			"value": value,
		})
	return entries

static func _format_equipment_stat_summary(stats: Dictionary) -> String:
	var parts: Array[String] = []
	var attack := int(stats.get("attack", 0))
	var armor := int(stats.get("armor", 0))
	var stealth := int(stats.get("stealth", 0))
	var utility := int(stats.get("utility", 0))
	if attack != 0:
		parts.append("ATK %s" % _format_signed_stat(attack))
	if armor != 0:
		parts.append("ARM %s" % _format_signed_stat(armor))
	if stealth != 0:
		parts.append("STL %s" % _format_signed_stat(stealth))
	if utility != 0:
		parts.append("UTL %s" % _format_signed_stat(utility))
	return "  ".join(parts)

static func _format_signed_stat(value: int) -> String:
	if value >= 0:
		return "+%d" % value
	return str(value)

static func _get_equipment_stats(equipment_type: String) -> Dictionary:
	match equipment_type:
		"knife":
			return {"attack": 1, "armor": 0, "stealth": 0, "utility": 0}
		"bow":
			return {"attack": 3, "armor": -1, "stealth": 0, "utility": 0}
		"plate_mail":
			return {"attack": 0, "armor": 3, "stealth": -1, "utility": 0}
		"hide_cloak":
			return {"attack": 0, "armor": 0, "stealth": 3, "utility": 0}
		"tool_kit":
			return {"attack": 0, "armor": 0, "stealth": 0, "utility": 3}
		"machete":
			return {"attack": 2, "armor": 0, "stealth": 0, "utility": 0}
		"scrap_vest":
			return {"attack": 0, "armor": 2, "stealth": -1, "utility": 0}
		"shock_baton":
			return {"attack": 3, "armor": 0, "stealth": 0, "utility": 0}
		"rifle":
			return {"attack": 5, "armor": -1, "stealth": 0, "utility": 0}
		"riot_gear":
			return {"attack": 0, "armor": 4, "stealth": -2, "utility": 0}
		_:
			return {}

static func _resolve_equipment_stats(card_data: Dictionary) -> Dictionary:
	var explicit_stats := Dictionary(card_data.get("stats", {})).duplicate(true)
	if not explicit_stats.is_empty():
		return explicit_stats
	return _get_equipment_stats(str(card_data.get("type", "")))

static func draw_table_drone_card(canvas: Control, rect: Rect2, slot: Dictionary, selected: bool, drag_ready: bool) -> void:
	var loaded_cartridge: Dictionary = slot.get("loaded_cartridge", {})
	var power_charge: int = int(slot.get("power_charge", 0))
	var power_card_count: int = int(slot.get("power_card_count", 0))
	var outside_status := str(slot.get("outside_status", "cabinet"))
	var available_in_workshop := bool(slot.get("available_in_workshop", false))
	var drone_type := str(slot.get("drone_type", ""))
	var tape_badge_rect: Rect2 = slot.get("tape_badge_rect", Rect2())
	var shell := _draw_card_variant(canvas, rect, "drone", selected, drag_ready)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	_draw_band_title(canvas, face_rect, _get_drone_card_title(slot), TAPE)
	if available_in_workshop:
		var fitted_art_rect := _fit_rect(art_rect, 4.0)
		var drone_texture := _get_drone_texture(drone_type)
		if drone_texture != null:
			_draw_texture_fit(canvas, drone_texture, fitted_art_rect)
		else:
			_draw_text_token(canvas, fitted_art_rect, _get_drone_token_label(drone_type), FONT_SIZE_CARD_META, TAPE)
		_draw_drone_tape_badge(canvas, tape_badge_rect, loaded_cartridge, selected)
		_draw_drone_engine_plate(canvas, rect, Dictionary(slot.get("engine", {})))
	else:
		_draw_empty_drone_card_face(canvas, art_rect, outside_status)
	_draw_equipment_slot_row(canvas, Rect2(Vector2(art_rect.position.x + 18.0, art_rect.end.y - 30.0), Vector2(art_rect.size.x - 36.0, 24.0)), Array(slot.get("equipment_slots", [])))
	var drone_combat_totals: Dictionary = Dictionary(slot.get("equipment_totals", {}))
	_draw_drone_stat_strip(canvas, Rect2(Vector2(info_rect.position.x, info_rect.position.y + 1.0), Vector2(info_rect.size.x, info_rect.size.y - 2.0)), power_charge, drone_combat_totals, TAPE)
	var status_light := Rect2(Vector2(rect.end.x - 16.0, rect.position.y + 10.0), Vector2(6.0, 6.0))
	canvas.draw_circle(status_light.get_center(), 3.0, Color(0.46, 0.77, 0.46) if available_in_workshop else Color(0.76, 0.44, 0.24))

static func _draw_card_shell(canvas: Control, rect: Rect2, card_class: String, selected: bool, hovered: bool) -> Dictionary:
	var back_rect := Rect2(rect.position + Vector2(3.0, -3.0), rect.size)
	var face_rect := rect.grow(-3.0)
	var art_rect := Rect2(Vector2(face_rect.position.x + 12.0, face_rect.position.y + 18.0), Vector2(face_rect.size.x - 24.0, 86.0))
	var info_rect := Rect2(Vector2(face_rect.position.x + 12.0, face_rect.end.y - 40.0), Vector2(face_rect.size.x - 24.0, 24.0))
	var colors := _get_card_class_colors(card_class)
	canvas.draw_rect(back_rect, SHADOW)
	canvas.draw_rect(rect, colors["edge"])
	canvas.draw_rect(face_rect, colors["face"])
	canvas.draw_rect(Rect2(face_rect.position, Vector2(face_rect.size.x, 12.0)), colors["band"])
	canvas.draw_rect(back_rect, colors["shadow_border"], false, 1.0)
	canvas.draw_rect(rect, ACCENT if selected else PANEL_BORDER, false, 1.0)
	if hovered:
		canvas.draw_rect(rect.grow(4.0), Color(0.80, 0.66, 0.27, 0.14))
	return {
		"back_rect": back_rect,
		"face_rect": face_rect,
		"art_rect": art_rect,
		"info_rect": info_rect,
	}

static func _draw_card_template(canvas: Control, rect: Rect2, card_class: String, selected: bool, hovered: bool, face_fill: Variant = null, art_fill: Variant = null, art_border: Variant = null, info_rule_color: Variant = null, band_fill: Variant = null) -> Dictionary:
	var shell := _draw_card_shell(canvas, rect, card_class, selected, hovered)
	var face_rect: Rect2 = shell["face_rect"]
	var art_rect: Rect2 = shell["art_rect"]
	var info_rect: Rect2 = shell["info_rect"]
	if face_fill != null:
		canvas.draw_rect(face_rect, face_fill)
	if band_fill != null:
		canvas.draw_rect(Rect2(face_rect.position, Vector2(face_rect.size.x, 12.0)), band_fill)
	if art_fill != null:
		canvas.draw_rect(art_rect, art_fill)
	if art_border != null:
		canvas.draw_rect(art_rect, art_border, false, 1.0)
	if info_rule_color != null:
		canvas.draw_line(Vector2(info_rect.position.x, info_rect.end.y - 2.0), Vector2(info_rect.end.x, info_rect.end.y - 2.0), info_rule_color, 2.0)
	return shell

static func _draw_card_variant(canvas: Control, rect: Rect2, variant_name: String, selected: bool = false, hovered: bool = false) -> Dictionary:
	var variant: Dictionary = CARD_VARIANTS.get(variant_name, CARD_VARIANTS["operator"])
	return _draw_card_template(
		canvas,
		rect,
		str(variant.get("card_class", "agent")),
		selected,
		hovered,
		variant.get("face_fill", null),
		variant.get("art_fill", null),
		variant.get("art_border", null),
		variant.get("info_rule_color", null),
		variant.get("band_fill", null)
	)

## Card frames in the card palette (#8): navy edges, steel and cream faces,
## ochre only where danger is meant (creatures).
static func _get_card_class_colors(card_class: String) -> Dictionary:
	match card_class:
		"machine":
			return {"edge": Color("#02273D"), "face": Color("#2E5268"), "band": Color("#678B9F"), "shadow_border": Color("#02273D")}
		"agent":
			return {"edge": Color("#02273D"), "face": Color("#0B2E44"), "band": Color("#163E57"), "shadow_border": Color("#02273D")}
		"medium":
			return {"edge": Color("#678B9F"), "face": Color("#E9DAB4"), "band": Color("#F6E8C9"), "shadow_border": Color("#02273D")}
		"charge":
			return {"edge": Color("#678B9F"), "face": Color("#E9DAB4"), "band": Color("#F6E8C9"), "shadow_border": Color("#02273D")}
		"place":
			return {"edge": Color("#02273D"), "face": Color("#A9BFCB"), "band": Color("#C9D6DD"), "shadow_border": Color("#02273D")}
		"material":
			return {"edge": Color("#02273D"), "face": Color("#E9DAB4"), "band": Color("#F6E8C9"), "shadow_border": Color("#02273D")}
		"threat":
			return {"edge": Color("#3D1A04"), "face": Color("#8A3D0B"), "band": Color("#B4560F"), "shadow_border": Color("#3D1A04")}
		_:
			return {"edge": Color("#02273D"), "face": Color("#0B2E44"), "band": Color("#163E57"), "shadow_border": Color("#02273D")}

static func _draw_programming_bench_art(canvas: Control, rect: Rect2) -> void:
	if _draw_texture_fit(canvas, _get_machine_texture("bench"), rect):
		return
	_draw_art_label(canvas, rect, "bench")

static func _draw_route_table_card_art(canvas: Control, rect: Rect2, route_overlay: Callable) -> void:
	var outer_size := minf(rect.size.x - 2.0, rect.size.y - 2.0)
	var display_rect := Rect2(rect.position + (rect.size - Vector2(outer_size, outer_size)) * 0.5, Vector2(outer_size, outer_size))
	canvas.draw_rect(display_rect, PAPER_PANEL)
	canvas.draw_rect(display_rect.grow(-2.0), Color(0.89, 0.84, 0.71))
	canvas.draw_rect(display_rect, PANEL_BORDER, false, 1.0)
	if route_overlay.is_valid():
		route_overlay.call(display_rect)

static func _draw_journal_machine_art(canvas: Control, rect: Rect2) -> void:
	if _draw_texture_fit(canvas, _get_machine_texture("journal"), rect):
		return
	_draw_art_label(canvas, rect, "journal")

static func _draw_trash_machine_art(canvas: Control, rect: Rect2) -> void:
	if _draw_texture_fit(canvas, _get_machine_texture("trash"), rect):
		return
	_draw_art_label(canvas, rect, "trash")

static func _draw_charge_machine_art(canvas: Control, rect: Rect2) -> void:
	if _draw_texture_fit(canvas, _get_machine_texture("charge"), rect):
		return
	_draw_art_label(canvas, rect, "power")

static func _draw_preview_tape(canvas: Control, rect: Rect2, visible_rows: int, active_row: int) -> void:
	canvas.draw_rect(rect, TAPE_SHADE)
	canvas.draw_rect(rect.grow(-2.0), TAPE)
	var rows: int = maxi(visible_rows, 10)
	var row_width: float = (rect.size.x - 16.0) / float(rows)
	for row in range(rows):
		var row_rect := Rect2(Vector2(rect.position.x + 8.0 + row * row_width, rect.position.y + 3.0), Vector2(row_width - 2.0, rect.size.y - 6.0))
		canvas.draw_rect(row_rect, Color(1.0, 1.0, 1.0, 0.04))
		canvas.draw_rect(row_rect, Color(0.42, 0.36, 0.24, 0.22), false, 1.0)
		for bit in range(5):
			var hole_center := Vector2(row_rect.position.x + row_rect.size.x * 0.5, row_rect.position.y + 5.0 + bit * ((row_rect.size.y - 10.0) / 4.0))
			canvas.draw_circle(hole_center, 1.7, TAPE_HOLE if row <= active_row else Color(0.35, 0.30, 0.20, 0.25))
	if visible_rows > 0:
		var highlight_x: float = rect.position.x + 8.0 + float(mini(active_row, rows - 1)) * row_width
		var highlight_rect := Rect2(Vector2(highlight_x, rect.position.y + 1.0), Vector2(row_width - 2.0, rect.size.y - 2.0))
		canvas.draw_rect(highlight_rect, Color(0.85, 0.68, 0.28, 0.18))
		canvas.draw_rect(highlight_rect, ACCENT, false, 1.0)

static func _draw_enemy_glyph(canvas: Control, rect: Rect2, enemy_type: String) -> void:
	if _draw_texture_fit(canvas, _get_enemy_texture(enemy_type), rect):
		return
	_draw_text_token(canvas, rect, enemy_type, FONT_SIZE_CARD_META, STEEL_DARK)

static func _draw_material_glyph(canvas: Control, rect: Rect2, material_type: String) -> void:
	if _draw_texture_fit(canvas, _get_material_texture(material_type), rect):
		return
	_draw_text_token(canvas, rect, material_type, FONT_SIZE_CARD_META, STEEL_DARK)

static func _draw_empty_drone_card_face(canvas: Control, window_rect: Rect2, outside_status: String) -> void:
	canvas.draw_rect(window_rect.grow(-10.0), Color(0.10, 0.11, 0.12))

static func _draw_drone_tape_badge(canvas: Control, rect: Rect2, loaded_cartridge: Dictionary, is_selected: bool) -> void:
	if loaded_cartridge.is_empty():
		return
	var tag_rect := rect
	var back_poly := PackedVector2Array([
		tag_rect.position + Vector2(3.0, -2.0),
		tag_rect.position + Vector2(tag_rect.size.x - 3.0, -2.0),
		tag_rect.end + Vector2(0.0, -2.0),
		tag_rect.position + Vector2(7.0, tag_rect.size.y - 2.0),
		tag_rect.position + Vector2(0.0, tag_rect.size.y * 0.5),
	])
	var front_poly := PackedVector2Array([
		tag_rect.position + Vector2(0.0, 0.0),
		tag_rect.position + Vector2(tag_rect.size.x - 4.0, 0.0),
		tag_rect.end + Vector2(-4.0, 0.0),
		tag_rect.position + Vector2(8.0, tag_rect.size.y),
		tag_rect.position + Vector2(0.0, tag_rect.size.y * 0.5),
	])
	canvas.draw_colored_polygon(back_poly, Color(0.22, 0.18, 0.12, 0.65))
	canvas.draw_colored_polygon(front_poly, TAPE)
	_draw_poly_outline(canvas, front_poly, ACCENT if is_selected else PANEL_BORDER, 1.0)
	canvas.draw_rect(Rect2(tag_rect.position + Vector2(4.0, 2.0), Vector2(3.0, tag_rect.size.y - 4.0)), ACCENT)
	var short_label := _trim_card_label(str(loaded_cartridge.get("label", "")), 6).to_upper()
	_draw_card_text(canvas, Rect2(Vector2(tag_rect.position.x + 12.0, tag_rect.position.y + 2.0), Vector2(tag_rect.size.x - 16.0, tag_rect.size.y - 4.0)), short_label, "tag_left", STEEL_DARK)

## Feedback bubble: a comic speech bubble in the card style (tape paper, dark
## outline, offset shadow, cut corners) with its tail on the card it speaks
## for. kind "warn" = red !, "info" = blue i. Below the card, or above it when
## there is no room. Returns the bubble's rect (for click-to-dismiss).
const BUBBLE_WIDTH := 236.0
static func draw_feedback_bubble(canvas: Control, anchor: Rect2, bounds: Rect2, title: String, text: String, kind: String, alpha: float) -> Rect2:
	var font := ThemeDB.fallback_font
	var body_size := 11
	var title_size := 12
	var lines: Array = []
	for paragraph in text.split("\n"):
		var words := paragraph.split(" ", false)
		var line := ""
		for word in words:
			var trial := word if line.is_empty() else line + " " + word
			if font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, body_size).x > BUBBLE_WIDTH - 20.0 and not line.is_empty():
				lines.append(line)
				line = word
			else:
				line = trial
		if not line.is_empty():
			lines.append(line)
	lines = lines.slice(0, 4)
	var height := 30.0 + 15.0 * float(lines.size())
	var tail := 14.0
	var below := anchor.end.y + tail + height + 6.0 <= bounds.end.y
	var tip := Vector2(anchor.get_center().x, anchor.end.y - 4.0 if below else anchor.position.y + 4.0)
	var x0 := clampf(tip.x - BUBBLE_WIDTH * 0.5, bounds.position.x + 4.0, bounds.end.x - BUBBLE_WIDTH - 4.0)
	var y0 := tip.y + tail if below else tip.y - tail - height
	var box := Rect2(Vector2(x0, y0), Vector2(BUBBLE_WIDTH, height))
	var c := 4.0
	var tail_x := clampf(tip.x, box.position.x + 14.0, box.end.x - 14.0)
	var outline := PackedVector2Array()
	outline.append(box.position + Vector2(c, 0.0))
	if below:
		outline.append(Vector2(tail_x - 6.0, box.position.y))
		outline.append(tip)
		outline.append(Vector2(tail_x + 8.0, box.position.y))
	outline.append(Vector2(box.end.x - c, box.position.y))
	outline.append(Vector2(box.end.x, box.position.y + c))
	outline.append(Vector2(box.end.x, box.end.y - c))
	outline.append(Vector2(box.end.x - c, box.end.y))
	if not below:
		outline.append(Vector2(tail_x + 8.0, box.end.y))
		outline.append(tip)
		outline.append(Vector2(tail_x - 6.0, box.end.y))
	outline.append(Vector2(box.position.x + c, box.end.y))
	outline.append(Vector2(box.position.x, box.end.y - c))
	outline.append(Vector2(box.position.x, box.position.y + c))
	var shadow := PackedVector2Array()
	for point in outline:
		shadow.append(point + Vector2(3.0, 3.0))
	canvas.draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.32 * alpha))
	canvas.draw_colored_polygon(outline, Color(TAPE, alpha))
	var closed := outline.duplicate()
	closed.append(outline[0])
	canvas.draw_polyline(closed, Color(STEEL_DARK, alpha), 2.0)
	var mark := Rect2(box.position + Vector2(8.0, 7.0), Vector2(15.0, 15.0))
	var mark_fill := Color(0.70, 0.16, 0.13, alpha) if kind == "warn" else Color(0.13, 0.27, 0.55, alpha)
	canvas.draw_rect(mark, mark_fill)
	canvas.draw_rect(mark, Color(STEEL_DARK, alpha), false, 1.0)
	canvas.draw_string(font, Vector2(mark.position.x, mark.position.y + 12.0), "!" if kind == "warn" else "i", HORIZONTAL_ALIGNMENT_CENTER, mark.size.x, 12, Color(0.96, 0.92, 0.84, alpha))
	canvas.draw_string(font, Vector2(box.position.x + 30.0, box.position.y + 19.0), title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, BUBBLE_WIDTH - 40.0, title_size, Color(STEEL_DARK, alpha))
	canvas.draw_line(Vector2(box.position.x + 30.0, box.position.y + 24.0), Vector2(box.end.x - 10.0, box.position.y + 24.0), Color(PANEL_BORDER, alpha), 1.0)
	for index in range(lines.size()):
		canvas.draw_string(font, Vector2(box.position.x + 10.0, box.position.y + 39.0 + 15.0 * float(index)), str(lines[index]), HORIZONTAL_ALIGNMENT_LEFT, BUBBLE_WIDTH - 16.0, body_size, Color(STEEL_DARK, alpha))
	return box

## Engine plate (top right of the drone card) and its sensor chips below it.
## Rects come from engine_plate_rect / sensor_chip_rects so clicks match.
static func engine_plate_rect(card_rect: Rect2) -> Rect2:
	return Rect2(Vector2(card_rect.end.x - 64.0, card_rect.position.y + 22.0), Vector2(50.0, 16.0))

static func sensor_chip_rects(card_rect: Rect2, count: int) -> Array:
	var rects: Array = []
	var plate := engine_plate_rect(card_rect)
	for index in range(count):
		rects.append(Rect2(Vector2(plate.end.x - 14.0 * float(count - index), plate.end.y + 3.0), Vector2(12.0, 12.0)))
	return rects

static func _draw_drone_engine_plate(canvas: Control, card_rect: Rect2, engine_value: Dictionary) -> void:
	var engine: Dictionary = EngineRulesData.normalize_engine(engine_value)
	var tier_id := str(engine.get("type", ""))
	var plate := engine_plate_rect(card_rect)
	if tier_id.is_empty():
		canvas.draw_rect(plate, Color(0.76, 0.44, 0.24, 0.85))
		canvas.draw_rect(plate, PANEL_BORDER, false, 1.0)
		_draw_card_text(canvas, plate.grow_individual(-3.0, -2.0, -3.0, -2.0), "NO ENGINE", "meta_center", STEEL_DARK)
		return
	canvas.draw_rect(plate, STEEL)
	canvas.draw_rect(plate, PANEL_BORDER, false, 1.0)
	var short_title := str({"clockwork": "CLOCK", "loop": "LOOP", "drum": "DRUM"}.get(tier_id, "ENG"))
	var label := "%s %d/%d" % [short_title, EngineRulesData.loaded_tapes(engine).size(), EngineRulesData.tape_slots(tier_id)]
	_draw_card_text(canvas, plate.grow_individual(-3.0, -2.0, -3.0, -2.0), label, "meta_center", TAPE)
	var sensors: Array = Array(engine.get("sensors", []))
	var chips := sensor_chip_rects(card_rect, sensors.size())
	for index in range(sensors.size()):
		var chip: Rect2 = chips[index]
		var sensor_id := str(sensors[index])
		if sensor_id.is_empty():
			canvas.draw_rect(chip, Color(0.0, 0.0, 0.0, 0.15))
			canvas.draw_rect(chip, PANEL_BORDER, false, 1.0)
			continue
		canvas.draw_rect(chip, ACCENT)
		canvas.draw_rect(chip, STEEL_DARK, false, 1.0)
		_draw_card_text(canvas, chip.grow(-1.0), EngineRulesData.sensor_title(sensor_id).substr(0, 2), "meta_center", STEEL_DARK)

static func _draw_drone_power_badge(canvas: Control, rect: Rect2, power_charge: int, has_power: bool) -> void:
	if not has_power and power_charge <= 0:
		return
	var value_text := str(maxi(power_charge, 0))
	var suit_rect := Rect2(rect.position + Vector2(0.0, 4.0), Vector2(14.0, 8.0))
	_draw_power_suit(canvas, suit_rect, power_charge > 0, 1.0)
	_draw_card_text(canvas, Rect2(Vector2(rect.position.x + 12.0, rect.position.y + 1.0), Vector2(rect.size.x - 12.0, rect.size.y - 2.0)), value_text, "badge_value_right", TAPE)

static func _draw_spider_drone_art(canvas: Control, rect: Rect2) -> void:
	if _draw_texture_fit(canvas, _get_drone_texture("spider"), rect):
		return
	_draw_text_token(canvas, rect, "spider", FONT_SIZE_CARD_META, STEEL_DARK)

static func _draw_butterfly_drone_art(canvas: Control, rect: Rect2) -> void:
	if _draw_texture_fit(canvas, _get_drone_texture("butterfly"), rect):
		return
	_draw_text_token(canvas, rect, "butterfly", FONT_SIZE_CARD_META, STEEL_DARK)

static func _draw_power_suit(canvas: Control, rect: Rect2, charged: bool, line_width: float = 1.5) -> void:
	if _draw_texture_fit(canvas, _get_material_texture("spring"), rect):
		return
	_draw_text_token(canvas, rect, "power", FONT_SIZE_CARD_META, ACCENT if charged else STEEL_LIGHT)

static func _draw_disabled_hatch(canvas: Control, rect: Rect2) -> void:
	var x := rect.position.x - rect.size.y
	while x < rect.end.x:
		canvas.draw_line(Vector2(x, rect.position.y), Vector2(x + rect.size.y, rect.end.y), Color(0.0, 0.0, 0.0, 0.18), 1.0)
		x += 6.0

static func _get_text_style(style_name: String) -> Dictionary:
	match style_name:
		"title_center":
			return {"font_size": FONT_SIZE_CARD_TITLE, "alignment": HORIZONTAL_ALIGNMENT_CENTER, "tracking_color": TEXT}
		"meta_center":
			return {"font_size": FONT_SIZE_CARD_META, "alignment": HORIZONTAL_ALIGNMENT_CENTER, "tracking_color": TAPE_SHADE}
		"value_right":
			return {"font_size": FONT_SIZE_VALUE, "alignment": HORIZONTAL_ALIGNMENT_RIGHT, "tracking_color": STEEL_DARK}
		"badge_value_right":
			return {"font_size": FONT_SIZE_CARD_VALUE, "alignment": HORIZONTAL_ALIGNMENT_RIGHT, "tracking_color": TAPE}
		"tag_left":
			return {"font_size": FONT_SIZE_CARD_TITLE, "alignment": HORIZONTAL_ALIGNMENT_LEFT, "tracking_color": STEEL_DARK}
		_:
			return {"font_size": FONT_SIZE_CARD_TITLE, "alignment": HORIZONTAL_ALIGNMENT_LEFT, "tracking_color": TEXT}

static func _get_info_slot(info_rect: Rect2, slot_name: String) -> Rect2:
	match slot_name:
		"title":
			return Rect2(Vector2(info_rect.position.x, info_rect.position.y + 1.0), Vector2(info_rect.size.x, 9.0))
		"meta":
			return Rect2(Vector2(info_rect.position.x, info_rect.position.y + 11.0), Vector2(info_rect.size.x, 8.0))
		"foot":
			return Rect2(Vector2(info_rect.position.x, info_rect.position.y + 18.0), Vector2(info_rect.size.x, 6.0))
		"value":
			return Rect2(Vector2(info_rect.position.x, info_rect.position.y + 1.0), Vector2(info_rect.size.x, 14.0))
		"qty_label":
			return Rect2(Vector2(info_rect.position.x, info_rect.position.y + 11.0), Vector2(info_rect.size.x * 0.58, 8.0))
		"qty_value":
			return Rect2(Vector2(info_rect.position.x + info_rect.size.x * 0.42, info_rect.position.y + 8.0), Vector2(info_rect.size.x * 0.58, 12.0))
		_:
			return info_rect

static func _get_text_baseline(rect: Rect2, font_size: int) -> float:
	var font := ThemeDB.fallback_font
	return rect.position.y + (rect.size.y - font.get_height(font_size)) * 0.5 + font.get_ascent(font_size)

static func _draw_card_text(canvas: Control, rect: Rect2, text: String, style_name: String, color_override: Variant = null) -> void:
	var style := _get_text_style(style_name)
	var font_size := int(style["font_size"])
	var alignment: HorizontalAlignment = style["alignment"]
	var color: Color = color_override if color_override != null else Color(style["tracking_color"])
	var baseline := _get_text_baseline(rect, font_size)
	canvas.draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, baseline), text, alignment, rect.size.x, font_size, color)

static func _trim_card_label(label: String, max_length: int) -> String:
	var trimmed := label.strip_edges()
	if trimmed.length() <= max_length:
		return trimmed
	return trimmed.substr(0, max_length)

## Icon for a journal INDEX row (one card's art standing for the family).
static func get_journal_category_texture(kind: String) -> Texture2D:
	match kind:
		"goals", "logbook":
			return _get_machine_texture("journal")
		"manual":
			return _get_machine_texture("bench")
		"location":
			return get_location_texture("field")
		"material":
			return _get_material_texture("metal")
		"equipment":
			return _get_equipment_texture("knife")
		"mechanism":
			return _get_crafted_texture("tank")
		"structure":
			return _get_crafted_texture("archive_shelf")
		"drone":
			return _get_drone_texture("spider")
		"enemy":
			return _get_enemy_texture("stalker")
		"machine":
			return _get_machine_texture("bench")
		"tape":
			if _tape_device_art == null:
				_tape_device_art = load_svg_texture("res://assets/cards/device_pixelperfect_fixed.svg")
			return _tape_device_art
		"operator":
			return _get_stat_icon_texture("hp")
		_:
			return null

static func draw_texture_fit(canvas: Control, texture: Texture2D, rect: Rect2, inset: float = 0.0) -> bool:
	return _draw_texture_fit(canvas, texture, rect, inset)
