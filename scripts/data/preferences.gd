extends RefCounted
## Appearance, language and accessibility. Game progress is separate.
const LOCALES := ["ro", "en", "ru"]
const PALETTES := ["amethyst", "ocean", "amber", "science_lab", "neon_chemistry", "dark_mode", "light_academic", "spectrum", "patina", "porcelain", "arctic"]
const DEFAULT_PALETTE := "science_lab"
const HOME_ANIMATIONS := {
	"atom": "Atom orbitant", "molecule": "Moleculă de etenă", "glassware": "Sticlărie",
	"methane": "Metan tetraedric", "carbon_dioxide": "Dioxid de carbon", "benzene": "Inel de benzen",
	"chromatogram": "Cromatografie", "water": "Apă (H₂O)", "ammonia": "Amoniac (NH₃)",
	"theme": "După temă",
}
const DEFAULT_HOME_ANIMATION := "atom"
var reduced_motion := false
var large_text := false
var locale := "ro"
var palette := DEFAULT_PALETTE
var home_animation := DEFAULT_HOME_ANIMATION
var sound_enabled := true
var path := "user://preferences.cfg"
var last_error := OK

func load_preferences() -> Error:
	var config := ConfigFile.new()
	last_error = config.load(path)
	if last_error == ERR_FILE_NOT_FOUND:
		last_error = OK
		return OK
	if last_error != OK:
		return last_error
	var motion: Variant = config.get_value("accessibility", "reduced_motion", false)
	var text_size: Variant = config.get_value("accessibility", "large_text", false)
	reduced_motion = motion if motion is bool else false
	large_text = text_size if text_size is bool else false
	var language: Variant = config.get_value("appearance", "locale", "ro")
	var saved_palette: Variant = config.get_value("appearance", "palette", DEFAULT_PALETTE)
	locale = language if language in LOCALES else "ro"
	palette = saved_palette if saved_palette in PALETTES else DEFAULT_PALETTE
	var saved_animation: Variant = config.get_value("appearance", "home_animation", DEFAULT_HOME_ANIMATION)
	home_animation = saved_animation if saved_animation in HOME_ANIMATIONS else DEFAULT_HOME_ANIMATION
	var saved_sound: Variant = config.get_value("audio", "effects", true)
	sound_enabled = saved_sound if saved_sound is bool else true
	return OK

func save_preferences() -> Error:
	var config := ConfigFile.new()
	config.set_value("accessibility", "reduced_motion", reduced_motion)
	config.set_value("accessibility", "large_text", large_text)
	config.set_value("appearance", "locale", locale)
	config.set_value("appearance", "palette", palette)
	config.set_value("appearance", "home_animation", home_animation)
	config.set_value("audio", "effects", sound_enabled)
	last_error = config.save(path)
	return last_error
