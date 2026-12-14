extends RefCounted

const Graph=preload("res://modules/molecule_builder/molecule_graph.gd")
const LEVELS=["Atomii lipsă","Atomii în plus","Legături chimice","Valența","Lanțuri carbonice","Ramificații","Izomeri","Grupe funcționale","Molecule complexe","Maestrul molecular"]
# Acyclic neutral structures. Branches are attached to the preceding heavy atom.
const NAMES={
"C":"Metan","CC":"Etan","C=C":"Etenă","C#C":"Etină","CCC":"Propan","CC=C":"Propenă","CC#C":"Propină",
"CO":"Metanol","C=O":"Metanal","CCO":"Etanol","CC=O":"Etanal","CN":"Metilamină","CCN":"Etilamină",
"COC":"Dimetil eter","CCOC":"Metoxietan","CCCO":"Propan-1-ol","CC(O)C":"Propan-2-ol",
"CCCC":"Butan","CC(C)C":"2-metilpropan","CCCCC":"Pentan","CC(C)CC":"2-metilbutan","CC(C)(C)C":"2,2-dimetilpropan",
"CCCCCC":"Hexan","CC(C)CCC":"2-metilpentan","CCC(C)CC":"3-metilpentan","CC(C)C(C)C":"2,3-dimetilbutan",
"CC(C)(C)CC":"2,2-dimetilbutan","CCCC=C":"Pent-1-enă","CCC=CC":"Pent-2-enă","CCC=C":"But-1-enă","CC=CC":"But-2-enă",
"CCC#C":"But-1-ină","CC#CC":"But-2-ină","C=CC=C":"Buta-1,3-dienă","CC(C)=C":"2-metilpropenă",
"CCC=O":"Propanal","CC(=O)C":"Propanonă","CC(=O)O":"Acid etanoic","OC=O":"Acid metanoic","CCC(=O)O":"Acid propanoic",
"CC(=O)OC":"Etanoat de metil","CC(=O)N":"Etanamidă","CC#N":"Etanonitril","CC(C)O":"Propan-2-ol",
"OCCO":"Etan-1,2-diol","OCC(O)CO":"Glicerol","NCC(=O)O":"Glicină","CC(N)C(=O)O":"Alanină",
"CC(O)C(=O)O":"Acid lactic","CCC(=O)C":"Butan-2-onă","CC(C)CO":"2-metilpropan-1-ol",
"CC(C)C=O":"2-metilpropanal","CC(C)C(=O)O":"Acid 2-metilpropanoic","CC(=O)OCC":"Etanoat de etil",
"CC(=O)C(=O)O":"Acid piruvic","OC(=O)C(=O)O":"Acid oxalic","NC(=O)N":"Uree","CC(C)CCO":"3-metilbutan-1-ol"
}
const SETS=[
["C","C#C","C=C","CO","CC","CC=C","CCO","CN"],
["CC","C","C=O","C=C","CC#C","CO","CCC","CCN"],
["C=C","C#C","CC","C=O","CC=C","CC#C","CC=O","CC#N"],
["C","C=C","CO","C#C","CC","CC=O","CCO","CN"],
["CCC","CCCC","CCC=C","CCC#C","CCCCC","C=CC=C","CCCCCC","CCCC=C"],
["CC(C)C","CC(C)CC","CC(C)=C","CC(C)(C)C","CCC(C)CC","CC(C)CCC","CC(C)C(C)C","CC(C)(C)CC"],
["CC(C)C","CC=CC","CC#CC","COC","CC(O)C","CC(=O)C","CC(C)CC","CCC(C)CC"],
["CCO","CC=O","CC(=O)C","CC(=O)O","CCOC","CC(=O)OC","CC(=O)N","CC#N"],
["C=CC=C","CC(C)CO","CCC(=O)C","CC(C)C=O","OCCO","CCC(=O)O","CC(C)C(=O)O","CC(=O)OCC"],
["CC(C)C(C)C","CC(C)CCO","CC(=O)OCC","OCC(O)CO","NCC(=O)O","CC(N)C(=O)O","CC(O)C(=O)O","CC(=O)C(=O)O"]
]
const BONUS=["CC(C)CCCC","CCC(C)CCC","CCC(CC)CC"]
const SOURCES=["CCCC","CCC=C","CCC#C","CCO","CCCO","CCC=O","CCCCC","CCCCCC"]
const OBJECTIVES=[
"Adaugă atomii lipsă.","Șterge atomii în plus.","Corectează ordinul legăturilor.","Repară valențele marcate.",
"Refă lanțul de carbon.","Mută capetele catenei pentru a crea ramificațiile.","Schimbă legăturile și păstrează formula.",
"Repară grupa funcțională.","Găsește toate erorile.","Reconstruiește molecula."
]

