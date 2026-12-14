extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene.preferences.path = ""
	scene.sections[1].pressed.emit()
	var grid = scene.play_menu
	var destinations = [scene.pairs,scene.builder,scene.detective,scene.chemistry_lab]
	for i in 4:
		var card = grid.get_child(i)
		assert(card.score.text.contains("0/10") and card.score.text.contains("★"))
		card.pressed.emit()
		assert(scene.current_page == destinations[i])
		scene.show_home()
	scene.progress.activity(scene.Catalog.ORGANIC,"chemical_connect",scene.rank).summary = [3,7]
	scene._refresh_games()
	assert(grid.get_child(2).score.text.contains("7/30"))
	for dimensions in [Vector2i(320,640),Vector2i(360,640),Vector2i(480,900),Vector2i(800,1000),Vector2i(1280,720)]:
		root.content_scale_size = dimensions
		root.size = dimensions
		for i in 8: await process_frame
		assert(grid.columns == (1 if dimensions.x == 320 else 2))
		assert(grid.size.x <= dimensions.x - 48)
		for card in grid.get_children():
			assert(card.padding.size.y <= card.size.y + 1)
			assert(card.preview.size.x <= card.size.x)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.tools/grid-%d.png" % dimensions.x)
	print("PASS: four organic destinations, scores and responsive grid")
	quit()
