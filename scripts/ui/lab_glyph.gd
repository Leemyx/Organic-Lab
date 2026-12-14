extends Control
## Small line icons drawn at the current theme's contrast.

enum Glyph { MOLECULE, MISSIONS, FLASK, SEARCH, TIMER, PROGRESS, ATLAS, CONNECT }

var glyph: int = Glyph.MOLECULE
var highlighted := false

func _ready() -> void:
	custom_minimum_size = Vector2(38, 38)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_resize_icon)
	_resize_icon()

func _resize_icon() -> void:
	pivot_offset = size * 0.5
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()

func _draw() -> void:
	var color := get_theme_color("highlight" if highlighted else "primary", "LabGlyph")
	draw_style_box(get_theme_stylebox("tile", "LabGlyph"), Rect2(Vector2.ZERO, size))
	draw_set_transform(size * 0.5)
	match glyph:
		Glyph.MOLECULE:
			for point in [Vector2(-8, -7), Vector2(8, -4), Vector2(2, 9)]:
				draw_line(Vector2.ZERO, point, color, 1.6, true)
				draw_circle(point, 2.5, color, true, -1, true)
			draw_circle(Vector2.ZERO, 3, color, true, -1, true)
		Glyph.MISSIONS:
			draw_rect(Rect2(-7, -9, 14, 18), color, false, 1.6)
			_line([Vector2(-4, 0), Vector2(-1, 3), Vector2(4, -3)], color)
		Glyph.FLASK:
			_line([Vector2(-4, -9), Vector2(4, -9), Vector2(3, -9), Vector2(3, -2), Vector2(9, 8), Vector2(-9, 8), Vector2(-3, -2), Vector2(-3, -9)], color)
			draw_line(Vector2(-6, 3), Vector2(6, 3), color, 1.5, true)
		Glyph.CONNECT:
			for y in [-7, 7]:
				var a=Vector2(-9,y)
				var b=Vector2(9,-y)
				draw_line(a,b,color,1.8,true)
				draw_circle(a,3,color,true,-1,true)
				draw_circle(b,3,color,true,-1,true)
		Glyph.SEARCH:
			draw_arc(Vector2(-2, -2), 6, 0, TAU, 24, color, 1.7, true)
			draw_line(Vector2(2, 2), Vector2(9, 9), color, 1.8, true)
		Glyph.TIMER:
			draw_arc(Vector2(0, 1), 8, 0, TAU, 24, color, 1.6, true)
			draw_line(Vector2(-3, -10), Vector2(3, -10), color, 1.6, true)
			_line([Vector2(0, -3), Vector2(0, 1), Vector2(3, 3)], color)
		Glyph.PROGRESS:
			_line([Vector2(-9, 8), Vector2(-3, 2), Vector2(1, 4), Vector2(9, -5)], color)
			_line([Vector2(3, -5), Vector2(9, -5), Vector2(9, 1)], color)
		Glyph.ATLAS:
			_line([Vector2(0, -6), Vector2(-5, -8), Vector2(-10, -8), Vector2(-10, 7), Vector2(-5, 7), Vector2(0, 9), Vector2(5, 7), Vector2(10, 7), Vector2(10, -8), Vector2(5, -8), Vector2(0, -6), Vector2(0, 9)], color)
			draw_line(Vector2(-7, -3), Vector2(-3, -2), color, 1.4, true)
			draw_line(Vector2(3, -2), Vector2(7, -3), color, 1.4, true)
			draw_line(Vector2(-7, 1), Vector2(-3, 2), color, 1.4, true)
			draw_line(Vector2(3, 2), Vector2(7, 1), color, 1.4, true)

func _line(points: PackedVector2Array, color: Color) -> void:
	draw_polyline(points, color, 1.6, true)
