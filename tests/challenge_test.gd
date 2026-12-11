extends SceneTree

const Challenge = preload("res://modules/challenge/challenge.gd")
const TimedRound = Challenge.TimedRound
const Phase = TimedRound.Phase
const Words = Challenge.Words

func _initialize() -> void:
	call_deferred("_run")

func _test_round() -> void:
	var round_state := TimedRound.new()
	round_state.start(1000)
	var kinds := {"formula": 0, "name": 0, "family": 0}
	var compounds: Array[String] = []
	for question in round_state.questions:
		kinds[question.kind] += 1
		assert(not compounds.has(question.target.name))
		compounds.append(question.target.name)
		assert(question.options.size() == 3)
		assert(question.options[0] != question.options[1] and question.options[1] != question.options[2] and question.options[0] != question.options[2])
		assert(question.options[question.correct] == question.target[question.kind])
	assert(compounds.size() == 6 and kinds == {"formula": 2, "name": 2, "family": 2})
	assert(round_state.phase == Phase.QUESTION and round_state.time_left_ms(1001) == 44999)
	var correct := int(round_state.current_question().correct)
	round_state.answer(-1, 1002)
	assert(round_state.score == 0 and round_state.phase == Phase.QUESTION)
	round_state.pause(11000)
	assert(round_state.time_left_ms(150000) == 35000 and not round_state.check_timeout(150000))
	round_state.answer(correct, 150000)
	assert(round_state.score == 0 and round_state.phase == Phase.QUESTION)
	round_state.resume(150000)
	round_state.answer((correct + 1) % 3, 151000)
	assert(round_state.time_left_ms(300000) == 34000 and round_state.phase == Phase.REVIEW and round_state.score == 0)
	round_state.answer(correct, 300000)
	assert(round_state.score == 0 and round_state.question_index == 0)
	round_state.advance(300000)
	assert(round_state.phase == Phase.QUESTION and round_state.question_index == 1 and round_state.selected_answer == -1)
	round_state.answer(round_state.current_question().correct, 333999)
	assert(round_state.phase == Phase.REVIEW and round_state.score == 10 and round_state.time_left_ms(500000) == 1)
	round_state.advance(500000)
	round_state.answer(round_state.current_question().correct, 500001)
	assert(round_state.phase == Phase.FINISHED and round_state.expired and round_state.score == 10)
	assert(round_state.time_left_ms(500002) == 0)
	assert(round_state.missed.size() == 5 and round_state.missed[0] == round_state.questions[0])

	round_state.start(600000)
	assert(round_state.score == 0 and not round_state.expired and round_state.time_left_ms(600000) == 45000)
	for index in TimedRound.QUESTION_COUNT:
		round_state.answer(round_state.current_question().correct, 600001 + index)
		round_state.advance(600001 + index)
	assert(round_state.phase == Phase.FINISHED and not round_state.expired and round_state.score == 60)

