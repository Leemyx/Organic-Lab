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
const LabBackdrop = preload("res://scripts/ui/lab_backdrop.gd")
const HomeCard = preload("res://scripts/ui/home_card.gd")
const LabGlyph = preload("res://scripts/ui/lab_glyph.gd")
const Words = preload("res://scripts/data/words.gd")
const Notebook = preload("res://scripts/data/lab_notebook.gd")
const Investigation = preload("res://modules/detective/investigation.gd")
const HydrogenationPage = preload("res://modules/chemistry_lab/hydrogenation_page.gd")
const MoleculeAtlas = preload("res://modules/atlas/molecule_atlas.gd")
const StartupIntro = preload("res://scripts/ui/startup_intro.gd")
const NAVIGATE_SOUND = preload("res://assets/audio/navigate.wav")
const CORRECT_SOUND = preload("res://assets/audio/correct.wav")
const RETRY_SOUND = preload("res://assets/audio/retry.wav")
const BACK_REPEAT_MS := 200
var background: ColorRect
var backdrop: LabBackdrop
var hero_art: LabBackdrop
var hero_title: Label
var language_picker: OptionButton
var palette_picker: OptionButton
var animation_picker: OptionButton
var animation_preview: LabBackdrop
var palette_preview: Array[ColorRect] = []
var builder: VBoxContainer
var chemistry_lab: ChemistryLab
var detective: Detective
var challenge: Challenge
var investigation: Investigation
var hydrogenation: HydrogenationPage
var topic_quiz := preload("res://modules/challenge/topic_quiz.gd").new()
var adventure := preload("res://modules/adventure/world.gd").new()
var atlas: MoleculeAtlas
var atlas_button: HomeCard
var atlas_home_scroll := 0
var startup_intro: StartupIntro
var activity_return: Control
var activity_scroll := 0
var continue_button: Button
var workshop_button: Button
var extras_button: Button
var practice_grid := GridContainer.new()
var case_grid := GridContainer.new()
var home_origin: Control
var home_scroll := 0
var preferences = Preferences.new()
var progress := Progress.new()
var notebook := Notebook.new()
var notebook_timer: Timer
var progress_page: ProgressPage
var progress_button: HomeCard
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
var home_cards: Array[HomeCard] = []
var selected_module := -1
var last_back_to_home := -BACK_REPEAT_MS
var scroller: ScrollContainer

