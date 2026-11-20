extends VBoxContainer
signal back_requested
const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
const Canvas = preload("res://modules/molecule_builder/molecule_canvas.gd")
const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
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
var clear_button: Button
var tools: Dictionary = {}
var large_text := false
var labels: Dictionary = {}

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	add_child(_label("CONSTRUCTOR / EXPLORARE LIBERĂ", 12))
	add_child(_label("Din atomi, idei.", 28))
	challenge_picker = OptionButton.new()
	challenge_picker.custom_minimum_size.y = 52
	labels[challenge_picker] = 14
	challenge_picker.add_item("Explorare liberă")
	for target in Validator.TARGETS:
		challenge_picker.add_item("Construiește: " + target.name + " · " + target.formula)
	challenge_picker.item_selected.connect(_select_challenge)
	add_child(challenge_picker)
	challenge_hint = _label("Explorează sau alege o provocare. Verifică structura când ești gata.", 14)
	add_child(challenge_hint)
	add_child(_label("Alege C sau H și atinge planșa. Pentru o legătură, alege ordinul și atinge doi atomi. Mută prin tragere.", 15))
	var toolbar := GridContainer.new()
	toolbar.columns = 3
	toolbar.add_theme_constant_override("h_separation", 6)
	toolbar.add_theme_constant_override("v_separation", 6)
	add_child(toolbar)
	var group := ButtonGroup.new()
	for entry in [["C", "+ C"], ["H", "+ H"], ["move", "Mută"], ["1", "Simplă"], ["2", "Dublă"], ["3", "Triplă"]]:
		var button := _button(entry[1])
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(_choose_tool.bind(entry[0]))
		tools[entry[0]] = button
		toolbar.add_child(button)
	tools.C.button_pressed = true
	canvas = Canvas.new()
	canvas.graph = graph
	canvas.feedback.connect(_feedback)
	add_child(canvas)
	inventory = _label("", 16)
	add_child(inventory)
	verify_button = _button("Verifică structura")
	verify_button.pressed.connect(verify)
	add_child(verify_button)
	result_label = _label("", 16)
	result_label.hide()
	add_child(result_label)
	rewards_label = _label("Provocări rezolvate: 0/3 · în această sesiune", 13)
	add_child(rewards_label)
	message = _label("Începe cu un atom de carbon pe planșă.", 15)
	message.custom_minimum_size.y = 48
	add_child(message)
	var actions := GridContainer.new()
	actions.columns = 3
	add_child(actions)
	var erase := _button("Șterge")
	erase.toggle_mode = true
	erase.button_group = group
	erase.pressed.connect(_choose_tool.bind("erase"))
	tools.erase = erase
	actions.add_child(erase)
	undo_button = _button("Anulează")
	undo_button.pressed.connect(graph.undo)
	actions.add_child(undo_button)
	clear_button = _button("Golește")
	clear_button.pressed.connect(graph.clear)
	actions.add_child(clear_button)
	add_child(_label("C = carbon, H = hidrogen. Schemă 2D, nu geometrie reală. C: valența 4; H: valența 1. Numerele indică valența folosită, nu sarcina electrică. Planșa se păstrează la revenirea în meniu, până închizi jocul.", 13))
	var back := _button("Înapoi la meniu")
	back.pressed.connect(func(): back_requested.emit())
	add_child(back)
	graph.changed.connect(_refresh)
	_refresh()
	apply_text_size(large_text)

func _label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	labels[label] = font_size
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 52
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for state in ["normal", "hover", "pressed", "focus"]:
		var style: StyleBoxFlat = get_theme_stylebox(state, "Button").duplicate()
		style.content_margin_left = 10
		style.content_margin_right = 10
		button.add_theme_stylebox_override(state, style)
	labels[button] = 14
	return button

func apply_text_size(enabled: bool) -> void:
	large_text = enabled
	for label: Control in labels:
		label.add_theme_font_size_override("font_size", int(labels[label]) + (3 if enabled else 0))

func _choose_tool(value: String) -> void:
	canvas.set_tool(value)
	var instructions := {"C": "Atinge un spațiu liber pentru carbon.", "H": "Atinge un spațiu liber pentru hidrogen.", "move": "Trage un atom într-o poziție nouă.", "erase": "Atinge un atom sau mijlocul unei legături pentru ștergere."}
	_feedback(instructions.get(value, "Atinge pe rând cei doi atomi. Legătura existentă își va schimba ordinul."))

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
	inventory.text = "Pe planșă: %d C · %d H · %d legături" % [carbon, hydrogen, graph.bonds.size()]
	undo_button.disabled = graph.history.is_empty()
	clear_button.disabled = graph.atoms.is_empty()
	if not graph.last_message.is_empty():
		message.text = graph.last_message

func _select_challenge(index: int) -> void:
	result_label.hide()
	if index == 0:
		challenge_hint.text = "Explorare liberă: construiește și verifică o hidrocarbură aciclică."
	else:
		challenge_hint.text = Validator.TARGETS[index - 1].hint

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
	rewards_label.text = "Provocări rezolvate: %d/3 · în această sesiune" % solved.size()
	# Reveal feedback below the board on shorter screens.
	var ancestor := get_parent()
	while ancestor != null and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor is ScrollContainer:
		ancestor.ensure_control_visible.call_deferred(result_label)
