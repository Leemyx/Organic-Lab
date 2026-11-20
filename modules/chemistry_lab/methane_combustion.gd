extends RefCounted
## Complete methane combustion in the smallest whole-number ratio.

const ELEMENTS: Array[String] = ["C", "H", "O"]
const SPECIES: Array[Dictionary] = [
	{"formula": "CH₄", "name": "Metan", "atoms": Vector3i(1, 4, 0)},
	{"formula": "O₂", "name": "Oxigen", "atoms": Vector3i(0, 0, 2)},
	{"formula": "CO₂", "name": "Dioxid de carbon", "atoms": Vector3i(1, 0, 2)},
	{"formula": "H₂O", "name": "Apă", "atoms": Vector3i(0, 2, 1)},
]
const INITIAL := Vector4i.ONE
const BALANCED := Vector4i(1, 2, 1, 2)
const MAX_COEFFICIENT := 4

static func atom_counts(coefficients: Vector4i, products: bool) -> Vector3i:
	var index := 2 if products else 0
	return SPECIES[index].atoms * coefficients[index] + SPECIES[index + 1].atoms * coefficients[index + 1]

static func equation(coefficients: Vector4i) -> String:
	var terms: Array[String] = []
	for index in SPECIES.size():
		var coefficient := coefficients[index]
		var prefix := "" if coefficient == 1 else "%d" % coefficient
		terms.append(prefix + SPECIES[index].formula)
	return "%s + %s → %s + %s" % terms
