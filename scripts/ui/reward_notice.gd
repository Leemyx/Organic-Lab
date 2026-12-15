extends VBoxContainer

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")

const FX=preload("res://scripts/ui/motion.gd")
var panel: PanelContainer
var label: Label
var animation: Tween
var motion := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(space)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.theme_type_variation = &"MissionPanel"
	center.add_child(panel)
	label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	LabTheme.label_color(label, LabTheme.CYAN)
	panel.add_child(label)
	panel.hide()

func show_award(earned_xp: int, new_level: int) -> void:
	dismiss()
	label.text = Words.say("Nivel %d · +%d XP") % [new_level, earned_xp] if new_level > 0 else "+%d XP" % earned_xp
	panel.modulate.a = 0.0 if motion else 1.0
	panel.show()
	animation = create_tween()
	if motion:
		animation.tween_property(panel, "modulate:a", 1.0, FX.HOVER)
		animation.parallel().tween_method(func(value):
			label.text=Words.say("Nivel %d · +%d XP")%[new_level,roundi(value)] if new_level>0 else "+%d XP"%roundi(value)
		,0.0,float(earned_xp),FX.REVEAL)
	animation.tween_interval(2.4)
	if motion:
		animation.tween_property(panel, "modulate:a", 0.0, 0.22)
	animation.tween_callback(panel.hide)

func dismiss() -> void:
	if animation and animation.is_running():
		animation.kill()
	panel.hide()

func apply_text_size(enabled: bool) -> void:
	label.add_theme_font_size_override("font_size", 18 if enabled else 15)
