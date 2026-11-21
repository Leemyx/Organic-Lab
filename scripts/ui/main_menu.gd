extends Control
## Application shell: home, settings and module navigation.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Catalog = preload("res://scripts/data/module_catalog.gd")
const Preferences = preload("res://scripts/data/preferences.gd")
const Builder = preload("res://modules/molecule_builder/builder.gd")
const ChemistryLab = preload("res://modules/chemistry_lab/chemistry_lab.gd")
const Detective = preload("res://modules/detective/detective.gd")
const Challenge = preload("res://modules/challenge/challenge.gd")
const Progress = preload("res://scripts/data/player_progress.gd")
const ProgressPage = preload("res://scripts/ui/progress_page.gd")
const RewardNotice = preload("res://scripts/ui/reward_notice.gd")
const MoleculeArt = preload("res://scripts/ui/molecule_art.gd")
const Words = preload("res://scripts/data/words.gd")
const NAVIGATE_SOUND = preload("res://assets/audio/navigate.wav")
const CORRECT_SOUND = preload("res://assets/audio/correct.wav")
const RETRY_SOUND = preload("res://assets/audio/retry.wav")
const BACK_REPEAT_MS := 200
var background: ColorRect
var hero_art: Control
var language_picker: OptionButton
var palette_picker: OptionButton
var builder: VBoxContainer
var chemistry_lab: ChemistryLab
var detective: Detective
var challenge: Challenge
var preferences = Preferences.new()
var progress := Progress.new()
var progress_page: ProgressPage
var progress_button: Button
var reward_notice: RewardNotice
var sound_player: AudioStreamPlayer
var settings_page: VBoxContainer
var settings_button: Button
var motion_toggle: CheckButton
var text_toggle: CheckButton
var sound_toggle: CheckButton
var settings_status: Label
var transition: Tween
var margin: MarginContainer
var current_page: Control
var font_sizes: Dictionary = {}
var content: VBoxContainer
var home: VBoxContainer
var module_buttons: Array[Button] = []
var selected_module := -1
var last_back_to_home := -BACK_REPEAT_MS
var scroller: ScrollContainer

func _ready() -> void:
	preferences.load_preferences()
	Words.install()
	TranslationServer.set_locale(preferences.locale)
	progress.load_progress()
	background = ColorRect.new()
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	_apply_palette()
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	add_child(margin)
	scroller = ScrollContainer.new()
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.scroll_deadzone = 8
	margin.add_child(scroller)
	reward_notice = RewardNotice.new()
	margin.add_child(reward_notice)
	sound_player = AudioStreamPlayer.new()
	sound_player.volume_db = -4.0
	add_child(sound_player)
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
	_build_settings()
	builder = Builder.new()
	builder.solved = progress.solved_missions()
	builder.hide()
	builder.back_requested.connect(show_home)
	builder.mission_completed.connect(_record_activity.bind(1))
	builder.answer_checked.connect(_play_feedback)
	content.add_child(builder)
	chemistry_lab = ChemistryLab.new()
	chemistry_lab.hide()
	chemistry_lab.back_requested.connect(show_home)
	chemistry_lab.reaction_completed.connect(_record_activity.bind(Progress.LAB, 1))
	chemistry_lab.answer_checked.connect(_play_feedback)
	content.add_child(chemistry_lab)
	detective = Detective.new()
	detective.hide()
	detective.back_requested.connect(show_home)
	detective.case_completed.connect(_record_activity.bind(Progress.DETECTIVE, 1))
	detective.answer_checked.connect(_play_feedback)
	content.add_child(detective)
	challenge = Challenge.new()
	challenge.hide()
	challenge.back_requested.connect(show_home)
	challenge.round_completed.connect(_record_timed)
	challenge.answer_checked.connect(_play_feedback)
	content.add_child(challenge)
	progress_page = ProgressPage.new()
	progress_page.hide()
	progress_page.back_requested.connect(show_home)
	content.add_child(progress_page)
	_refresh_progress()
	current_page = home
	_apply_text_size()
	_apply_palette()
	_apply_motion()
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
	hero_art = MoleculeArt.new()
	home.add_child(hero_art)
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
	for index in range(Catalog.LAB_INDEX, Catalog.MODULES.size()):
		var entry := _button(Catalog.MODULES[index].title)
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.pressed.connect(show_module.bind(index))
		home.add_child(entry)
		module_buttons.append(entry)
	progress_button = _button("")
	progress_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	progress_button.pressed.connect(show_progress)
	home.add_child(progress_button)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	LabTheme.label_color(label, color)
	font_sizes[label] = font_size
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 56
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	font_sizes[button] = 16
	return button

