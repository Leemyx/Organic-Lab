extends "res://modules/adventure/round.gd"

const Chem=preload("res://modules/adventure/chemistry.gd")
const Preview=preload("res://modules/adventure/preview.gd")
const HELP=[
	"Atinge o formulă și un recipient sau trage formula în el.",
	"Trage formula sau atinge cartea și locul ei.",
	"Elimină prin atingere cărțile care contrazic indiciile.",
	"Unește sarcinile în cel mai mic raport neutru.",
	"Mergi fără diagonale. Atinge verde pentru a reveni.",
	"Echilibrează talerele cu + și −."
]
const NOTES={
	"Metal":"Metalul este un element, de exemplu Fe.",
	"Nemetal":"Nemetale întâlnim și în molecule ca O₂ sau N₂.",
	"Oxid":"Oxizii conțin două elemente, unul fiind oxigenul.",
	"Acid":"Acizii din joc pot ceda protoni în apă. (aq) indică soluția apoasă.",
	"Bază":"Bazele din joc sunt hidroxizi metalici.",
	"Sare":"Sărurile din joc au un cation și un anion provenit dintr-un acid.",
	"Simplă":"Substanța simplă conține un singur element.",
	"Compusă":"Compusul conține cel puțin două elemente."
}
var activity=-1
var session={}
var task={}
var arena
var notice
var level_keys=[]
var recent_unlock=""
var menu_keys=[]
var items={}
var bins={}
var old_angle=0.0
var tip_button:Button

func game_store(i):
	return shell.progress.activity(Catalog.INORGANIC,Catalog.GAMES[i],rank)

func rating_for(i,l):
	return game_store(i).ratings.get(l,0)

func earned_for(i):
	var total=0
	for l in 10: total+=rating_for(i,l)
	return total

func preview(i,parent,h=95):
	var art=Preview.new()
	art.game=i
	art.custom_minimum_size.y=h
	return add_item(art,parent)

func show_cards():
	label_for("Activități interactive",24)
	var tiles=grid()
	menu_keys=[]
	for i in 6:
		var tile=add_item(PanelContainer.new(),tiles)
		tile.size_flags_horizontal=SIZE_EXPAND_FILL
		var surface=style(i)
		if shell.preferences.palette=="science_lab" and not shell.preferences.options.contrast: surface.bg_color=Color(Art.SKY[i])
		tile.add_theme_stylebox_override("panel",surface)
		var col=add_item(VBoxContainer.new(),tile)
		var art=preview(i,col)
		var b=button(Chem.NAMES[i]+"\n★ %d/30"%earned_for(i),show_levels.bind(i).call_deferred,5,col)
		b.custom_minimum_size.y=77
		b.add_theme_font_size_override("font_size",16 if shell.preferences.large_text else 15)
		menu_keys.append(b)
		# Give the entire tile a single mouse and touch target.
		var image_button=add_item(Button.new(),tile)
		image_button.flat=true
		image_button.modulate.a=0
		image_button.focus_mode=FOCUS_NONE
		image_button.accessibility_name=Chem.NAMES[i]
		image_button.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		if not shell.preferences.quiet:
			image_button.mouse_entered.connect(FX.hover.bind(tile,shell.preferences,true,true))
			image_button.mouse_exited.connect(FX.hover.bind(tile,shell.preferences,false,true))
			art.play_preview(i*0.06)
			image_button.mouse_entered.connect(art.play_preview)
			image_button.button_down.connect(art.play_preview)
			b.focus_entered.connect(art.play_preview)
		image_button.pressed.connect(show_levels.bind(i).call_deferred)

func game_page(title,back):
	page(title,back.call_deferred)
	avatar.hide()
	var icon=preview(activity,title_bar,59)
	icon.custom_minimum_size.x=79
	title_bar.move_child(icon,0)
	body.add_theme_constant_override("separation",7)

