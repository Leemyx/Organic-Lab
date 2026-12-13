extends RefCounted
## Only best stars are stored. XP, levels and achievements are derived from them.

const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const XP_PER_STAR := 25
const XP_PER_LEVEL := 75
const SCHEMA_VERSION := 1
const LAB := "methane_combustion"
const DETECTIVE := "unknown_sample"
const DOSSIER := "c4h8_dossier"
const TIMED := "timed_round"

var path := "user://progress.cfg"
var read_error: Error = OK
var write_error: Error = OK
var _stars: Dictionary[String, int] = {}
var _dirty := false
var adventure := {}

func save_adventure() -> void:
	_dirty = true
	save_pending()

func load_progress() -> void:
	if path.is_empty() or not FileAccess.file_exists(path):
		return
	var config := ConfigFile.new()
	read_error = config.load(path)
	if read_error != OK:
		return
	if config.get_value("progress", "version", 0) != SCHEMA_VERSION:
		read_error = ERR_FILE_UNRECOGNIZED
		return
	var stored = config.get_value("progress", "adventure", {})
	if stored is Dictionary:
		adventure = stored
	if not config.has_section("stars"):
		return
	for activity in config.get_section_keys("stars"):
		var earned: Variant = config.get_value("stars", activity)
		if earned is int and earned > 0 and earned <= max_stars(activity):
			_stars[activity] = earned

func save_pending() -> void:
	if not _dirty or read_error != OK or path.is_empty():
		return
	var config := ConfigFile.new()
	config.set_value("progress", "version", SCHEMA_VERSION)
	config.set_value("progress", "adventure", adventure)
	for activity in _stars:
		config.set_value("stars", activity, _stars[activity])
	var pending := "%s.%d.tmp" % [path, OS.get_process_id()]
	write_error = config.save(pending)
	if write_error == OK:
		write_error = DirAccess.rename_absolute(pending, path)
		if write_error != OK:
			DirAccess.remove_absolute(pending)
	_dirty = write_error != OK

func record(activity: String, earned: int) -> int:
	var previous := stars_for(activity)
	if earned <= previous or earned > max_stars(activity):
		save_pending()
		return 0
	_stars[activity] = earned
	_dirty = true
	save_pending()
	return (earned - previous) * XP_PER_STAR

func stars_for(activity: String) -> int:
	return _stars.get(activity, 0)

func total_stars() -> int:
	var count := 0
	for earned in _stars.values():
		count += earned
	return count

func xp() -> int:
	return total_stars() * XP_PER_STAR

func level() -> int:
	return 1 + floori(xp() / float(XP_PER_LEVEL))

func solved_missions() -> Dictionary:
	var completed := {}
	for index in Validator.TARGETS.size():
		if stars_for(Validator.TARGETS[index].id) > 0:
			completed[index] = true
	return completed

static func max_stars(activity: String) -> int:
	if activity in ["world0","world1","world2","world3","world4","world5","elements"]:
		return 3
	if activity == TIMED:
		return 3
	if activity == LAB or activity == DETECTIVE or activity == DOSSIER:
		return 1
	for target in Validator.TARGETS:
		if target.id == activity:
			return 1
	return 0
