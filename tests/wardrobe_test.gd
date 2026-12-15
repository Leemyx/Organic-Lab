extends SceneTree
const W=preload("res://modules/adventure/wardrobe.gd")
const Art=preload("res://modules/adventure/portrait.gd")
const Transfer=preload("res://scripts/data/transfer.gd")

func _initialize():
	call_deferred("run")

func run():
	for k in W.NAMES:
		for i in W.NAMES[k].split("|").size():
			var tex=Art.thumbnail(k,i)
			assert(tex and tex.get_width()>110)
			assert(tex==Art.thumbnail(k,i))
	var a=W.legacy([2,3,1,3,1,2,1])
	assert(a.hair==1 and a.skin==2 and W.color(a,"hair")=="7957ad")
	for title in W.OUTFITS:
		W.dress(a,W.preset(title))
		assert(a.skin==2 and a.face==1 and a.hair==1)
		assert(Art.layers(a).has("body"))
		var cfg=ConfigFile.new()
		cfg.set_value("test","current",a)
		var serialized=cfg.encode_to_text()
		cfg.clear()
		assert(cfg.parse(serialized)==OK)
		var read=W.clean(cfg.get_value("test","current"))
		assert(W.color(read,"coat")==W.OUTFITS[title][7])
		assert(W.color(read,"pants")==W.OUTFITS[title][8])
	assert(W.clean({hair=-6,top=78,colors={eye="invalid"}}).hair==0)
	var scene=load("res://scenes/main.tscn").instantiate()
	scene.progress.path=""
	scene.preferences.path="user://studio-test.cfg"
	root.add_child(scene)
	scene._domain(scene.Catalog.INORGANIC)
	scene.difficulty_picker.get_popup().about_to_popup.emit()
	var w=scene.adventure
	w.dress()
	var e=w.studio
	for width in [360,1060]:
		root.content_scale_size=Vector2i(width,800)
		root.size=root.content_scale_size
		for key in e.tabs:
			e.select(key)
			await process_frame
			await process_frame
			assert(w.size.x<=width-48,str(key)+" "+str(w.size))
	e.select("extra")
	e.choose(0)
	e.choose(1)
	assert(e.a.extra==[1])
	e.history(e.undo,e.redo)
	assert(e.a.extra==[0])
	e.history(e.redo,e.undo)
	e.paint("1234ab")
	e.select("saved")
	e.title="Test"
	e.store_outfit(false)
	e.manage("copy")
	e.manage("star")
	assert(e.book.saved.size()==2 and e.book.saved[0].star)
	e.commit()
	await process_frame
	var transfer=Transfer.new()
	var payload=transfer.decode(JSON.parse_string(JSON.stringify(transfer.encode(w.data))))
	var text=transfer.export_text(scene)
	assert(transfer.parse(text))
	assert(transfer.incoming.adventure.wardrobe.saved.size()==2)
	var restored=W.load_book(payload)
	assert(restored.saved.size()==2 and W.color(restored.current,"x1")=="1234ab")
	w.dress()
	w.studio.reset()
	w.map_page()
	assert(w.data.wardrobe.current.extra==[1])
	scene.preferences.options.actors=false
	w.dress()
	assert(not w.studio.actor.is_processing())
	print("PASS: wardrobe catalog, legacy appearance, layout, history, outfits, transfer and motion")
	quit()

