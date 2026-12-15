extends RefCounted
const W=preload("res://modules/adventure/wardrobe.gd")
const REAR="""<path fill="#HAIR" d="M76 105Q58 24 140 20Q221 4 226 83L219 147Q223 163 232 170Q216 188 182 183L103 180Q74 188 62 166Q78 155 76 105Z"/>"""
const BUN="""<path fill="#HAIR" d="M77 75C33 70 30 14 74 10C105 3 127 26 116 52Z"/>
		<path fill="none" stroke="#fff" opacity=".23" stroke-width="7" d="M55 42Q56 23 78 22"/>
		<path fill="none" stroke="#SHIRT" stroke-width="9" d="M69 65Q79 43 105 40"/>"""
const SPIKES="""<path fill="#HAIR" d="M83 113L72 85Q63 59 84 44L68 41Q80 25 114 25L104 11L137 18Q159 2 193 10L183 19Q232 22 228 67L217 110L209 78L194 69L180 46Q159 73 122 76L135 60Q113 74 91 74Z"/>
		<path fill="none" stroke="#fff" opacity=".2" stroke-width="7" d="M95 48L120 39M135 37Q162 23 184 30"/>"""
const SWEEP="""<path fill="#HAIR" d="M82 111Q60 88 72 55L62 61Q64 39 90 30Q100 14 143 13L133 6Q181 4 199 26Q241 38 217 111L208 88Q192 84 182 53Q158 82 117 79L136 62Q120 73 93 79Z"/>
		<path fill="none" stroke="#fff" stroke-width="7" opacity=".15" d="M91 48Q113 28 159 30M108 54L121 49"/>"""
const BOB="""<path fill="#HAIR" d="M82 115Q53 48 103 28Q132 8 171 23Q225 14 226 86L215 116Q211 68 173 47Q157 71 109 81L118 70Q90 79 82 115Z"/>
		<path fill="none" stroke="#fff" stroke-width="7" opacity=".19" d="M92 55Q109 35 143 34M195 44L207 55"/>"""
const HEAD="""<path fill="#SKIN" d="M87 99C56 78 58 135 91 133M213 99C245 78 240 135 209 133"/>
	<path fill="#SKIN" d="M82 92Q87 36 152 39Q220 40 217 101L213 123C207 152 175 169 150 169C116 169 85 147 84 119Z"/>
	<path fill="#ad475b" opacity=".16" stroke="none" d="M89 81Q154 92 184 64L215 98V71L177 42L109 52Z"/>"""
const FLASK="""<path fill="#SKIN" d="M46 257Q43 231 53 226Q66 214 77 230L73 258Z"/>
	<path fill="#e2fafb" d="M52 175H74V209L100 251Q103 264 91 264H35Q23 264 26 251L52 209Z"/>
	<path fill="#2dcbb6" stroke="none" d="M43 228Q53 222 68 228Q77 232 83 228L97 253Q99 261 91 261H35Q26 261 29 253Z"/>
	<rect x="47" y="173" width="32" height="9" rx="4" fill="#a6deef"/>
	<path fill="none" stroke="#fff" stroke-width="4" d="M59 190V210L42 242"/>
	<path fill="#SKIN" d="M40 237C25 218 19 246 34 257L44 258Q51 253 43 248Q53 246 40 237Z"/>
	<path fill="none" d="M35 243L43 248"/>
	<circle fill="#fff" stroke="none" cx="71" cy="239" r="4"/>
	<circle fill="#fff" stroke="none" cx="79" cy="249" r="3"/>"""
const SKY="""<g fill="none" stroke="#fff" stroke-opacity=".68" stroke-width="3">
	<path d="M22 125l26-15 25 15v30l-25 15-26-15zM225 65l24-14 23 14v27l-23 14-24-14z"/>
	<path d="M73 125l19-11m157-63V32M48 170v28"/></g>
	<g fill="#fff"><circle cx="48" cy="110" r="6"/><circle cx="48" cy="198" r="5"/><circle cx="249" cy="32" r="6"/><path d="M47 55l3 10 10 3-10 3-3 10-3-10-10-3 10-3zM263 130l4 13 12 4-12 3-4 13-4-13-12-3 12-4z"/></g>"""
const FRAME='<g stroke="#352e4d" stroke-width="3.5" stroke-linejoin="round" stroke-linecap="round">'
static func path(d,c="none",stroke="352e4d",weight=3.5):
	return '<path d="%s" fill="%s" stroke="#%s" stroke-width="%s"/>'%[d,"none" if c=="none" else "#"+c,stroke,weight]

