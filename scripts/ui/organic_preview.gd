extends Control

const Words = preload("res://scripts/data/words.gd")
const INK = Color("101c2c")
const MINT = Color("65d6be")
const GOLD = Color("e6b875")
const RED = Color("ff8686")
var kind: int
var accent: Color
var reveal := 1.0:
	set(value):
		reveal = value
		queue_redraw()
var animation: Tween

func animate(enabled: bool):
	if animation: animation.kill()
	reveal = 1.0
	if enabled and is_visible_in_tree():
		animation = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		animation.tween_property(self,"reveal",1.0,0.55).from(0.0)

func box(rect: Rect2, color: Color, radius: int):
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func caption(center: Vector2, value: String, width: float, color := INK, px := 16):
	var font := get_theme_default_font()
	while px > 10 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > width:
		px -= 1
	draw_string(font,center+Vector2(-width/2,(font.get_ascent(px)-font.get_descent(px))/2),value,HORIZONTAL_ALIGNMENT_CENTER,width,px,color)

func _draw():
	box(Rect2(Vector2.ZERO,size),INK,13)
	var zoom := minf(size.x/176,size.y/124)
	draw_set_transform(size/2-Vector2(88,62)*zoom,0,Vector2.ONE*zoom)
	for x in range(8,176,16):
		for y in range(6,124,16):
			draw_circle(Vector2(x,y),1,Color(accent,0.16))
	match kind:
		0: puzzle(["C₂H₄","C₂H₆"],["Etenă","Etan"],[0,1])
		1: methane(Vector2(83,65),1.0,false)
		2: puzzle(["CH₄","C₂H₄","C₂H₂"],["Etină","Metan","Etenă"],[1,2,0])
		3:
			methane(Vector2(39,62),0.64,true)
			methane(Vector2(138,62),0.64,false)
			var tip := Vector2(96+4*reveal,62)
			draw_line(Vector2(78,62),tip,GOLD,3,true)
			draw_polyline([tip+Vector2(-7,-7),tip,tip+Vector2(-7,7)],GOLD,3,true)
			caption(Vector2(39,111),"!",20,RED,19)
			draw_polyline([Vector2(130,110),Vector2(136,116),Vector2(146,105)],MINT,3,true)

func puzzle(left: Array,right: Array,order: Array):
	var pair := kind == 0
	var step := 52 if pair else 36
	var start := 36 if pair else 26
	var w := 65 if pair else 57
	var h := 43 if pair else 29
	for i in left.size():
		var tone: Color = [accent,MINT if not pair else accent.lightened(0.48),GOLD][i]
		var a := Vector2(7+w,start+i*step)
		var b := Vector2(169-w,start+order[i]*step)
		var end := a.lerp(b,reveal)
		draw_line(a,end,INK,7,true)
		draw_line(a,end,tone,3,true)
		for side in 2:
			var pos := a-Vector2(w/2.0,0) if side==0 else b+Vector2(w/2.0,0)
			var rect := Rect2(pos-Vector2(w,h)/2,Vector2(w,h))
			box(Rect2(rect.position+Vector2(0,3),rect.size),tone.darkened(0.65),7)
			box(rect,tone,7)
			if side: box(rect.grow(-2),INK.lightened(0.07),6)
			caption(pos,Words.say(right[order[i]]) if side else left[i],w-6,tone if side else INK,17 if pair else 15)

func methane(center: Vector2, s: float, missing: bool):
	var atoms := [Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT,Vector2.UP]
	for direction in atoms:
		var target: Vector2 = center+direction*40*s
		if direction==Vector2.UP:
			if missing:
				draw_arc(target,11,0,TAU,32,RED,2,true)
				caption(target,"?",18,RED)
				continue
			if kind==1:
				target += Vector2(30,-8)*(1-reveal)
				draw_arc(target,18,0,TAU,40,MINT,1.5,true)
				draw_polyline([Vector2(126,11),Vector2(112,19),Vector2(120,20)],MINT,2,true)
		draw_line(center,target,accent,4*s,true)
		atom(target,14*s,"H",MINT if direction==Vector2.UP else Color("e8eef5"))
	atom(center,19*s,"C",accent)

func atom(pos: Vector2,r: float,value: String,color: Color):
	draw_circle(pos,r,color.darkened(0.42),true,-1,true)
	draw_circle(pos-Vector2(0,r*0.12),r*0.9,color,true,-1,true)
	draw_circle(pos-Vector2.ONE*r*0.44,r*0.15,Color.WHITE,true,-1,true)
	caption(pos,value,2*r,INK,clampi(int(r*1.3),12,19))
