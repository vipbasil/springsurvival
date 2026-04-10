extends RefCounted

class_name StateTableCardRegistry

const _ALIASES := {
	"crafted": "structure",
}

const _DEFS := {
	"location": {"id_field": "location_id"},
	"enemy": {"id_field": "enemy_id"},
	"dog": {"id_field": "dog_id"},
	"material": {"id_field": "material_id"},
	"blueprint": {"id_field": "blueprint_id"},
	"mechanism": {"id_field": "mechanism_id"},
	"structure": {"id_field": "structure_id"},
	"equipment": {"id_field": "equipment_id"},
}

static func normalize_kind(kind: String) -> String:
	var lowered := kind.strip_edges().to_lower()
	return str(_ALIASES.get(lowered, lowered))

static func is_state_table_kind(kind: String) -> bool:
	return _DEFS.has(normalize_kind(kind))

static func get_id_field(kind: String) -> String:
	var normalized := normalize_kind(kind)
	if not _DEFS.has(normalized):
		return ""
	return str(Dictionary(_DEFS[normalized]).get("id_field", ""))

static func get_layout_key(kind: String, card_id: String) -> String:
	var normalized := normalize_kind(kind)
	if card_id.is_empty() or not _DEFS.has(normalized):
		return ""
	return "%s_%s" % [normalized, card_id]

static func get_supported_kinds() -> Array:
	return _DEFS.keys()
