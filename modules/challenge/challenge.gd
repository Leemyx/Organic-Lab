extends VBoxContainer

signal back_requested
signal round_completed(score: int)
signal answer_checked(correct: bool)

const TimedRound = preload("res://modules/challenge/timed_round.gd")
const Phase = TimedRound.Phase
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")
const PROMPTS := {
	"formula": "Alege formula moleculară.",
	"name": "Identifică substanța după structură.",
	"family": "Ce clasă de hidrocarburi indică structura?",
}
const FAMILY_CLUES := {
	"alcan": "Structura este aciclică și toate legăturile sunt simple.",
	"alchenă": "Catena deschisă conține o legătură dublă C=C.",
	"alchină": "Catena deschisă conține o legătură triplă C≡C.",
	"cicloalcan": "Atomii de carbon formează un inel cu legături simple.",
}

var round_state := TimedRound.new()
var back_button: Button
var start_button: Button
var next_button: Button
var replay_button: Button
var practice_button: Button
var skip_practice_button: Button
var clock_panel: Control
var choices: Array[Button] = []
var time_bar: ProgressBar
var time_label: Label
var score_label: Label
var counter: Label
var prompt: Label
var subject: Label
var practice_hint: Label
var feedback: Label
var correction: Label
var result_title: Label
var result_score: Label
var result_summary: Label
var practice_summary: Label
var round_length: Label
var round_rules: Label
var intro: VBoxContainer
var play: VBoxContainer
var result: VBoxContainer
var review: VBoxContainer
var font_sizes: Dictionary = {}
var application_paused := false
var practicing := false
var practice_index := 0
var practice_solved := false
var practice_completed := false
var practice_recovered := 0
var practice_attempts: Array[int] = []

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	back_button = _button("Înapoi la meniu")
	back_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back_button.pressed.connect(back_requested.emit)
	add_child(back_button)
	_build_intro()
	_build_play()
	_build_result()
	visibility_changed.connect(_sync_clock)
	refresh_language()

func _build_intro() -> void:
	intro = _column(self)
	intro.add_child(_label("Provocări contra timp", 30))
	var card := _panel(intro)
	round_length = _label("", 21, LabTheme.CYAN)
	card.add_child(round_length)
	card.add_child(_label("Asociază formule, denumiri și clase de hidrocarburi.", 17))
	round_rules = _label("", 16, LabTheme.MUTED)
	card.add_child(round_rules)
	start_button = _button("Începe runda", true)
	start_button.pressed.connect(_start)
	card.add_child(start_button)

func _build_play() -> void:
	play = _column(self)
	var timer := _panel(play)
	clock_panel = timer.get_parent() as Control
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	timer.add_child(row)
	counter = _label("", 15)
	counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(counter)
	time_label = _label("", 21, LabTheme.CYAN)
	time_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(time_label)
	time_bar = ProgressBar.new()
	time_bar.show_percentage = false
	time_bar.max_value = TimedRound.ROUND_SECONDS
	time_bar.custom_minimum_size.y = 6
	timer.add_child(time_bar)
	score_label = _label("", 15, LabTheme.MUTED)
	timer.add_child(score_label)
	var question := _panel(play)
	prompt = _label("", 17)
	question.add_child(prompt)
	subject = _label("", 30, LabTheme.VIOLET)
	question.add_child(subject)
	practice_hint = _label("", 15)
	practice_hint.theme_type_variation = &"WarningLabel"
	question.add_child(practice_hint)
	for index in 3:
		var choice := _button("")
		choice.pressed.connect(_answer.bind(index))
		question.add_child(choice)
		choices.append(choice)
	review = _column(play)
	feedback = _label("", 16, LabTheme.CYAN)
	review.add_child(feedback)
	correction = _label("", 16)
	review.add_child(correction)
	next_button = _button("", true)
	next_button.pressed.connect(_advance)
	review.add_child(next_button)
	skip_practice_button = _button("Sari întrebarea")
	skip_practice_button.pressed.connect(_skip_practice)
	play.add_child(skip_practice_button)

func _build_result() -> void:
	result = _column(self)
	var card := _panel(result)
	result_title = _label("", 26)
	card.add_child(result_title)
	result_score = _label("", 30, LabTheme.CYAN)
	card.add_child(result_score)
	result_summary = _label("", 16)
	card.add_child(result_summary)
	practice_summary = _label("", 16, LabTheme.CYAN)
	card.add_child(practice_summary)
	replay_button = _button("Joacă din nou", true)
	replay_button.pressed.connect(_start)
	result.add_child(replay_button)
	practice_button = _button("Reia întrebările greșite")
	practice_button.pressed.connect(_start_practice)
	result.add_child(practice_button)

