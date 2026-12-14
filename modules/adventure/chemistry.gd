extends RefCounted

const ELEMENTS=preload("res://modules/adventure/elements.gd").DATA
const NAMES=["Clasificarea substanțelor","Lanțul reacțiilor","Deducție chimică","Puzzle ionic","Traseul chimic","Balanța chimică"]
const SUB="₀₁₂₃₄₅₆₇₈₉"
const METALS=["Li","Na","Mg","Al","K","Ca","Fe","Zn","Cu","Ag","Ba","Sr","Rb","Cs","Be","Mn","Ni"]
const NONMETALS=["H","He","C","N","O","F","Ne","P","S","Cl","Ar","Br","I","Kr","Xe"]
const SIMPLE=["H2","O2","N2","Cl2","S8","C","Fe","Cu","Al","Na","Mg","Zn","Ag","Ca","He","Ne","Br2","I2","K","Ar"]
const OXIDES=["CO2","CaO","MgO","SO2","Fe2O3","Na2O","Al2O3","CO","SO3","K2O","CuO","ZnO","SiO2","FeO","BaO","Li2O"]
const ACIDS=["H2SO4","HNO3","H3PO4","H2CO3","HCl(aq)","HBr(aq)","HF(aq)","HI(aq)"]
const BASES=["NaOH","KOH","Ca(OH)2","Mg(OH)2","LiOH","Ba(OH)2","Cu(OH)2","Fe(OH)3","Fe(OH)2","Sr(OH)2"]
const SALTS=["NaCl","CaCO3","KCl","Na2SO4","KNO3","MgCl2","Na2CO3","CaCl2","CuSO4","K2SO4","Ca3(PO4)2","Al2(SO4)3","NH4Cl","FeCl3","Na3PO4","MgSO4"]
const FAMILIES={"Metal":METALS,"Nemetal":NONMETALS,"Oxid":OXIDES,"Acid":ACIDS,"Bază":BASES,"Sare":SALTS}
const GROUPS={1:["H","Li","Na","K","Rb","Cs"],2:["Be","Mg","Ca","Sr","Ba"],17:["F","Cl","Br","I"],18:["He","Ne","Ar","Kr","Xe"]}
const VALENCE={"I":["Li","Na","K","Rb","Cs","Ag"],"II":["Mg","Ca","Sr","Ba","Zn","Be"]}
const CHARGE={"Rb":1,"Sr":2,"Li":1,"Na":1,"K":1,"Ag":1,"NH4":1,"Mg":2,"Ca":2,"Ba":2,"Zn":2,"Fe":3,"Al":3,"Cr":3,"F":-1,"Cl":-1,"Br":-1,"I":-1,"O":-2,"S":-2,"OH":-1,"NO3":-1,"CO3":-2,"SO4":-2,"PO4":-3}
const AR={"H":1,"He":4,"Li":7,"Be":9,"C":12,"N":14,"O":16,"F":19,"Ne":20,"Na":23,"Mg":24,"Al":27,"Si":28,"P":31,"S":32,"Cl":35.5,"Ar":40,"K":39,"Ca":40,"Fe":56,"Zn":65,"Cu":64,"Ag":108,"Ba":137,"Sr":88,"Br":80,"I":127,"Mn":55,"Ni":59,"Cr":52,"Rb":85,"Cs":133,"Kr":84,"Xe":131}
const USES={"H2O":"formă lichidă în ploaie","O2":"necesar respirației aerobe","N2":"componenta principală a aerului","CO2":"gaz din băuturile carbogazoase","NaCl":"sare de bucătărie","CaCO3":"componentul principal al calcarului","SiO2":"componentul principal al cuarțului","NaHCO3":"bicarbonat de sodiu","Fe":"componentul principal al oțelului","Al":"metal folosit în folia alimentară","Cu":"metal roșiatic folosit în cabluri","He":"gaz nobil folosit în baloane"}
const REACTIONS=[
	[["H2","O2"],[2,1],["H2O"],[2]],
	[["Mg","O2"],[2,1],["MgO"],[2]],
	[["C","O2"],[1,1],["CO2"],[1]],
	[["CaO","H2O"],[1,1],["Ca(OH)2"],[1]],
	[["CaCO3"],[1],["CaO","CO2"],[1,1]],
	[["CO2","Ca(OH)2"],[1,1],["CaCO3","H2O"],[1,1]],
	[["NaOH","HCl"],[1,1],["NaCl","H2O"],[1,1]],
	[["H2SO4","NaOH"],[1,2],["Na2SO4","H2O"],[1,2]],
	[["Al","O2"],[4,3],["Al2O3"],[2]],
	[["SO3","H2O"],[1,1],["H2SO4"],[1]],
	[["Fe2O3","CO"],[1,3],["Fe","CO2"],[2,3]],
	[["MgO","HCl"],[1,2],["MgCl2","H2O"],[1,1]]
]

