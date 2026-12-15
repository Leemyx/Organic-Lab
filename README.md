# Organic Lab

## Control pe telefon

Glisează vertical peste pagină, inclusiv peste butoane sau pe margini. Atinge scurt pentru a opri derularea rapidă. În editor poți derula pe spațiul liber și poți muta un atom trăgând direct de el. În Conexiuni trage spre coloana opusă sau atinge cele două cărți. Pentru piesele mobile de pe o pagină lungă, ține degetul pe piesă aproximativ un sfert de secundă înainte de a o trage vertical.

## Seria zilnică și colecția

În ambele domenii, două răspunsuri corecte din trei aprind flacăra. Seria este comună ambelor ramuri și crește o singură dată pe zi, după data locală. După ora 18:00, jocul deschis îți amintește dacă ai jucat ieri și încă nu ai câștigat ziua de azi. O zi ratată întrerupe seria, dar păstrezi recordul și trofeele. La 1, 10, 50, 100, 300, 500 și 1.000 de zile flacăra primește o culoare și o animație nouă.

În **Jurnal și trofee**, apasă pe oricare dintre cele 36 de trofee pentru a vedea obiectivul și progresul.

## Personaj și ținute

Deschide **Personaj** din oricare dintre cele două domenii. Alege una dintre cele 12 ținute sau combină piesele din galerie. Pe telefon, glisează orizontal pe categorii. Atinge din nou un accesoriu ca să îl scoți. Dacă două accesorii ocupă același loc, rămâne cel ales ultima dată.

Sub galerie poți alege o culoare, introduce un cod HEX sau marca o nuanță preferată. În **Salvate**, scrie un nume și apasă **+ Nouă**. Poți păstra până la 24 de ținute. Pentru a modifica una, selecteaz-o, schimbă piesele, apoi revino la **Salvate** și apasă **Actualizează**. Schimbarea ținutei păstrează trăsăturile, părul și fundalul.

Apasă **Salvează** ca să păstrezi toate modificările din editor, inclusiv ținutele și favoritele. **Anulează** revine la ultima salvare. Datele se păstrează în browser și sunt incluse în exportul progresului.

În **Setări → Aspect**, poți regla separat animațiile interfeței, personajului, fundalului și efectele de sărbătoare. Reglajele se aplică ambelor domenii. Opțiunile de accesibilitate și de economisire a resurselor au prioritate.

## Publicare pe GitHub Pages

