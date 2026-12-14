extends VBoxContainer
signal back_requested
signal mission_completed(activity: String)
signal answer_checked(correct: bool)
signal board_changed(id: String, state: Dictionary)
signal board_opened(id: String)
const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
const Canvas = preload("res://modules/molecule_builder/molecule_canvas.gd")
const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")
var challenge_picker: OptionButton
var challenge_hint: Label
var result_label: Label
var rewards_label: Label
var solved: Dictionary = {}
var verify_button: Button
var sandbox = Graph.new()
var graph = sandbox
var saved_boards: Dictionary = {}
var mission_boards: Dictionary = {}
var mission_starts: Dictionary = {}
var board_views: Dictionary = {}
var available_height := 850.0
var active_mission := -1
var rank:=0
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
var delete_selected: Button
var tools: Dictionary = {}
var large_text := false
var labels: Dictionary = {}
var motion := true
var result_tween: Tween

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
	sandbox_tab = _button("Atelier liber", 14)
	missions_tab = _button("Misiuni", 14)
	for tab in [sandbox_tab, missions_tab]:
		tab.toggle_mode = true
		tab.button_group = mode_group
		header.add_child(tab)
	sandbox_tab.button_pressed = true
	sandbox_tab.pressed.connect(show_sandbox)
	missions_tab.pressed.connect(show_missions)

	mission_panel = PanelContainer.new()
	mission_panel.theme_type_variation = &"MissionPanel"
	add_child(mission_panel)
	var brief := VBoxContainer.new()
	brief.add_theme_constant_override("separation", 5)
	mission_panel.add_child(brief)
	challenge_picker = OptionButton.new()
	challenge_picker.custom_minimum_size.y = 44
	labels[challenge_picker] = 14
	_refresh_mission_choices()
	challenge_picker.item_selected.connect(_open_mission)
	brief.add_child(challenge_picker)
	mission_title = _label("", 13, LabTheme.INK)
	brief.add_child(mission_title)
	mission_progress = _label("", 13, LabTheme.CYAN)
	brief.add_child(mission_progress)
	mission_panel.hide()

	canvas = Canvas.new()
	sandbox.load_snapshot(saved_boards.get("sandbox"))
	canvas.graph = graph
	canvas.feedback.connect(_feedback)
	var group := ButtonGroup.new()
	_build_view_controls(group)
	add_child(canvas)
	delete_selected = _button("Șterge atomul selectat")
	delete_selected.tooltip_text = "Selectează un atom de pe planșă pentru a-l șterge."
	delete_selected.disabled = true
	delete_selected.pressed.connect(func(): graph.remove_atom(canvas.selected))
	canvas.selection_changed.connect(func(id: int): delete_selected.disabled = id < 0)
	add_child(delete_selected)
	verify_button = _button("Verifică structura")
	LabTheme.accent(verify_button)
	verify_button.pressed.connect(verify)
	add_child(verify_button)
	result_label = _label("", 16)
	result_label.hide()
	add_child(result_label)
	_add_tool_row(group, [["C", "C"], ["H", "H"], ["O", "O"], ["N", "N"], ["Cl", "Cl"]])
	_add_tool_row(group, [["1", "Simplă"], ["2", "Dublă"], ["3", "Triplă"], ["erase", "Gumă"]])
	tools.erase.tooltip_text = "Atinge un atom sau mijlocul unei legături pentru ștergere."
	tools["1"].tooltip_text = "Legătură simplă"
	tools["2"].tooltip_text = "Legătură dublă"
	tools["3"].tooltip_text = "Legătură triplă"
	tools.C.button_pressed = true
	for element in Graph.VALENCE:
		var color: Color = Canvas.ELEMENT_COLORS[element]
		tools[element].add_theme_color_override("font_color", color)
		tools[element].add_theme_color_override("font_pressed_color", color)
	_refresh_element_tooltips()
	message = _label("Alege un element și atinge planșa.", 13, LabTheme.MUTED)
	message.custom_minimum_size.y = 38
	add_child(message)
	inventory = _label("", 13, LabTheme.VIOLET)
	add_child(inventory)
	rewards_label = _label("", 13, LabTheme.VIOLET)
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
	graph.changed.connect(_on_graph_changed)
	show_sandbox()
	apply_text_size(large_text)

