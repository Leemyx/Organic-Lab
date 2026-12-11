extends Control

const LabBackdrop = preload("res://scripts/ui/lab_backdrop.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")

signal dismissed

func play(palette: Dictionary, reduced_motion: bool) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var background := ColorRect.new()
	background.color = palette.background
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(background)
	var ambient := LabBackdrop.new()
	ambient.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	ambient.set_motion(not reduced_motion)
	add_child(ambient)
	ambient.apply_palette(palette)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 3)
	center.add_child(column)
	var art := LabBackdrop.new()
	art.hero = true
	art.open_scene = true
	art.custom_minimum_size = Vector2(260, 190)
	art.set_home_animation("methane")
	art.set_motion(not reduced_motion)
	art.assembly = 1.0 if reduced_motion else 0.0
	column.add_child(art)
	art.apply_palette(palette)
	var title := Label.new()
	title.text = "Organic Lab"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	column.add_child(title)
	var formula := Label.new()
	formula.text = "CH₄"
	formula.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	formula.add_theme_font_size_override("font_size", 19)
	LabTheme.label_color(formula, LabTheme.CYAN)
	column.add_child(formula)
	var tween := create_tween()
	if reduced_motion:
		tween.tween_interval(0.22)
	else:
		tween.tween_property(art, "assembly", 1.0, 0.77).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.tween_callback(close)

func close() -> void:
	if is_queued_for_deletion():
		return
	hide()
	dismissed.emit()
	queue_free()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		accept_event()
		close()
