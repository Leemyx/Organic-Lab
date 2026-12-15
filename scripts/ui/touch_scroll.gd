extends Node
## Resolve the gesture before delivering a click, including over STOP controls.
## Lives after the UI in the tree so it sees touches before the board handlers.

const SLOP := 10.0
const HOLD_MS := 220
const DECAY := 7.5
var scroll: ScrollContainer
var finger := -1
var start := Vector2.ZERO
var last := Vector2.ZERO
var last_time := 0
var started := 0
var braking := false
var popup_closed := -1
var speed := 0.0
var offset := 0.0
enum Mode { WAIT, SCROLL, DRAG, IGNORE, TABS }
var tab_strip:ScrollContainer
var mode := Mode.WAIT

func _ready():
	set_process(false)
	scroll.resized.connect(stop)
	get_tree().node_added.connect(_watch_popup)
	for picker in scroll.find_children("*","OptionButton",true,false):
		_watch_popup(picker)

func _watch_popup(node:Node):
	if node is OptionButton:
		var popup=node.get_popup()
		if not popup.popup_hide.is_connected(_popup_hidden):
			popup.popup_hide.connect(_popup_hidden)

func _popup_hidden():
	popup_closed=Engine.get_process_frames()

func stop():
	set_process(false)
	speed = 0.0
	var dragging := mode == Mode.DRAG and finger >= 0
	finger = -1
	mode = Mode.WAIT
	if dragging and is_inside_tree():
		_mouse(last,false,true)

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		stop()

func _mouse(at: Vector2, down: bool, canceled := false):
	var click := InputEventMouseButton.new()
	click.position = at
	click.global_position = at
	click.button_index = MOUSE_BUTTON_LEFT
	click.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	click.pressed = down
	click.canceled = canceled
	get_viewport().push_input(click,true)

func _motion(at: Vector2):
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	move.relative = at-last
	move.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(move,true)

func _gesture(diff: Vector2) -> Mode:
	var vertical := absf(diff.y) > absf(diff.x)
	var bar := scroll.get_v_scroll_bar()
	var scrollable := bar.max_value > bar.page
	if not vertical:
		for strip in get_tree().get_nodes_in_group("studio_tabs"):
			if strip.is_visible_in_tree() and strip.get_global_rect().has_point(start):
				tab_strip=strip
				return Mode.TABS
	if scroll.get_global_rect().has_point(start):
		for node in get_tree().get_nodes_in_group(&"touch_drag"):
			if not node.is_visible_in_tree(): continue
			var local: Vector2 = node.get_global_transform_with_canvas().affine_inverse()*start
			if not Rect2(Vector2.ZERO,node.size).has_point(local): continue
			if node.has_method("owns_touch_drag"):
				if node.owns_touch_drag(local,diff): return Mode.DRAG
			elif not scrollable or not vertical or Time.get_ticks_msec()-started >= HOLD_MS:
				return Mode.DRAG
	if vertical and scrollable:
		return Mode.SCROLL
	return Mode.IGNORE

func _input(event: InputEvent):
	# The root viewport dispatches one mouse sequence per touch. Popup windows
	# keep their native input and physical mouse events are left alone.
	if event is InputEventMouse and event.device == -1:
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		if event is InputEventMouseButton and event.pressed and is_processing(): stop()
		return
	get_viewport().set_input_as_handled()
	var now := Time.get_ticks_msec()
	if event is InputEventScreenTouch and event.pressed:
		if Engine.get_process_frames()==popup_closed: return
		if finger >= 0 and finger != event.index: return
		braking = is_processing() and absf(speed)>120
		stop()
		finger=event.index
		start=event.position
		last=start
		started=now
		last_time=now
		offset=scroll.scroll_vertical
		return
	if event.index!=finger: return
	var at: Vector2=event.position
	if event is InputEventScreenDrag:
		if mode==Mode.WAIT:
			if start.distance_to(at)<SLOP: return
			mode=_gesture(at-start)
			if mode==Mode.DRAG: _mouse(start,true)
		if mode==Mode.DRAG:
			_motion(at)
		elif mode==Mode.TABS and is_instance_valid(tab_strip):
			tab_strip.scroll_horizontal+=roundi(last.x-at.x)
		elif mode==Mode.SCROLL:
			var delta_y := last.y-at.y
			_move(delta_y)
			var rate := delta_y*1000.0/maxi(now-last_time,8)
			speed=lerpf(speed,clampf(rate,-2400,2400),0.45)
		last=at
		last_time=now
		return
	finger=-1
	if mode==Mode.DRAG:
		_mouse(at,false,event.canceled)
	elif not event.canceled:
		if mode==Mode.WAIT and not braking and at.distance_to(start)<SLOP:
			_mouse(start,true)
			_mouse(start,false)
		elif mode==Mode.SCROLL and now-last_time<90 and absf(speed)>80:
			set_process(true)
	mode=Mode.WAIT

func _move(amount:float):
	var bar := scroll.get_v_scroll_bar()
	offset=clampf(offset+amount,0,maxf(0,bar.max_value-bar.page))
	scroll.scroll_vertical=roundi(offset)

func _process(delta:float):
	var previous := offset
	_move(speed*minf(delta,0.05))
	speed*=exp(-DECAY*delta)
	if absf(speed)<15 or is_equal_approx(previous,offset):
		set_process(false)
