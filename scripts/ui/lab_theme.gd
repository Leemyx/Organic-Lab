extends RefCounted
## Shared palette and touch-friendly controls.

const INK := Color("f5f2ff")
const MUTED := Color("b5b1cb")
const CYAN := Color("a9f8df")
const VIOLET := Color("c6b4ff")
const WEB_SYMBOLS = preload("res://assets/fonts/DejaVuSans.ttf")
const PALETTES := {
	"graphite":{name="Graphite",background=Color("19191b"), surface=Color("303033"), board=Color("222225"), border=Color("58585f"), primary=Color("f8e8a0"), highlight=Color("eaeaf0")},
	"sandstone":{name="Sandstone",background=Color("f7edda"), surface=Color("fff9ea"), board=Color("efdfc4"), border=Color("b69b7a"), primary=Color("87411d"), highlight=Color("655229"),light=true,ink=Color("342516"),muted=Color("675039"),action=Color("83401d")},
	"emerald":{name="Emerald",background=Color("071f1c"), surface=Color("113831"), board=Color("0c2926"), border=Color("367064"), primary=Color("73edac"), highlight=Color("ffda88")},
	"midnight":{name="Midnight",background=Color("090d24"), surface=Color("151d43"), board=Color("101634"), border=Color("49507d"), primary=Color("b2a8ff"), highlight=Color("f5bbeb")},
	"amethyst": {"name": "Ametist", "background": Color("100d18"), "surface": Color("211d33"), "board": Color("18142a"), "border": Color("493964"), "primary": Color("a9f8df"), "highlight": Color("c6b4ff")},
	"ocean": {"name": "Ocean", "background": Color("091724"), "surface": Color("102b42"), "board": Color("0b2034"), "border": Color("2e5571"), "primary": Color("79defb"), "highlight": Color("a8d3ff")},
	"amber": {"name": "Chihlimbar", "background": Color("1b120e"), "surface": Color("302018"), "board": Color("261913"), "border": Color("69503a"), "primary": Color("ffd18b"), "highlight": Color("ffbfa9")},
	"science_lab": {
		"name": "Science Lab", "motif": "grid", "radius": 20,
		"background": Color("08151c"), "surface": Color("112730"), "board": Color("10212b"), "border": Color("2d5158"),
		"primary": Color("79ebc4"), "highlight": Color("8bc8ff"),
		"ink": Color("f2faf8"), "muted": Color("a6bec4"),
	},
	"neon_chemistry": {
		"name": "Neon Chemistry", "motif": "hex", "radius": 12,
		"background": Color("0e081d"), "surface": Color("24163a"), "board": Color("190f2b"), "border": Color("5c397b"),
		"primary": Color("78fbe0"), "highlight": Color("f7a7f8"), "action": Color("f6a9fb"),
		"ink": Color("fff4ff"), "muted": Color("c5aed8"),
	},
	"dark_mode": {
		"name": "Dark Mode", "motif": "orbit", "radius": 24,
		"background": Color("111318"), "surface": Color("1d232c"), "board": Color("151920"), "border": Color("394452"),
		"primary": Color("b8d5ff"), "highlight": Color("c9d5e5"),
		"ink": Color("f3f6fa"), "muted": Color("aab7c9"),
	},
	"light_academic": {
		"name": "Light Academic", "motif": "paper", "radius": 14, "light": true,
		"background": Color("f4f1e9"), "surface": Color("fffdf7"), "board": Color("e9f0ea"), "border": Color("aebeaf"),
		"primary": Color("156553"), "highlight": Color("374e7b"), "action": Color("145d4c"),
		"ink": Color("192d31"), "muted": Color("4e6266"), "disabled": Color("586b66"), "warning": Color("8b4a18"),
	},
	"spectrum": {
		"name": "Spectru", "motif": "spectrum", "hero": "chromatogram", "radius": 18,
		"background": Color("111025"), "surface": Color("251e40"), "board": Color("19162e"), "border": Color("55477f"),
		"primary": Color("ffd28d"), "highlight": Color("c7aaff"), "ink": Color("fff7ef"), "muted": Color("cec1e2"),
	},
	"patina": {
		"name": "Patină de cupru", "motif": "rings", "hero": "benzene", "radius": 14,
		"background": Color("101e1a"), "surface": Color("20342b"), "board": Color("182d25"), "border": Color("4c6152"),
		"primary": Color("94ebc8"), "highlight": Color("efbb95"), "ink": Color("f1f8e9"), "muted": Color("b2cbbd"),
	},
	"porcelain": {
		"name": "Porțelan", "motif": "paper", "hero": "glassware", "radius": 24, "light": true,
		"background": Color("f7efe9"), "surface": Color("fffaf7"), "board": Color("f5e4e5"), "border": Color("cfadae"),
		"primary": Color("823c58"), "highlight": Color("8b5041"), "ink": Color("392832"), "muted": Color("6d505a"),
		"disabled": Color("725962"), "warning": Color("923d33"),
	},
	"arctic": {
		"name": "Arctic", "motif": "facets", "hero": "carbon_dioxide", "radius": 13, "light": true,
		"background": Color("edf5fc"), "surface": Color("fcfeff"), "board": Color("dcebf6"), "border": Color("aabed2"),
		"primary": Color("205d87"), "highlight": Color("465d98"), "ink": Color("1b2f49"), "muted": Color("4c6076"),
		"disabled": Color("546782"), "warning": Color("864b1d"),
	},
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
	elif color == MUTED:
		label.theme_type_variation = &"MutedLabel"
	elif color != INK:
		label.add_theme_color_override("font_color", color)

static func create(palette: Dictionary = PALETTES.amethyst) -> Theme:
	var result := Theme.new()
	if OS.has_feature("web"):
		var font := FontVariation.new()
		font.base_font = ThemeDB.fallback_font
		font.fallbacks = [WEB_SYMBOLS]
		result.default_font = font
	var ink: Color = palette.get("ink", INK)
	var muted: Color = palette.get("muted", MUTED)
	var disabled: Color = palette.get("disabled", Color("87829a"))
	var radius: int = 12
	var button_fill: Color = palette.get("action", palette.primary)
	var button_text: Color = Color.WHITE if palette.get("light", false) else palette.background
	result.default_font_size = 16
	result.set_color("font_color", "Label", ink)
	result.set_type_variation("MutedLabel", "Label")
	result.set_type_variation("AccentLabel", "Label")
	result.set_type_variation("HighlightLabel", "Label")
	result.set_type_variation("WarningLabel", "Label")
	result.set_color("font_color", "MutedLabel", muted)
	result.set_color("font_color", "AccentLabel", palette.primary)
	result.set_color("font_color", "HighlightLabel", palette.highlight)
	result.set_color("font_color", "WarningLabel", palette.get("warning", Color("ffcf91")))
	for button_type in ["Button", "OptionButton", "CheckButton"]:
		result.set_color("font_color", button_type, ink)
		result.set_color("font_focus_color", button_type, ink)
		result.set_color("font_hover_color", button_type, palette.highlight)
		result.set_color("font_pressed_color", button_type, palette.primary)
		result.set_color("font_disabled_color", button_type, disabled)
	result.set_color("font_color", "PopupMenu", ink)
	result.set_color("font_hover_color", "PopupMenu", ink)
	var focus := panel(Color.TRANSPARENT, palette.highlight, radius)
	focus.set_border_width_all(2)
	result.set_stylebox("focus", "Button", focus)
	var styles := {
		"normal": panel(palette.surface, palette.border, radius),
		"hover": panel(palette.surface.lerp(palette.highlight, 0.07), palette.highlight, radius),
		"pressed": panel(palette.surface.lerp(palette.primary, 0.15), palette.primary, radius),
		"disabled": panel(palette.board, palette.border, radius),
	}
	result.set_type_variation("CompactButton", "Button")
	result.set_type_variation("HeaderButton", "Button")
	result.set_type_variation("PrimaryButton", "Button")
	result.set_type_variation("HomeCard", "Button")
	result.set_type_variation("LeadCard", "HomeCard")
	for state in styles:
		result.set_stylebox(state, "Button", styles[state])
		var card: StyleBoxFlat = styles[state].duplicate()
		card.border_width_left = 4
		card.border_color = palette.primary
		card.set_content_margin_all(0)
		result.set_stylebox(state, "HomeCard", card)
		var lead: StyleBoxFlat = card.duplicate()
		lead.bg_color = lead.bg_color.lerp(palette.primary, 0.18)
		lead.border_color = lead.border_color.lerp(palette.primary, 0.42)
		result.set_stylebox(state, "LeadCard", lead)
		var compact: StyleBoxFlat = styles[state].duplicate()
		compact.content_margin_left = 5
		compact.content_margin_right = 5
		compact.content_margin_top = 6
		compact.content_margin_bottom = 6
		result.set_stylebox(state, "CompactButton", compact)
		var header: StyleBoxFlat = styles[state].duplicate()
		header.set_content_margin_all(10)
		result.set_stylebox(state, "HeaderButton", header)
		var dropdown := panel(palette.surface, palette.border, 18)
		dropdown.content_margin_top = 7
		dropdown.content_margin_bottom = 7
		result.set_stylebox(state, "OptionButton", dropdown if state == "normal" else compact)
	result.set_stylebox("focus", "OptionButton", focus)
	result.set_stylebox("panel", "PopupMenu", panel(palette.surface, palette.border, 12))
	result.set_stylebox("hover", "PopupMenu", panel(palette.board, palette.highlight, 8))
	for state in ["normal", "hover", "pressed"]:
		var fill := button_fill if state == "normal" else button_fill.lerp(palette.highlight, 0.18)
		result.set_stylebox(state, "PrimaryButton", panel(fill, fill, radius))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		result.set_color(key, "PrimaryButton", button_text)
	result.set_type_variation("MissionPanel", "PanelContainer")
	var mission := panel(palette.surface, palette.border, radius)
	mission.set_content_margin_all(18)
	result.set_stylebox("panel", "MissionPanel", mission)
	result.set_color("primary", "LabGlyph", palette.primary)
	result.set_color("highlight", "LabGlyph", palette.highlight)
	result.set_color("stroke", "LabGlyph", palette.surface)
	result.set_stylebox("tile", "LabGlyph", panel(palette.surface.lerp(palette.primary, 0.11), Color.TRANSPARENT, 11))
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

