extends SceneTree

func _initialize():
	call_deferred("run")

func snap(id):
	for frame in 5: await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/appearance-"+id+".png")

func run():
	var folder=DirAccess.create_temp("appearance")
	var app=load("res://scenes/main.tscn").instantiate()
	app.preferences.path=folder.get_current_dir()+"/settings.cfg"
	app.progress.path=""
	root.add_child(app)
	app.show_settings()
	var ui=app.settings_page
	var p=app.preferences
	var original=p.palette
	root.size=Vector2i(360,700)
	root.content_scale_size=root.size
	await snap("home")
	ui.open_gallery(true)
	var g=ui.gallery
	await snap("themes")
	assert(g.size.x<=312 and g.choices.size()>=24)
	g.query.text="ocean"
	g.filter_items()
	assert(g.choices.ocean[0].visible and not g.choices.sage[0].visible)
	g.query.text=""
	g.toggle_favorite("crimson")
	g.set_filter(3)
	assert(g.choices.crimson[0].visible and not g.choices.ocean[0].visible)
	g.preview("crimson")
	await snap("theme")
	app._go_back()
	assert(p.palette==original and g.pending=="")
	g.preview("crimson")
	g.apply_selection()
	assert(p.palette=="crimson")
	ui.open_gallery(false)
	g=ui.gallery
	await snap("animations")
	for id in g.choices:
		assert(not g.choices[id][0].get_child(0).get_child(0).get_child(0).is_processing())
	g.toggle_favorite("waves")
	g.preview("waves")
	await snap("live")
	assert(g.live.is_processing())
	g.apply_selection()
	ui.change("enabled",false)
	assert(not app.hero_art.is_processing() and not app.backdrop.is_processing() and not ui.summary_art)
	ui.change("enabled",true)
	assert(p.home_animation=="waves")
	for key in ["only_favorites","random_theme","random_animation"]: ui.change(key,true)
	var saved=app.Preferences.new()
	saved.path=p.path
	assert(saved.load_preferences()==OK and saved.display==p.display)
	saved.palette="ocean"
	saved.home_animation="atom"
	saved.startup()
	assert(saved.palette=="crimson" and saved.home_animation=="waves")
	root.size=Vector2i(1080,780)
	root.content_scale_size=root.size
	ui.open_gallery(true)
	await snap("wide")
	assert(ui.gallery.grid.columns>=3)
	print("PASS: global galleries, filters, confirmation, favorites, startup and motion")
	quit()
