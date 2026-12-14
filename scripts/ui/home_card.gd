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
var activity_index := -1
var accent: Color
var preview: Control
var score: Label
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
	if tall:
		preview = preload("res://scripts/ui/organic_preview.gd").new()
		preview.kind = activity_index
		preview.accent = accent
		preview.custom_minimum_size.y = 124
		preview.size_flags_vertical = SIZE_FILL
		preview.mouse_filter = MOUSE_FILTER_IGNORE
		layout.add_child(preview)
		for edge in ["left","right","top","bottom"]:
			padding.add_theme_constant_override("margin_"+edge,9)
	else:
		symbol = Glyph.new()
		symbol.glyph = glyph
		symbol.highlighted = glyph == Glyph.Glyph.SEARCH or glyph == Glyph.Glyph.TIMER
		symbol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		layout.add_child(symbol)
	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 3)
	layout.add_child(words)
	headline = _label(heading, 17)
	subtitle = _label(detail, 15, LabTheme.MUTED)
	words.add_child(headline)
	words.add_child(subtitle)
	if tall:
		words.size_flags_vertical = SIZE_EXPAND_FILL
		subtitle.size_flags_vertical = SIZE_EXPAND_FILL
		subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		score = _label("",14)
		words.add_child(score)
		for item in [headline,subtitle,score]:
			item.mouse_filter = MOUSE_FILTER_IGNORE
			item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mouse_entered.connect(func(): preview.animate(motion))
		button_down.connect(func(): preview.animate(motion))
		preview.resized.connect(func(): preview.pivot_offset = preview.size/2)
	if not tall:
		layout.add_child(_label("",17,LabTheme.VIOLET))
	refresh_copy()
	padding.minimum_size_changed.connect(_fit)
	_fit()
	button_down.connect(_scale_icon.bind(0.89))
	button_up.connect(_scale_icon.bind(1.0))
	mouse_entered.connect(_scale_icon.bind(1.07))
	mouse_exited.connect(_scale_icon.bind(1.0))

func set_score(values: Array):
	score.text = Words.say("Niveluri %d/10") % values[0] + "   ★ %d/%d" % [values[1],values[2]]
	refresh_copy()

func refresh_copy() -> void:
	headline.text = heading
	subtitle.text = detail
	accessibility_name = Words.say(heading)
	accessibility_description = Words.say(detail)
	if tall:
		accessibility_description += " " + score.text
		preview.queue_redraw()

func apply_text_size(enlarged: bool) -> void:
	if tall: score.add_theme_font_size_override("font_size",16 if enlarged else 14)
	headline.add_theme_font_size_override("font_size", 20 if enlarged else 17)
	subtitle.add_theme_font_size_override("font_size", 18 if enlarged else 15)

func set_motion(enabled: bool) -> void:
	motion = enabled
	if tall and not enabled: preview.animate(false)
	if not enabled:
		_scale_icon(1.0)

func _fit() -> void:
	custom_minimum_size.y = maxf(150.0 if tall else 92.0, padding.get_combined_minimum_size().y)

func _scale_icon(value: float) -> void:
	var target: Control = preview if tall else symbol
	if feedback_tween:
		feedback_tween.kill()
	if not motion or not is_visible_in_tree():
		target.scale = Vector2.ONE
		return
	feedback_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	feedback_tween.tween_property(target, "scale", Vector2.ONE * (lerpf(1,value,0.38) if tall else value), 0.15)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	LabTheme.label_color(label, color)
	return label

