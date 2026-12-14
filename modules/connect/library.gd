extends RefCounted

const Rules = preload("res://modules/organic_rules.gd")
const TITLES = ["Denumiri și formule","Structuri moleculare","Familii chimice","Legături chimice","Formule generale","Izomeri","Grupe funcționale","Chimia în viața cotidiană","Reacții chimice","Provocarea finală"]
const TASKS = [
	"Unește numele cu formula moleculară.",
	"Găsește structura fiecărei molecule.",
	"Unește fiecare compus cu familia sa.",
	"Alege ordinul maxim al legăturii C–C.",
	"Catene deschise · o singură funcțiune. n = numărul de atomi C.",
	"Leagă fiecare formulă de toți izomerii ei.",
	"Identifică grupa funcțională completă.",
	"Unește compusul cu indiciul cotidian.",
	"Identifică produșii organici ai reacției.",
	"Urmărește cerința de pe fiecare cartonaș."
]
const TAGS=["Formulă","Structură","Familie","Ordin C–C max.","Formulă generală","Izomer","Grupă","Utilizare","Produs"]
const GENERAL=[
	["Alcani","CₙH₂ₙ₊₂","Catene saturate cu legături simple."],
	["Alchene\no dublă","CₙH₂ₙ","O dublă reduce cu doi numărul de H. n ≥ 2."],
	["Alchine\no triplă","CₙH₂ₙ₋₂","O triplă reduce cu patru numărul de H. n ≥ 2."],
	["Alcooli\nsaturați","CₙH₂ₙ₊₂O","Un –OH înlocuiește un H din alcan."],
	["Aldehide\nsaturate","CₙH₂ₙO","Grupa –CHO are o legătură dublă C=O."],
	["Acizi mono-\ncarboxilici\nsaturați","CₙH₂ₙO₂","Grupa –COOH conține doi atomi de oxigen."],
	["Monoamine\nsaturate","CₙH₂ₙ₊₃N","Într-o amină primară, –NH₂ înlocuiește un H din alcan."],
	["Derivați mono-\nclorurați\nsaturați","CₙH₂ₙ₊₁Cl","Un atom de clor înlocuiește un H din alcan."]
]
const ISOMERS=[
	["C₄H₁₀","Butan","2-metilpropan"],
	["C₅H₁₂","Pentan","2-metilbutan","2,2-dimetilpropan"],
	["C₄H₈","But-1-enă","But-2-enă","2-metilpropenă","Ciclobutan"],
	["C₃H₆","Propenă","Ciclopropan"],
	["C₂H₆O","Etanol","Dimetil eter"],
	["C₃H₈O","Propan-1-ol","Propan-2-ol","Metoxietan"],
	["C₃H₆O","Propanal","Propanonă"],
	["C₂H₄O₂","Acid etanoic","Metanoat de metil"],
	["C₄H₆","But-1-ină","But-2-ină","Buta-1,3-dienă"]
]
const GROUPS=[
	["CH₃–OH","Hidroxil\n–OH","Un alcool are –OH pe un carbon saturat."],
	["CH₃–CH₂–OH","Hidroxil\n–OH","Etanolul este un alcool."],
	["CH₃–COOH","Carboxil\n–COOH","La acizi, C=O și OH sunt pe același carbon."],
	["H–COOH","Carboxil\n–COOH","Acidul metanoic are un singur carbon."],
	["CH₃–CHO","Aldehidă\n–CHO","Carbonilul terminal este legat de H."],
	["CH₃–CO–CH₃","Carbonil\ncetonic >C=O","La cetone, carbonilul este între doi atomi de carbon."],
	["CH₃–NH₂","Amino\n–NH₂","Azotul este legat de doi atomi de hidrogen."],
	["CH₃–O–CH₃","Eter\n–O–","Oxigenul se află între două grupe metil."],
	["CH₃–COO–CH₃","Ester\n–COO–","O grupă ester cuprinde legătura C(=O)–O–C."],
	["CH₃–C≡N","Nitril\n–C≡N","Carbonul are o legătură triplă cu azotul."],
	["CH₃–CONH₂","Amidă\n–CONH₂","Azotul este legat direct de carbonil."]
]
const LIFE=[
	["Metan","Principalul gaz\ndin gazul natural","Metanul este cel mai simplu alcan."],
	["Etenă","Maturarea\nfructelor","Etena este un hormon vegetal gazos."],
	["Acid etanoic","Gustul acru\nal oțetului","Se mai numește acid acetic."],
	["Glucoză","Zahărul\ndin sânge","Glicemia exprimă concentrația glucozei în sânge."],
	["Zaharoză","Zahăr de masă","Este o dizaharidă din glucoză și fructoză."],
	["Celuloză","Fibre de\nbumbac","Celuloza formează pereții celulelor vegetale."],
	["Amidon","Rezerva de\nenergie din\ncartofi","Plantele stochează glucoză sub formă de amidon."],
	["Acid citric","Acidul principal\ndin lămâi","Acidul citric are trei grupe carboxil."],
	["Lactoză","Zahărul\ndin lapte","Lactoza este formată din glucoză și galactoză."],
	["Cauciuc natural","Latex din\narborele Hevea","Componenta elastică este poliizoprenul."],
	["Acid ascorbic","Vitamina C","Acidul ascorbic este o vitamină hidrosolubilă."],
	["Vanilină","Aroma tipică\na vaniliei","Vanilina conține o grupă aldehidă."],
	["Limonen","Miros de coajă\nde portocală","Limonenul este o hidrocarbură din uleiurile de citrice."]
]
const REACTIONS=[
	["Etenă + H₂","Etan","Adăugarea H₂ transformă C=C în C–C."],
	["Propenă + H₂","Propan","Hidrogenarea păstrează cei trei atomi de carbon."],
	["Etină + H₂\nadiție parțială","Etenă","O singură adiție de H₂ reduce tripla la o dublă."],
	["Propină + H₂\nadiție parțială","Propenă","O adiție parțială păstrează o legătură dublă."],
	["Etenă + H₂O\nhidratare","Etanol","H și OH se adaugă la dubla legătură."],
	["Etenă\npolimerizare","Polietilenă","Unitatea repetitivă este –CH₂–CH₂–."],
	["Propenă\npolimerizare","Polipropilenă","Unitatea repetitivă este –CH₂–CH(CH₃)–."],
	["Etanol\noxidare până\nla aldehidă","Etanal","Un alcool primar poate da o aldehidă."],
	["Etanal\noxidare la acid","Acid etanoic","Grupa –CHO devine –COOH."],
	["Propan-2-ol\noxidare la\ncetonă","Propanonă","Un alcool secundar poate da o cetonă."],
	["But-1-enă + H₂","Butan","Hidrogenarea dublei păstrează catena."],
	["Propanal\noxidare la acid","Acid propanoic","Oxidarea grupei terminale păstrează trei atomi de carbon."]
]

