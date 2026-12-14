extends VBoxContainer

signal back_requested

const Progress = preload("res://scripts/data/player_progress.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")
const ACHIEVEMENTS := [
	["Prima stea", "Câștigă prima stea într-o activitate."],
	["Constructor organic", "Rezolvă cele șase misiuni de bază."],
	["Conexiuni", "Repară o moleculă și termină un nivel de conexiuni."],
	["Rundă perfectă", "Obține 60 de puncte într-o rundă contra timp."],
]

var back_button: Button
var level_label: Label
var stars_label: Label
var level_progress: ProgressBar
var next_level: Label
var mission_stars: Label
var laboratory_stars: Label
var detective_stars: Label
var dossier_stars: Label
var timed_stars: Label
var save_status: Label
var achievement_labels: Array[Label] = []
var font_sizes: Dictionary = {}

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	back_button = Button.new()
	back_button.text = "Înapoi la meniu"
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back_button.custom_minimum_size.y = 48
	back_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back_button.pressed.connect(back_requested.emit)
	font_sizes[back_button] = 16
	add_child(back_button)
	_label(self, "Progres", 30)
	var summary := _panel()
	level_label = _label(summary, "", 24, LabTheme.CYAN)
	stars_label = _label(summary, "", 17)
	level_progress = ProgressBar.new()
	level_progress.show_percentage = false
	level_progress.max_value = Progress.XP_PER_LEVEL
	level_progress.custom_minimum_size.y = 6
	summary.add_child(level_progress)
	next_level = _label(summary, "", 14, LabTheme.MUTED)

	var activities := _panel()
	_label(activities, "Activități", 20, LabTheme.CYAN)
	laboratory_stars = _label(activities, "", 16)
	mission_stars = _label(activities, "", 16)
	detective_stars = _label(activities, "", 16)
	dossier_stars = _label(activities, "", 16)
	timed_stars = _label(activities, "", 16)

	var awards := _panel()
	_label(awards, "Realizări", 20, LabTheme.CYAN)
	for achievement in ACHIEVEMENTS:
		awards.add_child(HSeparator.new())
		achievement_labels.append(_label(awards, "", 17, LabTheme.VIOLET))
		_label(awards, achievement[1], 15, LabTheme.MUTED)
	save_status = _label(self, "", 15, LabTheme.MUTED)

func refresh(progress: Progress) -> void:
	var mission_count: int = Progress.Validator.TARGETS.size()
	var solved := progress.solved_missions()
	var missions_done := solved.size()
	var lab := progress.stars_for(Progress.LAB)
	var detective := progress.stars_for(Progress.DETECTIVE)
	var timed := progress.stars_for(Progress.TIMED)
	var maximum_stars := mission_count + 6 + 21
	var maximum_level := 1 + floori(maximum_stars * Progress.XP_PER_STAR / float(Progress.XP_PER_LEVEL))
	level_label.text = Words.say("Nivel %d · %d XP") % [progress.level(), progress.xp()]
	stars_label.text = Words.say("%d / %d stele") % [progress.total_stars(), maximum_stars]
	var at_maximum := progress.level() == maximum_level
	level_progress.visible = not at_maximum
	level_progress.value = progress.xp() % Progress.XP_PER_LEVEL
	next_level.text = "Nivel maxim" if at_maximum else Words.say("%d XP până la nivelul următor") % (Progress.XP_PER_LEVEL - int(level_progress.value))
	mission_stars.text = Words.say("Misiuni · %d/%d ★") % [missions_done, mission_count]
	laboratory_stars.text = Words.say("Repară moleculele · %d/1 ★") % lab
	detective_stars.text = Words.say("Conexiuni chimice · %d/1 ★") % detective
	dossier_stars.text = Words.say("Dosarul C₄H₈ · %d/1 ★") % progress.stars_for(Progress.DOSSIER)
	timed_stars.text = Words.say("Provocări contra timp · %d/3 ★") % timed
	var core_missions_done := 0
	for index in Progress.Validator.CORE_MISSION_COUNT:
		core_missions_done += int(solved.has(index))
	var unlocked := [progress.total_stars() > 0, core_missions_done == Progress.Validator.CORE_MISSION_COUNT, lab + detective == 2, timed == 3]
	for index in achievement_labels.size():
		var name := Words.say(ACHIEVEMENTS[index][0])
		achievement_labels[index].text = "%s  %s" % ["✓" if unlocked[index] else "○", name]
		achievement_labels[index].accessibility_name = Words.say("Realizare deblocată · %s" if unlocked[index] else "Realizare de deblocat · %s") % name
	save_status.visible = progress.read_error != OK or progress.write_error != OK
	save_status.text = "Progresul salvat nu a putut fi citit. Progresul nou rămâne în această sesiune." if progress.read_error != OK else "Progresul nu a putut fi salvat. Jocul va reîncerca în această sesiune."

func apply_text_size(enabled: bool) -> void:
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if enabled else 0))

func _panel() -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MissionPanel"
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	return column

func _label(parent: Control, value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LabTheme.label_color(label, color)
	font_sizes[label] = font_size
	parent.add_child(label)
	return label