func _build_view_controls(group: ButtonGroup) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	add_child(row)
	var pan := _button("Planșă", 13)
	pan.tooltip_text = "Deplasează planșa prin tragere"
	pan.toggle_mode = true
	pan.button_group = group
	pan.pressed.connect(_choose_tool.bind("pan"))
	tools.pan = pan
	row.add_child(pan)
	zoom_out = _button("−", 18)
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
	zoom_in = _button("+", 18)
	zoom_in.size_flags_horizontal = Control.SIZE_FILL
	zoom_in.custom_minimum_size.x = 46
	zoom_in.tooltip_text = "Mărește pentru detalii"
	zoom_in.pressed.connect(func(): canvas.zoom_at(1.25, canvas.size * 0.5))
	row.add_child(zoom_in)
	var frame := _button("Centru", 13)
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
		var button := _button(entry[1], 13)
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(_choose_tool.bind(entry[0]))
		tools[entry[0]] = button
		row.add_child(button)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LabTheme.label_color(label, color)
	labels[label] = font_size
	return label

func _button(value: String, font_size: int = 14) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.theme_type_variation = &"CompactButton"
	labels[button] = font_size
	return button

func apply_palette(palette: Dictionary) -> void:
	canvas.apply_palette(palette)
	for element in Graph.VALENCE:
		var color: Color = Canvas.ELEMENT_COLORS[element]
		if palette.get("light", false):
			color = color.darkened(0.6)
		tools[element].add_theme_color_override("font_color", color)
		tools[element].add_theme_color_override("font_pressed_color", color)

func set_motion(enabled: bool) -> void:
	motion = enabled
	canvas.set_motion(enabled)
	if not enabled:
		_stop_result_animation()

func refresh_language() -> void:
	_refresh_mission_choices()
	_refresh_element_tooltips()
	_update_board_text()
	_refresh()
	canvas.queue_redraw()

func _refresh_mission_choices() -> void:
	var selected := challenge_picker.selected
	challenge_picker.clear()
	for target in Validator.TARGETS:
		challenge_picker.add_item(Words.say(target.name) + " · " + target.formula)
	challenge_picker.select(maxi(0, selected))

func _refresh_element_tooltips() -> void:
	for element in Graph.VALENCE:
		tools[element].tooltip_text = Words.say("Adaugă %s · valență %d") % [Words.say(Graph.ELEMENT_NAMES[element]), Graph.VALENCE[element]]

func apply_text_size(enabled: bool) -> void:
	large_text = enabled
	canvas.large_text = enabled
	canvas.queue_redraw()
	for label: Control in labels:
		label.add_theme_font_size_override("font_size", int(labels[label]) + (3 if enabled else 0))

func _choose_tool(value: String) -> void:
	canvas.set_tool(value)
	if Graph.VALENCE.has(value):
		_feedback(Words.say("%s · valență %d. Atinge planșa sau selectează un atom de care să te legi.") % [Words.say(Graph.ELEMENT_NAMES[value]).capitalize(), Graph.VALENCE[value]])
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
	inventory.text = Words.say("%s · atomi: %d · legături: %d") % [composition if not composition.is_empty() else Words.say("Planșă goală"), graph.atoms.size(), bond_count]
	undo_button.disabled = graph.history.is_empty()
	redo_button.disabled = graph.redo_history.is_empty()
	clear_button.disabled = graph.atoms.is_empty() and active_mission < 0
	if active_mission >= 0:
		_update_mission_progress(counts)
	if not graph.last_message.is_empty():
		message.text = graph.last_message

func show_sandbox() -> void:
	_switch_board(sandbox, -1)

func set_rank(value:int,completed:Dictionary,drafts:Dictionary):
	if rank!=value:
		if active_mission>=0: show_sandbox()
		mission_boards.clear()
		mission_starts.clear()
		board_views.clear()
	rank=value
	solved=completed
	saved_boards=drafts

func show_missions() -> void:
	_open_mission(maxi(0, challenge_picker.selected))

func board_id() -> String:
	return "sandbox" if active_mission < 0 else Validator.TARGETS[active_mission].id

