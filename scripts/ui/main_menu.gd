extends Control
## Application shell: home, settings and module navigation.

const LabTheme = preload("res://scripts/ui/lab_theme.gd")
const Catalog = preload("res://scripts/data/module_catalog.gd")
const Preferences = preload("res://scripts/data/preferences.gd")
const Builder = preload("res://modules/molecule_builder/builder.gd")
const ChemistryLab = preload("res://modules/chemistry_lab/chemistry_lab.gd")
const Detective = preload("res://modules/detective/detective.gd")
const Challenge = preload("res://modules/challenge/challenge.gd")
const Progress = preload("res://scripts/data/player_progress.gd")
const ProgressPage = preload("res://scripts/ui/progress_page.gd")
const RewardNotice = preload("res://scripts/ui/reward_notice.gd")
const LabBackdrop = preload("res://scripts/ui/lab_backdrop.gd")
const HomeCard = preload("res://scripts/ui/home_card.gd")
const LabGlyph = preload("res://scripts/ui/lab_glyph.gd")
const Words = preload("res://scripts/data/words.gd")
const Notebook = preload("res://scripts/data/lab_notebook.gd")
const Investigation = preload("res://modules/detective/investigation.gd")
const HydrogenationPage = preload("res://modules/chemistry_lab/hydrogenation_page.gd")
const MoleculeAtlas = preload("res://modules/atlas/molecule_atlas.gd")
const NAVIGATE_SOUND = preload("res://assets/audio/navigate.wav")
const CORRECT_SOUND = preload("res://assets/audio/correct.wav")
const RETRY_SOUND = preload("res://assets/audio/retry.wav")
const BACK_REPEAT_MS := 200
var background: ColorRect
var backdrop: LabBackdrop
var hero_art: LabBackdrop
var language_picker: OptionButton
var palette_picker: OptionButton
var animation_picker: OptionButton
var animation_preview: LabBackdrop
var palette_preview: Array[ColorRect] = []
var builder: VBoxContainer
var chemistry_lab: ChemistryLab
var detective: Detective
var challenge: Challenge
var investigation: Investigation
var hydrogenation: HydrogenationPage
var pairs := preload("res://modules/challenge/pairs.gd").new()
var play_menu := VBoxContainer.new()
var tests_button: Button
var pair_button: HomeCard
var topic_quiz := preload("res://modules/challenge/topic_quiz.gd").new()
var adventure := preload("res://modules/adventure/world.gd").new()
var atlas: MoleculeAtlas
var activity_return: Control
var activity_scroll := 0
var home_origin: Control
var home_scroll := 0
var preferences = Preferences.new()
var progress := Progress.new()
var notebook := Notebook.new()
var notebook_timer: Timer
var ranked_draft_dirty:=false
var progress_page: ProgressPage
var reward_notice: RewardNotice
var sound_player: AudioStreamPlayer
var settings_page: VBoxContainer
var settings_back: Button
var settings_button: Button
var motion_toggle: CheckButton
var text_toggle: CheckButton
var sound_toggle: CheckButton
var settings_status: Label
var transition: Tween
var margin: MarginContainer
var current_page: Control
var font_sizes: Dictionary = {}
var content: VBoxContainer
var home: VBoxContainer
var module_buttons: Array[Button] = []
var home_cards: Array[HomeCard] = []
var selected_module := -1
var last_back_to_home := -BACK_REPEAT_MS
var scroller: ScrollContainer
var touch_scroll=preload("res://scripts/ui/touch_scroll.gd").new()
var prize_panel:PanelContainer
var organic_daily:Button
var pastel_theme:Theme
var reminder_timer:Timer
const Emblem=preload("res://modules/adventure/emblem.gd")

func _ready() -> void:
	preferences.load_preferences()
	Words.install()
	TranslationServer.set_locale(preferences.locale)
	progress.load_progress()
	if progress.path.is_empty():
		notebook.path = ""
	elif progress.path != "user://progress.cfg" and notebook.path == "user://lab_notebook.cfg":
		notebook.path = progress.path + ".notebook"
	notebook.load_drafts()
	notebook_timer = Timer.new()
	notebook_timer.one_shot = true
	notebook_timer.wait_time = 0.25
	notebook_timer.timeout.connect(_save_notebook)
	add_child(notebook_timer)
	background = ColorRect.new()
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	backdrop = LabBackdrop.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	add_child(margin)
	scroller = ScrollContainer.new()
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.scroll_deadzone = 8
	margin.add_child(scroller)
	reward_notice = RewardNotice.new()
	margin.add_child(reward_notice)
	sound_player = AudioStreamPlayer.new()
	sound_player.volume_db = -4.0
	add_child(sound_player)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroller.add_child(center)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 18)
	center.add_child(content)
	home = VBoxContainer.new()
	home.add_theme_constant_override("separation", 14)
	content.add_child(home)
	adventure.hide()
	content.add_child(adventure)
	adventure.setup(self)
	_build_home()
	_build_settings()
	builder = Builder.new()
	builder.solved = progress.solved_missions()
	builder.saved_boards = notebook.boards
	builder.hide()
	builder.back_requested.connect(_go_back)
	builder.board_changed.connect(_record_board)
	builder.board_opened.connect(_bookmark_board)
	builder.mission_completed.connect(_record_activity.bind(1))
	builder.answer_checked.connect(_play_feedback)
	content.add_child(builder)
	chemistry_lab = ChemistryLab.new()
	chemistry_lab.hide()
	chemistry_lab.back_requested.connect(show_home)
	chemistry_lab.reaction_completed.connect(_record_activity.bind(Progress.LAB, 1))
	chemistry_lab.answer_checked.connect(_play_feedback)
	content.add_child(chemistry_lab)
	detective = Detective.new()
	detective.hide()
	detective.back_requested.connect(show_home)
	detective.level_completed.connect(_record_activity.bind(Progress.DETECTIVE, 1))
	detective.answer_checked.connect(_play_feedback)
	content.add_child(detective)
	challenge = Challenge.new()
	challenge.hide()
	challenge.back_requested.connect(show_home)
	challenge.round_completed.connect(_record_timed)
	challenge.answer_checked.connect(_play_feedback)
	content.add_child(challenge)
	investigation = Investigation.new()
	investigation.hide()
	investigation.back_requested.connect(show_home)
	investigation.reaction_requested.connect(_open_reaction)
	investigation.workshop_requested.connect(_open_linked_workshop.bind("but_2_ene"))
	investigation.step_changed.connect(_record_case_step)
	investigation.notes_changed.connect(_record_case_notes)
	investigation.completed.connect(_record_activity.bind(Progress.DOSSIER, 1))
	investigation.answer_checked.connect(_play_feedback)
	content.add_child(investigation)
	hydrogenation = HydrogenationPage.new()
	hydrogenation.hide()
	hydrogenation.back_requested.connect(_go_back)
	hydrogenation.answer_checked.connect(_play_feedback)
	content.add_child(hydrogenation)
	pairs.hide()
	pairs.back_requested.connect(show_home)
	pairs.matched.connect(_play_feedback)
	pairs.round_won.connect(func(n):
		progress.activity(Catalog.ORGANIC,"pairs",rank).ratings[n-1]=1
		progress.adventure.pairs_best=maxi(progress.adventure.get("pairs_best",0),n)
		progress.save_adventure()
		adventure.collect_prizes()
	)
	content.add_child(pairs)
	topic_quiz.hide()
	topic_quiz.records = progress.school
	topic_quiz.back_requested.connect(_leave_quiz)
	topic_quiz.course_finished.connect(_save_course_score)
	topic_quiz.answered.connect(_play_feedback)
	content.add_child(topic_quiz)
	atlas = MoleculeAtlas.new()
	atlas.hide()
	atlas.back_requested.connect(show_home)
	atlas.workshop_requested.connect(_open_linked_workshop)
	content.add_child(atlas)
	progress_page = ProgressPage.new()
	progress_page.hide()
	progress_page.back_requested.connect(show_home)
	content.add_child(progress_page)
	_refresh_progress()
	_setup_course_style()
	_import_records()
	adventure.collect_prizes(false)
	reminder_timer=Timer.new()
	reminder_timer.wait_time=60
	reminder_timer.timeout.connect(adventure.remind)
	add_child(reminder_timer)
	reminder_timer.start()
	adventure.remind.call_deferred()
	touch_scroll.scroll=scroller
	add_child(touch_scroll)
	current_page = home
	_apply_text_size()
	_apply_palette()
	_apply_motion()
	resized.connect(_update_width)
	if OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available()):
		get_window().size_changed.connect(_fit_phone.call_deferred)
		_fit_phone()
	_update_width()
	if OS.has_feature("web"):
		# The Pages launcher lets visitors choose while WebAssembly downloads.
		match JavaScriptBridge.eval("window.organicLabRoute || ''", true):
			"inorganic": _domain(Catalog.INORGANIC)
			"organic": _domain(Catalog.ORGANIC)
			"school": _school()
			"settings": show_settings()

