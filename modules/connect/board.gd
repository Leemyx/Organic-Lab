extends Control

signal linked(a:int,b:int)
signal selected_card(text:String)
const GREEN=Color("68efac")
const RED=Color("ff7f83")
const GOLD=Color("ffce69")
const INK=Color("142c46")
const NONE=Vector2i(-1,-1)
var puzzle:Dictionary
var solved:Array
var chosen=NONE
var held=NONE
var cursor=Vector2.ZERO
var finger=-1
var wrong=NONE
var last=NONE
var hint=NONE
var age=2.0
var motion=true
var large=false
var tint=Color("82deff")
var spacing=68.0
var minimum_spacing=62.0

func setup(data,answers,animate,big,color):
	puzzle=data
	solved=answers
	motion=animate
	large=big
	tint=color
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	var lines=2
	for text in puzzle.left+puzzle.right: lines=maxi(lines,text.count("\n")+1)
	var compact=maxi(puzzle.left.size(),puzzle.right.size())>=5
	spacing=maxf(54 if compact else 62,lines*16+10)
	if lines==5: spacing=62
	minimum_spacing=spacing
	set_process(false)
	resized.connect(queue_redraw)

func _ready():
	add_to_group(&"touch_drag")
	get_viewport().size_changed.connect(fit_height)
	fit_height()

func fit_height():
	var count=maxi(puzzle.left.size(),puzzle.right.size())
	var room=get_viewport_rect().size.y-315
	spacing=clampf(floorf(room/count),minimum_spacing,108.0)
	custom_minimum_size.y=count*spacing
	queue_redraw()

func column(side):
	return puzzle.left if side==0 else puzzle.right

func card(point):
	var w=size.x*.404
	var height=size.y/column(point.x).size()
	return Rect2(3 if point.x==0 else size.x-w-3,(point.y+.5)*height-spacing*.5+4,w,spacing-8)

func socket(point):
	var r=card(point)
	return Vector2(r.end.x if point.x==0 else r.position.x,r.get_center().y)

func hit(pos):
	for side in 2:
		for i in column(side).size():
			var p=Vector2i(side,i)
			if card(p).grow(3).has_point(pos): return p
	return NONE

func remaining(p):
	var count=0
	for e in puzzle.edges:
		if e[p.x]==p.y and Vector2i(e[0],e[1]) not in solved: count+=1
	return count

func press(p,pos):
	held=p
	cursor=pos
	queue_redraw()

func release(p):
	var origin=held
	held=NONE
	finger=-1
	queue_redraw()
	if p==NONE or origin==NONE: return
	var start=origin if origin.x!=p.x else chosen
	if start!=NONE and start.x!=p.x:
		var pair=Vector2i(start.y,p.y) if start.x==0 else Vector2i(p.y,start.y)
		chosen=NONE
		if pair not in solved: linked.emit(pair.x,pair.y)
	else:
		chosen=NONE if p==chosen else p
		if chosen!=NONE:
			selected_card.emit("Alege o carte din cealaltă coloană.")

# Only claim a gesture that starts on a card. The middle lane remains scrollable.
func _gui_input(event):
	if event is InputEventScreenTouch and event.pressed and held==NONE:
		var p=hit(event.position)
		if p!=NONE:
			finger=event.index
			press(p,event.position)
			accept_event()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and held==NONE:
		var p=hit(event.position)
		if p!=NONE:
			press(p,event.position)
			accept_event()

func _input(event):
	if held==NONE or not is_visible_in_tree(): return
	if finger>=0:
		if not (event is InputEventScreenTouch or event is InputEventScreenDrag) or event.index!=finger: return
	elif not (event is InputEventMouseMotion or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT)): return
	cursor=get_global_transform_with_canvas().affine_inverse()*event.position
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and not event.pressed:
		release(NONE if event.canceled else hit(cursor))
		get_viewport().set_input_as_handled()
	queue_redraw()