static func pretty(raw):
	var s=str(raw)
	for i in 10: s=s.replace(str(i),SUB[i])
	return s

static func z(symbol):
	for i in ELEMENTS.size():
		if ELEMENTS[i][0]==symbol: return i+1
	return 0

static func period(symbol):
	var n=z(symbol)
	for i in 6:
		if n<=[2,10,18,36,54,86][i]: return i+1
	return 7

static func family(s):
	for f in FAMILIES:
		if s in FAMILIES[f]: return f
	return ""

# All templates use one-digit indices, including parenthesized polyatomic ions.
static func atoms(raw):
	var s=raw.replace("(aq)","")
	var totals={}
	var group={}
	var inside=false
	var i=0
	while i<s.length():
		var c=s[i]
		i+=1
		if c=="(":
			group={}
			inside=true
			continue
		if c!=")" and i<s.length() and s[i].to_lower()==s[i] and s[i].to_upper()!=s[i]:
			c+=s[i]
			i+=1
		var times=1
		if i<s.length() and s[i].is_valid_int():
			times=int(s[i])
			i+=1
		if c==")":
			for e in group: totals[e]=totals.get(e,0)+times*group[e]
			inside=false
		else:
			var dest=group if inside else totals
			dest[c]=dest.get(c,0)+times
	return totals

static func mass(raw):
	var a=atoms(raw)
	var value=0.0
	for e in a: value+=AR[e]*a[e]
	return value

static func digits(value):
	return str(int(value)) if value==floor(value) else str(value).replace(".",",")

static func breakdown(s):
	var a=atoms(s)
	var terms=[]
	for e in a: terms.append(("%d × "%a[e] if a[e]>1 else "")+digits(AR[e]))
	return " + ".join(terms)

static func ion(s):
	var q=CHARGE[s]
	return pretty(s)+["","","²","³"][abs(q)]+("⁺" if q>0 else "⁻")

static func ratio(a,b):
	var x=CHARGE[a]
	var y=-CHARGE[b]
	if x==y: return [1,1]
	return [y,x]

static func part(s,count):
	if count==1: return s
	return ("("+s+")" if atoms(s).size()>1 else s)+str(count)

static func salt(a,b):
	var n=ratio(a,b)
	return part(a,n[0])+part(b,n[1])

static func sample(values,n):
	var pool=values.duplicate()
	pool.shuffle()
	return pool.slice(0,n)

static func substances(grade):
	var pool={}
	for f in FAMILIES:
		var values=FAMILIES[f]
		pool[f]=values.slice(0,mini(values.size(),[8,12,18][grade-7]))
	return pool

