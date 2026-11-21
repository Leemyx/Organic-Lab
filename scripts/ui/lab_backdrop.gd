extends Control
## A bounded, themed backdrop used on the home screen and inside its hero.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const GLASSWARE = preload("res://assets/lab-hero.webp")

var hero := false
var motion := true
var phase := 0.0
var active := true
var palette: Dictionary = LabTheme.PALETTES.science_lab
var glow: GradientTexture2D
var redraw_elapsed := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	visibility_changed.connect(_sync_processing)
	resized.connect(queue_redraw)
	apply_palette(palette)
	_sync_processing()

func apply_palette(value: Dictionary) -> void:
	palette = value
	var light: bool = palette.get("light", false)
	var color: Color = palette.primary if hero else palette.highlight
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	gradient.colors = PackedColorArray([Color(color, 0.31 if hero else (0.12 if light else 0.18)), Color(color, 0.06), Color(color, 0.0)])
	glow = GradientTexture2D.new()
	glow.width = 96
	glow.height = 96
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	glow.gradient = gradient
	queue_redraw()

func set_motion(enabled: bool) -> void:
	motion = enabled
	_sync_processing()
	queue_redraw()

func set_active(enabled: bool) -> void:
	active = enabled
	_sync_processing()
	queue_redraw()

func _sync_processing() -> void:
	set_process(active and motion and is_visible_in_tree())

func _process(delta: float) -> void:
	phase = fposmod(phase + delta * 0.8, TAU)
	redraw_elapsed += delta
	if redraw_elapsed >= 1.0 / 24.0:
		redraw_elapsed = 0.0
		queue_redraw()

func _draw() -> void:
	if glow == null or size.x < 2.0 or size.y < 2.0:
		return
	var center := size * (Vector2(0.52, 0.54) if hero else Vector2(0.76, 0.29))
	var span := size * (Vector2(1.30, 1.22) if hero else Vector2(1.25, 0.98))
	draw_texture_rect(glow, Rect2(center - span * 0.5, span), false)
	if not active:
		return
	var motif: String = palette.get("motif", "orbit")
	var pattern := Color(palette.highlight, 0.23 if hero else 0.14)
	match motif:
		"grid", "paper":
			_draw_grid(pattern, motif == "paper")
		"hex":
			_draw_hexagons(pattern, center)
		_:
			for index in 3:
				draw_arc(center, minf(size.x, size.y) * (0.27 + index * 0.14), -2.8, 0.6, 42, pattern, 1.0, true)
	var animation := phase if motion else 0.8
	for index in (6 if hero else 9):
		var x := fposmod(0.17 + index * 0.371, 1.0)
		var y := fposmod(0.11 + index * 0.237, 1.0)
		var offset := sin(animation + index * 1.8) * 6.0
		var color := Color(palette.primary if index % 3 == 0 else palette.highlight, 0.49 if hero else 0.26)
		draw_circle(Vector2(size.x * x, size.y * y + offset), 2.0 if index % 3 == 0 else 1.35, color, true, -1.0, true)
	if hero:
		var image_size := GLASSWARE.get_size()
		image_size *= minf((size.x - 2.0) / image_size.x, (size.y - 5.0) / image_size.y)
		var float_offset := sin(animation) * 3.0 if motion else 0.0
		draw_texture_rect(GLASSWARE, Rect2(size * 0.5 - image_size * 0.5 + Vector2(0, float_offset), image_size), false)

func _draw_grid(color: Color, paper: bool) -> void:
	var step := maxf(20.0, size.x / 18.0)
	for index in range(1, mini(35, int(ceil(size.y / step)))):
		var y := index * step
		draw_line(Vector2(0, y), Vector2(size.x, y), color * Color(1, 1, 1, 0.48 if paper else 0.52), 1.0)
	if not paper:
		for index in range(1, mini(20, int(ceil(size.x / step)))):
			var x := index * step
			draw_line(Vector2(x, 0), Vector2(x, size.y), color * Color(1, 1, 1, 0.52), 1.0)

func _draw_hexagons(color: Color, center: Vector2) -> void:
	var radius := minf(size.x, size.y) * 0.16
	draw_set_transform(center)
	for index in 5:
		var offset := Vector2.from_angle(TAU * index / 5.0) * radius * 2.3
		var points := PackedVector2Array()
		for vertex in 7:
			points.append(offset + Vector2.from_angle(TAU * vertex / 6.0) * radius)
		draw_polyline(points, color, 1.0, true)
	draw_set_transform(Vector2.ZERO)
