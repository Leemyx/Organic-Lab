extends VBoxContainer

const Backdrop = preload("res://scripts/ui/lab_backdrop.gd")
const LabSkin = preload("res://scripts/ui/lab_theme.gd")
const Words = preload("res://scripts/data/words.gd")
const Pref = preload("res://scripts/data/preferences.gd")
const Transfer = preload("res://scripts/data/transfer.gd")
const CATEGORIES = ["Aspect","Audio","Gameplay","Accesibilitate","General","Date și progres"]
var host
var prefs
var body = VBoxContainer.new()
var nav = GridContainer.new()
var category = 0
var music = AudioStreamPlayer.new()
var pending_volume_save=Timer.new()
var transfer = Transfer.new()
var browser_callback
var gallery
var sample_art
var theme_name
var animation_name
var summary_art

func setup(shell):
	host=shell
	prefs=host.preferences
	add_theme_constant_override("separation",12)
	add_child(music)
	pending_volume_save.one_shot=true
	pending_volume_save.wait_time=.15
	add_child(pending_volume_save)
	pending_volume_save.timeout.connect(host._save_preferences)
	host.settings_back=button(self,"← Înapoi la meniu",host._go_back)
	add_child(nav)
	nav.columns=3
	for i in CATEGORIES.size():
		var b=button(nav,CATEGORIES[i],select.bind(i))
		b.toggle_mode=true
		b.custom_minimum_size.y=76
		var icon=Control.new()
		icon.mouse_filter=MOUSE_FILTER_IGNORE
		icon.custom_minimum_size.y=26
		b.get_child(0).add_child(icon)
		b.get_child(0).move_child(icon,0)
		icon.draw.connect(draw_icon.bind(icon,i))
	host.settings_status=label(self,"",14)
	host.settings_status.visible=false
	add_child(body)
	body.add_theme_constant_override("separation",10)
	resized.connect(reflow)
	select(0)
	if prefs.last_error!=OK or host.progress.read_error!=OK or host.notebook.read_error!=OK or (OS.has_feature("web") and not OS.is_userfs_persistent()):
		status("Stocarea locală nu este disponibilă.")
	update_audio()

func draw_icon(icon,i):
	var c=LabSkin.PALETTES[prefs.palette].primary
	icon.draw_set_transform(icon.size/2)
	match i:
		0:
			icon.draw_arc(Vector2.ZERO,10,0,TAU,32,c,2,true)
			for pos in [Vector2(-5,0),Vector2(0,-5),Vector2(5,0)]: icon.draw_circle(pos,2,c)
		1:
			for x in 5:
				var a=Vector2(x*5-10,[4,9,6,11,4][x])
				icon.draw_line(a,Vector2(a.x,-a.y),c,3,true)
		2:
			icon.draw_polyline([Vector2(-7,-10),Vector2(10,0),Vector2(-7,10),Vector2(-7,-10)],c,2,true)
		3:
			icon.draw_circle(Vector2(0,-9),3,c)
			icon.draw_line(Vector2(-10,-4),Vector2(10,-4),c,2,true)
			for x in [-6,6]: icon.draw_polyline([Vector2(0,-4),Vector2(0,2),Vector2(x,11)],c,2,true)
		4:
			for y in [-7,0,7]:
				icon.draw_line(Vector2(-10,y),Vector2(10,y),c,2,true)
				icon.draw_circle(Vector2(4 if y else -4,y),3,c)
		5:
			for y in [-7,0,7]:
				icon.draw_set_transform(icon.size/2+Vector2(0,y),0,Vector2(1,.38))
				icon.draw_arc(Vector2.ZERO,10,0,TAU,30,c,3,true)

func reflow():
	nav.columns=2 if size.x<340 or prefs.large_text else 3
	for g in body.get_children():
		if g is GridContainer: g.columns=3 if g.get_child_count()==3 or size.x>=560 else 2

func label(parent,caption,px=16):
	var l=Label.new()
	l.text=caption
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal=SIZE_EXPAND_FILL
	l.mouse_filter=MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size",px+(2 if prefs.large_text else 0))
	parent.add_child(l)
	return l

