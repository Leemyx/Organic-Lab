extends VBoxContainer

signal back_requested
signal reaction_completed
signal answer_checked(correct: bool)

const Combustion = preload("res://modules/chemistry_lab/methane_combustion.gd")
const ReactionDiagram = preload("res://modules/chemistry_lab/reaction_diagram.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const MoleculeDiagram = preload("res://modules/atlas/atlas_diagram.gd")
const MethaneQuiz = preload("res://modules/chemistry_lab/methane_quiz.gd")

var coefficients := Combustion.INITIAL
var font_sizes: Dictionary = {}
var coefficient_labels: Array[Label] = []
var decrease_buttons: Array[Button] = []
var increase_buttons: Array[Button] = []
var balance_meter := ProgressBar.new()
var atom_labels: Array[Label] = []
var verify_button: Button
var reset_button: Button
var feedback: Label
var result: PanelContainer
var diagram: ReactionDiagram
var phase_label: Label
var phase_button: Button
var motion := true
var showing_products := false
var reaction_tween: Tween
var intro: VBoxContainer
var simulation: VBoxContainer
var molecule: MoleculeDiagram
var simulate_button: Button
var back: Button
var quiz_button: Button
var quiz: MethaneQuiz

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	back = _button("Înapoi la meniu")
	back.autowrap_mode = TextServer.AUTOWRAP_OFF
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(back_requested.emit)
	add_child(back)
	intro = VBoxContainer.new()
	intro.add_theme_constant_override("separation", 12)
	add_child(intro)
	intro.add_child(_label("1/3 · Structura", 15, LabTheme.CYAN))
	intro.add_child(_label("Molecula de metan", 28))
	intro.add_child(_label("CH₄ are un atom de carbon și patru atomi de hidrogen. Fiecare linie reprezintă o legătură simplă C–H.", 16))
	molecule = MoleculeDiagram.new()
	intro.add_child(molecule)
	molecule.show_molecule({"id": "methane"})
	intro.add_child(_label("Ce se întâmplă cu acești atomi când metanul arde complet în oxigen? Urmărește carbonul și hidrogenul în ecuația reacției.", 16))
	simulate_button = _button("Echilibrează reacția")
	LabTheme.accent(simulate_button)
	simulate_button.pressed.connect(func(): _show_step(simulation))
	intro.add_child(simulate_button)
	simulation = VBoxContainer.new()
	simulation.add_theme_constant_override("separation", 12)
	add_child(simulation)
	simulation.add_child(_label("2/3 · Reacția", 15, LabTheme.CYAN))
	var title := _label("Arderea completă a metanului", 28)
	title.add_theme_constant_override("line_spacing", -4)
	simulation.add_child(title)
	simulation.add_child(_label("Echilibrează reacția schimbând coeficienții. Alege cei mai mici coeficienți întregi pozitivi.", 16, LabTheme.MUTED))

	var workbench := _panel()
	workbench.add_child(_label("Reactanți", 16, LabTheme.CYAN))
	for index in range(0, 2):
		_add_coefficient_row(workbench, index)
	workbench.add_child(HSeparator.new())
	workbench.add_child(_label("Produși", 16, LabTheme.CYAN))
	for index in range(2, 4):
		_add_coefficient_row(workbench, index)
	workbench.add_child(HSeparator.new())
	workbench.add_child(_label("Atomi în reactanți și produși", 14, LabTheme.MUTED))
	balance_meter.max_value = Combustion.ELEMENTS.size()
	balance_meter.show_percentage = false
	balance_meter.custom_minimum_size.y = 8
	workbench.add_child(balance_meter)
	var atoms := HBoxContainer.new()
	workbench.add_child(atoms)
	for element in Combustion.ELEMENTS:
		var count := _label(element, 16)
		count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		atoms.add_child(count)
		atom_labels.append(count)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	simulation.add_child(actions)
	verify_button = _button("Verifică și simulează")
	verify_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LabTheme.accent(verify_button)
	verify_button.pressed.connect(_verify)
	actions.add_child(verify_button)
	reset_button = _button("Resetează")
	reset_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	reset_button.theme_type_variation = &"CompactButton"
	reset_button.custom_minimum_size.x = 96
	reset_button.pressed.connect(_reset)
	actions.add_child(reset_button)
	feedback = _label("", 16, LabTheme.VIOLET)
	simulation.add_child(feedback)

	var observation := _panel()
	result = observation.get_parent() as PanelContainer
	observation.add_child(_label(Combustion.equation(Combustion.BALANCED), 21, LabTheme.CYAN))
	phase_label = _label("", 16)
	observation.add_child(phase_label)
	diagram = ReactionDiagram.new()
	observation.add_child(diagram)
	phase_button = _button("")
	phase_button.pressed.connect(_toggle_phase)
	observation.add_child(phase_button)
	observation.add_child(_label("Aceiași atomi formează dioxid de carbon și apă. Arderea completă eliberează energie sub formă de căldură.", 16))
	observation.add_child(_label("Desenul arată legăturile înainte și după reacție, în 2D.", 14, LabTheme.MUTED))
	quiz_button = _button("Începe testul")
	LabTheme.accent(quiz_button)
	observation.add_child(quiz_button)
	quiz = MethaneQuiz.new()
	add_child(quiz)
	quiz_button.pressed.connect(func(): _show_step(quiz))
	quiz.restart_lesson.connect(_restart_lesson)
	simulation.hide()
	quiz.hide()
	_refresh()

func _show_step(page: Control) -> void:
	for step in [intro, simulation, quiz]:
		step.visible = step == page
	_reveal(back)

func _restart_lesson() -> void:
	_reset()
	quiz.restart()
	_show_step(intro)

func refresh_language() -> void:
	quiz.refresh_language()

func _add_coefficient_row(parent: VBoxContainer, index: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	var species: Dictionary = Combustion.SPECIES[index]
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	identity.add_theme_constant_override("separation", 0)
	row.add_child(identity)
	identity.add_child(_label(species.formula, 19))
	identity.add_child(_label(species.name, 13, LabTheme.MUTED))
	decrease_buttons.append(_step_button(row, "−", species.formula, index, -1))
	var value := _label("", 20)
	value.custom_minimum_size.x = 32
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(value)
	coefficient_labels.append(value)
	increase_buttons.append(_step_button(row, "+", species.formula, index, 1))

func _step_button(row: HBoxContainer, value: String, formula: String, index: int, change: int) -> Button:
	var step := _button(value, 19)
	step.theme_type_variation = &"CompactButton"
	step.custom_minimum_size.x = 46
	step.accessibility_name = "%s %s" % [value, formula]
	step.pressed.connect(_adjust.bind(index, change))
	row.add_child(step)
	return step

func _panel() -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MissionPanel"
	simulation.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	return column

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	LabTheme.label_color(label, color)
	font_sizes[label] = font_size
	return label

func _button(value: String, font_size: int = 16) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", font_size)
	font_sizes[button] = font_size
	return button

func apply_text_size(enabled: bool) -> void:
	molecule.large_text = enabled
	molecule.queue_redraw()
	quiz.apply_text_size(enabled)
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if enabled else 0))

