extends Control
## Decorative animation pauses outside the visible slice of a scrolling page.
var motion := true:
	set(value):
		motion=value
		if is_node_ready(): sync_motion()
var clip_view: ScrollContainer
var elapsed := 0.0

func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
	var parent=get_parent()
	while parent and not parent is ScrollContainer:
		parent=parent.get_parent()
	clip_view=parent
	if clip_view:
		clip_view.get_v_scroll_bar().value_changed.connect(_scroll_changed,CONNECT_DEFERRED)
		clip_view.resized.connect(sync_motion,CONNECT_DEFERRED)
	visibility_changed.connect(sync_motion)
	resized.connect(sync_motion)
	sync_motion()

func _scroll_changed(_value):
	sync_motion()

func animates():
	return true

func sync_motion():
	var visible_now=motion and is_visible_in_tree() and animates()
	if visible_now and is_instance_valid(clip_view):
		visible_now=get_global_rect().intersects(clip_view.get_global_rect())
	set_process(visible_now)

func _process(delta):
	elapsed+=delta
	if elapsed<1.0/24.0: return
	tick(elapsed)
	elapsed=0.0
	queue_redraw()

func tick(_delta):
	pass