func show_levels(i):
	activity=i
	session={}
	task={}
	game_page(Chem.NAMES[i],Callable(self,"map_page"))
	label_for("%s   ·   ★ %d/30"%[Catalog.LABELS[rank],earned_for(i)])
	label_for(Catalog.SKILLS[i],16)
	var pending=game_store(i).sessions if shell.preferences.options.resume else {}
	var layout=grid()
	level_keys=[]
	for l in 10:
		var stars_here=rating_for(i,l)
		var text="Nivelul %d\n"%(l+1)+"★".repeat(stars_here)+"☆".repeat(3-stars_here)
		if pending.has(l): text="Continuă %d\n%d / 6"%[l+1,pending[l].index+1]
		var b=button(text,begin_game.bind(l).call_deferred,1 if stars_here else 4,layout)
		b.disabled=l>0 and not rating_for(i,l-1)
		if b.disabled:
			b.text="Nivelul %d\nBlocat"%(l+1)
			b.modulate.a=.63
		if recent_unlock==str([rank,i,l]) and not b.disabled:
			FX.unlock(b,shell.preferences)
			recent_unlock=""
		level_keys.append(b)
	label_for("Rezolvă cele șase provocări pentru a debloca nivelul următor.",15)

func begin_game(l):
	if l and not rating_for(activity,l-1): return
	var pool=game_store(activity).sessions if shell.preferences.options.resume else {}
	if not pool.has(l):
		pool[l]={level=l,index=0,rounds=Chem.series(activity,l,rank),mistakes=0,tips=0,perfect=0}
	session=pool[l]
	display_round()

func leave_session():
	if shell.preferences.options.confirm and not task.done:
		shell.settings_page.confirm("Părăsești activitatea?",show_levels.bind(activity))
	else: show_levels(activity)

func display_round():
	task=session.rounds[session.index]
	if not task.has("done"): task.merge({done=false,tip=false,wrong=false,message=""})
	game_page(Chem.NAMES[activity],leave_session)
	var back=body.get_child(1)
	var line=grid(3)
	back.reparent(line)
	back.text="‹ Înapoi"
	for mode_name in ["normal","hover","pressed"]: back.get_theme_stylebox(mode_name).set_content_margin_all(2)
	back.add_theme_font_size_override("font_size",15)
	label_for("Niv. %d\n%d/6"%[session.level+1,session.index+1],13,line)
	title_bar.get_child(0).hide()
	avatar.show()
	avatar.react("focus")
	tip_button=game_button("Indiciu",give_hint,2,line,14)
	bar(session.index+int(task.done),6)
	notice=label_for("",14)
	arena=add_item(VBoxContainer.new())
	arena.add_theme_constant_override("separation",5)
	old_angle=angle() if activity==5 else 0.0
	paint_task()
	if shell.preferences.options.tutorial and session.index==0 and not task.done and not task.get("guided",false):
		arena.hide()
		notice.text=HELP[activity]
		tip_button.disabled=true
		button("Începe",func():
			task.guided=true
			arena.show()
			paint_task()
			body.get_child(-1).queue_free())
	save()

func paint_task():
	tip_button.disabled=task.done or (rank==2 and not task.wrong)
	tip_button.text="După o încercare" if rank==2 and not task.wrong else "Indiciu"
	for child in arena.get_children():
		arena.remove_child(child)
		child.queue_free()
	items={}
	bins={}
	notice.text=task.message if task.message!="" else HELP[activity]
	var o=shell.preferences.options
	if task.get("bad",false):
		if not o.explain: notice.text=tr("Mai încearcă")
		if o.hints: notice.text+="\n"+Catalog.SKILLS[activity]
	if o.symbols and task.message!="": notice.text=("× " if task.get("bad",false) else "✓ ")+notice.text
	notice.add_theme_color_override("font_color",course_ink() if not o.feedback or not task.get("bad",false) else (Color("97334d") if course_ink().get_luminance()<.5 else Color("ffbda4")))
	match activity:
		0: sort_board()
		1: chain_board()
		2: deduction_board()
		3: ion_board()
		4: path_board()
		5: scale_board()
	if task.done:
		for b in arena.find_children("*","Button",true,false): b.disabled=true
		button("Vezi rezultatul" if session.index==5 else "Continuă  ›",next_task.call_deferred,1,arena)
	if not shell.preferences.quiet:
		notice.modulate.a=.4
		notice.create_tween().tween_property(notice,"modulate:a",1.0,.18)

