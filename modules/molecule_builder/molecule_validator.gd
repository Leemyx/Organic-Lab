extends RefCounted
## Structural validation, not a prediction of chemical stability.
const Words = preload("res://scripts/data/words.gd")
const Hydrogenation = preload("res://modules/chemistry_lab/hydrogenation.gd")
const CORE_MISSION_COUNT := 6
const TARGETS: Array[Dictionary] = [
	{"id": "methane", "name": "Metan", "formula": "CH₄", "carbon": 1, "hydrogen": 4, "family": "alcan", "starter": [], "bond_order": 0, "structure": "4 legături C–H", "goal": "Adaugă patru H în jurul lui C.", "hint": "Selectează H și atinge carbonul. Apoi atinge patru locuri libere în jurul lui."},
	{"id": "ethene", "name": "Etenă", "formula": "C₂H₄", "carbon": 2, "hydrogen": 4, "family": "alchenă", "starter": [1], "bond_order": 2, "structure": "H₂C=CH₂", "goal": "Schimbă în Dublă. Adaugă 2 H la fiecare C.", "hint": "Alege Dublă și atinge mijlocul legăturii. Apoi selectează H, atinge un carbon și adaugă doi H. Repetă pe celălalt carbon."},
	{"id": "ethyne", "name": "Etină", "formula": "C₂H₂", "carbon": 2, "hydrogen": 2, "family": "alchină", "starter": [2], "bond_order": 3, "structure": "HC≡CH", "goal": "Schimbă în Triplă. Adaugă 1 H la fiecare C.", "hint": "Alege Triplă și atinge mijlocul legăturii. Apoi selectează H și atașează câte un H la fiecare carbon."},
	{"id": "ethane", "name": "Etan", "formula": "C₂H₆", "carbon": 2, "hydrogen": 6, "family": "alcan", "starter": [1], "bond_order": 0, "structure": "CH₃–CH₃", "goal": "Păstrează legătura simplă și adaugă 3 H la fiecare C.", "hint": "Fiecare C folosește o valență pentru legătura C–C. Adaugă câte trei legături C–H la fiecare capăt."},
	{"id": "propane", "name": "Propan", "formula": "C₃H₈", "carbon": 3, "hydrogen": 8, "family": "alcan", "starter": [1, 1], "bond_order": 0, "structure": "CH₃–CH₂–CH₃", "goal": "Adaugă câte 3 H la capete și 2 H în centru.", "hint": "Carbonul din mijloc are deja două legături simple cu ceilalți atomi de carbon. Mai poate primi doi H."},
	{"id": "propene", "name": "Propenă", "formula": "C₃H₆", "carbon": 3, "hydrogen": 6, "family": "alchenă", "starter": [1, 1], "bond_order": 2, "structure": "CH₂=CH–CH₃", "goal": "Fă dublă o legătură C–C și completează cu H.", "hint": "Plecând de la capătul cu legătura dublă, adaugă 2 H, 1 H și 3 H. Lanțul în oglindă este echivalent."},
	{"id": "but_1_ene", "name": "But-1-enă", "formula": "C₄H₈", "carbon": 4, "hydrogen": 8, "family": "alchenă", "starter": [1, 1, 1], "bond_order": 2, "sample": 0, "structure": "CH₂=CH–CH₂–CH₃", "goal": "Pune dubla la capătul lanțului.", "hint": "Pe lanțul cu dubla la capăt, carbonii primesc 2, 1, 2 și 3 atomi H."},
	{"id": "but_2_ene", "name": "But-2-enă", "formula": "C₄H₈", "carbon": 4, "hydrogen": 8, "family": "alchenă", "starter": [1, 1, 1], "bond_order": 2, "sample": 1, "structure": "CH₃–CH=CH–CH₃", "goal": "Pune dubla între cei doi atomi C din mijloc.", "hint": "Cei doi atomi C din mijloc primesc câte un H. Capetele primesc câte trei."},
	{"id": "methylpropene", "name": "2-Metilpropenă", "formula": "C₄H₈", "carbon": 4, "hydrogen": 8, "family": "alchenă", "starter": [1, 1], "bond_order": 2, "sample": 2, "structure": "CH₂=C(CH₃)₂", "goal": "Construiește o alchenă ramificată.", "hint": "Leagă trei atomi C de carbonul central, unul printr-o dublă. Completează cu H."},
	{"id": "cyclobutane", "name": "Ciclobutan", "formula": "C₄H₈", "carbon": 4, "hydrogen": 8, "family": "cicloalcan", "starter": [1, 1, 1], "bond_order": 0, "sample": 3, "structure": "(–CH₂–)₄ · ciclu", "goal": "Închide lanțul de patru atomi C.", "hint": "Unește capetele printr-o legătură simplă. Fiecare carbon primește doi H."},
]

