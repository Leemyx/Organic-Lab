extends "res://scripts/ui/activity_page.gd"

signal back_requested
signal matched(correct: bool)

# Each round pairs a clue on the left with its partner on the right.
const ROUNDS := {
	10: [
		["Atomii", "Carbon", "6 protoni", "Hidrogen", "1 proton", "Oxigen", "8 protoni", "Azot", "7 protoni"],
		["Numără atomii", "CH₄", "5 atomi", "C₂H₆", "8 atomi", "C₃H₈", "11 atomi", "C₄H₁₀", "14 atomi"],
		["Mase molare", "CH₄", "16 g/mol", "C₂H₄", "28 g/mol", "C₂H₂", "26 g/mol", "C₂H₆", "30 g/mol"]
	],
	11: [
		["Hidrocarburi", "Etenă", "C₂H₄", "Etină", "C₂H₂", "Propan", "C₃H₈", "Benzen", "C₆H₆"],
		["Grupe funcționale", "Amină primară", "–NH₂", "Aldehidă", "–CHO", "Acid carboxilic", "–COOH", "Alcool", "–OH"],
		["Reacții", "Etenă + H₂", "Etan", "Ardere completă a CH₄", "CO₂ și H₂O", "Polimerizarea etenei", "Polietilenă", "Etină + H₂ (o adiție)", "Etenă"]
	],
	12: [
		["În natură", "Bumbac", "Celuloză", "Tendoane", "Colagen", "Zahărul din lapte", "Lactoză", "Rezerva din cartof", "Amidon"],
		["Unități de bază", "Proteine", "Aminoacizi", "Amidon", "Glucoză", "Polietilenă", "Etenă", "Polistiren", "Stiren"],
		["Hidroliză completă", "Zaharoză", "Glucoză și fructoză", "Lactoză", "Glucoză și galactoză", "Maltoză", "Două glucoze", "Dipeptidă", "Doi aminoacizi"]
	]
}
const COLORS := ["a9f2df","ded5ff","ffdcad","ffbfcf"]
var cards: Array[Button] = []
var deck: Array[int] = []
var heading: Label
var message: Label
var next: Button
var grade := 10
var level := 0
var turns := 0
var found := 0
var first := -1
var second := -1
var motion := true

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	_back_button(back_requested.emit)
	heading = _label(self, "", 22)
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

func start(selected_grade: int) -> void:
	grade = selected_grade
	level = 0
	turns = 0
	_deal()

func _deal() -> void:
	first = -1
	second = -1
	found = 0
	next.hide()
	heading.text = "%d / 3   ·   %s" % [level+1, ROUNDS[grade][level][0]]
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
	var color := Color(COLORS[deck[i]]) if revealed else Color("c4e1ff" if i%2==0 else "f9daec")
	card.text = ROUNDS[grade][level][1+deck[i]*2+i%2] if revealed else "?"
	card.accessibility_name = card.text if revealed else "Cartonaș acoperit %d" % (i+1)
	var style := LabTheme.panel(color, color, 16)
	style.set_content_margin_all(6)
	for state in ["normal","hover","pressed","disabled"]:
		card.add_theme_stylebox_override(state, style)
	if motion and revealed:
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
		message.text = "Mai încearcă! Atinge o carte pentru o nouă încercare."
		return
	cards[first].disabled = true
	cards[i].disabled = true
	first = -1
	found += 1
	message.text = "Ai găsit %d din 4 perechi!" % found
	if found == 4:
		message.text = ("Ai completat toate cele 12 perechi!" if level==2 else "Rundă completă!") + " Încercări în total: %d" % turns
		next.text = "Joacă din nou" if level==2 else "Runda următoare"
		next.show()
		_reveal(next)

func _advance() -> void:
	if level == 2: start(grade)
	else:
		level += 1
		_deal()
	_reveal(heading)