func respond(text,ok=true,done=false):
	if task.done: return
	task.message=text
	task.bad=not ok
	if not ok:
		task.wrong=true
		session.mistakes+=1
	if done:
		task.done=true
		if not data.get("first_task",false):
			data.first_task=true
			call("collect_prizes")
		if not task.wrong: session.perfect+=1
	shell._play_feedback(ok)
	FX.pulse(notice,shell.preferences,ok)
	save()
	paint_task()

func next_task():
	if not task.done: return
	if session.index<5:
		session.index+=1
		display_round()
		return
	var penalty=session.mistakes+session.tips
	var stars_now=3 if penalty<=1 else 2 if penalty<=5 else 1
	var store=game_store(activity)
	var l=session.level
	if not rating_for(activity,l) and l<9: recent_unlock=str([rank,activity,l+1])
	store.ratings[l]=maxi(stars_now,rating_for(activity,l))
	store.sessions.erase(l)
	data.right[1]+=session.perfect
	data.total[1]+=6
	data.runs.append([Time.get_unix_time_from_system(),10+activity,session.perfect,6])
	if data.runs.size()>200: data.runs.pop_front()
	# Preserve the existing 3 XP milestones per activity across all grades.
	var before=shell.progress.xp()
	shell._record_activity("world"+str(activity),1+int(l>=4)+int(l==9))
	save()
	game_page("Nivelul %d încheiat!"%(l+1),show_levels.bind(activity))
	var actor=character(body,132,true)
	actor.react("celebrate")
	FX.stars(label_for("",36),stars_now,shell.preferences)
	FX.count_up(label_for(""),"%%d/6 fără greșeli · %d indicii"%session.tips,session.perfect,shell.preferences)
	var xp=shell.progress.xp()-before
	if xp:
		FX.count_up(label_for(""),"+%d XP",xp,shell.preferences)
		bar(shell.progress.xp()%75,75)
	if l<9: button("Nivelul următor",begin_game.bind(l+1).call_deferred,1)
	else: label_for("Ai încheiat toate cele 10 niveluri!")
	button("Joacă din nou",begin_game.bind(l).call_deferred,4)

func roomy():
	return get_viewport_rect().size.y>=850

# Godot finishes dispatching the touch before replacing the board.
# Discard queued gestures if navigation has already retired their controls.
func dispatch_game(origin,callback):
	if is_instance_valid(origin) and origin.is_visible_in_tree() and not origin.is_queued_for_deletion():
		callback.call()

func game_button(text,callback,color,parent,px=16):
	var dispatch=dispatch_game.bind(parent,callback)
	var b=button(text,dispatch.call_deferred,color,parent)
	if roomy():
		b.custom_minimum_size.y=[78,62,75,61,67,55][activity]
		if activity in [0,2]: px+=2
	b.add_theme_font_size_override("font_size",px+int(shell.preferences.large_text)*2)
	for state in ["normal","pressed","hover","disabled"]:
		b.get_theme_stylebox(state).set_content_margin_all(3)
	return b

func pick_tile(value):
	if task.done: return
	task.selected=value
	task.message=Chem.pretty(value)+" · "+("alege categoria." if activity==0 else "alege locul din lanț.")
	task.bad=false
	for k in items: items[k].modulate=Color.WHITE if k==value else Color(.81,.83,.91)
	notice.text=task.message
	notice.add_theme_color_override("font_color",Art.INK)
	save()

func start_tile_drag(_at,value,b):
	pick_tile(value)
	var ghost=Label.new()
	ghost.text=Chem.pretty(value)
	ghost.add_theme_font_size_override("font_size",20)
	ghost.add_theme_color_override("font_color",Art.INK)
	ghost.add_theme_stylebox_override("normal",style(2))
	b.set_drag_preview(ghost)
	return value

func can_place(_at,value):
	return value is String and items.has(value) and not task.done

func place_drag(_at,value,key):
	task.selected=value
	dispatch_game.call_deferred(bins[key],place.bind(key))

func tile_choice(value,parent):
	var b=game_button(Chem.pretty(value),pick_tile.bind(value),2 if task.selected==value else 4,parent,15)
	b.add_to_group(&"touch_drag")
	b.set_drag_forwarding(start_tile_drag.bind(value,b),Callable(),Callable())
	items[value]=b

