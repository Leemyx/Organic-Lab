extends RefCounted
# Only plain JSON primitives, arrays, dictionaries and explicitly tagged coordinates.
const Pref=preload("res://scripts/data/preferences.gd")
const Progress=preload("res://scripts/data/player_progress.gd")
const Notebook=preload("res://scripts/data/lab_notebook.gd")
const Catalog=preload("res://scripts/data/module_catalog.gd")
const Graph=preload("res://modules/molecule_builder/molecule_graph.gd")
const Wardrobe=preload("res://modules/adventure/wardrobe.gd")
const FORMAT=1
const LIMIT=8388608
var backup_path="user://organic-backup.json"
var incoming={}
var valid=true

func encode(v):
	match typeof(v):
		TYPE_VECTOR2: return {"@vec":[v.x,v.y]}
		TYPE_VECTOR2I: return {"@cell":[v.x,v.y]}
		TYPE_ARRAY,TYPE_PACKED_STRING_ARRAY,TYPE_PACKED_INT32_ARRAY:
			var a=[]
			for item in v: a.append(encode(item))
			return a
		TYPE_DICTIONARY:
			var d={}
			for k in v:
				if not (k is int or k is String or k is StringName): valid=false
				var key=str(k)
				if k is int: key="@i"+key
				elif key.begins_with("@"): key="@"+key
				d[key]=encode(v[k])
			return d
		TYPE_STRING_NAME: return str(v)
		TYPE_NIL,TYPE_INT,TYPE_FLOAT,TYPE_STRING,TYPE_BOOL: return v
		_: valid=false
	return null

func decode(v,depth=0):
	if depth>40 or not valid:
		valid=false
		return null
	if v is Dictionary:
		var out={}
		for key in v:
			var k=key
			if key in ["@vec","@cell"]:
				var xy=v[key]
				if v.size()!=1 or not xy is Array or xy.size()!=2 or not xy.all(func(n): return n is float and abs(n)<100000):
					valid=false
					return null
				if key=="@cell": return Vector2i(xy[0],xy[1])
				return Vector2(xy[0],xy[1])
			if key.begins_with("@i") and key.substr(2).is_valid_int(): k=int(key.substr(2))
			elif key.begins_with("@@"): k=key.substr(1)
			elif key.begins_with("@"): valid=false
			if out.has(k) or key.length()>1024: valid=false
			out[k]=decode(v[key],depth+1)
		return out
	if v is Array:
		var a=[]
		for item in v: a.append(decode(item,depth+1))
		return a
	if v is float:
		if not is_finite(v) or abs(v)>9007199254740991: valid=false
		if floor(v)==v: return int(v)
	return v

func preferences(p):
	return {display=p.display.duplicate(true),options=p.options.duplicate(),locale=p.locale,palette=p.palette,home_animation=p.home_animation,
		reduced_motion=p.reduced_motion,large_text=p.large_text,sound_enabled=p.sound_enabled}

func paths(host):
	var result={}
	for id in ["molecular_repair","chemical_connect"]:
		for i in 3:
			var name=id+"_"+Catalog.TIERS[i]
			var folder=host.chemistry_lab.folder if id=="molecular_repair" else host.detective.folder
			result[name]=[folder.path_join("organic_"+name+".cfg"),folder.path_join(id+"_"+str(10+i)+".cfg")]
	return result

func capture(host):
	host._save_notebook()
	var p=host.progress
	var n=host.notebook
	if p.read_error or n.read_error or p.write_error or n.write_error or host.preferences.last_error: valid=false
	var games={}
	var files=paths(host)
	for key in files:
		for path in files[key]:
			if not FileAccess.file_exists(path): continue
			var cfg=ConfigFile.new()
			if cfg.load(path)!=OK or not cfg.has_section_key("game","state"):
				valid=false
				continue
			games[key]=cfg.get_value("game","state")
			break
	return {preferences=preferences(host.preferences),stars=p._stars,adventure=p.adventure,school=p.school,
		gameplay=p.gameplay,organic=games,notebook={boards=n.boards,notes=n.notes,case_step=n.case_step,last_activity=n.last_activity}}

