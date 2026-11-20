extends RefCounted
## Only accessibility preferences; game progress is a separate future service.
var reduced_motion := false
var large_text := false
var path := "user://preferences.cfg"
var last_error := OK

func load_preferences() -> Error:
	var config := ConfigFile.new()
	last_error = config.load(path)
	if last_error == ERR_FILE_NOT_FOUND:
		last_error = OK
		return OK
	if last_error != OK:
		return last_error
	var motion: Variant = config.get_value("accessibility", "reduced_motion", false)
	var text_size: Variant = config.get_value("accessibility", "large_text", false)
	reduced_motion = motion if motion is bool else false
	large_text = text_size if text_size is bool else false
	return OK

func save_preferences() -> Error:
	var config := ConfigFile.new()
	config.set_value("accessibility", "reduced_motion", reduced_motion)
	config.set_value("accessibility", "large_text", large_text)
	last_error = config.save(path)
	return last_error