static func template(code:String,explicit_h=false):
	var g=Graph.new()
	var stack=[]
	var last=-1
	var order=1
	for token in code:
		match token:
			"(": stack.append(last)
			")": last=stack.pop_back()
			"=": order=2
			"#": order=3
			_:
				var id=g.add_atom(token,Vector2.ZERO)
				if last>=0:
					var ok=g.set_bond(last,id,order)
					assert(ok)
				last=id
				order=1
	if explicit_h:
		for id in g.atoms.keys():
			for i in free_slots(g,id): g.add_atom("H",Vector2.ZERO,id)
	g.history.clear()
	return g

static func free_slots(g,id):
	return Graph.VALENCE[g.atoms[id].element]-g.used_valence(id)

static func sub(n):
	var out=""
	if n>1:
		for c in str(n): out+="₀₁₂₃₄₅₆₇₈₉"[int(c)]
	return out

static func formula(g,explicit_h):
	var counts=g.composition()
	if not explicit_h:
		for id in g.atoms: counts.H=counts.get("H",0)+maxi(0,free_slots(g,id))
	var text=""
	for element in ["C","H","N","O"]:
		if counts.get(element,0)>0: text+=element+sub(counts[element])
	return text

static func condensed(code):
	var g=template(code)
	var result=""
	var id=0
	for token in code:
		if token in Graph.VALENCE:
			var h=free_slots(g,id)
			result+=token+("H"+sub(h) if h else "")
			id+=1
		else: result+="≡" if token=="#" else token
	return result

static func neighbors(g,id):
	var result={}
	for edge in g.bonds:
		if edge.a==id: result[edge.b]=edge.order
		if edge.b==id: result[edge.a]=edge.order
	return result

# Sorted rooted tree encodings give exact element- and order-preserving
# isomorphism for the acyclic targets. Reject disconnected or cyclic edits.
static func branch(g,id,parent,seen):
	if seen.has(id): return "!"
	seen[id]=true
	var children=[]
	var near=neighbors(g,id)
	for other in near:
		if other!=parent: children.append(str(near[other])+branch(g,other,id,seen))
	children.sort()
	return g.atoms[id].element+"("+",".join(children)+")"

static func signature(g):
	if g.atoms.is_empty() or g.bonds.size()!=g.atoms.size()-1: return ""
	var keys=[]
	for id in g.atoms:
		if free_slots(g,id)<0: return ""
		if g.atoms[id].element!="C": continue
		var seen={}
		var key=branch(g,id,-1,seen)
		if seen.size()!=g.atoms.size() or "!" in key: return ""
		keys.append(key)
	keys.sort()
	return keys[0] if not keys.is_empty() else ""

static func codes(level,grade):
	var list=SETS[level].duplicate()
	if grade==12:
		if level==7: list=["CCO","CC(=O)C","CC(=O)O","CC(=O)OC","NC(=O)N","OCC(O)CO","NCC(=O)O","CC(N)C(=O)O"]
		if level==8: list=["OCCO","CC(=O)OCC","NCC(=O)O","CC(O)C(=O)O","NC(=O)N","OC(=O)C(=O)O","CC(N)C(=O)O","CC(=O)C(=O)O"]
	elif grade<=10:
		if level==7: list=["CO","CCO","C=O","CC=O","CC(=O)C","OC=O","CC(=O)O","OCCO"]
		if level==9: list=["CC(C)CC","C=CC=C","CC(C)=C","CC(C)CO","OCCO","CCC(=O)O","CC(=O)OC","OCC(O)CO"]
	return list

static func targets(level,index,grade):
	if level==6 and index==6: return ["CC(C)CC","CC(C)(C)C"]
	if level==6 and index==7: return ["CCC(C)CC","CC(C)CCC","CC(C)C(C)C","CC(C)(C)CC"]
	return [codes(level,grade)[index]]

