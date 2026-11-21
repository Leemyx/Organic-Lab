extends RefCounted
## A single case about the carbon skeletons of the C₄H₁₀ isomers.

const FORMULA := "C₄H₁₀"
const LONGEST_CHAIN := 3
const CLUES := [
	"Cel mai lung lanț continuu are trei atomi de carbon.",
	"Un atom de carbon este legat direct de alți trei atomi de carbon.",
]
const CANDIDATES := [
	{"name": "Butan", "structure": "CH₃–CH₂–CH₂–CH₃", "longest_chain": 4},
	{"name": "2-metilpropan", "structure": "CH₃–CH(CH₃)–CH₃", "longest_chain": 3},
]

static func matches_clues(candidate: int) -> bool:
	return candidate >= 0 and candidate < CANDIDATES.size() and CANDIDATES[candidate].longest_chain == LONGEST_CHAIN
