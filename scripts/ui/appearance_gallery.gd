extends VBoxContainer

const SkinData=preload("res://scripts/ui/lab_theme.gd")
const Pref=preload("res://scripts/data/preferences.gd")
const Art=preload("res://scripts/ui/lab_backdrop.gd")
const Words=preload("res://scripts/data/words.gd")
const GROUPS=[["atom","molecule","methane","carbon_dioxide","benzene","water","ammonia"],["glassware","chromatogram"],["particles","hexagons","waves","theme","off"]]
var center
var prefs
var themes
var tabs=GridContainer.new()
var listing=VBoxContainer.new()
var detail=VBoxContainer.new()
var grid=GridContainer.new()
var query=LineEdit.new()
var choices={}
var filters=[]
var filter_index=0
var empty
var pending=""
var previous_scroll=0
var live

func setup(owner_ui,is_theme):
	center=owner_ui
	prefs=center.prefs
	themes=is_theme
	add_child(listing)
	add_child(detail)
	detail.hide()
	for box in [listing,detail]: box.add_theme_constant_override("separation",12)
	center.button(listing,"‹ Înapoi la aspect",center.close_gallery)
	center.label(listing,"Teme" if themes else "Animații",23)
	if themes:
		query.placeholder_text=tr("Caută după nume")
		query.clear_button_enabled=true
		var palette=SkinData.PALETTES[prefs.palette]
		query.add_theme_stylebox_override("normal",SkinData.panel(palette.board,palette.border,14))
		query.add_theme_color_override("font_color",palette.get("ink",SkinData.INK))
		query.add_theme_color_override("font_placeholder_color",palette.get("muted",SkinData.MUTED))
		query.add_theme_color_override("caret_color",palette.primary)
		query.custom_minimum_size.y=48
		query.text_changed.connect(func(_s): filter_items())
		listing.add_child(query)
	else: query.free()
	tabs.columns=2 if themes else 3
	listing.add_child(tabs)
	var titles=["Toate","Luminoase","Întunecate","Favorite"] if themes else ["Toate","Structuri","Laborator","Efecte","Favorite"]
	for i in titles.size():
		var b=center.button(tabs,titles[i],set_filter.bind(i))
		b.toggle_mode=true
		filters.append(b)
	var tools=HBoxContainer.new()
	listing.add_child(tools)
	center.button(tools,"Aleatoriu",randomize_item)
	if themes: center.button(tools,"Tema implicită",preview.bind(Pref.DEFAULT_PALETTE))
	else: center.button(tools,"Fără animație",preview.bind("off"))
	listing.add_child(grid)
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	empty=center.label(listing,"Nicio potrivire.",16)
	for id in (Pref.PALETTES if themes else Pref.HOME_ANIMATIONS.keys()):
		var box=VBoxContainer.new()
		box.size_flags_horizontal=SIZE_EXPAND_FILL
		grid.add_child(box)
		var tile=center.button(box,title(id),preview.bind(id))
		tile.toggle_mode=true
		center.mark(tile,id==current())
		var stack=tile.get_child(0)
		var image=Control.new() if themes else animation(id,false,91)
		if themes:
			image.custom_minimum_size.y=70
			image.mouse_filter=MOUSE_FILTER_IGNORE
			image.draw.connect(center.miniature.bind(image,SkinData.PALETTES[id]))
		stack.add_child(image)
		stack.move_child(image,0)
		var fav=center.button(box,"",toggle_favorite.bind(id))
		fav.visible=id!="off"
		choices[id]=[box,fav]
	resized.connect(reflow)
	reflow()
	set_filter(0)

func reflow():
	tabs.columns=filters.size() if size.x>=510 else (2 if themes else 3)
	grid.columns=clampi(int(size.x/156),1,4)
	if size.x>=278: grid.columns=maxi(2,grid.columns)

func current():
	if themes: return prefs.palette
	return prefs.home_animation if prefs.display.enabled else "off"

func title(id):
	return Words.say(SkinData.PALETTES[id].name if themes else Pref.HOME_ANIMATIONS[id])

func favorites():
	return prefs.display["themes" if themes else "animations"]

func toggle_favorite(id):
	if id in favorites(): favorites().erase(id)
	else: favorites().append(id)
	center.host._save_preferences()
	filter_items()

func set_filter(index):
	filter_index=index
	for i in filters.size(): center.mark(filters[i],i==index)
	filter_items()

