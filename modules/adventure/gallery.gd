extends "res://modules/adventure/interactive.gd"

const Medal=preload("res://modules/adventure/emblem.gd")
const GAME_PRIZES=["Ordine în laborator","Arhitectul reacțiilor","Ochi de detectiv","Sarcină zero","Busola chimică","La echilibru"]
const EXPERT=["Cristalul ordinii","Lanț de platină","Enigma rezolvată","Rețea de cristal","Călător printre elemente","Etalonul de aur"]
var flame_widgets=[]
var last_reminder=""

func flame_state():
	return Series.status(data,day(),Time.get_time_dict_from_system().hour)

func daily_button(parent,action):
	var b=button("",action,2,parent)
	b.custom_minimum_size.y=74
	var row=HBoxContainer.new()
	row.mouse_filter=MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left=6
	row.offset_right=-7
	b.add_child(row)
	var flame=Medal.new()
	flame.custom_minimum_size.x=54
	flame.motion=not shell.preferences.reduced_motion
	row.add_child(flame)
	var text=label_for("",14,row)
	text.mouse_filter=MOUSE_FILTER_IGNORE
	text.minimum_size_changed.connect(func():
		if text.size.x>=100:
			b.custom_minimum_size.y=maxf(74,text.get_minimum_size().y+12))
	flame_widgets.append([b,flame,text])
	update_flames()
	return b

func update_flames():
	var info=flame_state()
	flame_widgets=flame_widgets.filter(func(w): return is_instance_valid(w[0]) and w[0].is_inside_tree())
	for widget in flame_widgets:
		var flame=widget[1]
		flame.count=info.count
		flame.lit=info.count>0
		flame.motion=not shell.preferences.reduced_motion
		flame.sync_motion()
		flame.queue_redraw()
		widget[2].text=Series.caption(info)
		widget[0].accessibility_name=widget[2].text

func remind():
	update_flames()
	if flame_state().late and last_reminder!=day():
		last_reminder=day()
		shell.prize_notice("Seria de "+Series.phrase(flame_state().count),"Rezolvă provocarea zilei până la miezul nopții.",-1,flame_state().count)

func trophies():
	var list=[]
	var achieved=func(id,title,details,value,goal,icon):
		list.append({id=id,title=title,details=details,value=mini(value,goal),goal=goal,icon=icon})
	achieved.call("first_task","Primul experiment","Rezolvă o provocare dintr-un joc anorganic.",int(data.get("first_task",false)),1,28)
	var scores=[0,0,0,0,0,0]
	var stars_total=0
	var perfect=0
	for game in Catalog.GAMES.size():
		for level in 10:
			var best=0
			for difficulty_id in Catalog.TIERS.size():
				var key=Catalog.key(Catalog.INORGANIC,Catalog.GAMES[game],difficulty_id)
				best=maxi(best,shell.progress.gameplay.get(key,{}).get("ratings",{}).get(level,0))
			if best>0:
				scores[game]+=1
				stars_total+=best
				perfect+=int(best==3)
	if stars_total>0: list[0].value=1
	for i in 6:
		achieved.call("game"+str(i),GAME_PRIZES[i],Chem.NAMES[i]+" · termină un nivel.",scores[i],1,i)
	var tests=0
	var ten=0
	var grades={}
	for grade in range(7,13):
		for i in 6:
			var key="course_%d_%d"%[grade,i]
			if shell.progress.school.has(key):
				tests+=1
				ten+=int(shell.progress.school[key]==10)
				grades[grade]=grades.get(grade,0)+1
	achieved.call("quiz","Prima fișă","Încheie un test la orice clasă.",tests,1,6)
	achieved.call("ace","Zece curat","Obține 10 din 10 la un test.",ten,1,7)
	achieved.call("pairs","Memorie de aur","Termină toate rundele de Perechi ascunse.",data.get("pairs_best",0),10,8)
	achieved.call("connect","Legătura perfectă","Termină un nivel de Conexiuni chimice.",shell.progress.stars_for(shell.Progress.DETECTIVE),1,9)
	achieved.call("repair","Restaurator molecular","Repară prima moleculă.",shell.progress.stars_for(shell.Progress.LAB),1,10)
	achieved.call("builder","Constructor de elită","Rezolvă cinci misiuni în Fabrica de molecule.",shell.progress.solved_missions().size(),5,11)
	for i in 6:
		achieved.call("expert"+str(i),EXPERT[i],Chem.NAMES[i]+" · încheie 10 niveluri.",scores[i],10,i+12)
	achieved.call("tests","Dosar complet","Termină toate cele șase teste într-o clasă.",grades.values().max() if grades.size() else 0,6,18)
	achieved.call("perfect","Constelația","Adună stele în activitățile interactive.",stars_total,50,19)
	achieved.call("memory","Prima pereche","Încheie o rundă de Perechi ascunse.",data.get("pairs_best",0),1,20)
	achieved.call("connect10","Rețea completă","Rezolvă cele 10 niveluri de conexiuni.",data.get("connect_best",0),10,21)
	achieved.call("repair80","Atelierul complet","Repară cele 80 de molecule la o clasă.",data.get("repair_best",0),80,22)
	achieved.call("daily_both","Două lumi","Rezolvă provocările ambelor ramuri în aceeași zi.",int(data.get("dual_day",false)),1,23)
	achieved.call("tests10","Precizie de laborator","Obține nota maximă la șase teste diferite.",ten,6,24)
	achieved.call("allgames","Șase discipline","Încheie un nivel din fiecare joc anorganic.",scores.filter(func(n): return n>0).size(),6,25)
	achieved.call("perfect10","Fără fisuri","Câștigă trei stele la 10 niveluri.",perfect,10,26)
	achieved.call("missions","Arhitect molecular","Încheie toate cele zece misiuni de construcție.",shell.progress.solved_missions().size(),10,27)
	var peak=flame_state().best
	for i in Series.DAYS.size():
		var days=Series.DAYS[i]
		achieved.call("day"+str(days),Series.TITLES[i],"Păstrează seria timp de "+Series.phrase(days)+".",peak,days,-1)
	return list

