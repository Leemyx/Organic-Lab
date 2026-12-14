extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	root.content_scale_size = Vector2i(360,640)
	root.size = Vector2i(360,640)
	var quiz = scene.topic_quiz
	var world = scene.adventure
	assert(scene.landing.visible and not scene.chooser.visible and scene.sections.size()==3)
	scene.sections[1].pressed.emit()
	for difficulty in 3:
		scene.change_rank(difficulty)
		assert(scene.active_grade==0 and scene.organic.visible)
		scene.pair_button.pressed.emit()
		var game = scene.pairs
		assert(game.visible and game.rank == difficulty)
		assert(game.ROUNDS[difficulty].size()==10)
		for level in 10:
			assert(game.ROUNDS[difficulty][level].size()==9)
			assert(game.level == level and game.found == 0)
			var wrong = 1 if game.deck[0] != game.deck[1] else 3
			game.flip(0)
			game.flip(wrong)
			assert(game.found == 0 and game.second == wrong)
			for left in [0,2,4,6]:
				game.flip(left)
				for right in [1,3,5,7]:
					if game.deck[right] == game.deck[left]:
						game.flip(right)
						break
				assert(game.cards[left].disabled)
			assert(game.found == 4 and game.next.visible)
			game.next.pressed.emit()
		assert(game.level == 0 and game.turns == 0)
		game.back_requested.emit()

	scene._landing()
	scene.sections[0].pressed.emit()
	assert(world.visible and world.on_map and world.data.branch==2)
	scene._go_back()
	scene.sections[2].pressed.emit()
	for grade in range(7,13):
		scene.grade_buttons[grade-7].pressed.emit()
		assert(scene.active_grade==grade)
		scene.course_action.pressed.emit()
		await process_frame
		await process_frame
		assert(scene.content.size.x<=360)
		assert(world.visible and world.route_unit==-1)
		var seen = {}
		for unit in 6:
			world.route(unit)
			for step in 3:
				assert(not world.route_steps[step].disabled)
				if step<2: assert(world.route_steps[step+1].disabled)
				world.route_steps[step].pressed.emit()
				assert(quiz.visible and quiz.grade==grade and quiz.picker.selected==unit and not quiz.picker.visible)
				var total=10 if step==2 else 5
				if unit==0:
					for attempt in 22:
						var old_prompt=quiz.prompt.text
						quiz._choose(1 if quiz.choices[0].text==quiz.solution else 0)
						assert(quiz.progress_bar.value==0 and quiz.score==0)
						quiz.advance.pressed.emit()
						assert(quiz.index==0 and quiz.prompt.text!=old_prompt)
					for j in total-1:
						for choice in quiz.choices:
							if choice.text==quiz.solution: choice.pressed.emit()
						quiz.advance.pressed.emit()
					quiz._choose(1 if quiz.choices[0].text==quiz.solution else 0)
					assert(not scene.progress.school.has(quiz.record_key()))
					quiz.advance.pressed.emit()
					assert(quiz.index==total-1 and quiz.progress_bar.value==total-1)
					for choice in quiz.choices:
						if choice.text==quiz.solution: choice.pressed.emit()
					assert(scene.progress.school[quiz.record_key()]==total-2)
					quiz.restart()
				for i in total:
					assert(not seen.has(quiz.prompt.text),quiz.prompt.text)
					seen[quiz.prompt.text]=true
					var answers={}
					for b in quiz.choices: answers[b.text]=b
					assert(answers.size()==4 and answers.has(quiz.solution),quiz.prompt.text)
					answers[quiz.solution].pressed.emit()
					answers[quiz.solution].pressed.emit()
					assert(quiz.score==i+1 and quiz.explanation!="")
					if i==total-1: assert(scene.progress.school[quiz.record_key()]==total)
					quiz.advance.pressed.emit()
				assert(world.visible and world.route_unit==unit)
		assert(seen.size()==120)
		world.route_modules()
		scene._go_back()
		assert(scene.progress.school.last_grade==grade)
		assert(scene.chooser.is_visible_in_tree())
	quiz.open_set(0)
	assert(quiz.questions.size() == 30 and quiz.picker.item_count == 13)
	print("PASS: class selection, separate courses, 720 questions, daily rotation, stage locks, records, navigation")
	quit()
