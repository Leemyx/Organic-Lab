extends RefCounted

# Each family describes unbranched chains with a terminal functional group.
const ROOTS = ["et", "prop", "but", "pent"]
const FAMILY = ["alcan", "alchenă", "alchină", "alcool", "aldehidă", "acid carboxilic", "eter", "polimer"]
const FEATURES = ["doar C–C și C–H", "C=C terminal", "C≡C terminal", "–OH alcoolic", "–CHO", "–COOH", "C–O–C", "unități repetate"]
const MACHINES = ["Hidrogenare", "Dehidrogenare", "Hidratare netă", "Oxidare", "Polimerizare", "Deshidratare"]
const ROUTES = [{2:1,1:0},{0:1},{1:3},{3:4,4:5},{1:7},{3:1}]
const COST = [2,3,3,2,4,2]

static func molecule(n:int, k:int) -> Dictionary:
	var root = ROOTS[n-2]
	var pos = root + ("-1-" if n >= 4 else "")
	var names = [root+"an",pos+"enă",pos+"ină",root+("an-1-ol" if n>2 else "anol"),root+"anal","acid "+root+"anoic",["dimetil eter","metoxietan","1-metoxipropan","1-metoxibutan"][n-2],"poli("+pos+"enă)"]
	var tail = ["CH3"] + Array("CH2 ".repeat(n-2).strip_edges().split(" ",false))
	var chain = tail + [["CH3","","","CH2OH","CHO","COOH","",""][k]]
	if k in [1,2]:
		var prefix=[] if n==2 else tail.slice(0,n-2)
		chain = prefix + (["CH2" if n==2 else "CH","=","CH2"] if k==1 else ["CH" if n==2 else "C","≡","CH"])
	if k==6: chain = tail + ["O","CH3"]
	if k==7: chain = ["[CH2","CH2]n" if n==2 else ("CH(CH3)]n" if n==3 else "CH(C%dH%d)]n" % [n-2,2*n-3])]
	var h = 2*n + [2,0,-2,2,0,0,2,0][k]
	var formula = "C%dH%d" % [n,h] + ["","","","O","O","O2","O",""][k]
	if k==7: formula = "("+formula+")n"
	return {title=names[k],parts=chain,structure=assemble(chain),facts=[formula,FAMILY[k],FEATURES[k],["0","0","0","1","1","2","1","0"][k]+" O",str(n)+" C","da" if k in [3,5] else "nu"]}

static func assemble(parts:Array) -> String:
	var result=""
	var bond=false
	for piece in parts:
		var symbol=piece in ["=","≡"]
		if not result.is_empty() and not bond and not symbol: result+="–"
		result+=piece
		bond=symbol
	return result

# Bond-order sum at each carbon or oxygen in the condensed fragments.
static func valid_chain(parts:Array) -> bool:
	var external={"CH3":1,"CH2":2,"CH":3,"C":4,"O":2,"CHO":1,"COOH":1,"CH2OH":1}
	var left=0
	for i in parts.size():
		var piece=parts[i]
		if piece in ["=","≡"]:
			if i==0 or i==parts.size()-1 or parts[i-1] in ["=","≡"]: return false
			continue
		var right=0 if i==parts.size()-1 else {"=":2,"≡":3}.get(parts[i+1],1)
		if left+right!=external.get(piece,-1): return false
		left=right
	return not parts.is_empty() and left==0
