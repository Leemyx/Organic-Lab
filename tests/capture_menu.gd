extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	root.add_child(load("res://scenes/main.tscn").instantiate())
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://.tools/menu-preview.png")
	if error != OK:
		push_error("Captura meniului a eșuat: %d" % error)
		quit(1)
	else:
		quit()
