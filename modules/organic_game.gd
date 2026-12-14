extends VBoxContainer

const Rules = preload("res://modules/organic_rules.gd")
signal back_requested
signal answer_checked(correct:bool)
var back_button:Button
var grade = 10
var state:Dictionary
var path = ""
var folder = "user://"
var large = false
var motion = true
var message = ""
var good = true
var status:Label
var accent = Color("88f1ce")

func start(level:int):
	grade = clampi(level,7,12) if level else 10
	path = folder.path_join(name.to_snake_case()+"_"+str(grade)+".cfg")
	var cfg = ConfigFile.new()
	state = defaults()
	if cfg.load(path)==OK:
		state.merge(cfg.get_value("game","state",{}),true)
	message = ""
	render()

func defaults() -> Dictionary:
	return {}

func persist():
	if path.is_empty(): return
	var cfg = ConfigFile.new()
	cfg.set_value("game","state",state)
	if cfg.save(path)!=OK: status.text += "\nSalvarea nu a reușit."

func apply_text_size(value:bool):
	large = value
	if not state.is_empty(): render()

func set_motion(value:bool):
	motion = value

func render():
	pass

func begin(title:String):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	add_theme_constant_override("separation",8)
	var bar = row()
	back_button = action("‹ Meniu",back_requested.emit,bar)
	label(title,19,bar)
	status = label(message,15)
	status.visible = message!=""
	status.modulate = Color("92ffcf" if good else "ffbda4")
	status.add_theme_color_override("font_color",Color.WHITE)
	var box = StyleBoxFlat.new()
	box.bg_color = Color("17364c")
	box.set_corner_radius_all(12)
	box.set_content_margin_all(8)
	status.add_theme_stylebox_override("normal",box)

func feedback(s:String,ok=true):
	message=s
	good=ok
	answer_checked.emit(ok)
	render()
	persist()
	var scroll = get_parent()
	while scroll and not scroll is ScrollContainer: scroll=scroll.get_parent()
	if scroll: scroll.scroll_vertical=0
	if motion:
		status.modulate.a=0.3
		status.create_tween().tween_property(status,"modulate:a",1.0,0.22)

func row():
	var h = HBoxContainer.new()
	add_child(h)
	return h

func label(s:String,px=16,parent=self):
	var l=Label.new()
	l.text=s
	l.size_flags_horizontal=SIZE_EXPAND_FILL
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",px+int(large)*2)
	parent.add_child(l)
	return l

func action(s:String,fn:Callable,parent=self,lit=false):
	var b=Button.new()
	b.text=s
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size=Vector2(0,46)
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",15+int(large)*2)
	for mode in ["normal","hover","pressed","disabled","focus"]:
		var box=StyleBoxFlat.new()
		box.bg_color=accent if lit else Color("254562")
		if mode=="disabled": box.bg_color=Color("455361")
		box.set_corner_radius_all(12)
		box.set_content_margin_all(6)
		box.border_color=Color("ffce78") if mode in ["hover","focus"] else Color("152d44")
		box.set_border_width_all(2 if mode in ["hover","focus"] else 0)
		box.border_width_bottom=3
		b.add_theme_stylebox_override(mode,box)
		b.add_theme_color_override("font_"+("" if mode=="normal" else mode+"_")+"color",Color("112e40") if lit else Color.WHITE)
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

func scene_strip(factory:bool,stage:int,links:Array):
	var art=Control.new()
	art.custom_minimum_size.y=112
	art.clip_contents=true
	art.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(art)
	art.draw.connect(func():
		var w=art.size.x
		var sky=Color("81dada" if factory else "344579")
		art.draw_rect(Rect2(0,0,w,112),sky)
		art.draw_circle(Vector2(w*.8,25),17,Color("ffe69f"))
		for i in 14:
			var x=w*i/13
			var y=50+15*sin(i*7+stage)
			art.draw_rect(Rect2(x,y,w/12,75),Color("528caa" if factory else "222f57"))
			art.draw_rect(Rect2(x+4,y+6,6,8),Color("ffde8a"))
		art.draw_rect(Rect2(0,88,w,24),Color("18374b"))
		var step=w/links.size()
		for i in links.size():
			var p=Vector2(step*(i+0.5),65)
			var ink=Color("182f49")
			var c=accent if links[i] else Color("98abc1")
			if i>0: art.draw_line(p-Vector2(step,0),p,c,7)
			if factory:
				art.draw_rect(Rect2(p-Vector2(19,28),Vector2(10,31)),ink)
				art.draw_rect(Rect2(p-Vector2(25,11),Vector2(50,39)),ink)
				art.draw_rect(Rect2(p-Vector2(22,8),Vector2(44,32)),c)
				art.draw_circle(p+Vector2(0,8),12,ink)
				art.draw_line(p+Vector2(0,8),p+Vector2(6,2),Color.WHITE,3)
			else:
				art.draw_rect(Rect2(p-Vector2(29,23),Vector2(58,49)),c)
				art.draw_colored_polygon(PackedVector2Array([p+Vector2(-36,-21),p+Vector2(0,-44),p+Vector2(36,-21)]),Color("ea826a"))
				art.draw_rect(Rect2(p-Vector2(8,3),Vector2(16,29)),ink)
				art.draw_circle(p-Vector2(0,13),6,ink)
			art.draw_circle(p+Vector2(0,36),4,c)
	)
	if motion:
		art.modulate.a=.6
		art.create_tween().tween_property(art,"modulate:a",1.0,.25)
