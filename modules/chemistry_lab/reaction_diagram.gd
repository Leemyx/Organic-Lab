extends Control
## Each array position represents the same atom before and after the reaction.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const ATOMS: Array[String] = ["C", "H", "H", "H", "H", "O", "O", "O", "O"]
const ATOM_COLORS := {"C": Color("4e475c"), "H": Color("efeafa"), "O": Color("fa8a93")}
const DIAGRAM_SIZE := Vector2(300, 126)
const REACTANTS: Array[Vector2] = [
	Vector2(58, 63), Vector2(58, 28), Vector2(24, 63), Vector2(58, 98), Vector2(92, 63),
	Vector2(143, 63), Vector2(182, 63), Vector2(229, 63), Vector2(268, 63),
]
const PRODUCTS: Array[Vector2] = [
	Vector2(56, 63), Vector2(132, 81), Vector2(169, 81), Vector2(222, 81), Vector2(259, 81),
	Vector2(21, 63), Vector2(150, 51), Vector2(91, 63), Vector2(240, 51),
]
const REACTANT_BONDS: Array[Vector3i] = [
	Vector3i(0, 1, 1), Vector3i(0, 2, 1), Vector3i(0, 3, 1), Vector3i(0, 4, 1),
	Vector3i(5, 6, 2), Vector3i(7, 8, 2),
]
const PRODUCT_BONDS: Array[Vector3i] = [
	Vector3i(0, 5, 2), Vector3i(0, 7, 2),
	Vector3i(6, 1, 1), Vector3i(6, 2, 1), Vector3i(8, 3, 1), Vector3i(8, 4, 1),
]

var board_style := LabTheme.panel(Color("18142a"), Color("493964"), 14)
var bond_color := Color("c6b4ff")
var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 138
	resized.connect(queue_redraw)

func apply_palette(palette: Dictionary) -> void:
	board_style = LabTheme.panel(palette.board, palette.border, 14)
	bond_color = palette.highlight
	queue_redraw()

func _draw() -> void:
	draw_style_box(board_style, Rect2(Vector2.ZERO, size))
	var scale_factor := minf((size.x - 16.0) / DIAGRAM_SIZE.x, (size.y - 12.0) / DIAGRAM_SIZE.y)
	if scale_factor <= 0.0:
		return
	draw_set_transform((size - DIAGRAM_SIZE * scale_factor) * 0.5, 0.0, Vector2.ONE * scale_factor)
	var positions: Array[Vector2] = []
	for index in ATOMS.size():
		positions.append(REACTANTS[index].lerp(PRODUCTS[index], smoothstep(0.13, 0.87, progress)))
	_draw_bonds(REACTANT_BONDS, positions, 1.0 - smoothstep(0.0, 0.24, progress))
	_draw_bonds(PRODUCT_BONDS, positions, smoothstep(0.76, 1.0, progress))
	var font := get_theme_default_font()
	for index in ATOMS.size():
		var symbol := ATOMS[index]
		var center := positions[index]
		var radius := 11.0 if symbol == "H" else 13.0
		var ink := Color("ffffff") if symbol == "C" else Color("251c2a")
		draw_circle(center, radius, ATOM_COLORS[symbol], true, -1.0, true)
		draw_arc(center, radius, 0.0, TAU, 40, bond_color, 1.0, true)
		draw_string(font, center + Vector2(-radius, 5), symbol, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, 15, ink)

func _draw_bonds(bonds: Array[Vector3i], positions: Array[Vector2], opacity: float) -> void:
	if opacity <= 0:
		return
	var tint := Color(bond_color, opacity)
	for bond in bonds:
		var from := positions[bond.x]
		var to := positions[bond.y]
		var offset := (to - from).normalized().orthogonal() * 3.0 if bond.z == 2 else Vector2.ZERO
		draw_line(from - offset, to - offset, tint, 2.5, true)
		if bond.z == 2:
			draw_line(from + offset, to + offset, tint, 2.5, true)
