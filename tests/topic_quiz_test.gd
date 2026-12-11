extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var quiz = preload("res://modules/challenge/topic_quiz.gd").new()
	root.add_child(quiz)
	for topic in 13:
		quiz.picker.select(topic)
		quiz.restart()
		for question in 30:
			var answers := {}
			for button in quiz.choices:
				answers[button.text] = true
			assert(answers.size() == 4 and answers.has(quiz.solution))
			for button in quiz.choices:
				if button.text == quiz.solution:
					button.pressed.emit()
					break
			assert(quiz.score == question + 1 and quiz.feedback.visible)
			quiz.advance.pressed.emit()
		assert(quiz.index == 0 and quiz.score == 0)
	print("PASS: thirteen topics, four distinct options, feedback, scoring and restart")
	quit()

