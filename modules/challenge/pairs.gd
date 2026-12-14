extends "res://scripts/ui/activity_page.gd"

signal back_requested
signal matched(correct: bool)
signal round_won(number:int)

# Each round pairs a clue on the left with its partner on the right.
const ROUNDS := {
	0: [
		["Atomii", "Carbon", "6 protoni", "Hidrogen", "1 proton", "Oxigen", "8 protoni", "Azot", "7 protoni"],
		["Numără atomii", "CH₄", "5 atomi", "C₂H₆", "8 atomi", "C₃H₈", "11 atomi", "C₄H₁₀", "14 atomi"],
		["Mase molare", "CH₄", "16 g/mol", "C₂H₄", "28 g/mol", "C₂H₂", "26 g/mol", "C₂H₆", "30 g/mol"],
		["Simboluri", "Carbon", "C", "Azot", "N", "Hidrogen", "H", "Oxigen", "O"],
		["Valențe uzuale", "Hidrogen", "I", "Oxigen", "II", "Azot în NH₃", "III", "Carbon", "IV"],
		["Înveliș electronic", "H", "1 electron", "He", "2 electroni", "C", "6 electroni", "O", "8 electroni"],
		["Geometrie", "CH₄", "Tetraedrică", "NH₃", "Piramidală", "H₂O", "Unghiulară", "CO₂", "Liniară"],
		["Legături între atomi", "H–H", "Simplă", "O=O", "Dublă", "N≡N", "Triplă", "NaCl solid", "Rețea ionică"],
		["Masa a doi moli", "H₂", "4 g", "CH₄", "32 g", "C₂H₂", "52 g", "CO₂", "88 g"],
		["Procent masic de carbon", "CH₄", "75%", "C₂H₆", "80%", "C₂H₄", "≈ 85,7%", "C₂H₂", "≈ 92,3%"]
	],
	1: [
		["Hidrocarburi", "Etenă", "C₂H₄", "Etină", "C₂H₂", "Propan", "C₃H₈", "Benzen", "C₆H₆"],
		["Grupe funcționale", "Amină primară", "–NH₂", "Aldehidă", "–CHO", "Acid carboxilic", "–COOH", "Alcool", "–OH"],
		["Reacții", "Etenă + H₂", "Etan", "Ardere completă a CH₄", "CO₂ și H₂O", "Polimerizarea etenei", "Polietilenă", "Etină + H₂ (o adiție)", "Etenă"],
		["Catene", "Butan", "4 C în linie", "2-metilpropan", "4 C, ramificat", "Ciclopropan", "Inel cu 3 C", "Ciclohexan", "Inel cu 6 C"],
		["Electroni π", "Etan", "0 electroni π", "Propenă", "2 electroni π", "Etină", "4 electroni π", "Benzen", "6 electroni π"],
		["Izomeri de funcțiune", "Etanol", "Dimetil eter", "Propanal", "Propanonă", "Acid etanoic", "Metanoat de metil", "Propan-1-ol", "Metoxietan"],
		["Identifică formula", "Etanal", "C₂H₄O", "Etan", "C₂H₆", "Etanol", "C₂H₆O", "Acid etanoic", "C₂H₄O₂"],
		["Catene deschise", "Alcan", "CₙH₂ₙ₊₂", "O singură dublă, fără triple", "CₙH₂ₙ", "O singură triplă, fără duble", "CₙH₂ₙ₋₂", "Două triple, fără duble", "CₙH₂ₙ₋₆"],
		["Polimeri", "Etenă", "Polietilenă", "Propenă", "Polipropilenă", "Stiren", "Polistiren", "Cloroetenă", "PVC"],
		["Transformări", "Alchenă → alcan", "Hidrogenare", "Alchenă → alcool", "Hidratare", "Alcool → alchenă", "Deshidratare", "Aldehidă → acid", "Oxidare"]
	],
	2: [
		["În natură", "Bumbac", "Celuloză", "Tendoane", "Colagen", "Zahărul din lapte", "Lactoză", "Rezerva din cartof", "Amidon"],
		["Unități de bază", "Proteine", "Aminoacizi", "Amidon", "Glucoză", "Polietilenă", "Etenă", "Polistiren", "Stiren"],
		["Hidroliză completă", "Zaharoză", "Glucoză și fructoză", "Lactoză", "Glucoză și galactoză", "Maltoză", "Două glucoze", "Dipeptidă", "Doi aminoacizi"],
		["Proteine", "Păr", "Keratină", "Transport de O₂ în sânge", "Hemoglobină", "Coagulare", "Fibrină", "Țesut conjunctiv", "Colagen"],
		["Glucide", "Glucoză", "Aldohexoză", "Fructoză", "Cetohexoză", "Zaharoză", "Dizaharidă", "Celuloză", "Polizaharidă"],
		["Aminoacizi · radicali", "Glicină", "–H", "Alanină", "–CH₃", "Serină", "–CH₂OH", "Cisteină", "–CH₂SH"],
		["Legături caracteristice", "Dipeptidă", "Peptidică", "Trigliceridă", "Esterică", "Maltoză", "Glicozidică", "Cistină", "Punte –S–S–"],
		["Acizi grași · notație C:D", "Palmitic", "16:0", "Stearic", "18:0", "Oleic", "18:1", "Linoleic", "18:2"],
		["În celulă", "ADN", "Dezoxiriboză", "ARN", "Riboză", "ATP", "Trei grupe fosfat", "Glicogen", "Rezervă de glucoză"],
		["Numără legăturile", "Tripeptidă", "2 peptidice", "Pentapeptidă", "4 peptidice", "Trigliceridă", "3 esterice", "Lactoză", "1 glicozidică"]
	]
}
const COLORS := ["a9f2df","ded5ff","ffdcad","ffbfcf"]
var cards: Array[Button] = []
var deck: Array[int] = []
var heading: Label
var message: Label
var next: Button
var rank := 0
var level := 0
var turns := 0
var found := 0
var first := -1
var second := -1
var motion := true
var options={}
var elapsed=0
var watch=Label.new()
var timer=Timer.new()

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	_back_button(back_requested.emit)
	heading = _label(self, "", 22)
	add_child(watch)
	add_child(timer)
	timer.timeout.connect(func():
		elapsed+=1
		watch.text="%02d:%02d"%[int(elapsed/60.0),elapsed%60])
	visibility_changed.connect(func():
		if not is_visible_in_tree(): timer.stop())
	_label(self, "Întoarce câte un cartonaș din fiecare coloană.", 15, LabTheme.MUTED)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	for i in 8:
		var card := _button(grid, "?", flip.bind(i))
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		card.custom_minimum_size.y = 68
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
			card.add_theme_color_override(state, Color("172539"))
		cards.append(card)
	message = _label(self, "", 16)
	next = _button(self, "", _advance, true)

