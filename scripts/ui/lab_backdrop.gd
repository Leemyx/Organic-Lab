extends Control
## Themed particles and chemistry illustrations for the menu and settings preview.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const MoleculeArt = preload("res://scripts/ui/molecule_art.gd")
const Preferences = preload("res://scripts/data/preferences.gd")
const GLASSWARE = preload("res://assets/lab-hero.webp")
const ETHENE_ATOMS := [
	Vector2(-36, 8), Vector2(36, -8), Vector2(-96, -55),
	Vector2(-106, 65), Vector2(95, -67), Vector2(108, 54),
]
const ETHENE_BONDS := [Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 4), Vector2i(1, 5)]
var hero := false
var open_scene := false
var motion := true
var phase := 0.0
var active := true
var palette: Dictionary = LabTheme.PALETTES.science_lab
var glow: GradientTexture2D
var primary_sphere: GradientTexture2D
var highlight_sphere: GradientTexture2D
var home_animation := Preferences.DEFAULT_HOME_ANIMATION
var redraw_elapsed := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = not open_scene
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
	if hero:
		primary_sphere = _sphere_texture(palette.primary)
		highlight_sphere = _sphere_texture(palette.highlight)
	queue_redraw()

func _sphere_texture(color: Color) -> GradientTexture2D:
	return MoleculeArt.radial([color.lightened(0.65), color, color.darkened(0.65)], Vector2(0.28, 0.22))

func set_home_animation(value: String) -> void:
	home_animation = value
	phase = 0.0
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
	var animation := phase if motion else 0.8
	var center := size * (Vector2(0.5, 0.5) if hero else Vector2(0.76, 0.29))
	if open_scene and motion:
		center += Vector2(sin(animation) * size.x * 0.075, cos(animation * 2.0) * size.y * 0.035)
	var span := size * (Vector2(1.30, 1.22) if hero else Vector2(1.25, 0.98))
	draw_texture_rect(glow, Rect2(center - span * 0.5, span), false)
	if not active:
		return
	if not open_scene:
		_draw_motif(center)
	_draw_particles(animation)
	if hero:
		match home_animation:
			"atom": _draw_atom(center, animation)
			"molecule": _draw_ethene(center, animation)
			"glassware": _draw_glassware(center, animation)

func _draw_motif(center: Vector2) -> void:
	var pattern := Color(palette.highlight, 0.23 if hero else 0.14)
	var motif: String = palette.get("motif", "orbit")
	match motif:
		"grid", "paper":
			_draw_grid(pattern, motif == "paper")
		"hex":
			_draw_hexagons(pattern, center)
		_:
			for index in 3:
				draw_arc(center, minf(size.x, size.y) * (0.27 + index * 0.14), -2.8, 0.6, 42, pattern, 1.0, true)

func _draw_particles(animation: float) -> void:
	var count := 13 if open_scene else (6 if hero else 9)
	for index in count:
		var x := fposmod(0.17 + index * 0.371, 1.0)
		var y := fposmod(0.11 + index * 0.237, 1.0)
		var depth := 1.0 + (index % 3) * 0.5
		var drift := Vector2(0.0, sin(animation + index * 1.8) * 6.0)
		if open_scene:
			drift += Vector2(cos(animation + index) * 10.0, sin(animation + index) * 7.0) * depth
		var color := Color(palette.primary if index % 3 == 0 else palette.highlight, 0.49 if hero else 0.26)
		draw_circle(size * Vector2(x, y) + drift, 2.0 if index % 3 == 0 else 1.35, color, true, -1.0, true)

func _draw_atom(center: Vector2, animation: float) -> void:
	var radius := minf(size.x * 0.36, size.y * 0.43)
	var orbit_color := Color(palette.highlight, 0.46)
	var electrons := PackedVector3Array()
	for index in 3:
		var tilt := -0.2 + index * PI / 3.0 + sin(animation) * 0.22
		var inclination := 1.09 + sin(animation + index * TAU / 3.0) * 0.23
		var orbit := Basis(Vector3.BACK, tilt) * Basis(Vector3.RIGHT, inclination)
		_draw_orbit_arc(center, radius, orbit, 0.0, TAU, 48, orbit_color, 1.2)
		var angle := animation * (index + 1) + index * TAU / 3.0
		_draw_orbit_arc(center, radius, orbit, angle - 0.35, angle, 8, Color(palette.primary, 0.72), 2.0)
		electrons.append(_orbit_point(angle, radius, orbit))
	for electron in electrons:
		if electron.z < 0.0:
			_draw_electron(center, electron, radius)
	var nucleus := radius * (0.30 + sin(animation * 2.0) * 0.018)
	draw_circle(center, nucleus * 1.44, Color(palette.highlight, 0.24), true, -1.0, true)
	MoleculeArt.sphere(self, highlight_sphere, center, nucleus)
	for electron in electrons:
		if electron.z >= 0.0:
			_draw_electron(center, electron, radius)

