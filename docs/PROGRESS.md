# Progres — Organic Lab

## Export pentru Safari — 2026-11-22

- Presetul **Web (Safari)** exportă proiectul pe un singur fir de execuție cu manifest de aplicație web, memorie cache offline și tastatură virtuală. Arhiva `builds/organic-lab-safari.zip` conține fișierele pentru găzduire HTTPS.
- Fontul de rezervă DejaVu Sans afișează indicii formulelor și săgețile din interfață în browser.
- În Chromium la 390×844 au fost verificate pornirea, deschiderea atlasului prin atingere și redeschiderea offline după încărcarea fișierelor în cache. Cele 11 suite Godot au trecut pe Windows. Verificarea în Safari pe un iPhone fizic rămâne deschisă.

## Atlas molecular și versiunea 1.2 — 2026-11-22

- Atlasul are șapte fișe cu diagrame interactive și filtre după clasă sau formula C₄H₈. O moleculă se poate deschide în atelier, iar revenirea păstrează fișa și legătura selectată.
- Recapitularea fără cronometru oferă un indiciu după o greșeală, permite reîncercarea și numără întrebările recuperate separat de punctajul rundei.
- Două scene noi ilustrează geometria unghiulară a apei și geometria piramidală trigonală a amoniacului. Selectorul are nouă scene, plus selecția după temă.
- Cele 11 suite Godot au trecut pe Windows. Testul de interacțiune acoperă filtrarea atlasului, selectarea legăturii duble, intrarea în atelier și revenirea. A fost exportat APK-ul ARM64 `builds/organic-lab-atlas.apk`.

## Dosarul C₄H₈ și versiunea 1.1 — 2026-11-22

- Dosarul leagă patru misiuni de construcție, simulatorul de hidrogenare și verificarea ipotezelor. Bonusul compară datele de hidrogenare și configurațiile cis/trans. **Mod prezentare** dezvăluie explicațiile pas cu pas.
- Atelierul verifică structura, salvează planșele și afișează comanda de verificare lângă ele. Caietul păstrează local observațiile și etapa curentă. Runda contra timp oferă recapitulare fără cronometru.
- Introducerea cu metan tetraedric și scenele din meniu respectă mișcarea redusă. Selectorul oferă 11 teme și șapte animații, plus asocierea automată cu tema.
- Toate cele 11 suite Godot au trecut pe Windows. Au fost inspectate capturi la 360×640 cu text mărit. APK-ul ARM64 din `builds/organic-lab-dosar.apk` are semnătura de debug compatibilă cu versiunea anterioară și alinierea la 16 KB verificate. Testarea pe telefoane fizice rămâne deschisă. Presetul iOS pregătește proiectul pentru Xcode, pe Mac.

## Scenă deschisă în meniul principal — 2026-11-21

- Ilustrațiile plutesc direct pe fundal, într-o zonă adaptată lățimii meniului. Orbitele atomului se înclină în spațiu, electronii au adâncime, molecula se rotește în perspectivă, iar sticlăria se leagănă ușor.
- Cele zece suite Godot au trecut pe Windows. Am verificat încadrarea cu text mărit la 360×640. APK de test ARM64: `builds/organic-lab-scena.apk`.

## Animații configurabile în meniul principal — 2026-11-21

- Meniul poate afișa un atom cu electroni în mișcare, vechea moleculă de etenă adaptată la noul design sau sticlăria plutitoare cu bule. Atomul orbitant este alegerea implicită.
- **Setări → Aspect → Animație în meniu** oferă o previzualizare și salvează selecția separat de temă. Efectele respectă opțiunea de mișcare redusă, iar elementele ascunse nu se redesenează continuu.
- Cele zece suite Godot pe Windows acoperă și salvarea selecției, compatibilitatea cu preferințele vechi și încadrarea selectorului cu text mărit. APK de test ARM64: `builds/organic-lab-animatii.apk`.

## Redesign vizual — 2026-11-21