static func evaluate(graph: RefCounted) -> Dictionary:
	if graph.atoms.is_empty():
		return {"valid": false, "message": Words.say("Planșa este goală. Adaugă atomi pentru a începe.")}
	var counts: Dictionary = graph.composition()
	var carbon := int(counts.get("C", 0))
	var hydrogen := int(counts.get("H", 0))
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
		return {"valid": false, "message": Words.say("Există fragmente separate. Leagă toți atomii într-o singură structură sau șterge atomii în plus.")}
	var incomplete := 0
	for id: int in graph.atoms:
		if graph.used_valence(id) != graph.VALENCE[graph.atoms[id].element]:
			incomplete += 1
	if incomplete > 0:
		return {"valid": false, "message": Words.say("Atomi cu valență incompletă: %d. Verifică punctele libere de pe atomi.") % incomplete}
	var formula := format_formula(counts)
	if carbon == 0 or hydrogen == 0 or counts.size() != 2:
		return {"valid": true, "carbon": carbon, "hydrogen": hydrogen, "formula": formula, "family": "", "message": Words.say("%s · Structură conectată, cu valențe complete în modelul simplificat.") % formula}
	var doubles := 0
	var triples := 0
	for bond in graph.bonds:
		if bond.order == 2:
			doubles += 1
		elif bond.order == 3:
			triples += 1
	var family := ""
	var rings: int = graph.bonds.size() - graph.atoms.size() + 1
	if rings > 0:
		if rings != 1 or doubles != 0 or triples != 0:
			return {"valid": false, "message": Words.say("Valențele sunt complete. Clasificarea ciclurilor acoperă un singur inel cu legături simple.")}
		family = "cicloalcan"
	elif doubles == 0 and triples == 0:
		family = "alcan"
	elif doubles == 1 and triples == 0:
		family = "alchenă"
	elif triples == 1 and doubles == 0:
		family = "alchină"
	else:
		return {"valid": false, "message": Words.say("Valențele sunt complete. Structurile cu mai multe legături multiple vor fi clasificate într-o etapă viitoare.")}
	var description := "%s · %s. Structură conectată, aciclică, cu valențe complete pentru carbon și hidrogen."
	if rings == 1:
		description = "%s · %s. Un singur ciclu, cu legături simple și valențe complete."
	return {"valid": true, "carbon": carbon, "hydrogen": hydrogen, "formula": formula, "family": family, "skeleton": _carbon_bonds(graph), "message": Words.say(description) % [formula, Words.say(family)]}

static func format_formula(counts: Dictionary) -> String:
	var elements: Array = counts.keys()
	elements.sort()
	if counts.has("C"):
		elements.erase("C")
		if counts.has("H"):
			elements.erase("H")
			elements.push_front("H")
		elements.push_front("C")
	var formula := ""
	for element in elements:
		formula += str(element) + _subscript(counts[element])
	return formula

static func matches(result: Dictionary, target_index: int) -> bool:
	if not result.valid or target_index < 0 or target_index >= TARGETS.size():
		return false
	var target := TARGETS[target_index]
	if result.carbon != target.carbon or result.hydrogen != target.hydrogen or result.family != target.family:
		return false
	var expected: Array = []
	if target.has("sample"):
		expected = Hydrogenation.MOLECULES[target.sample].bonds
	else:
		for index in target.starter.size():
			var order: int = target.bond_order if index == 0 and target.bond_order > 0 else 1
			expected.append(Vector3i(index, index + 1, order))
	return _match_carbons(_bond_orders(expected), _bond_orders(result.skeleton), target.carbon, [])

static func _carbon_bonds(graph: RefCounted) -> Array[Vector3i]:
	var indices := {}
	for id: int in graph.atoms:
		if graph.atoms[id].element == "C":
			indices[id] = indices.size()
	var bonds: Array[Vector3i] = []
	for bond in graph.bonds:
		if indices.has(bond.a) and indices.has(bond.b):
			bonds.append(Vector3i(indices[bond.a], indices[bond.b], bond.order))
	return bonds

static func _bond_orders(bonds: Array) -> Dictionary:
	var orders := {}
	for bond: Vector3i in bonds:
		orders[Vector2i(bond.x, bond.y)] = bond.z
		orders[Vector2i(bond.y, bond.x)] = bond.z
	return orders

static func _match_carbons(expected: Dictionary, actual: Dictionary, count: int, mapping: Array[int]) -> bool:
	var next := mapping.size()
	if next == count:
		return true
	for candidate in count:
		if candidate in mapping:
			continue
		var compatible := true
		for previous in next:
			if expected.get(Vector2i(next, previous), 0) != actual.get(Vector2i(candidate, mapping[previous]), 0):
				compatible = false
				break
		if compatible:
			mapping.append(candidate)
			if _match_carbons(expected, actual, count, mapping):
				return true
			mapping.pop_back()
	return false

static func _subscript(value: int) -> String:
	if value == 1:
		return ""
	var output := ""
	for digit in str(value):
		output += "₀₁₂₃₄₅₆₇₈₉"[int(digit)]
	return output
