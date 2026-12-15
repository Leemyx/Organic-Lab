extends "res://scripts/ui/scroll_art.gd"
const Art=preload("res://modules/adventure/portrait.gd")
const W=preload("res://modules/adventure/wardrobe.gd")
const PRIORITY={"idle":0,"think":1,"focus":2,"wave":3,"change":4,"correct":5,"encourage":5,"celebrate":6,"unlock":7}
const EXPRESSIONS={"think":9,"focus":4,"correct":5,"encourage":0,"celebrate":2,"unlock":10,"wave":6}
var style={}
var textures={}
var previous={}
var reaction={}
var state="idle"
var phase=0.0
var age=0.0
var next_blink=2.8
var full=false
var strength=1.0
var effects=true
var blend=1.0

func configure(a,prefs,large=false):
	full=large
	motion=prefs.moves("actors")
	strength=prefs.amount()
	effects=prefs.moves("celebrate")
	wear(a,false)

func wear(a,animate=true):
	style=a.duplicate(true)
	if motion and animate and is_visible_in_tree():
		previous=textures
		blend=0.0
		react("change")
	else:
		previous={}
		blend=1.0
	textures={}
	queue_redraw()

func react(kind):
	if not motion or (not effects and kind in ["celebrate","unlock"]) or PRIORITY[kind]<PRIORITY[state]: return
	state=kind
	age=0.0
	reaction={}
	if kind in EXPRESSIONS:
		var a=style.duplicate(true)
		a.face=EXPRESSIONS[kind]
		if kind=="focus": a.brow=5
		reaction=Art.expressions(a)

func tick(delta):
	phase+=delta
	age+=delta
	blend=minf(1,blend+delta*5)
	if blend>=1 and not previous.is_empty(): previous={}
	if phase>next_blink+.13: next_blink=phase+3.1+sin(phase)*.85
	if state!="idle" and age>=1.35:
		state="idle"
		reaction={}

func _draw():
	if style.is_empty(): return
	if textures.is_empty(): textures=Art.layers(style)
	var h=450 if full else 350
	var z=minf(size.x/310,size.y/h)
	var center=size*.5-Vector2(150,h*.5-26)*z
	var breath=sin(phase*2.2)*strength
	var beat=sin(PI*minf(1,age/1.35))*strength if state!="idle" else 0.0
	var cheer=beat if state in ["correct","unlock","celebrate"] else 0.0
	var tilt=sin(phase*.94)*.022*strength+beat*(.09 if state in ["think","encourage","wave"] else -.04)
	var sway=pow(maxf(0,sin(phase*.7)),6)*strength
	for key in Art.BOXES:
		if not full and key=="legs": continue
		var pivot=Vector2(150,290)
		var offset=Vector2.ZERO
		var angle=0.0
		var scale_y=1.0
		if key!="bg":
			offset.y=-cheer*8
			if key!="legs":
				offset+=Vector2(sway*3,breath*2)
				if key in ["head","face","rear"]:
					pivot=Vector2(150,161)
					angle=tilt
					if key=="rear": angle+=.013*breath
				if key=="body": scale_y+=breath*.006
				if key=="arm":
					pivot=Vector2(218,198)
					if state in ["wave","unlock","celebrate"]: angle=-beat*(1.86+.22*sin(age*17))
					elif state=="think": angle=beat*.52
					else: angle=-cheer*.56
		elif not full: scale_y=.73; pivot.y=0
		var m=Transform2D(angle,Vector2(z,z*scale_y),0,center+(pivot+offset)*z)
		m.origin-=m.basis_xform(pivot)
		draw_set_transform_matrix(m)
		var id="blink" if key=="face" and phase>next_blink else key
		var current=textures
		if key=="face" and not reaction.is_empty() and age>.08 and age<1.18: current=reaction
		if previous.has(id) and previous[id]!=current.get(id):
			draw_texture_rect(previous[id],Art.BOXES[key],false,Color(1,1,1,1-blend))
		if current.has(id):
			draw_texture_rect(current[id],Art.BOXES[key],false,Color(1,1,1,blend if previous.get(id)!=current[id] else 1.0))
	if effects and cheer>0:
		draw_set_transform(center,0,Vector2.ONE*z)
		for j in 10:
			var p=Vector2(150,147)+Vector2.from_angle(j*TAU/10)*(104+age*38)
			draw_circle(p,4*cheer,Color("ffcd65") if j%2 else Color("62dfce"))

