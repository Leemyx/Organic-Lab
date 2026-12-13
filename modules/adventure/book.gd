extends RefCounted
# Each chapter has a minimum grade, four formula/name/clue cards and reasoning tasks.
const TOPICS = ["Atomi și elemente", "Molecule și legături", "Oxizi, acizi, baze și săruri", "Metale și calcule", "Carbon și hidrocarburi", "Grupe funcționale", "Izomeri și polimeri"]
const GRADES = [7,7,8,9,10,11,12]
const CARDS = [
[
["Na","Sodiu · metal alcalin","Am 11 protoni. Atomul neutru are distribuția 2, 8, 1."],
["Mg","Magneziu · metal alcalino-pământos","Sunt în perioada 3, grupa 2. Cedez doi electroni în formarea ionului meu."],
["Cl","Clor · halogen","Am 17 electroni în atomul neutru și formez ionul clorură."],
["Ne","Neon · gaz nobil","Am două straturi ocupate și opt electroni pe ultimul. Sunt foarte puțin reactiv."]],
[
["O₂","Oxigen · substanță simplă","Susțin respirația aerobă. Molecula mea are o legătură dublă între atomi identici."],
["N₂","Azot · substanță simplă","Predomin în aer. Cei doi atomi sunt uniți printr-o legătură triplă."],
["H₂O","Apă · compus polar","Am doi atomi de hidrogen și unul de oxigen. Molecula mea este unghiulară."],
["CO₂","Dioxid de carbon · oxid","Sunt un gaz cu molecule liniare, fiecare cu două legături duble către oxigen."]],
[
["CaO","Oxid de calciu · oxid bazic","Reacționez cu apa formând hidroxid de calciu. Conțin doi ioni în unitatea de formulă."],
["H₂SO₄","Acid sulfuric · oxiacid","Pot ceda doi protoni. Anionul rezultat este sulfatul."],
["NaOH","Hidroxid de sodiu · bază","În apă mă disociez în ioni de sodiu și hidroxid."],
["NaCl","Clorură de sodiu · sare","Am o rețea ionică. Sunt componentul principal al sării de bucătărie."]],
[
["Fe","Fier · metal","Sunt atras de magnet la temperatura camerei și ruginesc în aer umed."],
["Cu","Cupru · metal","Am culoare roșiatică și conductivitate electrică mare. Z = 29."],
["Al","Aluminiu · metal","Sunt un metal ușor, protejat de o peliculă de oxid. Masa mea atomică relativă este aproximativ 27."],
["CaCO₃","Carbonat de calciu · sare","Sunt principalul constituent al calcarului. Cu acizii eliberez dioxid de carbon."]],
[
["CH₄","Metan · alcan","Am un singur carbon tetraedric și patru legături simple."],
["CH₂=CH₂","Etenă · alchenă","Am doi atomi de carbon și pot forma polietilenă prin adiție repetată."],
["HC≡CH","Etină · alchină","Am doi atomi de carbon uniți printr-o legătură triplă."],
["C₆H₆","Benzen · arenă","Am un inel aromatic cu șase atomi de carbon echivalenți și șase electroni π delocalizați."]],
[
["CH₃–OH","Metanol · alcool","Am o grupă hidroxil legată de singurul carbon."],
["CH₃–CHO","Etanal · aldehidă","Am doi atomi de carbon și grupa terminală –CHO."],
["CH₃–CO–CH₃","Propanonă · cetonă","Carbonul carbonilic este legat de două grupe metil."],
["CH₃–COOH","Acid etanoic · acid carboxilic","Am doi atomi de carbon. Grupa carboxil poate ceda un proton."]],
[
["H–COO–CH₃","Metanoat de metil · ester","Sunt izomer de funcțiune cu acidul etanoic. Conțin puntea –COO– între H și metil."],
["CH₃–O–CH₃","Dimetil eter · eter","Sunt izomer cu etanolul. Oxigenul unește două grupe metil."],
["[–CH₂–CH₂–]ₙ","Polietilenă · polimer","Unitatea mea de repetare provine din etenă prin deschiderea legăturii π."],
["[–CH₂–CHCl–]ₙ","Policlorură de vinil · polimer","Monomerul meu este cloroetena. Fiecare unitate de repetare conține un atom de clor."]]]
# Prompt, correct choice, distractors, guiding rule, worked answer
const TASKS = [
[
["Ce determină identitatea elementului?","Protonii","Neutronii","Masa probei","Starea fizică","Caută ce rămâne constant în izotopi.","Numărul atomic Z este numărul protonilor din nucleu."],
["Câți neutroni are ²³Na (Z = 11)?","12","11","23","34","A = protoni + neutroni.","23 − 11 = 12. Electronii nu intră în numărul de masă."],
["Câți electroni are Mg²⁺ (Z = 12)?","10","14","12","2","Sarcina pozitivă indică pierdere de electroni.","Atomul neutru are 12 electroni. Ionul a pierdut doi."]],
[
["Care este o proprietate fizică?","Densitatea","Combustibilitatea","Reactivitatea cu apa","Capacitatea de oxidare","Se măsoară fără schimbarea identității chimice.","Densitatea este raportul dintre masă și volum."],
["Ce legătură are H₂?","Covalentă nepolară","Ionică","Metalică","Covalentă polară","Compară electronegativitățile.","Doi atomi identici împart egal perechea comună."],
["Care este masa moleculară relativă a apei? H ≈ 1, O ≈ 16","18","17","34","16","Numără fiecare atom din H₂O.","Mᵣ = 2 × 1 + 16 = 18, fără unitate."]],
[
["Ce rezultă din neutralizarea completă a HCl cu NaOH?","NaCl + H₂O","Na + Cl₂","Na₂O + H₂","NaH + O₂","Combină H⁺ și OH⁻.","HCl + NaOH → NaCl + H₂O. Este o reacție de schimb."],
["Oxidul de aluminiu, pentru Al(III) și O(II)?","Al₂O₃","AlO","Al₃O₂","AlO₃","Valențele totale trebuie să coincidă.","2 × III = 3 × II. Raportul minim este 2 la 3."],
["Numărul de oxidare al sulfului în H₂SO₄?","+6","+4","−2","+2","Suma este zero. H are +1 și O are −2.","2 + x − 8 = 0, deci x = +6."]],
[
["Ce transformare este chimică?","Ruginirea fierului","Topirea fierului","Îndoirea cuprului","Laminarea aluminiului","Caută formarea de substanțe noi.","Ruginirea produce compuși ai fierului prin oxidare."],
["Ce masă au 2 mol Al? M ≈ 27 g/mol","54 g","27 g","13,5 g","81 g","m = n × M","2 mol × 27 g/mol = 54 g."],
["CaCO₃ → CaO + CO₂. Cât CO₂ rezultă din 50 g CaCO₃ pur la descompunere completă? M = 100 și 44 g/mol.","22 g","44 g","50 g","28 g","Raportul molar este 1 la 1.","50/100 = 0,5 mol. 0,5 × 44 = 22 g."]],
[
["Valența carbonului în metan?","IV","I","II","III","Numără legăturile simple.","Carbonul formează patru legături și poate forma lanțuri C–C."],
["Cum se numește CH₃–CH=CH₂?","Propenă","Propan","Propină","Etenă","Numără atomii de carbon și observă dubla.","Trei atomi dau prefixul prop-, iar dubla indică o alchenă."],
["Ce reacție transformă etena în etan cu H₂?","Adiție","Eliminare","Substituție","Esterificare","Compară legătura C–C înainte și după.","Hidrogenarea adaugă un H la fiecare carbon al dublei."]],
[
["Care grupă caracterizează acizii carboxilici?","–COOH","–CHO","–NH₂","–O–","Caută carbonilul și hidroxilul pe același carbon.","–C(=O)–OH este grupa carboxil."],
["Ce rezultă prin oxidarea blândă a propan-2-olului la compus carbonilic?","Propanonă","Propanal","Etanal","Propan","Carbonul cu OH este secundar.","Grupa >CH–OH devine >C=O fără ruperea lanțului."],
["Esterificarea acidului etanoic cu metanol produce apă și…","CH₃COOCH₃","HCOOCH₃","CH₃OCH₃","CH₃CHO","Păstrează fragmentul CH₃CO–.","Fragmentul –OCH₃ provine din alcool. Rezultă etanoat de metil."]],
[
["Ce au în comun izomerii de constituție?","Formula moleculară","Conectivitatea","Denumirea","Punctul de fierbere obligatoriu identic","Compară etanolul cu dimetil eterul.","Ambii au formula C₂H₆O, dar atomii se leagă diferit."],
["Monomerul pentru [–CH₂–CH(CH₃)–]ₙ?","CH₂=CH–CH₃","CH₂=CH₂","CH₃–CH₂–CH₃","HC≡CH","Refă dubla din catena principală.","Grupa metil rămâne laterală. Monomerul este propena."],
["Masa molară aproximativă a 100 de unități de etenă într-un lanț, ignorând capetele? C ≈ 12, H ≈ 1","2800 g/mol","1400 g/mol","3000 g/mol","280 g/mol","La poliadiție nu se pierde apă.","100 × (2 × 12 + 4) = 2800 g/mol."]]]
