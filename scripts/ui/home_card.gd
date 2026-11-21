extends Button
## Native button input and focus with a layout for the icon, title and detail.

const Glyph = preload("res://scripts/ui/lab_glyph.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")

var heading := ""
var detail := ""
var glyph: int
var tall := false
var featured := false
var motion := true
var headline: Label
var subtitle: Label
var symbol: Glyph
var padding: MarginContainer
var feedback_tween: Tween

func _ready() -> void:
	theme_type_variation = &"LeadCard" if featured else &"HomeCard"
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var layout: BoxContainer = VBoxContainer.new() if tall else HBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation", 8 if tall else 12)
	padding = MarginContainer.new()
	padding.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padding.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		padding.add_theme_constant_override("margin_" + edge, 12)
	add_child(padding)
	padding.add_child(layout)
	var arrow := _label("→", 17, LabTheme.VIOLET)
	arrow.autowrap_mode = TextServer.AUTOWRAP_OFF
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	symbol = Glyph.new()
	symbol.glyph = glyph
	symbol.highlighted = glyph == Glyph.Glyph.SEARCH or glyph == Glyph.Glyph.TIMER
	symbol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if tall:
		var top := HBoxContainer.new()
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layout.add_child(top)
		top.add_child(symbol)
		var space := Control.new()
		space.mouse_filter = Control.MOUSE_FILTER_IGNORE
		space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(space)
		top.add_child(arrow)
	else:
		layout.add_child(symbol)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 3)
	layout.add_child(words)
	headline = _label(heading, 17)
	subtitle = _label(detail, 13, LabTheme.MUTED)
	words.add_child(headline)
	words.add_child(subtitle)
	if not tall:
		layout.add_child(arrow)
	refresh_copy()
	padding.minimum_size_changed.connect(_fit)
	_fit()
	button_down.connect(_scale_icon.bind(0.89))
	button_up.connect(_scale_icon.bind(1.0))
	mouse_entered.connect(_scale_icon.bind(1.07))
	mouse_exited.connect(_scale_icon.bind(1.0))

func refresh_copy() -> void:
	headline.text = heading
	subtitle.text = detail
	accessibility_name = Words.say(heading)
	accessibility_description = Words.say(detail)

func apply_text_size(enlarged: bool) -> void:
	headline.add_theme_font_size_override("font_size", 20 if enlarged else 17)
	subtitle.add_theme_font_size_override("font_size", 16 if enlarged else 13)

func set_motion(enabled: bool) -> void:
	motion = enabled
	if not enabled:
		_scale_icon(1.0)

func _fit() -> void:
	custom_minimum_size.y = maxf(122.0 if tall else 72.0, padding.get_combined_minimum_size().y)

func _scale_icon(value: float) -> void:
	if feedback_tween:
		feedback_tween.kill()
	if not motion or not is_visible_in_tree():
		symbol.scale = Vector2.ONE
		return
	feedback_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	feedback_tween.tween_property(symbol, "scale", Vector2.ONE * value, 0.15)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	LabTheme.label_color(label, color)
	return label