func _fit_phone():
	var window=get_window()
	var pixels=window.size
	if pixels.x<=0 or pixels.y<=0: return
	# With expand stretch a portrait reference height shrinks landscape controls.
	var reference=Vector2i(480,900)
	if pixels.x>pixels.y:
		reference=Vector2i(480,460)
	elif pixels.y<1.9*pixels.x:
		reference=Vector2i(420,720)
	if window.content_scale_size!=reference:
		window.content_scale_size=reference

func _setup_course_style():
	var pastel:Dictionary=LabTheme.PALETTES.light_academic.duplicate()
	pastel.merge({background=Color("ffdfd2"),surface=Color("fff6e5"),board=Color("e8e0ef"),border=Color.WHITE,ink=Color("534069"),muted=Color("675476"),highlight=Color("734d99"),primary=Color("267265"),action=Color("376c65"),radius=17},true)
	pastel_theme=LabTheme.create(pastel)
	adventure.theme=pastel_theme
	topic_quiz.theme=adventure.theme
	for i in topic_quiz.choices.size():
		var b=topic_quiz.choices[i]
		for mode in ["normal","hover","pressed","disabled"]:
			var box=adventure.style([4,3,2,1][i])
			if mode=="hover": box.bg_color=box.bg_color.lightened(.2)
			b.add_theme_stylebox_override(mode,box)
			b.add_theme_color_override("font_color" if mode=="normal" else "font_"+mode+"_color",Color("534069"))

func _import_records():
	if progress.path!="user://progress.cfg": return
	for g in range(10,13):
		for record in [["molecular_repair","records","repair_best"],["chemical_connect","best","connect_best"]]:
			var cfg=ConfigFile.new()
			var file="user://organic_%s_%s.cfg"%[record[0],Catalog.TIERS[g-10]]
			if cfg.load(file)==OK or cfg.load("user://%s_%d.cfg"%[record[0],g])==OK:
				_game_stats(record[0],cfg.get_value("game","state",{}).get(record[1],{}),g-10)
				var count=cfg.get_value("game","state",{}).get(record[1],{}).size()
				progress.adventure[record[2]]=maxi(progress.adventure.get(record[2],0),count)

func prize_notice(title,detail,icon,count):
	if is_instance_valid(prize_panel):
		prize_panel.hide()
		prize_panel.queue_free()
	prize_panel=PanelContainer.new()
	prize_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	prize_panel.add_theme_stylebox_override("panel",adventure.style(5))
	add_child(prize_panel)
	prize_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	prize_panel.grow_horizontal=Control.GROW_DIRECTION_BOTH
	prize_panel.custom_minimum_size=Vector2(minf(340,size.x-32),86)
	prize_panel.position.y=12
	var line=HBoxContainer.new()
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	prize_panel.add_child(line)
	var medal=Emblem.new()
	medal.count=count
	medal.badge=icon
	medal.motion=not preferences.reduced_motion
	medal.celebrate=true
	medal.custom_minimum_size.x=68
	line.add_child(medal)
	var text=adventure.label_for(title+"\n"+detail,15,line)
	text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var tween=prize_panel.create_tween()
	if medal.motion:
		prize_panel.modulate.a=0
		tween.tween_property(prize_panel,"modulate:a",1.0,.16)
	tween.tween_interval(4)
	if medal.motion: tween.tween_property(prize_panel,"modulate:a",0.0,.22)
	tween.tween_callback(prize_panel.queue_free)

func _update_width() -> void:
	if is_instance_valid(content):
		var insets := Vector4(24, 24, 24, 24)
		if OS.has_feature("android") or OS.has_feature("ios"):
			var safe := DisplayServer.get_display_safe_area()
			var window := Vector2(DisplayServer.window_get_size())
			if window.x > 0 and window.y > 0 and safe.has_area():
				var scale_factor := size / window
				insets.x += safe.position.x * scale_factor.x
				insets.y += safe.position.y * scale_factor.y
				insets.z += maxf(0, window.x - safe.end.x) * scale_factor.x
				insets.w += maxf(0, window.y - safe.end.y) * scale_factor.y
		for pair in [["left", insets.x], ["top", insets.y], ["right", insets.z], ["bottom", insets.w]]:
			margin.add_theme_constant_override("margin_" + pair[0], int(pair[1]))
		content.custom_minimum_size.x = minf(900.0 if current_page == home else 520.0, maxf(100.0, size.x - insets.x - insets.z - 12))
		var compact := content.custom_minimum_size.x < 350.0
		var available_height := size.y - insets.y - insets.w
		hero_art.custom_minimum_size = Vector2(58 if compact else 68, 62 if compact else 70)
		_fit_chooser(available_height)
		builder.fit_board(available_height)

