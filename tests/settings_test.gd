extends SceneTree

const Preferences = preload("res://scripts/data/preferences.gd")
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
	prefs.large_text = true
	prefs.reduced_motion = true
	check(prefs.save_preferences() == OK, "Save preferences")
	var restored = Preferences.new()
	restored.path = file
	check(restored.load_preferences() == OK and restored.large_text and restored.reduced_motion, "Restore preferences")
	var malformed := ConfigFile.new()
	malformed.set_value("accessibility", "large_text", "invalid")
	malformed.save(file)
	check(restored.load_preferences() == OK and not restored.large_text, "Invalid value fallback")
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.preferences.path = file
	scene.show_settings()
	check(scene.settings_page.visible and not scene.home.visible, "Settings navigation")
	scene.motion_toggle.set_pressed_no_signal(false)
	scene.motion_toggle.button_pressed = true
	check(scene.preferences.reduced_motion, "Motion toggle applies")
	scene.text_toggle.set_pressed_no_signal(false)
	scene.text_toggle.button_pressed = true
	check(scene.preferences.large_text, "Text toggle applies")
	check(scene.detail_title.get_theme_font_size("font_size") == 35, "Text size changes")
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(scene.home.visible, "Android back from settings")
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
	DirAccess.remove_absolute(file)
	print("PASS: preferences persistence, invalid values, settings, motion, text size, rapid navigation, layouts" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)
