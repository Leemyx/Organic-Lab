extends Control
# Draw on a fixed illustration plane so landmarks scale with their cards.
var zone = 0
var look = [0,0,0,0,0]
var motion = true
var phase = 0.0
const SKY = ["ffdfc9","ded5ff","b5ebff","ffd2df","c9f4e2","ffeab0","fce5ee"]
const INK = Color("534069")
const WHITE = Color("fff9eb")
const ROSE = Color("ed6985")
const GOLD = Color("ffcf57")
const BLUE = Color("75bde9")
const MINT = Color("67d2b7")
const LILAC = Color("ab91e4")

func _process(delta):
	if motion and is_visible_in_tree():
		phase += delta
		queue_redraw()

func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,c,true,-1,true)

func line(x,y,u,v,c,w=2):
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func tower(x,y,c):
	box(x-13,y,26,35-y,WHITE)
	box(x+6,y,7,35-y,Color("ead6df"))
	line(x,y,x,y-44,INK)
	box(x,y-44,15,8,GOLD)
	draw_colored_polygon(PackedVector2Array([Vector2(x-19,y+3),Vector2(x,y-36),Vector2(x+19,y+3)]),c)
	dot(x,y+16,5,INK)
	box(x-5,y+16,10,10,INK)

func _draw():
	draw_set_transform(size/2,0,Vector2.ONE*min(size.x/180,size.y/120))
	var bob = sin(phase*2)*3
	for x in [-64,50]:
		dot(x,-20,11,WHITE)
		dot(x+12,-25,15,WHITE)
		dot(x+25,-19,10,WHITE)
	if zone == 6:
		var hair = [INK,Color("ac553a"),LILAC][look[0]]
		var coat = [WHITE,MINT,LILAC][look[1]]
		dot(-12,46,32,coat)
		box(-25,28,26,30,[ROSE,BLUE,GOLD][look[2]])
		dot(-12,-10,37,hair)
		if look[0]: dot(-40,-32,18,hair)
		dot(-12,-6,30,Color("ffcb9f"))
		dot(-27,-28,14,hair)
		for x in [-23,0]:
			dot(x,-6,3,INK)
			if look[3]: draw_arc(Vector2(x,-6),10,0,TAU,32,INK if look[3]==1 else GOLD,2,true)
		if look[4]==0: draw_arc(Vector2(-12,4),7,0,PI,16,INK,2,true)
		else: dot(-12,10,4,INK)
		line(54,5+bob,35,-15+bob,INK,4)
		line(54,5+bob,74,-15+bob,INK,4)
		dot(35,-15+bob,10,MINT)
		dot(74,-15+bob,10,GOLD)
		dot(54,5+bob,19,BLUE)
		for x in [48,60]: dot(x,4+bob,2,INK)
		draw_arc(Vector2(54,9+bob),4,0,PI,12,INK,2)
	else:
		draw_set_transform(size/2,0,Vector2.ONE*min(size.x/180,size.y/120)*Vector2(1,0.26))
		dot(0,133,77,Color("c39386"))
		dot(0,110,78,BLUE if zone==2 else MINT)
		draw_set_transform(size/2,0,Vector2.ONE*min(size.x/180,size.y/120))
		match zone:
			0:
				for x in [-54,53]:
					box(x-3,0,6,31,INK)
					dot(x,0,16,MINT)
					dot(x-5,-6,7,Color("bbed97"))
				box(-34,-5,68,37,WHITE)
				box(15,-32,11,26,ROSE)
				for i in 3: dot(19+i*5,-39-i*5+bob,5,WHITE)
				draw_colored_polygon(PackedVector2Array([Vector2(-44,0),Vector2(0,-34),Vector2(44,0)]),ROSE)
				dot(0,16,9,INK)
				box(-9,16,18,16,INK)
				for x in [-25,25]: dot(x,12,6,GOLD)
				for x in [-43,-34,36,44]: dot(x,30,4,ROSE)
			1:
				for x in [-49,46,-24,24,0]:
					var top = -48+abs(x)
					var c = BLUE if x==0 else LILAC
					draw_colored_polygon(PackedVector2Array([Vector2(x,top),Vector2(x+15,top+18),Vector2(x+11,31),Vector2(x-12,31),Vector2(x-16,top+18)]),c)
					draw_colored_polygon(PackedVector2Array([Vector2(x,top),Vector2(x,30),Vector2(x-16,top+18)]),c.lightened(0.5))
					line(x-13,top+19,x,top+10,WHITE)
				for x in [-29,0,29]: dot(x,25,6,WHITE)
			5:
				for x in [-34,34,0]: tower(x,-12 if x==0 else 2,LILAC)
				box(-47,32,94,7,MINT)
				dot(0,-24,5,GOLD)
			2:
				for p in [Vector2(-42,-18),Vector2(40,-20),Vector2(16,28)]:
					line(0,bob,p.x,p.y+bob,INK,7)
					draw_circle(p+Vector2(0,bob),15,WHITE)
				dot(0,bob,24,ROSE)
				dot(-6,bob-8,6,WHITE)
			3:
				for x in [-36,22]:
					box(x,-23,15,52,ROSE)
					for i in 3: dot(x+8+i*7,-31-i*9+bob,5+i,WHITE)
				box(-46,0,92,32,LILAC)
				for x in [-30,0,30]: dot(x,15,8,GOLD)
			4:
				box(-34,0,68,32,Color("ae6947"))
				box(-36,-6,72,12,GOLD)
				box(-6,2,12,14,GOLD)
				draw_string(ThemeDB.fallback_font,Vector2(-12,-12+bob),"?",0,-1,40,INK)
	for i in 4:
		var x = [-70,66,40,-48][i]
		var y = [3,-4,-40,-37][i]+bob
		line(x-4,y,x+4,y,WHITE)
		line(x,y-5,x,y+5,WHITE)