const COURSES := {
	7: ["Atomul și substanțele", "Fenomene, amestecuri, sistemul periodic, valență și legături."],
	8: ["Reacții și soluții", "Ecuații, moli, oxizi, acizi, baze, săruri și partea de masă."],
	9: ["Ioni, metale și nemetale", "Disociere, precipitare, oxidare, aliaje și duritatea apei."],
	10: ["Pregătire pentru organică", "Aplică noțiunile despre legături, geometrie și moli la compușii carbonului."],
	11: ["Hidrocarburi și derivați", "Denumiri, izomerie, adiție și grupe funcționale."],
	12: ["Biomolecule și polimeri", "Aminoacizi, proteine, glucide, grăsimi și macromolecule."]
}
var organic := VBoxContainer.new()
var chooser := VBoxContainer.new()
var grade_titles: Array[Label] = []
var grade_art: Array[Control] = []
var chooser_title: Label

func _fit_chooser(height: float) -> void:
	var space := clampf((height - 590.0) / 420.0, 0.0, 1.0)
	home.custom_minimum_size.y = height
	course_detail.visible = height > 740
	for card in play_menu.get_children():
		card.subtitle.visible = true
	play_menu.add_theme_constant_override("separation", 8 if height < 650 else 14)
	chooser.add_theme_constant_override("separation", roundi(14 + 16 * space))
	course_action.custom_minimum_size.y = roundf(56 + 20 * space)
	for choice in grade_buttons:
		choice.custom_minimum_size.y = roundf(50 + 34 * space)
	var room := space * clampf((content.custom_minimum_size.x - 290) / 145, 0, 1.5)
	for title in grade_titles:
		font_sizes[title] = roundi(22 + 10 * room)
		title.add_theme_font_size_override("font_size", font_sizes[title] + (3 if preferences.large_text else 0))
	for art in grade_art:
		var factor := 1.0 + 1.45 * room
		art.custom_minimum_size = Vector2(58, 54) * factor
		art.queue_redraw()
	font_sizes[chooser_title] = roundi(28 + 10 * space)
	chooser_title.add_theme_font_size_override("font_size", font_sizes[chooser_title] + (3 if preferences.large_text else 0))

var grade_buttons: Array[Button] = []
var course_action: Button
var course_title: Label
var course_detail: Label
var active_grade := 0
var domain := ""
var rank := 0
var landing := VBoxContainer.new()
var sections: Array[Button]=[]
var difficulty_picker:OptionButton

const ORGANIC_TINT := Color("ded5ff")
const INORGANIC_TINT := Color("a9f2df")
const SCHOOL_TINT := Color("ffe4a8")

func _grade_group(title: String, detail: String, names: Array, group: ButtonGroup) -> void:
	var upper := grade_buttons.size() > 0
	var ink := Color("392761") if upper else Color("103e44")
	var tint := ORGANIC_TINT if upper else INORGANIC_TINT
	var panel := PanelContainer.new()
	var surface := LabTheme.panel(tint, tint, 24)
	surface.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", surface)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chooser.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	var heading := HBoxContainer.new()
	heading.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(heading)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	heading.add_child(copy)
	var heading_label := _label(title, 22)
	grade_titles.append(heading_label)
	for label in [_label(detail, 13), heading_label]:
		label.add_theme_color_override("font_color", ink)
		copy.add_child(label)
	var art := Control.new()
	art.custom_minimum_size = Vector2(58, 54)
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	art.draw.connect(_draw_course.bind(art, upper, ink))
	grade_art.append(art)
	heading.add_child(art)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	var normal := LabTheme.panel(Color(1,1,1,0.66), Color.TRANSPARENT, 14)
	normal.set_content_margin_all(4)
	var selected := normal.duplicate() as StyleBoxFlat
	selected.bg_color = ink
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color.WHITE
	for numeral in names:
		var choice := _button(numeral)
		choice.custom_minimum_size.y = 50
		font_sizes[choice] = 18
		choice.add_theme_stylebox_override("normal", normal)
		choice.add_theme_stylebox_override("hover", hover)
		choice.add_theme_stylebox_override("pressed", selected)
		choice.add_theme_stylebox_override("hover_pressed", selected)
		for state in ["font_color","font_hover_color","font_focus_color"]:
			choice.add_theme_color_override(state, ink)
		for state in ["font_pressed_color","font_hover_pressed_color"]:
			choice.add_theme_color_override(state, Color.WHITE)
		choice.toggle_mode = true
		choice.button_group = group
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.pressed.connect(_select_grade.bind(7 + grade_buttons.size()))
		choice.accessibility_name = "Clasa a %s-a" % numeral
		row.add_child(choice)
		grade_buttons.append(choice)

func _draw_course(art: Control, upper: bool, ink: Color) -> void:
	art.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * art.custom_minimum_size.x / 58.0)
	art.draw_circle(Vector2(29,27), 26, Color(1,1,1,0.48), true, -1, true)
	if upper:
		var points := [Vector2(9,32),Vector2(24,20),Vector2(40,32),Vector2(50,13),Vector2(25,44)]
		for pair in [[0,1],[1,2],[2,3],[2,4]]:
			art.draw_line(points[pair[0]],points[pair[1]],ink,3,true)
		for i in points.size():
			var radius := 8 if i in [1,2] else 5
			art.draw_circle(points[i],radius,ink,true,-1,true)
			art.draw_circle(points[i],radius-2,Color("a18aff") if radius==8 else Color.WHITE,true,-1,true)
	else:
		var outline := PackedVector2Array([Vector2(23,10),Vector2(23,23),Vector2(12,41),Vector2(46,41),Vector2(35,23),Vector2(35,10)])
		art.draw_colored_polygon(PackedVector2Array([Vector2(19,29),Vector2(38,28),Vector2(46,41),Vector2(12,41)]),Color("32cfac"))
		art.draw_polyline(outline,ink,2.5,true)
		art.draw_line(Vector2(19,10),Vector2(39,10),ink,3,true)
		for point in [Vector2(27,34),Vector2(31,25),Vector2(44,16)]:
			art.draw_circle(point,2,ink,true,-1,true)

