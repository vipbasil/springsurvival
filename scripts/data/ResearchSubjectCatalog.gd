extends RefCounted

class_name ResearchSubjectCatalog

const ENTITIES_PATH := "res://resources/instructions/entities.json"
const CATEGORY_SPECS := [
	{"section": "materials", "kind": "material"},
	{"section": "locations", "kind": "location"},
	{"section": "enemies", "kind": "enemy"},
	{"section": "machines", "kind": "machine"},
	{"section": "drones", "kind": "drone"},
	{"section": "tapes", "kind": "tape"},
	{"section": "resources", "kind": "resource"},
	{"section": "equipment", "kind": "equipment"},
	{"section": "structures", "kind": "structure"},
	{"section": "mechanisms", "kind": "mechanism"},
]

static var _loaded := false
static var _subjects: Array = []
static var _subjects_by_key := {}
static var _subject_keys_by_token := {}

static func get_all_research_subjects() -> Array:
	_ensure_loaded()
	var subjects: Array = []
	for subject_variant in _subjects:
		if typeof(subject_variant) != TYPE_DICTIONARY:
			continue
		var subject: Dictionary = Dictionary(subject_variant)
		subjects.append({
			"kind": str(subject.get("kind", "")),
			"type": str(subject.get("type", "")),
		})
	return subjects

static func get_named_subject_key(token: String) -> String:
	_ensure_loaded()
	return str(_subject_keys_by_token.get(_normalize_token(token), ""))

static func get_subject(subject_key: String) -> Dictionary:
	_ensure_loaded()
	if not _subjects_by_key.has(subject_key):
		return {}
	return Dictionary(_subjects_by_key[subject_key]).duplicate(true)

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_subjects = []
	_subjects_by_key = {}
	_subject_keys_by_token = {}
	if not FileAccess.file_exists(ENTITIES_PATH):
		push_warning("Research subject catalog missing at %s" % ENTITIES_PATH)
		return
	var file := FileAccess.open(ENTITIES_PATH, FileAccess.READ)
	if file == null:
		push_warning("Failed to open research subject catalog at %s" % ENTITIES_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Research subject catalog at %s is not a dictionary" % ENTITIES_PATH)
		return
	var entities: Dictionary = Dictionary(parsed)
	for spec_variant in CATEGORY_SPECS:
		var spec: Dictionary = Dictionary(spec_variant)
		var kind := str(spec.get("kind", ""))
		var section := str(spec.get("section", ""))
		var entries := Array(entities.get(section, []))
		for entry_variant in entries:
			if typeof(entry_variant) != TYPE_DICTIONARY:
				continue
			var entry: Dictionary = Dictionary(entry_variant)
			if not bool(entry.get("researchable", true)):
				continue
			var subject_type := str(entry.get("id", "")).strip_edges()
			if subject_type.is_empty():
				continue
			var subject_key := "%s_%s" % [kind, subject_type]
			var subject := {
				"key": subject_key,
				"kind": kind,
				"type": subject_type,
				"title": str(entry.get("label", subject_type.replace("_", " ").to_upper())).strip_edges(),
				"aliases": Array(entry.get("aliases", [])).duplicate(true),
			}
			_subjects.append(subject)
			_subjects_by_key[subject_key] = subject
			_register_subject_tokens(subject)

static func _register_subject_tokens(subject: Dictionary) -> void:
	var subject_key := str(subject.get("key", ""))
	if subject_key.is_empty():
		return
	var tokens: Array = []
	tokens.append(str(subject.get("title", "")))
	for alias_variant in Array(subject.get("aliases", [])):
		tokens.append(str(alias_variant))
	for token_variant in tokens:
		var normalized := _normalize_token(str(token_variant))
		if normalized.is_empty() or _subject_keys_by_token.has(normalized):
			continue
		_subject_keys_by_token[normalized] = subject_key

static func _normalize_token(token: String) -> String:
	return token.strip_edges().replace("_", " ").to_upper()