func export_text(host):
	valid=true
	var data=capture(host)
	var encoded=encode(data)
	var payload=JSON.stringify(JSON.parse_string(JSON.stringify(encoded,"",true,true)),"",true,true)
	if not valid: return ""
	var text=JSON.stringify({format="Organic Lab",version=FORMAT,xp=host.progress.xp(),level=host.progress.level(),
		sha256=payload.sha256_text(),data=encoded},"",true,true)
	return text if text.to_utf8_buffer().size()<=LIMIT else ""

func parse(text):
	incoming={}
	if not text is String or text.to_utf8_buffer().size()>LIMIT: return false
	var doc=JSON.parse_string(text)
	if not doc is Dictionary or doc.get("format")!="Organic Lab" or doc.get("version")!=FORMAT or not doc.get("data") is Dictionary: return false
	valid=true
	var d=decode(doc.data)
	if not valid or not d is Dictionary: return false
	var canonical=JSON.stringify(doc.data,"",true,true)
	if doc.get("sha256")!=canonical.sha256_text() or not validate(d): return false
	var xp=0
	for v in d.stars.values(): xp+=v*Progress.XP_PER_STAR
	if doc.get("xp")!=xp or doc.get("level")!=1+int(xp/float(Progress.XP_PER_LEVEL)): return false
	incoming=d
	return true

func number(v,maximum,minimum=0):
	return v is int and v>=minimum and v<=maximum

func board_id(id):
	return id is String and (id=="sandbox" or Progress.Validator.TARGETS.any(func(t): return t.id==id))

