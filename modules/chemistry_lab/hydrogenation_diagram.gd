extends Control

signal bond_selected(index: int)

const Hydrogenation = preload("res://modules/chemistry_lab/hydrogenation.gd")
const LabTheme = preload("res://scripts/ui/lab_theme.gd")

var sample := 0
var selected := -1
var product: Array = []
var large_text := false
var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()
var palette: Dictionary = LabTheme.PALETTES.science_lab

func _ready() -> void:
	custom_minimum_size.y = 168
	mouse_filter = Control.MOUSE_FILTER_PASS
	resized.connect(queue_redraw)

func _gui_input(event: InputEvent) -> void:
	if not product.is_empty() or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var points := _points()
	var bonds: Array = Hydrogenation.MOLECULES[sample].bonds
	var distance := 21.0
	var closest := -1
	for index in bonds.size():
		var bond: Vector3i = bonds[index]
		var point := Geometry2D.get_closest_point_to_segment(event.position, points[bond.x], points[bond.y])
		var candidate: float = point.distance_to(event.position)
		if candidate < distance:
			closest = index
			distance = candidate
	if closest >= 0:
		bond_selected.emit(closest)
		accept_event()

func _points() -> PackedVector2Array:
	var layout := [Vector2(0.12, 0.54), Vector2(0.37, 0.65), Vector2(0.63, 0.41), Vector2(0.88, 0.54)]
	if sample == 2:
		layout = [Vector2(0.14, 0.58), Vector2(0.48, 0.53), Vector2(0.82, 0.28), Vector2(0.82, 0.76)]
	elif sample == 3:
		layout = [Vector2(0.28, 0.27), Vector2(0.72, 0.27), Vector2(0.72, 0.73), Vector2(0.28, 0.73)]
	var result := PackedVector2Array()
	for point: Vector2 in layout:
		result.append(size * point)
	return result

func _draw() -> void:
	if size.x < 2 or size.y < 2:
		return
	var highlight: Color = palette.highlight
	var primary: Color = palette.primary
	var ink: Color = palette.get("ink", LabTheme.INK)
	var background := Rect2(Vector2.ZERO, size)
	draw_style_box(LabTheme.panel(palette.board, palette.border, 16), background)
	var motif: String = palette.get("motif", "")
	if motif == "grid" or motif == "paper":
		for y in range(18, int(size.y), 18):
			draw_line(Vector2(10, y), Vector2(size.x - 10, y), Color(highlight, 0.13), 1)
	if motif == "grid":
		for x in range(18, int(size.x), 18):
			draw_line(Vector2(x, 10), Vector2(x, size.y - 10), Color(highlight, 0.13), 1)
	var points := _points()
	var original: Array = Hydrogenation.MOLECULES[sample].bonds
	var showing_product := not product.is_empty()
	var converted := showing_product and progress >= 0.96
	var bonds := product if converted else original
	for index in bonds.size():
		var bond: Vector3i = bonds[index]
		var a := points[bond.x]
		var b := points[bond.y]
		var line_color := primary if index == selected else highlight
		if index == selected:
			var intensity := 0.15
			if motif == "hex" and showing_product:
				intensity += sin(progress * PI) * 0.60
			draw_line(a, b, Color(primary, intensity), 16, true)
		if bond.z == 2:
			var offset := (b - a).normalized().orthogonal() * 4.0
			draw_line(a - offset, b - offset, line_color, 2.6, true)
			draw_line(a + offset, b + offset, line_color, 2.6, true)
		else:
			draw_line(a, b, line_color, 3.0, true)
	var counts := Hydrogenation.hydrogen_counts(bonds)
	for index in points.size():
		draw_circle(points[index], 22, palette.surface, true, -1, true)
		draw_circle(points[index], 22, Color(highlight, 0.56), false, 1.2, true)
		_draw_centered(points[index], ["C", "CH", "CH₂", "CH₃", "CH₄"][counts[index]], ink)
	if showing_product and progress < 0.96:
		var bond: Vector3i = original[selected]
		for index in 2:
			var endpoint := points[bond.x if index == 0 else bond.y]
			var start := Vector2(endpoint.x, 16.0 if index == 0 else size.y - 16.0)
			var point := start.lerp(endpoint, smoothstep(0.0, 0.96, progress))
			draw_circle(point, 11.5, primary, true, -1, true)
			_draw_centered(point, "H", palette.board if not palette.get("light", false) else Color.WHITE)
	elif converted and motif == "paper":
		var bond: Vector3i = original[selected]
		for index in [bond.x, bond.y]:
			var point := points[index] - Vector2(0, 32)
			_draw_centered(point, "+H", primary)

func _draw_centered(point: Vector2, value: String, color: Color) -> void:
	var font := get_theme_default_font()
	var font_size := 17 if large_text else 14
	var span := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, point + Vector2(-span.x * 0.5, font.get_ascent(font_size) - span.y * 0.5), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
