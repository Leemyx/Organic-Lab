extends SceneTree

const Graph = preload("res://modules/molecule_builder/molecule_graph.gd")
const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const Chemistry = preload("res://modules/chemistry_lab/hydrogenation.gd")

func _initialize() -> void:
	call_deferred("_run")

func _check_structures() -> void:
	for index in Chemistry.MOLECULES.size():
		var graph := Graph.new()
		graph.add_atom("Cl", Vector2.ZERO)
		graph.remove_atom(0)
		for atom in 4:
			graph.add_atom("C", Vector2(0.2, 0.8) - Vector2(0.04, 0.2) * atom)
		var bonds: Array = Chemistry.MOLECULES[index].bonds
		for bond: Vector3i in bonds:
			graph.set_bond(4 - bond.x, 4 - bond.y, bond.z)
		var counts := Chemistry.hydrogen_counts(bonds)
		for atom in 4:
			for hydrogen in counts[atom]:
				graph.add_atom("H", Vector2(hydrogen, 0), 4 - atom)
		var result := Validator.evaluate(graph)
		assert(result.valid and result.formula == "C₄H₈")
		for candidate in Chemistry.MOLECULES.size():
			assert(Validator.matches(result, 6 + candidate) == (candidate == index))
		var restored := Graph.new()
		assert(restored.load_snapshot(graph.snapshot()))
		assert(restored.snapshot() == graph.snapshot() and restored.history.is_empty())
		var bad := graph.snapshot()
		bad.bonds.append(bad.bonds[0])
		assert(not restored.load_snapshot(bad) and restored.snapshot() == graph.snapshot())
		var double_bond := 1 if index == 1 else 0
		var products := Chemistry.product_bonds(bonds, double_bond)
		if index == 3:
			assert(products.is_empty())
		else:
			var product_hydrogens := Chemistry.hydrogen_counts(products)
			var endpoints: Vector3i = bonds[double_bond]
			for atom in 4:
				assert(product_hydrogens[atom] - counts[atom] == int(atom in [endpoints.x, endpoints.y]))
			assert(Chemistry.product_bonds(bonds, (double_bond + 1) % 3).is_empty())

func _choose(case_page: Control, indices: Array) -> void:
	for index in indices:
		case_page.choices[index].button_pressed = true
		case_page.choices[index].pressed.emit()
	case_page.verify_button.pressed.emit()

func _run() -> void:
	_check_structures()
	var path := "user://dossier_test_%d.cfg" % OS.get_process_id()
	var main_scene = load("res://scenes/main.tscn")
	var scene = main_scene.instantiate()
	scene.progress.path = path
	root.add_child(scene)
	scene._select_grade(11)
	scene._enter_course()
	TranslationServer.set_locale("ro")
	scene.preferences.reduced_motion = true
	scene._apply_motion()
	scene._open_investigation(true)
	var case_page = scene.investigation
	for index in 3:
		assert(case_page.step == index and not case_page.verify_button.disabled)
		case_page.verify_button.pressed.emit()
		case_page.advance_button.pressed.emit()
	assert(case_page.step == 3 and scene.notebook.case_step == 0 and scene.progress.total_stars() == 0)
	scene._open_investigation(false)
	_choose(case_page, [0])
	assert(not case_page.verified)
	_choose(case_page, [1, 2, 3])
	assert(case_page.verified)
	case_page.workshop_button.pressed.emit()
	assert(scene.builder.visible and scene.builder.board_id() == "but_2_ene")
	scene.builder.graph.add_atom("H", Vector2(0.1, 0.2), 0)
	scene.builder.back_requested.emit()
	assert(case_page.visible and case_page.verified and scene.notebook.last_activity == "case")
	case_page.advance_button.pressed.emit()
	assert(case_page.step == 1 and scene.notebook.case_step == 1)
	case_page.reaction_button.pressed.emit()
	var lab = scene.hydrogenation
	assert(lab.visible and lab.picker.selected == 1)
	lab.prediction_picker.select(1)
	lab.prediction_picker.item_selected.emit(1)
	lab.bond_picker.item_selected.emit(1)
	lab.verify_button.pressed.emit()
	assert(not lab.done)
	lab.bond_picker.item_selected.emit(2)
	lab.verify_button.pressed.emit()
	assert(lab.done and lab.diagram.progress == 1.0 and "H 8 + 2 → 10" in lab.balance.text)
	lab.open_sample(2)
	lab.bond_picker.item_selected.emit(1)
	lab.prediction_picker.select(2)
	lab.prediction_picker.item_selected.emit(2)
	lab.verify_button.pressed.emit()
	assert(lab.done and "2-metilpropan" in lab.outcome.text)
	lab.back_requested.emit()
	_choose(case_page, [0, 1])
	assert(case_page.verified)
	case_page.advance_button.pressed.emit()
	_choose(case_page, [2])
	assert(case_page.verified)
	case_page.advance_button.pressed.emit()
	case_page.notes.text = "Rămân două poziții ale dublei."
	case_page.notes.text_changed.emit()
	scene.show_home()
	assert(scene.progress.stars_for(scene.Progress.DOSSIER) == 1)
	scene.free()

	var reopened = main_scene.instantiate()
	reopened.progress.path = path
	root.add_child(reopened)
	reopened._continue_activity()
	assert(reopened.investigation.visible and reopened.investigation.step == 3)
	assert(reopened.investigation.notes.text == "Rămân două poziții ale dublei.")
	reopened.builder.open_board("but_2_ene")
	assert(reopened.builder.graph.composition().get("H", 0) == 1)
	reopened.show_home()
	reopened.notebook_timer.stop()
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(reopened.notebook.path)
	print("PASS: structural isomers, atom conservation, hypotheses, presentation, reaction and persisted notebook")
	quit()