func validate(d):
	for k in ["preferences","stars","adventure","school","gameplay","organic","notebook"]:
		if not d.get(k) is Dictionary: return false
	var p=d.preferences
	if p.get("locale") not in Pref.LOCALES or p.get("palette") not in Pref.PALETTES or p.get("home_animation") not in Pref.HOME_ANIMATIONS: return false
	for k in ["large_text","reduced_motion","sound_enabled"]:
		if not p.get(k) is bool: return false
	if not p.get("options") is Dictionary: return false
	for key in Pref.DEFAULTS:
		if key not in Pref.MOTION and not p.options.has(key): return false
	if not Pref.valid_display(p.get("display",Pref.DISPLAY)): return false
	for key in p.options:
		if not Pref.valid(key,p.options[key]): return false
	for key in d.stars:
		if not key is String or not number(d.stars[key],Progress.max_stars(key),1): return false
	var n=d.notebook
	if not n.get("notes") is String or n.notes.length()>2000 or not number(n.get("case_step"),3) or not n.get("last_activity") is String or not n.get("boards") is Dictionary: return false
	for id in n.boards:
		if not board_id(id) or not Graph.new().load_snapshot(n.boards[id]): return false
	var school=RegEx.new()
	school.compile("^(errors_|cycle_)?(course_(?:[789]|1[012])_[0-5]|practice_(?:[789]|1[012])_[0-5]_[01])$")
	for key in d.school:
		var val=d.school[key]
		if key=="last_grade":
			if not number(val,12,7): return false
		elif not key is String or not school.search(key): return false
		elif key.begins_with("errors_"):
			if not val is Array: return false
			for row in val:
				if not row is Array or row.size()!=4 or not row.all(func(s): return s is String): return false
		elif not number(val,1000000 if key.begins_with("cycle_") else 10): return false
	var a=d.adventure
	if a.has("wardrobe"): a.wardrobe=Wardrobe.load_book(a)
	for key in ["look","right","total","runs","errors","found","daily_branches"]:
		if not a.get(key,[]) is Array: return false
	for key in ["look","right","total"]:
		if a.has(key) and (a[key].size()<2 or not a[key].all(func(i): return number(i,10000000))): return false
	if not a.get("awards",{}) is Dictionary or not a.get("note","") is String or not a.get("daily","") is String: return false
	for i in a.get("look",[]).size():
		if i>6 or not number(a.look[i],[4,4,3,3,2,3,1][i]): return false
	for z in a.get("found",[]):
		if not number(z,118,1): return false
	for k in ["streak","longest","pairs_best","repair_best","connect_best"]:
		if not number(a.get(k,0),1000000): return false
	for k in ["first_task","dual_day","timed","treasure"]:
		if not a.get(k,false) is bool: return false
	for k in a.get("awards",{}):
		if not k is String or not a.awards[k] is String: return false
	for row in a.get("errors",[]):
		if not row is Array or row.size()<3 or not row[0] is int or not number(row[1],9): return false
	for key in ["rank_organic","rank_inorganic","difficulty"]:
		if not number(a.get(key,0),2): return false
	for row in a.get("runs",[]):
		if not row is Array or row.size()!=4 or not row.all(func(x): return x is int or x is float): return false
	for key in d.gameplay:
		if not key is String: return false
		var parts=key.split("/")
		if parts.size()!=3 or parts[2] not in Catalog.TIERS: return false
		if parts[0]=="organic":
			if parts[1] not in ["builder","pairs","chemical_connect","molecular_repair"]: return false
		elif parts[0]!="inorganic" or parts[1] not in Catalog.GAMES: return false
		var g=d.gameplay[key]
		if not g is Dictionary or not g.get("ratings") is Dictionary or not g.get("sessions") is Dictionary: return false
		for id in g.ratings:
			if parts[1]=="builder":
				if not id is String or not Progress.Validator.TARGETS.any(func(t): return t.id==id): return false
			elif not number(id,9): return false
			if not number(g.ratings[id],3 if parts[0]=="inorganic" else 1,1): return false
		for id in g.sessions:
			var session=g.sessions[id]
			if parts[1]=="builder":
				if not board_id(id) or not Graph.new().load_snapshot(session): return false
			elif parts[0]!="inorganic" or not number(id,9) or not session is Dictionary or session.get("level")!=id or not number(session.get("index"),5) or not session.get("rounds") is Array or session.rounds.size()!=6 or not session.rounds.all(func(t): return t is Dictionary and not t.is_empty()): return false
			if parts[0]=="inorganic":
				for field in ["mistakes","tips","perfect"]:
					if not number(session.get(field),1000000): return false
				for t in session.rounds:
					if not valid_round(parts[1],t): return false
		if g.has("summary") and (not g.summary is Array or g.summary.size()!=2 or not number(g.summary[0],80) or not number(g.summary[1],240)): return false
	for key in d.organic:
		if not key is String: return false
		var repair=key.begins_with("molecular_repair_")
		if key not in Catalog.TIERS.map(func(t): return ("molecular_repair_" if repair else "chemical_connect_")+t): return false
		var game=d.organic[key]
		var max_id=80 if repair else 10
		var field="records" if repair else "best"
		var sessions="games" if repair else "runs"
		if not game is Dictionary or not number(game.get("active"),max_id,-1) or not game.get(field) is Dictionary or not game.get(sessions) is Dictionary: return false
		if repair and not number(game.get("chapter",-1),10,-1): return false
		if not repair and not game.get("history",{}) is Dictionary: return false
		if game.active>=0 and not game[sessions].has(game.active): return false
		for id in game[field]:
			var r=game[field][id]
			if not number(id,max_id-1) or not r is Dictionary or not number(r.get("stars"),3,1) or not number(r.get("moves" if repair else "points"),1000000): return false
		for id in game[sessions]:
			var run=game[sessions][id]
			if not number(id,max_id) or not run is Dictionary: return false
			for field_name in ["errors","hints","moves" if repair else "points"]:
				if not number(run.get(field_name),1000000): return false
			if repair:
				if not Graph.new().load_snapshot(run.get("current")) or not Graph.new().load_snapshot(run.get("initial")): return false
			elif not run.get("rounds") is Array or not number(run.get("index"),run.rounds.size()-1) or not run.get("links") is Array: return false
			else:
				for puzzle in run.rounds:
					if not puzzle is Dictionary or not puzzle.get("key") is String or not puzzle.get("edges") is Array: return false
					for side in ["left","right"]:
						if not puzzle.get(side) is Array or not puzzle[side].all(func(x): return x is String): return false
					for edge in puzzle.edges:
						if not edge is Array or edge.size()!=3 or not number(edge[0],puzzle.left.size()-1) or not number(edge[1],puzzle.right.size()-1) or not edge[2] is String: return false
				for link in run.links:
					if not link is Vector2i: return false
	return true

