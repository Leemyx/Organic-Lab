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

var round_state := TimedRound.new()
var back_button: Button
var start_button: Button
var next_button: Button
var replay_button: Button
var choices: Array[Button] = []
var time_bar: ProgressBar
var time_label: Label
var score_label: Label
var counter: Label
var prompt: Label
var subject: Label
var feedback: Label
var correction: Label
var result_title: Label
var result_score: Label
var result_summary: Label
var round_length: Label
var round_rules: Label
var intro: VBoxContainer
var play: VBoxContainer
var result: VBoxContainer
var review: VBoxContainer
var font_sizes: Dictionary = {}
var application_paused := false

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
	intro.add_child(start_button)

func _build_play() -> void:
	play = _column(self)
	var timer := _panel(play)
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
	for index in 3:
		var choice := _button("")
		choice.pressed.connect(_answer.bind(index))
		play.add_child(choice)
		choices.append(choice)
	review = _column(play)
	feedback = _label("", 16, LabTheme.CYAN)
	review.add_child(feedback)
	correction = _label("", 16)
	review.add_child(correction)
	next_button = _button("", true)
	next_button.pressed.connect(_advance)
	review.add_child(next_button)

func _build_result() -> void:
	result = _column(self)
	var card := _panel(result)
	result_title = _label("", 26)
	card.add_child(result_title)
	result_score = _label("", 30, LabTheme.CYAN)
	card.add_child(result_score)
	result_summary = _label("", 16)
	card.add_child(result_summary)
	replay_button = _button("Joacă din nou", true)
	replay_button.pressed.connect(_start)
	result.add_child(replay_button)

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
	round_state.start(Time.get_ticks_msec())
	_refresh()
	choices[0].grab_focus()

func _answer(index: int) -> void:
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
	intro.visible = phase == Phase.READY
	play.visible = phase == Phase.QUESTION or phase == Phase.REVIEW
	result.visible = phase == Phase.FINISHED
	review.visible = phase == Phase.REVIEW
	_sync_clock()
	if play.visible:
		_show_question()
	elif result.visible:
		result_title.text = "Timpul a expirat" if round_state.expired else "Rundă încheiată"
		result_score.text = Words.say("%d / %d puncte") % [round_state.score, TimedRound.QUESTION_COUNT * TimedRound.POINTS_PER_ANSWER]
		var correct_count := roundi(round_state.score / float(TimedRound.POINTS_PER_ANSWER))
		result_summary.text = Words.say("%d din %d răspunsuri corecte") % [correct_count, TimedRound.QUESTION_COUNT]

func _show_question() -> void:
	var question := round_state.current_question()
	counter.text = Words.say("Întrebarea %d din %d") % [round_state.question_index + 1, TimedRound.QUESTION_COUNT]
	score_label.text = Words.say("%d puncte") % round_state.score
	_update_clock(ceili(round_state.time_left_ms(Time.get_ticks_msec()) / 1000.0))
	prompt.text = PROMPTS[question.kind]
	subject.text = question.subject
	for index in choices.size():
		choices[index].text = question.options[index]
		choices[index].visible = not review.visible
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