func _select_grade(grade: int) -> void:
	active_grade = grade
	if domain==Catalog.SCHOOL and progress.school.get("last_grade",0)!=grade:
		progress.school.last_grade=grade
		progress.save_adventure()
	grade_buttons[grade - 7].button_pressed = true
	course_action.disabled = false

func _enter_course():
	if domain!=Catalog.SCHOOL or active_grade==0: return
	adventure.select_course(active_grade)
	_navigate(adventure)
	adventure.route_modules()

func _landing():
	domain=""
	organic.hide()
	chooser.hide()
	landing.show()
	show_home()
	scroller.scroll_vertical=0

func _school():
	domain=Catalog.SCHOOL
	landing.hide()
	organic.hide()
	chooser.show()
	_select_grade(clampi(progress.school.get("last_grade",7),7,12))
	show_home()
	scroller.scroll_vertical=0

func _domain(id:String):
	domain=id
	rank=clampi(progress.adventure.get("rank_"+domain,0),0,2)
	landing.hide()
	chooser.hide()
	organic.visible=id==Catalog.ORGANIC
	adventure.select_domain(id,rank)
	if organic.visible:
		_set_builder_rank()
		difficulty_picker.select(rank)
		course_title.text="Chimie organică"
		course_detail.text=Catalog.GUIDES[rank]
		show_home()
	else:
		_navigate(adventure)
		adventure.map_page()
	scroller.scroll_vertical=0

func change_rank(value:int):
	progress.adventure["rank_"+domain]=value
	progress.save_adventure()
	_domain(domain)

func _section(title:String,detail:String,action:Callable,glyph:int,school_level:=""):
	var card=_home_card(title,detail,glyph)
	card.pressed.connect(action)
	card.size_flags_vertical=Control.SIZE_EXPAND_FILL
	landing.add_child(card)
	var tint := SCHOOL_TINT
	var ink := Color("55391b")
	if glyph==LabGlyph.Glyph.MOLECULE:
		tint=ORGANIC_TINT
		ink=Color("392761")
	elif glyph==LabGlyph.Glyph.FLASK:
		tint=INORGANIC_TINT
		ink=Color("103e44")
	for state in ["normal","hover","pressed","hover_pressed"]:
		var fill := tint.lightened(.1) if state=="hover" else tint if state=="normal" else tint.darkened(.08)
		card.add_theme_stylebox_override(state,LabTheme.panel(fill,fill,24))
	card.headline.add_theme_color_override("font_color",ink)
	card.subtitle.add_theme_color_override("font_color",ink)
	if not school_level.is_empty():
		var tag=_label(school_level,13)
		tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
		tag.autowrap_mode=TextServer.AUTOWRAP_OFF
		tag.add_theme_color_override("font_color",ink)
		tag.position=Vector2(16,10)
		card.add_child(tag)
		card.padding.add_theme_constant_override("margin_top",34)
	for edge in ["left","right"]:
		card.padding.add_theme_constant_override("margin_"+edge,16)
	var art=Control.new()
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	art.custom_minimum_size=Vector2(54,52)
	art.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	if glyph==LabGlyph.Glyph.ATLAS:
		art.draw.connect(_school_icon.bind(art))
	else:
		art.draw.connect(_draw_course.bind(art,glyph==LabGlyph.Glyph.MOLECULE,ink))
	var layout=card.symbol.get_parent()
	card.symbol.hide()
	layout.add_child(art)
	layout.add_theme_constant_override("separation",6)
	sections.append(card)

func _school_icon(art:Control):
	art.draw_circle(Vector2(27,26),24,Color(1,1,1,.48),true,-1,true)
	var ink=Color("55391b")
	art.draw_style_box(LabTheme.panel(Color.WHITE,ink,4),Rect2(13,9,28,35))
	for i in 3:
		var pos=Vector2(17,17+i*9)
		art.draw_polyline(PackedVector2Array([pos,pos+Vector2(2,2),pos+Vector2(6,-3)]),Color("218476"),2,true)
		art.draw_line(pos+Vector2(9,0),pos+Vector2(19,0),ink,2,true)

func begin_stage(unit:int,step:int):
	topic_quiz.open_set(active_grade,unit,step)
	_navigate(topic_quiz)

func _leave_quiz() -> void:
	_navigate(adventure)
	adventure.route(topic_quiz.picker.selected)

func _save_course_score(_grade: int, score: int) -> void:
	var key := topic_quiz.record_key()
	progress.school["cycle_"+key]=progress.school.get("cycle_"+key,0)+1
	if score > progress.school.get(key, -1):
		progress.school[key] = score
		topic_quiz.refresh_records()
	progress.school["errors_"+key]=topic_quiz.mistakes.duplicate()
	progress.save_adventure()
	adventure.collect_prizes()

