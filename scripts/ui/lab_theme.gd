extends RefCounted
## Shared palette and touch-friendly controls.

const INK := Color("f5f2ff")
const MUTED := Color("b5b1cb")
const CYAN := Color("a9f8df")
const VIOLET := Color("c6b4ff")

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

static func accent(button: Button) -> void:
	for state in ["normal", "hover", "pressed"]:
		var fill := CYAN if state == "normal" else Color("d2ffef")
		button.add_theme_stylebox_override(state, panel(fill, fill, 28))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, Color("102f2a"))

static func create() -> Theme:
	var result := Theme.new()
	result.default_font_size = 16
	result.set_color("font_color", "Label", INK)
	result.set_color("font_color", "Button", INK)
	result.set_color("font_hover_color", "Button", CYAN)
	result.set_color("font_pressed_color", "Button", CYAN)
	result.set_stylebox("normal", "Button", panel(Color("211d33"), Color("3c3454"), 24))
	result.set_stylebox("hover", "Button", panel(Color("34284a"), VIOLET, 24))
	result.set_stylebox("pressed", "Button", panel(Color("284441"), CYAN, 24))
	result.set_stylebox("disabled", "Button", panel(Color("1a172a"), Color("2c263e"), 24))
	result.set_color("font_disabled_color", "Button", Color("87829a"))
	var focus := panel(Color.TRANSPARENT, VIOLET, 14)
	focus.set_border_width_all(2)
	result.set_stylebox("focus", "Button", focus)
	var scroll_track := panel(Color.TRANSPARENT, Color.TRANSPARENT, 4)
	scroll_track.set_content_margin_all(3)
	var scroll_thumb := panel(Color("51476f"), Color.TRANSPARENT, 4)
	scroll_thumb.set_content_margin_all(3)
	result.set_stylebox("scroll", "VScrollBar", scroll_track)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		result.set_stylebox(state, "VScrollBar", scroll_thumb)
	return result
