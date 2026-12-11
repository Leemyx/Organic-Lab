extends SceneTree
const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func make_molecule(carbon_count: int, carbon_bonds: Array, hydrogens_per_carbon: Array) -> RefCounted:
	var graph = Graph.new()
	for i in carbon_count:
		graph.add_atom("C", Vector2(0.3 + i * 0.3, 0.5))
	for bond in carbon_bonds:
		graph.set_bond(bond[0], bond[1], bond[2])
	for carbon in carbon_count:
		for h in hydrogens_per_carbon[carbon]:
			var id: int = graph.add_atom("H", Vector2.ZERO)
			graph.set_bond(carbon, id, 1)
	return graph

func _run() -> void:
	var methane = make_molecule(1, [], [4])
	var ethane = make_molecule(2, [[0, 1, 1]], [3, 3])
	var ethene = make_molecule(2, [[0, 1, 2]], [2, 2])
	var ethyne = make_molecule(2, [[0, 1, 3]], [1, 1])
	for fixture in [[methane, "CH₄", "alcan", 0], [ethene, "C₂H₄", "alchenă", 1], [ethyne, "C₂H₂", "alchină", 2]]:
		var result := Validator.evaluate(fixture[0])
		check(result.valid and result.formula == fixture[1] and result.family == fixture[2], "Known molecule classification")
		check(Validator.matches(result, fixture[3]), "Known challenge match")
		check(not Validator.matches(result, (fixture[3] + 1) % 3), "Reject wrong target")
	check(Validator.evaluate(ethane).formula == "C₂H₆", "Ethane formula")
	check(not Validator.evaluate(Graph.new()).valid, "Empty board")
	var incomplete = make_molecule(1, [], [3])
	check(not Validator.evaluate(incomplete).valid, "Incomplete valence")
	var disconnected = make_molecule(2, [], [4, 4])
	check(not Validator.evaluate(disconnected).valid, "Two separate valid methane fragments")
	var ring = make_molecule(3, [[0, 1, 1], [1, 2, 1], [2, 0, 1]], [2, 2, 2])
	check(Validator.evaluate(ring).valid and Validator.evaluate(ring).family == "cicloalcan", "Classify cyclopropane from connectivity, not just formula")
	var diene = make_molecule(3, [[0, 1, 2], [1, 2, 2]], [2, 0, 2])
	check(not Validator.evaluate(diene).valid, "Do not classify diene as alkyne from formula")
	var hydrogen = Graph.new()
	hydrogen.add_atom("H", Vector2.ZERO)
	hydrogen.add_atom("H", Vector2.ONE)
	hydrogen.set_bond(0, 1, 1)
	check(Validator.evaluate(hydrogen).formula == "H₂" and not Validator.matches(Validator.evaluate(hydrogen), 0), "Hydrogen is a valid neutral structure outside the hydrocarbon missions")
	var water = Graph.new()
	water.add_atom("O", Vector2(0.5, 0.5))
	water.add_atom("H", Vector2(0.25, 0.5), 0)
	water.add_atom("H", Vector2(0.75, 0.5), 0)
	check(water.add_atom("H", Vector2.ZERO, 0) == -1, "O accepts only two single bonds")
	check(Validator.evaluate(water).formula == "H₂O", "Oxygen is included in the molecular formula")
	var methyl_chloride = make_molecule(1, [], [3])
	var chlorine: int = methyl_chloride.add_atom("Cl", Vector2.ONE, 0)
	check(chlorine >= 0 and not methyl_chloride.set_bond(0, chlorine, 2), "Chlorine does not accept a double bond")
	check(Validator.evaluate(methyl_chloride).formula == "CH₃Cl" and not Validator.matches(Validator.evaluate(methyl_chloride), 0), "Heteroatoms do not count as H or pass a hydrocarbon challenge")
	var ammonia = Graph.new()
	ammonia.add_atom("N", Vector2(0.5, 0.5))
	for i in 3:
		ammonia.add_atom("H", Vector2(i, 0.2), 0)
	check(ammonia.add_atom("H", Vector2.ONE, 0) == -1 and Validator.evaluate(ammonia).valid, "Neutral nitrogen accepts three bonds and rejects a fourth")
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene.preferences.reduced_motion = true
	scene.show_module(0)
	var builder = scene.builder
	builder.sandbox.add_atom("O", Vector2(0.5, 0.5))
	builder.canvas.pan_by(Vector2(120, 70))
	builder.canvas.zoom_at(0.8, builder.canvas.size * 0.5)
	var sandbox_center: Vector2 = builder.canvas.center_world
	builder.missions_tab.pressed.emit()
	check(builder.graph.atoms.size() == 1 and builder.graph.atoms[0].element == "C", "Methane opens with a starter carbon")
	for position in [Vector2(0.5, 0.1), Vector2(0.15, 0.5), Vector2(0.85, 0.5), Vector2(0.5, 0.9)]:
		var id: int = builder.graph.add_atom("H", position)
		builder.graph.set_bond(0, id, 1)
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 1 and builder.result_label.visible, "Challenge success and reward")
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 1, "No duplicate reward")
	builder.challenge_picker.item_selected.emit(1)
	check(builder.graph.atoms.size() == 2 and builder.graph.bonds[0].order == 1, "Ethene opens a different board with a single bond")
	check("C=C 0/1" in builder.mission_progress.text and "H₂C=CH₂" in builder.mission_title.text, "Ethene shows its target and current progress")
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 1 and "incompletă" in builder.result_label.text, "Incomplete ethene gives feedback")
	builder.graph.set_bond(0, 1, 2)
	check(not builder.result_label.visible, "Editing invalidates old validation display")
	check("C=C 1/1" in builder.mission_progress.text, "Checklist responds to bond edits")
	builder.clear_button.pressed.emit()
	check(builder.graph.bonds[0].order == 1, "Restart restores the starter")
	builder.undo_button.pressed.emit()
	check(builder.graph.bonds[0].order == 2, "Undo operates on the active mission")
	for carbon in [0, 1]:
		for side in [0.25, 0.75]:
			builder.graph.add_atom("H", Vector2(0.25 + carbon * 0.5, side), carbon)
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 2 and "rezolvată" in builder.result_label.text, "Ethene is solvable from its starter graph")
	builder.challenge_picker.item_selected.emit(2)
	check(builder.graph.bonds[0].order == 2 and "C≡C 0/1" in builder.mission_progress.text, "Ethyne has a distinct starter and target")
	builder.challenge_picker.item_selected.emit(0)
	check(builder.graph.atoms.size() == 5, "Switching missions preserves each draft")
	for mission in [[3, [3, 3]], [4, [3, 2, 3]], [5, [3, 1, 2]]]:
		var index: int = mission[0]
		var target := Validator.TARGETS[index]
		builder.challenge_picker.item_selected.emit(index)
		check(builder.graph.atoms.size() == target.carbon and builder.graph.bonds.size() == target.starter.size(), "New mission creates the full starter chain")
		if index == 5:
			builder.graph.set_bond(1, 2, 2)
		for carbon in target.carbon:
			for hydrogen_index in mission[1][carbon]:
				builder.graph.add_atom("H", Vector2(0.2 * carbon, 0.2 * hydrogen_index), carbon)
		builder.verify_button.pressed.emit()
		check(builder.solved.has(index) and target.formula in builder.result_label.text, "New mission accepts its complete structure")
	builder.sandbox_tab.pressed.emit()
	check(builder.graph.atoms.size() == 1 and builder.graph.atoms[0].element == "O", "Sandbox draft is independent")
	check(builder.canvas.center_world.is_equal_approx(sandbox_center) and is_equal_approx(builder.canvas.zoom, 0.8), "Sandbox camera is restored when returning from missions")
	await process_frame
	await process_frame
	print("PASS: methane/ethane/ethene/ethyne, disconnected/incomplete/cyclic/diene rejection, challenges and unique rewards" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)
