extends VBoxContainer

signal back_requested
signal case_completed
signal answer_checked(correct: bool)

const Sample = preload("res://modules/detective/unknown_sample.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")

var font_sizes: Dictionary = {}
var back_button: Button
var clue_button: Button
var clue_labels: Array[Label] = []
var clues_opened := 0
var choice_group := ButtonGroup.new()
var choices: Array[Button] = []
var verify_button: Button
var restart_button: Button
var feedback: PanelContainer
var feedback_title: Label
var feedback_body: Label
var solved := false

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	back_button = _button("Înapoi la meniu")
	back_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back_button.pressed.connect(back_requested.emit)
	add_child(back_button)
	add_child(_label("Proba necunoscută", 30))
	add_child(_label("Deschide un indiciu, apoi identifică hidrocarbura.", 16, LabTheme.MUTED))

	var evidence := _panel()
	evidence.add_child(_label("Formula moleculară", 14, LabTheme.MUTED))
	evidence.add_child(_label(Sample.FORMULA, 30, LabTheme.CYAN))
	evidence.add_child(HSeparator.new())
	for description in Sample.CLUES:
		var clue := _label(description, 16)
		evidence.add_child(clue)
		clue_labels.append(clue)
	clue_button = _button("")
	clue_button.pressed.connect(_open_clue)
	evidence.add_child(clue_button)

	add_child(_label("Ce substanță este în probă?", 19))
	for _candidate in Sample.CANDIDATES:
		var choice := _button("")
		choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice.toggle_mode = true
		choice.button_group = choice_group
		choice.toggled.connect(_on_choice_changed)
		add_child(choice)
		choices.append(choice)
	refresh_language()

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	add_child(actions)
	verify_button = _button("Verifică răspunsul")
	verify_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LabTheme.accent(verify_button)
	verify_button.pressed.connect(_verify)
	actions.add_child(verify_button)
	restart_button = _button("Reîncepe")
	restart_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restart_button.pressed.connect(_restart)
	actions.add_child(restart_button)

	var result := _panel()
	feedback = result.get_parent() as PanelContainer
	feedback_title = _label("", 19, LabTheme.CYAN)
	result.add_child(feedback_title)
	feedback_body = _label("", 16)
	result.add_child(feedback_body)
	feedback.hide()
	_refresh_controls()

func refresh_language() -> void:
	for index in choices.size():
		var candidate: Dictionary = Sample.CANDIDATES[index]
		choices[index].text = "%s\n%s" % [Words.say(candidate.name), candidate.structure]

func apply_text_size(enabled: bool) -> void:
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if enabled else 0))

func _open_clue() -> void:
	if not clue_button.visible:
		return
	clues_opened += 1
	_refresh_controls()
	if not clue_button.visible:
		choices[0].grab_focus()

func _on_choice_changed(selected: bool) -> void:
	if selected:
		feedback.hide()
		_refresh_controls()

func _verify() -> void:
	if verify_button.disabled:
		return
	solved = Sample.matches_clues(choices.find(choice_group.get_pressed_button()))
	if solved:
		feedback_title.text = "Caz rezolvat"
		feedback_body.text = "Proba este 2-metilpropan (izobutan). Are aceeași formulă ca butanul, dar atomii de carbon sunt legați diferit. Cei doi compuși sunt izomeri de catenă."
	else:
		feedback_title.text = "Mai încearcă"
		feedback_body.text = "Butanul are patru atomi de carbon într-un lanț continuu. Compară lungimea lui cu indiciul."
	_refresh_controls()
	feedback.show()
	if solved:
		restart_button.grab_focus()
		case_completed.emit()
	answer_checked.emit(solved)
	_reveal(feedback)

func _restart() -> void:
	clues_opened = 0
	solved = false
	for choice in choices:
		choice.set_pressed_no_signal(false)
	feedback.hide()
	_refresh_controls()
	clue_button.grab_focus()
	_reveal(clue_button)

func _refresh_controls() -> void:
	for index in clue_labels.size():
		clue_labels[index].visible = index < clues_opened
	for choice in choices:
		choice.disabled = solved
	var has_selection := choice_group.get_pressed_button() != null
	clue_button.text = "Deschide un indiciu" if clues_opened == 0 else "Următorul indiciu"
	clue_button.visible = not solved and clues_opened < clue_labels.size()
	verify_button.disabled = solved or not has_selection or clues_opened == 0
	restart_button.disabled = not has_selection and clues_opened == 0

func _reveal(control: Control) -> void:
	await get_tree().process_frame
	if not control.is_visible_in_tree():
		return
	var ancestor := get_parent()
	while ancestor and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor:
		ancestor.ensure_control_visible(control)

func _panel() -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MissionPanel"
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	return column

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LabTheme.label_color(label, color)
	font_sizes[label] = font_size
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	font_sizes[button] = 16
	return button
