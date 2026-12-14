extends SceneTree

const Chem=preload("res://modules/adventure/chemistry.gd")

func _initialize():
	call_deferred("run")

func inventory(formulas,coeffs):
	var totals={}
	for i in formulas.size():
		var atoms=Chem.atoms(formulas[i])
		for e in atoms: totals[e]=totals.get(e,0)+coeffs[i]*atoms[e]
	return totals

func verify(i,p):
	match i:
		0:
			for s in p.cards:
				var category=p.cards[s]
				if category in ["Simplă","Compusă"]:
					assert((Chem.atoms(s).size()==1)==(category=="Simplă"))
				else: assert(Chem.family(s)==category)
		1:
			for j in p.answers:
				for option in p.answers[j]: assert(option in p.tray)
				assert(p.nodes[j] in p.answers[j])
			assert(p.arrows.size()==p.nodes.size()-1)
		2:
			var possible=[]
			for s in p.choices:
				var facts=Chem.facts(s)
				if s in Chem.USES: facts.append(Chem.USES[s])
				if p.clues.all(func(clue): return clue in facts): possible.append(s)
			assert(possible==[p.target],str(possible))
		3:
			assert(Chem.CHARGE[p.a]*p.goal[0]+Chem.CHARGE[p.b]*p.goal[1]==0)
			for x in range(1,p.goal[0]):
				assert((Chem.CHARGE[p.a]*x)%Chem.CHARGE[p.b]!=0)
			assert(Chem.atoms(Chem.salt(p.a,p.b))==inventory([p.a,p.b],p.goal))
		4:
			var route=Chem.route(p)
			assert(route.size()>1 and route[0]==0 and route[-1]==p.cells.size()-1)
			for j in range(1,route.size()):
				assert(route[j] in Chem.adjacent(route[j-1],p.n))
				if j<route.size()-1: assert(p.cells[route[j]] in p.yes)
		5: assert(p.target>0 and p.target*2==round(p.target*2))

func solve(w):
	var p=w.task
	match w.activity:
		0:
			for s in p.remaining.duplicate():
				w.pick_tile(s)
				w.place(p.cards[s])
		1:
			for k in p.answers:
				w.pick_tile(p.answers[k].back())
				w.place(k)
		2:
			while p.shown<p.clues.size(): w.reveal_clue()
			for s in p.choices:
				if s!=p.target: w.eliminate(s)
		3:
			while p.plus>p.goal[0]: w.modify_ion("plus",-1)
			while p.minus>p.goal[1]: w.modify_ion("minus",-1)
			while p.plus<p.goal[0]: w.modify_ion("plus",1)
			while p.minus<p.goal[1]: w.modify_ion("minus",1)
			w.check_ions()
		4:
			for cell in Chem.route(p).slice(1): w.step_to(cell)
		5:
			for n in [1000,500,200,100,50,20,10,5,2,1,.5]:
				while w.weight_sum()+n<=p.target: w.weight(n)
			w.check_scale()
	assert(p.done)

func run():
	seed(915)
	for metal in ["Na","K","Ca","Li","Mg","Ba","Sr","Rb"]:
		for anion in Chem.ACID_FOR:
			for eq in Chem.equations(metal,anion):
				assert(inventory(eq[0],eq[1])==inventory(eq[2],eq[3]),str(eq))
	for eq in Chem.REACTIONS:
		assert(inventory(eq[0],eq[1])==inventory(eq[2],eq[3]))
		assert(Chem.side_mass(eq[0],eq[1])==Chem.side_mass(eq[2],eq[3]))
	assert(Chem.mass("H2O")==18 and Chem.mass("Ca(OH)2")==74)
	assert(Chem.salt("Al","SO4")=="Al2(SO4)3" and Chem.salt("NH4","PO4")=="(NH4)3PO4")
	for grade in [0,1,2]:
		for game in 6:
			for level in 10:
				var unique=[]
				for p in Chem.series(game,level,grade):
					verify(game,p)
					var key=Chem.identity(game,p)
					assert(key not in unique,str(key))
					unique.append(key)
				assert(unique.size()==6)
	var scene=load("res://scenes/main.tscn").instantiate()
	var temp=DirAccess.create_temp("inorganic")
	scene.progress.path=temp.get_current_dir().path_join("inorganic.cfg")
	root.add_child(scene)
	root.content_scale_size=Vector2i(360,640)
	root.size=Vector2i(360,640)
	scene._domain(scene.Catalog.INORGANIC)
	scene.change_rank(1)
	scene.preferences.large_text=true
	var w=scene.adventure
	assert(w.menu_keys.size()==6)
	for game in 6:
		w.show_levels(game)
		assert(w.level_keys.size()==10 and w.level_keys[1].disabled)
		w.begin_game(0)
		w.give_hint()
		for index in 6:
			await process_frame
			assert(w.size.x<=312,str(w.size))
			solve(w)
			w.next_task()
		assert(w.rating_for(game,0)==3)
		w.show_levels(game)
		assert(not w.level_keys[1].disabled)
		w.begin_game(1)
		w.give_hint()
		w.map_page()
	var restored=scene.Progress.new()
	restored.path=scene.progress.path
	restored.load_progress()
	for id in scene.Catalog.GAMES: assert(restored.activity("inorganic",id,1).sessions.has(1))
	assert(restored.xp()==150)
	for game in 6:
		w.show_levels(game)
		w.begin_game(1)
		assert(w.task.tip)
		w.game_store(game).ratings[8]=3
		w.begin_game(9)
		solve(w)
		await process_frame
	scene.change_rank(0)
	assert(w.earned_for(0)==0)
	print("PASS: 1080 inorganic challenges, 6 games, conservation, charge ratios, routes, touch layout and progress")
	quit()
