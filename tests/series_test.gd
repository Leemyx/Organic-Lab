extends SceneTree

const Series=preload("res://modules/adventure/series.gd")

func _initialize():
	call_deferred("run")

func run():
	var data={}
	for i in 1000:
		var date=Time.get_date_string_from_unix_time(1703980800+i*86400)
		assert(Series.credit(data,date,1))
		assert(not Series.credit(data,date,2))
		assert(data.streak==i+1)
		if i+1 in Series.DAYS: assert(Series.rank_for(i+1)==Series.DAYS.find(i+1))
	assert(data.dual_day)
	var tomorrow=Time.get_date_string_from_unix_time(1703980800+1000*86400)
	assert(not Series.status(data,tomorrow,17).late)
	assert(Series.status(data,tomorrow,18).late)
	assert(Series.credit(data,Time.get_date_string_from_unix_time(1703980800+1001*86400),2))
	assert(data.streak==1 and data.longest==1000)
	var folder=DirAccess.create_temp("streak")
	var scene=load("res://scenes/main.tscn").instantiate()
	scene.progress.path=folder.get_current_dir().path_join("progress.cfg")
	root.add_child(scene)
	var w=scene.adventure
	for grade in [11,8]:
		scene._select_grade(grade)
		scene._enter_course()
		if grade==11: scene._organic_extra("daily")
		else: w.daily()
		for i in 3:
			w.resolve(i!=1,"")
			w.advance()
		assert(w.flame_state().count==1 and w.data.awards.has("day1"))
		w.map_page()
	var restored=scene.Progress.new()
	restored.path=scene.progress.path
	restored.load_progress()
	assert(restored.adventure.awards.has("daily_both") and restored.adventure.streak==1)
	w.journal()
	assert(w.trophies().size()==36)
	w.show_prize(w.trophies().back())
	await process_frame
	print("PASS: shared daily streak, milestones, reminder, awards and persistence")
	quit()
