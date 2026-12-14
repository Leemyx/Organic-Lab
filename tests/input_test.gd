extends SceneTree
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func click_at(point: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = point
	move.global_position = point
	root.push_input(move, true)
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
	var game_dir=DirAccess.create_temp("organic-games")
	scene.chemistry_lab.folder=game_dir.get_current_dir()
	scene.detective.folder=game_dir.get_current_dir()
	scene.preferences.sound_enabled = true
	scene.preferences.reduced_motion = true
	scene._apply_motion()
	await process_frame
	await process_frame
	await _click_scrolled(scene.scroller, scene.grade_buttons[1])
	await _click_scrolled(scene.scroller, scene.course_action)
	check(scene.adventure.visible and scene.adventure.course_grade == 8, "Grade VIII opens the inorganic map")
	await _test_inorganic(scene)
	scene._go_back()
	await _click_scrolled(scene.scroller, scene.grade_buttons[4])
	await _click_scrolled(scene.scroller, scene.course_action)
	check(scene.organic.is_visible_in_tree() and not scene.adventure.visible, "Grade XI opens organic lessons")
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
	wheel.pressed = false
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
	if canvas.selected != 0:
		await click_at(canvas.global_position + canvas.atom_position(0))
	check(canvas.selected == 0 and not board.delete_selected.disabled, "Tapping an atom enables direct deletion")
	var snapshot: Dictionary = board.graph.snapshot()
	await _click_scrolled(scene.scroller, board.delete_selected)
	check(not board.graph.atoms.has(0), "Delete removes the selected atom")
	check(board.delete_selected.disabled, "Deletion clears the selection (selected %d)" % canvas.selected)
	await _click_scrolled(scene.scroller, board.undo_button)
	check(board.graph.snapshot() == snapshot, "Undo restores the atom and its bonds")
	await _test_lab(scene)
	await _test_detective(scene)
	await _test_dossier(scene)
	await _test_atlas(scene)
	await _test_challenge(scene)
	scene.sound_player.stop()
	await create_timer(0.1).timeout
	print("PASS: viewport input for the builder, atlas, labs, investigations and timed challenges" if failures == 0 else "FAIL: %d" % failures)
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
	await _click_scrolled(scene.scroller, lab.level_buttons[0])
	await _click_scrolled(scene.scroller,lab.puzzle_buttons[0])
	for frame in 4:
		await process_frame
		scene.scroller.ensure_control_visible(lab.tools["H"])
	await process_frame
	var start:Vector2=lab.tools["H"].get_global_rect().get_center()
	var end:Vector2=lab.board.get_global_transform_with_canvas()*lab.board.point(0)
	var drag=InputEventMouseButton.new()
	drag.button_index=MOUSE_BUTTON_LEFT
	drag.position=start
	drag.global_position=start
	drag.pressed=true
	root.push_input(drag,true)
	for step in range(1,6):
		var move=InputEventMouseMotion.new()
		move.position=start.lerp(end,step/5.0)
		move.global_position=move.position
		move.relative=(end-start)/5
		move.button_mask=MOUSE_BUTTON_MASK_LEFT
		root.push_input(move,true)
		await process_frame
	drag.pressed=false
	drag.position=end
	drag.global_position=end
	root.push_input(drag,true)
	await process_frame
	check(lab.board.frozen and 0 in lab.state.records,"Drag H to carbon")
	lab.open_puzzle(0)
	for frame in 4: await process_frame
	var location=lab.board.get_global_transform_with_canvas()*lab.board.targets[0][1]
	var tap=InputEventScreenTouch.new()
	tap.position=location
	tap.pressed=true
	root.push_input(tap,true)
	await process_frame
	tap.pressed=false
	root.push_input(tap,true)
	await process_frame
	check(lab.board.frozen,"Touch a free slot to repair methane")
	check(scene.sound_player.stream == scene.CORRECT_SOUND, "Repair plays feedback")

func _test_detective(scene: Control) -> void:
	scene.preferences.large_text = true
	scene._apply_text_size()
	scene.show_home()
	var scroller: ScrollContainer = scene.scroller
	var entry: Button = scene.module_buttons[scene.Catalog.DETECTIVE_INDEX]
	await _click_scrolled(scroller, entry)
	var detective = scene.detective
	check(detective.visible, "Connections opens on a narrow screen")
	await _click_scrolled(scroller, detective.levels[0])
	for delay in 4: await process_frame
	var board=detective.board
	var edges=detective.current().edges
	var pair=func(i,side):
		return board.get_global_transform_with_canvas()*board.card(Vector2i(side,edges[i][side])).get_center()
	await click_at(pair.call(0,0))
	await click_at(pair.call(1,1))
	check(board.wrong!=board.NONE and board.solved.is_empty(),"Incorrect pair flashes red")
	await click_at(pair.call(0,1))
	await click_at(pair.call(0,0))
	check(board.solved.size()==1,"Tap in reverse order")
	for i in [1,2]:
		var down=InputEventMouseButton.new() if i==1 else InputEventScreenTouch.new()
		if i==1: down.button_index=MOUSE_BUTTON_LEFT
		down.pressed=true
		down.position=pair.call(i,0)
		root.push_input(down,true)
		await process_frame
		var move=InputEventMouseMotion.new() if i==1 else InputEventScreenDrag.new()
		if i==1: move.button_mask=MOUSE_BUTTON_MASK_LEFT
		move.position=pair.call(i,1)
		move.relative=move.position-down.position
		root.push_input(move,true)
		await process_frame
		down.pressed=false
		down.position=move.position
		root.push_input(down,true)
		await process_frame
		check(board.solved.size()==i+1,"Mouse or touch drag "+str(i))
	for side in 2:
		var tap=InputEventScreenTouch.new()
		tap.position=pair.call(3,side)
		tap.pressed=true
		root.push_input(tap,true)
		await process_frame
		tap.pressed=false
		root.push_input(tap,true)
		await process_frame
	check(detective.complete(),"Touch taps complete the round")
	var old=board.socket(Vector2i(1,0))
	root.content_scale_size=Vector2i(560,820)
	root.size=Vector2i(560,820)
	for frame in 5: await process_frame
	check(board.socket(Vector2i(1,0)).x>old.x and board.solved.size()==4,"Lines follow resized cards")
	root.content_scale_size=Vector2i(360,640)
	root.size=Vector2i(360,640)
	await process_frame

func _test_dossier(scene: Control) -> void:
	scene._open_investigation(false)
	var case_page = scene.investigation
	for choice in case_page.choices:
		await _click_scrolled(scene.scroller, choice)
	await _click_scrolled(scene.scroller, case_page.verify_button)
	check(case_page.verified, "Case accepts all formula-compatible structures through viewport input")
	await _click_scrolled(scene.scroller, case_page.advance_button)
	await _click_scrolled(scene.scroller, case_page.reaction_button)
	var lab = scene.hydrogenation
	var diagram = lab.diagram
	scene.scroller.ensure_control_visible(diagram)
	await process_frame
	var points: PackedVector2Array = diagram._points()
	await click_at(diagram.global_position + points[1].lerp(points[2], 0.5))
	check(lab.selected == 1, "Tapping a double bond selects it through the scrolling viewport")
	lab.prediction_picker.select(1)
	lab.prediction_picker.item_selected.emit(1)
	await _click_scrolled(scene.scroller, lab.verify_button)
	check(lab.done and lab.diagram.progress == 1.0, "Hydrogenation verifies and honors reduced motion")
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(case_page.visible and case_page.step == 1, "Android back returns to the same clue")

func _test_atlas(scene: Control) -> void:
	scene.show_home()
	scene._open_atlas()
	var atlas = scene.atlas
	check(atlas.visible and atlas.size.x <= 312, "Atlas opens through the menu and fits a small viewport")
	atlas.filter_picker.select(1)
	atlas.filter_picker.item_selected.emit(1)
	check(atlas.molecule_picker.item_count == 4, "The C₄H₈ filter lists all four structures from the dossier")
	atlas.molecule_picker.item_selected.emit(1)
	check(atlas.selected_id == "but_2_ene", "Selecting the second isomer updates the compound diagram")
	scene.scroller.ensure_control_visible(atlas.diagram)
	await process_frame
	await process_frame
	var center: Vector2 = atlas.diagram.get_global_rect().get_center()
	await click_at(center)
	check(atlas.diagram.selected_order == 2, "Tapping the middle of but-2-ene reads the double bond")
	await _click_scrolled(scene.scroller, atlas.workshop_button)
	check(scene.builder.visible and scene.builder.board_id() == "but_2_ene", "Atlas opens the matching editable mission")
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(atlas.visible and atlas.selected_id == "but_2_ene" and atlas.diagram.selected_order == 2, "Back returns to the same compound and selected bond")
	check(scene.notebook.last_activity == "board:but_2_ene", "The linked board is available from Continue")

func _click_scrolled(scroller: ScrollContainer, control: Control) -> void:
	# Text wrapping can update the scroll range after a page becomes visible.
	for _attempt in 4:
		await process_frame
		scroller.ensure_control_visible(control)
		await RenderingServer.frame_post_draw
		var center := control.get_global_rect().get_center()
		if scroller.get_global_rect().has_point(center):
			await click_at(center)
			return
	check(false, "The requested control did not scroll into view")

func _test_challenge(scene: Control) -> void:
	scene.show_home()
	var scroller: ScrollContainer = scene.scroller
	scene.show_module(scene.Catalog.CHALLENGE_INDEX)
	var challenge = scene.challenge
	check(challenge.intro.is_visible_in_tree(), "Timed challenges open through the menu")
	if not challenge.intro.is_visible_in_tree():
		return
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

func _test_inorganic(scene):
	var w=scene.adventure
	await _click_scrolled(scene.scroller,w.menu_keys[0])
	check(w.level_keys.size()==10,"Interactive activity card opens levels")
	await _click_scrolled(scene.scroller,w.level_keys[0])
	for i in 4: await process_frame
	var value=w.task.remaining[0]
	var zone=w.task.cards[value]
	var start=w.items[value].get_global_rect().get_center()
	var end=w.bins[zone].get_global_rect().get_center()
	var press=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.pressed=true
	press.position=start
	press.global_position=start
	root.push_input(press,true)
	for i in range(1,6):
		var move=InputEventMouseMotion.new()
		move.position=start.lerp(end,i/5.0)
		move.global_position=move.position
		move.relative=(end-start)/5
		move.button_mask=MOUSE_BUTTON_MASK_LEFT
		root.push_input(move,true)
		await process_frame
	press.pressed=false
	press.position=end
	press.global_position=end
	root.push_input(press,true)
	await process_frame
	check(value in w.task.placed,"Formula drag to bin")
	w.show_levels(1)
	w.begin_game(0)
	for i in 4: await process_frame
	var answer=w.task.answers[1][0]
	for control in [w.items[answer],w.bins[1]]:
		scene.scroller.ensure_control_visible(control)
		await process_frame
		for down in [true,false]:
			var event=InputEventScreenTouch.new()
			event.pressed=down
			event.position=control.get_global_rect().get_center()
			Input.parse_input_event(event)
			await process_frame
		await RenderingServer.frame_post_draw
		await process_frame
	check(w.task.done,"Touch places a compound in the chain")
	w.show_levels(2)
	w.begin_game(0)
	while w.task.shown<w.task.clues.size(): w.reveal_clue()
	var other=w.task.choices.filter(func(s): return s!=w.task.target)[0]
	await _click_scrolled(scene.scroller,w.items[other])
	check(other in w.task.out,"Elimination")
	w.show_levels(3)
	w.begin_game(0)
	await _click_scrolled(scene.scroller,w.items.minus)
	check(w.task.minus==1,"Add an ion")
	w.show_levels(4)
	w.begin_game(0)
	var step=w.Chem.route(w.task)[1]
	await _click_scrolled(scene.scroller,w.items[step])
	check(w.task.track.size()==2,"Path movement")
	w.show_levels(5)
	w.begin_game(0)
	await _click_scrolled(scene.scroller,w.items[2])
	check(w.weight_sum()==2,"Weight added")
	w.map_page()