static func start_graph(level,index,grade,rng):
	var code=codes(level,grade)[index]
	var g=template(code,level<4)
	var ids=g.atoms.keys()
	var hydrogens=ids.filter(func(id): return g.atoms[id].element=="H")
	var heavy=g.bonds.filter(func(b): return b.a not in hydrogens and b.b not in hydrogens)
	var pick=func(items): return items[rng.randi_range(0,items.size()-1)]
	match level:
		0:
			for i in 1+int(index>=4)+int(index>=6):
				# Spread the gaps across different atoms before revisiting a site.
				var fresh=hydrogens.filter(func(h): return free_slots(g,neighbors(g,h).keys()[0])==0)
				var id=pick.call(fresh if not fresh.is_empty() else hydrogens)
				hydrogens.erase(id)
				g.remove_atom(id)
		1:
			for i in 1+int(index>=3)+int(index>=6):
				var extra=g.add_atom(["H","H","O","C"][rng.randi_range(0,3)],Vector2.ZERO)
				var parent=pick.call(ids.filter(func(id): return id not in hydrogens))
				g.bonds.append({a=parent,b=extra,order=1})
		2:
			for b in heavy:
				if b.order>1 or heavy.size()==1 or index>=4:
					b.order=1 if b.order>1 else 2
		3:
			var bad=pick.call(hydrogens)
			var bond=g.bonds.filter(func(b): return b.b==bad)[0]
			if index%2==0: bond.order=2
			else: g.remove_bond(g.bond_index(bond.a,bond.b))
			if index>=4:
				var b=heavy[0]
				b.order=1 if b.order>1 else 2
			if index>=5:
				# Move a hydrogen to the wrong atom without changing the atom count.
				var other=pick.call(hydrogens.filter(func(h): return h!=bad))
				var link=g.bonds.filter(func(b): return b.b==other)[0]
				link.a=pick.call(ids.filter(func(id): return id not in hydrogens and id!=link.a))
		4:
			if index in [0,2,4,6]:
				g.remove_atom(0)
				if index>=4: g.remove_atom(1)
			else:
				g.remove_bond(rng.randi_range(0,g.bonds.size()-1))
			if index>=4 and not g.bonds.is_empty():
				g.remove_bond(rng.randi_range(0,g.bonds.size()-1))
			if index>=3:
				for b in g.bonds:
					if b.order>1: b.order=1
		5:
			# Later puzzles may start with the branch on a different carbon.
			g=template("C".repeat(ids.size()))
			if index==2: g.bonds[0].order=2
			if index>=4:
				var starts=["CC(C)CCC","CCC(C)CC","CC(C)(C)CC","CC(C)C(C)C"]
				g=template(starts[index-4])
		6:
			g=template(SOURCES[index])
			if index==4: g=template("CCOC")
			if index==5: g=template("C=CCO")
		7:
			var hetero=ids.filter(func(id): return g.atoms[id].element!="C")
			g.remove_atom(pick.call(hetero))
			if index>=3:
				# A second fault in the carbon skeleton or the remaining group.
				if g.bonds.is_empty():
					g.add_atom("C",Vector2.ZERO)
				else:
					var link=pick.call(g.bonds)
					link.order=2 if link.order==1 else 1
		8,9:
			var ends=ids.filter(func(id): return neighbors(g,id).size()==1)
			var removed=pick.call(ends)
			g.remove_atom(removed)
			ends.erase(removed)
			if level==9 or index>=5: g.remove_atom(pick.call(ends))
			if not g.bonds.is_empty():
				var change=pick.call(g.bonds)
				change.order=2 if change.order==1 else 1
			if (level==9 and index>=3) or (level==8 and index>=6):
				var extra="C" if index%2==0 else "O"
				var sites=g.atoms.keys().filter(func(id): return free_slots(g,id)>0)
				g.add_atom(extra,Vector2.ZERO,pick.call(sites) if not sites.is_empty() else -1)
				# Replacing a terminal atom must never accidentally restore a target.
				if signature(g)==signature(template(code)):
					g.remove_bond(0)
	g.history.clear()
	return g