static func sorting(level,grade):
	var pool=substances(grade)
	var names=[["Metal","Nemetal"],["Simplă","Compusă"],["Oxid","Sare"],["Acid","Bază"],["Oxid","Acid","Bază"],["Acid","Bază","Sare"],["Oxid","Bază","Sare"],["Oxid","Acid","Bază","Sare"],["Simplă","Oxid","Sare","Bază"],["Simplă","Oxid","Acid","Bază","Sare"]][level]
	pool["Simplă"]=SIMPLE.slice(0,10+(grade-7)*5)
	pool["Compusă"]=pool.Oxid+pool.Acid+pool.Bază+pool.Sare+["H2O","NH3"]
	var cards={}
	for label in names:
		for s in sample(pool[label],3 if level<4 else 2): cards[s]=label
	return {cards=cards,bins=names,remaining=sample(cards.keys(),cards.size()),selected="",placed=[]}

static func facts(s):
	if z(s)>0:
		var result=[family(s),"Perioada %d"%period(s)]
		for v in VALENCE:
			if s in VALENCE[v]: result.append("Valență uzuală "+v)
		for k in GROUPS:
			if s in GROUPS[k]: result.append("Grupa "+str(k))
		result.append("Z = %d"%z(s))
		return result
	var values=atoms(s)
	var count=0
	for n in values.values(): count+=n
	var result=["%d elemente"%values.size(),"%d atomi în formulă"%count]
	if family(s)!="": result.append(family(s))
	for e in values: result.append("%s × %d"%[e,values[e]])
	return result

static func deduction(level,grade):
	var pool=substances(grade)
	var options=pool.Metal+pool.Nemetal
	if level==1: options=GROUPS[1]+GROUPS[2]+GROUPS[17]+GROUPS[18]
	if level==2: options=VALENCE.I+VALENCE.II
	if level in [3,5,7,9]: options=pool.Oxid+pool.Acid+pool.Bază+pool.Sare
	if level in [4,8]: options=USES.keys()
	if level==6: options=METALS+NONMETALS
	var choices=sample(options,mini(9,5+int(level/3.0)+grade-7))
	var target=choices.pick_random()
	var clues=facts(target)
	if level in [4,8]: clues.push_front(USES[target])
	if level==2: clues.push_front(clues.pop_at(2))
	if level==1:
		for clue in clues:
			if clue.begins_with("Grupa"):
				clues.erase(clue)
				clues.push_front(clue)
				break
	return {choices=choices,target=target,clues=clues,shown=1,out=[]}

static func ions(level,grade):
	var cations=[["Na","K","Li","Ag"],["Mg","Ca","Ba","Zn"],["Na","K","Li","Mg","Ca","Zn"],["Al","Fe","Cr"],["Na","K","Mg","Ca","Ba"],["Li","Na","K","Mg","Ca","Al"],["Na","K","Mg","Ca","Ba","Zn"],["Al","Fe","Cr"],["NH4","Na","K","Mg","Ca"],["Al","Fe","Cr","NH4","Ca","Zn"]][level].duplicate()
	var anions=[["Cl","Br","F"],["Cl","Br","F"],["O","S"],["Cl","O","F"],["OH","NO3"],["SO4","NO3"],["CO3","SO4"],["NO3","SO4","OH"],["PO4","SO4","CO3"],["PO4","SO4","NO3","Cl"]][level]
	if grade==7: cations.erase("Cr")
	if grade>=8 and level<2: cations.append("Rb" if level==0 else "Sr")
	if level==9 and grade==9: cations.append("Sr")
	var a=cations.pick_random()
	var b=anions.pick_random()
	if a=="Ag" and b=="F": b="I"
	var goal=ratio(a,b)
	var positive=1 if level<3 else 0
	var negative=0
	if level>=7:
		positive=goal[0]+1
		negative=goal[1]-1
		if level==9 and goal[0]<=2 and goal[1]<=2:
			positive=2*goal[0]
			negative=2*goal[1]
	return {a=a,b=b,plus=positive,minus=negative,goal=goal}