func valid_round(id,t):
	for flag in ["done","tip","wrong","bad"]:
		if not t.get(flag,false) is bool: return false
	if not t.get("message","") is String: return false
	match id:
		"sorting":
			return t.get("cards") is Dictionary and t.get("bins") is Array and t.get("remaining") is Array and t.get("placed") is Array and t.get("selected") is String
		"chains":
			return t.get("answers") is Dictionary and t.get("nodes") is Array and t.get("work") is Array and t.get("arrows") is Array and t.get("locked") is Array and t.get("tray") is Array
		"deduction":
			return t.get("choices") is Array and t.get("clues") is Array and t.get("out") is Array and t.get("target") in t.choices and number(t.get("shown"),t.clues.size(),1)
		"ions":
			var chem=preload("res://modules/adventure/chemistry.gd")
			return t.get("a") in chem.CHARGE and t.get("b") in chem.CHARGE and t.get("goal") is Array and t.goal.size()==2 and number(t.get("plus"),100) and number(t.get("minus"),100)
		"path":
			return number(t.get("n"),5,4) and t.get("cells") is Array and t.cells.size()==t.n*t.n and t.get("track") is Array and not t.track.is_empty() and t.track.all(func(i): return number(i,t.cells.size()-1)) and t.get("yes") is Array and t.get("rule") is String
		"balance":
			return t.get("weights") is Array and t.get("left") is String and t.get("why") is String and (t.get("target") is float or t.get("target") is int)
	return false

func summary():
	var xp=0
	for stars in incoming.stars.values(): xp+=stars*Progress.XP_PER_STAR
	var tests=0
	for key in incoming.school:
		if key.begins_with("course_"): tests+=1
	return "%d XP  ·  %s %d  ·  %s %d"%[xp,TranslationServer.translate("Nivel"),1+int(xp/75.0),TranslationServer.translate("Teste"),tests]

func merge_best(local,other):
	for k in other: local[k]=maxi(local.get(k,0),other[k])

func merge_data(local,other):
	merge_best(local.stars,other.stars)
	for key in other.school:
		if key=="last_grade" or key.begins_with("errors_"): continue
		if other.school[key]>local.school.get(key,-1):
			local.school[key]=other.school[key]
			if other.school.has("errors_"+key): local.school["errors_"+key]=other.school["errors_"+key]
	local.notebook.boards.merge(other.notebook.boards)
	if local.notebook.notes=="": local.notebook.notes=other.notebook.notes
	local.notebook.case_step=maxi(local.notebook.case_step,other.notebook.case_step)
	if other.adventure.has("wardrobe") and local.adventure.has("wardrobe"):
		var current=Wardrobe.load_book(local.adventure)
		var imported=Wardrobe.load_book(other.adventure)
		for field in ["saved","unlocked","favorites","swatches","recent"]:
			for item in imported[field]:
				if item not in current[field]: current[field].append(item)
		current.recent=current.recent.slice(0,8)
		current.saved=current.saved.slice(0,24)
		local.adventure.wardrobe=current
	local.adventure.merge(other.adventure)
	for key in ["found","runs","errors"]:
		for item in other.adventure.get(key,[]):
			if item not in local.adventure[key]: local.adventure[key].append(item)
	if other.adventure.has("awards"): local.adventure.awards.merge(other.adventure.awards)
	if other.adventure.get("daily","")>local.adventure.get("daily",""):
		for k in ["daily","daily_branches","streak"]:
			if other.adventure.has(k): local.adventure[k]=other.adventure[k]
	for key in ["longest","pairs_best","connect_best","repair_best"]:
		if other.adventure.has(key): local.adventure[key]=maxi(local.adventure[key],other.adventure[key])
	for key in other.gameplay:
		var g=other.gameplay[key]
		if not local.gameplay.has(key): local.gameplay[key]=g
		else:
			merge_best(local.gameplay[key].ratings,g.ratings)
			local.gameplay[key].sessions.merge(g.sessions)
	for key in other.organic:
		if not local.organic.has(key):
			local.organic[key]=other.organic[key]
			continue
		var game=local.organic[key]
		var source=other.organic[key]
		for field in ["games","runs","history"]:
			if game.has(field): game[field].merge(source.get(field,{}))
		for reward in ["bonus","medal"]:
			if source.get(reward,false): game[reward]=true
		var field="records" if game.has("records") else "best"
		for id in source[field]:
			var r=source[field][id]
			if not game[field].has(id): game[field][id]=r
			else:
				var old=game[field][id]
				old.stars=maxi(old.stars,r.stars)
				if field=="records": old.moves=mini(old.moves,r.moves)
				else: old.points=maxi(old.points,r.points)
	return local