func _ready() -> void:
	preferences.load_preferences()
	Words.install()
	TranslationServer.set_locale(preferences.locale)
	progress.load_progress()
	if progress.path.is_empty():
		notebook.path = ""
	elif progress.path != "user://progress.cfg" and notebook.path == "user://lab_notebook.cfg":
		notebook.path = progress.path + ".notebook"
	notebook.load_drafts()
	notebook_timer = Timer.new()
	notebook_timer.one_shot = true
	notebook_timer.wait_time = 0.25
	notebook_timer.timeout.connect(_save_notebook)
	add_child(notebook_timer)
	background = ColorRect.new()
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	backdrop = LabBackdrop.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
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
	home.add_theme_constant_override("separation", 14)
	content.add_child(home)
	adventure.hide()
	content.add_child(adventure)
	adventure.setup(self)
	_build_home()
	_build_settings()
	builder = Builder.new()
	builder.solved = progress.solved_missions()
	builder.saved_boards = notebook.boards
	builder.hide()
	builder.back_requested.connect(_go_back)
	builder.board_changed.connect(_record_board)
	builder.board_opened.connect(_bookmark_board)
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
	investigation = Investigation.new()
	investigation.hide()
	investigation.back_requested.connect(show_home)
	investigation.reaction_requested.connect(_open_reaction)
	investigation.workshop_requested.connect(_open_linked_workshop.bind("but_2_ene"))
	investigation.step_changed.connect(_record_case_step)
	investigation.notes_changed.connect(_record_case_notes)
	investigation.completed.connect(_record_activity.bind(Progress.DOSSIER, 1))
	investigation.answer_checked.connect(_play_feedback)
	content.add_child(investigation)
	hydrogenation = HydrogenationPage.new()
	hydrogenation.hide()
	hydrogenation.back_requested.connect(_go_back)
	hydrogenation.answer_checked.connect(_play_feedback)
	content.add_child(hydrogenation)
	topic_quiz.hide()
	topic_quiz.back_requested.connect(show_home)
	topic_quiz.answered.connect(_play_feedback)
	content.add_child(topic_quiz)
	atlas = MoleculeAtlas.new()
	atlas.hide()
	atlas.back_requested.connect(show_home)
	atlas.workshop_requested.connect(_open_linked_workshop)
	content.add_child(atlas)
	progress_page = ProgressPage.new()
	progress_page.hide()
	progress_page.back_requested.connect(show_home)
	content.add_child(progress_page)
	_refresh_progress()
	_refresh_continue()
	current_page = home
	_apply_text_size()
	_apply_palette()
	_apply_motion()
	resized.connect(_update_width)
	_update_width()
	_play_startup.call_deferred()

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
		content.custom_minimum_size.x = minf(900.0 if current_page == home else 520.0, maxf(100.0, size.x - insets.x - insets.z - 12))
		var compact := content.custom_minimum_size.x < 350.0
		var available_height := size.y - insets.y - insets.w
		hero_art.custom_minimum_size = Vector2(58 if compact else 90, 70 if compact else 90)
		practice_grid.columns = 2 if content.custom_minimum_size.x >= 620 else 1
		case_grid.columns = practice_grid.columns
		font_sizes[hero_title] = 28 if compact else 33
		hero_title.add_theme_font_size_override("font_size", int(font_sizes[hero_title]) + (3 if preferences.large_text else 0))
		builder.fit_board(available_height)

