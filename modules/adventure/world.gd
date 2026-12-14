extends "res://modules/adventure/gallery.gd"
const ELEMENTS = preload("res://modules/adventure/elements.gd").DATA
const USES = {
"H":"I · pile de combustie","He":"0 · răcire criogenică","Li":"I · acumulatori","Be":"II · aliaje aeronautice","B":"III · sticlă borosilicată","C":"IV · grafit în creioane","N":"III în NH₃ · îngrășăminte cu azot","O":"II · oxigen medical","F":"I · fluoruri în pasta de dinți","Ne":"0 · tuburi luminoase","Na":"I · clorură de sodiu în alimentație","Mg":"II · aliaje ușoare","Al":"III · folie alimentară","Si":"IV · celule solare","P":"III, V · fosfați în îngrășăminte","S":"II, IV, VI · vulcanizarea cauciucului","Cl":"I în HCl · cloruri în sare","Ar":"0 · becuri","K":"I · săruri în îngrășăminte","Ca":"II · calcar pentru ciment","Fe":"II, III · oțel","Cu":"I, II · cabluri","Zn":"II · protecția oțelului","Ag":"I · contacte electrice","Au":"I, III · bijuterii","I":"I în ioduri · sare iodată","Sn":"II, IV · aliaje","Pb":"II, IV · acumulatori auto","Br":"I în bromuri · fotografie pe film"}
const MORE_USES = {
	"Sc":"III · aliaje ușoare pentru echipament sportiv",
	"Ti":"IV · dioxid de titan în pigmenți albi",
	"V":"V în V₂O₅ · aliaje de oțel rezistente",
	"Cr":"III în Cr₂O₃ · oțel inoxidabil",
	"Mn":"IV în MnO₂ · baterii alcaline",
	"Co":"II, III · pigmenți albaștri și acumulatori",
	"Ni":"II · aliaje pentru monede",
	"Ga":"III · semiconductori pentru LED-uri",
	"Ge":"IV · fibre optice",
	"As":"III, V · arsenură de galiu în semiconductori",
	"Se":"II în H₂Se · colorarea sticlei",
	"Kr":"0 în gazul monoatomic · lămpi cu descărcare",
	"Rb":"I · ceasuri atomice",
	"Sr":"II · magneți din ferită de stronțiu",
	"Y":"III · materiale luminescente",
	"Zr":"IV · ceramică dentară",
	"Nb":"V în Nb₂O₅ · magneți supraconductori",
	"Mo":"VI în MoO₃ · oțeluri pentru scule",
	"Tc":"VII în Tc₂O₇ · imagistică medicală cu technețiu-99m",
	"Ru":"IV în RuO₂ · rezistoare",
	"Rh":"III · catalizatoare auto",
	"Pd":"II, IV · catalizatoare auto",
	"Cd":"II · celule solare cu CdTe",
	"In":"III · straturi conductoare transparente pentru ecrane",
	"Sb":"III, V · aliaje pentru acumulatori",
	"Te":"II în H₂Te · panouri fotovoltaice",
	"Xe":"II în XeF₂ · lămpi de proiecție",
	"Cs":"I · ceasuri atomice",
	"Ba":"II · sulfat de bariu în radiologie",
	"La":"III · sticlă pentru lentile",
	"Ce":"III, IV · lustruirea sticlei cu oxid de ceriu",
	"Pr":"III · colorarea sticlei",
	"Nd":"III · magneți pentru căști",
	"Pm":"III · surse de energie pentru instrumente speciale",
	"Sm":"III · magneți samariu–cobalt",
	"Eu":"II, III · substanțe fluorescente pentru ecrane",
	"Gd":"III · compuși pentru imagistică prin rezonanță magnetică",
	"Tb":"III · materiale luminescente verzi",
	"Dy":"III · magneți care rezistă la temperaturi mari",
	"Ho":"III · lasere medicale",
	"Er":"III · amplificatoare pentru fibre optice",
	"Tm":"III · lasere",
	"Yb":"III · lasere cu fibră",
	"Lu":"III · detectoare în tomografie",
	"Hf":"IV · izolatori pentru microcipuri",
	"Ta":"V în Ta₂O₅ · condensatoare",
	"W":"VI în WO₃ · filamente pentru becuri",
	"Re":"VII în Re₂O₇ · aliaje pentru turbine",
	"Os":"IV în OsO₂ · aliaje dure pentru instrumente",
	"Ir":"III, IV · bujii",
	"Pt":"II, IV · bijuterii și catalizatoare",
	"Hg":"II · termometre istorice",
	"Tl":"I, III · detectoare de radiații",
	"Bi":"III · aliaje cu punct de topire scăzut",
	"Ra":"II · cercetare medicală",
	"Th":"IV · cercetarea materialelor",
	"U":"IV, VI · producerea energiei electrice",
	"Am":"III · unele detectoare de fum"
}
var collection = false