static func oval(x,y,w,h,c,stroke="352e4d",weight=3):
	return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" stroke="#%s" stroke-width="%s"/>'%[x,y,w,h,"none" if c=="none" else "#"+c,stroke,weight]

static func group(svg,t):
	return '<g transform="'+t+'">'+svg+'</g>'

static func shade(c):
	return Color(c).darkened(.23).to_html(false)

static func hair(a,rear):
	var i=a.hair
	if rear:
		var s=REAR if i in [0,2,3,4,5,8,10,13,15,16,17] else ""
		if i==2: s+=BUN
		if i==10: s+=oval(151,27,42,34,"HAIR")+path("M119 30Q149 14 181 30","none","SHIRT",7)
		if i==9: s+=oval(150,91,109,94,"HAIR")
		if i in [8,13,17]:
			for x in [62,238]:
				if i==13:
					for n in 5: s+=oval(x+n%2*7,111+n*23,17-n,18,"HAIR")
				else: s+=oval(x,54 if i==17 else 131,34,34 if i==17 else 70,"HAIR")
		if i==16: s+=path("M75 95L46 249Q150 287 254 249L222 95Z","HAIR")
		if i==15: s+=path("M75 92L52 206L104 192H198L249 208L225 92Z","HAIR")
		return s
	if i==1: return SPIKES
	if i in [0,8,13,16]: return SWEEP
	if i in [2,3,10,17]: return BOB
	if i in [7,9]:
		var curls=""
		for n in 7:
			var x=78+n*24
			curls+=oval(x,41+abs(n-3)*7,25 if i==9 else 19,25 if i==9 else 20,"HAIR")
			curls+=path("M%d %dq6-10 15-7"%[x-10,37+abs(n-3)*7],"none","GLOW",4)
		return curls
	var cuts={
		4:"L212 78H178L174 64L170 78H96L85 112",5:"Q199 89 190 54Q163 93 149 59Q111 101 106 66L85 110",
		6:"L201 58L184 73L180 46L136 64L141 43L86 85",
		11:"Q181 88 151 44Q128 81 85 94",12:"L197 41Q155 76 102 87L80 139",
		14:"L207 60Q233 0 157 11Q65-5 94 53L85 95",
		15:"Q171 83 123 48Q93 69 82 137",18:"L192 52L180 10L153 21L133 0L112 55L85 97",
		19:"L203 70Q152 40 96 70L85 102",20:"Q151 20 85 100"}
	return path("M85 100C42 -2 251 -13 216 105"+cuts[i]+"Z","HAIR")+path("M100 46Q124 25 157 29","none","GLOW",6)

