extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var directory := DirAccess.create_temp("organic-lab-effects")
	assert(directory != null)
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	var game_dir=DirAccess.create_temp("organic-games")
	scene.chemistry_lab.folder=game_dir.get_current_dir()
	scene.detective.folder=game_dir.get_current_dir()
	scene._select_grade(11)
	scene._enter_course()
	scene.preferences.path = directory.get_current_dir().path_join("preferences.cfg")
	scene._set_language(0)
	for clip: AudioStreamWAV in [scene.NAVIGATE_SOUND, scene.CORRECT_SOUND, scene.RETRY_SOUND]:
		assert(clip.get_length() > 0.05 and clip.get_length() < 0.3)
		assert(clip.mix_rate == 22050 and not clip.stereo and not clip.data.is_empty())
	scene._set_sound(true)
	scene.show_module(scene.Catalog.LAB_INDEX)
	assert(scene.sound_player.stream == scene.NAVIGATE_SOUND)
	var lab = scene.chemistry_lab
	lab.open_puzzle(0)
	lab.board.add("H",lab.graph.atoms.keys()[1],Vector2.INF)
	assert(scene.sound_player.stream == scene.RETRY_SOUND)
	scene._set_motion(false)
	preload("res://tests/organic_play.gd").deliver(lab)
	var notice = scene.reward_notice
	assert(scene.sound_player.stream == scene.CORRECT_SOUND and notice.panel.visible)
	assert(notice.panel.modulate.a == 0.0 and notice.label.text == "+25 XP")
	notice.animation.custom_step(0.2)
	assert(is_equal_approx(notice.panel.modulate.a, 1.0))
	notice.animation.custom_step(4.0)
	assert(not notice.panel.visible)
	preload("res://tests/organic_play.gd").deliver(lab)
	assert(not notice.panel.visible)
	scene.show_settings()
	scene.sound_toggle.button_pressed = false
	assert(not scene.preferences.sound_enabled and not scene.sound_player.playing)
	var settings = scene.Preferences.new()
	settings.path = scene.preferences.path
	assert(settings.load_preferences() == OK and not settings.sound_enabled)
	scene._set_motion(true)
	scene._set_large_text(true)
	scene.show_module(scene.Catalog.DETECTIVE_INDEX)
	assert(scene.sound_player.stream == scene.NAVIGATE_SOUND)
	var detective = scene.detective
	preload("res://tests/organic_play.gd").solve(detective)
	assert(scene.sound_player.stream == scene.NAVIGATE_SOUND and not scene.sound_player.playing)
	assert(notice.panel.visible and notice.panel.modulate.a == 1.0)
	assert(notice.label.get_theme_font_size("font_size") == 18)
	scene.show_home()
	assert(not notice.panel.visible)
	print("PASS: original audio cues, mute persistence, progress notice and reduced motion")
	quit()
