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
var sandbox = Graph.new()
var graph = sandbox
var mission_boards: Dictionary = {}
var mission_starts: Dictionary = {}
var board_views: Dictionary = {}
var available_height := 850.0
var active_mission := -1
var mission_panel: PanelContainer
var mission_title: Label
var mission_progress: Label
var sandbox_tab: Button
var missions_tab: Button
var zoom_label: Label
var zoom_in: Button
var zoom_out: Button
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
	add_child(header)

	var mode_group := ButtonGroup.new()
	sandbox_tab = _button("Atelier liber", 14, 8)
	missions_tab = _button("Misiuni", 14, 8)
	for tab in [sandbox_tab, missions_tab]:
		tab.toggle_mode = true
		tab.button_group = mode_group
		header.add_child(tab)
	sandbox_tab.button_pressed = true
	sandbox_tab.pressed.connect(show_sandbox)
	missions_tab.pressed.connect(show_missions)

	mission_panel = PanelContainer.new()
	var panel_style := LabTheme.panel(Color("261c3b"), Color("695391"), 18)
	panel_style.set_content_margin_all(10)
	mission_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(mission_panel)
	var brief := VBoxContainer.new()
	brief.add_theme_constant_override("separation", 5)
	mission_panel.add_child(brief)
	challenge_picker = OptionButton.new()
	challenge_picker.custom_minimum_size.y = 44
	labels[challenge_picker] = 14
	for target in Validator.TARGETS:
		challenge_picker.add_item(target.name + " · " + target.formula)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style: StyleBoxFlat = get_theme_stylebox(state, "Button").duplicate()
		style.content_margin_top = 5
		style.content_margin_bottom = 5
		challenge_picker.add_theme_stylebox_override(state, style)
	challenge_picker.item_selected.connect(_open_mission)
	brief.add_child(challenge_picker)
	mission_title = _label("", 13, LabTheme.INK)
	brief.add_child(mission_title)
	mission_progress = _label("", 13, LabTheme.CYAN)
	brief.add_child(mission_progress)
	mission_panel.hide()

	canvas = Canvas.new()
	canvas.graph = graph
	canvas.feedback.connect(_feedback)
	var group := ButtonGroup.new()
	_build_view_controls(group)
	add_child(canvas)
	_add_tool_row(group, [["C", "C"], ["H", "H"], ["O", "O"], ["N", "N"], ["Cl", "Cl"]])
	_add_tool_row(group, [["1", "Simplă"], ["2", "Dublă"], ["3", "Triplă"], ["erase", "Șterge"]])
	tools.C.button_pressed = true
	for element in Graph.VALENCE:
		var color: Color = Canvas.ELEMENT_COLORS[element]
		tools[element].add_theme_color_override("font_color", color)
		tools[element].add_theme_color_override("font_pressed_color", color)
		tools[element].tooltip_text = "Adaugă %s · valență %d" % [Graph.ELEMENT_NAMES[element], Graph.VALENCE[element]]
	message = _label("Alege un element și atinge planșa.", 13, LabTheme.MUTED)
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
	rewards_label = _label("Misiuni rezolvate: 0/3", 13, LabTheme.VIOLET)
	add_child(rewards_label)
	rewards_label.hide()
	var actions := HBoxContainer.new()
	add_child(actions)
	undo_button = _button("Anulează")
	undo_button.pressed.connect(func(): graph.undo())
	actions.add_child(undo_button)
	redo_button = _button("Refă")
	redo_button.pressed.connect(func(): graph.redo())
	actions.add_child(redo_button)
	clear_button = _button("Golește")
	clear_button.pressed.connect(_clear_board)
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
	graph.changed.connect(_refresh)
	show_sandbox()
	apply_text_size(large_text)

func _build_view_controls(group: ButtonGroup) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	add_child(row)
	var pan := _button("Planșă", 13, 5)
	pan.tooltip_text = "Deplasează planșa prin tragere"
	pan.toggle_mode = true
	pan.button_group = group
	pan.pressed.connect(_choose_tool.bind("pan"))
	tools.pan = pan
	row.add_child(pan)
	zoom_out = _button("−", 18, 6)
	zoom_out.size_flags_horizontal = Control.SIZE_FILL
	zoom_out.custom_minimum_size.x = 46
	zoom_out.tooltip_text = "Micșorează și vezi mai mult spațiu"
	zoom_out.pressed.connect(func(): canvas.zoom_at(1.0 / 1.25, canvas.size * 0.5))
	row.add_child(zoom_out)
	zoom_label = _label("100%", 12, LabTheme.MUTED)
	zoom_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zoom_label.custom_minimum_size.x = 42
	row.add_child(zoom_label)
	zoom_in = _button("+", 18, 6)
	zoom_in.size_flags_horizontal = Control.SIZE_FILL
	zoom_in.custom_minimum_size.x = 46
	zoom_in.tooltip_text = "Mărește pentru detalii"
	zoom_in.pressed.connect(func(): canvas.zoom_at(1.25, canvas.size * 0.5))
	row.add_child(zoom_in)
	var frame := _button("Centru", 13, 5)
	frame.tooltip_text = "Centrează zona cu atomi"
	frame.pressed.connect(canvas.frame_atoms)
	row.add_child(frame)
	canvas.view_changed.connect(_update_zoom)

