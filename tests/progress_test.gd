extends SceneTree

const Progress = preload("res://scripts/data/player_progress.gd")

func _initialize() -> void:
	call_deferred("_run")

func _test_storage(directory: DirAccess) -> void:
	var first := Progress.new()
	first.path = directory.get_current_dir().path_join("retry/progress.cfg")
	assert(first.record(Progress.LAB, 1) == 25 and first.write_error != OK)
	assert(first.level() == 1 and first.xp() == 25)
	assert(directory.make_dir("retry") == OK)
	assert(first.record(Progress.LAB, 1) == 0 and first.write_error == OK)
	assert(first.record("unknown", 2) == 0)
	assert(first.record(Progress.TIMED, 4) == 0)
	assert(first.record(Progress.TIMED, 1) == 25)
	assert(first.record(Progress.TIMED, 3) == 50 and first.record(Progress.TIMED, 2) == 0)
	var second := Progress.new()
	second.path = first.path
	second.load_progress()
	assert(second.read_error == OK and second.xp() == 100 and second.level() == 2)
	var future := ConfigFile.new()
	future.set_value("progress", "version", 500)
	assert(future.save(second.path) == OK)
	var unsupported := Progress.new()
	unsupported.path = second.path
	unsupported.load_progress()
	assert(unsupported.read_error == ERR_FILE_UNRECOGNIZED and unsupported.xp() == 0)
	assert(unsupported.record(Progress.LAB, 1) == 25)
	assert(future.load(second.path) == OK and future.get_value("progress", "version") == 500)

func _run() -> void:
	var directory := DirAccess.create_temp("organic-lab-progress")
	assert(directory != null)
	_test_storage(directory)
	var path := directory.get_current_dir().path_join("progress.cfg")
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = path
	root.add_child(scene)
	var game_dir=DirAccess.create_temp("organic-games")
	scene.chemistry_lab.folder=game_dir.get_current_dir()
	scene.detective.folder=game_dir.get_current_dir()
	scene._select_grade(11)
	scene._enter_course()
	scene.preferences.path = directory.get_current_dir().path_join("preferences.cfg")
	scene._set_motion(true)
	scene._set_language(0)
	assert(scene.progress.xp() == 0)
	scene._open_workbench(true)
	var board = scene.builder
	for position in [Vector2(0.5, 0.1), Vector2(0.15, 0.5), Vector2(0.85, 0.5), Vector2(0.5, 0.9)]:
		board.graph.add_atom("H", position, 0)
	board.verify_button.pressed.emit()
	board.verify_button.pressed.emit()
	assert(scene.progress.solved_missions() == {0: true} and scene.progress.xp() == 25)
	scene.show_module(scene.Catalog.LAB_INDEX)
	var lab = scene.chemistry_lab
	preload("res://tests/organic_play.gd").deliver(lab)
	assert(scene.progress.stars_for(Progress.LAB) == 1)
	scene.show_module(scene.Catalog.DETECTIVE_INDEX)
	var detective = scene.detective
	preload("res://tests/organic_play.gd").solve(detective)
	# Let Godot release the five retired round boards before resizing the viewport.
	await process_frame
	await process_frame
	assert(scene.progress.stars_for(Progress.DETECTIVE) == 1 and scene.progress.level() == 2)
	scene.show_module(scene.Catalog.CHALLENGE_INDEX)
	var challenge = scene.challenge
	challenge.start_button.pressed.emit()
	for _index in challenge.TimedRound.QUESTION_COUNT:
		challenge.choices[challenge.round_state.current_question().correct].pressed.emit()
		challenge.next_button.pressed.emit()
	assert(scene.progress.stars_for(Progress.TIMED) == 3 and scene.progress.xp() == 150)
	scene.show_home()
	scene.show_progress()
	assert(scene.progress_page.visible and scene.progress_page.level_label.text == "Nivel 3 · 150 XP")
	assert(scene.progress_page.achievement_labels[2].text.begins_with("✓"))
	assert(scene.progress_page.achievement_labels[3].text.begins_with("✓"))
	scene._set_language(2)
	scene._set_large_text(true)
	root.content_scale_size = Vector2i(360, 640)
	root.size = Vector2i(360, 640)
	await process_frame
	await process_frame
	assert(scene.progress_page.size.x <= 312 and scene.progress_page.level_label.text == "Уровень 3 · 150 XP")
	assert(scene.progress_page.level_label.get_theme_font_size("font_size") == 27)
	scene.progress_page.back_button.pressed.emit()
	assert(scene.home.visible and not scene.progress_page.visible)
	scene.free()
	var restarted = load("res://scenes/main.tscn").instantiate()
	restarted.progress.path = path
	root.add_child(restarted)
	assert(restarted.progress.xp() == 150 and restarted.builder.solved.has(0))
	print("PASS: progress from all modules, best-stars XP, achievements, retry, schema preservation and reload")
	quit()