func _build_home() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	home.add_child(bar)
	var mark := LabGlyph.new()
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_child(mark)
	var brand := _label("Organic Lab", 20)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(brand)
	settings_button = _button("Setări")
	settings_button.theme_type_variation = &"HeaderButton"
	settings_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	settings_button.custom_minimum_size.y = 48
	settings_button.pressed.connect(show_settings)
	bar.add_child(settings_button)
	home.add_child(landing)
	landing.size_flags_vertical=Control.SIZE_EXPAND_FILL
	landing.add_theme_constant_override("separation",16)
	landing.add_child(_label("Explorează chimia",28))
	_section("Chimie Anorganică","Elemente, ioni și calcule",_domain.bind(Catalog.INORGANIC),LabGlyph.Glyph.FLASK,"Gimnaziu")
	_section("Chimie Organică","Molecule, izomeri și reacții",_domain.bind(Catalog.ORGANIC),LabGlyph.Glyph.MOLECULE,"Liceu")
	_section("Teste și pregătire școlară","Clasele VII–XII · exerciții și teste",_school,LabGlyph.Glyph.ATLAS)
	chooser.hide()
	chooser.add_theme_constant_override("separation", 14)
	chooser.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home.add_child(chooser)
	chooser_title = _label("Alege clasa", 28)
	chooser.add_child(chooser_title)
	var back=_button("‹  Înapoi")
	back.pressed.connect(_landing)
	chooser.add_child(back)
	var grades_group := ButtonGroup.new()
	_grade_group("Anorganică", "GIMNAZIU", ["VII","VIII","IX"], grades_group)
	_grade_group("Organică", "LICEU", ["X","XI","XII"], grades_group)
	course_action = _button("Începe")
	course_action.disabled = true
	LabTheme.accent(course_action)
	course_action.pressed.connect(_enter_course)
	chooser.add_child(course_action)
	organic.add_theme_constant_override("separation", 12)
	organic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	home.add_child(organic)
	organic.hide()
	var heading := HBoxContainer.new()
	organic.add_child(heading)
	var change := _button("←")
	change.theme_type_variation = &"CompactButton"
	change.autowrap_mode = TextServer.AUTOWRAP_OFF
	change.custom_minimum_size = Vector2(52,48)
	change.tooltip_text = "Schimbă clasa"
	change.accessibility_name = change.tooltip_text
	change.pressed.connect(_landing)
	heading.add_child(change)
	course_title = _label("", 20)
	course_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	course_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	course_detail = _label("", 17, LabTheme.MUTED)
	heading.add_child(course_title)
	organic.add_child(course_detail)
	difficulty_picker=adventure.rank_picker(organic)
	organic_daily=adventure.daily_button(organic,_organic_extra.bind("daily"))
	var links=HBoxContainer.new()
	organic.add_child(links)
	for item in [["Jurnal și trofee","journal"],["Personaj","dress"]]:
		var link=_button(item[0])
		link.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		link.pressed.connect(_organic_extra.bind(item[1]))
		links.add_child(link)
	for state in ["normal","pressed","hover","hover_pressed","disabled"]:
		organic_daily.remove_theme_stylebox_override(state)
	organic_daily.get_child(0).get_child(1).remove_theme_color_override("font_color")
	play_menu.add_theme_constant_override("separation", 12)
	play_menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	organic.add_child(play_menu)
	pair_button = _home_card("Perechi ascunse", "Potrivește cărțile.", LabGlyph.Glyph.ATLAS)
	pair_button.pressed.connect(func(): pairs.start(rank); _navigate(pairs))
	_style_game(pair_button, "ded5ff")
	var missions := _home_card("Fabrica de molecule", "Leagă atomii între ei.", LabGlyph.Glyph.MOLECULE)
	missions.pressed.connect(_open_workbench.bind(true))
	_style_game(missions, "a9f2df")
	var connections := _home_card("Conexiuni chimice", "Unește perechile.", LabGlyph.Glyph.CONNECT)
	connections.pressed.connect(show_module.bind(Catalog.DETECTIVE_INDEX))
	_style_game(connections, "ffdcad")
	var lab := _home_card("Repară moleculele", "Refă structura.", LabGlyph.Glyph.FLASK)
	lab.pressed.connect(show_module.bind(Catalog.LAB_INDEX))
	_style_game(lab, "bfdefe")
	module_buttons.assign([missions, lab, connections])
	tests_button = _button("Teste și pregătire școlară")
	tests_button.pressed.connect(_school)
	organic.add_child(tests_button)

func _organic_extra(which):
	_navigate(adventure)
	adventure.call(which)

func _style_game(card: HomeCard, tint: String) -> void:
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	play_menu.add_child(card)
	var layout := card.symbol.get_parent()
	card.symbol.hide()
	var icon := Control.new() if card.glyph != LabGlyph.Glyph.FLASK else LabBackdrop.new()
	if card.glyph == LabGlyph.Glyph.FLASK:
		hero_art = icon
		hero_art.hero = true
		hero_art.set_home_animation(preferences.home_animation)
	else:
		icon.draw.connect(_draw_game.bind(icon, card.glyph))
	icon.custom_minimum_size = Vector2(68,70)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(icon)
	layout.move_child(icon, 0)
	card.set_meta("accent",Color(tint))

func _set_builder_rank():
	var record=progress.activity(Catalog.ORGANIC,"builder",rank)
	var completed={}
	for i in Progress.Validator.TARGETS.size():
		var id=Progress.Validator.TARGETS[i].id
		if record.ratings.has(id): completed[i]=true
	builder.set_rank(rank,completed,notebook.boards if rank==0 else record.sessions)

func _refresh_games():
	var solved=progress.activity(Catalog.ORGANIC,"builder",rank).ratings.size()
	var pairs_done=progress.activity(Catalog.ORGANIC,"pairs",rank).ratings.size()
	var results=[[pairs_done,pairs_done,10],[solved,solved,10]]
	for game in ["chemical_connect","molecular_repair"]:
		var values=progress.activity(Catalog.ORGANIC,game,rank).get("summary",[0,0])
		var repair=game=="molecular_repair"
		var finished=int(values[0]/8.0) if repair else values[0]
		results.append([finished,values[1],240 if repair else 30])
	for i in 4:
		var card=play_menu.get_child(i)
		var r=results[i]
		var skill=Catalog.PAIR_TOPICS[rank] if i==0 else Catalog.ORGANIC_SKILLS[i-1]
		card.detail=Words.say(skill)+"\n"+"Niveluri %d/10   ★ %d/%d"%r
		card.refresh_copy()

func _game_stats(key,records,difficulty):
	var total=0
	for row in records.values(): total+=row.stars
	var finished=records.size()
	if key.begins_with("molecular_repair"):
		finished=0
		for level in 10:
			var complete=true
			for i in 8:
				if not records.has(level*8+i): complete=false
			if complete: finished+=8
	var result=progress.activity(Catalog.ORGANIC,key,difficulty)
	result.summary=[finished,total]
	for mission in records: result.ratings[mission]=records[mission].stars

func _draw_game(icon: Control, glyph: int) -> void:
	var ink=Color("112332")
	var mint=Color("65eac6")
	var lilac=Color("b4a2ff")
	var sky=Color("79cdff")
	icon.draw_circle(Vector2(34,35),33,Color("183543"))
	icon.draw_arc(Vector2(34,35),32,-2.8,1.6,48,Color("376071"),1.5,true)
	if glyph==LabGlyph.Glyph.ATLAS:
		for i in 2:
			icon.draw_set_transform(Vector2(23+20*i,34+i*4),-.26 if i==0 else .18)
			var paper=LabTheme.panel(lilac if i==0 else mint,ink,6)
			icon.draw_style_box(paper,Rect2(-15,-21,30,42))
			icon.draw_rect(Rect2(-9,-14,18,2),Color(ink,.45))
			icon.draw_string(ThemeDB.fallback_font,Vector2(-14,5),"C" if i==0 else "H",HORIZONTAL_ALIGNMENT_CENTER,28,17,ink)
			icon.draw_circle(Vector2(8,14),2,ink)
	elif glyph==LabGlyph.Glyph.MOLECULE:
		var center=Vector2(32,36)
		var atoms=[Vector2(16,18),Vector2(53,24),Vector2(17,52),Vector2(48,54)]
		for point in atoms:
			icon.draw_line(center,point,Color("92aec7"),5,true)
			icon.draw_line(center,point,Color.WHITE,1.5,true)
		for point in atoms: _sphere(icon,point,7,sky)
		_sphere(icon,center,12,mint)
	else:
		for i in 3:
			var a=Vector2(15,17+18*i)
			var b=Vector2(53,17+18*[1,2,0][i])
			var color=[mint,lilac,sky][i]
			icon.draw_line(a,b,ink,7,true)
			icon.draw_line(a,b,color,3,true)
			for point in [a,b]: _sphere(icon,point,7,color)

