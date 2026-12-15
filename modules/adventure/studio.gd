extends VBoxContainer
const W=preload("res://modules/adventure/wardrobe.gd")
const Art=preload("res://modules/adventure/portrait.gd")
const FX=preload("res://scripts/ui/motion.gd")
var host
var book
var a
var actor
var layout
var stage
var side
var controls
var nav
var tabs={}
var undo=[]
var redo=[]
var back
var forward
var category="hair"
var offset=0
var channel=0
var accessory_id=0
var wide=false
var spacious=false
var slot=-1
var title=""
var message
var editing_name
var color_bar
var gallery
var panel
var selected_title=""
var rng=RandomNumberGenerator.new()

func box(parent,vertical=false):
	var v=VBoxContainer.new() if vertical else HBoxContainer.new()
	v.size_flags_horizontal=SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",6)
	parent.add_child(v)
	return v

func clear(parent):
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func action(parent,caption,callback,chosen=false):
	var b=host.button(caption,callback,1 if chosen else 5,parent)
	b.custom_minimum_size.y=39
	b.add_theme_font_size_override("font_size",15 if host.shell.preferences.large_text else 14)
	if chosen:
		var accent=Color("2cb99d") if host.course_ink().get_luminance()<.5 else Color("63dacf")
		for key in ["normal","pressed","hover"]:
			var style=b.get_theme_stylebox(key)
			style.border_color=accent
			style.set_border_width_all(2)
	return b

func start(world):
	host=world
	book=W.load_book(host.data)
	a=book.current
	layout=BoxContainer.new()
	add_child(layout)
	layout.add_theme_constant_override("separation",14)
	stage=box(layout,true)
	stage.size_flags_stretch_ratio=.85
	actor=host.character(stage,250,true)
	actor.react("wave")
	var tools=box(stage)
	back=action(tools,"↶",history.bind(undo,redo))
	back.tooltip_text="Anulează modificarea"
	forward=action(tools,"↷",history.bind(redo,undo))
	forward.tooltip_text="Refă modificarea"
	action(tools,"Aleator",randomize_style).size_flags_stretch_ratio=2
	action(tools,"Reset",reset).size_flags_stretch_ratio=1.7
	var row=box(stage)
	action(row,"Anulează",host.map_page.call_deferred)
	action(row,"Salvează",commit,true)
	message=host.label_for("",14,stage)
	message.hide()
	side=box(layout,true)
	nav=ScrollContainer.new()
	nav.add_to_group("studio_tabs")
	side.add_child(nav)
	nav.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	nav.custom_minimum_size.y=56
	var strip=box(nav)
	var labels=W.TABS.duplicate()
	labels["sets"]="Ținute"
	labels["saved"]="Salvate"
	for key in ["sets","saved"]+W.TABS.keys():
		var tab=action(strip,labels[key],select.bind(key))
		tab.autowrap_mode=TextServer.AUTOWRAP_OFF
		tabs[key]=tab
	controls=box(side,true)
	resized.connect(reflow)
	reflow()
	select("sets")

func reflow():
	var desktop=size.x>=590
	var changed=desktop!=wide or spacious!=(size.x>=780)
	spacious=size.x>=780
	wide=desktop
	layout.vertical=not wide
	actor.custom_minimum_size.y=clampf(get_viewport_rect().size.y-192,250,480) if wide else clampf(get_viewport_rect().size.y*.31,176,320)
	if changed and not tabs.is_empty():
		offset=0
		refresh()

func commit():
	var prior=host.data.get("wardrobe")
	host.data.wardrobe=book.duplicate(true)
	host.save()
	if host.shell.progress.read_error or host.shell.progress.write_error:
		if prior==null: host.data.erase("wardrobe")
		else: host.data.wardrobe=prior
		message.text="Salvarea a eșuat. Încearcă din nou."
		message.show()
		return
	# Flush the atomic progress rename before a possible page refresh.
	if OS.has_feature("web") and OS.is_userfs_persistent():
		JavaScriptBridge.force_fs_sync()
	host.shell.greeter.wear(a,false)
	host.map_page.call_deferred()

func remember():
	undo.append(a.duplicate(true))
	if undo.size()>40: undo.pop_front()
	redo.clear()

func history(source,dest):
	selected_title=""
	if source.is_empty(): return
	dest.append(a.duplicate(true))
	a=source.pop_back()
	book.current=a
	changed()

func reset():
	selected_title=""
	remember()
	a=W.legacy([])
	book.current=a
	changed()

func randomize_style():
	selected_title=""
	remember()
	a.extra=[]
	for k in W.NAMES:
		if k!="extra": a[k]=rng.randi_range(0,W.NAMES[k].split("|").size()-1)
	W.equip(a,rng.randi_range(0,W.SLOTS.size()-1))
	for k in W.COLORS: a.colors[k]=W.PALETTE[rng.randi_range(0,23)]
	changed()

