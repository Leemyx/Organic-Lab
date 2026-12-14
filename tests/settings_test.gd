extends SceneTree

const Preferences = preload("res://scripts/data/preferences.gd")
const Words = preload("res://scripts/data/words.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _run() -> void:
	var file := "user://test_preferences.cfg"
	DirAccess.remove_absolute(file)
	var prefs = Preferences.new()
	prefs.path = file
	check(prefs.load_preferences() == OK and not prefs.large_text, "Missing file defaults")
	check(prefs.home_animation == Preferences.DEFAULT_HOME_ANIMATION, "New installs use the orbiting atom")
	prefs.large_text = true
	prefs.reduced_motion = true
	prefs.locale = "ru"
	prefs.palette = "ocean"
	check(prefs.save_preferences() == OK, "Save preferences")
	var restored = Preferences.new()
	restored.path = file
	check(restored.load_preferences() == OK and restored.large_text and restored.reduced_motion, "Restore preferences")
	check(restored.locale == "ru" and restored.palette == "ocean", "Restore appearance")
	var malformed := ConfigFile.new()
	malformed.set_value("accessibility", "large_text", "invalid")
	malformed.set_value("appearance", "locale", "unexpected")
	malformed.set_value("appearance", "palette", 23)
	malformed.save(file)
	check(restored.load_preferences() == OK and not restored.large_text, "Invalid value fallback")
	check(restored.locale == "ro" and restored.palette == Preferences.DEFAULT_PALETTE, "Invalid appearance fallback")
	check(restored.home_animation == Preferences.DEFAULT_HOME_ANIMATION, "Old saves get the new default animation")
	malformed.set_value("appearance", "home_animation", "unavailable")
	malformed.save(file)
	check(restored.load_preferences() == OK and restored.home_animation == Preferences.DEFAULT_HOME_ANIMATION, "Unknown animation falls back")
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene._domain(scene.Catalog.ORGANIC)
	await process_frame
	scene.preferences.path = file
	var board = scene.builder
	board.show_missions()
	board.challenge_picker.item_selected.emit(5)
	board.graph.add_atom("H", Vector2(0.15, 0.8), 0)
	scene.show_settings()
	check(scene.settings_page.visible and not scene.home.visible, "Settings navigation")
	scene.motion_toggle.set_pressed_no_signal(false)
	scene.motion_toggle.button_pressed = true
	check(scene.preferences.reduced_motion, "Motion toggle applies")
	check(not scene.hero_art.motion and not board.canvas.motion, "Reduced motion controls hero and board animations")
	scene.text_toggle.set_pressed_no_signal(false)
	scene.text_toggle.button_pressed = true
	check(scene.preferences.large_text, "Text toggle applies")
	check(scene.challenge.round_length.get_theme_font_size("font_size") == 24, "Text size changes")
	var ocean_row: int = scene.palette_picker.get_item_index(Preferences.PALETTES.find("ocean"))
	scene.palette_picker.select(ocean_row)
	scene.palette_picker.item_selected.emit(ocean_row)
	check(scene.background.color == LabTheme.PALETTES.ocean.background and board.canvas.board_style.bg_color == LabTheme.PALETTES.ocean.board, "Theme updates both app and canvas")
	scene.language_picker.select(2)
	scene.language_picker.item_selected.emit(2)
	check(Words.say("Setări") == "Настройки" and "Пропен" in board.challenge_picker.get_item_text(5), "Live Russian localization")
	check("двойной" in board.mission_title.text and board.graph.atoms.size() == 4, "Localized instructions preserve the player's board")
	check(restored.load_preferences() == OK and restored.locale == "ru" and restored.palette == "ocean", "Appearance is persisted by the actual settings controls")
	for id: String in Preferences.HOME_ANIMATIONS:
		var index: int = Preferences.HOME_ANIMATIONS.keys().find(id)
		scene.animation_picker.select(index)
		scene.animation_picker.item_selected.emit(index)
		check(scene.hero_art.home_animation == id and scene.animation_preview.home_animation == id, "Animation changes in the menu and its preview")
		check(restored.load_preferences() == OK and restored.home_animation == id and restored.palette == "ocean", "Selected animation persists independently of the theme")
	scene._set_home_animation(Preferences.HOME_ANIMATIONS.keys().find("glassware"))
	check(not scene.animation_preview.is_processing(), "Reduced motion also freezes the live preview")
	scene.motion_toggle.button_pressed = false
	check(scene.animation_preview.is_processing() and not scene.hero_art.is_processing(), "Only the visible preview animates in settings")
	scene.language_picker.select(1)
	scene.language_picker.item_selected.emit(1)
	check(Words.say("Misiuni") == "Missions" and "Propene" in board.challenge_picker.get_item_text(5), "Live English localization")
	check(scene.animation_picker.get_item_text(scene.animation_picker.selected) == "Lab glassware", "Animation picker translates and keeps the selection")
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(scene.home.visible, "Android back from settings")
	check(not scene.animation_preview.is_processing(), "Hidden animation preview stays idle")
	scene.preferences.reduced_motion = false
	for i in 10:
		scene.show_settings()
		scene.show_module(i % 4)
		scene.show_home()
	await create_timer(0.25).timeout
	check(scene.home.visible and is_equal_approx(scene.home.modulate.a, 1), "Rapid navigation settles")
	for dimensions in [Vector2i(360, 640), Vector2i(480, 900), Vector2i(800, 1280), Vector2i(900, 480)]:
		root.content_scale_size = dimensions
		root.size = dimensions
		await process_frame
		await process_frame
		check(scene.content.size.x <= dimensions.x - 48, "Large text fits viewport")
		check(scene.hero_art.size.x < scene.home.size.x / 2 and scene.hero_art.clip_contents, "Lesson illustration fits beside the title")
		check(scene.play_menu.size.x <= scene.home.size.x, "Activities fit the available width")
		check(scene.hero_art.size.y <= dimensions.y * 0.40, "Open artwork leaves space for the activities")
		scene.show_settings()
		await process_frame
		await process_frame
		check(scene.content.size.x <= dimensions.x - 48, "Animation picker and preview fit the settings viewport")
		check(scene.settings_back.size.x >= 180 and scene.settings_back.size.y < 90, "Settings back button fits")
		scene.settings_back.pressed.emit()
		check(scene.home.visible, "Settings button returns to home")
	scene._set_motion(false)
	await process_frame
	var phase: float = scene.hero_art.phase
	await create_timer(0.1).timeout
	check(scene.hero_art.phase > phase, "Visible hero animates when enabled")
	scene.show_module(0)
	board.show_sandbox()
	var atom: int = board.graph.add_atom("C", Vector2(0.5, 0.5))
	check(board.canvas.animated_atom == atom and board.canvas.atom_scale < 1.0, "Adding an atom starts its entrance animation")
	scene._set_motion(true)
	check(board.canvas.animated_atom == -1 and is_equal_approx(board.canvas.atom_scale, 1.0), "Reduced motion cancels the active atom animation")
	for id in ["science_lab", "neon_chemistry", "dark_mode", "light_academic", "spectrum", "patina", "porcelain", "arctic"]:
		var palette_id: int = Preferences.PALETTES.find(id)
		var row: int = scene.palette_picker.get_item_index(palette_id)
		scene.palette_picker.select(row)
		scene.palette_picker.item_selected.emit(row)
		var palette: Dictionary = LabTheme.PALETTES[id]
		check(scene.background.color == palette.background and scene.hero_art.palette.motif == palette.motif, "Theme changes the atmosphere")
		check(scene.organic_daily.get_theme_stylebox("normal").bg_color == palette.surface, "Theme changes the organic daily button")
		check(scene.landing.is_ancestor_of(scene.sections[2]) and scene.organic.find_children("*","Button",true,false).all(func(b): return b.text!="Teste și pregătire școlară"), "School entry belongs only to the main menu")
		check(board.canvas.board_style.bg_color == palette.board and board.graph.atoms.size() == 1, "Theme preserves the current molecule")
		check(restored.load_preferences() == OK and restored.palette == id, "New theme persists from the picker")
	check(not scene.backdrop.is_processing(), "Background animation stays idle in modules")
	DirAccess.remove_absolute(file)
	print("PASS: preferences, live theme and language, reduced motion, responsive UI and preserved mission draft" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)
