extends "res://scripts/ui/activity_page.gd"
signal back_requested
signal answered(correct: bool)

const TOPICS := ["Alcani", "Alchene", "Alchine", "Cicloalcani", "Alcooli", "Aldehide", "Cetone", "Acizi carboxilici", "Esteri", "Eteri", "Arene", "Amine", "Amide"]
const RULES := [
	["CₙH₂ₙ₊₂", 2, 0, 0], ["CₙH₂ₙ", 0, 0, 0], ["CₙH₂ₙ₋₂", -2, 0, 0],
	["CₙH₂ₙ", 0, 0, 0], ["CₙH₂ₙ₊₂O", 2, 1, 0], ["CₙH₂ₙO", 0, 1, 0],
	["CₙH₂ₙO", 0, 1, 0], ["CₙH₂ₙO₂", 0, 2, 0], ["CₙH₂ₙO₂", 0, 2, 0],
	["CₙH₂ₙ₊₂O", 2, 1, 0], ["CₙH₂ₙ₋₆", -6, 0, 0], ["CₙH₂ₙ₊₃N", 3, 0, 1],
	["CₙH₂ₙ₊₁NO", 1, 1, 1]
]
const DESCRIPTIONS := [
	"alcani aciclici", "alchene aciclice cu o legătură dublă", "alchine aciclice cu o legătură triplă",
	"cicloalcani cu un singur ciclu", "alcooli monohidroxilici saturați aciclici", "aldehide saturate aciclice cu o grupă aldehidă",
	"cetone saturate aciclice cu o grupă carbonil", "acizi monocarboxilici saturați aciclici", "esteri saturați aciclici cu o grupă ester",
	"eteri saturați aciclici", "arene monociclice cu un nucleu benzenic și substituenți alchil saturați",
	"amine saturate aciclice cu o grupă amino", "amide saturate aciclice cu o grupă amidă"
]
const MIN_C := [1, 2, 2, 3, 1, 1, 3, 1, 2, 2, 6, 1, 1]
const DIGITS := "₀₁₂₃₄₅₆₇₈₉"
var picker := OptionButton.new()
var prompt: Label
var counter: Label
var feedback: Label
var choices: Array[Button] = []
var advance: Button
var progress_bar := ProgressBar.new()
var questions: Array[int] = []
var index := 0
var score := 0
var solution := ""
var explanation := ""

func _ready() -> void:
	add_theme_constant_override("separation", 18)
	_back_button(back_requested.emit)
	_label(self, "Antrenează-ți cunoștințele", 30)
	_label(self, "Alege o temă și rezolvă 30 de întrebări.", 16, LabTheme.MUTED)
	picker.custom_minimum_size.y = 56
	for topic in TOPICS:
		picker.add_item(topic)
	add_child(picker)
	var card := _panel(self)
	counter = _label(card, "", 15, LabTheme.CYAN)
	progress_bar.max_value = 30
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size.y = 8
	card.add_child(progress_bar)
	prompt = _label(card, "", 20)
	for i in 4:
		choices.append(_button(card, "", _choose.bind(i)))
	feedback = _label(card, "", 16)
	advance = _button(card, "", _advance, true)
	picker.item_selected.connect(func(_topic: int): restart())
	restart()

func restart() -> void:
	index = 0
	score = 0
	questions.clear()
	for n in 30:
		questions.append(n)
	questions.shuffle()
	_question()

func _subscript(number: int) -> String:
	var digits := ""
	for digit in str(number):
		digits += DIGITS[int(digit)]
	return digits

func _formula(n: int, h: int, oxygen: int, nitrogen: int) -> String:
	var value := "C" + (_subscript(n) if n > 1 else "") + "H" + (_subscript(h) if h > 1 else "")
	if nitrogen > 0:
		value += "N" + (_subscript(nitrogen) if nitrogen > 1 else "")
	if oxygen > 0:
		value += "O" + (_subscript(oxygen) if oxygen > 1 else "")
	return value

func _question() -> void:
	var question_id: int = questions[index]
	var n: int = MIN_C[picker.selected] + question_id % 10
	var kind := floori(question_id / 10.0)
	var rule: Array = RULES[picker.selected]
	var h: int = 2 * n + rule[1]
	var formula := _formula(n, h, rule[2], rule[3])
	var options: Array[String] = []
	counter.text = "%s  ·  %d / 30" % [tr(TOPICS[picker.selected]), index + 1]
	progress_bar.value = index
	explanation = "Formula generală pentru %s este %s. Pentru n = %d, numărul atomilor de hidrogen este 2 × %d %s %d = %d. Rezultă %s." % [DESCRIPTIONS[picker.selected], rule[0], n, n, "+" if rule[1] >= 0 else "−", absi(rule[1]), h, formula]
	if kind == 0:
		solution = formula
		options = [formula, _formula(n, h + 1, rule[2], rule[3]), _formula(n, h + 2, rule[2], rule[3]), _formula(n, h + 4, rule[2], rule[3])]
		prompt.text = "Care este formula moleculară pentru %s cu %d atomi de carbon?" % [DESCRIPTIONS[picker.selected], n]
	elif kind == 1:
		solution = str(h)
		options = [str(h), str(h + 1), str(h + 2), str(h + 4)]
		prompt.text = "Câți atomi de hidrogen are o moleculă din clasa %s cu %d atomi de carbon?" % [DESCRIPTIONS[picker.selected], n]
	else:
		solution = str(n)
		options = [str(n), str(n + 1), str(n + 2), str(n + 3)]
		prompt.text = "Câți atomi de carbon are un compus %s cu formula %s?" % [DESCRIPTIONS[picker.selected], formula]
		explanation = "Indicele carbonului din formula %s arată că molecula are %d atomi de carbon. Indicele 1 nu se scrie." % [formula, n]
	options.shuffle()
	for i in choices.size():
		choices[i].text = options[i]
		choices[i].disabled = false
	feedback.hide()
	advance.hide()

func _choose(i: int) -> void:
	if choices[i].disabled:
		return
	var correct := choices[i].text == solution
	score += int(correct)
	answered.emit(correct)
	for button in choices:
		button.disabled = true
	feedback.text = ("Corect!" if correct else "Răspuns corect: %s" % solution) + "\n" + explanation
	advance.text = "Întrebarea următoare"
	if index + 1 == questions.size():
		feedback.text += "\nRezultat: %d / 30" % score
		advance.text = "Reia testul"
	progress_bar.value = index + 1
	feedback.show()
	advance.show()
	_reveal(advance)

func _advance() -> void:
	index += 1
	if index == questions.size():
		restart()
	else:
		_question()
	choices[0].grab_focus()
	_reveal(prompt)

