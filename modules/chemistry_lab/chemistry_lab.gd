extends "res://modules/organic_game.gd"

signal reaction_completed
const Chem=preload("res://modules/chemistry_lab/repair_rules.gd")
const Board=preload("res://modules/chemistry_lab/repair_board.gd")
const Graph=preload("res://modules/molecule_builder/molecule_graph.gd")
const PALETTE=["96e8fe","b9f4c8","ffca97","ffafbe","c2b8ff"]
var graph
var board
var target
var keys=[]
var level_buttons=[]
var puzzle_buttons=[]
var tools={}
var meter:Label
var instruction:Label
var advance:Button
var controls
var undo_button
var redo_button
var rng=RandomNumberGenerator.new()

func _init():
	name="MolecularRepair"
	auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED

func defaults()->Dictionary:
	return {active=-1,chapter=-1,records={},games={},medal=false}

func start(level:int):
	rng.randomize()
	super.start(level)

func chapter():
	return int(state.active/8.0)

func game():
	return state.games[state.active]

func completed(level):
	var count=0
	for i in 8:
		if state.records.has(level*8+i): count+=1
	return count

func unlocked(level):
	return level==0 or completed(level-1)==8

func show_chapter(level):
	if level>=0 and not unlocked(level): return
	state.active=-1
	state.chapter=level
	refresh()

func refresh():
	message=""
	render()
	persist()
	var parent=get_parent()
	while parent and not parent is ScrollContainer: parent=parent.get_parent()
	if parent: parent.scroll_vertical=0

func open_puzzle(id):
	var level=int(id/8.0)
	if id<0 or id>80 or not unlocked(level): return
	state.active=id
	state.chapter=level
	if not state.games.has(id):
		var g
		if id==80:
			g=Chem.template("CCCCCCC")
		else:
			g=Chem.start_graph(level,id%8,rank,rng)
		Board.layout(g)
		state.games[id]={initial=g.snapshot(),current=g.snapshot(),moves=0,hints=0,errors=0,solved=false,keep_atoms=level in [6,10]}
	refresh()

func render():
	begin("Repară moleculele")
	level_buttons=[]
	puzzle_buttons=[]
	tools={}
	board=null
	if state.active>=0: editor()
	elif state.chapter>=0: puzzle_list()
	else: level_map()

func level_map():
	var stars=0
	for record in state.records.values(): stars+=record.stars
	label("%d%%   ·   %d/80 reparații   ·   %d ★"%[int(state.records.size()*100/80.0),state.records.size(),stars],17)
	if state.records.size()==80:
		label("★ Maestrul molecular · titlu câștigat!",19)
		action("Bonus · Heptanul misterios"+(" ✓" if state.medal else ""),open_puzzle.bind(80),self,true)
	for i in 10:
		var line=row()
		accent=Color(PALETTE[i%5])
		var node=Control.new()
		node.custom_minimum_size=Vector2(48,52)
		line.add_child(node)
		node.draw.connect(draw_node.bind(node,i))
		var b=action(Chem.LEVELS[i]+"   ·   %d/8"%completed(i),show_chapter.bind(i),line,unlocked(i))
		b.disabled=not unlocked(i)
		show_unlock(i,b)
		level_buttons.append(b)
	label("Repară cele opt molecule pentru a deschide nivelul următor.",15)

func draw_node(node,i):
	var p=node.size*.5
	node.draw_line(Vector2(p.x,-4),Vector2(p.x,node.size.y+4),Color("6587a5"),3,true)
	var tone=Color(PALETTE[i%5]) if unlocked(i) else Color("94a7bf")
	node.draw_circle(p,21,Color("11304b"))
	node.draw_circle(p,17,tone)
	node.draw_arc(p,21,-PI*.5,TAU*completed(i)/8.0-PI*.5,36,Color("61efba"),3,true)
	node.draw_string(node.get_theme_default_font(),Vector2(0,p.y+6),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,node.size.x,16,Color("142c46"))

func moves_text(count):
	return "1 mutare" if count==1 else "%d mutări"%count