func changed():
	actor.wear(a)
	refresh()

func select(k):
	category=k
	channel=0
	offset=0
	if k=="extra" and a.extra.size(): accessory_id=a.extra.back()
	nav.ensure_control_visible.call_deferred(tabs[k])
	for id in tabs:
		var b=tabs[id]
		var s=host.style(1 if id==k else 5)
		if id==k:
			s.border_width_bottom=3
			s.border_color=Color("36b8a0")
		b.add_theme_stylebox_override("normal",s)
	refresh()
	FX.enter(controls,host.shell.preferences)

func turn(n):
	offset=n
	refresh()
	FX.enter(gallery,host.shell.preferences)

func refresh():
	clear(controls)
	back.disabled=undo.is_empty()
	forward.disabled=redo.is_empty()
	var saved=category=="saved"
	var sets=category=="sets"
	var names=W.OUTFITS.keys() if sets else book.saved if saved else Array(W.NAMES[category].split("|"))
	var count=8 if spacious else 6
	offset=clampi(offset,0,maxi(0,names.size()-1))
	if category=="hair":
		var models=box(controls)
		action(models,"Fată · clasic",classic.bind(0))
		action(models,"Băiat · clasic",classic.bind(1))
	var line=box(controls)
	var caption="Colecție" if sets else "Salvate · %d/24"%names.size() if saved else W.NAMES[category].split("|")[accessory_id if category=="extra" else a[category]]
	host.label_for(caption,16,line).size_flags_stretch_ratio=2.6
	if not sets and not saved:
		var key=category+":"+str(accessory_id if category=="extra" else a[category])
		action(line,"★" if key in book.favorites else "☆",favorite.bind(book.favorites,key))
	if names.size()>count:
		action(line,"‹",turn.bind(offset-count)).disabled=offset==0
		host.label_for("%d/%d"%[1+int(offset/count),ceili(float(names.size())/count)],13,line)
		action(line,"›",turn.bind(offset+count)).disabled=offset+count>=names.size()
	gallery=host.grid(4 if count==8 else 3,controls)
	for i in range(offset,mini(offset+count,names.size())):
		var style=W.preset(names[i]) if sets else book.saved[i].style if saved else null
		var label=(("★ " if book.saved[i].star else "")+book.saved[i].title) if saved else names[i]
		var chosen=(slot==i if saved else selected_title==label if sets else i in a.extra if category=="extra" else a[category]==i)
		if category+":"+str(i) in book.favorites: label="★ "+label
		var b=action(gallery,"",choose.bind(i),chosen)
		b.accessibility_name=label
		b.tooltip_text=label
		b.custom_minimum_size.y=138 if spacious else 111
		var stack=box(b,true)
		stack.mouse_filter=MOUSE_FILTER_IGNORE
		stack.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		stack.offset_top=4
		stack.offset_bottom=-4
		var pic=TextureRect.new()
		pic.texture=Art.thumbnail(category,i,style)
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.size_flags_vertical=SIZE_EXPAND_FILL
		pic.mouse_filter=MOUSE_FILTER_IGNORE
		stack.add_child(pic)
		var text=host.label_for(label,12,stack)
		text.mouse_filter=MOUSE_FILTER_IGNORE
		text.custom_minimum_size.y=32
		text.max_lines_visible=2
		text.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	if saved: outfits()
	elif not sets:
		color_bar=box(controls,true)
		colors()

func classic(model):
	remember()
	var color_index=W.PALETTE.find(W.color(a,"hair"))
	a.hair=W.legacy([color_index,0,0,0,0,0,model]).hair
	if model and 13 not in a.extra:
		W.equip(a,13)
		a.colors.x13=W.color(a,"top")
	elif not model: a.extra.erase(13)
	offset=0
	selected_title=""
	changed()

func choose(i):
	remember()
	selected_title=""
	match category:
		"saved":
			slot=i
			title=book.saved[i].title
			W.dress(a,book.saved[i].style)
		"sets":
			selected_title=W.OUTFITS.keys()[i]
			W.dress(a,W.preset(selected_title))
		"extra":
			accessory_id=i
			W.equip(a,i)
		_:
			a[category]=i
			if category=="glass" and i: a.colors.glass=["","372f54","cb8111","10647d"][mini(i,3)]
	changed()
	FX.enter(gallery,host.shell.preferences)

func favorite(list,key):
	if key in list: list.erase(key)
	else: list.append(key)
	refresh()

