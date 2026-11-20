extends Control
## Mouse input also receives Godot's emulated single-touch pointer.
signal feedback(message: String)
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Art = preload("res://scripts/ui/molecule_art.gd")
var graph: RefCounted
var tool := "C"
var selected := -1
var dragging := -1
var drag_point := Vector2.ZERO
var press_point := Vector2.ZERO
var drag_origin := Vector2.ZERO
var dragged := false
var large_text := false
var board_style := LabTheme.panel(Color("18142a"), Color("453861"), 24)
var carbon_texture: GradientTexture2D
var hydrogen_texture: GradientTexture2D
const RADIUS := 23.0

func _ready() -> void:
	custom_minimum_size.y = 280
	mouse_filter = Control.MOUSE_FILTER_STOP
	carbon_texture = Art.radial([Color("8f78c8"), Color("493867"), Color("261f3e")], Vector2(0.25, 0.25))
	hydrogen_texture = Art.radial([Color("609a8e"), Color("315d59"), Color("1a303a")], Vector2(0.25, 0.25))
	resized.connect(queue_redraw)
	graph.changed.connect(_on_changed)
	visibility_changed.connect(_cancel_hidden_drag)

func _cancel_hidden_drag() -> void:
	if not is_visible_in_tree():
		dragging = -1

func _on_changed() -> void:
	if not graph.atoms.has(selected):
		selected = -1
	if not graph.atoms.has(dragging):
		dragging = -1
	queue_redraw()

func set_tool(value: String) -> void:
	if not (tool in ["C", "H"] and value in ["C", "H"]):
		selected = -1
	tool = value
	dragging = -1
	queue_redraw()

func atom_position(id: int) -> Vector2:
	if id == dragging:
		return drag_point
	return Vector2(30, 30) + graph.atoms[id].position * (size - Vector2(60, 60))

func normalized(point: Vector2) -> Vector2:
	return ((point - Vector2(30, 30)) / (size - Vector2(60, 60))).clamp(Vector2.ZERO, Vector2.ONE)

func hit_atom(point: Vector2) -> int:
	for id: int in graph.atoms:
		if point.distance_to(atom_position(id)) <= RADIUS + 5:
			return id
	return -1

func has_space(point: Vector2, except: int = -1) -> bool:
	for id: int in graph.atoms:
		if id != except and point.distance_to(atom_position(id)) < 58:
			return false
	return true

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.pressed:
			_press(event.position)
		elif dragging >= 0:
			var id := dragging
			var target := drag_point
			dragging = -1
			if not dragged and tool in ["C", "H"]:
				_select_anchor(id)
			elif dragged and has_space(target, id):
				graph.move_atom(id, normalized(target))
			elif dragged:
				feedback.emit("Păstrează spațiu între atomi.")
			queue_redraw()
	elif event is InputEventMouseMotion and dragging >= 0:
		accept_event()
		if dragged or event.position.distance_to(press_point) > 8:
			dragged = true
			var target: Vector2 = drag_origin + event.position - press_point
			drag_point = target.clamp(Vector2(30, 30), size - Vector2(30, 30))
			queue_redraw()

func _start_drag(id: int, point: Vector2) -> void:
	press_point = point
	drag_point = atom_position(id)
	drag_origin = drag_point
	dragging = id
	dragged = false

func _select_anchor(id: int) -> void:
	selected = -1 if selected == id else id
	if selected == -1:
		feedback.emit("Atinge planșa pentru a adăuga un atom liber.")
		return
	var element: String = graph.atoms[id].element
	var open_slots: int = graph.VALENCE[element] - graph.used_valence(id)
	if open_slots == 0:
		feedback.emit("%s are valența completă. Atinge-l din nou pentru deselectare." % element)
	else:
		feedback.emit("%s selectat · %d locuri libere. Alege C sau H și atinge un loc liber." % [element, open_slots])

