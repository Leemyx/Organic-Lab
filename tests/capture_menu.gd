extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	var game_dir=DirAccess.create_temp("organic-games")
	scene.chemistry_lab.folder=game_dir.get_current_dir()
	scene.detective.folder=game_dir.get_current_dir()
	var args := OS.get_cmdline_user_args()
	var small := "--small" in args
	if small:
		root.size = Vector2i(360, 640)
		root.content_scale_size = Vector2i(360, 640)
		scene.preferences.large_text = true
		scene._apply_text_size()
	var suffix := "-small" if small else ""
	scene.preferences.path = "user://capture_preferences.cfg"
	scene.motion_toggle.button_pressed = true
	if "--ocean" in args:
		scene._set_palette(1)
		suffix += "-ocean"
	if "--amber" in args:
		scene._set_palette(2)
		suffix += "-amber"
	for index in range(3, scene.Preferences.PALETTES.size()):
		var name: String = scene.Preferences.PALETTES[index]
		if "--" + name in args:
			scene._set_palette(index)
			suffix += "-" + name
	if "--english" in args:
		scene.language_picker.select(1)
		scene._set_language(1)
		suffix += "-en"
	if "--russian" in args:
		scene.language_picker.select(2)
		scene._set_language(2)
		suffix += "-ru"
	for id: String in scene.Preferences.HOME_ANIMATIONS:
		if "--animation-" + id in args:
			var index: int = scene.Preferences.HOME_ANIMATIONS.keys().find(id)
			scene.animation_picker.select(index)
			scene._set_home_animation(index)
			suffix += "-" + id
	if "--inorganic" in args:
		scene._domain(scene.Catalog.INORGANIC)
		suffix+="-inorganic"
		for view in ["dress","journal","daily"]:
			if "--"+view in args:
				scene.adventure.call(view)
				suffix+="-"+view
		if "--cards" in args:
			scene.scroller.scroll_vertical=9999
			suffix+="-cards"
		if "--game" in args:
			var i=int(args[args.find("--game")+1])
			var l=int(args[args.find("--game")+2])
			var game=scene.adventure
			game.show_levels(i)
			if l: game.game_store(i).ratings[l-1]=3
			game.begin_game(l)
			suffix+="-"+str(i)
	if "--organic" in args:
		scene._domain(scene.Catalog.ORGANIC)
		suffix += "-organic"
	if "--boy" in args:
		scene._organic_extra("dress")
		scene.adventure.change_model(1)
		suffix+="-boy"
	if "--route" in args:
		scene._school()
		scene._enter_course()
		scene.adventure.route(1)
		suffix+="-route"
	if "--school" in args:
		scene._school()
		suffix+="-school"
	if "--stage" in args:
		scene._school()
		scene._enter_course()
		scene.begin_stage(1,0)
		suffix+="-stage"
	if "--pairs" in args:
		scene.pair_button.pressed.emit()
		suffix += "-pairs"
	if "--settings" in args:
		scene.show_settings()
		suffix += "-settings"
	if "--mission" in args:
		scene._open_workbench(true)
		scene.builder.challenge_picker.item_selected.emit(5)
		suffix += "-mission"
	if "--lab" in args:
		scene.show_module(scene.Catalog.LAB_INDEX)
		suffix += "-lab"
		if "--puzzle" in args:
			var id=int(args[args.find("--puzzle")+1])
			for i in range(id-id%8): scene.chemistry_lab.state.records[i]={stars=3,moves=1}
			scene.chemistry_lab.open_puzzle(id)
			suffix+="-"+str(id)
		if "--solved" in args:
			var lab = scene.chemistry_lab
			preload("res://tests/organic_play.gd").deliver(lab)
			suffix += "-solved"
	if "--connect" in args or "--detective" in args:
		scene.show_module(scene.Catalog.DETECTIVE_INDEX)
		suffix += "-connect"
		var detective = scene.detective
		if "--round" in args:
			var level=int(args[args.find("--round")+1])-1
			if level: detective.state.best[level-1]={points=2400,stars=3}
			detective.open_level(level)
			detective.run_data().index=int(args[args.find("--round")+2])-1
			detective.render()
			suffix += "-"+str(level+1)
		if "--clues" in args:
			if detective.state.active<0: detective.open_level(0)
			var edge=detective.current().edges[0]
			detective.attempt(edge[0],edge[1])
			suffix += "-clues"
		if "--solved" in args:
			preload("res://tests/organic_play.gd").solve(detective)
			suffix += "-solved"
	if "--dossier" in args:
		scene._open_investigation("--presentation" in args)
		suffix += "-dossier"
		if "--bonus" in args:
			scene.investigation._set_step(2)
			suffix += "-bonus"
	if "--reaction" in args:
		scene._open_investigation(false)
		scene._open_reaction()
		suffix += "-reaction"
		if "--solved" in args:
			scene.hydrogenation.open_sample(2)
			scene.hydrogenation.bond_picker.item_selected.emit(1)
			scene.hydrogenation.prediction_picker.select(2)
			scene.hydrogenation.prediction_picker.item_selected.emit(2)
			scene.hydrogenation.verify_button.pressed.emit()
			suffix += "-solved"
	if "--atlas" in args:
		scene._open_atlas()
		suffix += "-atlas"
		if "--atlas-c4h8" in args:
			scene.atlas.filter_picker.select(1)
			scene.atlas.filter_picker.item_selected.emit(1)
			scene.atlas.molecule_picker.item_selected.emit(2)
			suffix += "-c4h8"
	if "--startup" in args:
		current_scene = scene
		scene.preferences.reduced_motion = false
		scene._apply_motion()
		await create_timer(0.62).timeout
		suffix += "-startup"
	if "--timed" in args:
		scene.show_module(scene.Catalog.CHALLENGE_INDEX)
		suffix += "-timed"
		var challenge = scene.challenge
		if "--round" in args or "--review" in args or "--solved" in args:
			challenge.start_button.pressed.emit()
			suffix += "-round"
		if "--review" in args:
			for index in 3:
				challenge.choices[challenge.round_state.current_question().correct].pressed.emit()
				if index < 2:
					challenge.next_button.pressed.emit()
			suffix += "-review"
		if "--solved" in args:
			for _index in challenge.TimedRound.QUESTION_COUNT:
				challenge.choices[challenge.round_state.current_question().correct].pressed.emit()
				challenge.next_button.pressed.emit()
			suffix += "-solved"
	if "--progress" in args:
		scene.progress.record(scene.Progress.LAB, 1)
		scene.progress.record(scene.Progress.DETECTIVE, 1)
		scene.progress.record(scene.Progress.TIMED, 3)
		scene.show_progress()
		suffix += "-progress"
	if "--award" in args:
		scene._record_activity(scene.Progress.LAB, 1)
		suffix += "-award"
	await process_frame
	await process_frame
	if "--cards" in args: scene.scroller.scroll_vertical=9999
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://.tools/menu-preview%s.png" % suffix)
	DirAccess.remove_absolute(scene.preferences.path)
	if error != OK:
		push_error("Captura meniului a eșuat: %d" % error)
		quit(1)
	else:
		quit()
