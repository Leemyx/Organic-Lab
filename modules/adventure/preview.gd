extends Control

const INK=Color("493963")
const MINT=Color("79e2c1")
const GOLD=Color("ffd377")
const PINK=Color("ffa6bc")
const BLUE=Color("93ccff")
var game=0
var live=false
var left_text="H₂O"
var right_text="2   16"
var tilt=0.0
var positive=2
var negative=2
var pos_charge=2
var neg_charge=1
var plus="Mg²⁺"
var minus="Cl⁻"

# Only the six menu illustrations start this short, one-shot animation.
var preview_tween: Tween
var progress := 1.0:
	set(value):
		progress = value
		queue_redraw()

func play_preview(delay := 0.0):
	if preview_tween: preview_tween.kill()
	preview_tween = create_tween()
	preview_tween.tween_property(self,"progress",1.0,0.85).from(0.0).set_delay(delay)

func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func block(x,y,w,h,color,r=7):
	var box=StyleBoxFlat.new()
	box.bg_color=color
	box.set_corner_radius_all(r)
	box.border_color=INK
	box.set_border_width_all(1)
	draw_style_box(box,Rect2(x,y,w,h))

func text_at(s,x,y,w,px=15):
	var f=get_theme_default_font()
	while px>9 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w: px-=1
	draw_string(f,Vector2(x,y+px*.34),s,HORIZONTAL_ALIGNMENT_CENTER,w,px,INK)

func chip(x,y,w,h,s,c=Color.WHITE,px=15):
	block(x,y,w,h,c)
	text_at(s,x,y+h/2.0,w,px)

func arrow(a,b):
	var dir=(b-a).normalized()
	draw_line(a,b,INK,2,true)
	for t in [-.55,.55]: draw_line(b,b-dir.rotated(t)*7,INK,2,true)

func _draw():
	var scale_factor=minf(size.x/160.0,size.y/100.0)
	draw_set_transform((size-Vector2(160,100)*scale_factor)*.5,0,Vector2.ONE*scale_factor)
	var pulse := sin(PI*progress)
	match game:
		0:
			chip(6,8,43,25,"Fe")
			chip(109,8,45,25,"Cu")
			arrow(Vector2(79,31),Vector2(118,60))
			chip(59+38*pulse,3+30*pulse,42,25,"O₂",Color.WHITE.lerp(GOLD,pulse))
			for i in 2:
				var x=7+79*i
				block(x+4,65,60,29,MINT if not i else GOLD)
				block(x,59,68,9,Color.WHITE)
				text_at(["Metal","Nemetal"][i],x,80,68,13)
		1:
			arrow(Vector2(39,50),Vector2(59,50))
			arrow(Vector2(99,50),Vector2(116,50))
			chip(0,29,39,42,"CaO")
			if pulse > 0.45:
				chip(54,26,51,48,"Ca(OH)₂",MINT,14)
			else:
				chip(60,26,39,48,"?",GOLD,25)
			chip(117,29,43,42,"CaCO₃",MINT)
			text_at("+ H₂O",21,16,47,12)
			text_at("+ CO₂",90,82,47,12)
		2:
			for i in 3:
				chip(2,4+i*32,76,26,["Metal","Perioada 3","Z = 12"][i],MINT if i==int(progress*3) else Color.WHITE,13)
				arrow(Vector2(80,17+i*32),Vector2(108,40+i*10))
			if progress > 0.67 and progress < 0.96:
				chip(110,21,47,58,"Mg",MINT,20)
			else:
				chip(110,21,47,58,"?",GOLD,27)
		3: draw_ions()
		4:
			var path=[0,1,5,6,10,11].slice(0,1+int(progress*6))
			for i in 12:
				chip(3+(i%4)*39,4+int(i/4)*32,36,29,["Li","Mg","S","N","O","Al","K","Cl","F","C","Ca","Na"][i],MINT if i in path else Color.WHITE,14)
		5: draw_scale()

func draw_ions():
	if positive==0 and negative==0:
		chip(4,21,67,57,plus,BLUE)
		chip(89,21,67,57,minus,PINK)
		for i in pos_charge: draw_circle(Vector2(71,50+14*(i-(pos_charge-1)*.5)),5,INK)
		for i in neg_charge: draw_circle(Vector2(90,50+14*(i-(neg_charge-1)*.5)),5,Color.WHITE)
		return
	var n=maxi(1,maxi(positive,negative))
	var step=90.0/n
	for side in 2:
		var total=positive if not side else negative
		var charge=pos_charge if not side else neg_charge
		var c=BLUE if not side else PINK
		var x=(8 if not side else 81) + (1 if side else -1)*7*(1-progress)
		for i in int(total/charge):
			var y=5+i*charge*step
			block(x,y,71,charge*step-1,c,5)
			text_at(plus if not side else minus,x+3,y+charge*step*.5,64,13 if step<20 else 17)
	for i in n:
		var pt=Vector2(80,5+(i+.5)*step)
		var r=minf(6,step*.39)
		draw_circle(pt,r+1,INK)
		draw_circle(pt,r,MINT if i<mini(positive,negative) else Color.WHITE)
		if i<mini(positive,negative): draw_circle(pt,r*.4,INK)

func draw_scale():
	var pivot=Vector2(80,34)
	block(75,34,10,56,GOLD)
	block(50,86,60,10,BLUE)
	var arm=Vector2(45,0).rotated(tilt + 0.24*sin(progress*TAU)*(1-progress))
	draw_line(pivot-arm,pivot+arm,INK,4,true)
	draw_circle(pivot,7,INK)
	draw_circle(pivot,4,GOLD)
	for side in [-1,1]:
		var tip=pivot+side*arm
		for v in [-29,29]: draw_line(tip,tip+Vector2(v,33),INK,1.3,true)
		block(tip.x-33,tip.y+31,66,7,MINT)
		if side==1 and not live:
			chip(tip.x-27,tip.y+9,21,22,"2",GOLD)
			chip(tip.x-4,tip.y+9,31,22,"16",GOLD)
		else:
			chip(tip.x-34,tip.y+8,68,24,left_text if side<0 else right_text,Color.WHITE if side<0 else GOLD,14)

func animate_balance(from,to,animate):
	tilt=from
	if animate:
		var tween=create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_method(func(x): tilt=x; queue_redraw(),from,to,.3)
	else:
		tilt=to
		queue_redraw()