func button(parent,caption,action):
	var b=Button.new()
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.custom_minimum_size.y=48
	b.accessibility_name=Words.say(caption)
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	var stack=VBoxContainer.new()
	stack.mouse_filter=MOUSE_FILTER_IGNORE
	stack.alignment=BoxContainer.ALIGNMENT_CENTER
	b.add_child(stack)
	stack.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	stack.offset_left=5
	stack.offset_right=-5
	var l=label(stack,caption,14)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.minimum_size_changed.connect(func(): b.custom_minimum_size.y=maxf(48,stack.get_combined_minimum_size().y+16))
	b.pressed.connect(action)
	b.button_down.connect(func():
		if not prefs.quiet:
			b.modulate.a=.75
			b.create_tween().tween_property(b,"modulate:a",1.0,.16))
	parent.add_child(b)
	return b

func mark(b,chosen):
	var palette=LabSkin.PALETTES[prefs.palette]
	b.set_pressed_no_signal(chosen)
	var box=LabSkin.panel(palette.surface.lerp(palette.primary,.16),palette.primary,14)
	box.set_border_width_all(2)
	for state in ["pressed","hover_pressed"]: b.add_theme_stylebox_override(state,box)
	var text=b.get_child(0).get_child(-1)
	text.text=("✓ " if chosen else "")+b.accessibility_name

func status(message):
	host.settings_status.text=message
	host.settings_status.visible=true

func select(index):
	category=index
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	sample_art=null
	summary_art=null
	for i in nav.get_child_count(): mark(nav.get_child(i),i==index)
	host.FX.enter(body,prefs)
	label(body,CATEGORIES[index],23)
	match index:
		0: appearance()
		1: audio()
		2:
			segment("Dificultate inițială","difficulty",["Începător","Intermediar","Avansat"])
			for key in ["hints","explain","tutorial","feedback","timers","confirm","resume"]: toggle(key)
			label(body,"Opțiunile de joc se aplică activităților compatibile. Testele își păstrează regulile.",14)
		3:
			toggle("reduced_motion")
			slider("text_size",90,125,5)
			for key in ["contrast","symbols","targets","low_fx"]: toggle(key)
		4:
			segment("Limbă","locale",["Română","English","Русский"])
			segment("Performanță","performance",["Automată","Performanță","Calitate ridicată"])
			label(body,"Organic Lab  ·  "+str(ProjectSettings.get_setting("application/config/version")),19)
			label(body,"Laborator interactiv de chimie cu exerciții și teste școlare.")
			label(body,"Noutăți · Setări globale, previzualizări și transfer de progres.")
			label(body,"Godot 4.5  ·  DejaVu Sans  ·  PubChem",14)
			button(body,"GitHub ↗",func(): OS.shell_open("https://github.com/Leemyx/Organic-Lab"))
			storage_note()
		5: data_page()
	reflow()

func storage_note():
	label(body,"Datele sunt locale. Ștergerea datelor site-ului elimină progresul. Exportă periodic o copie.",15)

func grid():
	var g=GridContainer.new()
	g.columns=2
	for axis in ["h_separation","v_separation"]: g.add_theme_constant_override(axis,9)
	body.add_child(g)
	return g

func appearance():
	var line=row("Temă")
	var info=label(line,str(Pref.PALETTES.size())+" "+tr("teme"),14)
	info.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var top=summary(true)
	theme_name=top[0]
	sample_art=top[1]
	sample_art.draw.connect(func(): miniature(sample_art,LabSkin.PALETTES[prefs.palette]))
	toggle("enabled")
	if prefs.display.enabled:
		var bottom=summary(false)
		animation_name=bottom[0]
		summary_art=bottom[1]
		host.animation_preview=summary_art
		restore_preview()
	refresh()
	segment("Densitate","density",["Compactă","Normală","Spațioasă"])
	slider("scale",85,115,5)
	toggle("background")
	if prefs.display.enabled:
		segment("Mișcare","movement",["Dezactivate","Reduse","Normale","Complete"])
		for key in ["interface_fx","actors","decor","celebrate"]: toggle(key)
		segment("Viteza animațiilor","speed",["Lentă","Normală","Rapidă"])
		slider("intensity")
	label(body,"La pornire",19)
	toggle("random_theme")
	if prefs.display.enabled: toggle("random_animation")
	toggle("only_favorites")

