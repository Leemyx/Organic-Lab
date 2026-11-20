extends VBoxContainer
signal back_requested
const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
const Canvas = preload("res://modules/molecule_builder/molecule_canvas.gd")
const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
var challenge_picker: OptionButton
var challenge_hint: Label
var result_label: Label
var rewards_label: Label
var solved: Dictionary = {}
var verify_button: Button
var graph = Graph.new()
var canvas: Control
var message: Label
var inventory: Label
var undo_button: Button
var redo_button: Button
var clear_button: Button
var tools: Dictionary = {}
var large_text := false
var labels: Dictionary = {}

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	var header := HBoxContainer.new()
	var back := _button("←", 22)
	back.size_flags_horizontal = Control.SIZE_FILL
	back.custom_minimum_size.x = 52
	back.tooltip_text = "Înapoi la meniu"
	back.pressed.connect(func(): back_requested.emit())
	header.add_child(back)
	var title := _label("Constructor", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)
	add_child(header)

	challenge_picker = OptionButton.new()
	challenge_picker.custom_minimum_size.y = 48
	labels[challenge_picker] = 14
	challenge_picker.add_item("Explorare liberă")
	for target in Validator.TARGETS:
		challenge_picker.add_item(target.name + " · " + target.formula)
	for state in ["normal", "hover", "pressed", "focus"]:
		challenge_picker.add_theme_stylebox_override(state, get_theme_stylebox(state, "Button"))
	challenge_picker.item_selected.connect(_select_challenge)
	add_child(challenge_picker)

	canvas = Canvas.new()
	canvas.graph = graph
	canvas.feedback.connect(_feedback)
	add_child(canvas)
	var group := ButtonGroup.new()
	_add_tool_row(group, [["C", "+ C"], ["H", "+ H"], ["move", "Mută"]])
	_add_tool_row(group, [["1", "Simplă"], ["2", "Dublă"], ["3", "Triplă"], ["erase", "Șterge"]])
	tools.C.button_pressed = true
	tools.C.add_theme_color_override("font_color", LabTheme.VIOLET)
	tools.H.add_theme_color_override("font_color", LabTheme.CYAN)
	tools.C.tooltip_text = "Adaugă carbon"
	tools.H.tooltip_text = "Adaugă hidrogen"
	message = _label("Atinge planșa pentru C sau alege H pentru hidrogen.", 13, LabTheme.MUTED)
	message.custom_minimum_size.y = 38
	add_child(message)
	verify_button = _button("Verifică structura")
	LabTheme.accent(verify_button)
	verify_button.pressed.connect(verify)
	add_child(verify_button)
	result_label = _label("", 16)
	result_label.hide()
	add_child(result_label)
	inventory = _label("", 13, LabTheme.VIOLET)
	add_child(inventory)
	rewards_label = _label("Provocări rezolvate: 0/3", 13, LabTheme.VIOLET)
	add_child(rewards_label)
	var actions := HBoxContainer.new()
	add_child(actions)
	undo_button = _button("Anulează")
	undo_button.pressed.connect(graph.undo)
	actions.add_child(undo_button)
	redo_button = _button("Refă")
	redo_button.pressed.connect(graph.redo)
	actions.add_child(redo_button)
	clear_button = _button("Golește")
	clear_button.pressed.connect(graph.clear)
	actions.add_child(clear_button)
	var help := _button("Indiciu și comenzi")
	help.toggle_mode = true
	add_child(help)
	challenge_hint = _label("", 14, LabTheme.MUTED)
	challenge_hint.hide()
	add_child(challenge_hint)
	help.toggled.connect(func(open: bool):
		challenge_hint.visible = open
		if open:
			_reveal(challenge_hint)
	)
	_select_challenge(0)
	graph.changed.connect(_refresh)
	_refresh()
	apply_text_size(large_text)

func _add_tool_row(group: ButtonGroup, entries: Array) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	for entry in entries:
		var button := _button(entry[1], 13, 5)
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(_choose_tool.bind(entry[0]))
		tools[entry[0]] = button
		row.add_child(button)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	labels[label] = font_size
	return label

func _button(value: String, font_size: int = 14, side_padding: float = 10) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var style: StyleBoxFlat = get_theme_stylebox(state, "Button").duplicate()
		style.content_margin_left = side_padding
		style.content_margin_right = side_padding
		style.content_margin_top = 6
		style.content_margin_bottom = 6
		button.add_theme_stylebox_override(state, style)
	labels[button] = font_size
	return button

func apply_text_size(enabled: bool) -> void:
	large_text = enabled
	canvas.large_text = enabled
	canvas.queue_redraw()
	for label: Control in labels:
		label.add_theme_font_size_override("font_size", int(labels[label]) + (3 if enabled else 0))

func _choose_tool(value: String) -> void:
	canvas.set_tool(value)
	var instructions := {"C": "Adaugă carbon. Selectează întâi un atom ca să le legi direct.", "H": "Adaugă hidrogen. Selectează întâi un atom ca să le legi direct.", "move": "Trage un atom într-o poziție nouă.", "erase": "Atinge un atom sau mijlocul unei legături pentru ștergere."}
	_feedback(instructions.get(value, "Atinge doi atomi sau mijlocul unei legături existente."))

func _feedback(value: String) -> void:
	message.text = value

func _refresh() -> void:
	if is_instance_valid(result_label):
		result_label.hide()
	var carbon := 0
	var hydrogen := 0
	for atom in graph.atoms.values():
		if atom.element == "C":
			carbon += 1
		else:
			hydrogen += 1
	var bond_count: int = graph.bonds.size()
	inventory.text = "%d C   /   %d H   /   %d %s" % [carbon, hydrogen, bond_count, "legătură" if bond_count == 1 else "legături"]
	undo_button.disabled = graph.history.is_empty()
	redo_button.disabled = graph.redo_history.is_empty()
	clear_button.disabled = graph.atoms.is_empty()
	if not graph.last_message.is_empty():
		message.text = graph.last_message

func _select_challenge(index: int) -> void:
	result_label.hide()
	var hint: String = "" if index == 0 else Validator.TARGETS[index - 1].hint + "\n\n"
	challenge_hint.text = hint + "Cu + C sau + H poți selecta un atom și adăuga vecini legați de el. Trage un atom pentru a-l muta. Punctele colorate arată valența folosită: 4 la carbon, 1 la hidrogen. Planșa este o schemă 2D."

func verify() -> void:
	var result: Dictionary = Validator.evaluate(graph)
	var index := challenge_picker.selected - 1
	var success: bool = result.valid
	result_label.text = result.message
	if index >= 0 and result.valid:
		success = Validator.matches(result, index)
		if success:
			var first_time := not solved.has(index)
			solved[index] = true
			result_label.text = ("★ Provocare rezolvată! " if first_time else "Corect din nou! ") + result.message
		else:
			result_label.text = result.message + "\nProvocarea cere %s (%s)." % [Validator.TARGETS[index].name, Validator.TARGETS[index].formula]
	result_label.add_theme_color_override("font_color", Color("52e2db") if success else Color("ffcf91"))
	result_label.show()
	rewards_label.text = "Provocări rezolvate: %d/%d" % [solved.size(), Validator.TARGETS.size()]
	_reveal(result_label)

func _reveal(control: Control) -> void:
	var ancestor := get_parent()
	while ancestor != null and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor is ScrollContainer:
		ancestor.ensure_control_visible.call_deferred(control)

func fit_board(viewport_height: float) -> void:
	canvas.custom_minimum_size.y = clampf(viewport_height * 0.39, 230, 380)
