extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	var small := "--small" in OS.get_cmdline_user_args()
	if small:
		root.size = Vector2i(360, 640)
		root.content_scale_size = Vector2i(360, 640)
		scene.preferences.large_text = true
		scene._apply_text_size()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var suffix := "-small" if small else ""
	var error := root.get_texture().get_image().save_png("res://.tools/menu-preview%s.png" % suffix)
	if error != OK:
		push_error("Captura meniului a eșuat: %d" % error)
		quit(1)
	else:
		quit()
