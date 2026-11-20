extends Control
## Application shell: home, settings and module navigation.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Catalog = preload("res://scripts/data/module_catalog.gd")
const Preferences = preload("res://scripts/data/preferences.gd")
const Builder = preload("res://modules/molecule_builder/builder.gd")
const MoleculeArt = preload("res://scripts/ui/molecule_art.gd")
var builder: VBoxContainer
var preferences = Preferences.new()
var settings_page: VBoxContainer
var settings_button: Button
var motion_toggle: CheckButton
var text_toggle: CheckButton
var settings_status: Label
var transition: Tween
var margin: MarginContainer
var current_page: Control
var font_sizes: Dictionary = {}
var content: VBoxContainer
var home: VBoxContainer
var details: VBoxContainer
var detail_title: Label
var detail_body: Label
var back_button: Button
var module_buttons: Array[Button] = []
var selected_module := -1
var scroller: ScrollContainer

func _ready() -> void:
	theme = LabTheme.create()
	preferences.load_preferences()
	get_tree().auto_accept_quit = false
	margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	add_child(margin)
	scroller = ScrollContainer.new()
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroller)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroller.add_child(center)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 18)
	center.add_child(content)
	home = VBoxContainer.new()
	home.add_theme_constant_override("separation", 16)
	content.add_child(home)
	_build_home()
	details = VBoxContainer.new()
	details.add_theme_constant_override("separation", 20)
	details.hide()
	content.add_child(details)
	details.add_child(_label("ÎN DEZVOLTARE", 13, LabTheme.VIOLET))
	detail_title = _label("", 32)
	details.add_child(detail_title)
	detail_body = _label("", 18, LabTheme.MUTED)
	details.add_child(detail_body)
	details.add_child(_label("Aceasta este o prezentare a modulului. Activitățile nu sunt încă disponibile.", 16, LabTheme.CYAN))
	back_button = _button("Înapoi la meniu")
	back_button.pressed.connect(show_home)
	details.add_child(back_button)
	_build_settings()
	builder = Builder.new()
	builder.hide()
	builder.back_requested.connect(show_home)
	content.add_child(builder)
	current_page = home
	_apply_text_size()
	resized.connect(_update_width)
	_update_width()

func _update_width() -> void:
	if is_instance_valid(content):
		var insets := Vector4(24, 24, 24, 24)
		if OS.has_feature("android") or OS.has_feature("ios"):
			var safe := DisplayServer.get_display_safe_area()
			var window := Vector2(DisplayServer.window_get_size())
			if window.x > 0 and window.y > 0 and safe.has_area():
				var scale_factor := size / window
				insets.x += safe.position.x * scale_factor.x
				insets.y += safe.position.y * scale_factor.y
				insets.z += maxf(0, window.x - safe.end.x) * scale_factor.x
				insets.w += maxf(0, window.y - safe.end.y) * scale_factor.y
		for pair in [["left", insets.x], ["top", insets.y], ["right", insets.z], ["bottom", insets.w]]:
			margin.add_theme_constant_override("margin_" + pair[0], int(pair[1]))
		content.custom_minimum_size.x = minf(520.0, maxf(100.0, size.x - insets.x - insets.z - 12))
		builder.fit_board(size.y - insets.y - insets.w)

func _build_home() -> void:
	var bar := HBoxContainer.new()
	home.add_child(bar)
	var brand := _label("ORGANIC LAB", 15, LabTheme.VIOLET)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(brand)
	settings_button = _button("Setări")
	settings_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	settings_button.custom_minimum_size.y = 48
	settings_button.pressed.connect(show_settings)
	bar.add_child(settings_button)

	var title := _label("Atelier molecular", 44)
	title.add_theme_constant_override("line_spacing", -8)
	home.add_child(title)
	home.add_child(_label("Explorează o planșă liberă sau completează molecule pas cu pas.", 16, LabTheme.MUTED))
	var art := MoleculeArt.new()
	home.add_child(art)
	var caption := _label("ETENĂ   /   H₂C=CH₂", 12, LabTheme.VIOLET)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home.add_child(caption)
	var entry_points := HBoxContainer.new()
	entry_points.add_theme_constant_override("separation", 8)
	home.add_child(entry_points)
	var start := _button("Atelier liber  →")
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	LabTheme.accent(start)
	start.pressed.connect(_open_workbench.bind(false))
	entry_points.add_child(start)
	module_buttons.append(start)
	var missions := _button("Misiuni  →")
	missions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	missions.pressed.connect(_open_workbench.bind(true))
	entry_points.add_child(missions)
	home.add_child(HSeparator.new())
	home.add_child(_label("În dezvoltare", 15, LabTheme.MUTED))
	var upcoming := VBoxContainer.new()
	upcoming.add_theme_constant_override("separation", 7)
	home.add_child(upcoming)
	for index in range(1, Catalog.MODULES.size()):
		var button := _button(Catalog.MODULES[index].title + "   ↗")
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 48
		button.pressed.connect(show_module.bind(index))
		module_buttons.append(button)
		upcoming.add_child(button)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	font_sizes[label] = font_size
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 56
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	font_sizes[button] = 16
	return button

