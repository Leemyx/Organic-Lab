extends "res://modules/adventure/page.gd"
const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const MODES = ["Formula corectă","Laboratorul misterelor","Perechi de cărți","Comoara","Duel A / B","Roata norocului","Constructor","Maestrul reacțiilor","Recapitulare","Provocarea zilei"]
# Formula and unique neutral connectivity in the simplified canvas model
const MODELS = [
[["CH₄","C cu patru legături simple către H"],["C₂H₂","H–C≡C–H"],["C₂H₄","H₂C=CH₂"],["CH₄O","CH₃–O–H"]],
[["H₂O","H–O–H"],["NH₃","N cu trei legături simple către H"],["CO₂","O=C=O"],["N₂","N≡N"]]]
# Reactants and products in order, minimal coefficients, explanation
const EQUATIONS = [
[
[["CH₄","O₂","CO₂","H₂O"],[1,2,1,2],"Ardere completă. Echilibrează C, apoi H și la final O."],
[["C₂H₄","H₂","C₂H₆"],[1,1,1],"Adiție. Dubla devine simplă și fiecare carbon primește un H."],
[["C₂H₂","O₂","CO₂","H₂O"],[2,5,4,2],"Ardere completă. Dublează raportul dacă ai obținut 2,5 O₂."],
[["C₂H₆","O₂","CO₂","H₂O"],[2,7,4,6],"Ardere completă. Pentru două molecule de etan rezultă patru CO₂ și șase H₂O."]],
[
[["H₂","O₂","H₂O"],[2,1,2],"Combinare. Pentru o moleculă O₂ sunt necesare două molecule de apă la dreapta."],
[["Mg","O₂","MgO"],[2,1,2],"Combinare. Fiecare unitate MgO conține un singur O."],
[["Zn","HCl","ZnCl₂","H₂"],[1,2,1,1],"Substituție. Doi ioni clorură însoțesc fiecare ion de zinc."],
[["H₂SO₄","NaOH","Na₂SO₄","H₂O"],[1,2,1,2],"Neutralizare completă. Cei doi protoni necesită două grupări OH."]]]
var mode
var deck = []
var cursor
var points
var misses
var scores
var remaining
var feedback
var hint
var inputs
var solution
var explanation
var answered
var graph
var current
var topic
var branch_index
var difficulty
var daily_key
var round_back
var team
var cards_left
var selected_card

const Practice=preload("res://modules/challenge/extension.gd")

func start(which,back):
	mode = which
	round_back = back
	cursor = 0
	points = 0
	misses = []
	scores = [0,0]
	deck = []
	difficulty = rank if domain!="" else min(2,data.difficulty+tier-1)
	var branch = [1,2][area] if area<2 else data.branch
	var topics = chapters(branch)
	daily_key = day()
	if mode==8:
		deck = course_errors().duplicate(true)
	elif mode==9:
		var id=domain if domain in Catalog.DAILY else Catalog.INORGANIC
		var source=Catalog.DAILY[id][rank]
		for entry in Practice.daily(source,Series.ordinal(daily_key)):
			deck.append([topics[entry[1]%topics.size()],9,entry[1],entry[2],entry[0],id,rank])
	elif mode==2:
		deck = [[topics.pick_random(),2,0]]
	else:
		var length = 2 if mode in [6,7] else (6 if mode==4 else 4+tier)
		topics = topics.duplicate()
		topics.shuffle()
		var offset = randi_range(0,3)
		var candidates = []
		for t in topics:
			for idx in 4: candidates.append([t,1,idx])
		candidates.shuffle()
		if mode==1: length = min(length,candidates.size())
		for i in length:
			if mode==1:
				deck.append(candidates[i])
				continue
			var t = topics[i%topics.size()]
			var kind = mode
			if mode in [0,3,4,5]:
				kind = [0,3,1,3][i%4] if mode!=5 else [0,1,3].pick_random()
			var idx = (offset+i)%4
			if kind==3:
				var target = min(2,difficulty+int(data.grade>Book.GRADES[t]))
				idx = (target+int(i/2))%3
			if kind in [6,7]:
				idx = min(2,difficulty+int(data.grade>=10))+i
				# Practical rounds use their own branch-specific targets.
				if not course_grade: t = (4 if t>=4 else 1) if kind==6 else (4 if t>=4 else 2)
			deck.append([t,kind,idx])
		deck.shuffle()
	question()

