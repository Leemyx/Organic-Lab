extends SceneTree

const Detective = preload("res://modules/detective/detective.gd")
const Sample = Detective.Sample

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(not Sample.matches_clues(0) and Sample.matches_clues(1))
	assert(not Sample.matches_clues(-1) and not Sample.matches_clues(Sample.CANDIDATES.size()))
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene._select_grade(11)
	scene._enter_course()
	scene.preferences.path = "user://test_detective_preferences.cfg"
	scene._set_language(0)
	scene._set_motion(true)
	var entry: Button = scene.module_buttons[scene.Catalog.DETECTIVE_INDEX]
	entry.pressed.emit()
	var detective: Detective = scene.detective
	assert(detective.visible and detective.back_button.has_focus())
	assert(detective.clue_button.visible and detective.verify_button.disabled and detective.restart_button.disabled)
	assert(not detective.clue_labels[0].visible and not detective.clue_labels[1].visible)
	detective.choices[1].button_pressed = true
	detective.verify_button.pressed.emit()
	assert(detective.verify_button.disabled and not detective.feedback.visible and not detective.solved)
	detective.choices[0].button_pressed = true
	detective.clue_button.pressed.emit()
	assert(detective.clue_labels[0].visible and not detective.clue_labels[1].visible)
	assert(not detective.verify_button.disabled and not detective.choices[1].button_pressed)
	detective.verify_button.pressed.emit()
	assert(detective.feedback.visible and not detective.solved)
	assert(detective.feedback_title.text == "Mai încearcă" and "patru" in detective.feedback_body.text)
	detective.clue_button.pressed.emit()
	assert(detective.clue_labels[1].visible and not detective.clue_button.visible)
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(scene.home.visible and entry.has_focus())
	entry.pressed.emit()
	assert(detective.clues_opened == 2 and detective.choices[0].button_pressed and detective.feedback.visible)
	detective.choices[1].button_pressed = true
	assert(not detective.feedback.visible and not detective.choices[0].button_pressed)
	detective.verify_button.pressed.emit()
	assert(detective.solved and detective.feedback.visible and detective.verify_button.disabled)
	assert(detective.choices[0].disabled and detective.choices[1].button_pressed)
	assert("izomeri de catenă" in detective.feedback_body.text)

	detective.back_button.pressed.emit()
	scene._set_language(1)
	assert(detective.choices[1].text.begins_with("2-Methylpropane\n"))
	assert(detective.feedback_title.tr(detective.feedback_title.text) == "Case solved")
	scene._set_palette(1)
	scene._set_language(2)
	scene._set_large_text(true)
	entry.pressed.emit()
	assert(detective.solved and detective.feedback.visible)
	assert(detective.choices[1].text == "2-метилпропан\nCH₃–CH(CH₃)–CH₃")
	assert(detective.feedback_title.tr(detective.feedback_title.text) == "Дело раскрыто")
	assert(detective.verify_button.get_theme_font_size("font_size") == 19)
	assert(detective.feedback_title.get_theme_color("font_color") == scene.LabTheme.PALETTES.ocean.primary)
	root.content_scale_size = Vector2i(360, 640)
	root.size = Vector2i(360, 640)
	await process_frame
	await process_frame
	assert(detective.size.x <= 312)
	for button in [detective.back_button, detective.verify_button, detective.restart_button]:
		assert(button.size.y < 100)

	detective.restart_button.pressed.emit()
	assert(not detective.feedback.visible and not detective.solved and detective.clues_opened == 0)
	assert(not detective.choices[1].button_pressed and not detective.choices[1].disabled)
	assert(detective.clue_button.visible and detective.verify_button.disabled and detective.clue_button.has_focus())
	detective.clue_button.pressed.emit()
	detective.choices[1].button_pressed = true
	detective.verify_button.pressed.emit()
	assert(detective.solved and detective.clues_opened == 1)
	DirAccess.remove_absolute(scene.preferences.path)
	print("PASS: detective clues, correction, solution, reset, navigation, language and accessibility")
	quit()