static func features(a,blink):
	var s=""
	for x in [119,181]:
		var side=1 if x==119 else -1
		var brow=["M-12-19Q0-25 11-20","M-12-19H11","M-13-19L-5-22L10-20","M-11-18Q1-28 10-17","M-10-16L10-24","M-12-23L10-17","M-13-15Q-9-26 10-23","M-14-18L-10-21M-5-22H10"][a.brow]
		var e=path(brow,"none","HAIR",[4.5,4,7,2,4,5,4,4][a.brow])
		e+=oval(0,23,14,5,"ffac96","ffac96",0)
		if blink or a.face==2 or (a.face==6 and x==181):
			e+=path("M-10 3Q0-9 10 3" if not blink else "M-10 2Q0 7 10 2")
		else:
			var i=a.eye
			var w=[11,14,15,12,12,11,10,13,14,12][i]
			var h=[13,14,9,8,13,12,15,10,7,13][i]
			e+=path("M-16 0Q0-19 15 0Q0 18-16 0Z","ffffff") if i==2 else oval(0,1,w,h,"ffffff","352e4d",1.6)
			e+=oval(0,1,w*.63,h*.78,"EYE","352e4d",1)+oval(0,1,4,h*.54,"352e4d","352e4d",0)
			if i==4: e+=path("M0-8L2-2L8 0L2 2L0 8L-2 2L-8 0L-2-2Z","ffffff","ffffff",0)
			else: e+=oval(3,-3,3,3,"ffffff","ffffff",0)
			if i==5: e+=path("M-15-10L-9-6M-10-15L-6-10M-13-3Q-8-16 7-10")
			if i==7: e+=path("M-13-11L12-6")
			if i==3: e+=path("M-13-5H12")
			if i==9: e+=oval(-4,5,3,3,"ffffff","ffffff",0)+oval(-5,-6,2,2,"ffffff","ffffff",0)
		s+=group(e,"translate(%d 108) scale(%d 1)"%[x,side])
	s+=path("M150 117L147 124L152 125","none","88423b",2)
	var mouths=["M135 138Q149 144 165 138Q152 159 135 138Z","M144 142a6 8 0 1 0 12 0a6 8 0 1 0-12 0","M135 138Q149 144 165 138Q152 159 135 138Z","M141 141Q150 146 159 141","M145 143Q150 136 157 141","M132 137Q151 144 168 137Q151 167 132 137Z","M139 140Q150 153 165 135","M146 138Q158 141 146 146","M135 138L143 143H158L165 138","M144 142L160 140","M131 136H169Q150 171 131 136Z"]
	s+=path(mouths[a.face],"a54559" if a.face in [0,1,2,5,10] else "none")
	if a.face in [0,2,5,10]: s+=path("M146 145H154","none","ff9099",2)
	if a.face in [5,10]: s+=path("M140 140H160","none","ffffff",4)
	if a.glass:
		var c=W.color(a,"glass")
		s+=path("M143 108Q150 102 157 108M94 104L79 99M206 104L221 99","none",c,4)
		if a.glass==2: s+=path("M137 93Q150 81 163 93M98 98L81 91M202 98L219 91","none",c,3)
		var lens=["","M-24 0a24 22 0 1 0 48 0a24 22 0 1 0-48 0","M-23 0a23 22 0 1 0 46 0a23 22 0 1 0-46 0","M-24-12Q-24-21-14-21H15Q24-21 24-12V12Q24 21 15 21H-15Q-24 21-24 12Z","M-29-19H26V12Q-3 36-29 13Z","M-26-17Q-35 39 8 21Q45-18 16-18Z","M-30-25L-20 11Q12 36 24-12Z","M-26 0L-13-22H13L26 0L13 22H-13Z","M-23 2Q0 36 23 2Z","M-32-18H32V15H-28Z","M-24 0a24 15 0 1 0 48 0a24 15 0 1 0-48 0","M-29-20Q-27 27-9 21L24 9V-10Z","M-22-22H22V22H-22Z"][a.glass]
		for x in [119,181]:
			s+=group('<g fill-opacity=".14">'+path(lens,"bbfeff",c,6 if a.glass==4 else 4)+'</g>'+path("M-15-7L-10-12","none","ffffff",3),"translate(%d 108) scale(%d 1)"%[x,1 if x==119 else -1])
	return s

static func legs(a):
	var c=W.color(a,"pants")
	var d=W.color(a,"pants",1)
	var i=a.pants
	var y=[381,372,385,382,377,388,380,380,335,383,380,357][i]
	var w=[24,21,26,29,18,37,24,22,30,28,23,27][i]
	var s=""
	for side in [1,-1]:
		var leg=path("M98 261H150V320L%d %dH%dZ"%[118+w,y,118-w],"PANTS")
		leg+=path("M106 298L%d %d"%[126-w,y-6],"none",shade(c),5)
		var details=["M101 307Q122 314 124 293M99 372H139","M103 326L116 304M102 364H136","M120 303V379","M96 327H128V356H96ZM96 327L112 340L128 327","M101 362H136V377H101Z","M107 323L95 379M91 375H149","M110 302V377M131 301V377M99 316H144M98 336H143M96 356H141","M105 298L102 372M112 300L109 373","M95 325H147","M104 303H137V326L121 332L104 326Z","M109 344L131 339L135 359L113 364Z","M95 347H144V357H95Z"][i]
		leg+=path(details,d if i in [3,4,9,10,11] else "none",d if i not in [3,4,9,10,11] else "352e4d",3)
		var model=a.shoe
		var h=[375,383,379,361,373,378,368,386,347,382][model]
		var shoe=path("M97 %dH138L141 407H77Q70 391 96 387Z"%[h],"SHOE")
		var trim=W.color(a,"shoe",1)
		shoe+=path(["M78 400H139M97 386L109 390M101 380L113 384","M93 389H122L111 396Z","M86 390Q101 391 100 405M108 384L121 390M108 390L121 384","M98 368H137M102 376H119M102 383H119M80 402H139","M87 392Q120 400 120 375M127 375V398","M87 396L109 401L131 386","M110 370V398H137M101 376H110M101 384H110","M96 387Q114 405 137 387","M99 355H137M99 366H137M118 366V384","M94 389L110 403M119 385L104 403M130 386V402"][model],"none",trim,4)
		shoe+=path("M79 405H138","none",shade(W.color(a,"shoe")),3)
		s+=group(path("M105 319H134V395H105Z","SKIN")+leg+shoe,"translate(%d 0) scale(%d 1)"%[0 if side==1 else 300,side])
	return s

