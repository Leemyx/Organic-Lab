extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.progress.path = ""
	root.add_child(scene)
	root.content_scale_size = Vector2i(360,640)
	root.size = Vector2i(360,640)
	var w = scene.adventure
	scene._navigate(w)
	w.map_page()
	for screen in [w.map_page,w.settings,w.dress,w.journal,w.periodic.bind(false),w.spin]:
		screen.call()
		await process_frame
		await process_frame
		assert(w.size.x<=312,str(screen)+" "+str(w.size))
	assert(w.ELEMENTS.size()==118)
	for z in range(1,6): w.element(z)
	assert(scene.progress.xp()==25)
	assert(w.proportional([4,2,4],[2,1,2]))
	assert(not w.proportional([1,2,2],[2,1,2]))
	for i in 6:
		w.enter(i)
		await process_frame
		assert(w.size.x<=312)
	for m in [0,1,2,3,4,6,7,9]:
		w.start(m,w.map_page)
		await process_frame
		await process_frame
		assert(w.size.x<=312,"mode "+str(m)+" "+str(w.size))
		for i in w.deck.size():
			w.resolve(true,"")
			w.advance()
		await process_frame
	w.enter(1)
	w.start(0,w.lobby)
	w.resolve(false,"")
	assert(w.data.errors.size()==1)
	w.review()
	w.resolve(true,"")
	assert(w.data.errors.is_empty())
	w.data.branch = 2
	w.start(6,w.lobby)
	w.deck = [[1,6,1]]
	w.question()
	var n = w.graph.add_atom("N",Vector2.ZERO)
	for i in 3: w.graph.add_atom("H",Vector2(i+1,1),n)
	w.check_graph()
	assert(w.points==1)
	w.data.difficulty = 2
	w.start(7,w.lobby)
	var eq = w.EQUATIONS[1][w.current[2]]
	var picker = w.inputs.find_children("*","OptionButton",true,false)[0]
	for i in picker.item_count:
		if picker.get_item_text(i)==eq[0][2]: picker.select(i)
	var fields = w.inputs.find_children("*","SpinBox",true,false)
	for i in fields.size(): fields[i].value = eq[1][i]*2
	await process_frame
	w.inputs.get_child(-1).pressed.emit()
	assert(w.points==1)
	var saved = scene.Progress.new()
	saved.path = "user://adventure_test_%d.cfg"%OS.get_process_id()
	saved.record("methane",1)
	var updated = scene.Progress.new()
	updated.path = saved.path
	updated.load_progress()
	updated.adventure = w.data.duplicate(true)
	updated.record("world3",2)
	var restored = scene.Progress.new()
	restored.path = saved.path
	restored.load_progress()
	assert(restored.xp()==75 and restored.adventure==w.data)
	DirAccess.remove_absolute(saved.path)
	w.data.timed = true
	w.start(1,w.lobby)
	w._process(100)
	assert(w.answered and w.points==0)
	w.map_page()
	scene._go_back()
	assert(scene.home.visible)
	print("PASS: adventure map, narrow layout, rounds, collection, review, ammonia and equations")
	quit()
