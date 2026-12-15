extends RefCounted
const PRESS=.105
const HOVER=.16
const TAB=.19
const PAGE=.24
const REVEAL=.64

static func tween(node,key="ui_motion"):
	if node.has_meta(key):
		var old=node.get_meta(key)
		if old and old.is_valid(): old.kill()
	var t=node.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	node.set_meta(key,t)
	return t

static func press(b,prefs,factor):
	if prefs.quiet or not b.is_visible_in_tree(): return
	b.pivot_offset=b.size*.5
	tween(b).tween_property(b,"scale",Vector2.ONE*lerpf(1,factor,prefs.amount()),PRESS)

static func install(b,prefs):
	if b.has_meta("motion_installed"): return
	if not (b is BaseButton or b is AcceptDialog): return
	b.set_meta("motion_installed",true)
	if b is BaseButton:
		b.button_down.connect(press.bind(b,prefs,.965))
		b.button_up.connect(press.bind(b,prefs,1.0))
		if b.get_script()==preload("res://scripts/ui/home_card.gd"):
			b.mouse_entered.connect(hover.bind(b,prefs,true))
			b.mouse_exited.connect(hover.bind(b,prefs,false))
		if b is CheckButton: b.toggled.connect(func(_on): pulse(b,prefs,true))
		if b is OptionButton:
			var popup=b.get_popup()
			popup.about_to_popup.connect(open_menu.bind(popup,prefs))
			popup.popup_hide.connect(close_menu.bind(b,prefs))
	elif b is AcceptDialog:
		b.about_to_popup.connect(open_menu.bind(b,prefs))

static func open_menu(popup,prefs):
	if prefs.quiet: return
	var initial=popup.canvas_transform
	popup.canvas_transform=initial.scaled(Vector2(1,1-.07*prefs.amount()))
	tween(popup).tween_property(popup,"canvas_transform",Transform2D.IDENTITY,TAB)

static func close_menu(b,prefs):
	if prefs.quiet or not b.is_visible_in_tree(): return
	b.scale=Vector2(1,1+.035*prefs.amount())
	tween(b).tween_property(b,"scale",Vector2.ONE,HOVER)

static func hover(node,prefs,on,junior=false):
	if prefs.quiet: return
	node.pivot_offset=Vector2(node.size.x*.5,node.size.y)
	var factor=1.0+((.024 if junior else .015)*prefs.amount() if on else 0.0)
	tween(node).tween_property(node,"scale",Vector2.ONE*factor,HOVER)

static func unlock(button,prefs):
	if not prefs.moves("celebrate"): return
	button.modulate.a=.55
	var t=tween(button,"unlock")
	t.tween_property(button,"modulate:a",1.0,REVEAL)
	t.parallel().tween_property(button,"self_modulate",Color("b8ffe8"),REVEAL*.5)
	t.tween_property(button,"self_modulate",Color.WHITE,HOVER)

static func enter(node,prefs):
	if prefs.quiet: return
	node.modulate.a=.35
	node.pivot_offset=node.size*.5
	node.scale=Vector2.ONE*(1-.025*prefs.amount())
	var t=tween(node,"entrance").set_parallel()
	t.tween_property(node,"modulate:a",1.0,TAB)
	t.tween_property(node,"scale",Vector2.ONE,TAB)

static func pulse(node,prefs,good):
	if prefs.quiet or not prefs.options.feedback: return
	node.pivot_offset=node.size*.5
	var t=tween(node)
	if good:
		t.tween_property(node,"scale",Vector2.ONE*(1+.035*prefs.amount()),PRESS)
		t.tween_property(node,"scale",Vector2.ONE,HOVER)
	else:
		for x in [-3,5,-2]: t.tween_property(node,"position:x",x*prefs.amount(),.07).as_relative()

static func count_up(label,pattern,value,prefs):
	label.text=pattern%value
	if prefs.moves("celebrate"):
		tween(label).tween_method(func(n): label.text=pattern%roundi(n),0.0,float(value),REVEAL)

static func stars(label,n,prefs):
	label.text="★".repeat(n)+"☆".repeat(3-n)
	if not prefs.moves("celebrate"): return
	label.text="☆☆☆"
	var t=tween(label)
	for i in range(1,n+1):
		t.tween_interval(.16)
		t.tween_callback(func(): label.text="★".repeat(i)+"☆".repeat(3-i))

