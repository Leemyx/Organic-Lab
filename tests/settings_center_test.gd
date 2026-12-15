extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var tmp=DirAccess.create_temp("lab-settings")
	var dir=tmp.get_current_dir()+"/"
	var scene=load("res://scenes/main.tscn").instantiate()
	scene.preferences.path=dir+"preferences.cfg"
	scene.progress.path=dir+"progress.cfg"
	root.add_child(scene)
	scene.chemistry_lab.folder=dir
	scene.detective.folder=dir
	var center=scene.settings_page
	var transfer=center.transfer
	transfer.backup_path=dir+"backup.json"
	scene.show_settings()
	for dim in [Vector2i(360,640),Vector2i(900,700)]:
		root.size=dim
		root.content_scale_size=dim
		for i in 6:
			center.select(i)
			for j in 5: await process_frame
			assert(center.size.x<=dim.x-48)
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://.tools/settings-%d-%d.png"%[dim.x,i])
	var cancelled=[true]
	center.confirm("Resetează toate datele",func(): cancelled[0]=false)
	await process_frame
	var popup=center.get_child(-1)
	assert(popup is PopupPanel and popup.visible)
	popup.hide()
	await process_frame
	assert(cancelled[0])
	center.select(0)
	center.choose("emerald",true)
	center.choose("waves",false)
	center.change("master",35)
	center.change("music",true)
	assert(center.music.stream!=null)
	center.change("mute",true)
	assert(not center.music.playing)
	center.change("performance",1)
	assert(not scene.backdrop.visible and not scene.hero_art.motion)
	var restored=scene.Preferences.new()
	restored.path=scene.preferences.path
	assert(restored.load_preferences()==OK and restored.options.master==35 and restored.home_animation=="waves")
	scene.progress.record("world0",2)
	scene.progress.school.course_7_0=7
	scene.notebook.notes="Test ă"
	scene.notebook.dirty=true
	var graph=transfer.Graph.new()
	graph.add_atom("C",Vector2(0.123,0.456))
	scene.notebook.boards.sandbox=graph.snapshot()
	scene._domain("inorganic")
	for i in 6:
		scene.adventure.show_levels(i)
		scene.adventure.begin_game(0)
	scene.detective.start(0)
	scene.detective.open_level(0)
	scene.chemistry_lab.start(0)
	scene.chemistry_lab.open_puzzle(0)
	scene.preferences.display.themes.append("aurora")
	scene.preferences.display.animations.append("water")
	var text=transfer.export_text(scene)
	assert(text!="")
	assert(not transfer.parse("{}"))
	assert(not transfer.parse(text.replace("Test ă","altered")))
	assert(transfer.parse(text))
	assert(transfer.incoming.preferences.display.themes==["aurora"])
	var legacy=JSON.parse_string(text)
	legacy.data.preferences.erase("display")
	for key in scene.Preferences.MOTION: legacy.data.preferences.options.erase(key)
	legacy.sha256=JSON.stringify(legacy.data,"",true,true).sha256_text()
	assert(transfer.parse(JSON.stringify(legacy,"",true,true)))
	assert(transfer.parse(text))
	assert(transfer.incoming.notebook.boards.sandbox.atoms.values()[0].position is Vector2)
	assert(transfer.incoming.organic.size()==2)
	assert(transfer.apply(scene,0))
	var result=scene.Progress.new()
	result.path=scene.progress.path
	result.load_progress()
	assert(result.school.course_7_0==7 and result.xp()==50)
	assert(transfer.apply(scene,2))
	result=scene.Progress.new()
	result.path=scene.progress.path
	result.load_progress()
	assert(result.school.is_empty() and result.xp()==50)
	assert(transfer.apply(scene,1))
	result=scene.Progress.new()
	result.path=scene.progress.path
	result.load_progress()
	assert(result.school.course_7_0==7 and result.xp()==0)
	scene.progress.record("world0",3)
	assert(transfer.apply(scene,4))
	result=scene.Progress.new()
	result.path=scene.progress.path
	result.load_progress()
	assert(result.xp()==75)
	assert(transfer.apply(scene,5))
	assert(transfer.parse(FileAccess.get_file_as_string(transfer.backup_path)))
	assert(transfer.incoming.stars.world0==3)
	assert(transfer.apply(scene,3))
	assert(not FileAccess.file_exists(transfer.backup_path))
	print("PASS: settings categories, profiles, audio, persistence, transfer, merge and isolated resets")
	quit()