func _hit_bond(point: Vector2) -> int:
	var closest := -1
	var distance := 16.0
	for index in graph.bonds.size():
		var bond: Dictionary = graph.bonds[index]
		var nearest := Geometry2D.get_closest_point_to_segment(point, atom_position(bond.a), atom_position(bond.b))
		var candidate := nearest.distance_to(point)
		if candidate < distance:
			closest = index
			distance = candidate
	return closest

func _press(point: Vector2) -> void:
	var hit := hit_atom(point)
	if tool in ["C", "H"]:
		if hit >= 0:
			_start_drag(hit, point)
			return
		var target := point.clamp(Vector2(30, 30), size - Vector2(30, 30))
		if has_space(target):
			graph.add_atom(tool, normalized(target), selected)
			feedback.emit(graph.last_message)
		else:
			feedback.emit("Atinge un spațiu liber pentru a adăuga un atom.")
	elif tool == "move":
		if hit >= 0:
			_start_drag(hit, point)
	elif tool == "erase":
		if hit >= 0:
			graph.remove_atom(hit)
		else:
			graph.remove_bond(_hit_bond(point))
	else:
		if hit < 0:
			selected = -1
			var index := _hit_bond(point)
			if index >= 0:
				var bond: Dictionary = graph.bonds[index]
				graph.set_bond(bond.a, bond.b, int(tool))
				feedback.emit(graph.last_message)
		elif selected < 0:
			selected = hit
			feedback.emit("Acum atinge al doilea atom.")
		elif selected == hit:
			selected = -1
		else:
			graph.set_bond(selected, hit, int(tool))
			feedback.emit(graph.last_message)
			selected = -1
	queue_redraw()

func _draw() -> void:
	draw_style_box(board_style, Rect2(Vector2.ZERO, size))
	for x in range(20, int(size.x) - 14, 22):
		for y in range(20, int(size.y) - 14, 22):
			draw_circle(Vector2(x, y), 1, Color("39304d"))
	if graph == null:
		return
	var font := ThemeDB.fallback_font
	if graph.atoms.is_empty():
		var center := size * 0.5 - Vector2(0, 14)
		draw_circle(center, 33, Color("271f3d"))
		draw_arc(center, 33, 0, TAU, 48, Color("746194"), 1.4, true)
		draw_line(center - Vector2(9, 0), center + Vector2(9, 0), LabTheme.VIOLET, 2.0, true)
		draw_line(center - Vector2(0, 9), center + Vector2(0, 9), LabTheme.VIOLET, 2.0, true)
		var caption := "Atinge pentru primul atom"
		var font_size := 17 if large_text else 14
		var caption_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, center + Vector2(-caption_width * 0.5, 58), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, LabTheme.MUTED)
	for bond in graph.bonds:
		var start := atom_position(bond.a)
		var end := atom_position(bond.b)
		var normal := (end - start).normalized().orthogonal()
		for line in int(bond.order):
			var offset: Vector2 = normal * (line - (bond.order - 1) / 2.0) * 8
			draw_line(start + offset, end + offset, Color("504067"), 6, true)
			draw_line(start + offset, end + offset, LabTheme.VIOLET, 2.5, true)
	for id: int in graph.atoms:
		var point := atom_position(id)
		var element: String = graph.atoms[id].element
		var is_carbon := element == "C"
		var color := LabTheme.VIOLET if is_carbon else LabTheme.CYAN
		var used: int = graph.used_valence(id)
		var capacity: int = graph.VALENCE[element]
		if selected == id or dragging == id:
			draw_circle(point, RADIUS + 5, Color(color, 0.19), true, -1, true)
			draw_arc(point, RADIUS + 5, 0, TAU, 48, color, 2, true)
		Art.sphere(self, carbon_texture if is_carbon else hydrogen_texture, point, RADIUS)
		draw_arc(point, RADIUS, 0, TAU, 48, Color(color, 0.48), 1, true)
		draw_string(font, point + Vector2(-8, 3), element, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color.WHITE)
		for slot in capacity:
			var fill := color if slot < used else Color(color, 0.22)
			draw_circle(point + Vector2((slot - (capacity - 1) * 0.5) * 6, 12), 2.15, fill, true, -1, true)
