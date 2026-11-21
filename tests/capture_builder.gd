extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	if "--small" in OS.get_cmdline_user_args():
		root.size = Vector2i(360, 640)
		root.content_scale_size = Vector2i(360, 640)
		scene.builder.apply_text_size(true)
	scene.preferences.reduced_motion = true
	scene.show_module(0)
	if "--ethene" in OS.get_cmdline_user_args():
		scene.builder.challenge_picker.item_selected.emit(1)
		await _save("-ethene")
		return
	if "--result" in OS.get_cmdline_user_args():
		scene.builder.show_missions()
	var graph = scene.builder.graph
	if graph.atoms.is_empty():
		graph.add_atom("C", Vector2(0.5, 0.5))
	for position in [Vector2(0.5, 0.1), Vector2(0.15, 0.5), Vector2(0.85, 0.5), Vector2(0.5, 0.9)]:
		var id: int = graph.add_atom("H", position)
		graph.set_bond(0, id, 1)
	if "--result" in OS.get_cmdline_user_args():
		scene.builder.verify()
	var suffix := "-small" if "--small" in OS.get_cmdline_user_args() else ""
	if "--result" in OS.get_cmdline_user_args():
		suffix += "-result"
	await _save(suffix)

func _save(suffix: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://.tools/builder-preview%s.png" % suffix)
	quit(0 if error == OK else 1)
