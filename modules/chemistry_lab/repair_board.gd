extends Control

const Rules=preload("res://modules/chemistry_lab/repair_rules.gd")
const Canvas=preload("res://modules/molecule_builder/molecule_canvas.gd")
const Art=preload("res://scripts/ui/molecule_art.gd")
signal edited(atom:int,structural:bool)
signal info(text:String,error:bool)
var graph
var explicit_h=true
var keep_atoms=false
var tool=""
var selected=-1
var held=-1
var origin=Vector2.ZERO
var cursor=Vector2.ZERO
var finger=-1
var dragging=false
var motion=true
var frozen=false
var highlight=-1
var pulse=0.0
var positive=true
static var textures={}
var targets=[]
const PAD=30.0

func _ready():
	add_to_group(&"touch_drag")
	custom_minimum_size.y=clampf(get_viewport_rect().size.y-385,255,410)
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	if textures.is_empty():
		for e in Canvas.ELEMENT_COLORS:
			var c=Canvas.ELEMENT_COLORS[e]
			textures[e]=Art.radial([Color.WHITE,c,c.darkened(.27)],Vector2(.28,.22))
	resized.connect(queue_redraw)
	set_process(false)

func point(id):
	if dragging and id==held: return cursor
	return Vector2.ONE*PAD+graph.atoms[id].position*(size-Vector2.ONE*PAD*2)

func normalized(pos):
	return ((pos-Vector2.ONE*PAD)/(size-Vector2.ONE*PAD*2)).clamp(Vector2.ZERO,Vector2.ONE)

func radius(id):
	if graph.atoms[id].element=="H": return 14
	return 20 if explicit_h else 23

# Relax bonded neighbors and repel close pairs. Layout never changes connectivity.
static func layout(g):
	var ids=g.atoms.keys()
	if ids.is_empty(): return
	var coords={}
	for j in ids.size():
		var id=ids[j]
		var near=Rules.neighbors(g,id)
		var parent=-1
		for other in near:
			if coords.has(other): parent=other
		if parent<0: coords[id]=Vector2(j*.74,0)
		else:
			var siblings=Rules.neighbors(g,parent).keys()
			var angle=siblings.find(id)*TAU/siblings.size()
			if siblings.size()==2: angle+=PI
			if g.atoms[id].element!="H": angle=0.38 if j%2 else -.38
			coords[id]=coords[parent]+Vector2.from_angle(angle)
	for step in 90:
		var delta={}
		for id in ids: delta[id]=Vector2.ZERO
		for i in ids.size():
			for j in range(i):
				var a=ids[i]
				var b=ids[j]
				var diff=coords[a]-coords[b]
				if diff.length()<.01: diff=Vector2.from_angle(i*2.4)*.02
				var d=diff.length()
				var force=maxf(0,1.52-d)*.12
				if g.bond_index(a,b)>=0: force=(1.05-d)*.23
				delta[a]+=diff.normalized()*force
				delta[b]-=diff.normalized()*force
		for id in ids: coords[id]+=delta[id].limit_length(.25)
	var bounds=Rect2(coords[ids[0]],Vector2.ZERO)
	for id in ids: bounds=bounds.expand(coords[id])
	var extent=Vector2(maxf(2.65,bounds.size.x),maxf(2.65,bounds.size.y))
	for id in ids: g.atoms[id].position=Vector2(.5,.5)+(coords[id]-bounds.get_center())/extent

	# Keep a tappable gap even on the smallest 300 × 255 board.
	var space=Vector2(236,192)
	for step in 45:
		var changed=false
		for i in ids.size():
			for j in range(i):
				var a=g.atoms[ids[i]]
				var b=g.atoms[ids[j]]
				var gap=62-9*int(a.element=="H")-9*int(b.element=="H")
				var d=(a.position-b.position)*space
				if d.length()>=gap-.1: continue
				if d.length()<.01: d=Vector2.from_angle(i)*.01
				var shift=d.normalized()*(gap-d.length())*.55/space
				a.position=(a.position+shift).clamp(Vector2.ZERO,Vector2.ONE)
				b.position=(b.position-shift).clamp(Vector2.ZERO,Vector2.ONE)
				changed=true
		if not changed: break