func map_page():
	if domain==Catalog.ORGANIC:
		shell.show_home()
		return
	page("Chimie anorganică\nNivel %d   ·   %d XP"%[shell.progress.level(),shell.progress.xp()],shell._landing)
	on_map = true
	bar(shell.progress.xp()%75,75)
	if domain==Catalog.INORGANIC:
		rank_picker(body)
		label_for(Catalog.GUIDES[rank],15)
	var links = grid()
	button("Jurnal și trofee",journal.call_deferred,3,links)
	button("Personaj",dress.call_deferred,0,links)
	daily_button(body,daily.call_deferred)
	if domain==Catalog.INORGANIC:
		show_cards()
	else:
		label_for("Harta aventurii",24)
		var g = grid()
		for i in 6:
			if not area_available(i): continue
			var tile = add_item(PanelContainer.new(),g)
			tile.size_flags_horizontal = SIZE_EXPAND_FILL
			var s = style(i)
			s.bg_color = Color(Art.SKY[i])
			tile.add_theme_stylebox_override("panel",s)
			var v = add_item(VBoxContainer.new(),tile)
			illustration(i,v)
			button(AREAS[i]+"\n"+"★".repeat(stars(i))+"☆".repeat(3-stars(i)),enter.bind(i),5,v).custom_minimum_size.y = 77

func daily():
	area=5
	tier=1
	start(9,map_page)

func select_option(caption,options,index,action):
	label_for(caption)
	var picker = add_item(OptionButton.new())
	picker.fit_to_longest_item = false
	picker.custom_minimum_size.y = 48
	for opt in options: picker.add_item(str(opt))
	picker.select(index)
	picker.item_selected.connect(action)

func change(i,key,offset):
	data[key] = i+offset
	if key in ["grade","branch"]: data.topic = -1
	if key=="topic" and i>0 and data.branch!=0: data.branch = 1 if i>=5 else 2
	save()
	settings()

func settings():
	page("Traseul meu",map_page)
	select_option("Dificultate",["Începător","Intermediar","Avansat"],data.difficulty,change.bind("difficulty",0))
	select_option("Cronometru",["Fără limită","Cu timp"],int(data.timed),func(i): data.timed = i==1; save())
	button("Pornește",map_page,1)

func enter(i):
	area = i
	tier = min(3,stars(i)+1)
	lobby()

func set_level(i):
	tier = i
	lobby()

