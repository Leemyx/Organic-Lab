extends SceneTree

const Progress=preload("res://scripts/data/player_progress.gd")
const Catalog=preload("res://scripts/data/module_catalog.gd")
const Practice=preload("res://modules/challenge/extension.gd")

func _initialize():
	call_deferred("run")

func run():
	var folder=DirAccess.create_temp("domain-migration")
	var dir=folder.get_current_dir()
	var path=dir.path_join("progress.cfg")
	var cfg=ConfigFile.new()
	cfg.set_value("progress","version",1)
	cfg.set_value("stars","methane",1)
	cfg.set_value("stars","world0",2)
	var old={note="Caiet",awards={"quiz":"2026-01-01"},course_11_2=8,practice_11_2_0=4,pairs_12=7,streak=8}
	old.interactive={7:{ratings={0:2,1:4},sessions={0:{1:{index=2}}}},8:{ratings={0:3},sessions={}}}
	cfg.set_value("progress","adventure",old)
	assert(cfg.save(path)==OK)
	for i in 2:
		var profile=Progress.new()
		profile.path=path
		profile.load_progress()
		assert(profile.xp()==75 and profile.level()==2)
		assert(profile.adventure.note=="Caiet" and profile.adventure.awards.has("quiz") and profile.adventure.streak==8)
		assert(profile.activity("organic","builder",0).ratings.methane==1)
		assert(profile.activity("organic","pairs",2).ratings.size()==7)
		assert(profile.school.course_11_2==8 and profile.school.practice_11_2_0==4)
		assert(profile.activity("inorganic","sorting",0).sessions[1].index==2)
		assert(profile.activity("inorganic","sorting",0).ratings=={0:2})
		assert(profile.activity("inorganic","sorting",1).ratings=={0:3})
		profile.save_adventure()
	var scene=load("res://scenes/main.tscn").instantiate()
	scene.progress.path=path
	root.add_child(scene)
	scene.chemistry_lab.folder=dir
	scene.detective.folder=dir
	var old_lab=ConfigFile.new()
	old_lab.set_value("game","state",{records={0:{stars=3,moves=5},1:{stars=2,moves=6}},medal=true})
	assert(old_lab.save(dir.path_join("molecular_repair_11.cfg"))==OK)
	var newer=ConfigFile.new()
	newer.set_value("game","state",{records={0:{stars=2,moves=4}}})
	assert(newer.save(dir.path_join("organic_molecular_repair_intermediate.cfg"))==OK)
	var connect=ConfigFile.new()
	connect.set_value("game","state",{best={0:{points=234,stars=3}},bonus=true})
	assert(connect.save(dir.path_join("chemical_connect_12.cfg"))==OK)
	for i in 2:
		scene.chemistry_lab.start(1)
		assert(scene.chemistry_lab.state.records[0]=={stars=3,moves=4})
		assert(scene.chemistry_lab.state.records.size()==2 and scene.chemistry_lab.state.medal)
		scene.detective.start(2)
		assert(scene.detective.state.best[0].points==234 and scene.detective.state.bonus)
	assert(scene.progress.xp()==75)
	var badges=scene.adventure.trophies()
	assert(badges.filter(func(item): return item.id=="perfect")[0].value==3)
	scene._school()
	scene._select_grade(12)
	scene._enter_course()
	scene._landing()
	scene._domain("organic")
	for d in 3:
		scene.change_rank(d)
		scene.builder._open_mission(1)
		assert(scene.builder.graph.atoms.size()==(0 if d==2 else 2))
		assert(scene.builder.graph.bonds.size()==(1 if d==0 else 0))
		assert(scene.active_grade==12)
	scene._domain("inorganic")
	assert(scene.rank==0)
	scene._school()
	assert(scene.active_grade==12)
	for domain in Catalog.DAILY:
		for topics in Catalog.DAILY[domain]:
			var seen={}
			for day in 40:
				for entry in Practice.daily(topics,day):
					assert(not seen.has(entry[2][0]),entry[2][0])
					seen[entry[2][0]]=true
			assert(seen.size()==120)
	print("PASS: domain isolation, difficulty, 40-day decks, grade memory and idempotent migration")
	quit()
