extends SceneTree
## Run with Godot --headless --path . --script tests/smoke_test.gd

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene._select_grade(11)
	scene._enter_course()
	await process_frame
	assert(not quit_on_go_back)
	assert(scene.home.visible)
	assert(not scene.challenge.visible)
	assert(scene.module_buttons.size() == 3 and scene.play_menu.get_child_count() == 4)
	for index in scene.module_buttons.size():
		scene.module_buttons[index].pressed.emit()
		if index == 0:
			assert(scene.builder.visible and not scene.home.visible)
			scene.builder.back_requested.emit()
		elif index == scene.Catalog.LAB_INDEX:
			assert(scene.chemistry_lab.visible and not scene.home.visible)
			scene.chemistry_lab.back_requested.emit()
		elif index == scene.Catalog.DETECTIVE_INDEX:
			assert(scene.detective.visible and not scene.home.visible)
			scene.detective.back_button.pressed.emit()
		assert(scene.home.visible and not scene.challenge.visible)
	scene.show_module(0)
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(scene.home.visible)
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	for dimensions in [Vector2i(360, 640), Vector2i(480, 900), Vector2i(800, 1280), Vector2i(900, 480)]:
		root.content_scale_size = dimensions
		root.size = dimensions
		await process_frame
		await process_frame
		assert(scene.content.size.x <= dimensions.x)
		if dimensions.y >= 640:
			assert(absf(scene.course_action.get_global_rect().end.y - (dimensions.y - 24)) < 4, str(scene.course_action.get_global_rect()))
	print("PASS: startup, module navigation, return buttons, Android back, responsive widths")
	quit()