func open_board(id: String) -> void:
	for index in Validator.TARGETS.size():
		if Validator.TARGETS[index].id == id:
			_open_mission(index)
			return
	show_sandbox()

func _on_graph_changed() -> void:
	_refresh()
	board_changed.emit(board_id(), graph.snapshot())

func _open_mission(index: int) -> void:
	if not mission_boards.has(index):
		var board := Graph.new()
		var target := Validator.TARGETS[index]
		for atom in (0 if rank==2 else int(target.carbon)):
			var position := Vector2(0.5, 0.5)
			if target.get("sample", -1) == 3:
				position += Vector2.from_angle(PI * 0.25 + atom * PI * 0.5) * 0.33
			elif target.get("sample", -1) == 2 and atom == 3:
				position = Vector2(0.46, 0.24)
			elif target.carbon > 1:
				position.x = lerpf(0.17, 0.83, float(atom) / (2 if target.get("sample", -1) == 2 else target.carbon - 1))
			board.add_atom("C", position)
		for bond_index in (target.starter.size() if rank==0 else 0):
			board.set_bond(bond_index, bond_index + 1, target.starter[bond_index])
		board.history.clear()
		board.last_message = target.hint if rank==0 else ""
		mission_boards[index] = board
		mission_starts[index] = board.snapshot()
		board.load_snapshot(saved_boards.get(target.id))
	challenge_picker.select(index)
	_switch_board(mission_boards[index], index)

func _switch_board(board: RefCounted, index: int) -> void:
	if graph != board:
		board_views[active_mission] = Vector3(canvas.center_world.x, canvas.center_world.y, canvas.zoom)
		graph.changed.disconnect(_on_graph_changed)
		graph = board
		graph.changed.connect(_on_graph_changed)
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
	_update_board_text()
	_refresh()
	_update_zoom()
	fit_board(available_height)
	board_opened.emit(board_id())

func _update_board_text() -> void:
	var in_mission := active_mission >= 0
	clear_button.text = "Reîncepe" if in_mission else "Golește"
	verify_button.text = "Verifică misiunea" if in_mission else "Verifică structura"
	var help := Words.say("Trage un atom pentru a-l muta. Selectează-l și adaugă vecini. Alege Planșă pentru panoramare. Cu − vezi mai mult spațiu, iar Centru readuce zona de lucru în cadru.")
	if in_mission:
		var target := Validator.TARGETS[active_mission]
		mission_title.text = "%s · %s" % [Words.say(target.structure), Words.say(target.goal)]
		if rank>0: mission_title.text=Words.say(target.name)+" · "+target.formula
		if rank<2: help = Words.say(target.hint) + "\n\n" + help
	challenge_hint.text = help
	_update_rewards()
	_feedback("Alege un element și atinge planșa.")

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
	mission_progress.text = (Words.say("★ Rezolvată") + "   ·   " if solved.has(active_mission) else "") + status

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
			result_label.text = Words.say("★ Provocare rezolvată!" if first_time else "Corect din nou!") + " " + result.message
			mission_completed.emit(Validator.TARGETS[index].id)
		else:
			var target := Validator.TARGETS[index]
			var guidance := Words.say("Provocarea cere %s (%s).") % [Words.say(target.name), target.formula]
			if result.formula == target.formula and target.has("sample"):
				guidance = Words.say("Formula este corectă. %s") % Words.say(target.goal)
			result_label.text = result.message + "\n" + guidance
	result_label.theme_type_variation = &"AccentLabel" if success else &"WarningLabel"
	result_label.show()
	_stop_result_animation()
	if motion:
		result_label.modulate.a = 0.45
		result_tween = create_tween()
		result_tween.tween_property(result_label, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
	_update_rewards()
	answer_checked.emit(success)
	_reveal(result_label)

func _update_rewards() -> void:
	rewards_label.text = Words.say("Misiuni rezolvate: %d/%d") % [solved.size(), Validator.TARGETS.size()]

func _stop_result_animation() -> void:
	if result_tween and result_tween.is_running():
		result_tween.kill()
	result_label.modulate.a = 1.0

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
		canvas.custom_minimum_size.y = clampf(viewport_height * 0.32, 164, 395)