func refresh_language() -> void:
	round_length.text = Words.say("%d întrebări · %d secunde") % [TimedRound.QUESTION_COUNT, TimedRound.ROUND_SECONDS]
	round_rules.text = Words.say("%d puncte pentru fiecare răspuns corect. Cronometrul se oprește cât citești feedbackul.") % TimedRound.POINTS_PER_ANSWER
	_refresh()

func apply_text_size(enabled: bool) -> void:
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if enabled else 0))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_RESUMED:
		application_paused = what == NOTIFICATION_APPLICATION_PAUSED
		if is_node_ready():
			_sync_clock()

func _sync_clock() -> void:
	var now := Time.get_ticks_msec()
	var running := is_visible_in_tree() and not application_paused and round_state.phase == Phase.QUESTION
	if running:
		round_state.resume(now)
	else:
		round_state.pause(now)
	set_process(running)

func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	if round_state.check_timeout(now):
		_finish_round()
		return
	var seconds := ceili(round_state.time_left_ms(now) / 1000.0)
	if seconds != int(time_bar.value):
		_update_clock(seconds)

func _start() -> void:
	practicing = false
	practice_completed = false
	round_state.start(Time.get_ticks_msec())
	_refresh()
	choices[0].grab_focus()

func _answer(index: int) -> void:
	if practicing:
		_answer_practice(index)
		return
	if round_state.phase != Phase.QUESTION:
		return
	round_state.answer(index, Time.get_ticks_msec())
	if round_state.phase == Phase.FINISHED:
		_finish_round()
		return
	_refresh()
	if round_state.phase == Phase.REVIEW:
		next_button.grab_focus()
		answer_checked.emit(index == round_state.current_question().correct)
		_reveal_review()

func _advance() -> void:
	if practicing:
		_advance_practice()
		return
	if round_state.phase != Phase.REVIEW:
		return
	round_state.advance(Time.get_ticks_msec())
	if round_state.phase == Phase.FINISHED:
		_finish_round()
		return
	_refresh()
	choices[0].grab_focus()

func _finish_round() -> void:
	_refresh()
	replay_button.grab_focus()
	round_completed.emit(round_state.score)
	if round_state.expired:
		answer_checked.emit(false)

func _reveal_review() -> void:
	await get_tree().process_frame
	if not review.is_visible_in_tree():
		return
	var ancestor := get_parent()
	while ancestor and not ancestor is ScrollContainer:
		ancestor = ancestor.get_parent()
	if ancestor:
		ancestor.ensure_control_visible(review)

func _refresh() -> void:
	var phase := round_state.phase
	intro.visible = phase == Phase.READY and not practicing
	play.visible = practicing or phase == Phase.QUESTION or phase == Phase.REVIEW
	result.visible = phase == Phase.FINISHED and not practicing
	review.visible = practice_solved if practicing else phase == Phase.REVIEW
	clock_panel.visible = not practicing
	practice_hint.visible = practicing and not practice_solved and not practice_attempts.is_empty()
	skip_practice_button.visible = practicing and not practice_solved
	_sync_clock()
	if practicing:
		_show_practice()
	elif play.visible:
		_show_question()
	elif result.visible:
		result_title.text = "Timpul a expirat" if round_state.expired else "Rundă încheiată"
		result_score.text = Words.say("%d / %d puncte") % [round_state.score, TimedRound.QUESTION_COUNT * TimedRound.POINTS_PER_ANSWER]
		var correct_count := roundi(round_state.score / float(TimedRound.POINTS_PER_ANSWER))
		result_summary.text = Words.say("%d din %d răspunsuri corecte") % [correct_count, TimedRound.QUESTION_COUNT]
		practice_button.visible = not round_state.missed.is_empty()
		practice_summary.visible = practice_completed
		if practice_completed:
			practice_summary.text = Words.say("%d din %d întrebări recuperate") % [practice_recovered, round_state.missed.size()]

func _start_practice() -> void:
	if round_state.phase != Phase.FINISHED or round_state.missed.is_empty():
		return
	practicing = true
	practice_index = 0
	practice_recovered = 0
	practice_solved = false
	practice_completed = false
	practice_attempts.clear()
	_refresh()
	choices[0].grab_focus()

func _answer_practice(index: int) -> void:
	if practice_solved or index < 0 or index >= choices.size() or index in practice_attempts:
		return
	practice_solved = index == round_state.missed[practice_index].correct
	if practice_solved:
		practice_recovered += 1
	else:
		practice_attempts.append(index)
	_refresh()
	answer_checked.emit(practice_solved)
	if practice_solved:
		next_button.grab_focus()
		_reveal_review()
	else:
		for choice in choices:
			if not choice.disabled:
				choice.grab_focus()
				break

