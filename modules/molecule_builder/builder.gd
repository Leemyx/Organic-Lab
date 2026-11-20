extends VBoxContainer
signal back_requested
const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
const Canvas = preload("res://modules/molecule_builder/molecule_canvas.gd")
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
	add_child(_label("Alege C sau H și atinge planșa. Pentru o legătură, alege ordinul și atinge doi atomi. Mută prin tragere.", 15))
	var toolbar := GridContainer.new()
	toolbar.columns = 3
	toolbar.add_theme_constant_override("h_separation", 6)
	toolbar.add_theme_constant_override("v_separation", 6)
	add_child(toolbar)
	var group := ButtonGroup.new()
	for entry in [["C", "+ Carbon"], ["H", "+ Hidrogen"], ["move", "Mută"], ["1", "Simplă"], ["2", "Dublă"], ["3", "Triplă"]]:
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
	add_child(_label("Model 2D pentru C/H neutru. C: valența 4; H: valența 1. Numerele indică valența folosită, nu sarcina electrică. Planșa se păstrează la revenirea în meniu, până închizi jocul.", 13))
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