func summary(is_theme):
	var panel=PanelContainer.new()
	panel.theme_type_variation=&"MissionPanel"
	body.add_child(panel)
	var col=VBoxContainer.new()
	panel.add_child(col)
	var line=HBoxContainer.new()
	col.add_child(line)
	var art=Control.new() if is_theme else Backdrop.new()
	if not is_theme:
		art.hero=true
		art.thumbnail=true
	art.mouse_filter=MOUSE_FILTER_IGNORE
	art.custom_minimum_size=Vector2(100,72)
	line.add_child(art)
	var caption=label(line,"",16)
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	button(col,"Explorează temele" if is_theme else "Schimbă animația",open_gallery.bind(is_theme))
	return [caption,art]

func open_gallery(is_theme):
	flush()
	body.hide()
	nav.hide()
	host.settings_back.hide()
	gallery=preload("res://scripts/ui/appearance_gallery.gd").new()
	add_child(gallery)
	host._update_width()
	gallery.setup(self,is_theme)
	host.scroller.scroll_vertical=0

func close_gallery():
	if not is_instance_valid(gallery): return false
	gallery.hide()
	gallery.queue_free()
	gallery=null
	host._update_width()
	host.settings_back.show()
	nav.show()
	body.show()
	select(0)
	host.scroller.scroll_vertical=0
	return true

func miniature(art,p):
	var w=art.size.x
	art.draw_style_box(LabSkin.panel(p.background,p.border,10),Rect2(0,1,w,68))
	var ink=p.get("ink",LabSkin.INK)
	var font=art.get_theme_default_font()
	art.draw_circle(Vector2(12,13),4,p.primary)
	art.draw_string(font,Vector2(21,17),"Organic Lab",HORIZONTAL_ALIGNMENT_LEFT,w-24,10,ink)
	for i in 2:
		var x=6+i*(w-8)/2
		var width=(w-16)/2
		var tone=p.highlight if i else p.primary
		art.draw_style_box(LabSkin.panel(p.surface,p.border,6),Rect2(x,23,width,40))
		var mid=Vector2(x+width/2,35)
		for direction in [Vector2(-8,4),Vector2(7,-4)]:
			art.draw_line(mid,mid+direction,tone,1.5,true)
			art.draw_circle(mid+direction,2.5,ink)
		art.draw_circle(mid,4,tone)
		var pill=LabSkin.panel(tone,tone,4)
		art.draw_style_box(pill,Rect2(x+5,46,width-10,11))
		art.draw_string(font,Vector2(x+5,54),"▶",HORIZONTAL_ALIGNMENT_CENTER,width-10,8,p.background)

func choose(key,is_theme):
	if is_theme: host._set_palette(Pref.PALETTES.find(key))
	else: host._set_home_animation(Pref.HOME_ANIMATIONS.keys().find(key))
	restore_preview()
	refresh()

func restore_preview():
	if not is_instance_valid(summary_art): return
	summary_art.set_home_animation(prefs.home_animation)
	summary_art.speed=[.55,1.0,1.65][prefs.display.speed]
	summary_art.intensity=prefs.amount()
	summary_art.set_motion(prefs.moves("decor"))

func refresh():
	if is_instance_valid(sample_art):
		theme_name.text=("★ " if prefs.palette in prefs.display.themes else "☆ ")+Words.say(LabSkin.PALETTES[prefs.palette].name)
		sample_art.queue_redraw()
	if is_instance_valid(summary_art):
		animation_name.text=("★ " if prefs.home_animation in prefs.display.animations else "")+Words.say(Pref.HOME_ANIMATIONS[prefs.home_animation])
		summary_art.apply_palette(LabSkin.PALETTES[prefs.palette])
	for i in nav.get_child_count():
		mark(nav.get_child(i),category==i)
		nav.get_child(i).get_child(0).get_child(0).queue_redraw()