- Meniul anterior era dominat de o singură moleculă, iar butoanele diferențiau puțin activitățile. Noul meniu folosește sticlărie de laborator, carduri ilustrate pentru cele cinci intrări de joc și un card care afișează nivelul și XP-ul.
- **Science Lab**, **Neon Chemistry**, **Dark Mode** și **Light Academic** au fundaluri, carduri și accente proprii. Science Lab este tema implicită pentru instalări noi. Ametist, Ocean și Chihlimbar rămân în selector, iar preferințele și progresul existente se încarcă.
- Mișcarea din meniu are maximum 24 de redesenări pe secundă și se oprește pe ecranele modulelor. Butoanele au feedback vizual la apăsare și animații scurte. Opțiunea de mișcare redusă oprește efectele, iar pe Android conținutul folosește întreaga lățime disponibilă.
- **Zece suite Godot trecute pe Windows.** Cele patru teme au fost inspectate la 480×900 și la 360×640 cu text mărit. În emulatorul Android 16 au trecut selecția și salvarea temei, intrarea în laborator, sistemul Înapoi și păstrarea celor trei stele existente după actualizare. APK-ul ARM64 din `builds/organic-lab-redesign.apk` are semnătura și alinierea la 16 KB verificate. Testarea pe telefon fizic rămâne de făcut.

<details>
<summary>Promptul ilustrației de laborator</summary>

[lab-hero.webp](../assets/lab-hero.webp) a fost generată cu instrumentul ImageGen integrat, apoi redimensionată la 512 px lățime și comprimată în WebP cu transparență.

> Use case: stylized-concept. Asset type: transparent right-hand hero illustration for Organic Lab, a polished mobile chemistry learning game. A tightly grouped arrangement of a large glass Erlenmeyer flask with a small amount of rich aqua liquid in front, a tall slender cylinder behind it, two compact test tubes in a low brushed metal rack, and a small ball-and-stick molecular model nestled in front. Distinct convincing clear glass, cool silver edges and some subtle mint, cyan and indigo refraction. Premium realistic 3D product visualization with smooth studio lighting and strong compact silhouette that reads at 190 pixels wide. Keep the few tall objects upright, in an original professional arrangement, close framing with a little padding, all objects fully visible. Pure transparent background, no backdrop, no furniture, no floor plane, no person, no typography, no labels, no letters, no numbers, no watermark. The cutout will be placed on both dark navy and pale academic app themes; ensure attractive contrast when composited onto either.

</details>

## Etapa 10 — optimizare și export Android — 2026-11-21

