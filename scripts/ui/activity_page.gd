extends VBoxContainer
## Shared controls for the dossier and hydrogenation pages.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")

var _fonts: Dictionary[Control, int] = {}

func apply_text_size(enabled: bool) -> void:
	for control in _fonts:
		control.add_theme_font_size_override("font_size", _fonts[control] + (3 if enabled else 0))

func _panel(parent: Control) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MissionPanel"
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	return column

func _label(parent: Control, value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LabTheme.label_color(label, color)
	_fonts[label] = font_size
	parent.add_child(label)
	return label

func _button(parent: Control, value: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 48
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(callback)
	_fonts[button] = 15
	if primary:
		LabTheme.accent(button)
	parent.add_child(button)
	return button

func _back_button(callback: Callable) -> Button:
	var back := _button(self, "←", callback)
	back.tooltip_text = "Înapoi"
	back.accessibility_name = "Înapoi"
	back.theme_type_variation = &"CompactButton"
	back.autowrap_mode = TextServer.AUTOWRAP_OFF
	back.custom_minimum_size.x = 52
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return back

func _reveal(control: Control) -> void:
	var ancestor := get_parent()
	while ancestor != null and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor is ScrollContainer:
		ancestor.ensure_control_visible.call_deferred(control)