func _run() -> void:
	_test_round()
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	scene.preferences.path = "user://test_challenge_preferences.cfg"
	scene._set_language(0)
	scene._set_motion(true)
	var entry: Button = scene.module_buttons[scene.Catalog.CHALLENGE_INDEX]
	scene.extras_button.button_pressed = true
	entry.pressed.emit()
	var challenge: Challenge = scene.challenge
	assert(challenge.visible and challenge.intro.visible and not challenge.is_processing())
	challenge.start_button.pressed.emit()
	assert(challenge.play.visible and challenge.is_processing() and challenge.time_label.text == "45 s")
	challenge.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert(not challenge.is_processing())
	var remaining := challenge.round_state.time_left_ms(Time.get_ticks_msec() + 60000)
	assert(remaining > 0)
	challenge.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert(challenge.is_processing())
	scene._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(scene.home.visible and entry.has_focus() and not challenge.is_processing())
	scene._set_language(1)
	assert(challenge.round_length.text == "6 questions · 45 seconds")
	scene._set_language(2)
	scene._set_palette(1)
	scene._set_large_text(true)
	entry.pressed.emit()
	assert(challenge.play.visible and challenge.is_processing() and challenge.round_state.question_index == 0)
	assert(challenge.counter.text == "Вопрос 1 из 6")
	assert(challenge.prompt.tr(challenge.prompt.text) == "Выбери молекулярную формулу.")
	assert(challenge.choices[0].get_theme_font_size("font_size") == 19)
	assert(challenge.time_bar.get_theme_stylebox("fill").bg_color == scene.LabTheme.PALETTES.ocean.primary)
	root.content_scale_size = Vector2i(360, 640)
	root.size = Vector2i(360, 640)
	await process_frame
	await process_frame
	assert(challenge.size.x <= 312 and challenge.back_button.size.y < 100)
	for index in TimedRound.QUESTION_COUNT:
		var correct: int = challenge.round_state.current_question().correct
		challenge.choices[correct].pressed.emit()
		assert(challenge.review.visible and not challenge.is_processing() and not challenge.choices[correct].visible)
		challenge.next_button.pressed.emit()
	assert(challenge.result.visible and challenge.result_score.text == "60 / 60 баллов")
	challenge.replay_button.pressed.emit()
	assert(challenge.play.visible and not challenge.review.visible and challenge.round_state.score == 0)
	challenge.round_state.start(Time.get_ticks_msec() - TimedRound.ROUND_SECONDS * 1000)
	await process_frame
	await process_frame
	assert(challenge.result.visible and challenge.result_title.tr(challenge.result_title.text) == "Время вышло")
	assert(challenge.result_score.text == "0 / 60 баллов" and not challenge.is_processing())
	var completed_scores: Array[int] = []
	challenge.round_completed.connect(func(score: int): completed_scores.append(score))
	challenge.practice_button.pressed.emit()
	assert(challenge.play.visible and challenge.skip_practice_button.visible and not challenge.clock_panel.visible and not challenge.is_processing())
	var first: Dictionary = challenge.round_state.missed[0]
	var wrong: int = (first.correct + 1) % challenge.choices.size()
	challenge.choices[wrong].pressed.emit()
	assert(challenge.practice_index == 0 and challenge.practice_recovered == 0 and not challenge.review.visible)
	assert(challenge.practice_hint.visible and Words.say(first.target.structure) in challenge.practice_hint.text)
	assert(challenge.choices[first.correct].visible and not challenge.choices[first.correct].disabled and challenge.choices[wrong].disabled)
	challenge.next_button.pressed.emit()
	assert(challenge.practice_index == 0)
	scene.show_home()
	entry.pressed.emit()
	assert(challenge.practicing and challenge.practice_hint.visible and challenge.choices[wrong].disabled)
	challenge.choices[first.correct].pressed.emit()
	assert(challenge.practice_recovered == 1 and challenge.review.visible and not challenge.practice_hint.visible)
	assert(first.target.formula in challenge.correction.text and not challenge.skip_practice_button.visible)
	challenge.choices[first.correct].pressed.emit()
	assert(challenge.practice_recovered == 1)
	challenge.next_button.pressed.emit()
	assert(challenge.practice_index == 1 and not challenge.choices[wrong].disabled)
	challenge.skip_practice_button.pressed.emit()
	assert(challenge.practice_index == 2 and challenge.practice_recovered == 1)
	for index in range(2, challenge.round_state.missed.size()):
		challenge.choices[challenge.round_state.missed[index].correct].pressed.emit()
		assert(challenge.review.visible)
		challenge.next_button.pressed.emit()
	assert(challenge.result.visible and challenge.round_state.score == 0 and completed_scores.is_empty())
	assert(challenge.practice_summary.visible and challenge.practice_summary.text == Words.say("%d din %d întrebări recuperate") % [5, 6])
	challenge.replay_button.pressed.emit()
	assert(challenge.clock_panel.visible and not challenge.practice_hint.visible and not challenge.skip_practice_button.visible)
	DirAccess.remove_absolute(scene.preferences.path)
	print("PASS: timed question deck, scoring, deadline boundaries, pause, replay, localization and layout")
	quit()