# Each arrow is a conceptual relation, never a lab procedure.
const ACID_FOR={"Cl":"HCl(aq)","NO3":"HNO3","SO4":"H2SO4","Br":"HBr(aq)"}
# Coefficients for the oxide, hydroxide and normal salt subgraphs.
static func equations(metal,anion):
	var q=CHARGE[metal]
	var r=ratio(metal,anion)
	var oxide=salt(metal,"O")
	var base=salt(metal,"OH")
	var acid=ACID_FOR[anion]
	var normal=salt(metal,anion)
	return [
		[[oxide,"H2O"],[1,1],[base],[2 if q==1 else 1]],
		[[base,acid],r,[normal,"H2O"],[1,q*r[0]]],
		[[salt(metal,"CO3")],[1],[oxide,"CO2"],[1,1]],
		[[base,"CO2"],[2 if q==1 else 1,1],[salt(metal,"CO3"),"H2O"],[1,1]]
	]

static func equation_text(eq):
	var sides=[]
	for half in [0,2]:
		var parts=[]
		for j in eq[half].size(): parts.append(term(eq[half][j],eq[half+1][j]))
		sides.append(" + ".join(parts))
	return " → ".join(sides)

static func chain(level,grade):
	var metals=["Na","K","Ca","Li","Mg","Ba"]
	if grade>=8: metals.append("Sr")
	if grade==9: metals.append("Rb")
	var metal=metals.pick_random()
	var base=salt(metal,"OH")
	var oxide=salt(metal,"O")
	var rest=sample(ACID_FOR.keys(),2)
	var acid=ACID_FOR[rest[0]]
	var product=salt(metal,rest[0])
	var product2=salt(metal,rest[1])
	var carbonate=salt(metal,"CO3")
	var nodes=[oxide,base,product]
	var arrows=["+ H₂O","+ "+pretty(acid)]
	var missing=[1]
	var alternatives={}
	var fork=false
	var correction=false
	match level:
		0:
			nodes[2]=carbonate
			arrows[1]="+ CO₂ · carbonat"
		1: missing=[2]
		2:
			nodes=[base,acid,product]
			arrows=["neutralizare cu","→ sare + apă"]
			missing=[1]
		3: missing=[1,2]
		4:
			nodes=[oxide,"Combinare",base,"Neutralizare",product]
			arrows=["+ H₂O","→ bază","+ "+pretty(acid),"→ sare"]
			if metal in ["Mg","Ca","Sr","Li"] and randf()<.65:
				nodes=[carbonate,"Descompunere",oxide,"Combinare",base]
				arrows=["− CO₂","→ oxid","+ H₂O","→ bază"]
			missing=[1,3]
		5:
			nodes=[oxide,base,product]
			missing=[1,2]
			correction=true
		6,8,9:
			fork=true
			nodes.append(product2)
			arrows.append("+ "+pretty(ACID_FOR[rest[1]]))
			missing=[2,3] if level==6 else [1,2,3]
			correction=level==9
		7:
			missing=[1,2]
			arrows[1]="+ HCl(aq) sau HNO₃"
			nodes[2]=salt(metal,"Cl")
			alternatives[2]=[nodes[2],salt(metal,"NO3")]
	var answers={}
	var tray=[]
	var work=nodes.duplicate()
	for index in missing:
		answers[index]=alternatives.get(index,[nodes[index]])
		for s in answers[index]:
			if s not in tray: tray.append(s)
		work[index]=""
	var wrong=metals.filter(func(s): return s!=metal).pick_random()
	var decoys=[salt(wrong,"OH"),salt(wrong,rest[0]),salt(metal,"Br"),salt(metal,"SO4"),salt(metal,"NO3")]
	if level==2: decoys=ACID_FOR.values()
	if level==4: decoys=["Descompunere","Substituție","Neutralizare","Combinare"]
	decoys.shuffle()
	for s in decoys:
		if s not in tray and s not in nodes and tray.size()<missing.size()+2+int(grade==9): tray.append(s)
	if correction:
		work[1]=salt(wrong,"OH")
		work[2]=salt(wrong,rest[0])
	tray.shuffle()
	return {metal=metal,anion=rest[0],nodes=nodes,work=work,arrows=arrows,answers=answers,tray=tray,selected="",fork=fork,correction=correction,locked=[]}