func _build_home() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	home.add_child(bar)
	var mark := LabGlyph.new()
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(mark)
	var brand := _label("Organic Lab", 20)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(brand)
	settings_button = _button("Setări")
	settings_button.theme_type_variation = &"HeaderButton"
	settings_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	settings_button.custom_minimum_size.y = 48
	settings_button.pressed.connect(show_settings)
	bar.add_child(settings_button)
	var world_entry := _button("Începe aventura")
	LabTheme.accent(world_entry)
	world_entry.pressed.connect(func(): _navigate(adventure); adventure.map_page())
	home.add_child(world_entry)

	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MissionPanel"
	
	home.add_child(panel)
	var lesson := VBoxContainer.new()
	lesson.add_theme_constant_override("separation", 12)
	panel.add_child(lesson)
	var lead := HBoxContainer.new()
	lesson.add_child(lead)
	lead.add_theme_constant_override("separation", 12)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 8)
	lead.add_child(copy)
	copy.add_child(_label("Laborator interactiv", 15, LabTheme.CYAN))
	hero_title = _label("Metanul", 33)
	copy.add_child(hero_title)
	copy.add_child(_label("Structură, reacție și test.", 15, LabTheme.MUTED))
	hero_art = LabBackdrop.new()
	hero_art.hero = true
	hero_art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hero_art.set_home_animation(preferences.home_animation)
	lead.add_child(hero_art)
	var lab_card := _button("Deschide lecția")
	LabTheme.accent(lab_card)
	lab_card.pressed.connect(show_module.bind(Catalog.LAB_INDEX))
	lesson.add_child(lab_card)
	continue_button = _button("Continuă")
	continue_button.pressed.connect(_continue_activity)
	home.add_child(continue_button)

	var quiz_entry := _home_card("Test pe teme", "13 teme · 30 de întrebări", LabGlyph.Glyph.MISSIONS, false, true)
	quiz_entry.pressed.connect(func(): topic_quiz.restart(); _navigate(topic_quiz))
	home.add_child(_label("Exersează", 23))
	home.add_child(quiz_entry)
	home.add_child(_label("Explorează chimia", 23))
	var tabs := HBoxContainer.new()
	home.add_child(tabs)
	var group := ButtonGroup.new()
	workshop_button = _button("Molecule")
	extras_button = _button("Investigații și teste")
	for tab: Button in [workshop_button, extras_button]:
		tab.toggle_mode = true
		tab.button_group = group
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(tab)
	workshop_button.button_pressed = true
	for grid in [practice_grid, case_grid]:
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 8)
		home.add_child(grid)
	case_grid.hide()
	workshop_button.toggled.connect(practice_grid.set_visible)
	extras_button.toggled.connect(case_grid.set_visible)
	var start := _home_card("Atelier liber", "Compune structuri proprii.", LabGlyph.Glyph.MOLECULE)
	start.pressed.connect(_open_workbench.bind(false))
	module_buttons.append(start)
	module_buttons.append(lab_card)
	var missions := _home_card("Misiuni", "Construcții ghidate.", LabGlyph.Glyph.MISSIONS)
	missions.pressed.connect(_open_workbench.bind(true))
	practice_grid.add_child(missions)
	atlas_button = _home_card("Atlas molecular", "Explorează molecule și legăturile lor.", LabGlyph.Glyph.ATLAS)
	atlas_button.pressed.connect(_open_atlas)
	practice_grid.add_child(atlas_button)
	practice_grid.move_child(atlas_button, 0)
	practice_grid.add_child(start)
	var dossier := _home_card("Dosarul C₄H₈", "Aceeași formulă. Care structuri rămân posibile?", LabGlyph.Glyph.SEARCH)
	dossier.pressed.connect(_open_investigation.bind(false))
	case_grid.add_child(dossier)
	var present := _home_card("Mod prezentare", "Prezintă dosarul C₄H₈ în clasă.", LabGlyph.Glyph.SEARCH)
	present.pressed.connect(_open_investigation.bind(true))
	case_grid.add_child(present)
	for index in range(Catalog.DETECTIVE_INDEX, Catalog.MODULES.size()):
		var module := Catalog.MODULES[index]
		var glyph := LabGlyph.Glyph.SEARCH if index == Catalog.DETECTIVE_INDEX else LabGlyph.Glyph.TIMER
		var entry := _home_card(module.title, module.short, glyph)
		entry.pressed.connect(show_module.bind(index))
		case_grid.add_child(entry)
		module_buttons.append(entry)
	progress_button = _home_card("Progres", "", LabGlyph.Glyph.PROGRESS)
	progress_button.pressed.connect(show_progress)
	home.add_child(progress_button)