func flash(pair,ok):
	hint=NONE
	wrong=NONE if ok else pair
	last=pair if ok else NONE
	age=0.0
	set_process(true)
	queue_redraw()

func _process(delta):
	age+=delta
	if age>.72:
		wrong=NONE
		last=NONE
		set_process(false)
	queue_redraw()

func wire(pair,color,amount=1.0):
	var a=socket(Vector2i(0,pair.x))
	var b=socket(Vector2i(1,pair.y))
	var path=PackedVector2Array()
	var dx=Vector2((b.x-a.x)*.5,0)
	for i in 21:
		path.append(a.bezier_interpolate(a+dx,b-dx,b,amount*i/20.0))
	draw_polyline(path,INK,7,true)
	draw_polyline(path,color,3.5,true)

func tile(rect,color):
	var style=StyleBoxFlat.new()
	style.set_corner_radius_all(13)
	style.bg_color=color
	draw_style_box(style,rect)

func write_card(rect,text):
	var font=get_theme_default_font()
	if text=="H\n│\nH–C–H\n│\nH":
		var mid=rect.get_center()
		for v in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.ZERO]:
			var offset=v*Vector2(28,17)
			draw_line(mid+offset*.43,mid+offset*.56,INK,2)
			draw_string(font,mid+offset+Vector2(-8,5),"C" if v==Vector2.ZERO else "H",HORIZONTAL_ALIGNMENT_CENTER,16,13,INK)
		return
	var lines=text.split("\n")
	var px=(20 if large else 18)+int(spacing>=80)*3
	var width=rect.size.x-14
	while px>13:
		var fits=font.get_height(px)*lines.size()<rect.size.y-2
		for line in lines:
			if font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width: fits=false
		if fits: break
		px-=1
	var y=rect.get_center().y-font.get_height(px)*lines.size()/2.0+font.get_ascent(px)
	for line in lines:
		var measure=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		var scale_x=minf(1,width/maxf(measure,1))
		draw_set_transform(Vector2(rect.get_center().x-measure*scale_x*.5,y),0,Vector2(scale_x,1))
		draw_string(font,Vector2.ZERO,line,HORIZONTAL_ALIGNMENT_LEFT,-1,px,INK)
		draw_set_transform(Vector2.ZERO)
		y+=font.get_height(px)

func _draw():
	if puzzle.is_empty(): return
	if spacing>=80:
		for i in range(12,int(size.y),18):
			for j in [-1,0,1]:
				draw_circle(Vector2(size.x*.5+j*17,i),1.4,Color(tint,.25))
	for pair in solved:
		wire(pair,GREEN,clampf(age*5,.02,1) if motion and pair==last else 1.0)
	if wrong!=NONE: wire(wrong,RED)
	if held!=NONE:
		draw_line(socket(held),cursor,GOLD,4,true)
		draw_circle(cursor,6,GOLD)
	for side in 2:
		for i in column(side).size():
			var p=Vector2i(side,i)
			var r=card(p)
			var done=false
			for pair in solved:
				if pair[side]==i: done=true
			var color=Color("e4f5ff") if side==0 else tint
			if done: color=GREEN if remaining(p)==0 else Color("aff7dd")
			if p==chosen or p==held or hint[side]==i:
				color=GOLD
				tile(r.grow(4),Color.WHITE)
			if wrong[side]==i: color=RED
			tile(r.grow(2),INK)
			tile(r,color)
			write_card(r,column(side)[i])
			var dot=socket(p)
			draw_circle(dot,7,INK)
			draw_circle(dot,4,color)
	if motion and last!=NONE and age>.15:
		var t=(age-.15)/.57
		var center=socket(Vector2i(1,last.y))
		for i in 10:
			var pos=center+Vector2.RIGHT.rotated(i*TAU/10)*(8+32*t)
			draw_circle(pos,3*(1-t),GOLD if i%2 else GREEN)

func owns_touch_drag(pos:Vector2,diff:Vector2)->bool:
	return hit(pos)!=NONE and absf(diff.x)>absf(diff.y)*0.45
