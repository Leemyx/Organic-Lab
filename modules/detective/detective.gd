extends "res://modules/organic_game.gd"

const Rounds=preload("res://modules/connect/rounds.gd")
const Data=preload("res://modules/connect/library.gd")
const Board=preload("res://modules/connect/board.gd")
const COLORS=["8de9ff","a0ecd0","ffcf88","cfbaff","ffa9aa","91dfed","ffc2e4","c1ed91","ffcc84","ffd879"]
signal level_completed
var board
var levels=[]
var next_button:Button
var indicator:Label

func _init():
	name="ChemicalConnect"
	auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED

func defaults()->Dictionary:
	return {active=-1,runs={},best={},history={},bonus=false}

func run_data():
	return state.runs[state.active]

func current():
	return run_data().rounds[run_data().index]

func progress_count():
	var total=state.best.size()*5
	for i in state.runs:
		if i<10 and not state.best.has(i):
			var r=state.runs[i]
			total+=r.index+int(r.links.size()==r.rounds[r.index].edges.size())
	return total

func open_level(i):
	if i>0 and not state.best.has(i-1): return
	state.active=i
	if not state.runs.has(i):
		var puzzles=[Rounds.chain(rank)] if i==10 else Rounds.campaign(i,rank,state.history.get(i,[]))
		state.runs[i]={rounds=puzzles,index=0,links=[],errors=0,hints=0,points=0,finished=false}
	show_page()

func map_page():
	state.active=-1
	show_page()

func show_page():
	message=""
	render()
	persist()
	var parent=get_parent()
	while parent and not parent is ScrollContainer: parent=parent.get_parent()
	if parent: parent.scroll_vertical=0

func render():
	board=null
	levels=[]
	accent=Color(COLORS[maxi(0,state.active)%10])
	begin("Conexiuni chimice")
	if state.active<0:
		draw_map()
	elif run_data().finished:
		results()
	else:
		play()

func banner(caption,celebrate=false):
	var art=Control.new()
	art.custom_minimum_size.y=86
	art.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(art)
	art.draw.connect(func():
		var w=art.size.x
		var panel=StyleBoxFlat.new()
		panel.bg_color=Color("193752")
		panel.set_corner_radius_all(20)
		art.draw_style_box(panel,Rect2(Vector2.ZERO,art.size))
		var previous=Vector2.ZERO
		for i in 10:
			var point=Vector2(18+(w-36)*i/9,26+8*sin(i*1.7))
			if i: art.draw_line(previous,point,Color("7aa6c0"),3,true)
			previous=point
			art.draw_circle(point,10,Color(COLORS[i]) if celebrate or state.best.has(i) else Color(COLORS[i]).darkened(.35))
			art.draw_circle(point-Vector2(3,3),3,Color("d5f5ff"))
		art.draw_string(art.get_theme_default_font(),Vector2(0,70),caption,HORIZONTAL_ALIGNMENT_CENTER,w,16,Color.WHITE)
	)
	if motion and celebrate:
		art.pivot_offset=Vector2(150,43)
		art.scale=Vector2(.75,.75)
		art.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(art,"scale",Vector2.ONE,.55)

func draw_map():
	var stars=0
	for b in state.best.values(): stars+=b.stars
	banner("%d%%   ·   %d/50 runde   ·   %d/30 ★"%[progress_count()*2,progress_count(),stars])
	if state.best.size()==10:
		label("★ Maestrul conexiunilor",20)
		action("Lanț bonus"+("  ✓" if state.bonus else ""),open_level.bind(10),self,true)
	for i in 10:
		var unlocked=i==0 or state.best.has(i-1)
		var bar=row()
		var node=Control.new()
		node.custom_minimum_size.x=46
		node.mouse_filter=MOUSE_FILTER_IGNORE
		bar.add_child(node)
		node.draw.connect(draw_node.bind(node,i,unlocked))
		var text=Data.TITLES[i]
		if state.best.has(i):
			var b=state.best[i]
			text+="\n"+"★".repeat(b.stars)+"  ·  "+str(b.points)+" puncte"
		if state.runs.has(i) and not state.runs[i].finished:
			text+="\nContinuă · "+str(state.runs[i].index+1)+"/5"
		accent=Color(COLORS[i])
		var b=action(text,open_level.bind(i),bar,unlocked and not state.best.has(i))
		if not unlocked:
			var locked=b.get_theme_stylebox("disabled")
			locked.bg_color=Color("162d47").lerp(accent,.18)
			locked.border_color=accent.darkened(.32)
		b.disabled=not unlocked
		show_unlock(i,b)
		levels.append(b)
	label("Termină un nivel pentru a-l deschide pe următorul. Poți rejuca orice nivel încheiat.",14)

func draw_node(node,i,unlocked):
	var c=node.size*.5
	var tone=Color(COLORS[i]) if unlocked else Color(COLORS[i]).lerp(Color("8ca5bf"),.4)
	node.draw_line(Vector2(c.x,0),Vector2(c.x,node.size.y),tone,3)
	node.draw_circle(c,20,Color("14334b"))
	node.draw_circle(c,17,tone)
	node.draw_string(node.get_theme_default_font(),Vector2(0,c.y+6),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,node.size.x,16,Color("142c46"))

