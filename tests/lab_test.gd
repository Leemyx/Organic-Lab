extends SceneTree
const Lab=preload("res://modules/chemistry_lab/chemistry_lab.gd")
const Chem=Lab.Chem
const Board=Lab.Board
const Graph=Lab.Graph

func _initialize():
	call_deferred("run")

func flipped(g):
	var out=Graph.new()
	var keys=g.atoms.keys()
	keys.reverse()
	var mapping={}
	for id in keys: mapping[id]=out.add_atom(g.atoms[id].element,Vector2.ONE-g.atoms[id].position)
	for b in g.bonds: out.set_bond(mapping[b.b],mapping[b.a],b.order)
	return out

func run():
	var rng=RandomNumberGenerator.new()
	rng.seed=237
	var dir=DirAccess.create_temp("repair")
	var lab=Lab.new()
	root.add_child(lab)
	lab.folder=dir.get_current_dir()
	for grade in [10,11,12]:
		for level in 10:
			var unique=[]
			for i in 8:
				var code=Chem.codes(level,grade)[i]
				var exact=Chem.template(code,true)
				var target=Chem.template(code,level<4)
				var key=Chem.signature(target)
				assert(key!="" and key not in unique,str(code))
				unique.append(key)
				for id in exact.atoms: assert(Chem.free_slots(exact,id)==0)
				assert(Chem.formula(exact,true)==Chem.formula(target,level<4))
				assert(Chem.signature(flipped(target))==key)
				for alt in Chem.targets(level,i,grade):
					assert(Chem.formula(Chem.template(alt,true),true)==Chem.formula(exact,true))
				for pass_id in 3:
					var g=Chem.start_graph(level,i,grade,rng)
					assert(Chem.signature(g)!=key,"Solved on entry "+str([level,i,code]))
					if level==6:
						assert(Chem.formula(g,false)==Chem.formula(target,false))
						assert(Chem.signature(g)!="")
						for alt in Chem.targets(level,i,grade):
							assert(Chem.signature(g)!=Chem.signature(Chem.template(alt)))
					if level==4 and i>=4: assert(g.bonds.size()<g.atoms.size()-1)
			await process_frame
	lab.start(11)
	lab.open_puzzle(8)
	assert(lab.state.active==-1)
	lab.open_puzzle(0)
	await process_frame
	lab.board.add("H",-1,Vector2(80,90))
	lab.undo()
	assert(lab.graph.atoms.size()==4)
	lab.redo()
	assert(lab.graph.atoms.size()==5)
	lab.start(11)
	assert(lab.graph.atoms.size()==5)
	lab.reset()
	lab.board.add("H",0,Vector2.INF)
	assert(0 in lab.state.records)
	for id in range(1,81):
		lab.open_puzzle(id)
		assert(lab.state.active==id)
		if id in [48,80]:
			lab.start(11)
			assert(lab.board.keep_atoms and lab.tools.size()==2)
			var original=lab.graph.snapshot()
			lab.board.size=Vector2(300,255)
			lab.choose("×")
			lab.board.tap(lab.board.point(0))
			lab.board.add("C",0,Vector2.INF)
			assert(lab.graph.snapshot()==original)
		repair(lab)
		assert(lab.board.frozen and lab.advance.visible)
		if id%4==0: await process_frame
	lab.start(11)
	assert(lab.state.records.size()==80 and lab.state.medal)
	lab.start(12)
	assert(lab.state.records.is_empty())
	print("PASS: 720 damaged graphs, 240 grade targets, valence, isomers, orientation, undo, saves and bonus")
	quit()

# Keep matching atoms in the damaged graph. Repair it with the same gestures
# as a player, including cycling bond orders and reconnecting fragments.
func repair(lab):
	var g=lab.graph
	var expected=lab.target
	var board=lab.board
	board.size=Vector2(300,255)
	var ids={}
	var spare=g.atoms.keys()
	for id in expected.atoms:
		for old in spare:
			if g.atoms[old].element==expected.atoms[id].element:
				ids[id]=old
				spare.erase(old)
				break
	for old in spare:
		if board.frozen: return
		g.remove_atom(old)
		lab.edited(-1,true)
	for b in g.bonds.duplicate():
		if board.frozen: return
		var index=expected.bond_index(ids.find_key(b.a),ids.find_key(b.b))
		if index<0 or expected.bonds[index].order!=b.order:
			board.tool="×"
			board.change_bond(b.a,b.b)
	board.tool=""
	for id in expected.atoms:
		if board.frozen: return
		if not ids.has(id):
			ids[id]=g.next_id
			board.add(expected.atoms[id].element,-1,Vector2(100,130))
	for b in expected.bonds:
		if board.frozen: return
		var a=ids[b.a]
		var z=ids[b.b]
		if g.bond_index(a,z)>=0: continue
		for step in b.order:
			if board.frozen: return
			board.change_bond(a,z)
