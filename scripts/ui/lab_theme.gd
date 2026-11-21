extends RefCounted
## Shared palette and touch-friendly controls.

const INK := Color("f5f2ff")
const MUTED := Color("b5b1cb")
const CYAN := Color("a9f8df")
const VIOLET := Color("c6b4ff")
const PALETTES := {
	"amethyst": {"background": Color("100d18"), "surface": Color("211d33"), "board": Color("18142a"), "border": Color("493964"), "primary": Color("a9f8df"), "highlight": Color("c6b4ff")},
	"ocean": {"background": Color("091724"), "surface": Color("102b42"), "board": Color("0b2034"), "border": Color("2e5571"), "primary": Color("79defb"), "highlight": Color("a8d3ff")},
	"amber": {"background": Color("1b120e"), "surface": Color("302018"), "board": Color("261913"), "border": Color("69503a"), "primary": Color("ffd18b"), "highlight": Color("ffbfa9")},
}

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
	button.theme_type_variation = &"PrimaryButton"

static func label_color(label: Label, color: Color) -> void:
	if color == CYAN:
		label.theme_type_variation = &"AccentLabel"
	elif color == VIOLET:
		label.theme_type_variation = &"HighlightLabel"
	elif color != INK:
		label.add_theme_color_override("font_color", color)

static func create(palette: Dictionary = PALETTES.amethyst) -> Theme:
	var result := Theme.new()
	result.default_font_size = 16
	result.set_color("font_color", "Label", INK)
	result.set_type_variation("AccentLabel", "Label")
	result.set_type_variation("HighlightLabel", "Label")
	result.set_color("font_color", "AccentLabel", palette.primary)
	result.set_color("font_color", "HighlightLabel", palette.highlight)
	result.set_color("font_color", "Button", INK)
	result.set_color("font_hover_color", "Button", palette.highlight)
	result.set_color("font_pressed_color", "Button", palette.primary)
	result.set_color("font_disabled_color", "Button", Color("87829a"))
	var focus := panel(Color.TRANSPARENT, palette.highlight, 24)
	focus.set_border_width_all(2)
	result.set_stylebox("focus", "Button", focus)
	var styles := {
		"normal": panel(palette.surface, palette.border, 24),
		"hover": panel(palette.surface.lightened(0.12), palette.highlight, 24),
		"pressed": panel(palette.surface.lerp(palette.primary, 0.18), palette.primary, 24),
		"disabled": panel(palette.board, palette.border.darkened(0.2), 24),
	}
	result.set_type_variation("CompactButton", "Button")
	result.set_type_variation("PrimaryButton", "Button")
	for state in styles:
		result.set_stylebox(state, "Button", styles[state])
		var compact: StyleBoxFlat = styles[state].duplicate()
		compact.content_margin_left = 5
		compact.content_margin_right = 5
		compact.content_margin_top = 6
		compact.content_margin_bottom = 6
		result.set_stylebox(state, "CompactButton", compact)
		var dropdown := panel(palette.surface, palette.border, 18)
		dropdown.content_margin_top = 7
		dropdown.content_margin_bottom = 7
		result.set_stylebox(state, "OptionButton", dropdown if state == "normal" else compact)
	result.set_stylebox("focus", "OptionButton", focus)
	result.set_stylebox("panel", "PopupMenu", panel(palette.surface, palette.border, 12))
	result.set_stylebox("hover", "PopupMenu", panel(palette.board, palette.highlight, 8))
	for state in ["normal", "hover", "pressed"]:
		var fill: Color = palette.primary if state == "normal" else palette.primary.lightened(0.18)
		result.set_stylebox(state, "PrimaryButton", panel(fill, fill, 28))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		result.set_color(key, "PrimaryButton", palette.background)
	result.set_type_variation("MissionPanel", "PanelContainer")
	var mission := panel(palette.surface, palette.border.lightened(0.15), 18)
	mission.set_content_margin_all(10)
	result.set_stylebox("panel", "MissionPanel", mission)
	var scroll_track := panel(Color.TRANSPARENT, Color.TRANSPARENT, 4)
	scroll_track.set_content_margin_all(3)
	var scroll_thumb := panel(palette.border, Color.TRANSPARENT, 4)
	scroll_thumb.set_content_margin_all(3)
	result.set_stylebox("scroll", "VScrollBar", scroll_track)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		result.set_stylebox(state, "VScrollBar", scroll_thumb)
	for key in ["background", "fill"]:
		var color: Color = palette.board if key == "background" else palette.primary
		var bar := panel(color, color, 4)
		bar.set_content_margin_all(0)
		bar.set_border_width_all(0)
		result.set_stylebox(key, "ProgressBar", bar)
	return result