func start(selected_rank: int) -> void:
	rank = selected_rank
	level = 0
	turns = 0
	_deal()

func _deal() -> void:
	first = -1
	second = -1
	found = 0
	elapsed=0
	watch.visible=options.get("timers",false)
	watch.text="00:00"
	if watch.visible: timer.start(1.0)
	else: timer.stop()
	next.hide()
	heading.text = "%d / %d   ·   %s" % [level+1, ROUNDS[rank].size(), ROUNDS[rank][level][0]]
	message.text = "Găsește cele patru perechi."
	var left := [0,1,2,3]
	var right := left.duplicate()
	left.shuffle()
	right.shuffle()
	deck.clear()
	for i in 4:
		deck.append(left[i])
		deck.append(right[i])
	for i in 8:
		cards[i].disabled = false
		_paint(i, false)

func _paint(i: int, revealed: bool) -> void:
	var card := cards[i]
	var color := Color(COLORS[deck[i] if rank==0 else i%2]) if revealed else Color("c4e1ff" if i%2==0 else "f9daec")
	card.text = ROUNDS[rank][level][1+deck[i]*2+i%2] if revealed else "?"
	card.accessibility_name = card.text if revealed else "Cartonaș acoperit %d" % (i+1)
	var style := LabTheme.panel(color, color, 16)
	style.set_content_margin_all(6)
	for state in ["normal","hover","pressed","disabled"]:
		card.add_theme_stylebox_override(state, style)
	if motion and revealed and options.get("feedback",true):
		card.pivot_offset = card.size/2
		card.scale = Vector2(0.65,0.93)
		card.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(card,"scale",Vector2.ONE,0.22)

func flip(i: int) -> void:
	if cards[i].disabled: return
	if second >= 0:
		_paint(first,false)
		_paint(second,false)
		first = -1
		second = -1
	if i == first: return
	if first >= 0 and first%2 == i%2:
		_paint(first,false)
		first = -1
	_paint(i,true)
	if first < 0:
		first = i
		message.text = "Acum alege din coloana cealaltă."
		return
	turns += 1
	var correct := deck[first] == deck[i]
	matched.emit(correct)
	if not correct:
		second = i
		message.text = ("× " if options.get("symbols",false) else "")+"Mai încearcă! Atinge o carte pentru o nouă încercare."
		if options.get("hints",false):
			message.text+="\n"+tr("Compară cele două coloane.")
		return
	cards[first].disabled = true
	cards[i].disabled = true
	first = -1
	found += 1
	message.text = ("✓ " if options.get("symbols",false) else "")+"Ai găsit %d din 4 perechi!" % found
	if found == 4:
		timer.stop()
		round_won.emit(level+1)
		message.text = ("Ai completat toate cele %d de perechi!" % (4*ROUNDS[rank].size()) if level+1==ROUNDS[rank].size() else "Rundă completă!") + " Încercări în total: %d" % turns
		next.text = "Joacă din nou" if level+1==ROUNDS[rank].size() else "Runda următoare"
		next.show()
		_reveal(next)

func _advance() -> void:
	if level+1 == ROUNDS[rank].size(): start(rank)
	else:
		level += 1
		_deal()
	_reveal(heading)
