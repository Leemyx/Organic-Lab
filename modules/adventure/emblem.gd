extends Control
const Series=preload("res://modules/adventure/series.gd")
const INK=Color("483453")
const PALETTE=["ef7383","5684de","9672db","21b497","5ba1ca","ed9540","bd598e","5285ae","b164d9","dc7853","5c70bf","299e9d"]
var badge=-1
var count=0
var lit=true
var motion=true
var celebrate=false
var t=0.0
var flame
var last_key=""
static var flames={}

func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	set_process(motion and (badge<0 or celebrate))

func _process(delta):
	if not is_visible_in_tree(): return
	t+=delta
	if badge>=0 and t>2: set_process(false)
	queue_redraw()

func fire():
	var rank=Series.rank_for(count)
	var color=Series.COLORS[rank] if lit else "9c90ae"
	if color in flames: return flames[color]
	var core=["ffe779","ffb955","ff88dc","73ebff","b2ff94","fff393","55eaff"][rank] if lit else "dfd9ed"
	var svg="""<svg xmlns="http://www.w3.org/2000/svg" width="120" height="136">
	<defs><linearGradient id="f" x1="0" x2="0.3" y2="1"><stop stop-color="#CORE"/><stop offset=".55" stop-color="#FIRE"/><stop offset="1" stop-color="#FIRE"/></linearGradient></defs>
	<path fill="url(#f)" stroke="#FIRE" stroke-width="4" d="M56 5C60 40 12 43 26 77Q13 69 12 56C-12 158 132 152 107 57Q104 44 92 33Q96 59 82 62C91 34 70 10 56 5Z"/>
	<path fill="#CORE" d="M56 52C61 70 25 83 41 111C48 127 80 123 86 105C92 85 74 77 74 68Q74 83 66 86Q69 68 56 52"/>
	<path fill="white" opacity=".9" d="M59 87C61 99 44 103 54 115C68 127 80 101 59 87Z"/>
	<path fill="none" stroke="white" stroke-width="5" stroke-linecap="round" opacity=".68" d="M37 59Q40 50 49 43"/>
	</svg>"""
	var img=Image.new()
	img.load_svg_from_string(svg.replace("CORE",core).replace("FIRE",color),1.8)
	flames[color]=ImageTexture.create_from_image(img)
	return flames[color]

func disk(x,y,r,c):
	draw_circle(Vector2(x,y),r,c,true,-1,true)

func stroke(x,y,a,b,c,w=3):
	draw_line(Vector2(x,y),Vector2(a,b),c,w,true)

func star(pos,r,c):
	if r<0.25: return
	var pts=PackedVector2Array()
	for j in 10: pts.append(pos+Vector2.from_angle(j*PI/5-PI/2)*r*(1 if j%2==0 else .48))
	draw_colored_polygon(pts,c)

func _draw():
	var unit=minf(size.x,size.y)/100.0
	var rank=Series.rank_for(count)
	var accent=Color(Series.COLORS[rank] if badge<0 else PALETTE[badge%PALETTE.size()])
	if not lit: accent=Color("988eaa")
	var pulse=1.0
	if motion and lit and badge<0: pulse+=.035*sin(t*4)
	if motion and celebrate and t<.75: pulse*=1-.55*exp(-5*t)*cos(12*t)
	draw_set_transform(size*.5,0,Vector2.ONE*unit*pulse)
	if badge<0:
		if lit:
			disk(0,4,45,Color(accent,.12))
			for i in 3+rank:
				var theta=i*TAU/(3+rank)+t*.26
				star(Vector2.from_angle(theta)*43,3+sin(t*3+i),accent)
		draw_texture_rect(fire(),Rect2(-39,-46,78,91),false)
		if lit and rank>=4: draw_arc(Vector2.ZERO,46,-.45,3.6,48,Color("ffb84c"),2,true)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(-22,8),Vector2(-32,46),Vector2(-16,39),Vector2(-7,49),Vector2(0,10),Vector2(8,49),Vector2(20,39),Vector2(32,47),Vector2(21,8)]),accent.darkened(.18))
		disk(0,-6,40,INK)
		disk(0,-6,37,Color("ffd877") if lit else Color("cbc4d5"))
		disk(0,-6,31,accent)
		draw_arc(Vector2(0,-6),34,3.4,5.4,24,Color.WHITE,2,true)
		symbol(badge%12)
		for i in mini(3,1+int(badge/12)): star(Vector2((i-int(badge/12)*.5)*14,24),6,Color("fff4ba"))
	if celebrate and motion and t<1.9:
		for j in 22:
			var f=fmod(t*.7+j*.119,1.0)
			var p=Vector2.from_angle(j*2.4)*(20+f*54)
			star(p,5*(1-f),Color(Color(PALETTE[j%12]),1-f))

func symbol(i):
	var c=Color.WHITE
	match i:
		0:
			for j in 3:
				var x=j*14-14
				stroke(x,10,x,[-15,-24,-10][j],c,9)
		1:
			stroke(-15,4,-3,-15,c)
			stroke(-3,-15,15,-1,c)
			for v in [Vector2(-15,4),Vector2(-3,-15),Vector2(15,-1)]: disk(v.x,v.y,7,c)
		2:
			draw_arc(Vector2(-5,-10),12,0,TAU,32,c,5,true)
			stroke(4,-1,17,12,c,6)
		3:
			for x in [-12,12]: stroke(x-8,-6,x+8,-6,c,5)
			stroke(-12,-14,-12,2,c,5)
		4:
			draw_polyline(PackedVector2Array([Vector2(-17,8),Vector2(-17,-9),Vector2(3,-9),Vector2(3,-20),Vector2(16,-20)]),c,5,true)
			star(Vector2(16,-20),8,Color("ffe89b"))
		5:
			stroke(0,-20,0,10,c)
			stroke(-10,10,10,10,c)
			stroke(-20,-15,20,-15,c)
			for x in [-14,14]:
				stroke(x,-15,x,-3,c)
				draw_arc(Vector2(x,-3),7,0,PI,12,c,4,true)
		6:
			draw_polyline(PackedVector2Array([Vector2(-17,-7),Vector2(-4,6),Vector2(17,-18)]),c,7,true)
		7: star(Vector2(0,-6),22,c)
		8:
			for x in [-9,9]:
				draw_rect(Rect2(x-6,-20,12,28),c,false,3)
				disk(x,-7,3,c)
		9:
			for y in [-16,3]:
				stroke(-14,y,14,-13-y,c,3)
				disk(-14,y,5,c)
				disk(14,y,5,c)
		10:
			for a in 3:
				var arc=PackedVector2Array()
				for j in 41: arc.append(Vector2(cos(j*TAU/40)*23,sin(j*TAU/40)*8).rotated(a*PI/3)+Vector2(0,-6))
				draw_polyline(arc,c,2,true)
			disk(0,-6,4,c)
		11:
			draw_colored_polygon(PackedVector2Array([Vector2(-21,-18),Vector2(-10,-7),Vector2(0,-23),Vector2(10,-7),Vector2(21,-18),Vector2(15,6),Vector2(-15,6)]),c)
			stroke(-14,11,14,11,c)
