extends Control
## Decorative ball-and-stick illustration of ethene, H₂C=CH₂.
var glow: GradientTexture2D
var carbon: GradientTexture2D
var hydrogen: GradientTexture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 140
	glow = radial([Color("6443ad"), Color("332051"), Color("21173100")], Vector2(0.5, 0.5))
	carbon = radial([Color("e3d5ff"), Color("9a75e8"), Color("38205f")], Vector2(0.28, 0.22))
	hydrogen = radial([Color("eafff9"), Color("84e1cb"), Color("214852")], Vector2(0.28, 0.22))
	resized.connect(_fit_art)
	_fit_art()

func _fit_art() -> void:
	custom_minimum_size.y = clampf(size.x * 0.53, 140, 228)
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
	for orbit in 3:
		var points := PackedVector2Array()
		for step in 81:
			var angle := TAU * step / 80.0
			var point := Vector2(cos(angle) * (158 + orbit * 13), sin(angle) * (42 + orbit * 13))
			points.append(center + point.rotated(-0.36) * scale_factor)
		draw_polyline(points, Color(0.68, 0.53, 0.96, 0.20 - orbit * 0.04), 1.0, true)
	var offsets := [Vector2(-36, 8), Vector2(36, -8), Vector2(-96, -55), Vector2(-106, 65), Vector2(95, -67), Vector2(108, 54)]
	var points: Array[Vector2] = []
	for offset: Vector2 in offsets:
		points.append(center + offset * scale_factor)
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
		draw_circle(center + pin * scale_factor, 2.1, Color("c9b4ff"), true, -1, true)

func _rod(a: Vector2, b: Vector2, scale_factor: float) -> void:
	draw_line(a, b, Color("59497e"), 12 * scale_factor, true)
	draw_line(a - Vector2(0, 2), b - Vector2(0, 2), Color("af9bd6"), 4 * scale_factor, true)

static func sphere(item: CanvasItem, texture: Texture2D, center: Vector2, radius: float) -> void:
	var vertices := PackedVector2Array()
	var uv := PackedVector2Array()
	for index in 40:
		var p := Vector2.from_angle(TAU * index / 40.0)
		vertices.append(center + p * radius)
		uv.append(Vector2(0.5, 0.5) + p * 0.5)
	item.draw_polygon(vertices, PackedColorArray([Color.WHITE]), uv, texture)
