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
	scene.progress.path = ""
	root.add_child(scene)
	scene.preferences.sound_enabled = true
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
	canvas.set_tool("3")
	await click_at(origin + Vector2(150, 90))
	check(scene.builder.graph.bonds[0].order == 3, "Change the order by tapping the middle of a bond")
	# A placed atom can be dragged without switching to the Move tool.
	canvas.set_tool("C")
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
	canvas.set_tool("C")
	await click_at(origin + Vector2(90, 200))
	canvas.set_tool("H")
	await click_at(origin + Vector2(145, 130))
	check(scene.builder.graph.atoms.size() == 4 and scene.builder.graph.bonds.size() == 2, "Add H directly to the selected C")
	await click_at(origin + Vector2(80, 80))
	check(scene.builder.graph.atoms.size() == 4, "A full anchor rejects added atoms without leaving a fragment")
	scene.builder.graph.undo()
	check(scene.builder.graph.atoms.size() == 3 and scene.builder.graph.bonds.size() == 1, "Undo a connected atom in one step")
	scene.builder.graph.redo()
	check(scene.builder.graph.atoms.size() == 4 and scene.builder.graph.bonds.size() == 2, "Redo restores atom and bond")
	scene.builder.graph.undo()
	canvas.set_tool("C")
	await click_at(origin + Vector2(90, 200))
	await click_at(origin + Vector2(90, 200))
	await click_at(origin + Vector2(80, 80))
	check(scene.builder.graph.atoms.size() == 4 and scene.builder.graph.redo_history.is_empty(), "A new action clears redo history")
	var focus := Vector2(170, 160)
	var world_anchor: Vector2 = canvas.local_to_world(focus)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.position = origin + focus
	wheel.pressed = true
	root.push_input(wheel, true)
	await process_frame
	check(canvas.zoom < 1.0 and canvas.world_to_local(world_anchor).distance_to(focus) < 0.1, "Wheel zoom keeps the pointed world location anchored")
	var board = scene.builder
	board.tools.pan.pressed.emit()
	var before: Vector2 = canvas.atom_position(0)
	press.position = origin + Vector2(50, 130)
	press.pressed = true
	root.push_input(press, true)
	motion.position = origin + Vector2(265, 130)
	root.push_input(motion, true)
	press.position = motion.position
	press.pressed = false
	root.push_input(press, true)
	await process_frame
	check(canvas.atom_position(0).is_equal_approx(before + Vector2(215, 0)) and board.graph.atoms.size() == 4, "Drag in Pan mode moves the camera without editing atoms")
	board.tools.O.pressed.emit()
	await click_at(origin + Vector2(45, 160))
	check(board.graph.atoms.size() == 5 and board.graph.atoms[4].element == "O" and board.graph.atoms[4].position.x < 0.0, "Build with a new element beyond the original board")
	canvas.frame_atoms()
	check(Rect2(Vector2.ZERO, canvas.size).has_point(canvas.atom_position(4)), "Center brings expanded structure back into view")
	await _test_lab(scene)
	await _test_detective(scene)
	await _test_challenge(scene)
	scene.sound_player.stop()
	await create_timer(0.1).timeout
	print("PASS: viewport input for the builder, methane lab, detective and timed challenges" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)

func _test_lab(scene: Control) -> void:
	root.content_scale_size = Vector2i(360, 640)
	root.size = Vector2i(360, 640)
	scene.chemistry_lab.set_motion(false)
	scene.show_home()
	await process_frame
	await process_frame
	var entry: Button = scene.module_buttons[scene.Catalog.LAB_INDEX]
	scene.scroller.ensure_control_visible(entry)
	await process_frame
	await process_frame
	await click_at(entry.get_global_rect().get_center())
	var lab = scene.chemistry_lab
	check(lab.visible, "Lab is openable through the menu in a small viewport")
	await click_at(lab.increase_buttons[1].get_global_rect().get_center())
	await click_at(lab.increase_buttons[3].get_global_rect().get_center())
	scene.scroller.ensure_control_visible(lab.verify_button)
	await process_frame
	await process_frame
	await click_at(lab.verify_button.get_global_rect().get_center())
	check(lab.result.visible and lab.diagram.progress == 1.0, "Clicking the steppers and verify runs the lab")
	check(scene.sound_player.stream == scene.CORRECT_SOUND and scene.sound_player.playing, "Successful viewport input plays the correct sound")
	await process_frame
	await click_at(lab.phase_button.get_global_rect().get_center())
	check(lab.diagram.progress == 0.0, "The result scrolls into view and its compare button works")

func _test_detective(scene: Control) -> void:
	scene.preferences.large_text = true
	scene._apply_text_size()
	scene.show_home()
	var scroller: ScrollContainer = scene.scroller
	var entry: Button = scene.module_buttons[scene.Catalog.DETECTIVE_INDEX]
	await _click_scrolled(scroller, entry)
	var detective = scene.detective
	check(detective.visible, "Detective is openable through the menu in a small viewport")
	await _click_scrolled(scroller, detective.clue_button)
	check(detective.clue_labels[0].is_visible_in_tree(), "Clicking the clue reveals evidence")
	await _click_scrolled(scroller, detective.choices[0])
	await _click_scrolled(scroller, detective.verify_button)
	check(detective.feedback.is_visible_in_tree() and not detective.solved, "The straight chain gets retry feedback")
	await _click_scrolled(scroller, detective.choices[1])
	await _click_scrolled(scroller, detective.verify_button)
	check(detective.solved, "Clicking the branched candidate solves the case")
	await process_frame
	check(detective.feedback.get_global_rect().end.y <= scroller.get_global_rect().end.y + 1, "The solution scrolls into view")
	await _click_scrolled(scroller, detective.restart_button)
	check(not detective.solved and detective.clue_button.is_visible_in_tree(), "Restart reopens the case")

func _click_scrolled(scroller: ScrollContainer, control: Control) -> void:
	await process_frame
	await process_frame
	scroller.ensure_control_visible(control)
	await RenderingServer.frame_post_draw
	await click_at(control.get_global_rect().get_center())

func _test_challenge(scene: Control) -> void:
	scene.show_home()
	var scroller: ScrollContainer = scene.scroller
	await _click_scrolled(scroller, scene.module_buttons[scene.Catalog.CHALLENGE_INDEX])
	var challenge = scene.challenge
	check(challenge.intro.is_visible_in_tree(), "Timed challenges open through the menu")
	seed(36)
	await _click_scrolled(scroller, challenge.start_button)
	for index in range(challenge.TimedRound.QUESTION_COUNT):
		var correct: int = challenge.round_state.current_question().correct
		var selected := correct if index != 0 else (correct + 1) % 3
		await _click_scrolled(scroller, challenge.choices[selected])
		check(challenge.review.is_visible_in_tree(), "Clicking a choice reveals feedback")
		if index == 0:
			check(challenge.round_state.score == 0 and not challenge.is_processing(), "Wrong answers score zero and pause the clock for feedback")
		await process_frame
		check(challenge.next_button.get_global_rect().end.y <= scroller.get_global_rect().end.y + 1, "Continue is reachable after feedback")
		await _click_scrolled(scroller, challenge.next_button)
	check(challenge.result.is_visible_in_tree() and challenge.round_state.score == 50, "The round ends at the correct score through viewport clicks")
	await _click_scrolled(scroller, challenge.replay_button)
	check(challenge.play.is_visible_in_tree() and challenge.round_state.score == 0, "Replay starts a fresh round")
