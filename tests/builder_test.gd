extends SceneTree
const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func click(canvas: Control, point: Vector2, pressed: bool = true) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = pressed
	canvas._gui_input(event)

func _run() -> void:
	var graph = Graph.new()
	var carbon: int = graph.add_atom("C", Vector2(0.5, 0.5))
	for index in 4:
		var hydrogen: int = graph.add_atom("H", Vector2.ZERO)
		check(graph.set_bond(carbon, hydrogen, 1), "Methane C-H bond")
	check(graph.used_valence(carbon) == 4, "Carbon valence")
	var extra: int = graph.add_atom("H", Vector2.ZERO)
	check(not graph.set_bond(carbon, extra, 1), "Reject fifth C bond")
	check(not graph.set_bond(1, extra, 1), "Reject second H bond")
	check(not graph.set_bond(carbon, carbon, 1), "Reject self bond")
	check(not graph.set_bond(carbon, 999, 1), "Reject missing atom")
	graph.remove_atom(carbon)
	check(graph.bonds.is_empty(), "Deletion removes incident bonds")
	graph.undo()
	check(graph.bonds.size() == 4 and graph.atoms.has(carbon), "Undo restores atom and bonds")
	graph.clear()
	graph.undo()
	check(graph.bonds.size() == 4, "Undo clear")
	var pair = Graph.new()
	pair.add_atom("C", Vector2.ZERO)
	pair.add_atom("C", Vector2.ONE)
	for order in [1, 2, 3, 1]:
		check(pair.set_bond(0, 1, order), "Change bond order")
		check(pair.bonds.size() == 1 and pair.used_valence(0) == order, "No duplicate bond")
	check(not pair.set_bond(0, 1, 4), "Reject unsupported order")
	pair.remove_bond(0)
	check(pair.bonds.is_empty(), "Remove bond")
	pair.undo()
	check(pair.bonds.size() == 1, "Undo bond deletion")
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	scene._select_grade(11)
	scene._enter_course()
	scene.preferences.reduced_motion = true
	scene.show_module(0)
	await process_frame
	await process_frame
	var builder = scene.builder
	var canvas = builder.canvas
	click(canvas, Vector2(90, 100))
	click(canvas, Vector2(210, 100))
	check(builder.graph.atoms.size() == 2, "Pointer places atoms")
	click(canvas, Vector2(90, 100))
	check(builder.graph.atoms.size() == 2, "Prevent overlap")
	builder.tools["2"].pressed.emit()
	click(canvas, Vector2(90, 100))
	click(canvas, Vector2(210, 100))
	check(builder.graph.bonds.size() == 1 and builder.graph.bonds[0].order == 2, "Pointer creates double bond")
	canvas.set_tool("C")
	click(canvas, Vector2(90, 100))
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(90, 210)
	canvas._gui_input(motion)
	click(canvas, motion.position, false)
	check(canvas.atom_position(0).distance_to(motion.position) < 1, "Pointer drag moves atom")
	builder.undo_button.pressed.emit()
	check(canvas.atom_position(0).distance_to(Vector2(90, 100)) < 1, "Undo move")
	scene.show_home()
	scene.show_module(0)
	check(builder.graph.atoms.size() == 2, "Board survives navigation")
	builder.apply_text_size(true)
	for dimensions in [Vector2i(360, 640), Vector2i(480, 900), Vector2i(800, 1280), Vector2i(900, 480)]:
		root.content_scale_size = dimensions
		root.size = dimensions
		await process_frame
		await process_frame
		check(canvas.size.x <= dimensions.x - 48, "Canvas fits viewport")
		check(builder.size.x <= dimensions.x - 48, "Builder large text fits")
	print("PASS: graph invariants, bond orders, undo, pointer placement/link/drag, navigation, responsive builder" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)