func _home_card(heading: String, detail: String, glyph: int, tall := false, featured := false) -> HomeCard:
	var card := HomeCard.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.heading = heading
	card.detail = detail
	card.glyph = glyph
	card.tall = tall
	card.featured = featured
	home_cards.append(card)
	return card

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
	var back := _button("Înapoi la meniu")
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(show_home)
	settings_page.add_child(back)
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
	palette_picker.item_selected.connect(func(index: int): _set_palette(palette_picker.get_item_id(index)))
	var swatches := HBoxContainer.new()
	swatches.add_theme_constant_override("separation", 4)
	options.add_child(swatches)
	for _index in 5:
		var swatch := ColorRect.new()
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		swatch.custom_minimum_size.y = 19
		swatches.add_child(swatch)
		palette_preview.append(swatch)
	var animation_row := HBoxContainer.new()
	animation_row.add_theme_constant_override("separation", 10)
	options.add_child(animation_row)
	var animation_options := VBoxContainer.new()
	animation_options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	animation_options.alignment = BoxContainer.ALIGNMENT_CENTER
	animation_row.add_child(animation_options)
	animation_options.add_child(_label("Animație în meniu", 14, LabTheme.MUTED))
	animation_picker = _settings_picker(animation_options)
	animation_picker.fit_to_longest_item = false
	_refresh_animation_choices()
	animation_picker.item_selected.connect(_set_home_animation)
	animation_preview = LabBackdrop.new()
	animation_preview.hero = true
	animation_preview.custom_minimum_size = Vector2(78, 76)
	animation_preview.set_home_animation(preferences.home_animation)
	animation_row.add_child(animation_preview)
	var controls := PanelContainer.new()
	controls.theme_type_variation = &"MissionPanel"
	settings_page.add_child(controls)
	var adjustments := VBoxContainer.new()
	adjustments.add_theme_constant_override("separation", 8)
	controls.add_child(adjustments)
	adjustments.add_child(_label("Limbă", 19, LabTheme.CYAN))
	language_picker = _settings_picker(adjustments)
	for name in ["Română", "English", "Русский"]:
		language_picker.add_item(name)
	language_picker.select(Preferences.LOCALES.find(preferences.locale))
	language_picker.item_selected.connect(_set_language)
	adjustments.add_child(_label("Accesibilitate", 19, LabTheme.CYAN))
	motion_toggle = CheckButton.new()
	motion_toggle.text = "Animații reduse"
	motion_toggle.custom_minimum_size.y = 60
	motion_toggle.set_pressed_no_signal(preferences.reduced_motion)
	motion_toggle.toggled.connect(_set_motion)
	font_sizes[motion_toggle] = 16
	adjustments.add_child(motion_toggle)
	text_toggle = CheckButton.new()
	text_toggle.text = "Text mai mare"
	text_toggle.custom_minimum_size.y = 60
	text_toggle.set_pressed_no_signal(preferences.large_text)
	text_toggle.toggled.connect(_set_large_text)
	font_sizes[text_toggle] = 16
	adjustments.add_child(text_toggle)
	sound_toggle = CheckButton.new()
	sound_toggle.text = "Sunete de joc"
	sound_toggle.custom_minimum_size.y = 60
	sound_toggle.set_pressed_no_signal(preferences.sound_enabled)
	sound_toggle.toggled.connect(_set_sound)
	font_sizes[sound_toggle] = 16
	adjustments.add_child(sound_toggle)
	settings_page.add_child(_label("Preferințele se păstrează pe acest dispozitiv. Jocul funcționează fără cont și fără internet.", 16, LabTheme.MUTED))
	settings_status = _label("", 14, LabTheme.CYAN)
	if preferences.last_error != OK:
		settings_status.text = "Preferințele nu au putut fi citite. Folosim valorile implicite."
	settings_page.add_child(settings_status)

func _settings_picker(parent: Control) -> OptionButton:
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = 48
	font_sizes[picker] = 15
	parent.add_child(picker)
	return picker

func _refresh_palette_choices() -> void:
	palette_picker.clear()
	for index in [3, 4, 5, 6, 0, 1, 2, 7, 8, 9, 10]:
		var colors: Dictionary = LabTheme.PALETTES[Preferences.PALETTES[index]]
		var swatch := Image.create_empty(18, 18, false, Image.FORMAT_RGBA8)
		swatch.fill(colors.primary)
		swatch.fill_rect(Rect2i(9, 0, 9, 18), colors.highlight)
		palette_picker.add_icon_item(ImageTexture.create_from_image(swatch), Words.say(colors.name), index)
	palette_picker.select(palette_picker.get_item_index(Preferences.PALETTES.find(preferences.palette)))

func _set_palette(index: int) -> void:
	preferences.palette = Preferences.PALETTES[index]
	_apply_palette()
	_save_preferences()

func _refresh_animation_choices() -> void:
	animation_picker.clear()
	for id: String in Preferences.HOME_ANIMATIONS:
		animation_picker.add_item(Words.say(Preferences.HOME_ANIMATIONS[id]))
		animation_picker.set_item_metadata(animation_picker.item_count - 1, id)
	animation_picker.select(Preferences.HOME_ANIMATIONS.keys().find(preferences.home_animation))

func _set_home_animation(index: int) -> void:
	preferences.home_animation = animation_picker.get_item_metadata(index)
	hero_art.set_home_animation(preferences.home_animation)
	animation_preview.set_home_animation(preferences.home_animation)
	_save_preferences()

