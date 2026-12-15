extends VBoxContainer
const Series=preload("res://modules/adventure/series.gd")
const Book = preload("res://modules/adventure/book.gd")
const Art = preload("res://modules/adventure/island.gd")
const LabSkin = preload("res://scripts/ui/lab_theme.gd")
const AREAS = ["Satul organic","Regatul anorganic","Insula moleculelor","Fabrica de reacții","Insula misterelor","Castelul chimiei"]
const BRANCH = ["Mixt","Organică","Anorganică"]
const COLORS = ["ffd1db","bbefe1","ffe59f","dcd1ff","c6eaff","fff6e5"]
var shell
var data
var on_map = false
var body
var clock:
	set(value):
		clock=value
		set_process(value!=null)
var area = 0
var tier = 1
var title_bar
const FX=preload("res://scripts/ui/motion.gd")
var avatar
var editing=false
const Character=preload("res://modules/adventure/character.gd")
const Wardrobe=preload("res://modules/adventure/wardrobe.gd")

func character(parent,h,large=false):
	var actor=Character.new()
	actor.configure(Wardrobe.load_book(data).current,shell.preferences,large)
	actor.custom_minimum_size.y=h
	return add_item(actor,parent)

func setup(host):
	set_process(false)
	shell = host
	data = host.progress.adventure
	data.merge({"grade":7,"branch":0,"difficulty":0,"topic":-1,"timed":false,"look":[0,0,0,0,0],"found":[],"errors":[],"right":[0,0],"total":[0,0],"runs":[],"note":"","daily":""})
	if not data.look is Array: data.look=[]
	while data.look.size()<7: data.look.append(0)
	data.timed=false
	add_theme_constant_override("separation",10)

func save():
	shell.progress.save_adventure()

func course_ink():
	return LabSkin.PALETTES[shell.preferences.palette].get("ink",LabSkin.INK) if (domain==Catalog.ORGANIC or course_grade>=10 or shell.preferences.palette!="science_lab" or shell.preferences.options.contrast) else Art.INK

func style(index):
	if (domain==Catalog.ORGANIC or course_grade>=10 or shell.preferences.palette!="science_lab" or shell.preferences.options.contrast):
		var palette=LabSkin.PALETTES[shell.preferences.palette]
		var box=LabSkin.panel(palette.surface if index==5 else palette.board,palette.border,14)
		box.set_content_margin_all(10)
		return box
	var s = LabSkin.panel(Color(COLORS[index]),Color("ffffff"),17)
	s.content_margin_left = 9
	s.content_margin_right = 9
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	s.shadow_color = Color("39224828")
	s.shadow_offset = Vector2(0,3)
	s.shadow_size = 3
	return s

func add_item(item,parent=null):
	(parent if parent else body).add_child(item)
	return item

func label_for(value,sz=17,parent=null):
	var l = Label.new()
	l.text = str(value)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color",course_ink())
	l.add_theme_font_size_override("font_size",sz+(3 if shell.preferences.large_text else 0))
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return add_item(l,parent)

func button(value,action,color=4,parent=null):
	var b = Button.new()
	b.text = value
	b.custom_minimum_size.y = 48
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size",19 if shell.preferences.large_text else 16)
	for state in ["normal","hover","pressed","disabled","hover_pressed"]:
		var s = style(color)
		if state=="hover": s.bg_color = s.bg_color.lightened(0.09 if (domain==Catalog.ORGANIC or course_grade>=10 or shell.preferences.palette!="science_lab" or shell.preferences.options.contrast) else 0.3)
		if "pressed" in state: s.bg_color = s.bg_color.darkened(0.1)
		b.add_theme_stylebox_override(state,s)
		b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",course_ink())
	b.pressed.connect(action)
	return add_item(b,parent)

func grid(n=2,parent=null):
	var g = GridContainer.new()
	g.columns = n
	g.add_theme_constant_override("h_separation",8)
	g.add_theme_constant_override("v_separation",8)
	return add_item(g,parent)

