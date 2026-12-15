extends RefCounted
## Appearance, language and accessibility. Game progress is separate.
const LOCALES := ["ro", "en", "ru"]
const PALETTES := ["amethyst", "ocean", "amber", "science_lab", "neon_chemistry", "dark_mode", "light_academic", "spectrum", "patina", "porcelain", "arctic","midnight","emerald","sandstone","graphite","obsidian", "crimson", "titanium", "copper", "sage", "pearl", "black", "olive", "royal", "glacier", "lavender", "aurora"]
const DEFAULT_PALETTE := "science_lab"
const HOME_ANIMATIONS := {
	"atom": "Atom orbitant", "molecule": "Moleculă de etenă", "glassware": "Sticlărie",
	"methane": "Metan tetraedric", "carbon_dioxide": "Dioxid de carbon", "benzene": "Inel de benzen",
	"chromatogram": "Cromatografie", "water": "Apă (H₂O)", "ammonia": "Amoniac (NH₃)",
	"particles":"Particule", "hexagons":"Hexagoane", "waves":"Unde", "off":"Fără animație",
	"theme": "După temă",
}
const DEFAULT_HOME_ANIMATION := "atom"
const MOTION={interface_fx=true,actors=true,decor=true,celebrate=true,movement=2}
const DEFAULTS = {
	"interface_fx":true,"actors":true,"decor":true,"celebrate":true,"movement":2,
	"density":1,"scale":100,"intensity":100,"background":true,
	"master":100,"effects":100,"music_volume":25,"music":false,
	"navigation":true,"correct":true,"incorrect":true,
	"hints":false,"explain":true,"tutorial":false,"feedback":true,"timers":false,
	"confirm":false,"resume":true,"difficulty":0,"contrast":false,"symbols":false,
	"targets":false,"low_fx":false,"performance":0,"text_size":100
}
const DISPLAY = {enabled=true,speed=1,random_theme=false,random_animation=false,only_favorites=false,themes=[],animations=[]}
var display=DISPLAY.duplicate(true)

static func valid_display(d):
	if not d is Dictionary or d.size()!=DISPLAY.size(): return false
	for key in DISPLAY:
		if typeof(d.get(key))!=typeof(DISPLAY[key]): return false
	for k in ["themes","animations"]:
		var allowed=PALETTES if k=="themes" else HOME_ANIMATIONS.keys()
		if d[k].size()>allowed.size(): return false
		for id in d[k]:
			if id not in allowed or d[k].count(id)!=1 or id=="off": return false
	return d.speed in [0,1,2]

func random_choice(is_theme,current):
	var choices=PALETTES.duplicate() if is_theme else HOME_ANIMATIONS.keys()
	if display.only_favorites: choices=display["themes" if is_theme else "animations"].duplicate()
	choices.erase("off")
	if choices.size()>1: choices.erase(current)
	return current if choices.is_empty() else choices.pick_random()

func startup():
	if display.random_theme: palette=random_choice(true,palette)
	if display.enabled and display.random_animation: home_animation=random_choice(false,home_animation)

var options = DEFAULTS.duplicate()
var reduced_motion := false
var quiet: bool:
	get: return not moves("interface_fx")

func moves(key):
	return display.enabled and not reduced_motion and not options.low_fx and options.performance!=1 and options.intensity>0 and options.movement>0 and options[key]

func amount():
	return [0.0,.4,.82,1.0][options.movement]*options.intensity*.01

static func valid(key, value):
	if not DEFAULTS.has(key) or typeof(value)!=typeof(DEFAULTS[key]): return false
	if value is bool: return true
	if key=="movement": return value>=0 and value<=3
	if key in ["density","difficulty","performance"]: return value>=0 and value<=2
	if key=="scale": return value>=85 and value<=115
	if key=="text_size": return value>=90 and value<=125
	return value>=0 and value<=100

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
	options=DEFAULTS.duplicate()
	for key in options:
		var v=config.get_value("options",key,options[key])
		if valid(key,v): options[key]=v
	var motion: Variant = config.get_value("accessibility", "reduced_motion", false)
	var text_size: Variant = config.get_value("accessibility", "large_text", false)
	reduced_motion = motion if motion is bool else false
	large_text = text_size if text_size is bool else false
	if not config.has_section_key("options","text_size") and large_text: options.text_size=120
	var language: Variant = config.get_value("appearance", "locale", "ro")
	var saved_palette: Variant = config.get_value("appearance", "palette", DEFAULT_PALETTE)
	locale = language if language in LOCALES else "ro"
	palette = saved_palette if saved_palette in PALETTES else DEFAULT_PALETTE
	var saved_animation: Variant = config.get_value("appearance", "home_animation", DEFAULT_HOME_ANIMATION)
	home_animation = saved_animation if saved_animation in HOME_ANIMATIONS else DEFAULT_HOME_ANIMATION
	var settings=config.get_value("appearance","display",{})
	display=settings if valid_display(settings) else DISPLAY.duplicate(true)
	if home_animation=="off": display.enabled=false
	var saved_sound: Variant = config.get_value("audio", "effects", true)
	sound_enabled = saved_sound if saved_sound is bool else true
	return OK

func save_preferences() -> Error:
	var config := ConfigFile.new()
	config.set_value("accessibility", "reduced_motion", reduced_motion)
	config.set_value("accessibility", "large_text", large_text)
	config.set_value("appearance","display",display)
	config.set_value("appearance", "locale", locale)
	config.set_value("appearance", "palette", palette)
	config.set_value("appearance", "home_animation", home_animation)
	config.set_value("audio", "effects", sound_enabled)
	for key in options: config.set_value("options",key,options[key])
	last_error = config.save(path+".tmp")
	if last_error==OK: last_error=DirAccess.rename_absolute(path+".tmp",path)
	return last_error