func _apply_palette() -> void:
	var palette: Dictionary = LabTheme.PALETTES[preferences.palette]
	background.color = palette.background
	theme = LabTheme.create(palette)
	backdrop.apply_palette(palette)
	hero_art.apply_palette(palette)
	animation_preview.apply_palette(palette)
	var preview_colors := [palette.background, palette.surface, palette.board, palette.primary, palette.highlight]
	for index in palette_preview.size():
		palette_preview[index].color = preview_colors[index]
	if is_instance_valid(builder):
		builder.apply_palette(palette)
	if is_instance_valid(chemistry_lab):
		chemistry_lab.apply_palette(palette)
	investigation.apply_palette(palette)
	hydrogenation.apply_palette(palette)
	atlas.apply_palette(palette)

func _set_language(index: int) -> void:
	preferences.locale = Preferences.LOCALES[index]
	TranslationServer.set_locale(preferences.locale)
	_refresh_palette_choices()
	_refresh_animation_choices()
	builder.refresh_language()
	chemistry_lab.refresh_language()
	detective.refresh_language()
	challenge.refresh_language()
	investigation.refresh_language()
	hydrogenation.refresh_language()
	atlas.refresh_language()
	for card in home_cards:
		card.refresh_copy()
	_refresh_progress()
	_save_preferences()

func _apply_motion() -> void:
	backdrop.set_motion(not preferences.reduced_motion)
	hero_art.set_motion(not preferences.reduced_motion)
	animation_preview.set_motion(not preferences.reduced_motion)
	for card in home_cards:
		card.set_motion(not preferences.reduced_motion)
	builder.set_motion(not preferences.reduced_motion)
	chemistry_lab.set_motion(not preferences.reduced_motion)
	hydrogenation.set_motion(not preferences.reduced_motion)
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
	for card in home_cards:
		card.apply_text_size(preferences.large_text)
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
	investigation.apply_text_size(preferences.large_text or investigation.presentation)
	hydrogenation.apply_text_size(preferences.large_text)
	atlas.apply_text_size(preferences.large_text)
	topic_quiz.apply_text_size(preferences.large_text)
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
	progress_button.detail = Words.say("Nivel %d · %d XP") % [progress.level(), progress.xp()]
	progress_button.refresh_copy()
	progress_page.refresh(progress)

func _save_preferences() -> void:
	var result: Error = preferences.save_preferences()
	settings_status.text = "Preferințe salvate." if result == OK else "Salvarea a eșuat. Preferințele se aplică doar acum."

func _play_startup() -> void:
	if get_tree().current_scene != self or DisplayServer.get_name() == "headless":
		return
	startup_intro = StartupIntro.new()
	add_child(startup_intro)
	startup_intro.dismissed.connect(func(): startup_intro = null)
	startup_intro.play(LabTheme.PALETTES[preferences.palette], preferences.reduced_motion)

func _open_investigation(demo: bool) -> void:
	selected_module = -1
	investigation.open_case(notebook.case_step, notebook.notes, demo)
	investigation.apply_text_size(preferences.large_text or demo)
	_navigate(investigation)
	if not demo:
		_bookmark("case")
		_save_notebook()

func _open_atlas() -> void:
	selected_module = -1
	atlas_home_scroll = scroller.scroll_vertical
	_navigate(atlas)

func _open_linked_workshop(id: String) -> void:
	activity_return = current_page
	activity_scroll = scroller.scroll_vertical
	selected_module = -1
	builder.open_board(id)
	_navigate(builder)
	_bookmark_board(builder.board_id())

func _open_reaction() -> void:
	activity_return = current_page
	activity_scroll = scroller.scroll_vertical
	selected_module = -1
	hydrogenation.open_sample(1)
	_navigate(hydrogenation)

func _go_back() -> void:
	if current_page == adventure and not adventure.on_map:
		adventure.map_page()
		return
	if activity_return != null and current_page in [builder, hydrogenation]:
		var previous := activity_return
		activity_return = null
		_navigate(previous)
		_restore_activity_scroll.call_deferred(previous, activity_scroll)
	else:
		show_home()

func _restore_activity_scroll(page: Control, position: int) -> void:
	if current_page == page:
		scroller.scroll_vertical = position

