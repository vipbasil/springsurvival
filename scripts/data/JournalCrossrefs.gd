extends RefCounted

class_name JournalCrossrefs

const ResearchSubjectCatalogData = preload("res://scripts/data/ResearchSubjectCatalog.gd")

static func get_recipe_related_subject_keys(recipe: Dictionary) -> Array:
	var related_keys: Array[String] = []
	var result_subject_key := get_named_subject_key(str(recipe.get("result", "")))
	if not result_subject_key.is_empty():
		related_keys.append(result_subject_key)
	for part_variant in Array(recipe.get("formula_parts", [])):
		var part_subject_key := get_formula_part_subject_key(str(part_variant))
		if not part_subject_key.is_empty():
			related_keys.append(part_subject_key)
	# The subject a recipe is filed under in recipes.json teaches it too (a ROOM
	# is filed under the SHOVEL, which is worn, not used up as a part).
	var filed_under := str(recipe.get("subject_key", ""))
	if not filed_under.is_empty() and not ResearchSubjectCatalogData.get_subject(filed_under).is_empty():
		related_keys.append(filed_under)
	return dedupe_strings(related_keys)

static func get_formula_part_subject_key(part: String) -> String:
	var normalized := part.strip_edges()
	if normalized.is_empty():
		return ""
	var quantity_marker := normalized.to_lower().rfind(" x")
	if quantity_marker != -1:
		normalized = normalized.substr(0, quantity_marker).strip_edges()
	return get_named_subject_key(normalized)

static func get_named_subject_key(token: String) -> String:
	return ResearchSubjectCatalogData.get_named_subject_key(token)

static func dedupe_strings(values: Array) -> Array:
	var unique := {}
	var result: Array = []
	for value_variant in values:
		var value := str(value_variant)
		if value.is_empty() or unique.has(value):
			continue
		unique[value] = true
		result.append(value)
	return result
