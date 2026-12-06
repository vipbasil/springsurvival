extends RefCounted

class_name OperatorProfileArt

## Operator photos and profile previews, shared by the Ark deployment scene and
## the workshop table.

const WorkshopArtData := preload("res://scripts/ui/WorkshopArt.gd")
const OPERATOR_ID_PHOTO := preload("res://assets/cards/operator_id_photo.svg")
const OPERATOR_LERA_PHOTO := preload("res://assets/cards/operator_lera.png")
const OPERATOR_MIRA_PHOTO := preload("res://assets/cards/operator_mira.svg")
const OPERATOR_DREN_PHOTO := preload("res://assets/cards/operator_dren.svg")
const OPERATOR_VEGA_PHOTO_PATH := "res://assets/cards/operator_vega.svg"

static var _vega_photo_cache: Texture2D = null

static func get_photo(profile_id: String) -> Texture2D:
	match profile_id.strip_edges().to_lower():
		"lera":
			return OPERATOR_LERA_PHOTO
		"mira":
			return OPERATOR_MIRA_PHOTO
		"dren":
			return OPERATOR_DREN_PHOTO
		"vega":
			if _vega_photo_cache == null:
				_vega_photo_cache = WorkshopArtData.load_svg_texture(OPERATOR_VEGA_PHOTO_PATH)
			if _vega_photo_cache != null:
				return _vega_photo_cache
	return OPERATOR_ID_PHOTO

## Card state for drawing a not-yet-deployed operator profile.
static func build_preview_state(profile: Dictionary, max_energy: int, max_hp: int) -> Dictionary:
	var specialization := str(profile.get("specialization", "")).strip_edges().to_lower()
	var state := {
		"energy": max_energy,
		"max_energy": max_energy,
		"hp": max_hp,
		"max_hp": max_hp,
		"status": "active",
		"specialization": specialization,
		"equipment_slots": [
			{"slot_index": 0, "item_type": "", "display_name": ""},
			{"slot_index": 1, "item_type": "", "display_name": ""},
			{"slot_index": 2, "item_type": "", "display_name": ""},
		],
	}
	var equipment_type := str(profile.get("starting_equipment", "")).strip_edges()
	if not equipment_type.is_empty():
		var display_name := equipment_type.replace("_", " ").capitalize()
		state["equipment_slots"][0] = {
			"slot_index": 0,
			"item_type": equipment_type,
			"display_name": display_name,
		}
	var totals := {"attack": 0, "armor": 0, "stealth": 0, "utility": 0}
	match equipment_type:
		"knife":
			totals["attack"] = 1
		"bow":
			totals["attack"] = 3
			totals["armor"] = -1
		"plate_mail":
			totals["armor"] = 3
			totals["stealth"] = -1
		"hide_cloak":
			totals["stealth"] = 3
		"tool_kit":
			totals["utility"] = 3
	state["equipment_totals"] = totals
	var combat_totals := totals.duplicate(true)
	if specialization == "military":
		combat_totals["attack"] = int(combat_totals.get("attack", 0)) + 1
		combat_totals["armor"] = int(combat_totals.get("armor", 0)) + 1
	state["combat_totals"] = combat_totals
	return state

static func build_starter_text(profile: Dictionary) -> String:
	var extras: Array[String] = []
	var equipment_name := str(profile.get("starting_equipment", "")).strip_edges()
	if not equipment_name.is_empty():
		extras.append("starts with %s" % equipment_name.replace("_", " ").to_upper())
	for extra_variant in Array(profile.get("extra_materials", [])):
		if typeof(extra_variant) != TYPE_DICTIONARY:
			continue
		var extra_material: Dictionary = extra_variant
		var quantity := maxi(int(extra_material.get("quantity", 0)), 0)
		var item_type := str(extra_material.get("type", "")).strip_edges()
		if quantity <= 0 or item_type.is_empty():
			continue
		extras.append("+%d %s" % [quantity, item_type.replace("_", " ").to_upper()])
	var signature := str(profile.get("signature", "")).strip_edges()
	if not signature.is_empty():
		extras.append(signature)
	return ". ".join(extras)

const STAMP_DEPLOYED := Color(0.13, 0.27, 0.55, 0.88)
const STAMP_RIP := Color(0.70, 0.11, 0.09, 0.88)
const STAMP_PAPER := Color(0.95, 0.91, 0.82, 0.93)

## The stamp text for a deployment summary or fallen-operator record:
## [title, line_a, line_b].
static func build_stamp_lines(record: Dictionary, rip: bool) -> Array:
	if rip:
		var cause := str(record.get("cause", "")).to_upper()
		return ["R.I.P.", "%s – %s" % [short_date(str(record.get("deployed_at", ""))), short_date(str(record.get("ended_at", "")))], cause if not cause.is_empty() else "CAUSE UNKNOWN"]
	return ["DEPLOYED", "SINCE %s" % short_date(str(record.get("deployed_at", ""))), "%d DRONES · %d SITES" % [int(record.get("drones", 0)), int(record.get("sites", 0))]]

## A rubber stamp across an operator card, carrying the deployment's details.
static func draw_stamp(canvas: CanvasItem, card_rect: Rect2, record: Dictionary, rip: bool) -> void:
	var ink := STAMP_RIP if rip else STAMP_DEPLOYED
	var lines := build_stamp_lines(record, rip)
	var scale := card_rect.size.x / 128.0
	var stamp_size := Vector2(card_rect.size.x - 8.0 * scale, 66.0 * scale)
	var center := card_rect.position + Vector2(card_rect.size.x * 0.5, card_rect.size.y * 0.56)
	canvas.draw_set_transform(center, deg_to_rad(-7.0), Vector2.ONE)
	var box := Rect2(-stamp_size * 0.5, stamp_size)
	canvas.draw_rect(box, STAMP_PAPER)
	canvas.draw_rect(box, ink, false, 2.5)
	canvas.draw_rect(box.grow(-4.0), ink, false, 1.0)
	var font := ThemeDB.fallback_font
	var inner := box.size.x - 12.0
	var small := int(round(10.0 * scale))
	canvas.draw_string(font, Vector2(box.position.x, box.position.y + 25.0 * scale), str(lines[0]), HORIZONTAL_ALIGNMENT_CENTER, box.size.x, int(round(19.0 * scale)), ink)
	canvas.draw_line(Vector2(box.position.x + 12.0, box.position.y + 31.0 * scale), Vector2(box.end.x - 12.0, box.position.y + 31.0 * scale), ink, 1.0)
	canvas.draw_string(font, Vector2(box.position.x + 6.0, box.position.y + 45.0 * scale), fit_text(str(lines[1]), inner, small), HORIZONTAL_ALIGNMENT_CENTER, inner, small, ink)
	canvas.draw_string(font, Vector2(box.position.x + 6.0, box.position.y + 58.0 * scale), fit_text(str(lines[2]), inner, small), HORIZONTAL_ALIGNMENT_CENTER, inner, small, ink)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func short_date(iso: String) -> String:
	# "2026-12-02T21:16:41" -> "02.12.26"
	if iso.length() < 10:
		return "?"
	return "%s.%s.%s" % [iso.substr(8, 2), iso.substr(5, 2), iso.substr(2, 2)]

static func fit_text(text: String, width: float, font_size: int) -> String:
	var font := ThemeDB.fallback_font
	if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= width:
		return text
	var trimmed := text
	while trimmed.length() > 1 and font.get_string_size(trimmed + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
		trimmed = trimmed.substr(0, trimmed.length() - 1)
	return trimmed + "…"
