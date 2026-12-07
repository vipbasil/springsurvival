extends RefCounted

class_name SaveStore

## Save files (#23): JSON objects written atomically with one backup.
##
## write(): the data goes to "<path>.tmp" first; only when that file is
## complete does it replace "<path>" (a rename). With rotate_backup, the
## current "<path>" is first copied to "<path>.bak" - but only if it is a
## valid save, so a damaged file never replaces a good backup.
##
## read(): "<path>", or "<path>.bak" when the main file is missing or not a
## JSON object. A file that is there but unreadable, with no good backup,
## is reported "damaged" (callers must not write over it).

static func _globalize(path: String) -> String:
	return ProjectSettings.globalize_path(path)

## The JSON object in a file, or null when missing, unreadable or not an object.
static func parse_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if typeof(parsed) == TYPE_DICTIONARY else null

## True when the save or its backup is on disk.
static func exists(path: String) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")

## {"ok", "data", "error": "" | "missing" | "damaged", "from_backup"}.
static func read(path: String) -> Dictionary:
	var main: Variant = parse_file(path)
	if main != null:
		return {"ok": true, "data": Dictionary(main), "error": "", "from_backup": false}
	var backup: Variant = parse_file(path + ".bak")
	if backup != null:
		return {"ok": true, "data": Dictionary(backup), "error": "", "from_backup": true}
	var error := "damaged" if exists(path) else "missing"
	return {"ok": false, "data": {}, "error": error, "from_backup": false}

## {"ok", "error"}. Nothing on disk changes unless the new file was written
## completely.
static func write(path: String, data: Dictionary, rotate_backup: bool = false) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(_globalize(path.get_base_dir()))
	var text := JSON.stringify(data)
	var temp_path := path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "cannot open %s (%s)" % [temp_path, error_string(FileAccess.get_open_error())]}
	file.store_string(text)
	var write_error := file.get_error()
	file.close()
	var written := FileAccess.open(temp_path, FileAccess.READ)
	var written_length := written.get_length() if written != null else -1
	if written != null:
		written.close()
	if write_error != OK or written_length != text.to_utf8_buffer().size():
		DirAccess.remove_absolute(_globalize(temp_path))
		return {"ok": false, "error": "incomplete write to %s" % temp_path}
	if rotate_backup and parse_file(path) != null:
		DirAccess.copy_absolute(_globalize(path), _globalize(path + ".bak"))
	var rename_error := DirAccess.rename_absolute(_globalize(temp_path), _globalize(path))
	if rename_error != OK:
		return {"ok": false, "error": "cannot replace %s (%s)" % [path, error_string(rename_error)]}
	return {"ok": true, "error": ""}

## Moves a damaged file aside (kept, never deleted) and returns its new path.
static func move_aside(path: String, label: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var stamp := Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var target := path.get_base_dir().path_join("%s.%s_%s.%s" % [path.get_file().get_basename(), label, stamp, path.get_extension()])
	if DirAccess.rename_absolute(_globalize(path), _globalize(target)) != OK:
		return ""
	return target
