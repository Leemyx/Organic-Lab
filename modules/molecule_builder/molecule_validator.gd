extends RefCounted
## Structural validation, not a prediction of chemical stability.
const TARGETS: Array[Dictionary] = [
	{"name": "Metan", "formula": "CH₄", "carbon": 1, "hydrogen": 4, "family": "alcan", "hint": "Un carbon central și patru hidrogeni, fiecare legat simplu de carbon."},
	{"name": "Etenă", "formula": "C₂H₄", "carbon": 2, "hydrogen": 4, "family": "alchenă", "hint": "Leagă cei doi atomi de carbon printr-o legătură dublă. Fiecare carbon mai are doi hidrogeni."},
	{"name": "Etină", "formula": "C₂H₂", "carbon": 2, "hydrogen": 2, "family": "alchină", "hint": "Leagă cei doi atomi de carbon printr-o legătură triplă. Fiecare carbon mai are un hidrogen."},
]

static func evaluate(graph: RefCounted) -> Dictionary:
	if graph.atoms.is_empty():
		return {"valid": false, "message": "Planșa este goală. Adaugă atomi pentru a începe."}
	var carbon := 0
	var hydrogen := 0
	for atom in graph.atoms.values():
		if atom.element == "C":
			carbon += 1
		else:
			hydrogen += 1
	if carbon == 0:
		return {"valid": false, "message": "O hidrocarbură trebuie să conțină carbon și hidrogen. Adaugă carbon."}
	var visited: Dictionary = {}
	var pending: Array = [graph.atoms.keys()[0]]
	while not pending.is_empty():
		var id: int = pending.pop_back()
		if visited.has(id):
			continue
		visited[id] = true
		for bond in graph.bonds:
			if bond.a == id and not visited.has(bond.b):
				pending.append(bond.b)
			if bond.b == id and not visited.has(bond.a):
				pending.append(bond.a)
	if visited.size() != graph.atoms.size():
		return {"valid": false, "message": "Există fragmente separate. Leagă toți atomii într-o singură structură sau șterge atomii în plus."}
	var incomplete := 0
	for id: int in graph.atoms:
		if graph.used_valence(id) != graph.VALENCE[graph.atoms[id].element]:
			incomplete += 1
	if incomplete > 0:
		return {"valid": false, "message": "%d atomi au valența incompletă. Completează legăturile: C trebuie să ajungă la 4/4, H la 1/1." % incomplete}
	# A connected undirected graph is acyclic exactly when E = V - 1.
	if graph.bonds.size() != graph.atoms.size() - 1:
		return {"valid": false, "message": "Ai construit o structură ciclică. Nu o declarăm greșită; verificatorul actual acoperă doar hidrocarburi aciclice."}
	var doubles := 0
	var triples := 0
	for bond in graph.bonds:
		if bond.order == 2:
			doubles += 1
		elif bond.order == 3:
			triples += 1
	var family := ""
	if doubles == 0 and triples == 0:
		family = "alcan"
	elif doubles == 1 and triples == 0:
		family = "alchenă"
	elif triples == 1 and doubles == 0:
		family = "alchină"
	else:
		return {"valid": false, "message": "Valențele sunt complete. Structurile cu mai multe legături multiple vor fi clasificate într-o etapă viitoare."}
	var formula := "C" + _subscript(carbon) + "H" + _subscript(hydrogen)
	return {"valid": true, "carbon": carbon, "hydrogen": hydrogen, "formula": formula, "family": family, "message": "%s · %s. Structură conectată, aciclică, cu valențe complete pentru carbon și hidrogen." % [formula, family]}

static func matches(result: Dictionary, target_index: int) -> bool:
	if not result.valid or target_index < 0 or target_index >= TARGETS.size():
		return false
	var target := TARGETS[target_index]
	return result.carbon == target.carbon and result.hydrogen == target.hydrogen and result.family == target.family

static func _subscript(value: int) -> String:
	if value == 1:
		return ""
	var output := ""
	for digit in str(value):
		output += "₀₁₂₃₄₅₆₇₈₉"[int(digit)]
	return output