static func top(a):
	var s=path("M121 168L81 186L72 291Q150 306 228 291L218 186L178 168Z","TOP")
	s+=path("M82 216L99 282L76 289ZM217 216L201 282L223 289Z",shade(W.color(a,"top")),shade(W.color(a,"top")),0)
	s+=path("M129 147V174Q148 194 171 174V147Z","SKIN")
	var d=W.color(a,"top",1)
	var t=W.color(a,"top",2)
	var motif=["M119 174Q150 212 181 174M83 285Q150 297 217 285","M113 173L126 165L150 186L128 205ZM187 173L174 165L150 186L172 205Z","M102 179L128 169L150 187L116 203ZM198 179L172 169L150 187L184 203Z","M90 185Q90 148 124 171L150 193L176 171Q210 148 210 185L186 207L150 193L114 207Z","M115 175L150 218L185 175M82 278H219","M121 161H179V190Q150 200 121 190Z","M84 210H216M83 233H217M81 256H219M79 279H221","M122 230H178M150 203V257","M150 193L175 230L150 267L125 230Z","M90 184L119 174L88 233ZM210 184L181 174L212 233Z","M121 172L157 193L136 217L110 177ZM180 172L149 187L170 215Z","M159 197L123 241H147L139 268L178 222H155Z","M114 236L140 212L171 233L194 211M171 233V260","M85 185L122 172L150 218L178 172L215 185L220 277H80Z","M116 217L148 245L182 210"][a.top]
	s+=path(motif,"none" if a.top in [0,4,6,7,12,14] else d,d if a.top in [0,4,6,7,12,14] else t,9 if a.top==6 else 4)
	match a.top:
		1,2,10,13:
			for j in (2 if a.top==1 else 5): s+=oval(150,205+18*j,3,3,t)
		3: s+=path("M136 191V227M164 191V227M121 244H179L197 275H103Z","none",t)
		4:
			for x in range(96,215,18): s+=path("M%d 227l6 11-6 11 6 11"%x,"none",d,3)
		7:
			for r in [0,60,120]: s+=group(oval(150,230,33,12,"none",d),"rotate(%d 150 230)"%r)
			s+=oval(150,230,6,6,t)
		12,14:
			for p in [[114,236],[140,212],[171,233],[194,211],[171,260]]:
				if a.top==14:
					for r in [0,90,180,270]: s+=group(oval(p[0],p[1]-8,5,7,d,t,1),"rotate(%d %d %d)"%[r,p[0],p[1]])
				s+=oval(p[0],p[1],6,6,t)
	return s