func write_file(path,text):
	var f=FileAccess.open(path,FileAccess.WRITE)
	if not f: return false
	f.store_string(text)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	return ok and FileAccess.get_file_as_string(path)==text

# Stage all output beside the existing files. Only replace after every write succeeds.
func apply(host,mode):
	if mode not in [0,1,2,3,4,5] or (mode>=4 and incoming.is_empty()): return false
	var previous=export_text(host)
	if previous=="" or not write_file(backup_path+".new",previous): return false
	if DirAccess.rename_absolute(backup_path+".new",backup_path)!=OK: return false
	var d=capture(host).duplicate(true)
	if mode==4: d=merge_data(d,incoming)
	if mode==5: d=incoming
	if mode in [0,3]: d.preferences=preferences(Pref.new())
	if mode in [1,3]:
		d.stars={}
		d.gameplay={}
		d.adventure={}
		d.organic={}
		d.notebook={boards={},notes="",last_activity="",case_step=0}
	if mode in [2,3]:
		d.school={}
		for key in d.adventure.keys():
			if str(key).begins_with("course_") or str(key).begins_with("practice_") or str(key).begins_with("cycle_"):
				d.adventure.erase(key)
		for id in ["tests","tests10"]: d.adventure.get("awards",{}).erase(id)
	var targets=[]
	if mode in [0,3,5]:
		var pref=Pref.new()
		pref.path=host.preferences.path+".stage"
		for k in ["palette","home_animation","locale","large_text","reduced_motion","sound_enabled"]: pref.set(k,d.preferences[k])
		pref.display=d.preferences.get("display",Pref.DISPLAY).duplicate(true)
		pref.options.merge(d.preferences.options,true)
		if pref.save_preferences()!=OK: return false
		targets.append(host.preferences.path)
	if mode!=0:
		var p=Progress.new()
		p.path=host.progress.path+".stage"
		p.adventure=d.adventure
		p.school=d.school
		p.gameplay=d.gameplay
		p._stars.assign(d.stars)
		p.save_adventure()
		if p.write_error!=OK: return false
		targets.append(host.progress.path)
	if mode not in [0,2]:
		var n=Notebook.new()
		n.path=host.notebook.path+".stage"
		for key in ["boards","notes","last_activity","case_step"]: n.set(key,d.notebook[key])
		n.dirty=true
		n.save_pending()
		if n.write_error!=OK: return false
		targets.append(host.notebook.path)
		var files=paths(host)
		for key in files:
			var file=files[key][0]
			var cfg=ConfigFile.new()
			var game=d.organic.get(key,host.chemistry_lab.defaults() if key.begins_with("molecular") else host.detective.defaults()).duplicate(true)
			game.imported=true
			cfg.set_value("game","state",game)
			if cfg.save(file+".stage")!=OK: return false
			targets.append(file)
	var changed=[]
	for path in targets:
		var existed=FileAccess.file_exists(path)
		if existed and DirAccess.rename_absolute(path,path+".old")!=OK: break
		changed.append([path,existed])
		if DirAccess.rename_absolute(path+".stage",path)!=OK:
			rollback(changed)
			return false
	if changed.size()!=targets.size():
		rollback(changed)
		return false
	for item in changed:
		if item[1]: DirAccess.remove_absolute(item[0]+".old")
	if mode==3:
		for pair in paths(host).values():
			if FileAccess.file_exists(pair[1]): DirAccess.remove_absolute(pair[1])
		DirAccess.remove_absolute(backup_path)
	return true

func rollback(changed):
	for item in changed:
		if item[1]: DirAccess.rename_absolute(item[0]+".old",item[0])
		else: DirAccess.remove_absolute(item[0])

