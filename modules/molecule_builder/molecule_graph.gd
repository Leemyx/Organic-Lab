extends RefCounted
## Typical neutral valences. Positions use world coordinates in board units.
signal changed
const Words = preload("res://scripts/data/words.gd")
const VALENCE := {"C": 4, "H": 1, "O": 2, "N": 3, "Cl": 1}
const ELEMENT_NAMES := {"C": "carbon", "H": "hidrogen", "O": "oxigen", "N": "azot", "Cl": "clor"}
const MAX_ATOMS := 120
var atoms: Dictionary = {}
var bonds: Array[Dictionary] = []
var next_id := 0
var history: Array[Dictionary] = []
var redo_history: Array[Dictionary] = []
var message_source := ""
var message_arguments: Array = []
var last_message: String:
	get:
		var localized := Words.say(message_source)
		return localized if message_arguments.is_empty() else localized % message_arguments
	set(value):
		message_source = value
		message_arguments.clear()

func snapshot() -> Dictionary:
	return {"atoms": atoms.duplicate(true), "bonds": bonds.duplicate(true), "next_id": next_id}

func load_snapshot(value: Variant) -> bool:
	if value is not Dictionary:
		return false
	var saved_atoms: Variant = value.get("atoms")
	var saved_bonds: Variant = value.get("bonds")
	var saved_next: Variant = value.get("next_id")
	if saved_atoms is not Dictionary or saved_bonds is not Array or saved_next is not int:
		return false
	if saved_atoms.size() > MAX_ATOMS or saved_bonds.size() > MAX_ATOMS * 2 or saved_next < 0:
		return false
	var valences := {}
	for id in saved_atoms:
		var atom: Variant = saved_atoms[id]
		if id is not int or id < 0 or id >= saved_next or atom is not Dictionary:
			return false
		if not VALENCE.has(atom.get("element")) or atom.get("position") is not Vector2 or not atom.position.is_finite():
			return false
		valences[id] = 0
	var seen := {}
	for bond in saved_bonds:
		if bond is not Dictionary:
			return false
		var a: Variant = bond.get("a")
		var b: Variant = bond.get("b")
		var order: Variant = bond.get("order")
		if a is not int or b is not int or a == b or not saved_atoms.has(a) or not saved_atoms.has(b):
			return false
		if order is not int or order < 1 or order > 3:
			return false
		var pair := [mini(a, b), maxi(a, b)]
		if seen.has(pair):
			return false
		seen[pair] = true
		for id in [a, b]:
			valences[id] += order
			if valences[id] > VALENCE[saved_atoms[id].element]:
				return false
	history.clear()
	redo_history.clear()
	_restore(value.duplicate(true), "")
	return true

func _remember() -> void:
	redo_history.clear()
	history.append(snapshot())
	if history.size() > 50:
		history.pop_front()

func add_atom(element: String, position: Vector2, attach_to: int = -1) -> int:
	if not VALENCE.has(element) or not position.is_finite():
		last_message = "Atom sau poziție indisponibilă."
		return -1
	if atoms.size() >= MAX_ATOMS:
		last_message = "Planșa acceptă cel mult %d atomi."
		message_arguments = [MAX_ATOMS]
		return -1
	if attach_to != -1 and (not atoms.has(attach_to) or used_valence(attach_to) >= VALENCE[atoms[attach_to].element]):
		last_message = "Valență completă. Alege alt atom sau atinge din nou atomul selectat."
		return -1
	_remember()
	var id := next_id
	next_id += 1
	atoms[id] = {"element": element, "position": position}
	if attach_to != -1:
		bonds.append({"a": attach_to, "b": id, "order": 1})
		last_message = "Atom adăugat cu o legătură simplă."
	else:
		last_message = "Atinge atomul ca să construiești în jurul lui."
	changed.emit()
	return id

func composition() -> Dictionary:
	var counts: Dictionary = {}
	for atom in atoms.values():
		counts[atom.element] = int(counts.get(atom.element, 0)) + 1
	return counts

func used_valence(id: int) -> int:
	var total := 0
	for bond in bonds:
		if bond.a == id or bond.b == id:
			total += bond.order
	return total

func bond_index(a: int, b: int) -> int:
	for index in bonds.size():
		var bond := bonds[index]
		if (bond.a == a and bond.b == b) or (bond.a == b and bond.b == a):
			return index
	return -1

func set_bond(a: int, b: int, order: int) -> bool:
	if a == b or not atoms.has(a) or not atoms.has(b) or order < 1 or order > 3:
		last_message = "Alege doi atomi diferiți și o legătură de ordin 1–3."
		return false
	var index := bond_index(a, b)
	var previous := int(bonds[index].order) if index >= 0 else 0
	for id in [a, b]:
		var element: String = atoms[id].element
		if used_valence(id) - previous + order > VALENCE[element]:
			last_message = "Legătura ar depăși valența lui %s (%d)."
			message_arguments = [element, VALENCE[element]]
			return false
	if previous == order:
		last_message = "Această legătură există deja."
		return false
	_remember()
	if index >= 0:
		bonds[index].order = order
	else:
		bonds.append({"a": a, "b": b, "order": order})
	last_message = "Legătură actualizată. Punctele arată valența folosită."
	changed.emit()
	return true

func move_atom(id: int, position: Vector2) -> void:
	if not atoms.has(id) or not position.is_finite() or atoms[id].position.is_equal_approx(position):
		return
	_remember()
	atoms[id].position = position
	last_message = "Atom mutat."
	changed.emit()

func remove_atom(id: int) -> void:
	if not atoms.has(id):
		return
	_remember()
	atoms.erase(id)
	for index in range(bonds.size() - 1, -1, -1):
		if bonds[index].a == id or bonds[index].b == id:
			bonds.remove_at(index)
	last_message = "Atomul și legăturile sale au fost șterse."
	changed.emit()

func remove_bond(index: int) -> void:
	if index < 0 or index >= bonds.size():
		return
	_remember()
	bonds.remove_at(index)
	last_message = "Legătură ștearsă."
	changed.emit()

func clear() -> void:
	if atoms.is_empty():
		return
	_remember()
	atoms.clear()
	bonds.clear()
	last_message = "Planșă golită. Poți anula această acțiune."
	changed.emit()

func undo() -> void:
	if history.is_empty():
		return
	redo_history.append(snapshot())
	_restore(history.pop_back(), "Ultima acțiune a fost anulată.")

func redo() -> void:
	if redo_history.is_empty():
		return
	history.append(snapshot())
	_restore(redo_history.pop_back(), "Acțiunea a fost refăcută.")

func restart_from(initial: Dictionary) -> void:
	_remember()
	_restore(initial.duplicate(true), "Planșa misiunii a revenit la punctul de pornire.")

func _restore(state: Dictionary, message: String) -> void:
	atoms = state.atoms
	bonds.assign(state.bonds)
	next_id = state.next_id
	last_message = message
	changed.emit()
