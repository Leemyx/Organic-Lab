extends "res://scripts/ui/activity_page.gd"

signal back_requested
signal workshop_requested
signal reaction_requested
signal step_changed(step: int)
signal notes_changed(notes: String)
signal completed
signal answer_checked(correct: bool)

const Hydrogenation = preload("res://modules/chemistry_lab/hydrogenation.gd")
const Notebook = preload("res://scripts/data/lab_notebook.gd")
const StereoDiagram = preload("res://modules/detective/butene_stereochemistry.gd")
const FINISHED := 3
const STAGES := ["Compară structurile", "Interpretează reacția", "Bonus · Date experimentale"]
const EVIDENCE := [
	"Proba are formula C₄H₈. Selectează toate structurile de mai jos compatibile cu formula.",
	"Proba are o legătură C=C și formează butan la hidrogenare. Selectează toate structurile de constituție rămase posibile.",
	"Măsurare virtuală în fază gazoasă, la 355 K.\nΔH = −116 ± 1 kJ/mol\nCare valoare de referință se potrivește?",
]
const SOLUTIONS := [
	"Toate cele patru variante au formula C₄H₈. La alchene o legătură dublă reduce numărul de H cu doi. În ciclobutan, același lucru se întâmplă prin închiderea inelului.",
	"But-1-ena și but-2-ena dau butan. 2-Metilpropena dă 2-metilpropan, iar ciclobutanul nu are legătură C=C. Dovezile lasă deschise două poziții ale dublei.",
	"În setul de aici, doar trans-but-2-ena are valoarea de referință în intervalul măsurat, de la −117 la −115 kJ/mol. Cis și trans dau același produs, dar eliberează cantități diferite de energie.",
]
const CORRECT_MASKS := [15, 3, 4]

var step := 0
var presentation := false
var verified := false
var heading: Label
var counter: Label
var meter: ProgressBar
var subject: Label
var evidence: Label
var source: Label
var stereochemistry: StereoDiagram
var choices: Array[Button] = []
var verify_button: Button
var advance_button: Button
var skip_bonus: Button
var workshop_button: Button
var reaction_button: Button
var feedback: Label
var journal: VBoxContainer
var journal_button: Button
var notes: TextEdit
var save_status: Label
var restart_button: Button
var _note_text := ""

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	_back_button(back_requested.emit)
	heading = _label(self, "", 28)
	counter = _label(self, "", 14, LabTheme.MUTED)
	meter = ProgressBar.new()
	meter.max_value = FINISHED
	meter.show_percentage = false
	meter.custom_minimum_size.y = 5
	add_child(meter)
	var panel := _panel(self)
	subject = _label(panel, "", 21, LabTheme.CYAN)
	evidence = _label(panel, "", 17)
	stereochemistry = StereoDiagram.new()
	panel.add_child(stereochemistry)
	for index in Hydrogenation.MOLECULES.size():
		var choice := _button(self, "", _choose.bind(index))
		choice.toggle_mode = true
		choices.append(choice)
	verify_button = _button(self, "", _verify, true)
	feedback = _label(self, "", 17)
	advance_button = _button(self, "Continuă", _advance, true)
	workshop_button = _button(self, "Construiește but-2-ena", workshop_requested.emit)
	reaction_button = _button(self, "Deschide simulatorul", reaction_requested.emit)
	skip_bonus = _button(self, "Încheie fără bonus", _advance)
	source = _label(self, "Sursa valorilor · NIST Chemistry WebBook, Kistiakowsky și colab. (1935).", 13, LabTheme.MUTED)
	journal_button = _button(self, "Caiet de laborator", _toggle_journal)
	journal_button.toggle_mode = true
	journal = _panel(self)
	_label(journal, "Scrie ce ai dedus din fiecare dovadă.", 15)
	notes = TextEdit.new()
	notes.custom_minimum_size.y = 114
	notes.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	notes.placeholder_text = "Observațiile mele"
	notes.virtual_keyboard_enabled = true
	notes.text_changed.connect(_update_notes)
	_fonts[notes] = 16
	journal.add_child(notes)
	save_status = _label(journal, "", 14, LabTheme.MUTED)
	restart_button = _button(self, "Reia dosarul", _restart)
	refresh_language()

func open_case(saved: int, text: String, demo: bool) -> void:
	presentation = demo
	journal_button.set_pressed_no_signal(saved == FINISHED and not demo)
	_note_text = text
	notes.set_block_signals(true)
	notes.text = text
	notes.set_block_signals(false)
	_set_step(0 if demo else clampi(saved, 0, FINISHED))

func set_save_status(text: String) -> void:
	save_status.text = text

func apply_palette(palette: Dictionary) -> void:
	stereochemistry.palette = palette
	stereochemistry.queue_redraw()

