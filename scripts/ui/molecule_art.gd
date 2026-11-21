extends Control
## Decorative ball-and-stick illustration of ethene, H₂C=CH₂.
var glow: GradientTexture2D
var carbon: GradientTexture2D
var hydrogen: GradientTexture2D
var orbit_color := Color("c6b4ff")
var motion := true
var phase := 0.0
var redraw_elapsed := 0.0
var orbit_paths: Array[PackedVector2Array] = []
static var sphere_outline := PackedVector2Array()
static var sphere_uv := PackedVector2Array()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 140
	apply_palette(preload("res://scripts/ui/lab_theme.gd").PALETTES.amethyst)
	resized.connect(_fit_art)
	visibility_changed.connect(_update_motion)
	_fit_art()
	_update_motion()

func apply_palette(palette: Dictionary) -> void:
	orbit_color = palette.highlight
	var accent: Color = palette.primary
	glow = radial([Color(orbit_color, 0.36), Color(orbit_color, 0.14), Color(orbit_color, 0.0)], Vector2(0.5, 0.5))
	carbon = radial([orbit_color.lightened(0.55), orbit_color.darkened(0.24), orbit_color.darkened(0.68)], Vector2(0.28, 0.22))
	hydrogen = radial([accent.lightened(0.55), accent.darkened(0.21), accent.darkened(0.7)], Vector2(0.28, 0.22))
	queue_redraw()

func set_motion(enabled: bool) -> void:
	motion = enabled
	if not motion:
		phase = 0.0
		queue_redraw()
	_update_motion()

func _update_motion() -> void:
	set_process(motion and is_visible_in_tree())

func _process(delta: float) -> void:
	phase = fposmod(phase + delta * 0.95, TAU)
	redraw_elapsed += delta
	if redraw_elapsed >= 1.0 / 30.0:
		redraw_elapsed = 0.0
		queue_redraw()

func _fit_art() -> void:
	custom_minimum_size.y = clampf(size.x * 0.53, 140, 228)
	orbit_paths.clear()
	var center := size * 0.5
	var scale_factor := minf(size.x / 400, 1.25)
	for orbit in 3:
		var points := PackedVector2Array()
		for step in 81:
			var angle := TAU * step / 80.0
			var point := Vector2(cos(angle) * (158 + orbit * 13), sin(angle) * (42 + orbit * 13))
			points.append(center + point.rotated(-0.36) * scale_factor)
		orbit_paths.append(points)
	queue_redraw()

static func radial(colors: Array[Color], highlight: Vector2) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0, 0.48, 1])
	gradient.colors = PackedColorArray(colors)
	texture.gradient = gradient
	texture.width = 96
	texture.height = 96
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = highlight
	texture.fill_to = Vector2(0.92, 0.76)
	return texture

func _draw() -> void:
	if size.x < 1:
		return
	var center := size * 0.5
	var scale_factor := minf(size.x / 400, 1.25)
	var bloom_size := Vector2(380, 225) * scale_factor
	draw_texture_rect(glow, Rect2(center - bloom_size * 0.5, bloom_size), false)
	for index in orbit_paths.size():
		draw_polyline(orbit_paths[index], Color(orbit_color, 0.20 - index * 0.04), 1.0, true)
	var float_offset := Vector2(0, sin(phase) * 6.0)
	var angle := sin(phase) * 0.065
	var offsets := [Vector2(-36, 8), Vector2(36, -8), Vector2(-96, -55), Vector2(-106, 65), Vector2(95, -67), Vector2(108, 54)]
	var points: Array[Vector2] = []
	for offset: Vector2 in offsets:
		points.append(center + float_offset + offset.rotated(angle) * scale_factor)
	for pair in [[0, 2], [0, 3], [1, 4], [1, 5]]:
		_rod(points[pair[0]], points[pair[1]], scale_factor)
	var normal := (points[1] - points[0]).normalized().orthogonal() * 7 * scale_factor
	_rod(points[0] + normal, points[1] + normal, scale_factor)
	_rod(points[0] - normal, points[1] - normal, scale_factor)
	for index in points.size():
		var is_carbon := index < 2
		var radius := (31.0 if is_carbon else 18.0) * scale_factor
		# Clip each gradient to a circle using a textured polygon.
		sphere(self, carbon if is_carbon else hydrogen, points[index], radius)
	for pin in [Vector2(-146, -49), Vector2(139, 27), Vector2(42, 77), Vector2(-12, -90)]:
		draw_circle(center + pin * scale_factor, 2.1, Color(orbit_color, 0.65), true, -1, true)
	var mote := Vector2(cos(phase) * 168, sin(phase) * 54).rotated(-0.36)
	draw_circle(center + mote * scale_factor, 3.2, orbit_color, true, -1, true)

func _rod(a: Vector2, b: Vector2, scale_factor: float) -> void:
	draw_line(a, b, orbit_color.darkened(0.54), 12 * scale_factor, true)
	draw_line(a - Vector2(0, 2), b - Vector2(0, 2), orbit_color.darkened(0.12), 4 * scale_factor, true)

static func sphere(item: CanvasItem, texture: Texture2D, center: Vector2, radius: float) -> void:
	if sphere_outline.is_empty():
		for index in 40:
			var point := Vector2.from_angle(TAU * index / 40.0)
			sphere_outline.append(point)
			sphere_uv.append(Vector2(0.5, 0.5) + point * 0.5)
	var vertices := PackedVector2Array()
	vertices.resize(sphere_outline.size())
	for index in sphere_outline.size():
		vertices[index] = center + sphere_outline[index] * radius
	item.draw_polygon(vertices, PackedColorArray([Color.WHITE]), sphere_uv, texture)