func filter_items():
	empty.text="Nicio potrivire."
	var count=0
	for id in choices:
		var box=choices[id][0]
		var fav=choices[id][1]
		var starred=id in favorites()
		fav.accessibility_name=tr("Elimină din favorite" if starred else "Adaugă la favorite")+" · "+title(id)
		fav.get_child(0).get_child(0).text=("★ " if starred else "☆ ")+tr("Favorită" if starred else "Favorite")
		var ok=filter_index==0
		if filter_index==filters.size()-1: ok=starred
		elif filter_index>0:
			if themes: ok=SkinData.PALETTES[id].get("light",false)==(filter_index==1)
			else: ok=id in GROUPS[filter_index-1]
		box.visible=ok and (not themes or query.text.strip_edges().is_empty() or query.text.strip_edges().to_lower() in title(id).to_lower())
		count+=int(box.visible)
	empty.visible=count==0

func randomize_item():
	if prefs.display.only_favorites and favorites().is_empty():
		set_filter(filters.size()-1)
		empty.text="Adaugă mai întâi favorite."
		return
	preview(prefs.random_choice(themes,current()))

func animation(id,active,h):
	var art=Art.new()
	art.hero=true
	art.thumbnail=true
	art.palette=SkinData.PALETTES[prefs.palette]
	art.custom_minimum_size.y=h
	art.set_home_animation(id)
	art.speed=[.55,1.0,1.65][prefs.display.speed]
	art.intensity=prefs.options.intensity*.01
	art.set_motion(active and not prefs.quiet)
	return art

func preview(id):
	previous_scroll=center.host.scroller.scroll_vertical
	pending=id
	listing.hide()
	detail.show()
	center.host.scroller.scroll_vertical=0
	center.label(detail,"Previzualizare",16)
	center.label(detail,title(id),24)
	var p=SkinData.PALETTES[id if themes else prefs.palette]
	var panel=PanelContainer.new()
	panel.theme=SkinData.create(p)
	if themes:
		detail.theme=panel.theme
		center.host.background.color=p.background
	panel.add_theme_stylebox_override("panel",SkinData.panel(p.background,p.border,20))
	detail.add_child(panel)
	var sample=VBoxContainer.new()
	sample.add_theme_constant_override("separation",14)
	panel.add_child(sample)
	if themes:
		center.label(sample,"Organic Lab",24)
		center.label(sample,"Activități interactive",16)
		for caption in ["Perechi ascunse","Fabrica de molecule"]:
			var card=PanelContainer.new()
			card.add_theme_stylebox_override("panel",SkinData.panel(p.surface,p.border,14))
			sample.add_child(card)
			var col=VBoxContainer.new()
			card.add_child(col)
			center.label(col,caption,18)
			var progress=ProgressBar.new()
			progress.value=30 if caption=="Perechi ascunse" else 65
			progress.custom_minimum_size.y=8
			progress.show_percentage=false
			for state in ["background","fill"]:
				var bar=SkinData.panel(p.board if state=="background" else p.primary,Color.TRANSPARENT,4)
				bar.set_content_margin_all(0)
				progress.add_theme_stylebox_override(state,bar)
			col.add_child(progress)
		var start=Button.new()
		start.text="Începe"
		start.focus_mode=FOCUS_NONE
		start.mouse_filter=MOUSE_FILTER_IGNORE
		style_sample(start,p)
		sample.add_child(start)
	elif id=="off": center.label(sample,"Fără animație",20)
	else:
		live=animation(id,true,220)
		sample.add_child(live)
	var buttons=HBoxContainer.new()
	detail.add_child(buttons)
	center.button(buttons,"Renunță",cancel)
	center.button(buttons,"Aplică",apply_selection)

func style_sample(b,p):
	b.add_theme_stylebox_override("normal",SkinData.panel(p.primary,p.primary,14))
	b.add_theme_color_override("font_color",Color.WHITE if p.get("light",false) else p.background)

func cancel():
	center.host.background.color=center.host.backdrop.palette.background
	detail.theme=null
	if live: live.set_motion(false)
	live=null
	pending=""
	for child in detail.get_children():
		detail.remove_child(child)
		child.queue_free()
	detail.hide()
	listing.show()
	center.host.scroller.set_deferred("scroll_vertical",previous_scroll)

func apply_selection():
	if pending=="": return
	if pending=="off": center.change("enabled",false)
	else: center.choose(pending,themes)
	center.close_gallery()
