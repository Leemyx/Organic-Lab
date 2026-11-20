extends Control
## Mouse input also receives Godot's emulated single-touch pointer.
signal feedback(message: String)
var graph: RefCounted
var tool := "C"
var selected := -1
var dragging := -1
var drag_point := Vector2.ZERO
const RADIUS := 23.0

func _ready() -> void:
	custom_minimum_size = Vector2(0, 320)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	graph.changed.connect(_on_changed)

func _on_changed() -> void:
	if not graph.atoms.has(selected):
		selected = -1
	queue_redraw()

func set_tool(value: String) -> void:
	tool = value
	selected = -1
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
			if has_space(target, id):
				graph.move_atom(id, normalized(target))
			else:
				feedback.emit("Păstrează spațiu între atomi.")
			queue_redraw()
	elif event is InputEventMouseMotion and dragging >= 0:
		accept_event()
		drag_point = event.position.clamp(Vector2(30, 30), size - Vector2(30, 30))
		queue_redraw()

func _press(point: Vector2) -> void:
	var hit := hit_atom(point)
	if tool in ["C", "H"]:
		var target := point.clamp(Vector2(30, 30), size - Vector2(30, 30))
		if has_space(target):
			graph.add_atom(tool, normalized(target))
			feedback.emit(graph.last_message)
		else:
			feedback.emit("Atinge un spațiu liber pentru a adăuga un atom.")
	elif tool == "move":
		if hit >= 0:
			drag_point = atom_position(hit)
			dragging = hit
	elif tool == "erase":
		if hit >= 0:
			graph.remove_atom(hit)
		else:
			for index in graph.bonds.size():
				var bond: Dictionary = graph.bonds[index]
				var nearest := Geometry2D.get_closest_point_to_segment(point, atom_position(bond.a), atom_position(bond.b))
				if nearest.distance_to(point) < 16:
					graph.remove_bond(index)
					break
	else:
		if hit < 0:
			selected = -1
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
	draw_style_box(preload("res://scripts/ui/lab_theme.gd").panel(Color("0a1427"), Color("354a70"), 18), Rect2(Vector2.ZERO, size))
	for x in range(18, int(size.x), 24):
		for y in range(18, int(size.y), 24):
			draw_circle(Vector2(x, y), 1, Color("20314c"))
	if graph == null:
		return
	for bond in graph.bonds:
		var start := atom_position(bond.a)
		var end := atom_position(bond.b)
		var normal := (end - start).normalized().orthogonal()
		for line in int(bond.order):
			var offset: Vector2 = normal * (line - (bond.order - 1) / 2.0) * 8
			draw_line(start + offset, end + offset, Color("9aaee0"), 3, true)
	var font := ThemeDB.fallback_font
	for id: int in graph.atoms:
		var point := atom_position(id)
		var element: String = graph.atoms[id].element
		var color := Color("52e2db") if element == "C" else Color("bbacff")
		draw_circle(point, RADIUS, Color("172b43"))
		draw_arc(point, RADIUS, 0, TAU, 48, color, 2, true)
		if selected == id:
			draw_arc(point, RADIUS + 5, 0, TAU, 48, Color.WHITE, 2, true)
		draw_string(font, point + Vector2(-8, 3), element, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, color)
		draw_string(font, point + Vector2(-10, 17), "%d/%d" % [graph.used_valence(id), graph.VALENCE[element]], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
