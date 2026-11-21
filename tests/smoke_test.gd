extends SceneTree
## Run with Godot --headless --path . --script tests/smoke_test.gd

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.home.visible)
	assert(not scene.details.visible)
	assert(scene.module_buttons.size() == 4)
	for index in 4:
		scene.module_buttons[index].pressed.emit()
		if index == 0:
			assert(scene.builder.visible and not scene.home.visible)
			scene.builder.back_requested.emit()
		elif index == scene.Catalog.LAB_INDEX:
			assert(scene.chemistry_lab.visible and not scene.home.visible and not scene.details.visible)
			scene.chemistry_lab.back_requested.emit()
		elif index == scene.Catalog.DETECTIVE_INDEX:
			assert(scene.detective.visible and not scene.home.visible and not scene.details.visible)
			scene.detective.back_button.pressed.emit()
		else:
			assert(scene.details.visible and not scene.home.visible)
			assert(scene.detail_title.text == scene.Catalog.MODULES[index].title)
			assert(not scene.detail_body.text.is_empty())
			scene.back_button.pressed.emit()
		assert(scene.home.visible and not scene.details.visible)
	scene.show_module(0)
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(scene.home.visible)
	for dimensions in [Vector2i(360, 640), Vector2i(480, 900), Vector2i(800, 1280), Vector2i(900, 480)]:
		root.content_scale_size = dimensions
		root.size = dimensions
		await process_frame
		await process_frame
		assert(scene.content.size.x <= dimensions.x)
	print("PASS: startup, module navigation, return buttons, Android back, responsive widths")
	quit()
