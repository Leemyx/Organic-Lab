extends RefCounted
## Neutral C/H teaching model. Positions are normalized canvas coordinates.
signal changed
const VALENCE := {"C": 4, "H": 1}
const MAX_ATOMS := 24
var atoms: Dictionary = {}
var bonds: Array[Dictionary] = []
var next_id := 0
var history: Array[Dictionary] = []
var redo_history: Array[Dictionary] = []
var last_message := ""

func snapshot() -> Dictionary:
	return {"atoms": atoms.duplicate(true), "bonds": bonds.duplicate(true), "next_id": next_id}

func _remember() -> void:
	redo_history.clear()
	history.append(snapshot())
	if history.size() > 50:
		history.pop_front()

func add_atom(element: String, position: Vector2, attach_to: int = -1) -> int:
	if not VALENCE.has(element) or atoms.size() >= MAX_ATOMS:
		last_message = "Planșa acceptă cel mult 24 de atomi C/H."
		return -1
	if attach_to != -1 and (not atoms.has(attach_to) or used_valence(attach_to) >= VALENCE[atoms[attach_to].element]):
		last_message = "Valență completă. Alege alt atom sau atinge din nou atomul selectat."
		return -1
	_remember()
	var id := next_id
	next_id += 1
	atoms[id] = {"element": element, "position": position.clamp(Vector2.ZERO, Vector2.ONE)}
	if attach_to != -1:
		bonds.append({"a": attach_to, "b": id, "order": 1})
		last_message = "Atom adăugat cu o legătură simplă."
	else:
		last_message = "Atinge atomul ca să construiești în jurul lui."
	changed.emit()
	return id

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
	if used_valence(a) - previous + order > VALENCE[atoms[a].element] or used_valence(b) - previous + order > VALENCE[atoms[b].element]:
		last_message = "Legătură refuzată: C are valența 4, iar H valența 1 în acest model."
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
	if not atoms.has(id) or atoms[id].position.is_equal_approx(position):
		return
	_remember()
	atoms[id].position = position.clamp(Vector2.ZERO, Vector2.ONE)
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

func _restore(state: Dictionary, message: String) -> void:
	atoms = state.atoms
	bonds.assign(state.bonds)
	next_id = state.next_id
	last_message = message
	changed.emit()