static func coat(a):
	var i=a.coat
	if not i: return ""
	var y=[0,296,309,270,300,279,304,295,276,294,327,278,298,283,300,267][i]
	var c=W.color(a,"coat")
	var d=W.color(a,"coat",1)
	var t=W.color(a,"coat",2)
	var open=[0,0,8,21,14,19,0,17,8,0,0,2,34,14,0,20][i]
	var s=""
	for side in [1,-1]:
		var half=path("M123 167L81 184L72 %dL%d %dV%dZ"%[y-5,150-open,y,253 if i in [1,4,9,14] else 208],"COAT")
		half+=path("M85 208L97 %dL76 %dZ"%[y-10,y-8],shade(c),shade(c),0)
		var cut=["","M126 166L103 174L95 201L116 202L105 214L150 256Z","M117 165L137 183L142 218L105 178Z","M98 177L121 166L135 190L108 208Z","M121 171L136 251V297H126V254L111 174Z","M111 173L122 169L132 208L121 208Z","M95 178L125 162L150 197V223L122 200Z","M92 180L124 167L133 205L112 187L93 199Z","M98 179L121 166L143 208L130 213Z","M122 166L95 190L113 194L101 205L150 252Z","M123 168L88 184L125 219L150 208Z","M95 181L127 166L148 203L115 230Z","M73 183Q93 144 121 163L116 212Z","M95 176Q109 147 125 168L136 206L101 195Z","M114 171L124 167L150 246V271Z","M99 178L123 167L131 204Z"][i]
		half+=path(cut,d)
		var seam=["","M108 180L102 196L119 197","M92 227L126 216M95 287L125 276","M86 213H121V240H86ZM86 213L104 226L121 213M91 261H128","M87 246H117V274H87Z","M80 259H130M80 269H130M90 249L109 226","M86 208L113 224V265L144 290M82 218L104 232","M89 210H123V238H89ZM90 221H123M85 253H124V282H85Z","M78 264H140M94 249L119 223","M94 252H125M89 260H120","M80 250H150M85 260H150M91 192L104 187","M97 233L128 208M91 260L111 241","M79 282L110 290M86 269L111 276","M83 211H136M81 234H136M79 257H136","M80 253H150V271H80Z","M91 213H120V246L105 252L91 246Z"][i]
		half+=path(seam,"none",t,5 if i in [5,6,14] else 3)
		s+=group(half,"translate(%d 0) scale(%d 1)"%[0 if side==1 else 300,side])
	if i==1:
		s+=path("M183 246V222","none","f56476",5)+path("M193 246V215","none","3573b1",5)+path("M173 232H205V260L189 267L173 260Z","COAT")+path("M174 239H204","none",t)
	if i in [1,2,9,10,11]:
		for j in 2: s+=oval(158+open,259+j*18,3,3,t)
	return s

static func accessory(a,i):
	var k="x"+str(i)
	var c=W.color(a,k)
	var t=W.color(a,k,1)
	match i:
		0: return path("M224 255L258 248L261 261L227 268Z",t)+oval(243,258,12,12,c)+path("M243 252V258H249")
		1: return path("M226 260L256 252","none",c,9)+oval(243,256,6,6,t)
		2: return path("M65 97C45-9 255-9 235 97","none",t,11)+oval(66,111,15,25,c)+oval(234,111,15,25,c)
		3: return path("M67 56Q77-6 150-5Q223-4 233 56Z",c)+path("M71 51Q177 31 263 59Q236 75 170 57Z",t)+oval(150,24,13,13,t)
		4: return path("M72 53Q22 16 121-2Q242-8 222 42L78 61Z",c)+path("M77 55L219 39","none",t,10)+oval(131,0,7,7,t)
		5: return path("M140 176L115 247L140 253L159 180Z",t)+path("M102 164Q142 179 198 163L194 187Q144 208 106 185Z",c)
		6: return path("M178 216H211V256H178Z",c)+oval(194,229,6,6,t)+path("M185 243H204M185 249H198","none",t,3)
		7: return oval(197,211,16,16,c)+oval(197,211,6,13,"none",t,2)+oval(197,211,13,6,"none",t,2)
		8: return path("M56 203Q49 177 84 175H220Q251 173 253 210L259 274H43Z",c)+path("M54 219H246V257H54Z",t)
		9,13:
			var bow=path("M124 181L149 190L176 181L170 204L150 195L130 204Z",c)+oval(150,192,6,6,t)
			return bow if i==13 else group(bow,"translate(52 -143)")
		10: return path("M81 64L115 43","none",c,9)+oval(103,51,7,7,t)
		11: return path("M119 176Q150 246 181 176","none",c,4)+oval(150,211,8,10,t)
		12: return path("M143 194L136 238L150 253L164 238L157 194Z",c)+path("M136 180H164L156 196H144Z",t)
		14: return path("M68 60Q76-7 147-6Q219-6 232 60Z",c)+oval(150,0,16,16,t)+path("M65 42H235V64H65Z",t)
		15: return path("M67 48Q150 23 231 48V65Q150 42 67 65Z",c)+path("M219 55L254 27L246 54L261 77Z",t)
		16: return oval(76,139,7,10,c,t)+oval(224,139,7,10,c,t)
		17: return path("M80 267H220V279H80Z",t)+path("M104 264H196Q191 306 150 303Q108 306 104 264Z",c)+path("M117 275H182","none",t)
		18: return path("M196 199L202 211H216L206 222L210 235L196 227L182 235L186 222L175 211H190Z",c,t)
		19: return path("M78 270H222V286H78Z",c)+path("M137 267H163V289H137Z",t)
		20: return path("M82 53L102 0H198L218 53Z",c)+path("M90 32H210V49H90Z",t)+oval(150,53,116,12,c)
		21: return path("M182 219V248M200 215V248","none",c,9)+path("M174 231H209V257H174Z",t)
	return ""