static func path_rule(level,grade):
	var pool=substances(grade)
	var g=[1,2,17,18].pick_random()
	var v=VALENCE.keys().pick_random()
	var category=["Oxid","Bază","Acid","Sare"].pick_random()
	var all=METALS+NONMETALS
	var compounds=pool.Oxid+pool.Bază+pool.Acid+pool.Sare
	var allowed=[]
	var universe=all
	var rule=""
	match level:
		0,1:
			rule="Doar metale" if level==0 else "Doar nemetale"
			allowed=pool.Metal if level==0 else pool.Nemetal
			universe=pool.Metal+pool.Nemetal
		2,3,4,5:
			category=["Oxid","Acid","Bază","Sare"][level-2]
			allowed=pool[category]
			universe=compounds
			rule="Familia · "+category
		6:
			allowed=GROUPS[g]
			rule="Grupa %d"%g
		7:
			universe=VALENCE.I+VALENCE.II
			allowed=VALENCE[v]
			rule="Valența uzuală "+v
		8:
			var limit=[10,12,15,18].pick_random()
			if grade==7: universe=all.filter(func(e): return z(e)<=20)
			allowed=universe.filter(func(e): return z(e)<=limit)
			rule="Număr atomic Z ≤ "+str(limit)
		9:
			var limit=[12,18,20,30].pick_random()
			rule="Metale cu Z ≤ "+str(limit)
			allowed=METALS.filter(func(e): return z(e)<=limit)
	return {rule=rule,yes=allowed,no=universe.filter(func(e): return e not in allowed)}

static func adjacent(i,n):
	var result=[]
	for j in [i-n,i+n,i-1,i+1]:
		if j>=0 and j<n*n and abs(i%n-j%n)+abs(int(i/n)-int(j/n))==1: result.append(j)
	return result

static func route(p,start=0,blocked=[]):
	var queue=[[start]]
	var seen=[start]
	while queue.size():
		var track=queue.pop_front()
		if track.back()==p.cells.size()-1: return track
		for j in adjacent(track.back(),p.n):
			if j not in seen and j not in blocked and (j==p.cells.size()-1 or p.cells[j] in p.yes):
				seen.append(j)
				queue.append(track+[j])
	return []

static func path(level,grade):
	var p=path_rule(level,grade)
	var n=4+int(level+grade>=14)
	if n==5:
		p.yes=p.yes.filter(func(s): return s.length()<=6)
		p.no=p.no.filter(func(s): return s.length()<=6)
	p.n=n
	p.cells=[]
	p.track=[0]
	for i in n*n: p.cells.append(p.no.pick_random())
	# A shuffled monotone backbone guarantees connectivity. Add side routes.
	var steps=[]
	for i in n-1: steps.append_array([1,n])
	steps.shuffle()
	# Sometimes the only passage doubles back around a wall.
	if level>=6 and n==5 and randf()<.65:
		steps=[1,1,1,n,n,-1,-1,n,n,1,1,1]
		if randf()<.5:
			steps=steps.map(func(d): return n if d==1 else -n if d==-1 else 1)
	var pos=0
	var bag=sample(p.yes,p.yes.size())
	for step in steps:
		pos+=step
		if bag.is_empty(): bag=sample(p.yes,p.yes.size())
		p.cells[pos]=bag.pop_back()
	for i in range(1,n*n-1):
		if randf()<.23: p.cells[i]=p.yes.pick_random()
	p.cells[0]="Start"
	p.cells[-1]="Final"
	return p

static func side_mass(s,coeffs):
	var total=0.0
	for i in s.size(): total+=mass(s[i])*coeffs[i]
	return total

static func term(s,k):
	return (str(k)+" " if k>1 else "")+pretty(s)

