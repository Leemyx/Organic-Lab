extends RefCounted
## Drafts are local and separate from earned stars.

const VERSION := 1
const MAX_NOTES := 2000

var path := "user://lab_notebook.cfg"
var boards: Dictionary = {}
var case_step := 0
var notes := ""
var last_activity := ""
var dirty := false
var read_error: Error = OK
var write_error: Error = OK

func load_drafts() -> void:
	if path.is_empty() or not FileAccess.file_exists(path):
		return
	var config := ConfigFile.new()
	read_error = config.load(path)
	if read_error != OK:
		return
	if config.get_value("notebook", "version", 0) != VERSION:
		read_error = ERR_FILE_UNRECOGNIZED
		return
	var step: Variant = config.get_value("notebook", "case_step", 0)
	case_step = clampi(step, 0, 3) if step is int else 0
	var text: Variant = config.get_value("notebook", "notes", "")
	notes = text.left(MAX_NOTES) if text is String else ""
	var position: Variant = config.get_value("notebook", "last_activity", "")
	last_activity = position if position is String else ""
	var drafts: Variant = config.get_value("notebook", "boards", {})
	boards = drafts if drafts is Dictionary else {}

func save_pending() -> void:
	if not dirty or path.is_empty() or read_error != OK:
		return
	var config := ConfigFile.new()
	config.set_value("notebook", "version", VERSION)
	config.set_value("notebook", "case_step", case_step)
	config.set_value("notebook", "notes", notes)
	config.set_value("notebook", "last_activity", last_activity)
	config.set_value("notebook", "boards", boards)
	var pending := "%s.%d.tmp" % [path, OS.get_process_id()]
	write_error = config.save(pending)
	if write_error == OK:
		write_error = DirAccess.rename_absolute(pending, path)
		if write_error != OK:
			DirAccess.remove_absolute(pending)
	dirty = write_error != OK