func _update_zoom() -> void:
	zoom_label.text = "%d%%" % roundi(canvas.zoom * 100)
	zoom_in.disabled = canvas.zoom >= Canvas.MAX_ZOOM
	zoom_out.disabled = canvas.zoom <= Canvas.MIN_ZOOM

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
	if Graph.VALENCE.has(value):
		_feedback("%s · valență %d. Atinge planșa sau selectează un atom de care să te legi." % [Graph.ELEMENT_NAMES[value].capitalize(), Graph.VALENCE[value]])
		return
	var instructions := {"pan": "Trage planșa ca să ajungi în altă zonă. Folosește − pentru mai mult spațiu.", "erase": "Atinge un atom sau mijlocul unei legături pentru ștergere."}
	_feedback(instructions.get(value, "Atinge doi atomi sau mijlocul unei legături existente."))

func _feedback(value: String) -> void:
	message.text = value

func _refresh() -> void:
	if is_instance_valid(result_label):
		result_label.hide()
	var counts: Dictionary = graph.composition()
	var bond_count: int = graph.bonds.size()
	var composition := Validator.format_formula(counts)
	inventory.text = "%s · %d atomi · %d %s" % [composition if not composition.is_empty() else "Planșă goală", graph.atoms.size(), bond_count, "legătură" if bond_count == 1 else "legături"]
	undo_button.disabled = graph.history.is_empty()
	redo_button.disabled = graph.redo_history.is_empty()
	clear_button.disabled = graph.atoms.is_empty() and active_mission < 0
	if active_mission >= 0:
		_update_mission_progress(counts)
	if not graph.last_message.is_empty():
		message.text = graph.last_message

func show_sandbox() -> void:
	_switch_board(sandbox, -1)

func show_missions() -> void:
	_open_mission(maxi(0, challenge_picker.selected))

func _open_mission(index: int) -> void:
	if not mission_boards.has(index):
		var board := Graph.new()
		var target := Validator.TARGETS[index]
		if target.carbon == 1:
			board.add_atom("C", Vector2(0.5, 0.5))
		else:
			board.add_atom("C", Vector2(0.28, 0.5))
			board.add_atom("C", Vector2(0.72, 0.5))
			board.set_bond(0, 1, target.bond_order - 1)
		board.history.clear()
		board.last_message = target.hint
		mission_boards[index] = board
		mission_starts[index] = board.snapshot()
	challenge_picker.select(index)
	_switch_board(mission_boards[index], index)

func _switch_board(board: RefCounted, index: int) -> void:
	if graph != board:
		board_views[active_mission] = Vector3(canvas.center_world.x, canvas.center_world.y, canvas.zoom)
		graph.changed.disconnect(_refresh)
		graph = board
		graph.changed.connect(_refresh)
		canvas.bind_graph(board)
		if board_views.has(index):
			var view: Vector3 = board_views[index]
			canvas.set_view(Vector2(view.x, view.y), view.z)
	active_mission = index
	var in_mission := index >= 0
	mission_panel.visible = in_mission
	rewards_label.visible = in_mission
	sandbox_tab.set_pressed_no_signal(not in_mission)
	missions_tab.set_pressed_no_signal(in_mission)
	clear_button.text = "Reîncepe" if in_mission else "Golește"
	verify_button.text = "Verifică misiunea" if in_mission else "Verifică structura"
	var help := "Trage un atom pentru a-l muta. Selectează-l și adaugă vecini. Alege Planșă pentru panoramare. Cu − vezi mai mult spațiu, iar Centru readuce zona de lucru în cadru."
	if in_mission:
		var target := Validator.TARGETS[index]
		mission_title.text = "%s · %s" % [target.structure, target.goal]
		help = target.hint + "\n\n" + help
	challenge_hint.text = help
	_feedback("Alege un element și atinge planșa.")
	_refresh()
	_update_zoom()
	fit_board(available_height)

func _update_mission_progress(counts: Dictionary) -> void:
	var target := Validator.TARGETS[active_mission]
	var status := "C %d/%d   ·   H %d/%d" % [counts.get("C", 0), target.carbon, counts.get("H", 0), target.hydrogen]
	if target.bond_order > 0:
		var expected := "C=C" if target.bond_order == 2 else "C≡C"
		var order := 0
		for bond in graph.bonds:
			if graph.atoms[bond.a].element == "C" and graph.atoms[bond.b].element == "C" and bond.order == target.bond_order:
				order += 1
		status += "   ·   %s %d/1" % [expected, order]
	mission_progress.text = ("★ Rezolvată   ·   " if solved.has(active_mission) else "") + status

func _clear_board() -> void:
	if active_mission >= 0:
		graph.restart_from(mission_starts[active_mission])
		canvas.reset_view()
	else:
		graph.clear()

func verify() -> void:
	var result: Dictionary = Validator.evaluate(graph)
	var index := active_mission
	var success: bool = result.valid
	result_label.text = result.message
	if index >= 0 and result.valid:
		success = Validator.matches(result, index)
		if success:
			var first_time := not solved.has(index)
			solved[index] = true
			_update_mission_progress(graph.composition())
			result_label.text = ("★ Provocare rezolvată! " if first_time else "Corect din nou! ") + result.message
		else:
			result_label.text = result.message + "\nProvocarea cere %s (%s)." % [Validator.TARGETS[index].name, Validator.TARGETS[index].formula]
	result_label.add_theme_color_override("font_color", Color("52e2db") if success else Color("ffcf91"))
	result_label.show()
	rewards_label.text = "Misiuni rezolvate: %d/%d" % [solved.size(), Validator.TARGETS.size()]
	_reveal(result_label)

func _reveal(control: Control) -> void:
	var ancestor := get_parent()
	while ancestor != null and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor is ScrollContainer:
		ancestor.ensure_control_visible.call_deferred(control)

func fit_board(viewport_height: float) -> void:
	available_height = viewport_height
	if active_mission < 0:
		canvas.custom_minimum_size.y = clampf(viewport_height * 0.46, 235, 460)
	else:
		canvas.custom_minimum_size.y = clampf(viewport_height * 0.34, 190, 395)