func puzzle_list():
	var level=state.chapter
	action("‹ Harta nivelurilor",show_chapter.bind(-1))
	label("%d · %s"%[level+1,Chem.LEVELS[level]],19)
	label(Chem.OBJECTIVES[level])
	for i in 8:
		var id=level*8+i
		var text=Chem.NAMES[Chem.codes(level,rank)[i]]
		if level==6 and i>=6: text="Izomer ramificat · "+["C₅H₁₂","C₆H₁₄"][i-6]
		if id in state.records:
			var record=state.records[id]
			text+=" · "+"★".repeat(record.stars)+" · "+moves_text(record.moves)
		elif id in state.games: text+=" · continuă"
		puzzle_buttons.append(action(str(i+1)+"   "+text,open_puzzle.bind(id),self,id not in state.records))

func editor():
	var level=chapter()
	var id=state.active
	var index=id%8
	var g=game()
	var explicit_h=level<4
	var codes=Chem.targets(level,index,rank) if id<80 else Chem.BONUS
	keys=[]
	for code in codes: keys.append(Chem.signature(Chem.template(code,explicit_h)))
	target=Chem.template(codes[0],explicit_h)
	graph=Graph.new()
	graph._restore(g.current.duplicate(true),"")
	var bar=back_button.get_parent()
	bar.get_child(1).hide()
	action("Hartă",show_chapter.bind(-1),bar)
	if id<80: action("%d · %d/8"%[level+1,index+1],show_chapter.bind(level),bar)
	add_theme_constant_override("separation",5)
	var title=Chem.NAMES[codes[0]] if codes.size()==1 else "Izomer ramificat"
	label(title+" · "+Chem.formula(target,explicit_h),19)
	instruction=label("",15)
	board=Board.new()
	board.set_meta("puzzle",id)
	board.graph=graph
	board.explicit_h=explicit_h
	# An older unfinished puzzle may need its missing atoms restored first.
	board.keep_atoms=g.get("keep_atoms",false)
	board.motion=motion
	board.edited.connect(edited)
	board.info.connect(note)
	add_child(board)
	var toolbar=row()
	var elements=[]
	for e in ["C","H","O","N"]:
		if e in target.composition() and (not explicit_h or e=="H" or level>0): elements.append(e)
	if board.keep_atoms: elements.clear()
	for value in [""]+elements+["×"]:
		var b=action("Leagă" if value=="" else value,choose.bind(value),toolbar)
		if value=="": b.size_flags_stretch_ratio=1.55
		if value in Graph.VALENCE:
			b.add_to_group(&"touch_drag")
			b.set_drag_forwarding(drag.bind(value,b),Callable(),Callable())
		tools[value]=b
	controls=row()
	undo_button=action("↶",undo,controls)
	undo_button.tooltip_text="Anulează"
	redo_button=action("↷",redo,controls)
	redo_button.tooltip_text="Refă"
	action("Reia",reset,controls)
	action("Așază",arrange,controls)
	action("Indiciu",hint,controls)
	for b in controls.get_children():
		b.size_flags_stretch_ratio=.62 if b in [undo_button,redo_button] else 1.22
		b.add_theme_font_size_override("font_size",14 if large else 13)
	meter=label("",15)
	move_child(status,get_child_count()-1)
	advance=action("Puzzle următor",next_puzzle,self,true)
	advance.hide()
	choose("H" if level==0 else "×" if level==1 else "")
	if level==0: note("Atinge + sau trage H spre atom.")
	elif level==1: note("Cu ×, atinge atomul în plus.")
	elif board.keep_atoms: note("Păstrează atomii. Rupe o legătură cu ×, apoi folosește Leagă.")
	elif level<4: note("Atinge o linie pentru a schimba ordinul. Punctele indică valența.")
	else: note("H se completează automat. × șterge un atom sau o legătură.")
	update_meter()