static func scale(level,grade):
	var pool=["H","C","N","O","Na","Mg","Al","S","K","Ca","Fe","Cu"]
	if grade>=8: pool.append_array(["Cl","P","Zn","Ag","Br"])
	var molecules=["H2O","CO2","NH3","O2","N2","SO2","H2","H2S","SO3","NO2","CO","NO"]
	if grade>=8: molecules.append_array(["HCl","H3PO4","H2SO4","HNO3"])
	var s=pool.pick_random()
	var left=pretty(s)
	var target=mass(s)
	var why=breakdown(s)
	var prompt="Masa atomică relativă"
	var unit="Aᵣ"
	if level in [1,2,3,4,5,6]:
		s=molecules.pick_random()
		if level==2: s=(OXIDES+SALTS.slice(0,5)).pick_random()
		if level==3: s=(BASES+SALTS.slice(5)).pick_random()
		var k=randi_range(2,grade-4) if level==4 else 1
		target=mass(s)*k
		left=term(s,k)
		why=breakdown(s)
		if k>1: why=str(k)+" × ("+why+")"
		unit="Mᵣ" if k==1 else "u"
		prompt="Masa relativă a formulei" if k==1 else "Masa totală a moleculelor (u)"
		if level==5:
			var small=molecules.filter(func(t): return mass(t)<mass(s))
			if small.is_empty(): s="CO2"; small=["H2O","O2","NH3"]
			var second=small.pick_random()
			prompt="Diferența maselor relative"
			left=pretty(s)+" − "+pretty(second)
			target=mass(s)-mass(second)
			why=digits(mass(s))+" − "+digits(mass(second))
		if level==6:
			var a=atoms(s)
			var symbol=a.keys().pick_random()
			var known=mass(s)-AR[symbol]*a[symbol]
			prompt=pretty(s)+" · Mᵣ = "+digits(mass(s))+" · restul = "+digits(known)
			target=AR[symbol]
			unit="Aᵣ"
			left="Aᵣ("+symbol+")"
			why="("+digits(mass(s))+" − "+digits(known)+") ÷ "+str(a[symbol])
	if level>=7:
		var eq=REACTIONS.pick_random()
		var factor=1 if level==7 else randi_range(2,grade-3)
		var total=side_mass(eq[0],eq[1])*factor
		var values=[]
		var unknown=0 if level==7 else randi_range(0,eq[2].size()-1)
		if level==9: unknown=randi_range(0,eq[0].size()-1)
		var hidden=0 if level==9 else 2
		target=mass(eq[hidden][unknown])*eq[hidden+1][unknown]*factor
		unit="g"
		for half in [0,2]:
			var labels=[]
			for j in eq[half].size():
				var amount=mass(eq[half][j])*eq[half+1][j]*factor
				var amount_text="?" if half==hidden and j==unknown else digits(amount)
				labels.append(amount_text+" g "+pretty(eq[half][j]))
			values.append(" + ".join(labels))
		prompt="Conservarea masei · sistem închis\n"+" → ".join(values)
		left="? g "+pretty(eq[hidden][unknown])
		why=digits(total)+" − "+digits(total-target)
	return {left=left,prompt=prompt,why=why,target=target,unit=unit,weights=[]}

static func make(game,level,grade):
	match game:
		0: return sorting(level,grade)
		1: return chain(level,grade)
		2: return deduction(level,grade)
		3: return ions(level,grade)
		4: return path(level,grade)
		_: return scale(level,grade)

static func identity(game,p):
	match game:
		0:
			var keys=p.cards.keys()
			keys.sort()
			return str(keys)
		1: return str(p.nodes)+str(p.arrows)
		2: return p.target
		3: return p.a+" "+p.b
		4: return str(p.cells)
		_: return p.prompt+p.left

static func series(game,level,grade):
	var puzzles=[]
	var seen=[]
	for i in 6:
		var p=make(game,level,grade)
		var tries=0
		while identity(game,p) in seen and tries<200:
			p=make(game,level,grade)
			tries+=1
		seen.append(identity(game,p))
		puzzles.append(p)
	return puzzles
