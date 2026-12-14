extends RefCounted
const B=preload("res://modules/challenge/course_bank.gd")

static func extra(g,u,i):
	var n=i+1
	var f=B.SUBSTANCES[i]
	var m=B.MASSES[i]
	match g:
		7:
			var z=i+11
			var element=B.ELEMENTS[i]
			match u:
				0: return B.number("Câți atomi de oxigen sunt în %d molecule de SO₃?"%(n+2),3*(n+2),"Fiecare moleculă conține trei atomi de oxigen.")
				1: return B.options("Ce element are simbolul "+element+"?",B.NAMES[i],B.NAMES.slice(i)+B.NAMES,"Simbolul "+element+" reprezintă elementul "+B.NAMES[i]+".")
				2: return B.options("Ce atom are %d protoni?"%z,element,B.ELEMENTS.slice(i)+B.ELEMENTS,"Numărul de protoni este numărul atomic Z al elementului "+element+".")
				3: return B.number("Nucleul de %s are %d protoni și %d neutroni. A = ?"%[element,z,z+1],2*z+1,"Adună protonii și neutronii.")
				4: return B.number("Masa moleculară relativă a %s este %s. Care este suma maselor relative pentru %d molecule?"%[f,m,n+2],m*(n+2),"Înmulțește masa relativă cu numărul moleculelor.")
				5: return B.number("Câte molecule de %s conțin în total %d atomi?"%[f,[3,3,4,2,2,2,3,4,2,3][i]*(n+3)],n+3,"Împarte totalul la suma indicilor din formulă.")
		8:
			match u:
				0: return B.number("Soluția are %d g apă și %d g zahăr. Ce masă are în grame?"%[80+n,2*n],80+3*n,"Adună masa solventului și masa substanței dizolvate.")
				1:
					var formula=["CaO","H₂CO₃","NaOH","KCl","CO₂","H₂SO₃","Ba(OH)₂","NaNO₃","Fe₂O₃","HCl"][i]
					return B.options("Clasifică substanța %s în soluție sau în stare pură, după formulă."%formula,B.CLASSES[i%4],B.CLASSES,["Oxigenul apare împreună cu un singur alt element.","În apă cedează protoni.","Este un hidroxid metalic.","Conține un cation metalic și un rest acid."][i%4])
				2: return B.number("Ce cantitate în mol reprezintă %s g de %s? M = %s g/mol."%[m*(n+0.5),f,m],n+0.5,"Împarte masa la masa molară.")
				3: return B.number("%d mol de %s cântăresc %s g. Află M în g/mol."%[n+1,f,(n+1)*m],m,"M = m / n.")
				4: return B.number("Câte grame de sare conțin 250 g de soluție de concentrație %d%%?"%(2*n),5*n,"Înmulțește masa soluției cu procentul împărțit la 100.")
				5: return B.number("2H₂ + O₂ → 2H₂O. Câți moli de H₂ reacționează cu %d mol de O₂?"%(n+1),2*(n+1),"Raportul molar H₂ la O₂ este 2 la 1.")
		9:
			match u:
				0: return B.number("Câți moli de Na⁺ provin din %d mol de Na₂SO₄ complet disociat?"%n,2*n,"O unitate de formulă conține doi ioni Na⁺.")
				1: return B.number("Câți moli de Cl⁻ dau %d mol de MgCl₂ prin disociere completă?"%(n+1),2*(n+1),"MgCl₂ → Mg²⁺ + 2Cl⁻.")
				2: return B.number("Câți electroni conțin în total %d ioni Na⁺? Z = 11."%n,10*n,"Fiecare ion a pierdut un electron și are 10.")
				3: return B.number("Un aliaj de 500 g conține %d g Zn. Ce procent reprezintă zincul?"%(15*n),3*n,"Împarte masa zincului la 500 și înmulțește cu 100.")
				4:
					var ox=["CO","CO₂","NO","NO₂","ZnO","MgO","K₂O","Na₂O","CaO","CuO"][i]
					return B.number("Determină numărul de oxidare al primului element din %s."%ox,[2,4,2,4,2,2,1,1,2,2][i],"Suma numerelor de oxidare este zero. Oxigenul are −2.")
				5:
					var salts=["AgCl","BaSO₄","CaCO₃","Cu(OH)₂","Fe(OH)₃","AgBr","AgI","Mg(OH)₂","BaCO₃","Al(OH)₃"]
					var anions=["Cl⁻","SO₄²⁻","CO₃²⁻","OH⁻","OH⁻","Br⁻","I⁻","OH⁻","CO₃²⁻","OH⁻"]
					return B.options("Ce anion participă la formarea precipitatului "+salts[i]+"?",anions[i],anions,"Identifică partea negativă din formula precipitatului.")
		10:
			var alk=B.formula(n,2*n+2)
			match u:
				0: return B.number("Câți atomi are în total o moleculă de "+alk+"?",3*n+2,"Adună indicii carbonului și hidrogenului.")
				1: return B.number("Câte legături C–C are un alcan aciclic cu %d atomi de carbon?"%(n+1),n,"O catenă aciclică de k atomi are k − 1 legături între atomii de carbon.")
				2: return B.number("Calculează M în g/mol pentru %s. C = 12, H = 1."%B.formula(n+1,2*n+2),14*(n+1),"Adună contribuțiile carbonului și hidrogenului.")
				3: return B.number("Câte grame de hidrogen conțin 2 mol de %s? H = 1."%alk,4*n+4,"Înmulțește indicele hidrogenului cu 2.")
				4: return B.number("Câți moli de CO₂ se formează la arderea completă a 3 mol de %s?"%alk,3*n,"Fiecare atom de carbon ajunge într-o moleculă de CO₂.")
				5: return B.options("Formula empirică este CH₂. M = %d g/mol. Alege formula moleculară (C = 12, H = 1)."%(14*(n+1)),B.formula(n+1,2*n+2),[alk,B.formula(n+2,2*n+4),B.formula(n+3,2*n+6)],"Împarte masa molară la 14 și multiplică ambii indici.")
		11:
			match u:
				0: return B.number("Câți atomi de carbon are alcanul cu %d atomi de hidrogen?"%(2*n+2),n,"Din H = 2n + 2 rezultă n = (H − 2) / 2.")
				1,2,3:
					var c=n+1
					return B.number("Câți atomi de hidrogen are o moleculă de %s cu %d atomi de carbon?"%[["alcan","alchenă aciclică cu o dublă legătură","alchină aciclică cu o triplă legătură"][u-1],c],2*c+4-2*u,"Folosește expresia "+["2n + 2","2n","2n − 2"][u-1]+".")
				4:
					var classes=["aldehidelor","cetonelor","acizilor carboxilici","esterilor","aminelor","amidelor","eterilor","alcoolilor","fenolilor","derivaților halogenați"]
					var compounds=["HCHO","CH₃COCH₂CH₃","CH₃COOH","HCOOCH₃","C₂H₅NH₂","HCONH₂","C₂H₅OC₂H₅","C₂H₅OH","C₆H₅OH","C₂H₅Br"]
					return B.options("Care formulă aparține clasei "+classes[i]+"?",compounds[i],compounds.slice(i)+compounds,"Caută "+["–CHO","C=O între două resturi alchil","–COOH","–COO– între restul acid și alchil","–NH₂ fără carbonil","–CONH₂","–O– între resturi alchil","–OH pe carbon saturat","–OH pe nucleul aromatic","un halogen"][i]+".")
				5: return B.number("Câți atomi de carbon are o moleculă de "+B.STEMS[i]+"an?",n,"Rădăcina "+B.STEMS[i]+"- indică lungimea catenei.")
		12:
			match u:
				0: return B.number("Câți moli de glucoză sunt în %d g? M = 180 g/mol."%(180*n),n,"Împarte masa la 180.")
				1: return B.number("O peptidă liniară are %d legături peptidice. Câte resturi de aminoacizi conține?"%(n+2),n+3,"Adaugă 1 la numărul de legături.")
				2: return B.number("Câte grame cântăresc %d mol de zaharoză? M = 342 g/mol."%n,342*n,"Înmulțește cantitatea cu masa molară.")
				3: return B.number("Polietilena are M = %d g/mol. Unitatea are 28 g/mol. Află gradul de polimerizare, ignorând capetele."%(2800*n),100*n,"Împarte masa molară a lanțului la 28.")
				4:
					var names=["glucoza","zaharoza","celuloza","hemoglobina","glicina","fructoza","lactoza","amidonul","colagenul","alanina"]
					var props=["aldohexoză","dizaharidă formată din glucoză și fructoză","polizaharidă structurală vegetală","proteină care transportă oxigen","aminoacid cu radical H","cetohexoză","glucidă din lapte formată din glucoză și galactoză","polizaharidă de rezervă vegetală","proteină structurală din tendoane","aminoacid cu radical metil"]
					return B.options("Identifică substanța descrisă astfel: "+props[i]+".",names[i],names.slice(i)+names,names[i].capitalize()+" este o "+props[i]+".")
				5: return B.number("Câți moli de glucoză se obțin la hidroliza completă a %d mol de maltoză?"%n,2*n,"Maltoza conține două resturi de glucoză.")
	return []

static func pool(g,u):
	var rows=B.build(g,u).duplicate()
	for i in 10: rows.append(extra(g,u,i))
	return rows

static func daily(topics,ordinal):
	var result=[]
	for k in 3:
		var pos=posmod(ordinal*3+k,topics.size()*20)
		var index=pos%topics.size()
		var source=topics[index]
		var idx=(floori(float(pos)/topics.size())*7+index*3)%20
		var row=B.build(source[0],source[1])[idx] if idx<10 else extra(source[0],source[1],idx-10)
		result.append([source[0],source[1],row])
	return result