func _advance_practice() -> void:
	if not practice_solved:
		return
	_next_practice_item()

func _skip_practice() -> void:
	if practicing and not practice_solved:
		_next_practice_item()

func _next_practice_item() -> void:
	practice_index += 1
	practice_solved = false
	practice_attempts.clear()
	practicing = practice_index < round_state.missed.size()
	practice_completed = not practicing
	_refresh()
	if practicing:
		choices[0].grab_focus()
	else:
		replay_button.grab_focus()

func _show_practice() -> void:
	var question := round_state.missed[practice_index]
	prompt.text = Words.say("Recapitulare fără cronometru · %d/%d") % [practice_index + 1, round_state.missed.size()] + "\n" + Words.say(PROMPTS[question.kind])
	subject.text = Words.say(question.subject)
	for index in choices.size():
		choices[index].text = question.options[index]
		choices[index].visible = not review.visible
		choices[index].disabled = index in practice_attempts
	if practice_hint.visible:
		practice_hint.text = Words.say("Mai încearcă") + "\n" + _practice_clue(question)
	if review.visible:
		feedback.text = "Răspuns corect"
		correction.text = _practice_explanation(question)
		next_button.text = "Încheie recapitularea" if practice_index + 1 == round_state.missed.size() else "Următoarea întrebare"

func _practice_clue(question: Dictionary) -> String:
	var target: Dictionary = question.target
	match question.kind:
		"formula":
			return Words.say("Folosește structura %s pentru a număra separat atomii C și H.") % Words.say(target.structure)
		"name":
			match target.id:
				"but_1_ene", "but_2_ene":
					return Words.say("Numerotează catena de la capătul cel mai apropiat de legătura dublă.")
				"methylpropene":
					return Words.say("Catena principală are trei atomi C și o ramificație metil.")
				"cyclobutane":
					return Words.say("Recunoaște inelul cu patru atomi C și caută prefixul «ciclo».")
			return Words.say("Numără atomii C din catenă și verifică ordinul legăturilor.")
	return Words.say(FAMILY_CLUES[target.family])

func _practice_explanation(question: Dictionary) -> String:
	var target: Dictionary = question.target
	match question.kind:
		"formula":
			return Words.say("Număr de atomi · C %d · H %d. Formula este %s.") % [target.carbon, target.hydrogen, target.formula]
		"name":
			var compound := Words.say(target.name)
			if target.id in ["but_1_ene", "but_2_ene"]:
				var locant := 1 if target.id == "but_1_ene" else 2
				return Words.say("Legătura dublă începe la carbonul %d. Denumirea este %s.") % [locant, compound]
			if target.id in ["methylpropene", "cyclobutane"]:
				return _practice_clue(question) + " " + Words.say("Denumirea este %s.") % compound
			return Words.say("C în catenă · %d. Clasa · %s. Denumirea · %s.") % [target.carbon, Words.say(target.family), compound]
	return _practice_clue(question) + " " + Words.say("Clasa · %s.") % Words.say(target.family)

func _show_question() -> void:
	var question := round_state.current_question()
	counter.text = Words.say("Întrebarea %d din %d") % [round_state.question_index + 1, TimedRound.QUESTION_COUNT]
	score_label.text = Words.say("%d puncte") % round_state.score
	_update_clock(ceili(round_state.time_left_ms(Time.get_ticks_msec()) / 1000.0))
	prompt.text = PROMPTS[question.kind]
	subject.text = Words.say(question.subject)
	for index in choices.size():
		choices[index].text = question.options[index]
		choices[index].visible = not review.visible
		choices[index].disabled = false
	if review.visible:
		if round_state.selected_answer == question.correct:
			feedback.text = Words.say("Corect. +%d puncte.") % TimedRound.POINTS_PER_ANSWER
		else:
			feedback.text = "Răspuns greșit"
		var target: Dictionary = question.target
		correction.text = "%s · %s · %s" % [Words.say(target.name), target.formula, Words.say(target.family)]
		next_button.text = "Vezi rezultatul" if round_state.question_index + 1 == TimedRound.QUESTION_COUNT else "Următoarea întrebare"

func _update_clock(seconds: int) -> void:
	time_bar.value = seconds
	time_label.text = Words.say("%d s") % seconds

func _column(parent: Control) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	parent.add_child(column)
	return column

func _panel(parent: VBoxContainer) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"MissionPanel"
	parent.add_child(panel)
	return _column(panel)

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LabTheme.label_color(label, color)
	font_sizes[label] = font_size
	return label

func _button(value: String, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 52
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	font_sizes[button] = 16
	if primary:
		LabTheme.accent(button)
	return button
