extends Control
## Mouse input also receives Godot's emulated single-touch pointer.
signal feedback(message: String)
signal view_changed
signal selection_changed(id: int)
const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Art = preload("res://scripts/ui/molecule_art.gd")
const Words = preload("res://scripts/data/words.gd")
var graph: RefCounted
var tool := "C"
var selected := -1:
	set(value):
		if selected != value:
			selected = value
			selection_changed.emit(value)
var dragging := -1
var drag_point := Vector2.ZERO
var press_point := Vector2.ZERO
var drag_origin := Vector2.ZERO
var dragged := false
var large_text := false
var board_style := LabTheme.panel(Color("18142a"), Color("453861"), 24)
var grid_color := Color("453b60")
var bond_color := LabTheme.VIOLET
var board_caption := LabTheme.MUTED
var motion := true
var atom_tween: Tween
var known_atoms: Array = []
var animated_atom := -1
var atom_scale := 1.0
const ELEMENT_COLORS := {"C": Color("c6b4ff"), "H": Color("a9f8df"), "O": Color("ff9aaf"), "N": Color("91caff"), "Cl": Color("c8ea7e")}
var textures: Dictionary = {}
var ink := Node2D.new()
const RADIUS := 23.0
const MIN_ZOOM := 0.35
const MAX_ZOOM := 2.4
var zoom := 1.0
var center_world := Vector2(0.5, 0.5)
var pan_button := MOUSE_BUTTON_NONE
var pan_point := Vector2.ZERO

func _ready() -> void:
	add_to_group(&"touch_drag")
	custom_minimum_size.y = 280
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for element in ELEMENT_COLORS:
		var color: Color = ELEMENT_COLORS[element]
		textures[element] = Art.radial([color.darkened(0.3), color.darkened(0.65), color.darkened(0.83)], Vector2(0.25, 0.25))
	add_child(ink)
	ink.draw.connect(_draw_contents)
	known_atoms = graph.atoms.keys()
	resized.connect(queue_redraw)
	graph.changed.connect(_on_changed)
	visibility_changed.connect(_cancel_hidden_drag)

func _cancel_hidden_drag() -> void:
	if not is_visible_in_tree():
		dragging = -1
		pan_button = MOUSE_BUTTON_NONE
		_stop_atom_animation()

func bind_graph(next: RefCounted) -> void:
	graph.changed.disconnect(_on_changed)
	graph = next
	graph.changed.connect(_on_changed)
	known_atoms = graph.atoms.keys()
	_stop_atom_animation()
	selected = -1
	dragging = -1
	pan_button = MOUSE_BUTTON_NONE
	reset_view()

func _on_changed() -> void:
	if not graph.atoms.has(selected):
		selected = -1
	if not graph.atoms.has(dragging):
		dragging = -1
	if graph.atoms.size() > known_atoms.size() and motion and is_visible_in_tree():
		for id: int in graph.atoms:
			if id not in known_atoms:
				_animate_atom(id)
				break
	known_atoms = graph.atoms.keys()
	queue_redraw()

func apply_palette(palette: Dictionary) -> void:
	board_style = LabTheme.panel(palette.board, palette.border, 24)
	grid_color = palette.border
	bond_color = palette.highlight
	board_caption = palette.get("muted", LabTheme.MUTED)
	queue_redraw()

func set_motion(enabled: bool) -> void:
	motion = enabled
	if not motion:
		_stop_atom_animation()

func _stop_atom_animation() -> void:
	if atom_tween and atom_tween.is_running():
		atom_tween.kill()
	animated_atom = -1
	atom_scale = 1.0
	queue_redraw()