- Orbitele ilustrației se recalculează la redimensionare. Ilustrația și planșa reutilizează geometria sferelor. APK-ul de test include doar ARM64, iar AAB-ul include ARM64 și x86_64.
- **APK și AAB generate local.** Semnătura de debug și alinierea la 16 KB au trecut verificarea APK-ului. `bundletool` a validat AAB-ul și a confirmat ținta API 36 și alinierea la 16 KB.
- **Zece suite Godot trecute pe Windows.** În emulatorul Android 16 la 720×1280 au fost verificate pornirea APK-ului derivat din AAB, derularea, rezolvarea cazului, apăsarea butonului Android Înapoi, reluarea din fundal și steaua păstrată după repornire și actualizare. Emulatorul a folosit grafica gazdei după ce SwiftShader a respins shaderele Compatibility.
- Butonul Înapoi din AAB folosește callbackul Android 16 instalat de `scripts/prepare_android.ps1`. [Corecția upstream Godot](https://github.com/godotengine/godot/pull/117653)
- Testarea pe telefon fizic și semnarea pentru publicare rămân de făcut. ADB a detectat doar emulatorul.

## Etapa 9 — finisare vizuală și sonoră — 2026-11-21

- Jocul are trei sunete originale pentru navigare, răspuns corect și încercare nereușită. Comutatorul **Sunete de joc** se salvează cu preferințele. [Licența sunetelor CC0](../assets/audio/LICENSE.md)
- Câștigarea de XP afișează o notificare scurtă, cu nivelul nou când este cazul. Opțiunea **Animații reduse** afișează notificarea direct, la fel ca rezultatele simulării.
- **Zece suite Godot trecute pe Windows.** Verificate încărcarea clipurilor, sunetul declanșat prin clic, persistența setării, animația notificării și textul mărit. Au fost inspectate ecranul Progres în rusă și notificarea din laborator în română.

## Etapa 8 — progres și salvare locală — 2026-11-21

- **Progres** afișează XP, nivelul, stelele din toate modulele și patru realizări. O stea nouă aduce 25 XP, iar un nivel necesită 75 XP. La rundele cronometrate contează cel mai bun prag atins, la 20, 40 sau 60 de puncte.
- Salvarea se face după îmbunătățirea rezultatului, într-un fișier separat de preferințe. Misiunile de construcție rezolvate sunt marcate și după redeschidere. O eroare de citire sau scriere este vizibilă în ecranul Progres.
- **Nouă suite Godot trecute pe Windows.** Testul nou câștigă stele prin toate cele patru module, verifică repetarea fără XP suplimentar, reluarea unei scrieri eșuate și reîncărcarea progresului într-o instanță nouă.

## Etapa 7 — provocări contra timp — 2026-11-21

- **Provocări contra timp** deschide din meniu o rundă de șase întrebări. Două cer formula, două denumirea și două clasa hidrocarburii. Moleculele verificate din constructor și variantele de răspuns se amestecă la fiecare rundă.
- Jucătorul are 45 de secunde pentru răspunsuri și primește 10 puncte pentru fiecare răspuns corect, până la 60. Feedbackul arată denumirea, formula și clasa corecte. Cronometrul se oprește la feedback, în meniu și la suspendarea aplicației. La final se afișează punctajul și se poate începe o rundă nouă.
- **Opt suite Godot trecute pe Windows.** Verificate expirarea la limită, prevenirea punctării duble, pauza și reluarea, plus o rundă completă prin clicuri în OpenGL la 360×640. Au fost inspectate capturi în română la 480×900 și în rusă și engleză la 360×640 cu text mărit. Testarea pe Android fizic și exportul APK rămân planificate pentru etapa 10.
- Urmează etapa 8, XP, niveluri, stele, realizări și salvare locală.

## Etapa 6 — prima misiune de detectiv — 2026-11-21

- **Detectiv în chimie** deschide din meniu cazul „Proba necunoscută”. Jucătorul dezvăluie pe rând două indicii despre scheletul de carbon și compară formulele structurale condensate ale butanului și 2-metilpropanului.
- Verificarea devine disponibilă după primul indiciu și alegerea unei structuri. Mesajul pentru răspunsul greșit explică lungimea lanțului din butan, iar soluția explică izomeria de catenă. Cazul se poate relua și își păstrează starea când jucătorul revine din meniu în aceeași sesiune.
- Misiunea folosește cele trei limbi și teme, textul mărit și navigarea standard a aplicației. Sursele despre cei doi izomeri sunt în [CHEMISTRY.md](CHEMISTRY.md).
- **Șapte suite Godot trecute pe Windows**, inclusiv cazul complet prin clicuri într-o fereastră OpenGL la 360×640. Au fost verificate resetarea, păstrarea stării și schimbarea limbii. Capturile au fost inspectate în română la 480×900 și în engleză și rusă la 360×640 cu text mărit. Testarea pe Android fizic și exportul APK rămân planificate pentru etapa 10.
- Urmează etapa 7, provocările contra timp.

## Etapa 5 — prima simulare de laborator — 2026-11-20

- **Laborator interactiv** deschide din meniu arderea completă a metanului. Jucătorul reglează coeficienții pentru CH₄, O₂, CO₂ și H₂O, compară bilanțul atomilor C, H și O și primește feedback pentru o ecuație neechilibrată sau pentru coeficienți care se pot reduce.
- Raportul minim 1:2:1:2 pornește o diagramă care urmărește aceiași nouă atomi. Jucătorul poate alterna între reactanți și produși. Resetarea reia exercițiul, iar navigarea păstrează reglajele în sesiune.
- Interfața folosește cele trei limbi și teme existente, textul mărit și opțiunea de mișcare redusă. Modelul chimic și sursele sunt în [CHEMISTRY.md](CHEMISTRY.md).
- **Șase suite Godot trecute pe Windows.** Verificate bilanțul și legăturile, feedbackul, resetarea, animația și clicurile prin fereastra OpenGL la 360×640. Capturile la 480×900 în română și la 360×640 cu text mărit în rusă au fost inspectate. Testarea pe un telefon Android și exportul APK rămân planificate.
- Urmează etapa 6, prima misiune de detectiv.

## Teme, localizare și misiuni suplimentare — 2026-11-20

- Ametist, Ocean și Chihlimbar schimbă fundalul, accentele, panourile, ilustrația și planșa. Româna, engleza și rusa sunt disponibile în meniu, setări, atelier și misiuni, cu instrucțiuni, indicii și mesaje traduse. Alegerea temei și a limbii se salvează local.
- Molecula din meniu plutește, atomii apar cu o mișcare scurtă și rezultatul misiunii apare gradual. Opțiunea de mișcare redusă oprește efectele.
- Etanul, propanul și propena se adaugă celor trei misiuni existente. Toate au schelet, obiectiv, indiciu, planșă proprie și validare.
- Cinci suite Godot trecute pe Windows. Verificate comutarea și păstrarea limbii/temei, păstrarea planșei, mișcarea redusă și rezolvarea celor trei misiuni noi. Randările Setărilor în engleză și propenei în rusă la 360×640 au fost inspectate vizual.

## Atelier liber și misiuni separate — 2026-11-20

- Meniul separă accesul la atelier de accesul la misiuni. Constructorul are comenzi de panoramare, zoom cu centru sub cursor, revenire la compoziție și paletă cu cinci elemente. Planșa acceptă construcții dincolo de zona inițială, până la 120 de atomi.
- Metan, etenă și etină pornesc de la schelete diferite. Fiecare are obiectiv vizibil, număr de atomi, indicator pentru ordinul legăturii C–C și o planșă care își păstrează istoricul și poziția în timpul sesiunii.
- Formula este calculată din toate elementele. Validarea folosește valențele modelului neutru, iar misiunile rămân limitate la hidrocarburile lor țintă.
- Cinci suite Godot verificate pe Windows, inclusiv zoom ancorat la cursor, panning fără editare, construcție în afara planșei inițiale, valențe pentru O/N/Cl și completarea etenei pornind de la scheletul ei. Randări la 480×900 și 360×640 cu text mărit. Android fizic și APK rămân de verificat.

## Rafinare vizuală și constructor — 2026-11-20

- Meniul are o ilustrație originală a etenei, o intrare vizibilă către constructor și o listă compactă pentru modulele în dezvoltare.
- Constructorul pune planșa înaintea comenzilor și evidențiază atomul selectat, ordinul legăturilor și valența consumată. Indiciile se deschid la cerere.
- În modurile C/H, selectarea unui atom permite adăugarea unor vecini cu legătură simplă. Adăugarea este atomică și este refuzată dacă ar depăși valența. Tragerea funcționează și din modurile C/H.
- Ordinul se poate modifica atingând mijlocul unei legături. Refacerea completează anularea, iar o modificare nouă înlocuiește istoricul de refacere.
- Toate cele cinci suite Godot au trecut. Testul cu fereastră verifică fluxul prin viewport, inclusiv atașarea unui vecin, atingerea simulată, refuzul la valență completă și anularea sau refacerea. Interfața a fost verificată vizual la 480×900 și la 360×640 cu text mărit.
- Android fizic și APK încă neverificate. Următoarea etapă planificată este prima simulare interactivă de laborator.

## Etapa 4 — 2026-11-20 — starea curentă

**Status: etapele 1–4 funcționale și testate pe desktop.** Etapa 3 a fost salvată în commit `3854fcc`.

- Verificare structurală: planșă goală, prezența carbonului, conectivitate, valențe complete, aciclicitate și clasificarea domeniului suportat. Formula este calculată din atomii expliciți.
- Trei provocări: metan, etenă, etină, cu indicii, feedback și marcaje de reușită unice în sesiunea curentă. Nu sunt XP sau progres persistent.
- Ciclurile și structurile cu mai multe legături multiple sunt explicate ca nesuportate. Nu se clasifică doar pe baza formulei.
- Teste: cinci suite (smoke, settings, builder, validator, input). Verifică modelul, UI, redimensionarea, persistența setărilor, regresiile chimice și input-ul prin viewport.
- Testul de atingere simulată a eșuat în headless, apoi a trecut în fereastră OpenGL reală; runnerul îl rulează acum cu fereastră. Include apăsare, legare, tragere și o atingere care creează exact un atom.
- Capturi OpenGL inspectate la 480×900 (rezultat provocare) și 360×640 (text mărit). Scurtate etichetele toolbarului și ajustate marginile butoanelor după ce inspecția a găsit cuvinte rupte pe ecran mic.
- `tests/run_tests.ps1` cere PASS și absența erorilor pentru fiecare suită; nu se bazează numai pe codul de ieșire Godot.
- Verificarea finală: **ALL TESTS PASSED** (toate cele cinci suite); importul editorului și pornirea scenei principale timp de 60 de cadre au terminat fără erori. `git diff --check` fără probleme.
- README, ROADMAP, DECISIONS și CHEMISTRY actualizate.

### Limite actuale

- Android fizic, gesturi reale de derulare, safe area, performanță și APK/AAB încă neverificate.
- Planșa și cele trei reușite sunt în memorie până la închiderea aplicației. Doar preferințele de accesibilitate persistă pe disc.
- Grafică 2D schematică; maximum 24 atomi, 50 anulări, C/H neutru. Nu există 3D, izomerie ghidată, reacții sau audio încă.
- Laboratorul, detectivul și modul contra timp sunt încă prezentări. Git este local, fără remote și fără publicare.

### Următorul pas

Etapa 5: o singură simulare de laborator cu model chimic verificat, interacțiune și explicații în română. Înaintea distribuirii pe Android, se verifică input-ul și pe dispozitiv real. Această sesiune se oprește după commit-ul etapei 4, la un punct stabil.

## Etapa 3 — 2026-11-20

**Status: constructor interactiv funcțional pe desktop.** Etapa 2 a fost salvată în commit `e4f4db7`.

- Model de graf separat de UI: atomi C/H, legături de ordin 1–3, fără auto-legături sau duplicate, refuzul depășirii valenței.
- Planșă 2D: plasare prin apăsare, mutare prin tragere, selectarea a doi atomi pentru legătură, ștergere de atom/legătură, anulare pentru ultimele 50 acțiuni și golire reversibilă.
- Coordonate normalizate, limită 24 atomi, prevenirea suprapunerii la plasare/mutare. Planșa se păstrează în memorie la navigare, nu după închiderea aplicației.
- Catalogul deschide acum constructorul real; celelalte module rămân marcate în dezvoltare.
- `builder_test.gd` PASS: valențe, ordine, ștergere, undo, evenimente pointer de plasare/legare/tragere, păstrare la navigare și patru rezoluții cu text mărit. `settings_test.gd` PASS după integrare. Randare OpenGL a unei structuri de metan inspectată vizual.
- Surse și limite științifice în CHEMISTRY.md. Nu există încă verificare de moleculă completă sau recompense.
- Limitare: evenimentele pointer sunt injectate în control în test; atingerea/derularea Android reală rămâne de verificat. Desenul este 2D, fără geometrie moleculară fizică.

**Următorul pas autorizat:** etapa 4, validare structurală și primele provocări scurte. Oprire după un punct stabil, fără a presupune acces la limita zilnică.

## Etapa 2 — 2026-11-20

**Status: implementată și verificată pe desktop.** Utilizatorul a autorizat continuarea pe etape independente în aceeași sesiune, inclusiv etapa 3 când etapa 2 este stabilă. Regula veche de oprire după o singură etapă este înlocuită de această instrucțiune.

- Etapa 1 reverificată: testul de pornire/navigare a trecut.
- Adăugate ecran de setări, text mărit, animații reduse, salvare în `user://preferences.cfg`, mesaje pentru erori de citire/scriere.
- Tranziții de opacitate 180 ms, întrerupere corectă la navigare rapidă, focus restaurat la revenire, Escape/Înapoi pentru setări.
- Margini adaptate ariei sigure pe Android/iOS; necesită confirmare pe dispozitiv real.
- Teste: `smoke_test.gd` PASS; `settings_test.gd` PASS pentru salvare/reîncărcare, valori de tip invalid, toggles, text mărit, revenire, navigare rapidă și patru rezoluții. Captură OpenGL a meniului inspectată vizual.
- Git disponibil în această sesiune; repository inițializat folosind identitatea Git deja configurată. Se salvează etapa într-un commit local, fără publicare.
- Preferințele sunt separate de viitoarea salvare a progresului. Nu există setări audio fictive; sunetele rămân pentru etapa 9.

**Următorul pas:** etapa 3, editor de atomi și legături cu interacțiune reală și reguli limitate explicit la C/H neutru. Testare Android fizică încă neefectuată.

## Sesiunea 1 — 2026-11-20

**Status: Funcțional pentru scopul sesiunii 1.** Sesiunea 2 nu a început.

### Punct de plecare

Dosarul proiectului era gol. Nu existau documente de progres, proiect Godot sau repository `.git`. Godot și Git nu erau disponibile în PATH. Pentru verificare s-a descărcat distribuția oficială Godot 4.5 stable Windows în `.tools/godot/`.

### Implementat și funcțional

- Proiect Godot 4.5/GDScript, scenă principală, renderer Compatibility, orientare Android portret.
- Meniu în română, paletă albastru închis/cyan/violet, carduri, feedback hover/apăsare/focus, butoane dimensionate pentru atingere.
- Patru prezentări de module cu descrieri și marcaj „în dezvoltare”; revenire la meniu, Escape și gestionarea notificării Android Înapoi.
- Layout cu încadrarea textului, lățime limitată și derulare verticală pentru ecrane mici.
- Catalog separat, temă reutilizabilă, contract pentru modulele viitoare și pictogramă SVG originală.
- README, roadmap și decizii arhitecturale.

### Verificări efectuate

- Import/editor Godot 4.5 în mod headless: terminat fără erori la verificarea finală.
- Pornirea proiectului prin scena configurată, 60 de cadre în mod headless: fără erori.
- `tests/smoke_test.gd`: **PASS**. Verifică starea inițială, activarea celor patru butoane și a revenirii, titlurile și descrierile, notificarea Android Înapoi și lățimea conținutului la 360×640, 480×900, 800×1280 și 900×480, cu ajustarea viewportului logic.
- Randare reală OpenGL pe Windows și captură 480×900: inspectată vizual; text lizibil, carduri încadrate, partea inferioară accesibilă prin derulare. Captura locală: `.tools/menu-preview.png`.
- Corectată o eroare de API la stilul panourilor. Corectat testul de redimensionare pentru a modifica și dimensiunea logică a viewportului, nu doar fereastra.
- Mediul restrâns nu permitea directoarele Godot obișnuite; testele finale au folosit APPDATA local și modul portabil. Nu au mai apărut acele erori.

### Limitări și probleme cunoscute

- Modulele nu conțin gameplay. Nu există încă setări, tranziții animate, sunete, XP sau salvare.
- Nu s-au verificat atingeri fizice, gesturi de derulare, decupaje/safe area, reluarea aplicației sau performanța pe Android. Testarea automată a butoanelor emite semnale; nu înlocuiește testarea manuală pe telefon.
- Nu s-au generat APK/AAB și nu s-a validat SDK-ul Android. Instrucțiunile de export sunt în README; presetul complet va fi creat în etapa 10.
- Nu există formule sau reacții de verificat în această etapă. Conținutul științific se verifică înaintea implementării ulterioare.
- Nu s-a creat commit: repository-ul Git nu este configurat. Sursele și documentația sunt salvate în dosarul proiectului.

### Următorul pas recomandat

Numai la comanda explicită a utilizatorului: sesiunea 2, UI/UX și navigare, tranziții discrete și setări. Începeți prin citirea acestui fișier, ROADMAP.md și DECISIONS.md, apoi alegeți un scop mic și verificabil. Abordați safe area Android în această etapă.