static func background(i):
	var c=["bfb4f6","ffc581","534586","7ccfa5","9fd1ff","fc9694","53c9cb","cf94ea","7da4cf","ffaecc","6968ae","72bcee","efac5b","cb9487","465993"][i]
	var light="beece8" if i==0 else Color(c).lightened(.4).to_html(false)
	var s=gradient("sky",light,c)+oval(150,185,148,183,c,c,0).replace('fill="#'+c+'"','fill="url(#sky)"')
	var marks=[SKY,"M35 124L75 148M58 73L116 131M150 22V101M241 70L183 129M267 131L212 156","M87 48L98 66L120 69L101 86L104 106L87 95L68 106L72 86L54 69L77 66Z","M55 303Q0 246 39 156Q88 203 55 303M245 303Q300 246 261 156Q212 203 245 303","M21 219L65 132L114 231L187 96L274 240","M15 203H286M18 224H281M24 245H275M39 267H261","M45 144a24 24 0 1 1 1 0M250 238a28 28 0 1 1 1 0M214 97a15 15 0 1 1 1 0","M18 205L58 137L95 205L58 274ZM211 152L248 94L282 152L248 205Z","M60 60V310M108 29V337M192 29V337M240 60V310M46 82H254M18 148H282M18 220H282M45 287H255","M24 185a126 126 0 0 1 252 0M45 185a105 105 0 0 1 210 0M65 185a85 85 0 0 1 170 0","M34 180a116 116 0 1 1 1 1M53 180a97 97 0 1 1 1 1","M10 198Q46 157 144 204T290 198M20 246Q70 210 150 246T278 246","M46 89L68 109M206 76L218 50M245 276L262 254M47 247L37 223M251 128L276 122","M22 151H278M25 258H275M40 148V99H64V148M231 256V189H253V256","M30 204L63 98L123 138L214 70L270 167L225 278L161 226"][i]
	s+='<g opacity=".65">'+(marks if not i else path(marks,"none","ffffff",9 if i in [9,12] else 4))+'</g>'
	return s+oval(150,408,101,9,shade(c),c,0)

static func gradient(id,light,dark):
	return '<defs><linearGradient id="%s" x2="42%%" y2="100%%"><stop stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient></defs>'%[id,light,dark]

# Keep ink and highlights separate from the two fabric tones.
static func tint(svg,a):
	for k in ["hair","skin","coat","top","pants","shoe"]:
		var token='fill="#'+k.to_upper()+'"'
		if not svg.contains(token): continue
		var c=Color(W.SKIN[a.skin] if k=="skin" else W.color(a,k))
		var def=gradient(k,c.lightened(.16).to_html(false),c.darkened(.035 if k=="skin" else .11).to_html(false))
		svg=def+svg.replace(token,'fill="url(#'+k+')"')
	return svg.replace("HAIR",W.color(a,"hair")).replace("GLOW",Color(W.color(a,"hair")).lightened(.25).to_html(false)).replace("EYE",W.color(a,"eye")).replace("SHIRT",W.color(a,"top"))

static func expressions(a):
	return {face=raster(tint(features(a,false),a),BOXES.face,1.45),blink=raster(tint(features(a,true),a),BOXES.face,1.45)}

static func parts(a):
	var sleeve="COAT" if a.coat else "TOP"
	var short_sleeves=not a.coat and a.top in [0,1,6,7,9,11,12,14]
	var arm=oval(245,274,15,20,"SKIN")
	if short_sleeves:
		arm+=path("M218 214L238 207L256 265L232 271Z","SKIN")
		arm+=path("M210 182Q236 184 241 204L248 218L217 231L207 216Z",sleeve)
	else:
		arm+=path("M210 182Q236 184 241 204L259 254L226 266L207 216Z",sleeve)
	arm+=path("M220 222L242 213" if short_sleeves else "M230 252L252 244","none",W.color(a,"coat" if a.coat else "top",1),6)
	var p={bg=background(a.bg),rear=hair(a,true),pack="",legs=legs(a),body=top(a)+coat(a),arm=arm,hand=path("M86 182Q65 187 57 207L40 257Q36 277 60 281L84 260Z",sleeve)+FLASK,head=HEAD+hair(a,false),face=features(a,false)}
	for i in a.extra:
		var layer={"wrist":"arm","back":"pack","hat":"head","clip":"head","ears":"head"}.get(W.SLOTS[i],"body")
		p[layer]+=accessory(a,i)
	for key in p: p[key]=tint(p[key],a)
	return p

