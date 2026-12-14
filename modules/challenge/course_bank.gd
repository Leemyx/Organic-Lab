extends RefCounted

const Base = preload("res://modules/challenge/grades.gd")
const TOPICS = {
	7: ["Recapitulare","Simboluri","Structura atomului","Neutroni","Mase relative","Atomi în molecule"],
	8: ["Recapitulare","Clase de compuși","Cantitate de substanță","Masă","Soluții","Ecuații"],
	9: ["Recapitulare","Disociere","Sarcina ionilor","Aliaje","Oxidare","Precipitate"],
	10: ["Recapitulare","Legături","Mase molare","Compoziție","Ardere completă","Formule empirice"],
	11: ["Recapitulare","Alcani","Alchene","Alchine","Grupe funcționale","Denumiri"],
	12: ["Recapitulare","Peptide","Glucide","Polimerizare","Compuși naturali","Hidroliză"]
}
const EXTRA = {
	7: [["Ce amestec este omogen?","Aer fără praf","Apă cu nisip","Apă cu ulei","Granit","Gazele din aer sunt distribuite uniform."],["Care este o substanță simplă?","O₂","CO₂","H₂O","NaCl","O₂ conține un singur element."]],
	8: [["Ce indică turnesolul albastru când devine roșu?","Mediu acid","Mediu bazic","Mediu neutru","Absența apei","Turnesolul se înroșește în mediu acid."],["Ce se conservă într-o reacție într-un sistem închis?","Masa totală","Numărul de molecule","Volumul","Culoarea","Atomii se regrupează fără a dispărea."]],
	9: [["Ce metal este lichid la 20 °C?","Hg","Al","Fe","Cu","Mercurul se topește sub 0 °C."],["Ce nemetal este gaz galben-verzui la 20 °C?","Cl₂","O₂","N₂","H₂","Clorul are o culoare galben-verzuie."]],
	10: [["Ce particule sunt comune într-o legătură covalentă?","Electroni","Protoni","Neutroni","Nuclee","Atomii pun în comun perechi de electroni."],["Care substanță este o hidrocarbură?","CH₄","CO₂","H₂O","CH₃Cl","Hidrocarburile conțin numai carbon și hidrogen."]],
	11: [["Ce pereche conține omologi?","Metan și etan","Etan și etenă","Etenă și etină","Etan și etan","Membrii succesivi ai unei serii omoloage diferă prin CH₂."],["Ce reacție transformă etena în polietilenă?","Polimerizare","Hidroliză","Neutralizare","Ardere","Moleculele de etenă se leagă în lanțuri."]],
	12: [["Ce proteină are rol structural în țesutul conjunctiv?","Colagen","Glicogen","Amidon","Celuloză","Colagenul este o proteină fibroasă."],["Ce polimer se găsește în fibrele de bumbac?","Celuloză","Polietilenă","Polistiren","Amidon","Fibrele de bumbac sunt alcătuite în principal din celuloză."]]
}
const ELEMENTS = ["Na","Mg","Al","Si","P","S","Cl","Ar","K","Ca"]
const NAMES = ["sodiu","magneziu","aluminiu","siliciu","fosfor","sulf","clor","argon","potasiu","calciu"]
const SUBSTANCES = ["H₂O","CO₂","NH₃","O₂","N₂","H₂","SO₂","SO₃","HCl","H₂S"]
const MASSES = [18,44,17,32,28,2,64,80,36.5,34]
const SUMS = ["2 × 1 + 16","12 + 2 × 16","14 + 3 × 1","2 × 16","2 × 14","2 × 1","32 + 2 × 16","32 + 3 × 16","1 + 35,5","2 × 1 + 32"]
const STEMS = ["met","et","prop","but","pent","hex","hept","oct","non","dec"]
const CLASSES = ["Oxid","Acid","Bază","Sare"]

static func sub(n):
	var result = ""
	for d in str(n): result += "₀₁₂₃₄₅₆₇₈₉"[int(d)]
	return result

static func formula(c,h):
	return "C" + (sub(c) if c>1 else "") + "H" + sub(h)

static func options(prompt,answer,pool,why):
	var result = [prompt,answer]
	for item in pool:
		if item not in result: result.append(item)
		if result.size()==5: break
	result.append(why)
	return result

static func number(prompt,value,why):
	var answer = str(value).replace(".",",")
	var wrong = []
	var offsets = [-3,-2,-1,1,2,3,4,5]
	offsets.shuffle()
	for offset in offsets:
		if value > 0 and value + offset <= 0: continue
		wrong.append(str(value+offset).replace(".",","))
		if wrong.size() == 3: break
	return options(prompt,answer,wrong,why+" Rezultat: "+answer+".")

static func build(grade,unit):
	if unit==0: return Base.SETS[grade]+EXTRA[grade]
	var rows = []
	for i in 10:
		rows.append(question(grade,unit,i))
	return rows

