extends RefCounted
## Append-only indices in each category form stable IDs across saves.
const NAMES = {
	hair="Cascadă|Țepi|Coc lateral|Bob|Breton drept|Ondulat|Pixie|Bucle|Cozi duble|Afro|Coc înalt|Cărare|Asimetric|Împletit|Pompadour|Mediu|Lung|Două cocuri|Creastă|Scurt|Lins",
	skin="Piersică|Caramel|Brun|Roz cald|Ivoriu|Miere|Măsliniu|Cupru|Cacao|Abanos|Nisip|Chihlimbar",
	face="Zâmbet|Surpriză|Veselie|Calm|Curiozitate|Încântare|Complice|Fluierat|Încredere|Gânditor|Râs",
	eye="Clasic|Rotund|Migdală|Visător|Steluțe|Gene|Păpușă|Atent|Senin|Sclipiri",
	brow="Arc|Drept|Gros|Fin|Ridicat|Hotărât|Curios|Dublu",
	top="Tricou|Polo|Cămașă|Hanorac|Pulover|Helancă|Marinar|Atom|Argyle|Baseball|Tunică|Fulger|Moleculă|Vestă|Flori",
	coat="Fără|Halat clasic|Halat modern|Denim|Cardigan|Universitar|Orbită|Expediție|Bomber|Sacou|Trenci|Geacă moto|Pelerină|Puf|Kimono|Halat scurt",
	pants="Jeans|Chino|Costum|Cargo|Jogging|Evazați|Carouri|Sport|Scurți|Salopetă|Petice|Pescărești",
	shoe="Tenisi|Mocasini|Oxford|Bocanci|Laborator|Sport|Ghete|Balerini|Cizme|Sandale",
	glass="Fără|Rotunzi|Vintage|Drepți|Protecție|Aviator|Pisică|Hexagon|Semilună|Vizieră|Oval|Fluture|Pătrați",
	extra="Ceas|Brățară|Căști|Șapcă|Beretă|Fular|Ecuson|Pin atom|Rucsac|Fundă|Agrafă|Colier|Cravată|Papion|Căciulă|Bandană|Cercei|Borsetă|Pin stea|Curea|Pălărie|Eprubete",
	bg="Laborator|Răsărit|Nocturn|Botanic|Arctic|Apus|Bule|Cristale|Grilă|Curcubeu|Eclipse|Valuri|Confetti|Bibliotecă|Constelații"
}
const TABS={hair="Păr",skin="Ten",face="Expresie",eye="Ochi",brow="Sprâncene",top="Bluze",coat="Jachete",pants="Pantaloni",shoe="Pantofi",glass="Ochelari",extra="Accesorii",bg="Fundal"}
const SKIN=["ffca9d","c68058","8f503c","f7b49a","ffe0c8","e7a363","c99871","ad6447","713f35","532e2c","edbf95","d89059"]
const PALETTE=["382942","913b32","7957ad","172c48","995534","f9fcff","98ebd3","cfbcff","abd9ff","ffbba9","ee557d","3081cb","ffb836","0f9088","372f54","cb8111","10647d","352e4d","d3a078","bdd659","6654bc","e44138","704758","687790"]
const COLORS={hair=["382942"],eye=["352e4d"],coat=["f9fcff","f9fcff","8274bd"],top=["ee557d","ffe8cb","623762"],pants=["425781","8eaed6"],shoe=["494268","faf6ea"],glass=["372f54"]}
const SLOTS=["wrist","wrist","ears","hat","hat","neck","pin","pin","back","clip","clip","neck","neck","neck","hat","hat","ears","belt","pin","belt","hat","pin"]
const OUTFITS={
	"Cercetător clasic":[0,1,0,0,1,[6,0],"ee557d","f9fcff","425781"],
	"Cercetător modern":[5,2,1,4,4,[0],"226d79","a8ebdb","263553"],
	"Profesor":[2,4,2,2,10,[12],"fcddaf","965857","493647"],
	"Student":[3,0,0,5,0,[2,8],"7579ed","ffffff","32538e"],
	"Explorator":[1,7,3,3,5,[20,8],"fed168","bf8245","616849"],
	"Casual":[6,3,10,0,0,[1],"e5596e","5086bc","435171"],
	"Laborator futurist":[11,6,7,4,9,[0,7],"57f1de","373862","242753"],
	"Elegant":[2,9,2,2,8,[13],"f9fcff","584365","302746"],
	"Chimist vintage":[10,10,1,6,2,[4,21],"ffdb92","ce995d","66443b"],
	"Academic":[8,5,6,1,3,[6],"8c424b","444979","313450"],
	"Minimalist":[5,0,2,7,0,[11],"ffeac9","ffffff","413748"],
	"Creativ":[14,14,5,9,7,[9,16],"ff9372","aa74bf","21646a"]
}
static func legacy(old):
	var a={colors={},extra=[]}
	for k in NAMES:
		if k!="extra": a[k]=0
	var v=[0,0,0,0,0,0,0]
	if old is Array:
		for i in mini(old.size(),7):
			if old[i] is int and old[i]>=0 and old[i]<=[4,4,3,3,2,3,1][i]: v[i]=old[i]
	a.hair=1 if v[6] else (2 if v[0] in [1,2] else 3 if v[0]==4 else 0)
	if v[6]: a.extra=[13]
	a.coat=1
	a.skin=v[5]
	a.face=v[4]
	a.glass=v[3]
	for pair in [["hair",v[0]],["coat",5+v[1]],["top",10+v[2]],["glass",13+maxi(1,v[3])]]:
		a.colors[pair[0]]=PALETTE[pair[1]]
	a.colors.coat1=a.colors.coat
	a.colors.x13=a.colors.top
	return a