func lobby():
	page(AREAS[area],map_page,area)
	var pool = chapters([1,2][area] if area<2 else data.branch)
	var names = []
	for t in pool: names.append(Book.TOPICS[t])
	if area in [2,3]:
		label_for(BRANCH[data.branch]+" · Exerciții practice după clasă și dificultate",16)
	else:
		label_for("  ·  ".join(names),16)
	var levels = grid(3)
	for i in range(1,4):
		var unlocked = i<=stars(area)+1
		var b = button(("★ " if i<=stars(area) else "")+str(i) if unlocked else "Blocat",set_level.bind(i),2 if tier==i else 3,levels)
		b.disabled = not unlocked
	label_for("Nivel %d · Obține cel puțin 60%% pentru o stea."%tier)
	var modes = [[0,1,2,3,4,5],[0,1,2,3,4,5],[6],[7],[1,2,3],[0,3,4,5]][area]
	for m in modes:
		button(MODES[m],spin if m==5 else start.bind(m,lobby),m%5)
	if 4 in modes: label_for("Duel local · două echipe răspund pe rând, pe același dispozitiv.",15)
	if area==0: button("Atlas molecular",shell._open_atlas,3)
	if area==2 and data.branch==1: button("Atelier liber",shell._open_workbench.bind(false),1)
	if area==3 and data.branch==1: button("Repară moleculele",shell.show_module.bind(shell.Catalog.LAB_INDEX),0)

func spin():
	page("Roata norocului",lobby)
	var wheel = add_item(Control.new())
	wheel.custom_minimum_size.y = 240
	var disk = add_item(Node2D.new(),wheel)
	wheel.resized.connect(func(): disk.position = wheel.size/2)
	disk.draw.connect(func():
		for i in 5:
			var a = TAU*i/5-PI/2
			for j in 50:
				var angle = a+(j-25)*TAU/250
				disk.draw_line(Vector2.ZERO,Vector2.from_angle(angle)*100,Color(COLORS[i]),4)
			disk.draw_string(ThemeDB.fallback_font,Vector2.from_angle(a)*76+Vector2(-6,6),str(i+1),0,-1,19,Art.INK)
	)
	wheel.draw.connect(func(): wheel.draw_circle(Vector2(wheel.size.x/2,11),9,Art.INK))
	for i in 5: label_for(str(i+1)+" · "+MODES[i],15)
	var go = button("Învârte",roll.bind(disk),2)
	go.name = "Spin"

func roll(disk):
	var go = body.get_node("Spin")
	go.disabled = true
	var choice = randi_range(0,4)
	var tween = disk.create_tween()
	tween.tween_property(disk,"rotation",TAU*(4-choice/5.0),0.01 if shell.preferences.reduced_motion else 1.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		if is_visible_in_tree() and is_ancestor_of(disk): start(choice,lobby))

func dress():
	page("Personaj",map_page)
	avatar.hide()
	var models=grid()
	for id in 2:
		button(("✓ " if data.look[6]==id else "")+["Fată","Băiat"][id],change_model.bind(id).call_deferred,1 if data.look[6]==id else 4,models)
	illustration(6,body,235)
	var options = [["Brunet","Roșcat","Lavandă","Albastru închis","Șaten"],["Alb","Mentă","Violet","Bleu","Coral"],["Coral","Albastru","Auriu","Turcoaz"],["Fără","Rotunzi","Aurii","Dreptunghiulari"],["Zâmbet","Surpriză","Veselie"],["Piersică","Caramel","Brun","Roz cald"]]
	var fields=grid()
	for i in 6:
		var column=add_item(VBoxContainer.new(),fields)
		column.size_flags_horizontal=SIZE_EXPAND_FILL
		label_for(["Păr","Halat","Cămașă","Ochelari","Expresie","Nuanța pielii"][i],15,column)
		var picker=add_item(OptionButton.new(),column)
		picker.fit_to_longest_item=false
		picker.custom_minimum_size.y=48
		for opt in options[i]: picker.add_item(opt)
		picker.select(data.look[i])
		picker.item_selected.connect(update_look.bind(i))
	label_for("Personajul se salvează automat.",14)

func change_model(id):
	update_look(id,6)
	dress()

func update_look(value,i):
	data.look[i] = value
	save()
	queue_redraw_children()

func queue_redraw_children():
	for item in body.get_children()+title_bar.get_children():
		if item is Art: item.queue_redraw()