func _draw_electron(center: Vector2, electron: Vector3, orbit_radius: float) -> void:
	var position := center + Vector2(electron.x, electron.y)
	var radius := orbit_radius * 0.10 + electron.z * 0.035
	draw_circle(position, radius * 2.05, Color(palette.primary, 0.22), true, -1.0, true)
	MoleculeArt.sphere(self, primary_sphere, position, radius)

func _draw_ethene(center: Vector2, animation: float) -> void:
	var scale_factor := minf(size.x / 340.0, size.y / 196.0)
	var orientation := Basis.from_euler(Vector3(sin(animation) * 0.52, cos(animation) * 0.56, sin(animation) * 0.24))
	var orbit := Basis(Vector3.BACK, -0.48) * Basis(Vector3.RIGHT, 1.11)
	var orbit_radius := 134.0 * scale_factor
	_draw_orbit_arc(center, orbit_radius, orbit, 0.0, TAU, 48, Color(palette.highlight, 0.47), 1.2)
	var orbit_position := _orbit_point(animation, orbit_radius, orbit)
	draw_circle(center + Vector2(orbit_position.x, orbit_position.y), 4.8 * scale_factor, palette.highlight, true, -1.0, true)
	var points := PackedVector2Array()
	var depth_scales := PackedFloat32Array()
	for offset in ETHENE_ATOMS:
		var rotated := orientation * Vector3(offset.x, offset.y, 0.0)
		var depth_scale := scale_factor / (1.0 - rotated.z / 450.0)
		points.append(center + Vector2(rotated.x, rotated.y) * depth_scale)
		depth_scales.append(depth_scale)
	var bond_color: Color = palette.highlight.lerp(palette.primary, 0.36)
	for bond in ETHENE_BONDS:
		draw_line(points[bond.x], points[bond.y], bond_color, 7.5 * scale_factor, true)
	var separation := (points[1] - points[0]).normalized().orthogonal() * 7.0 * scale_factor
	draw_line(points[0] + separation, points[1] + separation, bond_color, 6.0 * scale_factor, true)
	draw_line(points[0] - separation, points[1] - separation, bond_color, 6.0 * scale_factor, true)
	for index in points.size():
		var carbon := index < 2
		MoleculeArt.sphere(self, highlight_sphere if carbon else primary_sphere, points[index], (29.0 if carbon else 17.0) * depth_scales[index])

func _orbit_point(angle: float, radius: float, orbit: Basis) -> Vector3:
	return orbit * Vector3(cos(angle), sin(angle), 0.0) * radius

func _draw_orbit_arc(center: Vector2, radius: float, orbit: Basis, start: float, end: float, steps: int, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for step in range(steps + 1):
		var angle := lerpf(start, end, float(step) / steps)
		var point := _orbit_point(angle, radius, orbit)
		points.append(center + Vector2(point.x, point.y))
	draw_polyline(points, color, width, true)

func _draw_glassware(center: Vector2, animation: float) -> void:
	var image_size := GLASSWARE.get_size()
	image_size *= minf(size.x * 0.80 / image_size.x, size.y * 0.87 / image_size.y)
	var tilt := 0.055 * sin(animation)
	draw_set_transform(center, tilt)
	draw_texture_rect(GLASSWARE, Rect2(-image_size * 0.5, image_size), false)
	draw_set_transform(Vector2.ZERO)
	for index in 5:
		var rise := fposmod(animation / TAU + index / 5.0, 1.0)
		var x := -0.37 + 0.74 * fposmod(index * 0.618, 1.0) + sin(animation + index) * 0.06
		var bubble := center + image_size * Vector2(x, lerpf(0.09, -0.52, rise))
		var opacity := sin(PI * rise)
		var radius := maxf(1.0, image_size.y * (0.019 + 0.011 * (index % 3)))
		draw_circle(bubble, radius, Color(palette.highlight, 0.78 * opacity), false, 1.2, true)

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