func question():
	current = deck[cursor]
	topic = current[0]
	branch_index = 0 if topic>=4 else 1
	team = cursor%2
	answered = false
	page(MODES[mode],round_back,6)
	avatar.react("think")
	if mode!=9: illustration(6,title_bar,55).custom_minimum_size.x = 64
	else: label_for("2 din 3 răspunsuri corecte aprind flacăra.",15)
	var subject = BRANCH[branch_index+1] if current[1] in [6,7] else Book.TOPICS[topic]
	if current[1]==9: subject=Practice.B.TOPICS[current[4]][current[2]]
	label_for("%s   ·   %d/%d   ·   %d ★" % [subject,cursor+1,deck.size(),points],15)
	if mode==4: label_for("Echipa %s   ·   A %d – %d B"%[["A","B"][team],scores[0],scores[1]],20)
	if mode==3: label_for("Chei pentru cufăr   %d / 3"%points)
	bar(cursor+1,deck.size())
	if data.timed:
		remaining = (90 if current[1] in [2,6,7] else 40)-difficulty*8
		clock = label_for(str(remaining)+" s")
	inputs = add_item(VBoxContainer.new())
	inputs.add_theme_constant_override("separation",9)
	match current[1]:
		2: pairs()
		6: construction()
		7: balance()
		_: multiple()
	var hint_label = label_for(hint)
	hint_label.visible = difficulty==0 and current[1] in [0,3,9]
	if not hint_label.visible and (difficulty<2 or current[1]!=9):
		var clue = button("Indiciu",hint_label.show,2)
		clue.pressed.connect(clue.hide)
	feedback = label_for("",18)

func _process(delta):
	if clock != null and is_visible_in_tree() and not answered:
		remaining -= delta
		clock.text = "%d s"%max(0,ceil(remaining))
		if remaining<=0: resolve(false,"Timp expirat")

func multiple():
	var idx = current[2]
	var opts = []
	var prompt
	if current[1]==9:
		var row=current[3]
		prompt=row[0]
		solution=row[1]
		opts=row.slice(1,5)
		hint="Elimină o variantă · "+str(row[2])+" nu este răspunsul."
		explanation=row[5]
	elif current[1]==3:
		var task = Book.TASKS[topic][idx]
		prompt = task[0]
		opts = task.slice(1,5)
		solution = task[1]
		hint = task[5]
		explanation = task[6]
	else:
		var row = Book.CARDS[topic][idx]
		var mystery = current[1]==1
		var side = 0 if mystery or difficulty>0 else 1
		prompt = row[2] if mystery else row[1-side]
		solution = row[side]
		hint = row[1].split(" · ")[1] if mystery else row[2]
		explanation = row[0]+"  ·  "+row[1]+"\n"+row[2]
		for r in Book.CARDS[topic]: opts.append(r[side])
	label_for(prompt,22,inputs)
	opts.shuffle()
	var choices = grid(2,inputs)
	for i in 4:
		button(opts[i],resolve.bind(opts[i]==solution,opts[i]),i,choices).custom_minimum_size.y = 76

func pairs():
	label_for("Alege o formulă, apoi denumirea ei.",18,inputs)
	cards_left = 4
	selected_card = null
	var rows = Book.CARDS[topic]
	var order = [0,1,2,3]
	order.shuffle()
	var g = grid(2,inputs)
	var lines = []
	for i in 4:
		var left = button(rows[i][0],pick_card.bind(i),0,g)
		left.toggle_mode = true
		left.set_meta("id",i)
		button(rows[order[i]][1],match_card.bind(order[i],g),1,g)
		lines.append(rows[i][0]+" · "+rows[i][1])
	solution = "\n".join(lines)
	hint = rows[0][2]
	explanation = "Compară simbolurile și indicii fiecărei formule."