func _sphere(icon:Control,point:Vector2,r:float,color:Color):
	icon.draw_circle(point,r+1,Color("10212b"),true,-1,true)
	icon.draw_circle(point,r,color.darkened(.4),true,-1,true)
	icon.draw_circle(point-Vector2.ONE*r*.15,r*.81,color,true,-1,true)
	icon.draw_circle(point-Vector2.ONE*r*.35,r*.27,Color.WHITE,true,-1,true)

func _home_card(heading: String, detail: String, glyph: int, tall := false, featured := false) -> HomeCard:
	var card := HomeCard.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.heading = heading
	card.detail = detail
	card.glyph = glyph
	card.tall = tall
	card.featured = featured
	home_cards.append(card)
	return card

func _label(value: String, font_size: int, color: Color = LabTheme.INK) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	LabTheme.label_color(label, color)
	font_sizes[label] = font_size
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 56
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	font_sizes[button] = 16
	return button

func _build_settings() -> void:
	settings_page = VBoxContainer.new()
	settings_page.add_theme_constant_override("separation", 18)
	settings_page.hide()
	content.add_child(settings_page)
	settings_back = _button("← Înapoi la meniu")
	settings_back.pressed.connect(_go_back)
	settings_page.add_child(settings_back)
	settings_page.add_child(_label("Setări", 32))
	var appearance := PanelContainer.new()
	appearance.theme_type_variation = &"MissionPanel"
	settings_page.add_child(appearance)
	var options := VBoxContainer.new()
	options.add_theme_constant_override("separation", 9)
	appearance.add_child(options)
	options.add_child(_label("Aspect", 19, LabTheme.CYAN))
	options.add_child(_label("Temă", 14, LabTheme.MUTED))
	palette_picker = _settings_picker(options)
	_refresh_palette_choices()
	palette_picker.item_selected.connect(func(index: int): _set_palette(palette_picker.get_item_id(index)))
	var swatches := HBoxContainer.new()
	swatches.add_theme_constant_override("separation", 4)
	options.add_child(swatches)
	for _index in 5:
		var swatch := ColorRect.new()
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		swatch.custom_minimum_size.y = 19
		swatches.add_child(swatch)
		palette_preview.append(swatch)
	var animation_row := HBoxContainer.new()
	animation_row.add_theme_constant_override("separation", 10)
	options.add_child(animation_row)
	var animation_options := VBoxContainer.new()
	animation_options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	animation_options.alignment = BoxContainer.ALIGNMENT_CENTER
	animation_row.add_child(animation_options)
	animation_options.add_child(_label("Animație în meniu", 14, LabTheme.MUTED))
	animation_picker = _settings_picker(animation_options)
	animation_picker.fit_to_longest_item = false
	_refresh_animation_choices()
	animation_picker.item_selected.connect(_set_home_animation)
	animation_preview = LabBackdrop.new()
	animation_preview.hero = true
	animation_preview.custom_minimum_size = Vector2(78, 76)
	animation_preview.set_home_animation(preferences.home_animation)
	animation_row.add_child(animation_preview)
	var controls := PanelContainer.new()
	controls.theme_type_variation = &"MissionPanel"
	settings_page.add_child(controls)
	var adjustments := VBoxContainer.new()
	adjustments.add_theme_constant_override("separation", 8)
	controls.add_child(adjustments)
	adjustments.add_child(_label("Limbă", 19, LabTheme.CYAN))
	language_picker = _settings_picker(adjustments)
	for name in ["Română", "English", "Русский"]:
		language_picker.add_item(name)
	language_picker.select(Preferences.LOCALES.find(preferences.locale))
	language_picker.item_selected.connect(_set_language)
	adjustments.add_child(_label("Accesibilitate", 19, LabTheme.CYAN))
	motion_toggle = CheckButton.new()
	motion_toggle.text = "Animații reduse"
	motion_toggle.custom_minimum_size.y = 60
	motion_toggle.set_pressed_no_signal(preferences.reduced_motion)
	motion_toggle.toggled.connect(_set_motion)
	font_sizes[motion_toggle] = 16
	adjustments.add_child(motion_toggle)
	text_toggle = CheckButton.new()
	text_toggle.text = "Text mai mare"
	text_toggle.custom_minimum_size.y = 60
	text_toggle.set_pressed_no_signal(preferences.large_text)
	text_toggle.toggled.connect(_set_large_text)
	font_sizes[text_toggle] = 16
	adjustments.add_child(text_toggle)
	sound_toggle = CheckButton.new()
	sound_toggle.text = "Sunete de joc"
	sound_toggle.custom_minimum_size.y = 60
	sound_toggle.set_pressed_no_signal(preferences.sound_enabled)
	sound_toggle.toggled.connect(_set_sound)
	font_sizes[sound_toggle] = 16
	adjustments.add_child(sound_toggle)
	settings_page.add_child(_label("Preferințele se păstrează pe acest dispozitiv. Jocul funcționează fără cont și fără internet.", 16, LabTheme.MUTED))
	settings_status = _label("", 14, LabTheme.CYAN)
	if preferences.last_error != OK:
		settings_status.text = "Preferințele nu au putut fi citite. Folosim valorile implicite."
	settings_page.add_child(settings_status)

func _settings_picker(parent: Control) -> OptionButton:
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = 48
	font_sizes[picker] = 15
	parent.add_child(picker)
	return picker

func _refresh_palette_choices() -> void:
	palette_picker.clear()
	for index in [3, 4, 5, 6, 0, 1, 2, 7, 8, 9, 10]:
		var colors: Dictionary = LabTheme.PALETTES[Preferences.PALETTES[index]]
		var swatch := Image.create_empty(18, 18, false, Image.FORMAT_RGBA8)
		swatch.fill(colors.primary)
		swatch.fill_rect(Rect2i(9, 0, 9, 18), colors.highlight)
		palette_picker.add_icon_item(ImageTexture.create_from_image(swatch), Words.say(colors.name), index)
	palette_picker.select(palette_picker.get_item_index(Preferences.PALETTES.find(preferences.palette)))

func _set_palette(index: int) -> void:
	preferences.palette = Preferences.PALETTES[index]
	_apply_palette()
	_save_preferences()

