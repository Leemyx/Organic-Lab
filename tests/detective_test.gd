extends SceneTree
const Game=preload("res://modules/detective/detective.gd")
const Play=preload("res://tests/organic_play.gd")
const Data=preload("res://modules/connect/library.gd")
const Rounds=preload("res://modules/connect/rounds.gd")

func _initialize():
	call_deferred("run")

func verify(p,level,grade):
	assert(p.edges.size()>=4 and p.edges.size()<=6)
	var rows=Data.pool(level,grade) if level!=9 else []
	var valid={}
	for e in p.edges:
		var pair=Vector2i(e[0],e[1])
		assert(not valid.has(pair) and not e[2].is_empty())
		valid[pair]=true
	for a in p.left.size():
		var text=p.left[a]
		if level==9:
			var topic=Data.TAGS.find(text.get_slice("\n",0))
			assert(topic>=0)
			text=text.substr(text.find("\n")+1)
			rows=Data.pool(topic,grade)
		for b in p.right.size():
			var possible=false
			for item in rows:
				if item[0]==text and item[1]==p.right[b]: possible=true
			assert(possible==valid.has(Vector2i(a,b)))
	for b in p.right.size():
		assert(p.edges.any(func(e): return e[1]==b) == (p.right[b]!=p.extra))

func run():
	seed(8352)
	var dir=DirAccess.create_temp("connections")
	var d=Game.new()
	root.add_child(d)
	d.folder=dir.get_current_dir()
	for grade in [10,11,12]:
		for topic in 10:
			var seen=[]
			for replay in 3:
				var newer=[]
				for puzzle in Rounds.campaign(topic,grade,seen):
					verify(puzzle,topic,grade)
					assert(puzzle.key not in newer and puzzle.key not in seen)
					newer.append(puzzle.key)
				seen=newer
	for n in range(2,6):
		for k in 6:
			var m=d.Rules.molecule(n,k)
			assert(d.Rules.valid_chain(m.parts))
			var count_h=0
			for j in m.structure.length():
				if m.structure[j]=="H":
					var suffix=m.structure.substr(j+1,1)
					count_h+=int(suffix) if suffix.is_valid_int() else 1
			var expected="C%dH%d"%[n,count_h]+["","O","O2"][m.structure.count("O")]
			assert(m.facts[0]==expected)
	d.start(11)
	d.open_level(1)
	assert(d.state.active==-1)
	for level in 10:
		d.open_level(level)
		assert(d.current().edges.size()==4)
		var edge=d.current().edges[0]
		if level==0:
			for i in 6: d.attempt(edge[0],d.current().edges[1][1])
			d.proceed()
			assert(d.run_data().hints==1)
		d.attempt(edge[0],edge[1])
		d.attempt(edge[0],edge[1])
		d.start(11)
		assert(d.state.active==level and d.run_data().links.size()==1)
		Play.finish(d)
		assert(d.state.best[level].stars==(1 if level==0 else 3))
		d.leave(-1)
		await process_frame
	assert(d.progress_count()==50)
	d.open_level(10)
	Play.finish(d)
	assert(d.state.bonus)
	d.leave(0)
	Play.finish(d)
	assert(d.state.best[0].stars==3)
	d.leave(-1)
	d.start(12)
	assert(d.progress_count()==0)
	d.start(11)
	assert(d.progress_count()==50 and d.state.bonus)
	print("PASS: 450 generated rounds, all candidate pairings, chains, valence, replay, persistence and rewards")
	quit()