func _build_settings() -> void:
	settings_page = VBoxContainer.new()
	settings_page.add_theme_constant_override("separation", 18)
	settings_page.hide()
	content.add_child(settings_page)
	settings_page.add_child(_label("Setări", 32))
	var appearance := PanelContainer.new()
	appearance.theme_type_variation = &"MissionPanel"
	settings_page.add_child(appearance)
	var options := VBoxContainer.new()
	options.add_theme_constant_override("separation", 9)
	appearance.add_child(options)
	options.add_child(_label("Aspect", 19, LabTheme.CYAN))
	options.add_child(_label("Temă", 14, LabTheme.MUTED))
	palette_picker = _settings_picker(options)
	_refresh_palette_choices()
	palette_picker.item_selected.connect(_set_palette)
	options.add_child(_label("Limbă", 14, LabTheme.MUTED))
	language_picker = _settings_picker(options)
	for name in ["Română", "English", "Русский"]:
		language_picker.add_item(name)
	language_picker.select(Preferences.LOCALES.find(preferences.locale))
	language_picker.item_selected.connect(_set_language)
	settings_page.add_child(_label("Accesibilitate", 19, LabTheme.CYAN))
	motion_toggle = CheckButton.new()
	motion_toggle.text = "Animații reduse"
	motion_toggle.custom_minimum_size.y = 60
	motion_toggle.set_pressed_no_signal(preferences.reduced_motion)
	motion_toggle.toggled.connect(_set_motion)
	font_sizes[motion_toggle] = 16
	settings_page.add_child(motion_toggle)
	text_toggle = CheckButton.new()
	text_toggle.text = "Text mai mare"
	text_toggle.custom_minimum_size.y = 60
	text_toggle.set_pressed_no_signal(preferences.large_text)
	text_toggle.toggled.connect(_set_large_text)
	font_sizes[text_toggle] = 16
	settings_page.add_child(text_toggle)
	sound_toggle = CheckButton.new()
	sound_toggle.text = "Sunete de joc"
	sound_toggle.custom_minimum_size.y = 60
	sound_toggle.set_pressed_no_signal(preferences.sound_enabled)
	sound_toggle.toggled.connect(_set_sound)
	font_sizes[sound_toggle] = 16
	settings_page.add_child(sound_toggle)
	settings_page.add_child(_label("Preferințele se păstrează pe acest dispozitiv. Jocul funcționează fără cont și fără internet.", 16, LabTheme.MUTED))
	settings_status = _label("", 14, LabTheme.CYAN)
	if preferences.last_error != OK:
		settings_status.text = "Preferințele nu au putut fi citite. Folosim valorile implicite."
	settings_page.add_child(settings_status)
	var back := _button("Înapoi la meniu")
	back.pressed.connect(show_home)
	settings_page.add_child(back)

func _settings_picker(parent: Control) -> OptionButton:
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = 48
	font_sizes[picker] = 15
	parent.add_child(picker)
	return picker

func _refresh_palette_choices() -> void:
	palette_picker.clear()
	var names := ["Ametist", "Ocean", "Chihlimbar"]
	for index in Preferences.PALETTES.size():
		var colors: Dictionary = LabTheme.PALETTES[Preferences.PALETTES[index]]
		var swatch := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		swatch.fill(colors.primary)
		palette_picker.add_icon_item(ImageTexture.create_from_image(swatch), Words.say(names[index]))
	palette_picker.select(Preferences.PALETTES.find(preferences.palette))

func _set_palette(index: int) -> void:
	preferences.palette = Preferences.PALETTES[index]
	_apply_palette()
	_save_preferences()

func _apply_palette() -> void:
	var palette: Dictionary = LabTheme.PALETTES[preferences.palette]
	background.color = palette.background
	theme = LabTheme.create(palette)
	if is_instance_valid(hero_art):
		hero_art.apply_palette(palette)
	if is_instance_valid(builder):
		builder.apply_palette(palette)
	if is_instance_valid(chemistry_lab):
		chemistry_lab.apply_palette(palette)

func _set_language(index: int) -> void:
	preferences.locale = Preferences.LOCALES[index]
	TranslationServer.set_locale(preferences.locale)
	_refresh_palette_choices()
	builder.refresh_language()
	detective.refresh_language()
	challenge.refresh_language()
	_refresh_progress()
	_save_preferences()