func _animate_atom(id: int) -> void:
	_stop_atom_animation()
	animated_atom = id
	atom_scale = 0.66
	atom_tween = create_tween()
	atom_tween.tween_method(_set_atom_scale, 0.66, 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _set_atom_scale(value: float) -> void:
	atom_scale = value
	ink.queue_redraw()

func set_tool(value: String) -> void:
	if not (graph.VALENCE.has(tool) and graph.VALENCE.has(value)):
		selected = -1
	tool = value
	dragging = -1
	pan_button = MOUSE_BUTTON_NONE
	queue_redraw()

func atom_position(id: int) -> Vector2:
	if id == dragging:
		return drag_point
	return world_to_local(graph.atoms[id].position)

func _scale() -> Vector2:
	return (size - Vector2(60, 60)).max(Vector2.ONE) * zoom

func world_to_local(point: Vector2) -> Vector2:
	return size * 0.5 + (point - center_world) * _scale()

func local_to_world(point: Vector2) -> Vector2:
	return center_world + (point - size * 0.5) / _scale()

func zoom_at(factor: float, point: Vector2) -> void:
	var anchor := local_to_world(point)
	zoom = clampf(zoom * factor, MIN_ZOOM, MAX_ZOOM)
	center_world = anchor - (point - size * 0.5) / _scale()
	_camera_changed()

func pan_by(delta: Vector2) -> void:
	center_world -= delta / _scale()
	_camera_changed()

func reset_view() -> void:
	set_view(Vector2(0.5, 0.5), 1.0)

func set_view(center: Vector2, ratio: float) -> void:
	center_world = center
	zoom = ratio
	_camera_changed()

func frame_atoms() -> void:
	if graph.atoms.is_empty():
		reset_view()
		return
	var positions: Array = graph.atoms.values()
	var min_point: Vector2 = positions[0].position
	var max_point := min_point
	for atom in positions:
		min_point = min_point.min(atom.position)
		max_point = max_point.max(atom.position)
	center_world = (min_point + max_point) * 0.5
	var extent := max_point - min_point
	zoom = clampf(1.0 / maxf(1.0, maxf(extent.x, extent.y)), MIN_ZOOM, MAX_ZOOM)
	_camera_changed()

func _camera_changed() -> void:
	queue_redraw()
	view_changed.emit()

func _radius() -> float:
	return RADIUS * zoom

func hit_atom(point: Vector2) -> int:
	var nearest := -1
	var distance := maxf(13, _radius() + 5 * zoom)
	for id: int in graph.atoms:
		var candidate := point.distance_to(atom_position(id))
		if candidate < distance:
			distance = candidate
			nearest = id
	return nearest

func has_space(point: Vector2, except: int = -1) -> bool:
	for id: int in graph.atoms:
		if id != except and point.distance_to(atom_position(id)) < 58 * zoom:
			return false
	return true

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.canceled:
		dragging = -1
		pan_button = MOUSE_BUTTON_NONE
		queue_redraw()
		return
	if event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			zoom_at(1.2 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2, event.position)
			accept_event()
			return
		if event.button_index == MOUSE_BUTTON_MIDDLE or (tool == "pan" and event.button_index == MOUSE_BUTTON_LEFT):
			pan_button = event.button_index if event.pressed else MOUSE_BUTTON_NONE
			pan_point = event.position
			accept_event()
			return
	if event is InputEventMouseMotion and pan_button != MOUSE_BUTTON_NONE:
		pan_by(event.position - pan_point)
		pan_point = event.position
		accept_event()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.pressed:
			_press(event.position)
		elif dragging >= 0:
			var id := dragging
			var target := drag_point
			dragging = -1
			if not dragged and graph.VALENCE.has(tool):
				_select_anchor(id)
			elif dragged and has_space(target, id):
				graph.move_atom(id, local_to_world(target))
			elif dragged:
				feedback.emit("Păstrează spațiu între atomi.")
			queue_redraw()
	elif event is InputEventMouseMotion and dragging >= 0:
		accept_event()
		if dragged or event.position.distance_to(press_point) > 8:
			dragged = true
			var target: Vector2 = drag_origin + event.position - press_point
			drag_point = target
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
		feedback.emit(Words.say("%s are valența completă. Atinge-l din nou pentru deselectare.") % element)
	else:
		feedback.emit(Words.say("%s selectat · %d locuri libere. Alege un element și atinge planșa.") % [element, open_slots])

func _hit_bond(point: Vector2) -> int:
	var closest := -1
	var distance := clampf(16.0 * zoom, 9, 21)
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
	if graph.VALENCE.has(tool):
		if hit >= 0:
			_start_drag(hit, point)
			return
		if has_space(point):
			graph.add_atom(tool, local_to_world(point), selected)
			feedback.emit(graph.last_message)
		else:
			feedback.emit("Atinge un spațiu liber pentru a adăuga un atom.")
	elif tool == "erase":
		if hit >= 0:
			graph.remove_atom(hit)
		else:
			graph.remove_bond(_hit_bond(point))
	elif tool in ["1", "2", "3"]:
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
	ink.queue_redraw()

func _draw_contents() -> void:
	var step := 28.0 * zoom
	if step < 17:
		step *= 2
	var origin := world_to_local(Vector2.ZERO)
	var grid_start := origin.posmod(step)
	var x := grid_start.x
	while x < size.x:
		var y := grid_start.y
		while y < size.y:
			ink.draw_circle(Vector2(x, y), 1, grid_color)
			y += step
		x += step
	if graph == null:
		return
	var font := ThemeDB.fallback_font
	if graph.atoms.is_empty():
		var center := size * 0.5 - Vector2(0, 14)
		ink.draw_circle(center, 33, Color(bond_color, 0.12))
		ink.draw_arc(center, 33, 0, TAU, 48, Color(bond_color, 0.55), 1.4, true)
		ink.draw_line(center - Vector2(9, 0), center + Vector2(9, 0), bond_color, 2.0, true)
		ink.draw_line(center - Vector2(0, 9), center + Vector2(0, 9), bond_color, 2.0, true)
		var caption := Words.say("Atinge pentru primul atom" if graph.VALENCE.has(tool) else "Alege un element pentru a începe")
		var font_size := 17 if large_text else 14
		var caption_width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		ink.draw_string(font, center + Vector2(-caption_width * 0.5, 58), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, board_caption)
	for bond in graph.bonds:
		var start := atom_position(bond.a)
		var end := atom_position(bond.b)
		var normal := (end - start).normalized().orthogonal()
		for line in int(bond.order):
			var offset: Vector2 = normal * (line - (bond.order - 1) / 2.0) * 8 * zoom
			ink.draw_line(start + offset, end + offset, Color(bond_color, 0.28), 6 * zoom, true)
			ink.draw_line(start + offset, end + offset, bond_color, 2.5 * zoom, true)
	for id: int in graph.atoms:
		var visual_scale := zoom * (atom_scale if id == animated_atom else 1.0)
		var radius := RADIUS * visual_scale
		var point := atom_position(id)
		if not Rect2(Vector2.ZERO, size).grow(radius + 7).has_point(point):
			continue
		var element: String = graph.atoms[id].element
		var color: Color = ELEMENT_COLORS[element]
		var used: int = graph.used_valence(id)
		var capacity: int = graph.VALENCE[element]
		if selected == id or dragging == id:
			ink.draw_circle(point, radius + 5, Color(color, 0.19), true, -1, true)
			ink.draw_arc(point, radius + 5, 0, TAU, 48, color, 2, true)
		Art.sphere(ink, textures[element], point, radius)
		ink.draw_arc(point, radius, 0, TAU, 48, Color(color, 0.48), 1, true)
		var font_size := maxi(9, roundi((23 if large_text else 21) * visual_scale))
		var width := font.get_string_size(element, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		ink.draw_string(font, point + Vector2(-width * 0.5, 3 * visual_scale), element, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
		for slot in capacity:
			var fill := color if slot < used else Color(color, 0.22)
			ink.draw_circle(point + Vector2((slot - (capacity - 1) * 0.5) * 6, 12) * visual_scale, maxf(1, 2.15 * visual_scale), fill, true, -1, true)

func owns_touch_drag(pos:Vector2,_diff:Vector2)->bool:
	return tool=="pan" or (graph.VALENCE.has(tool) and hit_atom(pos)>=0)