func outfits():
	editing_name=LineEdit.new()
	controls.add_child(editing_name)
	editing_name.placeholder_text="Numele ținutei"
	editing_name.max_length=28
	editing_name.text=title
	editing_name.text_changed.connect(func(v): title=v)
	var line=box(controls)
	action(line,"+ Nouă",store_outfit.bind(false),true).disabled=book.saved.size()>=24
	if slot<0: return
	action(line,"Actualizează",store_outfit.bind(true))
	action(line,"★" if book.saved[slot].star else "☆",manage.bind("star"))
	line=box(controls)
	action(line,"Duplică",manage.bind("copy")).disabled=book.saved.size()>=24
	action(line,"Șterge",manage.bind("delete"))

func store_outfit(replace):
	var entry={title=title.strip_edges() if title.strip_edges() else "Ținuta "+str(book.saved.size()+1),star=false,style=a.duplicate(true)}
	if replace:
		entry.star=book.saved[slot].star
		book.saved[slot]=entry
	else:
		slot=book.saved.size()
		book.saved.append(entry)
		offset=slot-slot%(8 if spacious else 6)
	title=entry.title
	refresh()

func manage(operation):
	var item=book.saved[slot]
	match operation:
		"copy":
			var copy=item.duplicate(true)
			copy.title=copy.title.left(22)+" copie"
			book.saved.append(copy)
			slot=book.saved.size()-1
			offset=slot-slot%(8 if spacious else 6)
			title=copy.title
		"delete":
			book.saved.remove_at(slot)
			slot=-1
			title=""
		"star":
			item.star=not item.star
			if item.star:
				book.saved.remove_at(slot)
				book.saved.push_front(item)
				slot=0
				offset=0
	refresh()

func color_key():
	return "x"+str(accessory_id) if category=="extra" else category

func colors():
	clear(color_bar)
	var k=color_key()
	var n=W.channels(k).size()
	if n==0 or (category=="extra" and accessory_id not in a.extra) or (category in ["coat","glass"] and not a[category]): return
	var line=box(color_bar)
	if n>1:
		for j in n:
			action(line,["Bază","Detalii","Accent"][j],switch_channel.bind(j),channel==j)
		line=box(color_bar)
	var c=W.color(a,k,channel)
	var picker=ColorPickerButton.new()
	picker.edit_alpha=false
	picker.color=Color(c)
	picker.custom_minimum_size=Vector2(46,40)
	picker.add_theme_constant_override("h_separation",0)
	line.add_child(picker)
	picker.get_picker().deferred_mode=true
	picker.get_picker().presets_visible=false
	picker.color_changed.connect(func(value): paint.call_deferred(value.to_html(false)))
	var hex=LineEdit.new()
	hex.text="#"+c
	hex.size_flags_horizontal=SIZE_EXPAND_FILL
	hex.custom_minimum_size.x=95
	hex.max_length=7
	hex.add_theme_font_size_override("font_size",14)
	line.add_child(hex)
	action(line,"OK",func(): paint(hex.text.trim_prefix("#")))
	hex.text_submitted.connect(func(v): paint(v.trim_prefix("#")))
	action(line,"★" if c in book.swatches else "☆",favorite.bind(book.swatches,c))
	action(line,"Reset",reset_color)
	var palette=host.grid(12 if spacious else 8,color_bar)
	for v in W.PALETTE: swatch(palette,v,c)
	for row in [["Recente",book.recent],["Favorite",book.swatches]]:
		if row[1].is_empty(): continue
		host.label_for(row[0],14,color_bar)
		palette=host.grid(12 if spacious else 8,color_bar)
		for v in row[1]: swatch(palette,v,c)

func switch_channel(i):
	channel=i
	colors()

func swatch(parent,v,c):
	var b=Button.new()
	b.custom_minimum_size=Vector2(20,32)
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.tooltip_text="#"+v
	for state in ["normal","hover","pressed"]:
		var s=StyleBoxFlat.new()
		s.bg_color=Color(v)
		s.set_corner_radius_all(10)
		s.border_color=Color.WHITE if Color(v).get_luminance()<.45 else Color("2d3147")
		s.set_border_width_all(4 if v==c else 2 if state=="hover" else 0)
		b.add_theme_stylebox_override(state,s)
	b.pressed.connect(paint.bind(v))
	parent.add_child(b)

func paint(v):
	if not W.valid_color(v): return
	remember()
	var k=color_key()
	a.colors[k+("" if channel==0 else ("_" if k.begins_with("x") else "")+str(channel))]=v
	book.recent.erase(v)
	book.recent.push_front(v)
	book.recent.resize(mini(8,book.recent.size()))
	actor.wear(a)
	back.disabled=false
	forward.disabled=true
	colors()

func reset_color():
	remember()
	var k=color_key()
	for i in W.channels(k).size():
		a.colors.erase(k+("" if not i else ("_" if k.begins_with("x") else "")+str(i)))
	changed()