func _build_settings() -> void:
	settings_page = VBoxContainer.new()
	settings_page.add_theme_constant_override("separation", 18)
	settings_page.hide()
	content.add_child(settings_page)
	settings_page.add_child(_label("UN LABORATOR PE GUSTUL TĂU", 12, LabTheme.CYAN))
	settings_page.add_child(_label("Setări", 32))
	motion_toggle = CheckButton.new()
	motion_toggle.text = "Animații reduse"
	motion_toggle.custom_minimum_size.y = 60
	motion_toggle.set_pressed_no_signal(preferences.reduced_motion)
	motion_toggle.toggled.connect(_set_motion)
	settings_page.add_child(motion_toggle)
	text_toggle = CheckButton.new()
	text_toggle.text = "Text mai mare"
	text_toggle.custom_minimum_size.y = 60
	text_toggle.set_pressed_no_signal(preferences.large_text)
	text_toggle.toggled.connect(_set_large_text)
	settings_page.add_child(text_toggle)
	settings_page.add_child(_label("Preferințele se păstrează pe acest dispozitiv. Jocul funcționează fără cont și fără internet.", 16, LabTheme.MUTED))
	settings_status = _label("", 14, LabTheme.CYAN)
	if preferences.last_error != OK:
		settings_status.text = "Preferințele nu au putut fi citite. Folosim valorile implicite."
	settings_page.add_child(settings_status)
	var back := _button("Înapoi la meniu")
	back.pressed.connect(show_home)
	settings_page.add_child(back)

func _set_motion(enabled: bool) -> void:
	preferences.reduced_motion = enabled
	if enabled and transition and transition.is_running():
		transition.kill()
		current_page.modulate.a = 1.0
	_save_preferences()

func _set_large_text(enabled: bool) -> void:
	preferences.large_text = enabled
	_apply_text_size()
	_save_preferences()

func _apply_text_size() -> void:
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if preferences.large_text else 0))
	if is_instance_valid(builder):
		builder.apply_text_size(preferences.large_text)

func _save_preferences() -> void:
	var result: Error = preferences.save_preferences()
	settings_status.text = "Preferințe salvate." if result == OK else "Salvarea a eșuat. Preferințele se aplică doar acum."

func _navigate(page: Control) -> void:
	if transition and transition.is_running():
		transition.kill()
	for screen in [home, details, settings_page, builder]:
		screen.hide()
		screen.modulate.a = 1.0
	current_page = page
	page.show()
	scroller.scroll_vertical = 0
	if not preferences.reduced_motion:
		page.modulate.a = 0.0
		transition = create_tween()
		transition.tween_property(page, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE)

func show_settings() -> void:
	selected_module = -1
	_navigate(settings_page)
	motion_toggle.grab_focus()

func show_module(index: int) -> void:
	if index < 0 or index >= Catalog.MODULES.size():
		push_warning("Modul necunoscut: %d" % index)
		return
	selected_module = index
	if index == 0:
		_navigate(builder)
		return
	detail_title.text = Catalog.MODULES[index].title
	detail_body.text = Catalog.MODULES[index].description
	_navigate(details)
	back_button.grab_focus()

func _open_workbench(mission_mode: bool) -> void:
	if mission_mode:
		builder.show_missions()
	else:
		builder.show_sandbox()
	show_module(0)

func show_home() -> void:
	var was_settings := current_page == settings_page
	_navigate(home)
	if selected_module >= 0:
		module_buttons[selected_module].grab_focus()
	selected_module = -1
	if was_settings:
		settings_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and current_page != home:
		show_home()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(current_page) and current_page != home:
			show_home()
		else:
			get_tree().quit()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()

