extends SceneTree
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func click_at(point: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = pressed
		root.push_input(event, true)
		await process_frame

func _run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	scene.preferences.reduced_motion = true
	scene.show_module(0)
	await process_frame
	await process_frame
	var canvas = scene.builder.canvas
	scene.scroller.ensure_control_visible(canvas)
	await process_frame
	await process_frame
	var origin: Vector2 = canvas.global_position
	await click_at(origin + Vector2(90, 90))
	await click_at(origin + Vector2(210, 90))
	check(scene.builder.graph.atoms.size() == 2, "Viewport routes clicks to canvas through ScrollContainer")
	canvas.set_tool("2")
	await click_at(origin + Vector2(90, 90))
	await click_at(origin + Vector2(210, 90))
	check(scene.builder.graph.bonds.size() == 1, "Viewport routed bond selection")
	canvas.set_tool("move")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = origin + Vector2(90, 90)
	root.push_input(press, true)
	var motion := InputEventMouseMotion.new()
	motion.position = origin + Vector2(90, 200)
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion, true)
	press.pressed = false
	press.position = motion.position
	root.push_input(press, true)
	await process_frame
	check(canvas.atom_position(0).distance_to(Vector2(90, 200)) < 1, "Viewport routes dragging")
	canvas.set_tool("H")
	for pressed in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.index = 0
		touch.position = origin + Vector2(210, 230)
		touch.pressed = pressed
		Input.parse_input_event(touch)
		await process_frame
	check(scene.builder.graph.atoms.size() == 3, "Touch emulation creates exactly one atom")
	print("PASS: viewport input dispatch for placement, bonding, dragging and emulated touch" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)
