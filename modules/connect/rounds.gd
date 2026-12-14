extends RefCounted

const Data=preload("res://modules/connect/library.gd")
const MIX=[[0,1,2,3],[4,5,6,7],[8,3,6,0,2],[5,1,4,7,8],[0,2,3,4,6,8]]
const SIZES=[4,4,5,5,6]

static func pack(rows:Array,extra=""):
	var left=[]
	var right=[]
	var edges=[]
	var signature=[]
	for r in rows:
		if r[0] not in left: left.append(r[0])
		if r[1] not in right: right.append(r[1])
		signature.append(r[0]+"|"+r[1])
	if extra!="": right.append(extra)
	left.shuffle()
	right.shuffle()
	for r in rows:
		edges.append([left.find(r[0]),right.find(r[1]),r[2]])
	signature.sort()
	return {left=left,right=right,edges=edges,key=";".join(signature),extra=extra}

static func mixed(grade,index):
	var rows=[]
	var used=[]
	# Pick the isomer first so a later product cannot become another valid isomer.
	var excluded=[]
	for topic in MIX[index]:
		if topic!=5: continue
		var variants=Data.pool(5,grade)
		var item=variants.pick_random()
		rows.append(["Izomer\n"+item[0],item[1],item[2]])
		for x in variants:
			if x[0]==item[0]: excluded.append(x[1])
	for topic in MIX[index]:
		if topic==5: continue
		var options=Data.pool(topic,grade)
		options.shuffle()
		for x in options:
			if x[1] in used or x[1] in excluded: continue
			used.append(x[1])
			rows.append([Data.TAGS[topic]+"\n"+x[0],x[1],x[2]])
			break
	return pack(rows)

static func make(level,grade,index,seen):
	var puzzle
	for attempt in 80:
		if level==9:
			puzzle=mixed(grade,index)
		else:
			var options=Data.pool(level,grade)
			options.shuffle()
			var rows=[]
			var answers=[]
			var size=SIZES[index]
			if level==5:
				var groups=Data.ISOMERS.duplicate()
				groups.shuffle()
				if grade<=10 and index<2:
					groups=Data.ISOMERS.slice(0,5)
					groups.shuffle()
				for g in groups.slice(0,2 if index<2 else 3):
					var variants=g.slice(1)
					variants.shuffle()
					for name in variants.slice(0,2):
						rows.append([g[0],name,"Izomerii au aceeași formulă moleculară."])
			else:
				# Spread the categories before reusing a shared destination.
				for pass_id in 2:
					for x in options:
						if rows.size()==size: break
						if x in rows or (pass_id==0 and x[1] in answers): continue
						if index==0 and level<2 and ("ol" in x[0] or "al" in x[0] or "Acid" in x[0]): continue
						rows.append(x)
						answers.append(x[1])
			var extra=""
			if index==3 and level in [0,1,4,6,7,8]:
				for x in options:
					if x[1] not in answers:
						extra=x[1]
						break
			puzzle=pack(rows,extra)
		if puzzle.key not in seen: return puzzle
	return puzzle

static func campaign(level,grade,previous=[]):
	var result=[]
	var seen=previous.duplicate()
	for i in 5:
		var puzzle=make(level,grade,i,seen)
		seen.append(puzzle.key)
		result.append(puzzle)
	return result

static func chain(grade):
	var names=Data.pool(0,grade)
	var structures=Data.pool(1,grade)
	var rows=[]
	names.shuffle()
	for x in names.slice(0,2):
		rows.append(x)
		for y in structures:
			if y[0]==x[0]:
				rows.append([x[1],y[1],y[2]])
				break
	return pack(rows)