func free_point(id,preferred=Vector2.INF):
	if size.x<65 or size.y<65: return Vector2.ZERO
	var center=point(id) if id>=0 else size*.5
	var best=center
	var score=-INF
	for ring in [65,85,108]:
		for step in 16:
			var p=center+Vector2.from_angle(step*TAU/16)*ring
			if not Rect2(Vector2.ZERO,size).grow(-25).has_point(p): continue
			var space=1000.0
			for other in graph.atoms:
				space=minf(space,point(other).distance_to(p))
			var value=minf(space,80)-ring*.22
			if preferred.is_finite(): value-=preferred.distance_to(p)*.38
			if value>score:
				best=p
				score=value
	return best

func reject(id,text):
	flash(id,false)
	info.emit(text,true)

func flash(id,ok):
	highlight=id
	positive=ok
	pulse=1
	set_process(true)
	queue_redraw()

func _process(delta):
	pulse=maxf(0,pulse-delta*1.7)
	queue_redraw()
	if pulse<=0: set_process(false)

func nearest(pos,exclude=-1,extra=6):
	var closest=-1
	var distance=INF
	for id in graph.atoms:
		if id==exclude: continue
		var d=point(id).distance_to(pos)
		if d<=radius(id)+extra and d<distance:
			distance=d
			closest=id
	return closest

func bond_at(pos):
	var best=-1
	var dist=14.0
	for i in graph.bonds.size():
		var b=graph.bonds[i]
		var d=pos.distance_to(Geometry2D.get_closest_point_to_segment(pos,point(b.a),point(b.b)))
		if d<dist:
			best=i
			dist=d
	return best

func add(element,id,pos):
	if keep_atoms: return
	if id>=0 and Rules.free_slots(graph,id)<=0:
		reject(id,"Valența este completă. Alege un atom cu loc liber.")
		return
	if id>=0: pos=free_point(id,pos)
	var added=graph.add_atom(element,normalized(pos),id)
	if added>=0:
		if nearest(point(added),added,24)>=0: layout(graph)
		selected=-1
		edited.emit(added,true)
		queue_redraw()

func change_bond(a,b):
	var index=graph.bond_index(a,b)
	var order=graph.bonds[index].order if index>=0 else 0
	if tool=="×":
		if index>=0: graph.remove_bond(index)
		else: return
	else:
		var desired=order+1
		if desired>3 or (order>0 and (Rules.free_slots(graph,a)<=0 or Rules.free_slots(graph,b)<=0)):
			desired=1
		if order==1 and desired==1:
			reject(a,"Valență completă. Folosește × pentru a rupe legătura.")
			return
		if desired<order:
			# A damaged atom may still exceed its valence after the first correction.
			graph._remember()
			graph.bonds[index].order=desired
		elif not graph.set_bond(a,b,desired):
			reject(a,"Verifică valențele. C permite 4, O permite 2, N permite 3 și H permite 1.")
			return
	selected=-1
	edited.emit(a,true)
	queue_redraw()

func tap(pos):
	if frozen: return
	var id=nearest(pos,-1,2)
	var bond=bond_at(pos) if id<0 else -1
	for pair in targets:
		if pair[1].distance_to(pos)<16 and tool in Rules.Graph.VALENCE:
			add(tool,pair[0],pos)
			return
	if id>=0:
		if tool=="×":
			if keep_atoms:
				info.emit("Păstrează atomii. Atinge linia dintre ei pentru a o rupe.",false)
				return
			graph.remove_atom(id)
			selected=-1
			edited.emit(-1,true)
		elif tool in Rules.Graph.VALENCE:
			add(tool,id,pos)
		elif selected>=0 and selected!=id:
			change_bond(selected,id)
		else:
			selected=-1 if selected==id else id
			info.emit("Atinge al doilea atom pentru a-i lega.",false)
	elif bond>=0:
		var b=graph.bonds[bond]
		change_bond(b.a,b.b)
	elif tool in Rules.Graph.VALENCE:
		add(tool,nearest(pos,-1,32),pos)
	else: selected=-1
	queue_redraw()

func _can_drop_data(_pos,data):
	return not frozen and not keep_atoms and data is String and data in Rules.Graph.VALENCE

func _drop_data(pos,data):
	if Rect2(Vector2.ZERO,size).has_point(cursor): pos=cursor
	tool=data
	tap(pos)