static func question(grade,u,i):
	var n = i+1
	var z = i+11
	var f = SUBSTANCES[i]
	var m = MASSES[i]
	match grade:
		7:
			match u:
				1: return options("Ce simbol are elementul "+NAMES[i]+"?",ELEMENTS[i],ELEMENTS.slice(i)+ELEMENTS,"În tabel, "+NAMES[i]+" are simbolul "+ELEMENTS[i]+".")
				2: return number("Câți electroni are atomul neutru %s cu Z = %d?"%[ELEMENTS[i],z],z,"Numărul electronilor este egal cu Z.")
				3:
					var a = [23,24,27,28,31,32,35,40,39,40][i]
					return number("Câți neutroni are izotopul %s cu A = %d și Z = %d?"%[ELEMENTS[i],a,z],a-z,"N = A − Z = %d − %d."%[a,z])
				4: return number("Calculează masa moleculară relativă pentru "+f+". H=1, C=12, N=14, O=16, S=32, Cl=35,5.",m,"Adună masele atomice: "+SUMS[i]+".")
				5:
					var atoms = [3,3,4,2,2,2,3,4,2,3][i]
					return number("Câți atomi sunt în %d molecule de %s?"%[n+1,f],(n+1)*atoms,"%d atomi în fiecare moleculă, de %d ori."%[atoms,n+1])
		8:
			match u:
				1:
					var compound = ["MgO","H₂SO₄","KOH","CaCO₃","SO₃","HNO₃","Ca(OH)₂","Na₂SO₄","CuO","H₃PO₄"][i]
					return options("Din ce clasă face parte "+compound+"?",CLASSES[i%4],CLASSES,["Compus binar al oxigenului cu alt element.","În apă poate ceda protoni.","Este un hidroxid metalic.","Conține un cation metalic și un rest acid."][i%4])
				2: return number("Câți moli de %s sunt în %s g dacă M = %s g/mol?"%[f,m*n,m],n,"n = m/M = %s/%s."%[m*n,m])
				3: return number("Ce masă în grame au %d mol de %s cu M = %s g/mol?"%[n+1,f,m],(n+1)*m,"m = n × M = %d × %s."%[n+1,m])
				4: return number("Se dizolvă %d g NaCl în %d g apă. Ce procent masic are sarea?"%[4*n,200-4*n],2*n,"Masa soluției este 200 g. Împarte %d la 200 și înmulțește cu 100."%(4*n))
				5:
					var eq = ["2H₂ + O₂ → …H₂O","…Fe + 3O₂ → 2Fe₂O₃","N₂ + …H₂ → 2NH₃","CaO + …H₂O → Ca(OH)₂","…Al + 3Cl₂ → 2AlCl₃","2KClO₃ → 2KCl + …O₂","…Na + 2H₂O → 2NaOH + H₂","Mg + …HCl → MgCl₂ + H₂","…P + 5O₂ → 2P₂O₅","Fe₂O₃ + …CO → 2Fe + 3CO₂"][i]
					return number("Completează coeficientul lipsă: "+eq,[2,4,3,1,2,3,2,2,4,3][i],"Egalează numărul de atomi de "+["H","Fe","H","H","Al","O","Na","Cl","P","C"][i]+" din cele două părți.")
		9:
			match u:
				1:
					var salt = ["NaCl","MgCl₂","K₂SO₄","AlCl₃","Ca(NO₃)₂","Na₂CO₃","KBr","Na₃PO₄","Al₂(SO₄)₃","CuSO₄"][i]
					var k = [2,3,3,4,3,3,2,4,5,2][i]
					return number("Câți moli de ioni dă 1 mol de "+salt+" la disociere completă?",k,"Adună coeficienții cationilor și anionilor. Ionul poliatomic rămâne întreg.")
				2:
					var q = [1,2,3,-2,-3,-2,-1,-1,1,2][i]
					return number("Un ion are %d protoni și %d electroni. Care este sarcina în unități e?"%[z,z-q],q,"Scade numărul electronilor din numărul protonilor.")
				3: return number("Câte grame de Cu sunt în %d g de aliaj cu %d%% Cu?"%[100*n,60+n],n*(60+n),"Înmulțește masa aliajului cu %d/100."%(60+n))
				4:
					var oxide = ["FeO","Fe₂O₃","SO₂","SO₃","Cu₂O","MnO₂","Al₂O₃","N₂O₅","CrO₃","P₂O₃"][i]
					return number("Ce număr de oxidare are primul element din "+oxide+"?",[2,3,4,6,1,4,3,5,6,3][i],"Oxigenul are −2. Suma numerelor de oxidare, ținând cont de indici, este zero.")
				5:
					var ppt = ["AgCl","BaSO₄","CaCO₃","Cu(OH)₂","Fe(OH)₃","AgBr","AgI","Mg(OH)₂","BaCO₃","Al(OH)₃"]
					return options("Ce precipitat formează ionii "+["Ag⁺ și Cl⁻","Ba²⁺ și SO₄²⁻","Ca²⁺ și CO₃²⁻","Cu²⁺ și OH⁻","Fe³⁺ și OH⁻","Ag⁺ și Br⁻","Ag⁺ și I⁻","Mg²⁺ și OH⁻","Ba²⁺ și CO₃²⁻","Al³⁺ și OH⁻"][i]+" în apă?",ppt[i],ppt.slice(i)+ppt,"Ionii se combină în raportul care neutralizează sarcinile. Se formează "+ppt[i]+".")
		10:
			var alkane = formula(n,2*n+2)
			match u:
				1: return number("Câte legături C–H are o moleculă de "+alkane+"?",2*n+2,"Fiecare atom de hidrogen formează o singură legătură cu carbonul.")
				2: return number("Masa molară în g/mol pentru "+alkane+"? C = 12, H = 1.",14*n+2,"M = 12 × %d + %d × 1."%[n,2*n+2])
				3: return number("Câte grame de carbon sunt într-un mol de "+alkane+"? M(C) = 12 g/mol.",12*n,"Un mol de compus conține %d mol de carbon."%n)
				4: return number("Câți moli de apă rezultă la arderea completă a unui mol de "+alkane+"?",n+1,"Împarte numărul atomilor de hidrogen la 2.")
				5:
					var c = n+2
					var d = 2 if c%2==0 else 1
					var h = 2*c+2
					var simple = formula(int(c/d),int(h/d))
					return options("Ce formulă empirică are "+formula(c,h)+"?",simple,[formula(c,2*c),formula(c,h+2),formula(c,2*c-2),"CH₄"],"Împarte ambii indici la cel mai mare divizor comun, %d."%d)
		11:
			if u<=3:
				var c = n if u==1 else n+1
				var h = 2*c+4-2*u
				var family = ["alcan","alchenă aciclică cu o dublă legătură","alchină aciclică cu o triplă legătură"][u-1]
				return options("Alege formula pentru %s (număr de atomi C = %d)." % [family,c],formula(c,h),[formula(c,2*c+2),formula(c,2*c),formula(c,2*c-2) if c>1 else "C₂H₂",formula(c+1,h+2)],"Numărul atomilor H este "+["2n + 2","2n","2n − 2"][u-1]+" pentru n = "+str(c)+".")
			if u==4:
				var groups = ["Aldehidă","Cetonă","Acid carboxilic","Ester","Amină","Amidă","Eter","Alcool","Fenol","Derivat halogenat"]
				var example = ["CH₃CHO","CH₃COCH₃","HCOOH","CH₃COOCH₃","CH₃NH₂","CH₃CONH₂","CH₃OCH₃","CH₃OH","C₆H₅OH","CH₃Cl"][i]
				return options("Din ce clasă face parte "+example+"?",groups[i],groups.slice(i)+groups,"Indiciul structural este "+["–CHO","carbonilul între doi atomi de carbon","–COOH","–COO– între resturi organice","–NH₂ legat de un rest alchil","–CONH₂","oxigenul dintre două grupări alchil","–OH pe carbon saturat","–OH legat direct de nucleul aromatic","legătura C–Cl"][i]+".")
			var names = STEMS.map(func(stem): return stem+"an")
			return options("Cum se numește alcanul neramificat cu formula "+formula(n,2*n+2)+"?",names[i],names.slice(i)+names,"Catena are %d atomi de carbon. Rădăcina este %s-, iar sufixul este -an."%[n,STEMS[i]])
		12:
			match u:
				1: return number("Câte legături peptidice are un lanț liniar din %d resturi de aminoacizi?"%(n+3),n+2,"Un lanț liniar cu k resturi are k − 1 legături între ele.")
				2: return number("Câte grame de glucoză reprezintă %d mol? M = 180 g/mol."%n,180*n,"Masa glucozei este produsul dintre cantitatea de substanță și 180 g/mol.")
				3:
					var mass = [28,42,104,54,56][i%5]
					var monomer = ["etenă","propenă","stiren","buta-1,3-dienă","but-1-enă"][i%5]
					return number("Un lanț obținut prin adiție din %s are %d unități de %d g/mol. Ce masă molară are în g/mol, ignorând capetele?"%[monomer,n*100,mass],n*100*mass,"Înmulțește gradul de polimerizare cu masa molară a unității.")
				4:
					var types = ["Monozaharidă","Dizaharidă","Polizaharidă","Proteină","Aminoacid"]
					return options("Cum se clasifică "+["glucoza","zaharoza","celuloza","hemoglobina","glicina","fructoza","lactoza","amidonul","colagenul","alanina"][i]+"?",types[i%5],types,["Are o singură unitate de glucidă.","Conține două resturi de monozaharide.","Este un lanț de resturi de monozaharide.","Conține lanțuri polipeptidice.","Conține grupe amino și carboxil."][i%5])
				5:
					var compound = ["zaharoză","trigliceride","dipeptide","maltoză","tripeptide"][i%5]
					var bonds = [1,3,1,1,2][i%5]
					return number("Câți moli de apă se consumă la hidroliza completă a %d mol de %s? Consideră lanțuri peptidice liniare."%[n,compound],n*bonds,"Se consumă apă pentru fiecare legătură hidrolizată, câte %d mol de apă per mol de compus."%bonds)
	return []