func _refresh_animation_choices() -> void:
	animation_picker.clear()
	for id: String in Preferences.HOME_ANIMATIONS:
		animation_picker.add_item(Words.say(Preferences.HOME_ANIMATIONS[id]))
		animation_picker.set_item_metadata(animation_picker.item_count - 1, id)
	animation_picker.select(Preferences.HOME_ANIMATIONS.keys().find(preferences.home_animation))

func _set_home_animation(index: int) -> void:
	preferences.home_animation = animation_picker.get_item_metadata(index)
	hero_art.set_home_animation(preferences.home_animation)
	animation_preview.set_home_animation(preferences.home_animation)
	_save_preferences()

func _apply_palette() -> void:
	var palette: Dictionary = LabTheme.PALETTES[preferences.palette]
	background.color = palette.background
	theme = LabTheme.create(palette)
	for card in play_menu.get_children():
		var accent:Color=card.get_meta("accent")
		for state in ["normal","hover","pressed"]:
			var amount=0.05 if state=="normal" else 0.14
			card.add_theme_stylebox_override(state,LabTheme.panel(palette.surface.lerp(accent,amount),palette.border,16))
		card.subtitle.add_theme_color_override("font_color",palette.primary)
		card.headline.add_theme_color_override("font_color",palette.get("ink",LabTheme.INK))
	backdrop.apply_palette(palette)
	hero_art.apply_palette(palette)
	animation_preview.apply_palette(palette)
	var preview_colors := [palette.background, palette.surface, palette.board, palette.primary, palette.highlight]
	for index in palette_preview.size():
		palette_preview[index].color = preview_colors[index]
	if is_instance_valid(builder):
		builder.apply_palette(palette)
	investigation.apply_palette(palette)
	hydrogenation.apply_palette(palette)
	atlas.apply_palette(palette)

func _set_language(index: int) -> void:
	preferences.locale = Preferences.LOCALES[index]
	TranslationServer.set_locale(preferences.locale)
	_refresh_palette_choices()
	_refresh_animation_choices()
	builder.refresh_language()
	challenge.refresh_language()
	investigation.refresh_language()
	hydrogenation.refresh_language()
	atlas.refresh_language()
	for card in home_cards:
		card.refresh_copy()
	_refresh_progress()
	_save_preferences()

func _apply_motion() -> void:
	backdrop.set_motion(not preferences.reduced_motion)
	hero_art.set_motion(not preferences.reduced_motion)
	animation_preview.set_motion(not preferences.reduced_motion)
	for card in home_cards:
		card.set_motion(not preferences.reduced_motion)
	builder.set_motion(not preferences.reduced_motion)
	chemistry_lab.set_motion(not preferences.reduced_motion)
	detective.set_motion(not preferences.reduced_motion)
	hydrogenation.set_motion(not preferences.reduced_motion)
	pairs.motion = not preferences.reduced_motion
	adventure.update_flames()
	reward_notice.motion = not preferences.reduced_motion

func _set_motion(enabled: bool) -> void:
	preferences.reduced_motion = enabled
	_apply_motion()
	if enabled and transition and transition.is_running():
		transition.kill()
		current_page.modulate.a = 1.0
	_save_preferences()

func _set_large_text(enabled: bool) -> void:
	preferences.large_text = enabled
	_apply_text_size()
	_save_preferences()

func _set_sound(enabled: bool) -> void:
	preferences.sound_enabled = enabled
	if not enabled:
		sound_player.stop()
	_save_preferences()

func _play_feedback(correct: bool) -> void:
	_play_sound(CORRECT_SOUND if correct else RETRY_SOUND)

func _play_sound(sound: AudioStream) -> void:
	if preferences.sound_enabled:
		sound_player.stream = sound
		if DisplayServer.get_name() != "headless":
			sound_player.play()

func _apply_text_size() -> void:
	for control: Control in font_sizes:
		control.add_theme_font_size_override("font_size", int(font_sizes[control]) + (3 if preferences.large_text else 0))
	for card in home_cards:
		card.apply_text_size(preferences.large_text)
		card.subtitle.add_theme_font_size_override("font_size",15 if preferences.large_text else 14)
	if is_instance_valid(builder):
		builder.apply_text_size(preferences.large_text)
	if is_instance_valid(chemistry_lab):
		chemistry_lab.apply_text_size(preferences.large_text)
	if is_instance_valid(detective):
		detective.apply_text_size(preferences.large_text)
	if is_instance_valid(challenge):
		challenge.apply_text_size(preferences.large_text)
	if is_instance_valid(progress_page):
		progress_page.apply_text_size(preferences.large_text)
	investigation.apply_text_size(preferences.large_text or investigation.presentation)
	hydrogenation.apply_text_size(preferences.large_text)
	atlas.apply_text_size(preferences.large_text)
	pairs.apply_text_size(preferences.large_text)
	topic_quiz.apply_text_size(preferences.large_text)
	reward_notice.apply_text_size(preferences.large_text)

func _record_activity(activity: String, stars: int) -> void:
	if current_page==builder and activity==builder.board_id():
		progress.activity(Catalog.ORGANIC,"builder",builder.rank).ratings[activity]=1
		progress.save_adventure()
	if activity==Progress.LAB and not chemistry_lab.state.is_empty():
		_game_stats("molecular_repair",chemistry_lab.state.records,rank)
		progress.adventure.repair_best=maxi(progress.adventure.get("repair_best",0),chemistry_lab.state.records.size())
		progress.save_adventure()
	if activity==Progress.DETECTIVE and not detective.state.is_empty():
		_game_stats("chemical_connect",detective.state.best,rank)
		progress.adventure.connect_best=maxi(progress.adventure.get("connect_best",0),detective.state.best.size())
		progress.save_adventure()
	var previous_level := progress.level()
	var earned := progress.record(activity, stars)
	if earned > 0:
		var level := progress.level()
		reward_notice.show_award(earned, level if level > previous_level else 0)
	_refresh_progress()
	adventure.collect_prizes()

func _record_timed(score: int) -> void:
	_record_activity(Progress.TIMED, floori(score / 20.0))

func _refresh_progress() -> void:
	progress_page.refresh(progress)

func _save_preferences() -> void:
	var result: Error = preferences.save_preferences()
	settings_status.text = "Preferințe salvate." if result == OK else "Salvarea a eșuat. Preferințele se aplică doar acum."

func _open_investigation(demo: bool) -> void:
	selected_module = -1
	investigation.open_case(notebook.case_step, notebook.notes, demo)
	investigation.apply_text_size(preferences.large_text or demo)
	_navigate(investigation)
	if not demo:
		_bookmark("case")
		_save_notebook()

func _open_atlas() -> void:
	selected_module = -1
	_navigate(atlas)

