extends RefCounted
## Module metadata, independent of gameplay.

const LAB_INDEX := 1
const DETECTIVE_INDEX := 2
const CHALLENGE_INDEX := 3

const MODULES: Array[Dictionary] = [
	{"title": "Constructor de molecule", "tag": "01 / DISPONIBIL", "short": "Construiește cu C și H. Explorează legăturile.", "description": "Editor interactiv de atomi și legături pentru hidrocarburi."},
	{"title": "Repară moleculele", "tag": "02 / DISPONIBIL", "short": "Refă structura.", "description": "Corectează atomii și legăturile."},
	{"title": "Conexiuni chimice", "tag": "03 / DISPONIBIL", "short": "Unește perechile.", "description": "Unește formule, structuri și proprietăți."},
	{"title": "Provocări contra timp", "tag": "04 / DISPONIBIL", "short": "Șase întrebări în 45 de secunde.", "description": "Rundă de șase întrebări cu cronometru și punctaj."},
]

const ORGANIC="organic"
const INORGANIC="inorganic"
const SCHOOL="school"
const TIERS=["starter","intermediate","advanced"]
const LABELS=["Începător","Intermediar","Avansat"]
const GUIDES=["Noțiuni de bază și pași ghidați","Combină concepte cu mai puțin ajutor","Structuri complexe și rezolvare independentă"]
const GAMES=["sorting","chains","deduction","ions","path","balance"]
const SKILLS=["Separă elementele, oxizii, acizii, bazele și sărurile.","Completează transformările dintre substanțe.","Identifică substanța din proprietăți și indicii.","Combină ionii în raportul unei sări neutre.","Urmărește elementele și proprietățile periodice.","Calculează masele și echilibrează talerele."]
const PAIR_TOPICS=["Atomi, valențe și mase molare","Hidrocarburi, izomeri și reacții","Biomolecule, polimeri și hidroliză"]
# Each topic references an existing question bank and unit. The pool is
# independent of the grade selected on the school screen.
const DAILY={
	"organic":[
		[[10,0],[10,1],[11,1],[11,5],[10,2],[10,3]],
		[[11,0],[11,2],[11,3],[11,4],[10,4],[10,5]],
		[[12,1],[12,2],[12,3],[12,4],[12,5],[11,4]]],
	"inorganic":[
		[[7,0],[7,1],[7,2],[7,3],[7,5],[8,1]],
		[[7,4],[8,2],[8,3],[8,4],[8,5],[9,2]],
		[[9,0],[9,1],[9,3],[9,4],[9,5],[8,5]]]
}
const ORGANIC_SKILLS=[
	"Construiește alcani, alchene și alchine din C și H.",
	"Unește formulele cu denumirile și reacțiile lor.",
	"Repară legături, izomeri și grupe funcționale."
]

static func key(domain:String,activity:String,rank:int)->String:
	return "/".join([domain,activity,TIERS[rank]])