func pick_card(i):
	selected_card = i
	var g = inputs.get_child(1)
	for n in 4: g.get_child(n*2).set_pressed_no_signal(i==n)

func match_card(i,g):
	if selected_card==null: return
	if selected_card!=i:
		resolve(false,"Pereche greșită")
		return
	g.get_child(i*2).disabled = true
	for n in 4:
		var b = g.get_child(n*2+1)
		if b.text == Book.CARDS[topic][i][1]: b.disabled = true
	selected_card = null
	cards_left -= 1
	if cards_left==0: resolve(true,"")

func construction():
	var model = MODELS[branch_index][current[2]]
	solution = model[0]
	hint = model[1]
	explanation = hint+" · H formează o legătură, O două, N trei, C patru."
	label_for("Construiește "+solution,23,inputs)
	label_for("Atinge planșa pentru atomi. Selectează un atom și adaugă vecinul. Pentru legături alege ordinul și doi atomi.",15,inputs)
	graph = preload("res://modules/molecule_builder/molecule_graph.gd").new()
	var canvas = preload("res://modules/molecule_builder/molecule_canvas.gd").new()
	canvas.graph = graph
	canvas.motion = not shell.preferences.quiet
	var g = grid(4,inputs)
	var group = ButtonGroup.new()
	for tool in ["C","H","O","N","1","2","3","erase"]:
		var b = button("⌫" if tool=="erase" else tool,canvas.set_tool.bind(tool),1 if tool.is_valid_int() else 3,g)
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = tool=="C"
	add_item(canvas,inputs)
	canvas.apply_palette(LabSkin.PALETTES[shell.preferences.palette])
	var status = label_for("",16,inputs)
	graph.changed.connect(func(): status.text = Validator.format_formula(graph.composition()))
	var actions = grid(2,inputs)
	button("Anulează",graph.undo,0,actions)
	button("Verifică",check_graph,1,actions)

func check_graph():
	var result = Validator.evaluate(graph)
	var canonical = "H₃N" if solution=="NH₃" else solution
	resolve(result.valid and result.get("formula","")==canonical,result.message)

static func proportional(values,expected):
	if values.size()!=expected.size() or values.is_empty(): return false
	for i in values.size():
		if values[i]<=0 or values[i]*expected[0]!=values[0]*expected[i]: return false
	return true

func balance():
	var eq = EQUATIONS[branch_index][current[2]]
	var terms = eq[0]
	var fields = []
	var parts = []
	var product = OptionButton.new()
	var options = [terms[2]]
	for candidate in EQUATIONS[branch_index]:
		if candidate[0][2] not in options: options.append(candidate[0][2])
	options.shuffle()
	product.add_item("…")
	for option in options: product.add_item(option)
	if difficulty>0:
		label_for("Completează primul produs.",18,inputs)
	label_for("Scrie coeficienții, inclusiv 1.",19,inputs)
	for i in terms.size():
		var row = add_item(HBoxContainer.new(),inputs)
		var sep = ["","+","→","+"][i]
		label_for(sep,20,row)
		var field = add_item(SpinBox.new(),row)
		field.min_value = 1
		field.max_value = 99
		field.custom_minimum_size = Vector2(100,46)
		fields.append(field)
		if i==2 and difficulty>0:
			product.size_flags_horizontal = SIZE_EXPAND_FILL
			product.fit_to_longest_item = false
			add_item(product,row)
		else:
			label_for(terms[i],20,row)
		parts.append(sep+" "+("" if eq[1][i]==1 else str(eq[1][i]))+terms[i])
	solution = " ".join(parts)
	hint = "Conservă numărul atomilor fiecărui element. Nu modifica indicii."
	explanation = eq[2]
	button("Verifică",func():
		var values = []
		for f in fields:
			f.apply()
			values.append(int(f.value))
		var complete = difficulty==0 or product.get_item_text(product.selected)==terms[2]
		resolve(complete and proportional(values,eq[1]),str(values))
	,1,inputs)
	if difficulty==0:
		add_item(product,inputs)
		product.hide()