func apply_text_size(enabled: bool) -> void:
	super.apply_text_size(enabled)
	stereochemistry.large_text = enabled
	stereochemistry.queue_redraw()

func refresh_language() -> void:
	heading.text = "Mod prezentare · C₄H₈" if presentation else "Dosarul C₄H₈"
	counter.text = Words.say("Dovada %d din %d") % [mini(step + 1, FINISHED), FINISHED]
	meter.value = step
	var finished := step == FINISHED
	subject.text = "Dosar încheiat" if finished else STAGES[step]
	evidence.text = "Compară concluziile despre formulă, poziția legăturii duble și izomerii geometrici." if finished else EVIDENCE[step]
	source.visible = step == 2
	stereochemistry.visible = step == 2
	var options := _options()
	for index in choices.size():
		var choice := choices[index]
		choice.visible = not finished and index < options.size()
		choice.disabled = verified
		if choice.visible:
			choice.text = options[index]
	verify_button.visible = not finished and not verified
	verify_button.text = "Arată explicația" if presentation else "Verifică ipoteza"
	verify_button.disabled = not presentation and _selected_mask() == 0
	advance_button.visible = not finished and verified
	advance_button.text = "Încheie dosarul" if step == 2 else "Continuă"
	workshop_button.visible = step == 0 and not presentation
	reaction_button.visible = step == 1
	skip_bonus.visible = step == 2 and not verified and not presentation
	journal_button.visible = not presentation and not finished
	journal.visible = not presentation and (finished or journal_button.button_pressed)
	restart_button.visible = finished
	if verified:
		feedback.text = SOLUTIONS[step]

func _options() -> Array[String]:
	if step == 2:
		return [
			Words.say("But-1-enă") + " · −126 kJ/mol",
			Words.say("cis-But-2-enă") + " · −120 kJ/mol",
			Words.say("trans-But-2-enă") + " · −116 kJ/mol",
		]
	var options: Array[String] = []
	for molecule in Hydrogenation.MOLECULES:
		options.append("%s\n%s" % [Words.say(molecule.name), Words.say(molecule.formula)])
	return options

func _selected_mask() -> int:
	var mask := 0
	for index in choices.size():
		if choices[index].visible and choices[index].button_pressed:
			mask |= 1 << index
	return mask

func _choose(index: int) -> void:
	if step == 2 and choices[index].button_pressed:
		for other in choices.size():
			if other != index:
				choices[other].set_pressed_no_signal(false)
	verify_button.disabled = not presentation and _selected_mask() == 0

func _verify() -> void:
	if step == FINISHED or verified:
		return
	verified = presentation or _selected_mask() == CORRECT_MASKS[step]
	feedback.text = SOLUTIONS[step] if verified else _hint()
	feedback.theme_type_variation = &"AccentLabel" if verified else &"WarningLabel"
	feedback.show()
	if verified:
		for index in choices.size():
			choices[index].set_pressed_no_signal((CORRECT_MASKS[step] & (1 << index)) != 0)
	if not presentation:
		answer_checked.emit(verified)
	refresh_language()
	_reveal(advance_button if verified else feedback)

func _hint() -> String:
	match step:
		0: return "Numără atomii din fiecare formulă. Ciclobutanul are patru grupări CH₂."
		1:
			var selected := _selected_mask()
			if selected & 8:
				return "Caută legătura C=C în ciclobutan. Inelul lui are doar legături simple."
			if selected & 4:
				return "Urmărește ramificația din 2-metilpropenă. Ea rămâne în produs."
			return "Testează și cealaltă poziție a legăturii duble pe lanțul liniar."
		_: return "Aplică marja de ±1 kJ/mol și caută valoarea din interval."

func _toggle_journal() -> void:
	journal.visible = journal_button.button_pressed
	if journal.visible:
		_reveal(journal_button)

func _advance() -> void:
	if step == FINISHED or (not verified and step != 2):
		return
	_set_step(step + 1)
	if not presentation:
		step_changed.emit(step)
		if step == FINISHED:
			completed.emit()
	_reveal(heading)

func _restart() -> void:
	_set_step(0)
	if not presentation:
		step_changed.emit(0)
	_reveal(heading)

func _set_step(value: int) -> void:
	step = value
	verified = false
	feedback.hide()
	for choice in choices:
		choice.set_pressed_no_signal(false)
	refresh_language()

func _update_notes() -> void:
	var text := notes.text.left(Notebook.MAX_NOTES)
	if text != notes.text:
		notes.set_block_signals(true)
		notes.text = text
		notes.set_caret_line(notes.get_line_count() - 1)
		notes.set_caret_column(notes.get_line(notes.get_caret_line()).length())
		notes.set_block_signals(false)
	if _note_text != text:
		_note_text = text
		notes_changed.emit(text)

