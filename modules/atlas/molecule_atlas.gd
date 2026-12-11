extends "res://scripts/ui/activity_page.gd"

signal back_requested
signal workshop_requested(id: String)

const Validator = preload("res://modules/molecule_builder/molecule_validator.gd")
const AtlasDiagram = preload("res://modules/atlas/atlas_diagram.gd")

const NOTES := {
	"methane": "Metanul are patru legături C–H simple și geometrie tetraedrică. Unghiul H–C–H este de aproximativ 109,5°.",
	"ethene": "Legătura dublă C=C unește doi atomi de carbon. Cei șase atomi ai etenei sunt coplanari.",
	"ethyne": "Etina este liniară. Legătura C≡C are ordinul trei.",
	"but_1_ene": "Dubla leagă atomii C1 și C2. Compară poziția ei cu cea din but-2-enă.",
	"but_2_ene": "Dubla leagă atomii C2 și C3. But-2-ena are două configurații geometrice, cis și trans.",
	"methylpropene": "Carbonul central este legat dublu de CH₂ și prin două legături simple de grupările CH₃.",
	"cyclobutane": "Patru grupări CH₂ formează un ciclu cu legături simple. Ciclobutanul și butenele au aceeași formulă moleculară.",
}
const FILTERS := [
	{"label": "Toate moleculele"},
	{"label": "Formula C₄H₈", "formula": "C₄H₈"},
	{"label": "Alcani", "family": "alcan"},
	{"label": "Alchene", "family": "alchenă"},
	{"label": "Alchine", "family": "alchină"},
	{"label": "Cicloalcani", "family": "cicloalcan"},
]

var filter_picker: OptionButton
var molecule_picker: OptionButton
var diagram: AtlasDiagram
var workshop_button: Button
var selected_id := ""

var _shown: Array[Dictionary] = []
var _previous: Button
var _next: Button
var _classification: Label
var _bond_caption: Label
var _note: Label

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	add_child(header)
	_back_button(back_requested.emit).reparent(header, false)
	var title := _label(header, "Atlas molecular", 28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	filter_picker = _picker(self, "Filtrează moleculele")
	filter_picker.item_selected.connect(_filter_changed)

	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 8)
	add_child(navigation)
	_previous = _arrow(navigation, "‹", "Compusul anterior", -1)
	molecule_picker = _picker(navigation, "Alege molecula")
	molecule_picker.item_selected.connect(_select_molecule)
	_next = _arrow(navigation, "›", "Următorul compus", 1)

	var card := _panel(self)
	_classification = _label(card, "", 20, LabTheme.CYAN)
	diagram = AtlasDiagram.new()
	diagram.bond_selected.connect(func(_order: int): _update_bond_caption())
	card.add_child(diagram)
	_bond_caption = _label(card, "", 14, LabTheme.MUTED)
	_note = _label(card, "", 16)
	workshop_button = _button(self, "Deschide în atelier", func(): workshop_requested.emit(selected_id), true)
	refresh_language()

func apply_palette(palette: Dictionary) -> void:
	diagram.apply_palette(palette)

func apply_text_size(enabled: bool) -> void:
	super.apply_text_size(enabled)
	diagram.large_text = enabled
	diagram.queue_redraw()

func refresh_language() -> void:
	var filter_index := maxi(0, filter_picker.selected)
	filter_picker.clear()
	for filter in FILTERS:
		filter_picker.add_item(Words.say(filter.label))
	filter_picker.select(filter_index)
	_refresh_results()

func _picker(parent: Control, description: String) -> OptionButton:
	var control := OptionButton.new()
	control.custom_minimum_size.y = 48
	control.fit_to_longest_item = false
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.tooltip_text = description
	control.accessibility_name = description
	_fonts[control] = 15
	parent.add_child(control)
	return control

func _arrow(parent: Control, text: String, description: String, direction: int) -> Button:
	var button := _button(parent, text, _adjacent.bind(direction))
	button.theme_type_variation = &"CompactButton"
	button.custom_minimum_size.x = 48
	button.autowrap_mode = TextServer.AUTOWRAP_OFF
	button.tooltip_text = description
	button.accessibility_name = description
	_fonts[button] = 22
	return button

func _filter_changed(_index: int) -> void:
	_refresh_results()

func _refresh_results() -> void:
	var filter: Dictionary = FILTERS[filter_picker.selected]
	var active_index := 0
	_shown.clear()
	molecule_picker.clear()
	for target in Validator.TARGETS:
		if not NOTES.has(target.id):
			continue
		if target.family != filter.get("family", target.family) or target.formula != filter.get("formula", target.formula):
			continue
		if selected_id == target.id:
			active_index = _shown.size()
		_shown.append(target)
		molecule_picker.add_item(Words.say(target.name))
	_select_molecule(active_index)

func _adjacent(direction: int) -> void:
	_select_molecule(molecule_picker.selected + direction)

func _select_molecule(index: int) -> void:
	if index < 0 or index >= _shown.size():
		return
	molecule_picker.select(index)
	_previous.disabled = index == 0
	_next.disabled = index == _shown.size() - 1
	var target := _shown[index]
	var preserve_bond: bool = selected_id == target.id
	selected_id = target.id
	_classification.text = "%s  ·  %s" % [target.formula, Words.say(target.family).capitalize()]
	_note.text = NOTES[selected_id]
	if not preserve_bond:
		diagram.show_molecule(target)
	_update_bond_caption()

func _update_bond_caption() -> void:
	if diagram.selected_order == 0:
		_bond_caption.text = "Schemă · atinge o legătură"
	else:
		_bond_caption.text = Words.say("Legătură selectată · ordin %d") % diagram.selected_order