static func channels(k):
	return ["ffbf4d","6656ab"] if k.begins_with("x") else COLORS.get(k,[])

static func color(a,k,i=0):
	return a.colors.get(k+("" if not i else ("_"+str(i) if k.begins_with("x") else str(i))),channels(k)[i])

static func equip(a,id):
	if id in a.extra:
		a.extra.erase(id)
		return
	for other in a.extra.duplicate():
		if SLOTS[other]==SLOTS[id] or (SLOTS[other] in ["hat","clip"] and SLOTS[id] in ["hat","clip"]): a.extra.erase(other)
	a.extra.append(id)

static func valid_color(c):
	return c is String and c.length()==6 and c.is_valid_html_color() and not c.contains("#")

static func clean(raw,old=[]):
	var a=legacy(old)
	if not raw is Dictionary: return a
	for k in NAMES:
		var id=raw.get(k)
		if k=="extra":
			if id is Array:
				a.extra=[]
				for j in id:
					if j is int and j>=0 and j<SLOTS.size() and j not in a.extra: equip(a,j)
		elif id is int and id>=0 and id<NAMES[k].split("|").size(): a[k]=id
	if raw.get("colors") is Dictionary:
		a.colors={}
		for k in raw.colors:
			if (k is String or k is StringName) and str(k).length()<12 and valid_color(raw.colors[k]): a.colors[str(k)]=raw.colors[k]
	return a

static func load_book(data):
	var b={version=1,current=legacy(data.get("look",[])),saved=[],favorites=[],recent=[],swatches=[],unlocked=[]}
	var raw=data.get("wardrobe")
	if data.get("treasure",false): b.unlocked.append("glass:2")
	if not raw is Dictionary or raw.get("version")!=1: return b
	b.current=clean(raw.get("current"),data.get("look",[]))
	for k in ["favorites","recent","swatches","unlocked"]:
		if raw.get(k) is Array:
			for v in raw[k]:
				if v is String and v not in b[k] and v.length()<48 and (k in ["favorites","unlocked"] or valid_color(v)): b[k].append(v)
	if raw.get("saved") is Array:
		for slot in raw.saved.slice(0,24):
			if slot is Dictionary and slot.get("title") is String:
				b.saved.append({title=slot.title.left(28),star=slot.get("star")==true,style=clean(slot.get("style"))})
	return b

static func preset(title):
	var row=OUTFITS[title]
	var a=legacy([])
	for i in 6: a[["top","coat","pants","shoe","glass","extra"][i]]=row[i].duplicate() if i==5 else row[i]
	a.colors={top=row[6],coat=row[7],pants=row[8],coat1=Color(row[7]).lightened(.28).to_html(false),coat2=row[6],shoe=row[8],glass="cb8111" if row[4]==2 else "372f54"}
	return clean(a)

static func dress(a,style):
	for k in ["top","coat","pants","shoe","glass","extra"]: a[k]=style[k].duplicate() if k=="extra" else style[k]
	for k in a.colors.keys():
		if k not in ["eye","hair"]: a.colors.erase(k)
	for k in style.colors:
		if k not in ["eye","hair"]: a.colors[k]=style.colors[k]