func collect_prizes(announce=true):
	if not data.has("awards"): data.awards={}
	var fresh=[]
	for item in trophies():
		if item.value==item.goal and not data.awards.has(item.id):
			data.awards[item.id]=day()
			fresh.append(item)
	if fresh.is_empty(): return
	save()
	if announce:
		var item=fresh[0]
		var caption="Trofeu nou" if fresh.size()==1 else "%d trofee noi"%fresh.size()
		shell.prize_notice(caption,item.title,item.icon,item.goal)

func cabinet():
	var list=trophies()
	collect_prizes(false)
	var done=data.awards.size()
	label_for("Trofee · %d din %d"%[done,list.size()],22)
	bar(done,list.size())
	label_for("Seria de azi · "+Series.phrase(flame_state().count)+"   ·   Record · "+Series.phrase(flame_state().best),15)
	label_for("Atinge un trofeu pentru a vedea obiectivul.",15)
	for i in list.size(): list[i].order=i
	list.sort_custom(func(a,b):
		if a.value*float(b.goal)==b.value*float(a.goal): return a.order<b.order
		if data.awards.has(a.id)!=data.awards.has(b.id): return data.awards.has(a.id)
		return a.value*float(b.goal)>b.value*float(a.goal))
	var layout=grid()
	for item in list:
		var won=data.awards.has(item.id)
		var tile=add_item(PanelContainer.new(),layout)
		tile.size_flags_horizontal=SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override("panel",style(2 if won else 3))
		var column=add_item(VBoxContainer.new(),tile)
		var medal=Medal.new()
		medal.badge=item.icon
		medal.count=item.goal
		medal.lit=won
		medal.motion=false
		medal.custom_minimum_size.y=78
		column.add_child(medal)
		label_for(item.title,15,column)
		label_for("✓ Câștigat" if won else "%d / %d"%[item.value,item.goal],14,column)
		var open=add_item(Button.new(),tile)
		open.flat=true
		open.accessibility_name=item.title+" · "+item.details
		open.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		open.pressed.connect(show_prize.bind(item).call_deferred)

func show_prize(item):
	var pos=shell.scroller.scroll_vertical
	page(item.title,return_cabinet.bind(pos))
	var medal=Medal.new()
	medal.badge=item.icon
	medal.count=item.goal
	medal.lit=data.awards.has(item.id)
	medal.celebrate=medal.lit
	medal.motion=not shell.preferences.reduced_motion
	medal.custom_minimum_size.y=178
	add_item(medal)
	label_for(item.details,19)
	bar(item.value,item.goal)
	label_for("✓ În colecția ta" if medal.lit else "Progres · %d / %d"%[item.value,item.goal])

func return_cabinet(pos):
	call("journal")
	shell._restore_activity_scroll.call_deferred(self,pos)

func daily_result(first):
	var state=flame_state()
	var reached=first and state.count in Series.DAYS
	var fire=Medal.new()
	fire.count=state.count
	fire.motion=not shell.preferences.reduced_motion
	fire.celebrate=reached
	fire.custom_minimum_size.y=172 if reached else 108
	add_item(fire)
	if reached: label_for(Series.TITLES[Series.rank_for(state.count)],24)
	label_for("Seria ta · "+Series.phrase(state.count),21)
	label_for("Record · "+Series.phrase(state.best),16)
	if not first: label_for("Ziua de azi este deja câștigată. Seria crește o dată pe zi.",15)
	for threshold in Series.DAYS:
		if threshold>state.count:
			label_for("Următoarea culoare · "+Series.phrase(threshold),15)
			bar(state.count,threshold)
			break
	update_flames()