func journal():
	page("Jurnal și trofee",map_page)
	button("Observații și rezultate",notes_page.call_deferred,2)
	cabinet()

func notes_page():
	page("Observații și rezultate",journal)
	var count = course_errors().size()
	if count:
		button("Recapitulare · %d greșeli"%count,review,0)
	label_for("Observații personale")
	var notes = add_item(TextEdit.new())
	notes.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	notes.custom_minimum_size.y = 120
	notes.text = data.note
	notes.text_changed.connect(func(): data.note = notes.text; save())
	label_for("Rezultate · ultimele 7 zile",20)
	var week = data.runs.filter(func(r): return r[0]>=Time.get_unix_time_from_system()-604800)
	var teams = [0,0]
	var battles = 0
	for run in week:
		if run[1]==4 and run.size()>4:
			battles+=1
			for i in 2: teams[i]+=run[4][i]
	if battles:
		label_for("Dueluri · %d\nA  %d  –  %d  B"%[battles,teams[0],teams[1]],20)
		label_for("Egalitate" if teams[0]==teams[1] else "★ Echipa "+("A" if teams[0]>teams[1] else "B"))
	week.sort_custom(func(a,b): return a[2]*b[3]>b[2]*a[3])
	if week.is_empty(): label_for("Încheie o rundă pentru primul rezultat.")
	for i in min(10,week.size()):
		var r = week[i]
		label_for("%d. %s   %d/%d"%[i+1,(MODES+Chem.NAMES)[r[1]],r[2],r[3]])

func review():
	area = 5
	tier = 1
	start(8,journal)

func periodic(found_only):
	collection = found_only
	page("Colecție" if collection else "Tabel periodic",map_page)
	button("Toate elementele" if collection else "Colecția mea · "+str(data.found.size()),periodic.bind(not collection),1)
	if collection:
		var g = grid(4)
		for z in data.found: element_button(z,g)
		if data.found.is_empty(): label_for("Alege un element din tabel pentru a-l adăuga.")
		return
	label_for("Glisează orizontal pentru toate grupele.",15)
	var scroll = add_item(ScrollContainer.new())
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var table = grid(18,scroll)
	for i in 18: label_for(i+1,14,table)
	for p in 9:
		for group in range(1,19):
			var z = [0,2,10,18,36,54,86,56,88][p]+group
			if p<=2 and group>2: z-=10
			if p in [5,6] and group>=3: z+=14
			if p>=7: z-=2
			if (p==0 and group not in [1,18]) or (p in [1,2] and group in range(3,13)) or (p>=7 and (group<3 or group>16)):
				add_item(Control.new(),table)
			else: element_button(2 if p==0 and group==18 else z,table)
	label_for("Date PubChem · mase în u. Pentru unele elemente radioactive se indică masa unui izotop. Unele proprietăți sunt predicții.",14)

func element_button(z,g):
	var e = ELEMENTS[z-1]
	var b = button(str(z)+"\n"+e[0],element.bind(z),abs(e[3].hash())%5,g)
	b.custom_minimum_size.x = 55
	if z in data.found: b.text+=" ✓"

func element(z):
	if z not in data.found:
		data.found.append(z)
		save()
		var earned = int(data.found.size()>=5)+int(data.found.size()>=20)+int(data.found.size()==118)
		if earned: shell._record_activity("elements",earned)
	var e = ELEMENTS[z-1]
	page(e[0]+" · "+e[1],periodic.bind(collection))
	label_for("%d protoni  ·  %s u"%[z,e[2]],24)
	label_for(e[3]+" · "+e[4])
	label_for("Configurație electronică\n"+e[6])
	label_for("Stări de oxidare raportate sau prezise\n"+(e[5] if e[5] else "Necunoscute"))
	var use = USES.get(e[0],MORE_USES.get(e[0],""))
	if use:
		label_for("Exemplu de valență și utilizare\n"+use)
	else:
		label_for("Element radioactiv studiat în cercetare. Pentru aceste elemente, predicțiile nu înlocuiesc măsurătorile.")
	label_for("Descoperire · "+e[7])
	label_for("✓ În colecție   %d / 118"%data.found.size())
	var g = grid()
	if z>1: button("‹ "+ELEMENTS[z-2][0],element.bind(z-1),0,g)
	if z<118: button(ELEMENTS[z][0]+" ›",element.bind(z+1),1,g)