func target_tile(key,text,parent):
	var b=game_button(text,place.bind(key),3,parent,15)
	b.set_drag_forwarding(Callable(),can_place,place_drag.bind(key))
	bins[key]=b

func sort_board():
	var cards=grid(2,arena)
	var limit=6 if roomy() else 4
	for s in task.remaining.slice(0,limit): tile_choice(s,cards)
	label_for("Sortate · %d/%d"%[task.placed.size(),task.cards.size()],14,arena)
	var containers=grid(2,arena)
	for category in task.bins:
		var stored=[]
		for s in task.placed:
			if task.cards[s]==category: stored.append(Chem.pretty(s))
		target_tile(category,category+"\n"+(" · ".join(stored) if stored.size() else "↓"),containers)
		if stored.size() and task.cards[task.placed.back()]==category and not shell.preferences.quiet:
			var bin=bins[category]
			bin.scale=Vector2(.95,.95)
			bin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(bin,"scale",Vector2.ONE,.24)

func place(key):
	var value=task.selected
	if task.done or value=="": return
	task.selected=""
	if activity==0:
		if task.cards[value]!=key:
			respond(NOTES[key]+" Mai încearcă.",false)
			return
		task.placed.append(value)
		task.remaining.erase(value)
		respond(Chem.pretty(value)+" · "+NOTES[key],true,task.remaining.is_empty())
	else:
		if key in task.locked: return
		if value not in task.answers[key]:
			respond("Verifică elementul păstrat și transformarea indicată de săgeată.",false)
			return
		task.work[key]=value
		task.locked.append(key)
		var explanation_text="Legătură corectă · "+Chem.pretty(value)+"."
		if value=="Combinare": explanation_text="Combinare · mai mulți reactanți dau un singur produs."
		if value=="Descompunere": explanation_text="Descompunere · carbonatul se separă în oxid și CO₂."
		if value=="Neutralizare": explanation_text="Neutralizare · acidul și baza formează sare și apă."
		respond(explanation_text,true,task.locked.size()==task.answers.size())

func chain_node(index,parent):
	var value=task.work[index]
	var text=Chem.pretty(value) if value!="" else "?"
	if task.answers.has(index) and index not in task.locked:
		target_tile(index,("× " if value!="" else "")+text,parent)
	else:
		game_button(text,func(): pass,1 if index in task.locked else 5,parent,15).disabled=true

func chain_board():
	if session.level==4:
		label_for("Potrivește tipul fiecărei reacții.",15,arena)
		var equations=Chem.equations(task.metal,task.anion)
		var steps=[2,0] if task.nodes[1]=="Descompunere" else [0,1]
		for k in [1,3]:
			label_for(Chem.equation_text(equations[steps[0 if k==1 else 1]]),16,arena)
			chain_node(k,arena)
		var choices=grid(2,arena)
		for s in task.tray:
			if s not in task.work: tile_choice(s,choices)
		return
	if task.correction: label_for("Înlocuiește formulele marcate cu ×.",15,arena)
	var top=grid(3,arena)
	chain_node(0,top)
	label_for(task.arrows[0]+"\n→",14,top)
	chain_node(1,top)
	if task.fork:
		label_for("Din aceeași bază pornesc două ramuri.",14,arena)
		var branches=grid(2,arena)
		for i in [2,3]:
			var col=add_item(VBoxContainer.new(),branches)
			col.size_flags_horizontal=SIZE_EXPAND_FILL
			label_for("↓ "+task.arrows[i-1],14,col)
			chain_node(i,col)
	else:
		for i in range(2,task.nodes.size()):
			var line=grid(2,arena)
			label_for("↳ "+task.arrows[i-1],14,line)
			chain_node(i,line)
	var tiles=grid(2,arena)
	for s in task.tray:
		if s not in task.work or task.correction: tile_choice(s,tiles)

func deduction_board():
	label_for(" • ".join(task.clues.slice(0,task.shown)),17,arena)
	var cards=grid(3 if task.choices.size()>6 else 2,arena)
	for s in task.choices:
		var removed=s in task.out
		var b=game_button(("× " if removed else "")+Chem.pretty(s),eliminate.bind(s),0 if removed else 1 if task.done else 4,cards,15)
		b.disabled=removed
		items[s]=b
	if task.shown<task.clues.size():
		button("Descoperă următorul indiciu",reveal_clue.call_deferred,3,arena)