La fiecare push pe `main`, [Publish Organic Lab](https://github.com/Leemyx/Organic-Lab/actions/workflows/pages.yml) testează jocul, generează exportul web cu Godot 4.5 și îl publică prin GitHub Actions. Un commit păstrat doar local nu declanșează publicarea. Nu este necesar un push separat pe `gh-pages`.

[Site-ul](https://leemyx.github.io/Organic-Lab/) și [joc.html](https://leemyx.github.io/Organic-Lab/joc.html) folosesc același pachet. [Versiunea publicată](https://leemyx.github.io/Organic-Lab/version.txt) indică identificatorul commitului. Pentru relansare manuală, selectați **Actions → Publish Organic Lab → Run workflow → main**.

## Jocul

La pornire alegi **Chimie organică**, **Chimie anorganică** sau **Teste și pregătire școlară**. Poți schimba oricând domeniul și dificultatea. Jocul ține minte separat dificultatea fiecărui domeniu și ultima clasă selectată pentru școală.

| Dificultate | Exemplu la Fabrică | Exemplu la Anorganică |
| --- | --- | --- |
| Începător | Schelet de carbon și instrucțiuni | Substanțe uzuale, indicii la cerere |
| Intermediar | Unește atomii de carbon și completează formula | Mai multe clase de compuși și ioni |
| Avansat | Construiește de la zero după nume și formulă | Probleme combinate, indiciu după prima greșeală |

În meniul de organică, **Perechi ascunse** are zece runde (40 de perechi) pentru fiecare dificultate. Întoarceți câte o carte din fiecare coloană și potriviți cele patru perechi. **Fabrica de molecule** deschide misiunile de construcție, iar **Conexiuni chimice** te invită să unești cărți în două coloane. În **Repară moleculele**, corectezi structuri moleculare. Cartonașele afișează nivelurile încheiate și stelele câștigate. Perechile și misiunile acordă o stea pe rundă sau misiune, iar conexiunile și reparațiile au propriul punctaj.

În **Teste și pregătire școlară** alegi clasa, apoi unul dintre cele șase module ale clasei. Parcurgi două etape a câte cinci exerciții, apoi testul cu zece întrebări. După o greșeală, primești altă întrebare pe aceeași poziție. Finalizarea unei etape o deblochează pe următoarea. Punctajul arată câte răspunsuri au fost corecte din prima. Recordurile se păstrează local, inclusiv testele încheiate în versiunile anterioare. La reluarea unei etape primești alternativ cealaltă serie de întrebări.

Fiecare clasă are 120 de enunțuri, inclusiv variante de calcul. Rezultatele includ recordul și greșelile ultimei încercări, cu explicații. Provocarea zilnică folosește o selecție proprie de teme, cu trei întrebări pe zi și o rotație de 40 de zile pentru fiecare combinație de domeniu și dificultate.

| Ramură | Clasă | Exerciții |
| --- | --- | --- |
| Organică | X | Pregătire prin legături, geometrie și calcule |
| Organică | XI | Hidrocarburi, izomeri și derivați |
| Organică | XII | Biomolecule și polimeri |
| Anorganică | VII | Atom, substanțe, valență și amestecuri |
| Anorganică | VIII | Reacții, mol, clase de compuși și soluții |
| Anorganică | IX | Ioni, metale și nemetale |

Selecția urmează teme din curriculumul Republicii Moldova pentru [gimnaziu](https://mec.gov.md/sites/default/files/chimie_gimnaziu_ro.pdf) și [liceu](https://mec.gov.md/sites/default/files/chimie_liceu_ro.pdf). Este o selecție de consolidare. Studiul sistematic al organicii începe în XI. Resursele comune din meniul de organică permit aprofundarea independent de clasa de liceu selectată.

## Activități interactive · Chimie anorganică

Sub jurnal și provocarea zilei găsești șase jocuri. Fiecare are zece niveluri a câte șase provocări. În total sunt 360 de provocări pe dificultate. Formulele, regulile și valorile se aleg din date locale la începerea unui nivel.

| Joc | Cum se joacă |
| --- | --- |
| Clasificarea substanțelor | Trage fiecare carte la categoria potrivită sau atinge cartea și apoi categoria. |
| Lanțul reacțiilor | Completează locurile libere, corectează formulele cu × și urmărește ramurile. Săgețile arată transformări conceptuale. |
| Deducție chimică | Elimină variantele care contrazic un indiciu vizibil. Descoperă alte indicii pentru a restrânge lista. |
| Puzzle ionic | Adaugă și scoate ioni pentru a obține cel mai mic raport întreg cu sarcină totală zero. |
| Traseul chimic | Alege vecini pe orizontală sau verticală. Atinge o celulă vizitată pentru a reveni. |
| Balanța chimică | Potrivește greutățile. Jocul folosește mase atomice școlare rotunjite. Masele relative sunt adimensionale. Problemele de conservare indică mase în grame pentru sisteme închise. |

Rundele nu au cronometru. Nivelul următor se deschide după șase rezolvări. La cel mult o greșeală sau un indiciu în total primești trei stele, la 2–5 primești două, iar peste acest prag primești una. Indiciul se contabilizează o dată pe provocare. Recordurile și nivelurile începute se păstrează pe domeniu, activitate și dificultate în secțiunea `games` din progresul local. Pentru reluare, alege jocul și apasă **Continuă**.

Pragurile de XP pentru nivelurile 1, 5 și 10 folosesc cele șase poziții istorice ale activităților, comune tuturor claselor. Fiecare prag nou valorează 25 XP. Stelele vechi rămân în XP, fără a completa nivelurile noi. Jurnalul păstrează și notițele, rezultatele recente și colecția de elemente.

Implementarea este în `modules/adventure/`. Fișierul `chemistry.gd` conține regulile și generatoarele, `preview.gd` desenează ilustrațiile și balanța, iar `interactive.gd` gestionează interacțiunile și progresul. Testul `tests/inorganic_test.gd` verifică formulele, bilanțurile, traseele, deducțiile și salvările.

Datele din [PubChem Periodic Table](https://pubchem.ncbi.nlm.nih.gov/rest/pug/periodictable/CSV) sunt incluse în proiect pentru acces offline. Repere pentru alegerea temelor sunt [curriculumul de chimie](https://www.mec.gov.md/sites/default/files/curric_chimia_tipar.pdf) și [recomandările metodologice MEC](https://old.mec.gov.md/sites/default/files/_13_chimie_repere_metodologice_2020-2021_ro_final.pdf). Repartizarea în joc este orientativă.

## Starea actuală

Organic Lab include un atlas molecular, un atelier cu zece misiuni ghidate, 80 de puzzle-uri de reparat, o simulare de hidrogenare, 50 de runde de conexiuni, dosarul C₄H₈ și provocări cu cronometru. Atelierul permite construcții cu C, H, O, N și Cl. Stelele, planșele, etapa dosarului și observațiile din caiet se salvează local.

## Pornire

- Godot **4.5 stable**, ediția standard, cu GDScript (fără .NET).
- Importați `project.godot` în Godot și apăsați **F6** pentru scena principală sau **F5** pentru proiect.
- Copia portabilă descărcată pentru această sesiune se află în `.tools/godot/`. Nu face parte din sursele distribuite.
- Din PowerShell, din dosarul proiectului: `& .\.tools\godot\Godot_v4.5-stable_win64.exe --path .`
- Deschideți **Chimie organică**. În **Molecule** găsiți atlasul, misiunile și atelierul liber. În **Investigații și teste** găsiți dosarul C₄H₈, modul de prezentare, Conexiuni chimice și provocările contra timp.

## Structură

- `scenes/main.tscn`: punctul de intrare.
- `scripts/ui/`: meniu și temă comună.
- `scripts/data/module_catalog.gd`: metadatele modulelor.
- `modules/molecule_builder/`: editor, canvas, model de graf și verificator structural.
- `modules/chemistry_lab/`: editorul de reparații, șabloanele de molecule și simularea de hidrogenare.
- `modules/connect/`: biblioteca, generarea rundelor și desenarea conexiunilor. Intrarea `modules/detective/detective.gd` gestionează harta, jocul și salvările. Dosarul C₄H₈ rămâne separat.
- `modules/challenge/`: întrebări, cronometru, punctaj și feedbackul rundei.
- `assets/`: resurse originale; pictograma SVG este creată pentru proiect.
- `tests/`: verificări de pornire, navigare și încadrare; captură vizuală.
- `docs/`: progres, plan și decizii pentru reluarea lucrului.

## Verificare

```powershell
$env:APPDATA = Join-Path $PWD '.tools\appdata'
& .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --editor --quit
powershell -ExecutionPolicy Bypass -File tests/run_tests.ps1
```

Runnerul verifică treisprezece suite și cere mesajul `PASS` de la fiecare. Testul de interacțiune deschide pentru scurt timp o fereastră reală pentru clicuri și emularea atingerilor. Rezultatul final așteptat este `ALL TESTS PASSED`. În utilizarea normală, Godot folosește directoarele obișnuite ale utilizatorului.

## Dosarul C₄H₈

Deschide dosarul din meniu. Compară patru structuri, verifică ipotezele după fiecare dovadă și folosește atelierul sau simulatorul din interiorul dosarului. În **Caiet de laborator** poți scrie observații în timpul investigației. **Continuă dosarul** sau **Continuă planșa** reiau ultima activitate salvată.

**Mod prezentare** începe investigația de la prima dovadă, cu text mărit și dezvăluire manuală a soluției. În etapa bonus, compari structurile cis/trans și datele experimentale. [Modelul chimic și sursele](docs/CHEMISTRY.md)

## Atlas molecular și atelier

Deschide **Atlas molecular** din meniu, alege un compus și compară formula cu diagrama legăturilor. Apasă **Deschide în atelier** pentru a construi structura într-o misiune ghidată. Butonul Înapoi te duce la aceeași fișă din atlas.

1. În **Atelier liber**, folosiți `−` pentru mai mult spațiu și `+` pentru detalii. Alegeți **Planșă**, apoi trageți pentru a schimba zona de lucru. **Centru** readuce zona cu atomi în cadru. Pe Windows, rotița face zoom la cursor, iar butonul din mijloc deplasează planșa.
2. Selectați un element și apăsați pe un spațiu liber. Dacă selectați întâi un atom de pe planșă, atomul nou se leagă direct de el. Atingeți din nou atomul selectat pentru a-l deselecta.
3. Alegeți Simplă, Dublă sau Triplă și apăsați pe doi atomi. Puteți schimba ordinul și atingând mijlocul legăturii existente.
4. Atingeți un atom, apoi **Șterge atomul selectat**. Dispar atomul și legăturile lui. **Anulează** le restaurează împreună. Pentru a șterge o singură legătură, alegeți **Gumă** și atingeți mijlocul legăturii.
5. În **Misiuni**, fiecare țintă are o planșă separată și un schelet de pornire. La etenă, schimbați legătura simplă C–C în dublă și adăugați doi H la fiecare C. Urmăriți formula și progresul din partea de sus, apoi apăsați **Verifică misiunea**.
6. În **Atelier liber**, apăsați **Verifică structura** pentru a verifica conectivitatea și valențele. **Indiciu și comenzi** explică uneltele și pașii pentru misiunea aleasă.

Atelierul acceptă până la 120 de atomi și 50 de acțiuni de anulare pentru fiecare planșă. Verificarea folosește valențele tipice ale unui model neutru simplificat. Misiunile compară conectivitatea atomilor de carbon și ordinul legăturilor. Verificatorul clasifică alcani, alchene, alchine și cicloalcani monociclici în domeniul descris în documentația chimică. Istoricul de anulare aparține sesiunii curente.

## Repară moleculele

Alege un puzzle de pe hartă. În prima reparație, atinge semnul **+** pentru a completa metanul. Poți și să tragi un atom din bară. Cu **Leagă**, atinge doi atomi pentru a-i uni sau o legătură pentru a-i schimba ordinul. Trage un atom pentru a-l repoziționa. Cu **×**, șterge un atom sau o legătură. Săgețile anulează și refac modificările. **Reia** restaurează enunțul, iar **Așază** redistribuie atomii.

În primele patru niveluri, atomii de hidrogen apar separat. Apoi editorul completează automat hidrogenii după valența fiecărui atom. Formula se actualizează după fiecare modificare. Editorul verifică graful molecular, independent de poziția atomilor. Modelul școlar folosește structuri aciclice neutre, fără stereochimie. Validarea nu prezice stabilitatea reală.

După primele trei exerciții, mesajele semnalează tipul erorii. Pentru un pas concret, apasă **Indiciu**. În puzzle-urile noi de izomerie și în bonus, păstrezi atomii și modifici doar legăturile.

Cele zece niveluri au câte opt puzzle-uri. La final se deschide un bonus despre izomerii heptanului. Stelele țin cont de indicii și greșeli. Recordul de mutări se păstrează separat. Progresul pe dificultate și structurile în lucru se salvează local în `user://organic_molecular_repair_<dificultate>.cfg`. Istoricul de anulare rămâne disponibil cât timp puzzle-ul este deschis.

Simularea **Hidrogenarea alchenelor** se deschide din **Dosarul C₄H₈**, la dovada despre reacția cu hidrogenul. Alege legătura dublă și prezice produsul pentru structura investigată.

## Conexiuni chimice

Trage o linie între două cărți sau atinge-le pe rând, în orice ordine. Legăturile verzi rămân pe tablă. Roșul semnalează o nepotrivire. Poți reîncerca imediat. La izomeri, unește fiecare formulă cu toate variantele corecte. În rundele cu un răspuns în plus, lasă acea carte liberă.

Fiecare dificultate are 10 niveluri cu câte 5 runde. Exersezi formule, structuri, familii, legături, formule generale, izomeri, grupe funcționale, aplicații și reacții. Ultimul nivel combină temele. Finalizarea hărții acordă titlul **Maestrul conexiunilor** și deschide lanțurile bonus.

Fiecare legătură corectă aduce 100 de puncte. O greșeală scade 10 puncte, iar un indiciu nou scade 15. Păstrezi cel puțin jumătate din puncte. Primești trei stele pentru cel mult o greșeală sau un indiciu în total, două pentru 2–5 și una pentru mai multe. Rejucarea păstrează recordul. Nu există limită de timp.

Progresul se salvează automat pe dificultate în `user://organic_chemical_connect_<dificultate>.cfg`, inclusiv ordinea cărților și legăturile. În browser depinde de păstrarea datelor site-ului. Activitatea păstrează locul vechi în istoricul XP. Jocul este în română.

## Provocări contra timp

Apasă **Începe runda** și răspunde la șase întrebări despre formule, denumiri și clase de hidrocarburi. Ai 45 de secunde în total și primești 10 puncte pentru fiecare răspuns corect, până la 60. Cronometrul se oprește cât citești feedbackul, cât ești în meniu sau cât aplicația este suspendată. La final poți relua întrebările ratate fără cronometru. Citește indiciul când te blochezi, încearcă din nou aceeași întrebare și urmărește câte ai recuperat.

## Progres

Din **Progres** vezi nivelul, XP-ul, stelele pe activități și cele patru realizări. Fiecare misiune de construcție, prima reparație, primul nivel de conexiuni și dosarul C₄H₈ acordă câte o stea. La provocările contra timp, pragurile de 20, 40 și 60 de puncte acordă până la trei stele. Se păstrează cel mai bun rezultat. Fiecare stea nouă aduce 25 XP, iar fiecare 75 XP aduce un nivel.

## Aspect și limbă

Meniul are carduri dedicate fiecărei activități și un rezumat al progresului. **Setări → Aspect → Temă** oferă 11 teme, inclusiv **Spectru**, **Patină de cupru**, **Porțelan** și **Arctic**. Tema schimbă fundalul, cardurile, planșa și accentele din diagrame.

În **Setări → Aspect → Animație în meniu**, alegi dintre nouă scene, inclusiv apa cu geometrie unghiulară și amoniacul cu geometrie piramidală trigonală. **După temă** asociază automat o scenă paletei alese. La lansare, introducerea durează aproximativ o secundă și poate fi sărită prin atingere. **Animații reduse** afișează introducerea statică, oprește mișcarea din meniu și din previzualizare și afișează direct rezultatele simulărilor.

## Export Android

Presetul **Android APK** exportă pentru telefoane ARM64, de la Android 7.0, cu ținta implicită API 35 a șablonului Godot 4.5. Presetul **Android AAB** folosește Gradle, vizează API 36 și include ARM64 și x86_64. Ambele folosesc identificatorul `org.organiclab.education`. Verificați disponibilitatea lui înainte de publicare. [Cerințele de API Google Play](https://support.google.com/googleplay/android-developer/answer/11926878)

1. Instalați șabloanele standard Godot 4.5, OpenJDK și pachetele Android SDK. Configurați `Java SDK Path` și `Android SDK Path` în Editor Settings. Pentru AAB, instalați și API 36. Exporturile locale au folosit OpenJDK 21, Build Tools 35 și NDK r28b. [Documentația Godot 4.5](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html)
2. Pentru **Android AAB**, alegeți **Project → Install Android Build Template**, apoi rulați `powershell -ExecutionPolicy Bypass -File scripts/prepare_android.ps1`. Scriptul adaugă callbackul Android 16 pentru butonul Înapoi în șablonul Godot 4.5. Directorul Gradle rămâne local. [Corecția upstream Godot](https://github.com/godotengine/godot/pull/117653)
3. Generați artefactele de test din PowerShell cu motorul portabil.

   ```powershell
   New-Item -ItemType Directory -Force builds | Out-Null
   & .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --export-debug 'Android APK' 'builds/Organic Lab.apk'
   & .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --export-debug 'Android AAB' 'builds/organic-lab-test.aab'
   ```

4. Pentru publicare, configurați cheia de încărcare release prin `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` și `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. Rulați același export AAB cu `--export-release` și păstrați cheia în afara repository-ului.

Pentru instalare pe Android, folosiți `builds/Organic Lab.apk`. Exporturile anterioare și arhivele ZIP locale se găsesc în `builds/arhiva/`. Pentru un AAB de test, folosiți a doua comandă de mai sus.

## Export iPhone

1. Pe un Mac, instalați Godot 4.5, șabloanele sale de export și Xcode. În presetul **iOS**, introduceți **App Store Team ID** și confirmați identificatorul rezervat în contul Apple. Presetul generează proiectul Xcode pentru iPhone și configurează iOS 14 ca minim de testat. [Export Godot pentru iOS](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_ios.html)
2. Deschideți proiectul exportat în Xcode, selectați echipa în **Signing & Capabilities** și rulați pe un iPhone. Verificați scena de pornire, zonele sigure, atingerea legăturilor, tastatura caietului și redeschiderea offline. Compatibilitatea efectivă se confirmă pe dispozitivele țintă.
3. Pentru o beta în clasă, arhivați buildul cu versiunea Xcode și SDK-ul cerute de Apple, încărcați-l în App Store Connect și trimiteți elevilor un link TestFlight după aprobarea testării externe. [Cerințele Apple](https://developer.apple.com/news/upcoming-requirements/) · [Invitații TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/invite-external-testers/)

## Versiunea pentru Safari

Presetul **Web (Safari)** exportă jocul pentru WebGL 2 și WebAssembly pe un singur fir de execuție, cu manifest de aplicație web. Folosiți șabloanele standard Godot 4.5 și serviți fișierele din același director pe HTTPS. Pentru dezvoltarea locală se poate folosi și adresa de loopback, pe calculatorul care rulează serverul. [Exportul web Godot](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_web.html)

```powershell
New-Item -ItemType Directory -Force builds/organic-lab-safari | Out-Null
& .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --export-release 'Web (Safari)' 'builds/organic-lab-safari/index.html'
```

Pentru varianta optimizată de pe GitHub Pages, rulați următoarele comenzi o singură dată pe exportul proaspăt, cu Node.js 22+ și Python 3 instalate.

```powershell
npm.cmd ci --prefix scripts/web --ignore-scripts --no-audit --no-fund
python scripts/prepare_pages.py builds/organic-lab-safari
node tests/web_start.mjs builds/organic-lab-safari
```

Meniul permite alegerea secțiunii în timpul descărcării. Browserul decomprimă motorul Brotli pe măsură ce îl primește și îl păstrează local după identificatorul conținutului. O actualizare a lecțiilor poate astfel refolosi același motor. Păstrați și fișierul `index.wasm` pentru pornirea de rezervă.

Pe iPhone, deschideți adresa HTTPS a fișierului `index.html` în Safari. Din meniul **Partajare**, alegeți **Adăugați la ecranul principal** pentru o pictogramă de lansare. După ce browserul a pus fișierele jocului în cache, aplicația se poate redeschide offline. [Instalarea unei aplicații web pe iPhone](https://support.apple.com/en-az/guide/iphone/iphea86e5236/26/ios/26)

## Resurse și conținut

Pictograma, diagramele și interfața sunt originale. Fontul implicit este furnizat de Godot. Formulele, regulile și reacția implementată sunt documentate în `docs/CHEMISTRY.md`. Efectele sonore originale sunt oferite sub CC0. [Licența efectelor sonore](assets/audio/LICENSE.md) · [Licența Godot](https://godotengine.org/license/)

Versiunea web include DejaVu Sans pentru indici și săgeți. [Licența fontului](assets/fonts/LICENSE-DejaVu.txt)

## Salvări și migrare

În `user://progress.cfg`, cheia `games` folosește identificatori precum `inorganic/ions/advanced` și păstrează recordurile și sesiunile pe misiune. Cheia `school` păstrează rezultatele `course_<clasă>_<modul>` și `practice_<clasă>_<modul>_<etapă>`. Catalogul din `scripts/data/module_catalog.gd` definește domeniile, dificultățile și selecțiile zilnice.

La încărcarea unui profil anterior, VII și X devin Începător, VIII și XI Intermediar, IX și XII Avansat. Misiunile comune din Fabrică rămân la Începător. Fișierele vechi pentru Conexiuni și Repară moleculele sunt importate la deschiderea activității și rămân disponibile. Colecția ia cel mai bun rezultat pe nivel, iar XP continuă să folosească identificatorii inițiali. Testul `tests/domain_test.gd` verifică migrarea repetată și separarea progresului.