func segment(title,key,choices):
	label(body,title)
	var g=grid()
	var idx=Pref.LOCALES.find(prefs.locale) if key=="locale" else prefs.display.speed if key=="speed" else prefs.options[key]
	for i in choices.size():
		var b=button(g,choices[i],func():
			if key=="locale": host._set_language(i)
			else: change(key,i)
			if key=="locale":
				for j in nav.get_child_count(): nav.get_child(j).accessibility_name=Words.say(CATEGORIES[j])
			select(category))
		mark(b,idx==i)

const NAMES={
	"interface_fx":"Interfață","actors":"Personaj","decor":"Animații de fundal","celebrate":"Efecte de sărbătoare",
	"enabled":"Animații","random_theme":"Temă aleatorie","random_animation":"Animație aleatorie","only_favorites":"Alegeri aleatorii doar din favorite",
	"scale":"Scara interfeței","intensity":"Intensitatea animațiilor","background":"Efecte de fundal",
	"master":"Volum general","effects":"Efecte sonore","music_volume":"Volumul muzicii","music":"Muzică de fundal",
	"navigation":"Sunete de navigare","correct":"Răspuns corect","incorrect":"Răspuns greșit","mute":"Oprește toate sunetele",
	"hints":"Indicii automate","explain":"Explicații după greșeli","tutorial":"Tutoriale interactive",
	"feedback":"Feedback vizual","timers":"Cronometru opțional","confirm":"Confirmă ieșirea din activități","resume":"Salvează și reia sesiunile",
	"reduced_motion":"Animații reduse","contrast":"Contrast ridicat","symbols":"Simboluri pentru răspunsuri","targets":"Butoane mai mari",
	"low_fx":"Efecte vizuale reduse","text_size":"Dimensiunea textului"
}

func row(title):
	var line=HBoxContainer.new()
	body.add_child(line)
	var l=label(line,title)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return line

func toggle(key):
	var line=row(NAMES[key])
	var t=CheckButton.new()
	t.accessibility_name=Words.say(NAMES[key])
	t.custom_minimum_size=Vector2(58,48)
	t.button_pressed=prefs.display[key] if key in prefs.display else prefs.options.get(key,prefs.reduced_motion if key=="reduced_motion" else not prefs.sound_enabled)
	t.toggled.connect(func(v): change(key,v))
	line.add_child(t)

func slider(key,low=0,high=100,step=1):
	var line=row(NAMES[key])
	var value=label(line,str(prefs.options[key])+"%")
	value.size_flags_horizontal=SIZE_SHRINK_END
	value.autowrap_mode=TextServer.AUTOWRAP_OFF
	var track=HSlider.new()
	track.add_to_group("touch_drag")
	track.min_value=low
	track.max_value=high
	track.step=step
	track.value=prefs.options[key]
	track.custom_minimum_size.y=38
	var palette=LabSkin.PALETTES[prefs.palette]
	for state in ["slider","grabber_area","grabber_area_highlight"]:
		var box=LabSkin.panel(palette.border if state=="slider" else palette.primary,Color.TRANSPARENT,4)
		box.set_content_margin_all(3)
		track.add_theme_stylebox_override(state,box)
	track.accessibility_name=Words.say(NAMES[key])
	track.drag_ended.connect(func(_changed):
		pending_volume_save.stop()
		host._save_preferences())
	track.value_changed.connect(func(v):
		value.text=str(int(v))+"%"
		change(key,int(v)))
	body.add_child(track)

func flush():
	if not pending_volume_save.is_stopped():
		pending_volume_save.stop()
		host._save_preferences()

