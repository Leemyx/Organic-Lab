extends SceneTree

const Lab = preload("res://modules/chemistry_lab/chemistry_lab.gd")
const Combustion = Lab.Combustion
const Diagram = Lab.ReactionDiagram

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(Combustion.atom_counts(Combustion.INITIAL, false) == Vector3i(1, 4, 2))
	assert(Combustion.atom_counts(Combustion.INITIAL, true) == Vector3i(1, 2, 3))
	assert(Combustion.atom_counts(Combustion.BALANCED, false) == Vector3i(1, 4, 4))
	assert(Combustion.atom_counts(Combustion.BALANCED, true) == Vector3i(1, 4, 4))
	assert(Combustion.equation(Combustion.BALANCED) == "CH₄ + 2O₂ → CO₂ + 2H₂O")
	assert(Diagram.ATOMS.size() == Diagram.REACTANTS.size() and Diagram.ATOMS.size() == Diagram.PRODUCTS.size())
	for bonds in [Diagram.REACTANT_BONDS, Diagram.PRODUCT_BONDS]:
		var valences := PackedInt32Array()
		valences.resize(Diagram.ATOMS.size())
		for bond: Vector3i in bonds:
			valences[bond.x] += bond.z
			valences[bond.y] += bond.z
		assert(valences == PackedInt32Array([4, 1, 1, 1, 1, 2, 2, 2, 2]))

	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene._select_grade(11)
	scene._enter_course()
	var lab: Lab = scene.chemistry_lab
	scene.preferences.path = "user://test_lab_preferences.cfg"
	scene._set_language(0)
	scene._set_motion(false)
	scene.module_buttons[scene.Catalog.LAB_INDEX].pressed.emit()
	assert(lab.visible and not scene.home.visible)
	assert(lab.intro.visible and not lab.simulation.visible and not lab.quiz.visible)
	lab.simulate_button.pressed.emit()
	assert(lab.simulation.visible and not lab.quiz_button.is_visible_in_tree())
	assert(lab.decrease_buttons[0].disabled and lab.atom_labels[2].text == "O  2 ≠ 3")
	lab.verify_button.pressed.emit()
	assert(lab.feedback.visible and not lab.result.visible)
	assert("≠" in lab.feedback.text)
	for index in 4:
		for step in (Combustion.BALANCED[index] * 2 - 1):
			lab.increase_buttons[index].pressed.emit()
	assert(lab.coefficients == Combustion.BALANCED * 2)
	assert(lab.increase_buttons[1].disabled and not lab.feedback.visible)
	lab.verify_button.pressed.emit()
	assert(lab.feedback.visible and "cel mai mic" in lab.feedback.text and not lab.result.visible)
	lab.reset_button.pressed.emit()
	assert(lab.coefficients == Combustion.INITIAL and not lab.feedback.visible)
	lab.increase_buttons[1].pressed.emit()
	lab.increase_buttons[3].pressed.emit()
	lab.verify_button.pressed.emit()
	assert(lab.result.visible and lab.showing_products)
	assert(is_zero_approx(lab.diagram.progress) and lab.reaction_tween.is_running())
	lab.reaction_tween.custom_step(1.2)
	assert(lab.diagram.progress == 1.0 and lab.phase_label.text == "Produși")
	lab.phase_button.pressed.emit()
	assert(lab.diagram.progress == 0.0 and lab.phase_label.text == "Reactanți")
	lab.phase_button.pressed.emit()
	assert(lab.reaction_tween.is_running())
	scene._set_motion(true)
	assert(lab.diagram.progress == 1.0 and not lab.reaction_tween.is_running())
	lab.phase_button.pressed.emit()
	lab.phase_button.pressed.emit()
	assert(lab.diagram.progress == 1.0 and not lab.reaction_tween.is_running())
	lab.increase_buttons[0].pressed.emit()
	assert(not lab.result.visible)
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(scene.home.visible and scene.module_buttons[scene.Catalog.LAB_INDEX].has_focus())
	scene._set_palette(1)
	scene._set_language(2)
	scene._set_large_text(true)
	scene.show_module(scene.Catalog.LAB_INDEX)
	assert(lab.coefficients == Vector4i(2, 2, 1, 2))
	assert(lab.verify_button.tr(lab.verify_button.text) == "Проверить и запустить")
	assert(lab.verify_button.get_theme_font_size("font_size") == 19)
	assert(lab.diagram.board_style.bg_color == scene.LabTheme.PALETTES.ocean.board)
	root.content_scale_size = Vector2i(360, 640)
	root.size = Vector2i(360, 640)
	await process_frame
	await process_frame
	assert(lab.size.x <= 312)
	lab.decrease_buttons[0].pressed.emit()
	lab.verify_button.pressed.emit()
	lab.quiz_button.pressed.emit()
	var quiz := lab.quiz
	assert(quiz.is_visible_in_tree() and quiz.next_button.disabled)
	for target_score in [6, 0, 9]:
		for index in quiz.QUESTIONS.size():
			var item: Dictionary = quiz.QUESTIONS[index]
			var answer: int = item.correct if index < target_score else (item.correct + 1) % 3
			quiz.choices[answer].pressed.emit()
			if index == 1:
				scene.show_home()
				scene._set_language(0)
				scene.show_module(scene.Catalog.LAB_INDEX)
				assert(quiz.selected == answer and quiz.answers.size() == 1)
			assert(not quiz.result.visible)
			quiz.next_button.pressed.emit()
		assert(quiz.grade_label.text == "Nota %d/10" % (1 + target_score))
		assert(quiz.corrections.visible == (target_score < 9))
		assert(quiz.result.is_visible_in_tree() and not quiz.play.visible)
		if target_score < 9:
			assert("Răspuns corect" in quiz.corrections.text)
			quiz.restart()
			assert(quiz.next_button.disabled and quiz.answers.is_empty())
	quiz.restart_lesson.emit()
	assert(lab.intro.visible and lab.coefficients == Combustion.INITIAL and quiz.answers.is_empty())
	DirAccess.remove_absolute(scene.preferences.path)
	print("PASS: methane stoichiometry, balance feedback, diagram phases, reset, navigation and accessibility")
	quit()
