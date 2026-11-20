extends RefCounted
## Shared palette and touch-friendly controls.

const INK := Color("edf3ff")
const MUTED := Color("a6b6d1")
const CYAN := Color("52e2db")
const VIOLET := Color("a493ff")

static func panel(color: Color, border: Color, radius: int = 20) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style

static func create() -> Theme:
	var result := Theme.new()
	result.default_font_size = 16
	result.set_color("font_color", "Label", INK)
	result.set_color("font_color", "Button", INK)
	result.set_color("font_hover_color", "Button", CYAN)
	result.set_color("font_pressed_color", "Button", CYAN)
	result.set_stylebox("normal", "Button", panel(Color("13213b"), Color("2a3a57"), 14))
	result.set_stylebox("hover", "Button", panel(Color("1b3050"), CYAN, 14))
	result.set_stylebox("pressed", "Button", panel(Color("244360"), CYAN, 14))
	var focus := panel(Color.TRANSPARENT, VIOLET, 14)
	focus.set_border_width_all(2)
	result.set_stylebox("focus", "Button", focus)
	return result