func resolve(ok,given):
	if answered: return
	answered = true
	clock = null
	inputs.hide()
	data.total[branch_index]+=1
	if ok:
		points+=1
		scores[team]+=1
		data.right[branch_index]+=1
		if current[1]==9:
			data.errors=data.errors.filter(func(e): return not same_error(e,current))
		else: data.errors.erase(current)
	else:
		misses.append(current)
		if not data.errors.has(current) and (current[1]!=9 or not data.errors.any(func(e): return same_error(e,current))): data.errors.append(current)
	save()
	shell._play_feedback(ok)
	feedback.text = ("Corect! +1 ★" if ok else "Mai încearcă!  "+given)+"\n"+solution+("\n"+explanation if ok or shell.preferences.options.explain else "")
	if shell.preferences.options.symbols: feedback.text=("✓ " if ok else "× ")+feedback.text
	feedback.add_theme_stylebox_override("normal",style((1 if ok else 0) if shell.preferences.options.feedback else 5))
	if not shell.preferences.quiet:
		FX.pulse(feedback,shell.preferences,ok)
		feedback.modulate.a = 0.2
		create_tween().tween_property(feedback,"modulate:a",1.0,0.3)
	button("Continuă",advance,3)
	shell.scroller.scroll_vertical = 0

func advance():
	cursor+=1
	if cursor<deck.size():
		question()
		return
	page("Rezultat",round_back)
	FX.count_up(title_bar.get_child(1),"Rezultat   %d / "+str(deck.size()),points,shell.preferences)
	avatar.react("celebrate" if points else "encourage")
	if mode==4:
		label_for("A %d – %d B   ·   "%scores+("Egalitate" if scores[0]==scores[1] else "Câștigă "+("A" if scores[0]>scores[1] else "B")))
	var passed = points>=ceil(deck.size()*0.6)
	if mode==3: passed = points>=3
	if passed and mode!=8:
		if mode==9:
			var first=Series.credit(data,day(),data.branch)
			call("daily_result",first)
		if mode==3:
			data["treasure"] = true
			if data.has("wardrobe"): data.wardrobe=Wardrobe.load_book(data)
		var before = shell.progress.xp()
		shell._record_activity("world"+str(area),tier)
		var gained=shell.progress.xp()-before
		if gained:
			FX.count_up(label_for("",22),"★ Bravo!   +%d XP",gained,shell.preferences)
			bar(shell.progress.xp()%75,75)
		if mode==3: label_for("Cufăr deschis · Ochelari aurii")
	elif not passed:
		label_for("Mai exersează pentru a obține steaua.")
		if mode==9: button("Reîncearcă provocarea",start.bind(9,round_back),2)
	if mode!=8:
		data.runs.append([Time.get_unix_time_from_system(),mode,points,deck.size()])
		if mode==4: data.runs[-1].append(scores.duplicate())
		if data.runs.size()>200: data.runs.pop_front()
	save()
	for item in misses:
		var t = item[0]
		var idx = item[2]
		match item[1]:
			9: label_for(item[3][0]+" → "+item[3][1])
			3: label_for(Book.TASKS[t][idx][0]+" → "+Book.TASKS[t][idx][1])
			6: label_for(MODELS[int(t<4)][idx][1])
			7: label_for(str(EQUATIONS[int(t<4)][idx][0])+" → "+str(EQUATIONS[int(t<4)][idx][1]))
			_: label_for(" · ".join(Book.CARDS[t][idx]))
	if not misses.is_empty(): button("Repetă greșelile",start.bind(8,round_back),0)

func same_error(a,b):
	return a[1]==9 and a[3][0]==b[3][0] and a.slice(5)==b.slice(5)
