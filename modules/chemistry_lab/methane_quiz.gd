extends "res://scripts/ui/activity_page.gd"

signal restart_lesson

const QUESTIONS := [
	{"prompt": "Câte legături simple formează carbonul într-o moleculă de metan?", "choices": ["2","4","6"], "correct": 1,
		"why": "Carbonul din CH₄ formează câte o legătură cu fiecare dintre cei patru atomi de hidrogen."},
	{"prompt": "Care formulă reprezintă oxigenul molecular care reacționează cu metanul?", "choices": ["O₂","CO₂","H₂O"], "correct": 0,
		"why": "Fiecare moleculă O₂ conține doi atomi de oxigen."},
	{"prompt": "În ce substanță ajunge carbonul din metan la arderea completă?", "choices": ["H₂O","CO","CO₂"], "correct": 2,
		"why": "La arderea completă, carbonul din metan ajunge în dioxidul de carbon."},
	{"prompt": "Câte molecule de apă conțin toți atomii de hidrogen dintr-o moleculă CH₄?", "choices": ["1","2","4"], "correct": 1,
		"why": "Fiecare moleculă de apă conține doi atomi de hidrogen. Două molecule de apă conțin patru."},
	{"prompt": "Câți atomi de oxigen se găsesc în total în CO₂ + 2H₂O?", "choices": ["2","3","4"], "correct": 2,
		"why": "CO₂ conține doi atomi de oxigen, iar cele două molecule de apă mai conțin câte unul."},
	{"prompt": "Câte molecule O₂ sunt necesare pentru arderea completă a unei molecule CH₄?", "choices": ["2","3","4"], "correct": 0,
		"why": "Cele două molecule O₂ furnizează cei patru atomi de oxigen din produși."},
	{"prompt": "Ce modifici când echilibrezi o ecuație chimică?", "choices": ["Indicii din formule","Coeficienții din fața formulelor","Simbolurile elementelor"], "correct": 1,
		"why": "Coeficienții schimbă numărul de molecule. Un indice schimbat ar descrie altă compoziție."},
	{"prompt": "Dacă ard complet trei molecule CH₄, câte molecule de apă se formează?", "choices": ["3","4","6"], "correct": 2,
		"why": "Din fiecare moleculă CH₄ se formează două molecule H₂O. Din trei se formează șase."},
	{"prompt": "Cum se schimbă energia la arderea completă a metanului?", "choices": ["Se eliberează căldură","Se absoarbe căldură în bilanțul total","Schimbul de căldură este zero"], "correct": 0,
		"why": "Arderea completă a metanului este exotermă: transferă căldură către mediul înconjurător."},
]

var answers: Array[int] = []
var progress_label: Label
var question: Label
var choices: Array[Button] = []
var next_button: Button
var play: VBoxContainer
var result: VBoxContainer
var grade_label: Label
var summary: Label
var corrections: Label
var selected := -1

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	_label(self, "3/3 · Evaluare", 15, LabTheme.CYAN)
	_label(self, "Test despre metan", 26)
	play = _panel(self)
	progress_label = _label(play, "", 15, LabTheme.CYAN)
	_label(play, "Alege un răspuns. Primești un punct din oficiu și câte un punct pentru fiecare răspuns corect.", 14, LabTheme.MUTED)
	question = _label(play, "", 19)
	var group := ButtonGroup.new()
	for index in 3:
		var choice := _button(play, "", _select.bind(index))
		choice.toggle_mode = true
		choice.button_group = group
		choices.append(choice)
	next_button = _button(play, "", _confirm, true)
	result = _panel(self)
	grade_label = _label(result, "", 26, LabTheme.CYAN)
	summary = _label(result, "", 16)
	corrections = _label(result, "", 15)
	_button(result, "Reia testul", restart, true)
	_button(result, "Reia lecția", restart_lesson.emit)
	restart()

func restart() -> void:
	answers.clear()
	selected = -1
	refresh_language()
	if is_visible_in_tree():
		_reveal(progress_label)

func _select(index: int) -> void:
	selected = index
	next_button.disabled = false

func _confirm() -> void:
	if selected < 0 or answers.size() >= QUESTIONS.size():
		return
	answers.append(selected)
	selected = -1
	refresh_language()
	_reveal(grade_label if result.visible else progress_label)

func refresh_language() -> void:
	var finished := answers.size() == QUESTIONS.size()
	play.visible = not finished
	result.visible = finished
	if finished:
		_show_grade()
		return
	var item: Dictionary = QUESTIONS[answers.size()]
	progress_label.text = Words.say("Întrebarea %d din %d") % [answers.size() + 1, QUESTIONS.size()]
	question.text = item.prompt
	for index in choices.size():
		choices[index].text = item.choices[index]
		choices[index].set_pressed_no_signal(index == selected)
	next_button.disabled = selected < 0
	next_button.text = "Vezi nota" if answers.size() + 1 == QUESTIONS.size() else "Întrebarea următoare"

func _show_grade() -> void:
	var correct := 0
	var review := PackedStringArray()
	for index in answers.size():
		var item: Dictionary = QUESTIONS[index]
		if answers[index] == item.correct:
			correct += 1
			continue
		review.append("%d. %s\n%s\n%s\n%s" % [index + 1, Words.say(item.prompt),
			Words.say("Ai ales: %s") % Words.say(item.choices[answers[index]]),
			Words.say("Răspuns corect: %s") % Words.say(item.choices[item.correct]), Words.say(item.why)])
	grade_label.text = Words.say("Nota %d/10") % (1 + correct)
	summary.text = Words.say("%d din %d răspunsuri corecte") % [correct, QUESTIONS.size()]
	corrections.text = "\n\n".join(review)
	corrections.visible = not review.is_empty()