func _apply_motion() -> void:
	hero_art.set_motion(not preferences.reduced_motion)
	builder.set_motion(not preferences.reduced_motion)
	chemistry_lab.set_motion(not preferences.reduced_motion)
	reward_notice.motion = not preferences.reduced_motion

func _set_motion(enabled: bool) -> void:
	preferences.reduced_motion = enabled
	_apply_motion()
	if enabled and transition and transition.is_running():
		transition.kill()
		current_page.modulate.a = 1.0
	_save_preferences()

func _set_large_text(enabled: bool) -> void:
	preferences.large_text = enabled
	_apply_text_size()
	_save_preferences()

func _set_sound(enabled: bool) -> void:
	preferences.sound_enabled = enabled
	if not enabled:
		sound_player.stop()
	_save_preferences()

func _play_feedback(correct: bool) -> void:
	_play_sound(CORRECT_SOUND if correct else RETRY_SOUND)

func _play_sound(sound: AudioStream) -> void:
	if preferences.sound_enabled:
		sound_player.stream = sound
		if DisplayServer.get_name() != "headless":
			sound_player.play()

func _apply_text_size() -> void:
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if preferences.large_text else 0))
	if is_instance_valid(builder):
		builder.apply_text_size(preferences.large_text)
	if is_instance_valid(chemistry_lab):
		chemistry_lab.apply_text_size(preferences.large_text)
	if is_instance_valid(detective):
		detective.apply_text_size(preferences.large_text)
	if is_instance_valid(challenge):
		challenge.apply_text_size(preferences.large_text)
	if is_instance_valid(progress_page):
		progress_page.apply_text_size(preferences.large_text)
	reward_notice.apply_text_size(preferences.large_text)

func _record_activity(activity: String, stars: int) -> void:
	var previous_level := progress.level()
	var earned := progress.record(activity, stars)
	if earned > 0:
		var level := progress.level()
		reward_notice.show_award(earned, level if level > previous_level else 0)
	_refresh_progress()

func _record_timed(score: int) -> void:
	_record_activity(Progress.TIMED, floori(score / 20.0))

func _refresh_progress() -> void:
	progress_button.text = Words.say("Progres · Nivel %d") % progress.level()
	progress_page.refresh(progress)

func _save_preferences() -> void:
	var result: Error = preferences.save_preferences()
	settings_status.text = "Preferințe salvate." if result == OK else "Salvarea a eșuat. Preferințele se aplică doar acum."

func _navigate(page: Control) -> void:
	reward_notice.dismiss()
	_play_sound(NAVIGATE_SOUND)
	if transition and transition.is_running():
		transition.kill()
	for screen in [home, settings_page, builder, chemistry_lab, detective, challenge, progress_page]:
		screen.hide()
		screen.modulate.a = 1.0
	current_page = page
	scroller.follow_focus = page == detective or page == challenge or page == progress_page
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

func show_progress() -> void:
	selected_module = -1
	progress.save_pending()
	_refresh_progress()
	_navigate(progress_page)
	progress_page.back_button.grab_focus()

func show_module(index: int) -> void:
	if index < 0 or index >= Catalog.MODULES.size():
		push_warning("Modul necunoscut: %d" % index)
		return
	selected_module = index
	if index == 0:
		_navigate(builder)
		return
	if index == Catalog.LAB_INDEX:
		_navigate(chemistry_lab)
		return
	if index == Catalog.DETECTIVE_INDEX:
		_navigate(detective)
		detective.back_button.grab_focus()
		return
	if index == Catalog.CHALLENGE_INDEX:
		_navigate(challenge)
		challenge.back_button.grab_focus()

func _open_workbench(mission_mode: bool) -> void:
	if mission_mode:
		builder.show_missions()
	else:
		builder.show_sandbox()
	show_module(0)

func show_home() -> void:
	var was_settings := current_page == settings_page
	var was_progress := current_page == progress_page
	_navigate(home)
	if selected_module >= 0:
		module_buttons[selected_module].grab_focus()
	selected_module = -1
	if was_settings:
		settings_button.grab_focus()
	elif was_progress:
		progress_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and current_page != home:
		show_home()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(current_page) and current_page != home:
			last_back_to_home = Time.get_ticks_msec()
			show_home()
		elif Time.get_ticks_msec() - last_back_to_home >= BACK_REPEAT_MS:
			progress.save_pending()
			sound_player.stop()
			get_tree().quit()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		progress.save_pending()
		sound_player.stop()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(sound_player):
			sound_player.stop()
		progress.save_pending()

