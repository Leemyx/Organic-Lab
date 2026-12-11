extends RefCounted
## Carbon skeletons in the C₄H₈ investigation. Bonds use (from, to, order).

const MOLECULES := [
	{"name": "But-1-enă", "formula": "CH₂=CH–CH₂–CH₃", "bonds": [Vector3i(0, 1, 2), Vector3i(1, 2, 1), Vector3i(2, 3, 1)], "product": "Butan"},
	{"name": "But-2-enă", "formula": "CH₃–CH=CH–CH₃", "bonds": [Vector3i(0, 1, 1), Vector3i(1, 2, 2), Vector3i(2, 3, 1)], "product": "Butan"},
	{"name": "2-Metilpropenă", "formula": "CH₂=C(CH₃)₂", "bonds": [Vector3i(0, 1, 2), Vector3i(1, 2, 1), Vector3i(1, 3, 1)], "product": "2-metilpropan"},
	{"name": "Ciclobutan", "formula": "(–CH₂–)₄ · ciclu", "bonds": [Vector3i(0, 1, 1), Vector3i(1, 2, 1), Vector3i(2, 3, 1), Vector3i(3, 0, 1)], "product": ""},
]

static func product_bonds(bonds: Array, selected: int) -> Array:
	if selected < 0 or selected >= bonds.size() or bonds[selected].z != 2:
		return []
	var product := bonds.duplicate()
	var bond: Vector3i = product[selected]
	product[selected] = Vector3i(bond.x, bond.y, 1)
	return product

static func hydrogen_counts(bonds: Array) -> PackedInt32Array:
	var counts := PackedInt32Array([4, 4, 4, 4])
	for bond: Vector3i in bonds:
		counts[bond.x] -= bond.z
		counts[bond.y] -= bond.z
	return counts
