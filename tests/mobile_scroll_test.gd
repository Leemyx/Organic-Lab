extends SceneTree

var scene
var scroll:ScrollContainer
var frames=0
var failures=0

func _initialize():
	call_deferred("run")

func check(ok,description):
	if not ok:
		failures+=1
		push_error(description)

func settle():
	for i in 5: await process_frame

func touch(pos,pressed,id=0,canceled=false):
	var e=InputEventScreenTouch.new()
	e.position=pos
	e.index=id
	e.pressed=pressed
	e.canceled=canceled
	root.push_input(e,true)

func swipe(pos,amount):
	touch(pos,true)
	for i in range(1,7):
		var e=InputEventScreenDrag.new()
		e.position=pos+Vector2(0,amount*i/6.0)
		e.relative=Vector2(0,amount/6.0)
		root.push_input(e,true)
	touch(pos+Vector2(0,amount),false)
	scene.touch_scroll.stop()
	await settle()

func run():
	root.size=Vector2i(360,640)
	root.content_scale_size=root.size
	scene=load("res://scenes/main.tscn").instantiate()
	scene.progress.path=""
	root.add_child(scene)
	scroll=scene.scroller
	scene.preferences.large_text=true
	scene.preferences.reduced_motion=false
	scene._apply_text_size()
	scene._domain(scene.Catalog.INORGANIC)
	var w=scene.adventure
	w.journal()
	await settle()
	var title=w.title_bar
	var avatar=w.avatar
	avatar.draw.connect(func(): frames+=1)
	await create_timer(.35).timeout
	check(frames>0,"Visible portrait animates")
	var visible_frames=frames
	await swipe(Vector2(100,523),-340)
	check(scroll.scroll_vertical>=330 and w.title_bar==title,"Swipe over trophy scrolls without opening it")
	check(not avatar.is_processing(),"Offscreen portrait pauses")
	frames=0
	await create_timer(.35).timeout
	print("Portrait redraws in 350 ms, visible=",visible_frames,", offscreen=",frames)
	check(frames==0,"No redraw offscreen")
	await swipe(Vector2(8,510),-300)
	check(scroll.scroll_vertical>=630,"Edge scroll")
	await swipe(Vector2(180,70),310)
	check(scroll.scroll_vertical<400,"Reverse gesture")
	var bar=scroll.get_v_scroll_bar()
	for i in ceili((bar.max_value-bar.page)/480.0):
		await swipe(Vector2(152,550),-480)
	check(scroll.scroll_vertical>=bar.max_value-bar.page-1,"Last row reachable")
	scroll.scroll_vertical=0
	await settle()
	check(avatar.is_processing(),"Portrait resumes")
	var pos=w.body.get_child(2).get_global_rect().get_center()
	touch(pos,true)
	touch(pos,false,0,true)
	await settle()
	check(w.title_bar==title,"Canceled tap ignored")
	touch(pos,true)
	touch(pos,false)
	await settle()
	check(w.title_bar!=title,"Tap after scroll opens notes")
	scene._landing()
	scene._domain(scene.Catalog.ORGANIC)
	await settle()
	var button=scene.organic_daily
	var start=button.get_global_rect().get_center()
	await swipe(start,-160)
	check(scroll.scroll_vertical>0 and scene.organic.is_visible_in_tree(),"Daily button swipe does not launch a quiz")
	scene.show_settings()
	await settle()
	await swipe(Vector2(140,510),-320)
	check(scroll.scroll_vertical>0 and scene.settings_page.visible,"Settings scroll")
	scene.show_home()
	scene._school()
	scene._enter_course()
	scene.begin_stage(1,0)
	await settle()
	var quiz=scene.topic_quiz
	if scroll.get_v_scroll_bar().max_value>scroll.size.y:
		await swipe(quiz.choices[0].get_global_rect().get_center(),-90)
		check(not quiz.feedback.visible and scroll.scroll_vertical>0,"Swipe does not submit answer")
	scene.show_module(0)
	await settle()
	var canvas=scene.builder.canvas
	scroll.ensure_control_visible(canvas)
	await settle()
	var count=scene.builder.graph.atoms.size()
	var point=canvas.get_global_rect().get_center()
	var before=scroll.scroll_vertical
	await swipe(point,-90 if before<bar.max_value-bar.page-90 else 90)
	check(scroll.scroll_vertical!=before and scene.builder.graph.atoms.size()==count,"Blank board scroll does not add atoms")
	scroll.ensure_control_visible(canvas)
	await settle()
	point=canvas.get_global_rect().get_center()
	touch(point,true)
	touch(point,false)
	await settle()
	check(scene.builder.graph.atoms.size()==count+1,"Tap after scroll adds one atom")
	before=scroll.scroll_vertical
	await swipe(point,-50)
	check(scroll.scroll_vertical==before and canvas.atom_position(count).distance_to(canvas.size*.5-Vector2(0,50))<2,"Vertical atom drag stays on board")
	if failures==0: print("PASS: touch scrolling, cancellation, navigation, offscreen rendering")
	quit(int(failures!=0))
