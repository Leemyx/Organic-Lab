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
	check(not Validator.evaluate(ring).valid and "ciclică" in Validator.evaluate(ring).message, "Do not classify cyclopropane as alkene")
	var diene = make_molecule(3, [[0, 1, 2], [1, 2, 2]], [2, 0, 2])
	check(not Validator.evaluate(diene).valid, "Do not classify diene as alkyne from formula")
	var hydrogen = Graph.new()
	hydrogen.add_atom("H", Vector2.ZERO)
	hydrogen.add_atom("H", Vector2.ONE)
	hydrogen.set_bond(0, 1, 1)
	check(not Validator.evaluate(hydrogen).valid, "Hydrogen alone is not hydrocarbon")
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	scene.preferences.reduced_motion = true
	scene.show_module(0)
	var builder = scene.builder
	# Populate the real UI model using public edit operations.
	builder.graph.add_atom("C", Vector2(0.5, 0.5))
	for position in [Vector2(0.5, 0.1), Vector2(0.15, 0.5), Vector2(0.85, 0.5), Vector2(0.5, 0.9)]:
		var id: int = builder.graph.add_atom("H", position)
		builder.graph.set_bond(0, id, 1)
	builder.challenge_picker.select(1)
	builder.challenge_picker.item_selected.emit(1)
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 1 and builder.result_label.visible, "Challenge success and reward")
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 1, "No duplicate reward")
	builder.challenge_picker.select(2)
	builder.challenge_picker.item_selected.emit(2)
	builder.verify_button.pressed.emit()
	check(builder.solved.size() == 1 and "cere" in builder.result_label.text, "Wrong target feedback")
	builder.graph.remove_atom(1)
	check(not builder.result_label.visible, "Editing invalidates old validation display")
	await process_frame
	await process_frame
	print("PASS: methane/ethane/ethene/ethyne, disconnected/incomplete/cyclic/diene rejection, challenges and unique rewards" if failures == 0 else "FAIL: %d" % failures)
	quit(1 if failures else 0)