func play():
	var r=run_data()
	var i=state.active
	var p=current()
	var bar=back_button.get_parent()
	bar.get_child(1).hide()
	action("Hartă",map_page,bar)
	indicator=label("",14,bar)
	label(("%d · "%(i+1)+Data.TITLES[i]) if i<10 else "Bonus · Nume → formulă → structură",17)
	var task=Data.TASKS[i] if i<10 else "Leagă numele de formulă, apoi formula de structură."
	if i==9 and r.index in [1,3,4]: task="Formule generale · catene deschise, o singură funcțiune."
	if p.extra!="": task+=" Un răspuns în plus."
	elif p.left.size()<p.edges.size() or p.right.size()<p.edges.size():
		if i!=5: task+=" Refolosește cărțile."
	label(task,14)
	add_theme_constant_override("separation",5)
	board=Board.new()
	board.setup(p,r.links,motion,large,accent)
	board.linked.connect(attempt)
	board.selected_card.connect(note)
	add_child(board)
	var foot=row()
	status.reparent(foot)
	status.size_flags_stretch_ratio=2.1
	status.visible=true
	status.custom_minimum_size.y=48
	note("Trage o linie sau atinge două cărți." if not r.links.size() else "Continuă legăturile.")
	next_button=action("Indiciu",proceed,foot,true)
	update_progress()

func note(text,ok=true):
	status.text=text
	status.modulate=Color("a4f4db" if ok else "ffafa9")

func complete():
	return run_data().links.size()==current().edges.size()

func update_progress():
	var r=run_data()
	indicator.text="Runda %d/%d\n%d/%d legături"%[r.index+1,r.rounds.size(),r.links.size(),current().edges.size()]
	if complete():
		next_button.text="Vezi rezultatul" if r.index==r.rounds.size()-1 else "Runda următoare  ›"
		note("Rundă completă!"+(" Ai evitat răspunsul în plus." if current().extra!="" else ""))

func attempt(a,b):
	var r=run_data()
	var p=current()
	var pair=Vector2i(a,b)
	if complete() or pair in r.links: return
	var correct=false
	var explanation=""
	for e in p.edges:
		if e[0]!=a: continue
		if e[1]==b: correct=true
		elif Vector2i(a,e[1]) not in r.links:
			explanation=p.left[a].replace("\n"," ")+" → "+p.right[e[1]].replace("\n"," ")+". "+e[2]
	if correct:
		r.links.append(pair)
		r.points+=100
		note("Corect! +100 puncte")
	else:
		r.errors+=1
		note(explanation if explanation!="" else "Ai găsit deja toate legăturile acestei cărți.",false)
	board.flash(pair,correct)
	answer_checked.emit(correct)
	update_progress()
	persist()

func proceed():
	var r=run_data()
	if not complete():
		if rank==2 and r.errors==0:
			note("La nivel avansat, indiciul devine disponibil după prima greșeală.")
			return
		for e in current().edges:
			var pair=Vector2i(e[0],e[1])
			if pair not in r.links:
				if board.hint!=pair: r.hints+=1
				board.hint=pair
				board.chosen=Board.NONE
				board.queue_redraw()
				note("Unește cărțile aurii. "+e[2])
				persist()
				return
	if r.index+1<r.rounds.size():
		r.index+=1
		r.links=[]
	else:
		r.finished=true
		var i=state.active
		if i==10:
			state.bonus=true
		else:
			if not state.best.has(i): new_level=i+1
			var best=state.best.get(i,{points=0,stars=0})
			state.best[i]={points=maxi(best.points,score()),stars=maxi(best.stars,rating())}
			state.history[i]=r.rounds.map(func(p): return p.key)
			level_completed.emit()
		answer_checked.emit(true)
	show_page()

func score():
	var r=run_data()
	return maxi(r.points/2,r.points-10*r.errors-15*r.hints)

func rating():
	var loss=run_data().errors+run_data().hints
	return 3 if loss<=1 else 2 if loss<=5 else 1

func results():
	var i=state.active
	var r=run_data()
	if world:
		actor.react("celebrate")
		var line=row()
		FX.stars(label("",25,line),rating(),world.shell.preferences)
		FX.count_up(label("",20,line),"%d puncte",score(),world.shell.preferences)
	else: banner("★ ".repeat(rating())+" · %d puncte"%score(),true)
	label("Lanțuri complete!" if i==10 else Data.TITLES[i]+" · nivel încheiat!",20)
	label("%d încercări greșite · %d indicii"%[r.errors,r.hints])
	if i<10:
		label("Record · %d puncte"%state.best[i].points)
		if state.best.size()==10: label("★ Maestrul conexiunilor · ai deblocat lanțurile bonus!")
	if i<10: action("Nivelul următor" if i<9 else "Joacă bonusul",leave.bind(i+1),self,true)
	action("Rejoacă",leave.bind(i))
	action("Harta nivelurilor",leave.bind(-1))

func leave(destination):
	state.runs.erase(state.active)
	if destination<0: map_page()
	else: open_level(destination)