func _gui_input(event):
	if frozen: return
	if (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT or event is InputEventScreenTouch) and event.pressed:
		if finger!=-1: return
		finger=event.index if event is InputEventScreenTouch else -2
		origin=event.position
		cursor=origin
		held=nearest(origin)
		accept_event()

func _input(event):
	if (event is InputEventMouseMotion or event is InputEventScreenDrag) and get_viewport().gui_is_dragging():
		cursor=get_global_transform_with_canvas().affine_inverse()*event.position
	if finger==-1 or not is_visible_in_tree(): return
	if finger>=0:
		if not (event is InputEventScreenTouch or event is InputEventScreenDrag) or event.index!=finger: return
	elif not (event is InputEventMouseMotion or event is InputEventMouseButton): return
	cursor=get_global_transform_with_canvas().affine_inverse()*event.position
	if origin.distance_to(cursor)>9 and held>=0: dragging=true
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and not event.pressed:
		var id=held
		var moved=dragging
		held=-1
		finger=-1
		dragging=false
		if not event.canceled and Rect2(Vector2.ZERO,size).has_point(cursor):
			if moved:
				var other=nearest(cursor,id,10)
				if other>=0 and graph.bond_index(id,other)<0:
					tool=""
					change_bond(id,other)
				elif nearest(cursor,id,18)<0:
					graph.move_atom(id,normalized(cursor))
					edited.emit(id,false)
			else: tap(cursor)
		get_viewport().set_input_as_handled()
	queue_redraw()

func _draw():
	var box=StyleBoxFlat.new()
	box.bg_color=Color("152f47")
	box.set_corner_radius_all(22)
	draw_style_box(box,Rect2(Vector2.ZERO,size))
	for x in range(14,int(size.x)-8,22):
		for y in range(14,int(size.y)-8,22): draw_circle(Vector2(x,y),1,Color("34526d"))
	targets.clear()
	for b in graph.bonds:
		var a=point(b.a)
		var z=point(b.b)
		for j in b.order:
			var shift=(z-a).normalized().orthogonal()*6*(j-(b.order-1)*.5)
			draw_line(a+shift,z+shift,Color("c9e6ff"),3.5,true)
	if tool in Rules.Graph.VALENCE and not frozen:
		for id in graph.atoms:
			if Rules.free_slots(graph,id)<=0: continue
			var p=free_point(id)
			if nearest(p,-1,12)>=0: continue
			targets.append([id,p])
			draw_dashed_line(point(id),p,Color("87d8c6"),2,5)
			draw_circle(p,13,Color("296358"))
			draw_circle(p,13,Color("90ffda"),false,1.5,true)
			draw_line(p-Vector2(6,0),p+Vector2(6,0),Color.WHITE,2)
			draw_line(p-Vector2(0,6),p+Vector2(0,6),Color.WHITE,2)
	for id in graph.atoms:
		var e=graph.atoms[id].element
		var p=point(id)
		var r=radius(id)
		var free=Rules.free_slots(graph,id)
		if frozen or id==selected or free<0 or explicit_h and free>0:
			draw_circle(p,r+3,Color("77f5b8") if frozen else Color("ff807e") if free<0 else Color("ffd478"))
		if id==highlight and pulse>0:
			draw_circle(p,r+5+(1-pulse)*9*int(motion),Color("85ffd0" if positive else "ff7575",pulse),false,4,true)
		Art.sphere(self,textures[e],p,r)
		var text=e
		if not explicit_h and free>0: text+="H"+Rules.sub(free)
		if text=="OH₂": text="H₂O"
		draw_string(get_theme_default_font(),p+Vector2(-r,6),text,HORIZONTAL_ALIGNMENT_CENTER,r*2,16 if text.length()>1 else 19,Color("112944"))
		for i in Rules.Graph.VALENCE[e]:
			var dot=p+Vector2((i-(Rules.Graph.VALENCE[e]-1)*.5)*6,r-5)
			draw_circle(dot,2.1,Color("21445a") if i<graph.used_valence(id) else Color.WHITE)

func owns_touch_drag(pos:Vector2,_diff:Vector2)->bool:
	return not frozen and nearest(pos)>=0