static var cache={}
static func raster(svg,box,res):
	var key=str(box,res,svg)
	if cache.has(key): return cache[key]
	var xml='<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%d %d %d %d">'%[box.size.x,box.size.y,box.position.x,box.position.y,box.size.x,box.size.y]+FRAME+svg+'</g></svg>'
	var img=Image.new()
	if img.load_svg_from_string(xml,res)!=OK:
		push_error("Invalid portrait SVG")
		return null
	if cache.size()>=96: cache.erase(cache.keys()[0])
	cache[key]=ImageTexture.create_from_image(img)
	return cache[key]

const BOXES={bg=Rect2(0,-20,300,440),rear=Rect2(0,-20,300,300),pack=Rect2(30,160,240,130),legs=Rect2(60,250,180,170),body=Rect2(55,140,190,200),arm=Rect2(195,170,80,140),hand=Rect2(10,160,100,135),head=Rect2(25,-25,250,205),face=Rect2(45,70,210,100)}
static func layers(a):
	var p=parts(a)
	var result={}
	for k in p:
		if p[k]!="": result[k]=raster(p[k],BOXES[k],1.45)
	result.blink=raster(tint(features(a,true),a),BOXES.face,1.45)
	return result

static var thumbs={}
static func thumbnail(k,i,style=null):
	var key=k+str(i) if style==null else str(style)
	if thumbs.has(key): return thumbs[key]
	var a=W.legacy([])
	if style!=null: a=style
	elif k=="extra": a.extra=[i]
	else: a[k]=i
	if k=="top":
		a.coat=0
		a.colors.top=W.PALETTE[[10,11,6,2,22,3,11,13,4,20,16,2,3,22,10][i]]
	if k=="coat":
		a.colors.coat=["ffffff","f9fcff","98ebd3","5780b4","b85665","413a71","304765","bf8245","5a856c","494265","d3a078","483f50","7254ae","e98156","327c8e","abd9ff"][i]
		a.colors.coat1=Color(a.colors.coat).lightened(.28).to_html(false)
		a.colors.coat2="7568b3" if i==1 else "ffdc9a" if i in [4,7,9,10,12] else "adebf1"
		a.colors.top="fff1da" if i>1 else "ee557d"
	if k=="pants": a.colors.pants=W.PALETTE[[11,18,3,13,23,2,22,16,4,11,3,13][i]]
	if k=="shoe": a.colors.shoe=W.PALETTE[[11,4,3,22,13,10,16,2,4,15][i]]
	if k=="glass" and i==2: a.colors.glass="cb8111"
	var p=parts(a)
	var box=Rect2(20,-22,260,260)
	var svg=p.rear+p.head+p.face
	if k in ["brow","eye","face","glass"]: box=Rect2(60,20,180,180)
	if k in ["pants","shoe"]:
		svg=p.legs
		box=Rect2(65,246 if k=="pants" else 295,170,170)
	elif k in ["top","coat"]:
		var sleeve=path("M208 182Q234 184 241 204L258 253L225 264L211 216Z","COAT" if a.coat else "TOP")
		sleeve+=path("M230 252L251 244","none",W.color(a,"coat" if a.coat else "top",1),6)
		svg=p.body+tint(sleeve+group(sleeve,"translate(300 0) scale(-1 1)"),a)
		box=Rect2(35,118,230,230)
	elif k=="extra":
		svg=accessory(a,i)
		var r={"wrist":[243,258,65],"hat":[150,35,250],"ears":[150,89,226],"neck":[150,206,120],"clip":[144,52,177],"belt":[150,280,166],"pin":[195,226,85],"back":[150,225,240]}[W.SLOTS[i]]
		box=Rect2(r[0]-r[2]*.5,r[1]-r[2]*.5,r[2],r[2])
	elif k=="bg": svg=p.bg; box=Rect2(-40,-5,380,380)
	elif style!=null:
		svg="".join(p.values())
		box=Rect2(-74,-24,448,448)
	if thumbs.size()>=240: thumbs.erase(thumbs.keys()[0])
	thumbs[key]=raster(svg,box,120.0/box.size.x)
	return thumbs[key]
