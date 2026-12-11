extends Control
## The two methyl groups are on the same or opposite sides of the C=C bond.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")

var palette: Dictionary = LabTheme.PALETTES.science_lab
var large_text := false

func _ready() -> void:
	custom_minimum_size.y = 108
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	if size.x < 2 or size.y < 2:
		return
	_draw_isomer(Vector2(size.x * 0.25, 49), false)
	_draw_isomer(Vector2(size.x * 0.75, 49), true)
	draw_line(Vector2(size.x * 0.5, 10), Vector2(size.x * 0.5, 99), palette.border, 1.0, true)

func _draw_isomer(center: Vector2, is_trans: bool) -> void:
	var span := minf(55.0, size.x * 0.19)
	var ink: Color = palette.get("ink", LabTheme.INK)
	var methyl: Color = palette.primary
	for x: float in [-1.0, 1.0]:
		var carbon := center + Vector2(x * 14, 0)
		_text(carbon, "C", ink, 15)
		for y: float in [-1.0, 1.0]:
			var terminal := center + Vector2(x * span, y * 30)
			var is_methyl := y == -1.0 if x < 0.0 or not is_trans else y == 1.0
			draw_line(carbon.lerp(terminal, 0.30), carbon.lerp(terminal, 0.67), methyl if is_methyl else palette.highlight, 1.7, true)
			_text(terminal, "CH₃" if is_methyl else "H", methyl if is_methyl else ink, 14)
	for y in [-2, 2]:
		draw_line(center + Vector2(-7, y), center + Vector2(7, y), palette.highlight, 1.3, true)
	_text(center + Vector2(0, 47), "trans (E)" if is_trans else "cis (Z)", ink, 13)

func _text(point: Vector2, content: String, color: Color, font_size: int) -> void:
	var font := get_theme_default_font()
	font_size += 2 if large_text else 0
	var bounds := font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, point + Vector2(-bounds.x * 0.5, font.get_ascent(font_size) - bounds.y * 0.5), content, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
