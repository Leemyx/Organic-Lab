extends RefCounted
# Layered vector portrait. Build only when a customization changes.
static var cached:Texture2D
static var previous=[]
static func texture(look):
	if previous==look and cached: return cached
	previous=look.duplicate()
	var boy=look.size()>6 and look[6]==1
	var hair=["382942","913b32","7957ad","172c48","995534"][look[0]]
	var coat=["f9fcff","98ebd3","cfbcff","abd9ff","ffbba9"][look[1]]
	var shirt=["ee557d","3081cb","ffb836","0f9088"][look[2]]
	var skin=["ffca9d","c68058","8f503c","f7b49a"][look[5] if look.size()>5 else 0]
	var svg="""<svg xmlns="http://www.w3.org/2000/svg" width="300" height="310" viewBox="0 0 300 310">
	<defs>
	<linearGradient id="coat" x2=".8" y2="1"><stop stop-color="white"/><stop offset=".34" stop-color="#COAT"/><stop offset="1" stop-color="#COAT"/></linearGradient>
	<linearGradient id="head" x2=".3" y2="1"><stop stop-color="#SKIN"/><stop offset="1" stop-color="#SKIN"/></linearGradient>
	<linearGradient id="sky" x2=".6" y2="1"><stop stop-color="#beece8"/><stop offset="1" stop-color="#bfb4f6"/></linearGradient>
	</defs>
	<circle cx="150" cy="151" r="136" fill="url(#sky)"/>
	<g fill="none" stroke="#fff" stroke-opacity=".68" stroke-width="3">
	<path d="M22 125l26-15 25 15v30l-25 15-26-15zM225 65l24-14 23 14v27l-23 14-24-14z"/>
	<path d="M73 125l19-11m157-63V32M48 170v28"/></g>
	<g fill="#fff"><circle cx="48" cy="110" r="6"/><circle cx="48" cy="198" r="5"/><circle cx="249" cy="32" r="6"/><path d="M47 55l3 10 10 3-10 3-3 10-3-10-10-3 10-3zM263 130l4 13 12 4-12 3-4 13-4-13-12-3 12-4z"/></g>
	<ellipse cx="152" cy="293" rx="102" ry="9" fill="#594381" opacity=".13"/>
	<g stroke="#352e4d" stroke-width="3.5" stroke-linejoin="round" stroke-linecap="round">
	"""
	if not boy: svg+="""<path fill="#HAIR" d="M76 105Q58 24 140 20Q221 4 226 83L219 147Q223 163 232 170Q216 188 182 183L103 180Q74 188 62 166Q78 155 76 105Z"/>
	"""
	if not boy and look[0] in [1,2]:
		svg+="""<path fill="#HAIR" d="M77 75C33 70 30 14 74 10C105 3 127 26 116 52Z"/>
		<path fill="none" stroke="#fff" opacity=".23" stroke-width="7" d="M55 42Q56 23 78 22"/>
		<path fill="none" stroke="#SHIRT" stroke-width="9" d="M69 65Q79 43 105 40"/>"""
	svg+="""<path fill="url(#coat)" d="M118 172L81 183Q65 189 57 208L39 257Q33 280 59 282L77 267L73 290Q151 303 226 290L221 265Q261 290 258 255L242 207Q237 188 218 183L182 172Z"/>
	<path fill="#5365a0" opacity=".19" stroke="none" d="M84 214L97 290L75 288ZM210 210L224 289L195 293Z"/>
	<path fill="#SHIRT" d="M114 174L150 247L185 172Z"/>
	<path fill="#SKIN" d="M129 147V174Q148 194 171 174V147Z"/>
	<path fill="#6b3149" opacity=".25" stroke="none" d="M130 149V167Q150 181 170 164V149Z"/>
	<path fill="#COAT" d="M126 166L103 174L95 201L116 202L105 214L150 256ZM174 166L197 174L205 201L184 202L195 214L150 256Z"/>
	<path fill="none" stroke-width="2.5" d="M150 256V295M86 214L78 268M211 213L219 264"/>
	<path fill="none" stroke="#fff" stroke-width="3" d="M108 180L102 196L119 197M192 180L198 196L181 197"/>
	<circle fill="#8274bd" cx="158" cy="264" r="3"/><circle fill="#8274bd" cx="158" cy="282" r="3"/>
	<path stroke="#f56476" stroke-width="5" d="M183 246V222"/>
	<path stroke="#3573b1" stroke-width="5" d="M193 246V215"/>
	<path fill="url(#coat)" stroke-width="2.5" d="M173 232H205V260L189 267L173 260Z"/>
	<path fill="none" stroke-width="2" d="M174 239H204"/>
	<path fill="#SKIN" d="M87 99C56 78 58 135 91 133M213 99C245 78 240 135 209 133"/>
	<path fill="url(#head)" d="M82 92Q87 36 152 39Q220 40 217 101L213 123C207 152 175 169 150 169C116 169 85 147 84 119Z"/>
	<path fill="#ad475b" opacity=".16" stroke="none" d="M89 81Q154 92 184 64L215 98V71L177 42L109 52Z"/>"""
	if boy:
		svg+="""<path fill="#HAIR" d="M83 113L72 85Q63 59 84 44L68 41Q80 25 114 25L104 11L137 18Q159 2 193 10L183 19Q232 22 228 67L217 110L209 78L194 69L180 46Q159 73 122 76L135 60Q113 74 91 74Z"/>
		<path fill="none" stroke="#fff" opacity=".2" stroke-width="7" d="M95 48L120 39M135 37Q162 23 184 30"/>
		<path fill="#SHIRT" d="M124 181L149 190L176 181L170 204L150 195L130 204Z"/><circle fill="#fff" cx="150" cy="192" r="5"/>"""
	elif look[0] in [0,3]:
		svg+="""<path fill="#HAIR" d="M82 111Q60 88 72 55L62 61Q64 39 90 30Q100 14 143 13L133 6Q181 4 199 26Q241 38 217 111L208 88Q192 84 182 53Q158 82 117 79L136 62Q120 73 93 79Z"/>
		<path fill="none" stroke="#fff" stroke-width="7" opacity=".15" d="M91 48Q113 28 159 30M108 54L121 49"/>"""
	else:
		svg+="""<path fill="#HAIR" d="M82 115Q53 48 103 28Q132 8 171 23Q225 14 226 86L215 116Q211 68 173 47Q157 71 109 81L118 70Q90 79 82 115Z"/>
		<path fill="none" stroke="#fff" stroke-width="7" opacity=".19" d="M92 55Q109 35 143 34M195 44L207 55"/>"""
	for x in [119,181]:
		svg+="""<g transform="translate(%d 108)">
		<ellipse fill="#f97579" stroke="none" cx="0" cy="23" rx="15" ry="6" opacity=".38"/>
		<path fill="none" stroke="#HAIR" stroke-width="4.5" d="M-12-19Q0-25 11-20"/>"""%x
		if look[4]==2: svg+='<path fill="none" d="M-10 3Q0-9 10 3"/>'
		else:
			svg+="""<ellipse fill="white" cx="0" cy="1" rx="11" ry="13" stroke-width="1.5"/>
			<ellipse fill="#352e4d" cx="0" cy="1" rx="7" ry="10" stroke="none"/>
			<circle fill="white" stroke="none" cx="2" cy="-4" r="3.5"/>"""
		svg+='</g>'
	svg+='<path stroke="#88423b" stroke-width="2" fill="none" d="M150 117L147 124L152 125"/>'
	if look[4]==1: svg+='<ellipse fill="#79374a" cx="150" cy="143" rx="6" ry="8"/>'
	else: svg+='<path fill="#a54559" d="M135 138Q149 144 165 138Q152 159 135 138Z"/><path stroke="#ff9099" stroke-width="2" d="M145 145H155"/>'
	if look[3]:
		var frame=["","372f54","cb8111","10647d"][look[3]]
		svg+='<g stroke="#'+frame+'" stroke-width="4" fill="#dcfbff" fill-opacity=".12"><path fill="none" d="M143 108Q150 102 157 108M94 104L79 99M206 104L221 99"/>'
		for x in [119,181]:
			svg+='<rect x="%d" y="87" width="48" height="43" rx="%d"/>'%[x-24,10 if look[3]==3 else 22]
			svg+='<path stroke="white" stroke-width="3" d="M%d 99l6-5"/>'%(x-15)
		svg+='</g>'
	svg+="""<path fill="#SKIN" d="M46 257Q43 231 53 226Q66 214 77 230L73 258Z"/>
	<path fill="#e2fafb" d="M52 175H74V209L100 251Q103 264 91 264H35Q23 264 26 251L52 209Z"/>
	<path fill="#2dcbb6" stroke="none" d="M43 228Q53 222 68 228Q77 232 83 228L97 253Q99 261 91 261H35Q26 261 29 253Z"/>
	<rect x="47" y="173" width="32" height="9" rx="4" fill="#a6deef"/>
	<path fill="none" stroke="#fff" stroke-width="4" d="M59 190V210L42 242"/>
	<path fill="#SKIN" d="M40 237C25 218 19 246 34 257L44 258Q51 253 43 248Q53 246 40 237Z"/>
	<path fill="none" d="M35 243L43 248"/>
	<circle fill="#fff" stroke="none" cx="71" cy="239" r="4"/>
	<circle fill="#fff" stroke="none" cx="79" cy="249" r="3"/>
	</g></svg>"""
	var img=Image.new()
	var result=img.load_svg_from_string(svg.replace("HAIR",hair).replace("COAT",coat).replace("SHIRT",shirt).replace("SKIN",skin),1.6)
	if result!=OK: push_error("Portretul nu a putut fi desenat.")
	cached=ImageTexture.create_from_image(img)
	return cached