func _continue_activity() -> void:
	if notebook.last_activity == "case":
		_open_investigation(false)
	elif notebook.last_activity.begins_with("board:"):
		builder.open_board(notebook.last_activity.trim_prefix("board:"))
		show_module(0)

func _refresh_continue() -> void:
	continue_button.visible = notebook.last_activity == "case" or notebook.last_activity.begins_with("board:")
	continue_button.text = "Continuă dosarul" if notebook.last_activity == "case" else "Continuă planșa"

func _bookmark_board(id: String) -> void:
	if current_page == builder and activity_return != investigation:
		_bookmark("board:" + id)

func _bookmark(activity: String) -> void:
	if notebook.last_activity != activity:
		notebook.last_activity = activity
		_mark_notebook_dirty()
	_refresh_continue()

func _record_board(id: String, snapshot: Dictionary) -> void:
	notebook.boards[id] = snapshot
	_bookmark_board(id)
	_mark_notebook_dirty()

func _record_case_step(step: int) -> void:
	notebook.case_step = step
	_bookmark("case")
	_mark_notebook_dirty()

func _record_case_notes(notes: String) -> void:
	notebook.notes = notes
	_mark_notebook_dirty()

func _mark_notebook_dirty() -> void:
	notebook.dirty = true
	notebook_timer.start()

func _save_notebook() -> void:
	notebook.save_pending()
	var storage_status := ""
	if notebook.read_error != OK or notebook.write_error != OK:
		storage_status = "Caietul nu a putut fi sincronizat cu stocarea locală."
	elif not notebook.path.is_empty():
		storage_status = "Salvat pe acest dispozitiv."
	investigation.set_save_status(storage_status)

func _navigate(page: Control) -> void:
	_save_notebook()
	reward_notice.dismiss()
	_play_sound(NAVIGATE_SOUND)
	if transition and transition.is_running():
		transition.kill()
	if current_page == home:
		home_origin = get_viewport().gui_get_focus_owner()
		home_scroll = scroller.scroll_vertical
	for screen in [home, settings_page, builder, chemistry_lab, detective, challenge, progress_page, investigation, hydrogenation, atlas, topic_quiz, adventure]:
		screen.hide()
		screen.modulate.a = 1.0
	current_page = page
	background.color = Color("ffdfd2") if page == adventure else LabTheme.PALETTES[preferences.palette].background
	_update_width()
	backdrop.set_active(page == home)
	scroller.follow_focus = page in [detective, challenge, progress_page, investigation, hydrogenation, atlas]
	page.show()
	scroller.scroll_vertical = 0
	if not preferences.reduced_motion:
		page.modulate.a = 0.20
		transition = create_tween()
		transition.tween_property(page, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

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
		_bookmark_board(builder.board_id())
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
	var was_atlas := current_page == atlas
	activity_return = null
	_navigate(home)
	if is_instance_valid(home_origin) and home_origin.is_visible_in_tree() and home.is_ancestor_of(home_origin):
		home_origin.grab_focus()
		_restore_activity_scroll.call_deferred(home, home_scroll)
	elif selected_module >= 0 and module_buttons[selected_module].is_visible_in_tree():
		module_buttons[selected_module].grab_focus()
	selected_module = -1
	if was_settings:
		settings_button.grab_focus()
	elif was_progress:
		progress_button.grab_focus()
	elif was_atlas:
		atlas_button.grab_focus()
		_restore_activity_scroll.call_deferred(home, atlas_home_scroll)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (current_page != home or startup_intro != null):
		if startup_intro != null:
			startup_intro.close()
		else:
			_go_back()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(startup_intro):
			startup_intro.close()
		elif is_instance_valid(current_page) and current_page != home:
			last_back_to_home = Time.get_ticks_msec()
			_go_back()
		elif Time.get_ticks_msec() - last_back_to_home >= BACK_REPEAT_MS:
			_save_notebook()
			progress.save_pending()
			sound_player.stop()
			get_tree().quit()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_notebook()
		progress.save_pending()
		sound_player.stop()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(sound_player):
			sound_player.stop()
			_save_notebook()
		progress.save_pending()