func apply_palette(palette: Dictionary) -> void:
	molecule.apply_palette(palette)
	diagram.apply_palette(palette)

func set_motion(enabled: bool) -> void:
	motion = enabled
	if not enabled and reaction_tween and reaction_tween.is_running():
		_set_phase(true)

func _adjust(index: int, change: int) -> void:
	coefficients[index] = clampi(coefficients[index] + change, 1, Combustion.MAX_COEFFICIENT)
	_refresh()

func _reset() -> void:
	coefficients = Combustion.INITIAL
	_refresh()

func _refresh() -> void:
	for index in coefficient_labels.size():
		coefficient_labels[index].text = str(coefficients[index])
		decrease_buttons[index].disabled = coefficients[index] <= 1
		increase_buttons[index].disabled = coefficients[index] >= Combustion.MAX_COEFFICIENT
	var before := Combustion.atom_counts(coefficients, false)
	var after := Combustion.atom_counts(coefficients, true)
	balance_meter.value = 0
	for index in atom_labels.size():
		var equal := before[index] == after[index]
		balance_meter.value += int(equal)
		atom_labels[index].text = "%s  %d %s %d" % [Combustion.ELEMENTS[index], before[index], "=" if equal else "≠", after[index]]
		LabTheme.label_color(atom_labels[index], LabTheme.CYAN if equal else LabTheme.VIOLET)
	feedback.hide()
	result.hide()
	_set_phase(false)

func _verify() -> void:
	if Combustion.atom_counts(coefficients, false) != Combustion.atom_counts(coefficients, true):
		feedback.text = "Ajustează coeficienții pentru elementele marcate cu ≠."
	elif coefficients != Combustion.BALANCED:
		feedback.text = "Atomii sunt echilibrați. Redu coeficienții la cel mai mic raport întreg."
	else:
		feedback.hide()
		result.show()
		_play_reaction()
		reaction_completed.emit()
		answer_checked.emit(true)
		_reveal(result)
		return
	feedback.show()
	answer_checked.emit(false)
	_reveal(feedback)

func _play_reaction() -> void:
	if not motion:
		_set_phase(true)
		return
	_set_phase(false)
	showing_products = true
	phase_label.text = "Rearanjarea atomilor"
	phase_button.text = "Vezi reactanții"
	reaction_tween = create_tween()
	reaction_tween.tween_property(diagram, "progress", 1.0, 1.1)
	reaction_tween.finished.connect(_set_phase.bind(true))

func _toggle_phase() -> void:
	if showing_products:
		_set_phase(false)
	else:
		_play_reaction()

func _set_phase(products: bool) -> void:
	if reaction_tween and reaction_tween.is_running():
		reaction_tween.kill()
	showing_products = products
	diagram.progress = 1.0 if products else 0.0
	phase_label.text = "Produși" if products else "Reactanți"
	phase_button.text = "Vezi reactanții" if products else "Vezi produșii"

func _reveal(control: Control) -> void:
	await get_tree().process_frame
	if not control.is_visible_in_tree():
		return
	var ancestor := get_parent()
	while ancestor and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor:
		ancestor.ensure_control_visible(control)

