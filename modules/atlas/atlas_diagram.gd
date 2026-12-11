extends Control
## Clickable bond diagrams. Positions describe a schematic rather than bond lengths.

signal bond_selected(order: int)

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Hydrogenation = preload("res://modules/chemistry_lab/hydrogenation.gd")

const STRUCTURES := {
	"methane": {
		"points": [Vector2(.50, .49), Vector2(.25, .26), Vector2(.76, .26), Vector2(.33, .77), Vector2(.65, .77)],
		"groups": ["C", "H", "H", "H", "H"],
		"bonds": [Vector3i(0, 1, 1), Vector3i(0, 2, 1), Vector3i(0, 3, 1), Vector3i(0, 4, 1)],
	},
	"ethene": {
		"points": [Vector2(.34, .50), Vector2(.66, .50), Vector2(.16, .23), Vector2(.16, .77), Vector2(.84, .23), Vector2(.84, .77)],
		"groups": ["C", "C", "H", "H", "H", "H"],
		"bonds": [Vector3i(0, 1, 2), Vector3i(0, 2, 1), Vector3i(0, 3, 1), Vector3i(1, 4, 1), Vector3i(1, 5, 1)],
	},
	"ethyne": {
		"points": [Vector2(.33, .50), Vector2(.67, .50), Vector2(.10, .50), Vector2(.90, .50)],
		"groups": ["C", "C", "H", "H"],
		"bonds": [Vector3i(0, 1, 3), Vector3i(0, 2, 1), Vector3i(1, 3, 1)],
	},
}
const CHAIN_POINTS := [Vector2(.11, .50), Vector2(.37, .50), Vector2(.63, .50), Vector2(.89, .50)]
const BRANCH_POINTS := [Vector2(.17, .50), Vector2(.48, .50), Vector2(.76, .22), Vector2(.76, .78)]
const RING_POINTS := [Vector2(.29, .24), Vector2(.71, .24), Vector2(.71, .76), Vector2(.29, .76)]

var palette: Dictionary = LabTheme.PALETTES.science_lab
var large_text := false
var selected_order := 0

var _structure_id := ""
var _points: Array = []
var _groups: Array = []
var _bonds: Array = []
var _selected_bond := -1
var _board_style: StyleBoxFlat

func _ready() -> void:
	custom_minimum_size.y = 142
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true
	resized.connect(queue_redraw)
	apply_palette(palette)

func apply_palette(colors: Dictionary) -> void:
	palette = colors
	_board_style = LabTheme.panel(palette.board, palette.border, palette.get("radius", 14))
	queue_redraw()

func show_molecule(target: Dictionary) -> void:
	_structure_id = target.id
	_selected_bond = -1
	selected_order = 0
	if target.has("sample"):
		_bonds = Hydrogenation.MOLECULES[target.sample].bonds
		match _structure_id:
			"cyclobutane": _points = RING_POINTS
			"methylpropene": _points = BRANCH_POINTS
			_: _points = CHAIN_POINTS
		var group_labels := ["C", "CH", "CH₂", "CH₃", "CH₄"]
		_groups = []
		for count in Hydrogenation.hydrogen_counts(_bonds):
			_groups.append(group_labels[count])
	else:
		var structure: Dictionary = STRUCTURES[target.id]
		_points = structure.points
		_groups = structure.groups
		_bonds = structure.bonds
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	var click := (event as InputEventMouseButton).position
	var nearest := -1
	var distance := 17.0
	for index in _bonds.size():
		var bond: Vector3i = _bonds[index]
		var start: Vector2 = _points[bond.x] * size
		var end: Vector2 = _points[bond.y] * size
		var closest := Geometry2D.get_closest_point_to_segment(click, start.lerp(end, .30), start.lerp(end, .70))
		var gap := click.distance_to(closest)
		if gap < distance:
			nearest = index
			distance = gap
	if nearest >= 0:
		_selected_bond = nearest
		selected_order = _bonds[nearest].z
		bond_selected.emit(selected_order)
		queue_redraw()
		accept_event()

func _draw() -> void:
	if size.x <= 0 or size.y <= 0 or _board_style == null:
		return
	draw_style_box(_board_style, Rect2(Vector2.ZERO, size))
	var tint: Color = palette.border
	for x in range(15, int(size.x) - 7, 18):
		for y in range(15, int(size.y) - 7, 18):
			draw_circle(Vector2(x, y), 0.85, Color(tint, .63))
	for index in _bonds.size():
		_draw_bond(index, _bonds[index])
	for index in _groups.size():
		_draw_group(_points[index] * size, _groups[index])

func _draw_bond(index: int, bond: Vector3i) -> void:
	var start: Vector2 = _points[bond.x] * size
	var end: Vector2 = _points[bond.y] * size
	var color: Color = palette.primary if _selected_bond == index else palette.highlight
	if _structure_id == "methane" and index == 2:
		var spread := (end - start).normalized().orthogonal() * 6.0
		draw_colored_polygon(PackedVector2Array([start, end + spread, end - spread]), color)
		return
	if _structure_id == "methane" and index == 3:
		draw_dashed_line(start, end, color, 2.2, 6.0)
		return
	var orthogonal := (end - start).normalized().orthogonal()
	for stroke in bond.z:
		var offset := orthogonal * ((stroke - (bond.z - 1) * .5) * 5.0)
		draw_line(start + offset, end + offset, color, 2.5, true)

func _draw_group(point: Vector2, group: String) -> void:
	var font := get_theme_default_font()
	var font_size := 18 if large_text else 16
	var bounds := font.get_string_size(group, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var radius := maxf(15.0, bounds.x * .5 + 6.0)
	var accent: Color = palette.highlight if group == "H" else palette.primary
	var ink: Color = palette.get("ink", LabTheme.INK)
	draw_circle(point, radius, palette.surface.lerp(accent, .12), true, -1.0, true)
	draw_circle(point, radius, accent, false, 1.1, true)
	var baseline := Vector2(-bounds.x * .5, (font.get_ascent(font_size) - font.get_descent(font_size)) * .5)
	draw_string(font, point + baseline, group, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