var route_unit=-1
var route_steps=[]

func route_modules():
	route_unit=-1
	page("Clasa a %d-a · Traseu"%course_grade,shell._school)
	var completed=0
	for unit in 6:
		for step in 3:
			if shell.progress.school.has(shell.topic_quiz.stage_key(course_grade,unit,step)): completed+=1
	label_for("%d / 18 etape · %d%%"%[completed,roundi(completed*100.0/18)],16)
	bar(completed,18)
	if not course_errors().is_empty():
		button("Recapitulare din jurnal · %d"%course_errors().size(),school_review.call_deferred,2)
	label_for("Alege un modul",19)
	var topics=Practice.B.TOPICS[course_grade]
	for unit in topics.size():
		var count=0
		for step in 3:
			if shell.progress.school.has(shell.topic_quiz.stage_key(course_grade,unit,step)): count+=1
		var done=shell.progress.school.has(shell.topic_quiz.stage_key(course_grade,unit,2))
		button("%d   ·   %s   ·   %s"%[unit+1,topics[unit],"✓" if done else str(count)+"/3"],route.bind(unit).call_deferred,1 if done else [4,3,2][unit%3])

func route(unit):
	route_unit=unit
	page(Practice.B.TOPICS[course_grade][unit],route_modules)
	var finished=shell.progress.school.has(shell.topic_quiz.stage_key(course_grade,unit,2))
	label_for("Două etape de exerciții și un test. Încheie fiecare etapă pentru a o deschide pe următoarea.",15)
	route_steps=[]
	var unlocked=true
	for step in 3:
		var key=shell.topic_quiz.stage_key(course_grade,unit,step)
		var best=shell.progress.school.get(key,-1)
		var total=10 if step==2 else 5
		var title=["Exerciții · I","Exerciții · II","Test de modul"][step]
		var detail="Record %d/%d"%[best,total] if best>=0 else "%d întrebări"%total
		var b=button("%d   %s\n%s"%[step+1,title,detail if unlocked else "Blocat"],shell.begin_stage.bind(unit,step),1 if best>=0 else 4 if unlocked else 3)
		b.disabled=not unlocked
		if course_grade>=10:
			var palette=LabSkin.PALETTES[shell.preferences.palette]
			if not unlocked: b.modulate.a=.64
			elif best>=0: b.add_theme_color_override("font_color",palette.primary)
			else:
				var surface=style(4)
				surface.border_color=palette.primary
				surface.set_border_width_all(2)
				b.add_theme_stylebox_override("normal",surface)
		b.custom_minimum_size.y=76
		var errors=shell.progress.school.get("errors_"+key,[])
		if not errors.is_empty():
			button("Revizuiește greșelile · %d"%errors.size(),review_stage.bind(unit,step).call_deferred,0)
		route_steps.append(b)
		unlocked=finished or best>=0
		if step<2: label_for("↓",20)
	if finished and unit<5: button("Modulul următor",route.bind(unit+1).call_deferred,2)

func review_stage(unit,step):
	page("Greșeli · ultima încercare",route.bind(unit))
	var key=shell.topic_quiz.stage_key(course_grade,unit,step)
	for row in shell.progress.school["errors_"+key]:
		label_for(row[0],18)
		label_for("Ai ales %s · Corect %s"%[row[1],row[2]],16)
		label_for(row[3],15)
	button("Reia etapa",shell.begin_stage.bind(unit,step),1)

func school_review():
	area=5
	tier=1
	start(8,route_modules)