static func subscript(s:String):
	for i in 10: s=s.replace(str(i),"₀₁₂₃₄₅₆₇₈₉"[i])
	return s

static func pool(level:int,grade:int):
	var rows=[]
	if level==4: return GENERAL.slice(0,7 if grade<=10 else 8)
	if level==5:
		for group in ISOMERS:
			for name in group.slice(1):
				rows.append([group[0],name,"Izomerii au aceeași formulă moleculară, dar conectivități diferite."])
		return rows
	if level==6: return GROUPS.slice(0,9 if grade<=10 else 11)
	if level==7:
		var everyday=LIFE.duplicate()
		if grade>=12:
			everyday.append_array([
				["Glicogen","Rezerva de\nglucoză din\nmușchi","Glicogenul este un polimer ramificat al glucozei."],
				["Keratină","Proteina din\npăr și unghii","Keratina este o proteină structurală."],
				["Colagen","Proteina din\ntendoane","Colagenul conferă rezistență țesutului conjunctiv."],
				["Hemoglobină","Transportă O₂\nîn eritrocite","Hemoglobina este o proteină cu grupări hem."],
			])
		return everyday
	if level==8:
		var reactions=REACTIONS.slice(0,9 if grade<=10 else 12)
		if grade>=12:
			reactions.append_array([
				["Zaharoză\nhidroliză","Glucoză +\nfructoză","Apa participă la scindarea legăturii glicozidice."],
				["Amidon\nhidroliză totală","Glucoză","Amidonul este format din unități de glucoză."],
				["Proteine\nhidroliză totală","Aminoacizi","Se scindează legăturile peptidice."],
				["Trigliceride\nhidroliză totală\nîn mediu acid","Glicerol +\nacizi grași","Hidroliza celor trei grupe ester eliberează glicerol și acizi grași."],
			])
		return reactions
	if level==0: rows.append(["Metan","CH₄","Carbonul formează patru legături cu H."])
	if level==1: rows.append(["Metan","H\n│\nH–C–H\n│\nH","Metanul are patru legături simple."])
	var families=3 if level==3 else clampi(grade-6,4,6)
	for k in families:
		for n in range(2,6):
			var m=Rules.molecule(n,k)
			var title=m.title.left(1).to_upper()+m.title.substr(1)
			var structure=subscript(m.structure)
			var formula=subscript(m.facts[0])
			var why="%s are %d atomi de carbon. %s."%[title,n,m.facts[2]]
			match level:
				0: rows.append([title,formula,why])
				1: rows.append([title,structure,why])
				2: rows.append([title,m.facts[1],structure+" · "+m.facts[2]])
				3: rows.append([structure,["Simplă\nC–C","Dublă\nC=C","Triplă\nC≡C"][k],"Ordinul maxim este "+str(k+1)+"."])
	return rows