func choose(value):
	if board.frozen: return
	board.cursor=Vector2.INF
	board.tool=value
	board.selected=-1
	board.queue_redraw()
	for key in tools:
		var active=key==value
		var c=Board.Canvas.ELEMENT_COLORS.get(key,Color("ffbfba") if key=="×" else accent)
		for mode in ["normal","hover","focus","pressed"]:
			var style=tools[key].get_theme_stylebox(mode)
			style.bg_color=c if active else Color("254562")
			tools[key].add_theme_color_override("font_"+("" if mode=="normal" else mode+"_")+"color",Color("132942") if active else Color.WHITE)
	if value=="×": note("Atinge o legătură pentru a o rupe." if board.keep_atoms else "Atinge atomul sau legătura de eliminat.")
	elif value=="": note("Atinge o linie sau doi atomi. Trage un atom pentru a-l muta.")
	else: note("Atinge + sau un atom pentru a adăuga "+value+".")

func drag(_pos,value,b):
	choose(value)
	var preview=Label.new()
	preview.text=value
	preview.add_theme_font_size_override("font_size",26)
	b.set_drag_preview(preview)
	return value

func note(text,error=false):
	status.visible=true
	status.text=text
	status.modulate=Color("ffaea0" if error else "9af1cc")
	if error:
		game().errors+=1
		answer_checked.emit(false)
		persist()

func update_meter():
	var g=game()
	undo_button.disabled=graph.history.is_empty()
	redo_button.disabled=graph.redo_history.is_empty()
	meter.text="Acum · %s   |   %s"%[Chem.formula(graph,board.explicit_h),moves_text(g.moves)]
	instruction.text=Chem.OBJECTIVES[chapter()] if chapter()<10 else "Creează o singură ramificație, cu un carbon legat de trei alți atomi C."
	if chapter()>=4 and rank==0: instruction.text+=" H automat."

func distance_to_goal(m):
	var result=0
	for e in Graph.VALENCE:
		result+=abs(m.composition().get(e,0)-target.composition().get(e,0))
	for id in m.atoms:
		var free=Chem.free_slots(m,id)
		if board.explicit_h or free<0: result+=abs(free)
	for order in [1,2,3]:
		result+=abs(m.bonds.filter(func(b): return b.order==order).size()-target.bonds.filter(func(b): return b.order==order).size())
	return result

func edited(id,structural):
	var g=game()
	var previous=Graph.new()
	previous._restore(g.current.duplicate(true),"")
	g.current=graph.snapshot()
	if structural: g.moves+=1
	board.selected=-1
	board.queue_redraw()
	update_meter()
	if Chem.signature(graph) in keys:
		finish(id)
	elif structural:
		var worse=distance_to_goal(graph)>distance_to_goal(previous)
		var temporary=chapter() in [5,6,10] and graph.composition()==target.composition() and graph.bonds.size()<graph.atoms.size()-1
		if temporary: worse=false
		if Chem.signature(graph)!="" and distance_to_goal(graph)==0: worse=true
		# Rearranging an isomer can pass through several valid intermediate graphs.
		if board.keep_atoms and Chem.formula(graph,false)!=Chem.formula(target,false):
			worse=false
		board.flash(id,not worse)
		if worse: note(feedback_text(),true)
		elif temporary or board.keep_atoms:
			note("Verifică formula și poziția legăturilor.")
		else:
			note(feedback_text())
			answer_checked.emit(true)
	else: note("Poziția s-a schimbat. Verifică legăturile.")
	persist()

func feedback_text():
	if state.active<3: return advice()
	for atom in graph.atoms:
		if Chem.free_slots(graph,atom)<0: return advice()
	if graph.composition()!=target.composition(): return "Compară numărul de atomi cu formula cerută."
	if graph.bonds.size()<graph.atoms.size()-1: return "Molecula are fragmente separate."
	if Chem.formula(graph,board.explicit_h)!=Chem.formula(target,board.explicit_h):
		return "Verifică ordinul legăturilor și numărul de hidrogeni."
	return "Formula se potrivește. Verifică structura."

