extends RefCounted
## The round uses a monotonic clock supplied by its caller, in milliseconds.

const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const QUESTION_COUNT := 6
const ROUND_SECONDS := 45
const POINTS_PER_ANSWER := 10
const QUESTION_TYPES := ["formula", "name", "family"]
const FAMILIES := ["alcan", "alchenă", "alchină", "cicloalcan"]

enum Phase { READY, QUESTION, REVIEW, FINISHED }

var phase := Phase.READY
var questions: Array[Dictionary] = []
var missed: Array[Dictionary] = []
var question_index := 0
var selected_answer := -1
var score := 0
var expired := false
var _remaining_ms := ROUND_SECONDS * 1000
var _deadline_ms := 0

func start(now_ms: int) -> void:
	var targets := Validator.TARGETS.duplicate()
	targets.shuffle()
	questions.clear()
	missed.clear()
	for index in QUESTION_COUNT:
		questions.append(_make_question(targets[index], QUESTION_TYPES[index % QUESTION_TYPES.size()]))
	question_index = 0
	selected_answer = -1
	score = 0
	expired = false
	_remaining_ms = ROUND_SECONDS * 1000
	_deadline_ms = 0
	phase = Phase.QUESTION
	resume(now_ms)

func current_question() -> Dictionary:
	return questions[question_index]

func time_left_ms(now_ms: int) -> int:
	return maxi(0, _deadline_ms - now_ms) if _deadline_ms != 0 else _remaining_ms

func pause(now_ms: int) -> void:
	_remaining_ms = time_left_ms(now_ms)
	_deadline_ms = 0

func resume(now_ms: int) -> void:
	if phase == Phase.QUESTION and _deadline_ms == 0:
		_deadline_ms = now_ms + _remaining_ms

func check_timeout(now_ms: int) -> bool:
	if phase != Phase.QUESTION or time_left_ms(now_ms) > 0:
		return false
	pause(now_ms)
	for index in range(question_index, questions.size()):
		missed.append(questions[index])
	expired = true
	phase = Phase.FINISHED
	return true

func answer(option: int, now_ms: int) -> void:
	if phase != Phase.QUESTION or _deadline_ms == 0 or check_timeout(now_ms):
		return
	var question := current_question()
	if option < 0 or option >= question.options.size():
		return
	pause(now_ms)
	selected_answer = option
	if option == question.correct:
		score += POINTS_PER_ANSWER
	else:
		missed.append(question)
	phase = Phase.REVIEW

func advance(now_ms: int) -> void:
	if phase != Phase.REVIEW:
		return
	if question_index + 1 == questions.size():
		phase = Phase.FINISHED
		return
	question_index += 1
	selected_answer = -1
	phase = Phase.QUESTION
	resume(now_ms)

func _make_question(target: Dictionary, kind: String) -> Dictionary:
	var correct: String = target[kind]
	var distractors: Array[String] = []
	if kind == "family":
		distractors.assign(FAMILIES)
		distractors.erase(correct)
	else:
		for candidate in Validator.TARGETS:
			var option: String = candidate[kind]
			if option != correct and not distractors.has(option):
				distractors.append(option)
	distractors.shuffle()
	var options: Array[String] = [correct, distractors[0], distractors[1]]
	options.shuffle()
	var subject: String = target.structure if target.carbon > 1 else target.formula
	return {
		"kind": kind,
		"subject": target.name if kind == "formula" else subject,
		"target": target,
		"options": options,
		"correct": options.find(correct),
	}
