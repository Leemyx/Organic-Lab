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
	assert(scene.chooser.visible and not scene.organic.visible and scene.course_action.disabled)
	for grade in range(7,13):
		scene.grade_buttons[grade-7].pressed.emit()
		assert(scene.active_grade == grade)
		assert(scene.course_action.text == "Începe" and not scene.course_action.disabled)
		scene.course_action.pressed.emit()
		await process_frame
		await process_frame
		assert(scene.content.size.x <= 360)
		if grade <= 9:
			assert(world.visible and world.on_map and not scene.home.visible)
			assert(world.data.branch == 2 and not world.area_available(0))
			for mode in [0,1,2,3,4,6,7,9]:
				if mode == 7 and grade == 7: continue
				world.start(mode,world.map_page)
				for row in world.deck:
					assert(row[0] in world.COURSE_TOPICS[grade] and row[0]<4)
			world.map_page()
		else:
			assert(scene.organic.visible and not scene.chooser.visible and not world.visible)
			assert(scene.play_menu.get_child_count() == 4 and scene.tests_button.text == "Traseu de învățare")
			scene.pair_button.pressed.emit()
			var game = scene.pairs
			assert(game.visible and game.grade == grade)
			assert(game.ROUNDS[grade].size()==10)
			for level in 10:
				assert(game.ROUNDS[grade][level].size()==9)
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
			scene.tests_button.pressed.emit()
		if grade <= 9:
			scene.open_exercises()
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
				for i in total:
					assert(not seen.has(quiz.prompt.text),quiz.prompt.text)
					seen[quiz.prompt.text]=true
					var answers={}
					for b in quiz.choices: answers[b.text]=b
					assert(answers.size()==4 and answers.has(quiz.solution),quiz.prompt.text)
					answers[quiz.solution].pressed.emit()
					answers[quiz.solution].pressed.emit()
					assert(quiz.score==i+1 and quiz.explanation!="")
					if i==total-1: assert(scene.progress.adventure[quiz.record_key()]==total)
					quiz.advance.pressed.emit()
				assert(world.visible and world.route_unit==unit)
		assert(seen.size()==120)
		for d in 40:
			for pair in quiz.Practice.daily(grade,20000+d):
				assert(seen.erase(pair[1][0]))
		assert(seen.is_empty())
		world.route_modules()
		scene._go_back()
		assert(world.visible if grade<=9 else scene.organic.visible)
		scene._go_back()
		assert(scene.chooser.is_visible_in_tree())
	quiz.open_set(0)
	assert(quiz.questions.size() == 30 and quiz.picker.item_count == 13)
	print("PASS: class selection, separate courses, 720 questions, daily rotation, stage locks, records, navigation")
	quit()