func advice():
	for id in graph.atoms:
		if Chem.free_slots(graph,id)<0:
			var e=graph.atoms[id].element
			return e+" depășește valența "+str(Graph.VALENCE[e])+". Redu ordinul sau șterge o legătură."
	for e in Graph.VALENCE:
		var diff=target.composition().get(e,0)-graph.composition().get(e,0)
		if diff>0: return "Mai ai nevoie de %d × %s."%[diff,e]
		if diff<0: return "Ai %d × %s în plus."%[-diff,e]
	if graph.bonds.size()<graph.atoms.size()-1: return "Unește fragmentele. Atinge doi atomi cu valență liberă."
	for order in [3,2,1]:
		var count=target.bonds.filter(func(b): return b.order==order).size()
		if count>graph.bonds.filter(func(b): return b.order==order).size():
			return "Caută locul unei legături "+["","simple","duble","triple"][order]+"."
	return "Verifică poziția ramificațiilor și a grupelor."

func hint():
	var g=game()
	g.hints+=1
	var text=advice()
	if g.hints>=2:
		if chapter()>=4:
			var branches=0
			for id in target.atoms:
				if Chem.neighbors(target,id).size()>2: branches+=1
			text="Modelul are %d puncte de ramificare. "%branches+text if keys.size()==1 else "Mută un carbon de la capăt spre interiorul catenei."
		else: text+=" C are valența 4, O are 2, N are 3, H are 1."
	if g.hints>=3 and rank!=2:
		var example=Chem.codes(chapter(),rank)[state.active%8] if state.active<80 else Chem.BONUS[0]
		text="Un model · "+Chem.condensed(example)+". Parantezele arată ramuri." if chapter()>=4 else "Model · "+str(target.bonds.size())+" legături între atomi. "+advice()
	note(text)
	persist()

func reset():
	graph.restart_from(game().initial)
	edited(-1,false)
	note("Ai revenit la structura inițială.")

func arrange():
	graph._remember()
	Board.layout(graph)
	edited(-1,false)

func undo():
	if graph.history.is_empty(): return
	graph.undo()
	edited(-1,false)
	note("Ultima acțiune a fost anulată.")

func redo():
	if graph.redo_history.is_empty(): return
	graph.redo()
	edited(-1,false)
	note("Acțiunea a fost refăcută.")

func finish(id):
	var g=game()
	g.solved=true
	board.frozen=true
	board.flash(id,true)
	controls.hide()
	tools[""].get_parent().hide()
	var stars=3 if g.errors+g.hints<=1 else 2 if g.errors+g.hints<=5 else 1
	var key=state.active
	var result="Moleculă reparată! "+"★".repeat(stars)
	if key==80:
		state.medal=true
		result="★ Expert în izomerie!"
	elif key<80:
		if not state.records.has(key) and completed(chapter())==7: new_level=chapter()+1
		var best=state.records.get(key,{moves=g.moves,stars=0})
		state.records[key]={moves=mini(g.moves,best.moves),stars=maxi(stars,best.stars)}
		if completed(chapter())==8: result="Nivel încheiat! "+"★".repeat(stars)
		if state.records.size()==80: result="★ Maestrul molecular! Ai deblocat bonusul."
	note(result)
	instruction.text="Structura și valențele sunt corecte."
	advance.text="Înapoi la hartă" if key==80 or completed(chapter())==8 else "Puzzle următor"
	advance.show()
	if world: actor.react("celebrate")
	if (world and world.shell.preferences.moves("celebrate")) or (not world and motion):
		board.pivot_offset=board.size*.5
		var celebration=board.create_tween()
		celebration.tween_property(board,"scale",Vector2(.96,.96),.1)
		celebration.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(board,"scale",Vector2.ONE,.35)
		advance.modulate.a=0
		advance.create_tween().tween_property(advance,"modulate:a",1.0,.35)
	state.games.erase(key)
	state.active=-1
	state.chapter=-1
	answer_checked.emit(true)
	reaction_completed.emit()

func next_puzzle():
	var key=board.get_meta("puzzle")
	if key<80 and completed(int(key/8.0))<8:
		for offset in range(1,9):
			var next=key-key%8+(key+offset)%8
			if next not in state.records:
				open_puzzle(next)
				return
	show_chapter(-1)
