extends RefCounted
## Module metadata, independent of gameplay.

const LAB_INDEX := 1
const DETECTIVE_INDEX := 2
const CHALLENGE_INDEX := 3

const MODULES: Array[Dictionary] = [
	{"title": "Constructor de molecule", "tag": "01 / DISPONIBIL", "short": "Construiește cu C și H. Explorează legăturile.", "description": "Editor interactiv de atomi și legături pentru hidrocarburi."},
	{"title": "Laborator interactiv", "tag": "02 / DISPONIBIL", "short": "Echilibrează reacția și urmărește atomii.", "description": "Simulare interactivă a arderii complete a metanului."},
	{"title": "Detectiv în chimie", "tag": "03 / DISPONIBIL", "short": "Analizează indiciile și identifică proba.", "description": "Misiune de identificare a unui izomer cu formula C₄H₁₀."},
	{"title": "Provocări contra timp", "tag": "04 / DISPONIBIL", "short": "Asociază formule, denumiri și clase de hidrocarburi.", "description": "Rundă de șase întrebări cu cronometru și punctaj."},
]