func reveal_clue():
	task.shown=mini(task.shown+1,task.clues.size())
	task.message="Elimină o variantă incompatibilă."
	task.bad=false
	save()
	paint_task()

func conflict(s):
	var list=Chem.facts(s)
	if Chem.USES.has(s): list.append(Chem.USES[s])
	for fact in task.clues.slice(0,task.shown):
		if fact not in list: return fact
	return ""

func eliminate(s):
	if task.done or s in task.out: return
	var fact=conflict(s)
	if fact=="":
		respond("Această carte respectă indiciile vizibile. Păstreaz-o.",false)
		return
	task.out.append(s)
	var won=task.out.size()==task.choices.size()-1
	respond("Ai identificat "+Chem.pretty(task.target)+"!" if won else Chem.pretty(s)+" nu corespunde indiciului «"+fact+"».",true,won)

func ion_board():
	if session.level>=7: label_for("Corectează piesele deja așezate.",14,arena)
	var art=preview(3,arena,195 if roomy() else 119)
	art.plus=Chem.ion(task.a)
	art.minus=Chem.ion(task.b)
	art.pos_charge=Chem.CHARGE[task.a]
	art.neg_charge=-Chem.CHARGE[task.b]
	art.positive=task.plus*art.pos_charge
	art.negative=task.minus*art.neg_charge
	label_for("%d × %s   +   %d × %s   ·   sarcină %s"%[task.plus,art.plus,task.minus,art.minus,str(art.positive-art.negative)],16,arena)
	var controls=grid(2,arena)
	for sign in ["plus","minus"]:
		var symbol=art.plus if sign=="plus" else art.minus
		items[sign]=game_button("Adaugă "+symbol,modify_ion.bind(sign,1),4 if sign=="plus" else 0,controls)
		items[sign].disabled=task[sign]>=4
	for sign in ["plus","minus"]:
		game_button("− 1",modify_ion.bind(sign,-1),5,controls).disabled=task[sign]==0
	button("Verifică formula",check_ions.call_deferred,1,arena)

func modify_ion(sign,change):
	if task.done: return
	task[sign]=clampi(task[sign]+change,0,4)
	task.message="Potrivește conectorii albaștri și roz."
	task.bad=false
	save()
	paint_task()

func check_ions():
	if task.done: return
	var net=task.plus*Chem.CHARGE[task.a]+task.minus*Chem.CHARGE[task.b]
	if [task.plus,task.minus]==task.goal:
		respond("Sarcină zero · "+Chem.pretty(Chem.salt(task.a,task.b))+". Raport %d la %d."%task.goal,true,true)
	elif not task.plus or not task.minus: respond("Ai nevoie de ambele tipuri de ioni.",false)
	elif net==0: respond("Sarcina este zero. Simplifică raportul dintre ioni.",false)
	else: respond("Ai un exces de sarcină "+("pozitivă." if net>0 else "negativă."),false)

func path_board():
	label_for(task.rule,18,arena)
	var board=grid(task.n,arena)
	board.add_theme_constant_override("h_separation",3)
	board.add_theme_constant_override("v_separation",3)
	for i in task.cells.size():
		var text=Chem.pretty(task.cells[i])
		var px=mini(16,int(75.0/maxi(4,text.length())))
		var b=game_button(text,step_to.bind(i),2 if i==task.track.back() else 1 if i in task.track else 3 if i==task.cells.size()-1 else 5,board,px)
		while px>10 and b.get_theme_default_font().get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>(258.0/task.n-6): px-=1
		b.add_theme_font_size_override("font_size",px)
		items[i]=b
	if task.track.size()>1: button("‹ Un pas înapoi",step_to.bind(task.track[-2]).call_deferred,4,arena)