func _open_linked_workshop(id: String) -> void:
	activity_return = current_page
	activity_scroll = scroller.scroll_vertical
	selected_module = -1
	builder.open_board(id)
	_navigate(builder)
	_bookmark_board(builder.board_id())

func _open_reaction() -> void:
	activity_return = current_page
	activity_scroll = scroller.scroll_vertical
	selected_module = -1
	hydrogenation.open_sample(1)
	_navigate(hydrogenation)

func _go_back() -> void:
	if current_page == topic_quiz:
		_leave_quiz()
		return
	if current_page == home and not landing.visible:
		_landing()
		return
	if current_page == adventure and not adventure.on_map:
		adventure.page_back.call()
		return
	if current_page==adventure and adventure.on_map:
		_landing()
		return
	if activity_return != null and current_page in [builder, hydrogenation]:
		var previous := activity_return
		activity_return = null
		_navigate(previous)
		_restore_activity_scroll.call_deferred(previous, activity_scroll)
	else:
		show_home()

func _restore_activity_scroll(page: Control, position: int) -> void:
	if current_page == page:
		scroller.scroll_vertical = position

func _continue_activity() -> void:
	if notebook.last_activity == "case":
		_open_investigation(false)
	elif notebook.last_activity.begins_with("board:"):
		builder.open_board(notebook.last_activity.trim_prefix("board:"))
		show_module(0)

func _bookmark_board(id: String) -> void:
	if current_page == builder and activity_return != investigation:
		_bookmark("board:" + id)

func _bookmark(activity: String) -> void:
	if notebook.last_activity != activity:
		notebook.last_activity = activity
		_mark_notebook_dirty()

func _record_board(id: String, snapshot: Dictionary) -> void:
	if builder.rank>0 and id!="sandbox":
		progress.activity(Catalog.ORGANIC,"builder",builder.rank).sessions[id]=snapshot
		ranked_draft_dirty=true
		notebook_timer.start()
		return
	notebook.boards[id] = snapshot
	_bookmark_board(id)
	_mark_notebook_dirty()

func _record_case_step(step: int) -> void:
	notebook.case_step = step
	_bookmark("case")
	_mark_notebook_dirty()

func _record_case_notes(notes: String) -> void:
	notebook.notes = notes
	_mark_notebook_dirty()

func _mark_notebook_dirty() -> void:
	notebook.dirty = true
	notebook_timer.start()

func _save_notebook() -> void:
	if ranked_draft_dirty:
		progress.save_adventure()
		ranked_draft_dirty=false
	notebook.save_pending()
	var storage_status := ""
	if notebook.read_error != OK or notebook.write_error != OK:
		storage_status = "Caietul nu a putut fi sincronizat cu stocarea locală."
	elif not notebook.path.is_empty():
		storage_status = "Salvat pe acest dispozitiv."
	investigation.set_save_status(storage_status)

func _navigate(page: Control) -> void:
	touch_scroll.stop()
	_save_notebook()
	reward_notice.dismiss()
	_play_sound(NAVIGATE_SOUND)
	if transition and transition.is_running():
		transition.kill()
	if current_page == home:
		home_origin = get_viewport().gui_get_focus_owner()
		home_scroll = scroller.scroll_vertical
	for screen in [home, settings_page, builder, chemistry_lab, detective, challenge, progress_page, investigation, hydrogenation, atlas, topic_quiz, pairs, adventure]:
		screen.hide()
		screen.modulate.a = 1.0
	current_page = page
	var junior=domain==Catalog.INORGANIC or (domain==Catalog.SCHOOL and active_grade<10)
	adventure.theme=pastel_theme if junior else null
	topic_quiz.theme=adventure.theme
	for b in topic_quiz.choices:
		if junior: continue
		for state in ["normal","pressed","hover","disabled"]:
			b.remove_theme_stylebox_override(state)
			b.remove_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color")
	if junior and page==topic_quiz: _setup_course_style()
	background.color = Color("ffdfd2") if junior and page in [adventure,topic_quiz] else LabTheme.PALETTES[preferences.palette].background
	_update_width()
	backdrop.set_active(page == home)
	scroller.follow_focus = page in [detective, challenge, progress_page, investigation, hydrogenation, atlas]
	page.show()
	scroller.scroll_vertical = 0
	if not preferences.reduced_motion:
		page.modulate.a = 0.20
		transition = create_tween()
		transition.tween_property(page, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func show_settings() -> void:
	selected_module = -1
	_navigate(settings_page)
	settings_back.grab_focus()

func show_progress() -> void:
	selected_module = -1
	progress.save_pending()
	_refresh_progress()
	_navigate(progress_page)
	progress_page.back_button.grab_focus()

func show_module(index: int) -> void:
	if index < 0 or index >= Catalog.MODULES.size():
		push_warning("Modul necunoscut: %d" % index)
		return
	selected_module = index
	if index == 0:
		_navigate(builder)
		_bookmark_board(builder.board_id())
		return
	if index == Catalog.LAB_INDEX:
		chemistry_lab.start(rank)
		_navigate(chemistry_lab)
		return
	if index == Catalog.DETECTIVE_INDEX:
		detective.start(rank)
		_navigate(detective)
		detective.back_button.grab_focus()
		return
	if index == Catalog.CHALLENGE_INDEX:
		_navigate(challenge)
		challenge.back_button.grab_focus()

func _open_workbench(mission_mode: bool) -> void:
	if mission_mode:
		builder.show_missions()
	else:
		builder.show_sandbox()
	show_module(0)

func show_home() -> void:
	var was_settings := current_page == settings_page
	activity_return = null
	if organic.visible: _refresh_games()
	_navigate(home)
	if is_instance_valid(home_origin) and home_origin.is_visible_in_tree() and home.is_ancestor_of(home_origin):
		home_origin.grab_focus()
		_restore_activity_scroll.call_deferred(home, home_scroll)
	elif selected_module >= 0 and selected_module < module_buttons.size() and module_buttons[selected_module].is_visible_in_tree():
		module_buttons[selected_module].grab_focus()
	selected_module = -1
	if was_settings:
		settings_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (current_page != home or not landing.visible):
		_go_back()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready(): adventure.remind()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(current_page) and (current_page != home or not landing.visible):
			last_back_to_home = Time.get_ticks_msec()
			_go_back()
		elif Time.get_ticks_msec() - last_back_to_home >= BACK_REPEAT_MS:
			_save_notebook()
			progress.save_pending()
			sound_player.stop()
			get_tree().quit()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_notebook()
		progress.save_pending()
		sound_player.stop()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(sound_player):
			sound_player.stop()
			_save_notebook()
		progress.save_pending()