func change(key,v):
	if key in prefs.display:
		prefs.display[key]=v
		if key=="enabled" and v and prefs.home_animation=="off":
			host._set_home_animation(0)
		host._save_preferences()
		if key in ["enabled","speed"]:
			apply_global(false)
			if key=="enabled": select(0)
		return
	if key=="mute": host._set_sound(not v)
	elif key=="reduced_motion": host._set_motion(v)
	else:
		prefs.options[key]=v
		if key=="text_size": host._set_large_text(v>=115)
		if key=="timers": host.adventure.data.timed=v

		if key in ["master","effects","music_volume","scale","intensity"]: pending_volume_save.start()
		else: host._save_preferences()
	if key in ["mute","music","music_volume","effects","master"]: update_audio()
	if key in Pref.MOTION or key in ["resume","feedback","symbols","explain","timers","intensity","performance","low_fx","background","reduced_motion","contrast","targets","scale","text_size","density"]:
		apply_global(key=="contrast")
		restore_preview()

func audio():
	toggle("mute")
	for key in ["master","effects","music_volume"]: slider(key)
	for key in ["music","navigation","correct","incorrect"]: toggle(key)
	var g=grid()
	button(g,"▶ ✓",host._play_feedback.bind(true))
	button(g,"▶ ×",host._play_feedback.bind(false))

func update_audio():
	var o=prefs.options
	var volume=o.master*o.music_volume*.0001
	if not prefs.sound_enabled or o.master==0 or o.effects==0: host.sound_player.stop()
	if not prefs.sound_enabled or not o.music or volume==0:
		music.stop()
		return
	music.volume_db=linear_to_db(volume)
	if not music.stream: music.stream=ambient()
	if not music.playing and DisplayServer.get_name()!="headless": music.play()

# Original quiet arpeggio. Integer-second periods give a seamless loop.
func ambient():
	var wav=AudioStreamWAV.new()
	wav.mix_rate=16000
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_end=16000*12
	var bytes=PackedByteArray()
	bytes.resize(wav.loop_end*2)
	for i in wav.loop_end:
		var t=i/16000.0
		var note=[220,330,440,494,392,330,262,330][int(t/1.5)]
		var env=pow(sin(PI*fmod(t,1.5)/1.5),2)
		bytes.encode_s16(i*2,int(2200*env*sin(TAU*note*t)+800*sin(TAU*110*t)))
	wav.data=bytes
	return wav

func apply_global(rebuild=true):
	var o=prefs.options
	if rebuild: host._apply_palette()
	host._apply_motion()
	host.backdrop.visible=o.background and not o.low_fx and o.performance!=1
	host.hero_art.visible=prefs.display.enabled and prefs.home_animation!="off"
	for art in [host.hero_art,host.backdrop]:
		art.fps=[24,12,40][o.performance]
		art.speed=[.55,1.0,1.65][prefs.display.speed]
		art.intensity=prefs.amount()
	for box in [self,body,host.content,host.home,host.organic]:
		box.add_theme_constant_override("separation",[7,12,19][o.density])
	for axis in ["h_separation","v_separation"]:
		host.play_menu.add_theme_constant_override(axis,[6,10,16][o.density])
	var factor=o.scale*.01*(1.08 if o.targets else 1.0)*(1+(o.text_size-100)*.004)
	get_window().content_scale_factor=clampf(factor,.8,1.28)
	host.scroller.follow_focus=true
	host.adventure.data.timed=o.timers
	host.topic_quiz.explain=o.explain
	host.topic_quiz.symbols=o.symbols
	host.pairs.options=o
	for game in [host.chemistry_lab,host.detective]:
		game.resume_sessions=o.resume
		game.symbols=o.symbols
		game.visual_feedback=o.feedback

func data_page():
	storage_note()
	button(body,"Exportă progresul",export_data)
	button(body,"Importă progresul",pick)
	if FileAccess.file_exists(transfer.backup_path):
		button(body,"Restaurează copia locală",func(): preview_import(FileAccess.get_file_as_string(transfer.backup_path)))
	label(body,"Resetare",19)
	for i in 4:
		var caption=["Resetează preferințele","Resetează jocurile","Resetează testele școlare","Resetează toate datele"][i]
		button(body,caption,confirm.bind(caption,apply_data.bind(i)))