func step_to(i):
	if task.done: return
	if i in task.track:
		task.track.resize(task.track.find(i)+1)
		task.message="Poți alege alt drum."
		task.bad=false
		save()
		paint_task()
	elif i not in Chem.adjacent(task.track.back(),task.n):
		task.message="Alege o celulă vecină, fără diagonale."
		save()
		paint_task()
	elif i==task.cells.size()-1:
		task.track.append(i)
		respond("Ai ajuns la final în %d pași!"%(task.track.size()-1),true,true)
	elif task.cells[i] not in task.yes:
		var s=task.cells[i]
		var why=Chem.family(s)
		if Chem.z(s)>0: why="Z = %d · "%Chem.z(s)+" · ".join(Chem.facts(s).slice(0,-1))
		respond(Chem.pretty(s)+" · "+why+". Verifică regula.",false)
	else:
		task.track.append(i)
		var dead=Chem.route(task,i,task.track).is_empty()
		respond("Drum închis. Revino la o celulă verde." if dead else "Pas corect. Continuă spre final.")

func weight_sum():
	var value=0.0
	for w in task.weights: value+=w
	return value

func angle():
	return clampf((weight_sum()-task.target)/maxf(10,task.target)*.42,-.35,.35)

func scale_board():
	if session.level<7:
		label_for("Valori școlare rotunjite · "+task.unit,13,arena)
	label_for(task.prompt,16,arena)
	var art=preview(5,arena,185 if roomy() else 115)
	art.live=true
	art.left_text=task.left
	art.right_text=Chem.digits(weight_sum())+(" "+task.unit if task.unit in ["g","u"] else "")
	art.animate_balance(old_angle,angle(),not shell.preferences.quiet)
	old_angle=angle()
	var options=grid(3,arena)
	var denominations=[1,2,5,10,20,50]
	if task.target>=100: denominations.append_array([100,200,500])
	if task.target>=1000: denominations.append(1000)
	if task.target!=floor(task.target): denominations.push_front(.5)
	for n in denominations:
		items[n]=game_button("+ "+Chem.digits(n),weight.bind(n),4,options)
	if task.weights.size():
		var placed=grid(3,arena)
		var seen=[]
		for n in task.weights:
			if n in seen: continue
			seen.append(n)
			game_button("− %s  (×%d)"%[Chem.digits(n),task.weights.count(n)],weight.bind(-n),0,placed,14)
	button("Verifică echilibrul",check_scale.call_deferred,1,arena)

func weight(delta):
	if task.done: return
	if delta>0: task.weights.append(delta)
	else: task.weights.erase(-delta)
	task.message="Talerul drept este mai greu." if angle()>0 else "Talerul stâng este mai greu." if angle()<0 else "Balanța este în echilibru!"
	task.bad=false
	save()
	paint_task()

func check_scale():
	if task.done: return
	if is_equal_approx(weight_sum(),task.target):
		respond(task.why+" = "+Chem.digits(task.target)+(" "+task.unit if task.unit in ["g","u"] else ""),true,true)
	else: respond("Mai adaugă greutăți." if angle()<0 else "Scoate din greutăți.",false)

func give_hint():
	avatar.react("think")
	if task.done: return
	if not task.tip:
		task.tip=true
		session.tips+=1
	task.bad=false
	match activity:
		0:
			var s=task.selected if task.selected!="" else task.remaining[0]
			task.message=Chem.pretty(s)+" · "+NOTES[task.cards[s]]
		1:
			for key in task.answers:
				if key not in task.locked:
					task.message="Pentru poziția %d încearcă %s."%[key+1,Chem.pretty(task.answers[key][0])]
					break
		2:
			task.message=""
			for s in task.choices:
				if s not in task.out and conflict(s)!="":
					task.message=Chem.pretty(s)+" contrazice «"+conflict(s)+"»."
					break
			if "contrazice" not in task.message:
				task.shown=mini(task.shown+1,task.clues.size())
				task.message="Compară noul indiciu cu opțiunile rămase."
		3:
			task.message="Caută un total de +%d și −%d."%[task.goal[0]*Chem.CHARGE[task.a],task.goal[0]*Chem.CHARGE[task.a]]
		4:
			var route=Chem.route(task,task.track.back(),task.track)
			task.message="Întoarce-te un pas." if route.is_empty() else "Încearcă rândul %d, coloana %d."%[1+int(route[1]/task.n),1+route[1]%task.n]
		5: task.message="Calculează "+task.why+"."
	save()
	paint_task()