func illustration(i,parent,h=95):
	if i==6: return character(parent,h)
	var a = Art.new()
	a.zone = i
	a.motion = shell.preferences.moves("decor")
	a.custom_minimum_size.y = h
	a.mouse_filter = MOUSE_FILTER_IGNORE
	return add_item(a,parent)

var page_back:Callable

func page(heading,back,zone=6):
	shell.touch_scroll.stop()
	if editing:
		editing=false
		shell._update_width()
	page_back=back
	clock = null
	for child in get_children():
		remove_child(child)
		child.queue_free()
	on_map = false
	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel",style(5))
	add_child(panel)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation",10)
	panel.add_child(body)
	title_bar = add_item(HBoxContainer.new())
	avatar = illustration(zone,title_bar,67)
	avatar.custom_minimum_size.x = 86
	label_for(heading,21,title_bar)
	button("‹  Înapoi",back.call_deferred,3)
	shell.scroller.scroll_vertical = 0

func bar(value,maximum):
	var p = ProgressBar.new()
	p.max_value = maximum
	p.value = value
	p.show_percentage = false
	p.custom_minimum_size.y = 13
	for part in ["background","fill"]:
		var s = StyleBoxFlat.new()
		s.bg_color = Color("ebe0ec" if part=="background" else "4fbba2")
		s.set_corner_radius_all(6)
		p.add_theme_stylebox_override(part,s)
	add_item(p)
	if not shell.preferences.quiet:
		p.value=0
		FX.tween(p).tween_property(p,"value",value,.35)

const COURSE_TOPICS = {7:[0,1], 8:[2], 9:[3], 10:[4], 11:[4,5], 12:[5,6]}
const Catalog=preload("res://scripts/data/module_catalog.gd")
var course_grade := 0
var domain=""
var rank=0

func select_domain(id,value):
	domain=id
	course_grade=0
	rank=value
	data.branch=1 if id==Catalog.ORGANIC else 2
	data.topic=-1

func rank_picker(parent):
	var picker=add_item(OptionButton.new(),parent)
	picker.custom_minimum_size.y=50
	picker.fit_to_longest_item=false
	for title in Catalog.LABELS: picker.add_item(title)
	picker.select(rank)
	picker.accessibility_name="Dificultate"
	picker.item_selected.connect(shell.change_rank.call_deferred)
	return picker

func area_available(index: int) -> bool:
	if not course_grade: return true
	if index == 0: return data.branch == 1
	if index == 1: return data.branch == 2
	return index != 3 or course_grade != 7

func select_course(grade: int):
	domain=Catalog.SCHOOL
	rank=0
	course_grade = grade
	data.grade = grade
	data.branch = 1 if grade >= 10 else 2
	data.topic = -1

func course_errors():
	if domain in [Catalog.ORGANIC,Catalog.INORGANIC]:
		return data.errors.filter(func(row): return row[1]==9 and row.size()>=7 and row[5]==domain and row[6]==rank)
	if not course_grade: return data.errors
	var pool = chapters(data.branch)
	return data.errors.filter(func(row): return (row[1]!=9 or (row.size()==5 and row[4]==course_grade)) and row[0] in pool and (course_grade != 7 or row[1] != 7))

func chapters(branch):
	if domain==Catalog.ORGANIC: return [4,5,6]
	if domain==Catalog.INORGANIC: return [0,1,2,3]
	if course_grade:
		return COURSE_TOPICS[course_grade]
	var result = []
	for i in Book.TOPICS.size():
		if branch and branch != (1 if i>=4 else 2): continue
		if data.topic == i: return [i]
		if Book.GRADES[i]<=data.grade: result.append(i)
	if result.is_empty(): return [4 if branch==1 else 0]
	return result

func stars(i):
	return shell.progress.stars_for("world"+str(i))

func day():
	return Time.get_date_string_from_system()