func confirm(title,action):
	var dialog=PopupPanel.new()
	add_child(dialog)
	var palette=LabSkin.PALETTES[prefs.palette]
	dialog.add_theme_stylebox_override("panel",LabSkin.panel(palette.surface,palette.border,18))
	var actions=VBoxContainer.new()
	actions.add_theme_constant_override("separation",12)
	actions.custom_minimum_size.x=clampf(host.size.x-80,200,340)
	dialog.add_child(actions)
	var heading=label(actions,title,19)
	heading.custom_minimum_size.x=actions.custom_minimum_size.x
	if title!="Părăsești activitatea?":
		var info=label(actions,"Se șterge și copia locală." if title=="Resetează toate datele" else "Confirmi modificarea datelor locale?",15)
		info.custom_minimum_size.x=actions.custom_minimum_size.x
		button(actions,"Exportă progresul",export_data)
	var row_buttons=HBoxContainer.new()
	actions.add_child(row_buttons)
	var cancel=button(row_buttons,"Renunță",dialog.hide)
	button(row_buttons,"Confirmă",func():
		dialog.hide()
		action.call())
	dialog.popup_hide.connect(dialog.queue_free)
	var width=int(actions.custom_minimum_size.x)+40
	dialog.popup_centered(Vector2i(width,210))
	host.FX.enter(actions,prefs)
	cancel.grab_focus()
	# Wrapped labels report their final height only after the first layout pass.
	for i in 2:
		await get_tree().process_frame
		if not is_instance_valid(dialog) or not dialog.visible: return
	dialog.size=Vector2i(width,ceili(actions.get_combined_minimum_size().y)+32)
	dialog.move_to_center()

func apply_data(mode):
	pending_volume_save.stop()
	if transfer.apply(host,mode):
		host.get_tree().reload_current_scene.call_deferred()
	else: status("Salvarea a eșuat.")

func export_data():
	flush()
	var text=transfer.export_text(host)
	if text.is_empty():
		status("Salvarea a eșuat.")
		return
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(),"Organic-Lab.json","application/json")
	else:
		var dialog=file_dialog(FileDialog.FILE_MODE_SAVE_FILE)
		dialog.current_file="Organic-Lab.json"
		dialog.file_selected.connect(func(path):
			var f=FileAccess.open(path,FileAccess.WRITE)
			if f:
				f.store_string(text)
				f.flush()
				if f.get_error()!=OK: status("Salvarea a eșuat.")
			else: status("Salvarea a eșuat."))

func file_dialog(mode):
	var dialog=FileDialog.new()
	add_child(dialog)
	dialog.access=FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode=mode
	dialog.add_filter("*.json")
	dialog.visibility_changed.connect(func():
		if not dialog.visible: dialog.queue_free())
	dialog.popup_centered_ratio(.9)
	return dialog

func pick():
	if OS.has_feature("web"):
		browser_callback=JavaScriptBridge.create_callback(func(args): preview_import(args[0]))
		JavaScriptBridge.get_interface("window").organicImport=browser_callback
		JavaScriptBridge.eval("""(()=>{
			const file=document.createElement('input');
			file.type='file';file.accept='.json,application/json';
			file.onchange=async()=>{
				const f=file.files[0];
				if(f) window.organicImport(f.size<=8388608 ? await f.text() : '');
			};
			file.click();
		})()""",true)
	else:
		file_dialog(FileDialog.FILE_MODE_OPEN_FILE).file_selected.connect(func(path):
			var f=FileAccess.open(path,FileAccess.READ)
			preview_import(f.get_as_text() if f and f.get_length()<=8388608 else ""))

func preview_import(text):
	if not transfer.parse(text):
		status("Fișier invalid sau incompatibil.")
		return
	select(5)
	for item in body.get_children(): item.hide()
	label(body,"Importă progresul",22)
	label(body,transfer.summary(),18)
	label(body,"Combinarea păstrează preferințele locale și cele mai bune rezultate.",14)
	for i in [4,5]:
		var title="Combină progresul" if i==4 else "Înlocuiește datele"
		button(body,title,confirm.bind(title,apply_data.bind(i)))
	button(body,"Renunță",select.bind(5))
	host.scroller.scroll_vertical=0

