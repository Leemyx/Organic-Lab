extends "res://scripts/ui/activity_page.gd"

signal back_requested
signal answer_checked(correct: bool)

const Hydrogenation = preload("res://modules/chemistry_lab/hydrogenation.gd")
const Diagram = preload("res://modules/chemistry_lab/hydrogenation_diagram.gd")

var picker: OptionButton
var diagram: Diagram
var bond_picker: OptionButton
var prediction_picker: OptionButton
var verify_button: Button
var retry_button: Button
var outcome: Label
var balance: Label
var instructions: Label
var selected := -1
var done := false
var motion := true
var reaction: Tween

func _ready() -> void:
	add_theme_constant_override("separation", 9)
	_back_button(back_requested.emit)
	_label(self, "Hidrogenarea alchenelor", 28)
	_label(self, "Simulare schematică · adiția H₂ în prezența unui catalizator metalic", 15, LabTheme.MUTED)
	picker = _picker()
	picker.item_selected.connect(open_sample)
	diagram = Diagram.new()
	diagram.bond_selected.connect(_select_bond)
	add_child(diagram)
	instructions = _label(self, "Atinge o legătură din diagramă sau alege-o din listă.", 14, LabTheme.MUTED)
	bond_picker = _picker()
	bond_picker.item_selected.connect(func(index: int): _select_bond(index - 1))
	prediction_picker = _picker()
	prediction_picker.item_selected.connect(func(_index: int): _update_verify())
	verify_button = _button(self, "Verifică și simulează", _verify, true)
	var status := _panel(self)
	outcome = _label(status, "", 16, LabTheme.CYAN)
	balance = _label(status, "", 15)
	retry_button = _button(self, "Resetează", func(): open_sample(picker.selected))
	refresh_language()
	open_sample(0)

func _picker() -> OptionButton:
	var control := OptionButton.new()
	control.custom_minimum_size.y = 48
	control.fit_to_longest_item = false
	_fonts[control] = 15
	add_child(control)
	return control

func open_sample(index: int) -> void:
	if index < 0 or index >= Hydrogenation.MOLECULES.size():
		return
	_stop_reaction()
	picker.select(index)
	diagram.sample = index
	diagram.selected = -1
	diagram.product = []
	diagram.progress = 0
	selected = -1
	done = false
	prediction_picker.select(0)
	_render_choices()
	_update_verify()
	outcome.text = "Alege legătura și prezice produsul."
	balance.text = "C₄H₈ · ciclu" if index == 3 else "C₄H₈ + H₂ → ?"

func refresh_language() -> void:
	var sample_index := maxi(0, picker.selected)
	var prediction := maxi(0, prediction_picker.selected)
	picker.clear()
	for molecule in Hydrogenation.MOLECULES:
		picker.add_item(Words.say(molecule.name))
	picker.select(sample_index)
	prediction_picker.clear()
	for option in ["Alege produsul", "Butan", "2-metilpropan", "Nu are loc adiția la C=C"]:
		prediction_picker.add_item(Words.say(option))
	prediction_picker.select(prediction)
	_render_choices()

func apply_palette(palette: Dictionary) -> void:
	diagram.palette = palette
	diagram.queue_redraw()

func apply_text_size(enabled: bool) -> void:
	super.apply_text_size(enabled)
	diagram.large_text = enabled
	diagram.queue_redraw()

func set_motion(enabled: bool) -> void:
	motion = enabled
	if not enabled and done:
		_stop_reaction()
		diagram.progress = 1.0

func _render_choices() -> void:
	bond_picker.clear()
	bond_picker.add_item(Words.say("Alege legătura"))
	var bonds: Array = Hydrogenation.MOLECULES[picker.selected].bonds
	for bond: Vector3i in bonds:
		bond_picker.add_item("C%d %s C%d" % [bond.x + 1, "=" if bond.z == 2 else "–", bond.y + 1])
	bond_picker.select(selected + 1)

func _select_bond(index: int) -> void:
	if done:
		return
	selected = index
	bond_picker.select(index + 1)
	diagram.selected = index
	diagram.queue_redraw()
	_update_verify()

func _update_verify() -> void:
	instructions.visible = not done
	bond_picker.visible = not done
	prediction_picker.visible = not done
	verify_button.visible = not done
	verify_button.disabled = done or prediction_picker.selected <= 0

func _verify() -> void:
	if verify_button.disabled:
		return
	var sample_data: Dictionary = Hydrogenation.MOLECULES[picker.selected]
	var prediction := prediction_picker.selected
	if sample_data.product.is_empty():
		if prediction == 3:
			done = true
			outcome.text = "Ciclobutanul are un inel cu legături simple. Adiția la C=C nu se aplică."
			balance.text = "C₄H₈"
			_update_verify()
			answer_checked.emit(true)
		else:
			_retry("Caută întâi o legătură dublă în structură.")
		return
	var product := Hydrogenation.product_bonds(sample_data.bonds, selected)
	if product.is_empty():
		_retry("Alege legătura dublă dintre cei doi atomi de carbon.")
		return
	var expected := 1 if sample_data.product == "Butan" else 2
	if prediction != expected:
		_retry("Urmărește ramificațiile. Adiția schimbă ordinul legăturii și adaugă H, păstrând scheletul de carbon.")
		return
	done = true
	diagram.product = product
	outcome.text = Words.say("Produs · %s") % Words.say(sample_data.product)
	balance.text = Words.say("C₄H₈ + H₂ → C₄H₁₀\nBilanț · C 4 → 4 · H 8 + 2 → 10")
	_update_verify()
	if motion:
		reaction = create_tween()
		reaction.tween_property(diagram, "progress", 1.0, 0.9)
	else:
		diagram.progress = 1.0
	answer_checked.emit(true)

func _retry(message: String) -> void:
	outcome.text = message
	answer_checked.emit(false)
	_reveal(outcome)

func _stop_reaction() -> void:
	if reaction and reaction.is_running():
		reaction.kill()
