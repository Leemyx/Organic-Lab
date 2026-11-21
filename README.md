# Organic Lab

Joc educațional offline de chimie organică pentru Android, în limba română, destinat clasei a XI-a. Dezvoltarea se face în sesiuni mici și independente.

## Starea actuală

Organic Lab include un atelier molecular, șase misiuni ghidate, simularea arderii complete a metanului, un caz de detectiv despre izomeria de catenă și provocări cu cronometru. Atelierul permite construcții cu C, H, O, N și Cl. Stelele și reușitele se salvează local. Planșele și exercițiile în curs se păstrează în sesiunea de joc.

## Pornire

- Godot **4.5 stable**, ediția standard, cu GDScript (fără .NET).
- Importați `project.godot` în Godot și apăsați **F6** pentru scena principală sau **F5** pentru proiect.
- Copia portabilă descărcată pentru această sesiune se află în `.tools/godot/`. Nu face parte din sursele distribuite.
- Din PowerShell, din dosarul proiectului: `& .\.tools\godot\Godot_v4.5-stable_win64.exe --path .`
- Deschideți **Atelier liber**, **Misiuni**, **Laborator interactiv**, **Detectiv în chimie** sau **Provocări contra timp** din meniu. Butonul de revenire, Escape și butonul Android Înapoi revin la meniu. Derulați în afara planșei pentru a accesa comenzile de jos.

## Structură

- `scenes/main.tscn`: punctul de intrare.
- `scripts/ui/`: meniu și temă comună.
- `scripts/data/module_catalog.gd`: metadatele modulelor.
- `modules/molecule_builder/`: editor, canvas, model de graf și verificator structural.
- `modules/chemistry_lab/`: echilibrarea reacției, modelul chimic și desenul interactiv.
- `modules/detective/`: indiciile, verificarea răspunsului și interfața cazului.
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

Runnerul verifică zece suite și cere mesajul `PASS` de la fiecare. Testul de interacțiune deschide pentru scurt timp o fereastră reală pentru clicuri și emularea atingerilor. Rezultatul final așteptat este `ALL TESTS PASSED`. În utilizarea normală, Godot folosește directoarele obișnuite ale utilizatorului.

## Constructor și provocări

1. În **Atelier liber**, folosiți `−` pentru mai mult spațiu și `+` pentru detalii. Alegeți **Planșă**, apoi trageți pentru a schimba zona de lucru. **Centru** readuce zona cu atomi în cadru. Pe Windows, rotița face zoom la cursor, iar butonul din mijloc deplasează planșa.
2. Selectați un element și apăsați pe un spațiu liber. Dacă selectați întâi un atom de pe planșă, atomul nou se leagă direct de el. Atingeți din nou atomul selectat pentru a-l deselecta.
3. Alegeți Simplă, Dublă sau Triplă și apăsați pe doi atomi. Puteți schimba ordinul și atingând mijlocul legăturii existente.
4. Trageți atomii cât timp este activ un element. Folosiți **Șterge**, **Anulează** sau **Refă** pentru corecții. Golirea atelierului și repornirea unei misiuni sunt reversibile.
5. În **Misiuni**, fiecare țintă are o planșă separată și un schelet de pornire. La etenă, schimbați legătura simplă C–C în dublă și adăugați doi H la fiecare C. Urmăriți formula și progresul din partea de sus, apoi apăsați **Verifică misiunea**.
6. În **Atelier liber**, apăsați **Verifică structura** pentru a verifica conectivitatea și valențele. **Indiciu și comenzi** explică uneltele și pașii pentru misiunea aleasă.

Atelierul acceptă până la 120 de atomi și 50 de acțiuni de anulare pentru fiecare planșă. Verificarea folosește valențele tipice ale unui model neutru simplificat. Clasificarea alcan, alchenă sau alchină se aplică doar hidrocarburilor aciclice din domeniul descris în documentația chimică. Planșele și reușitele se păstrează până la închiderea jocului.

## Laborator interactiv

Folosește **−** și **+** pentru a regla coeficienții. Compară bilanțul pentru C, H și O, apoi apasă **Verifică și simulează**. Când ecuația este echilibrată cu cei mai mici coeficienți întregi, poți compara moleculele reactanților și ale produșilor. **Resetează** pornește din nou exercițiul.

## Detectiv în chimie

În „Proba necunoscută”, deschide un indiciu despre lanțul de carbon și compară cele două structuri. Alege substanța și apasă **Verifică răspunsul**. Poți deschide al doilea indiciu înainte de rezolvare sau alege **Reîncepe** pentru a relua cazul.

## Provocări contra timp

Apasă **Începe runda** și răspunde la șase întrebări despre formule, denumiri și clase de hidrocarburi. Ai 45 de secunde în total și primești 10 puncte pentru fiecare răspuns corect, până la 60. Cronometrul se oprește cât citești feedbackul, cât ești în meniu sau cât aplicația este suspendată. La final, **Joacă din nou** amestecă întrebările și variantele pentru o rundă nouă.

## Progres

Din **Progres** vezi nivelul, XP-ul, stelele pe activități și cele patru realizări. Fiecare misiune de construcție, simularea și cazul de detectiv acordă câte o stea. La provocările contra timp, pragurile de 20, 40 și 60 de puncte acordă până la trei stele. Se păstrează cel mai bun rezultat. Fiecare stea nouă aduce 25 XP, iar fiecare 75 XP aduce un nivel.

## Aspect și limbă

Meniul are carduri dedicate fiecărei activități și un rezumat al progresului. Din **Setări → Aspect**, alegi **Science Lab**, **Neon Chemistry**, **Dark Mode** sau **Light Academic**. Temele **Ametist**, **Ocean** și **Chihlimbar** sunt disponibile în același selector. Tema schimbă fundalul, cardurile și culorile din module.

În **Setări → Aspect → Animație în meniu**, alegi atomul orbitant, molecula de etenă sau sticlăria cu bule. Ilustrația plutește pe fundalul meniului, într-o scenă pe întreaga lățime disponibilă. Poți vedea efectul lângă selector. Preferințele de aspect și limbă se aplică pe loc și se păstrează local. **Animații reduse** oprește mișcarea din meniu și din previzualizare și afișează direct stările din simulare și notificările de XP. **Sunete de joc** controlează efectele de navigare și răspuns.

## Export Android

Presetul **Android APK** exportă pentru telefoane ARM64, de la Android 7.0, cu ținta implicită API 35 a șablonului Godot 4.5. Presetul **Android AAB** folosește Gradle, vizează API 36 și include ARM64 și x86_64. Ambele folosesc identificatorul `org.organiclab.education`. Verificați disponibilitatea lui înainte de publicare. [Cerințele de API Google Play](https://support.google.com/googleplay/android-developer/answer/11926878)

1. Instalați șabloanele standard Godot 4.5, OpenJDK și pachetele Android SDK. Configurați `Java SDK Path` și `Android SDK Path` în Editor Settings. Pentru AAB, instalați și API 36. Exporturile locale au folosit OpenJDK 21, Build Tools 35 și NDK r28b. [Documentația Godot 4.5](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html)
2. Pentru **Android AAB**, alegeți **Project → Install Android Build Template**, apoi rulați `powershell -ExecutionPolicy Bypass -File scripts/prepare_android.ps1`. Scriptul adaugă callbackul Android 16 pentru butonul Înapoi în șablonul Godot 4.5. Directorul Gradle rămâne local. [Corecția upstream Godot](https://github.com/godotengine/godot/pull/117653)
3. Generați artefactele de test din PowerShell cu motorul portabil.

   ```powershell
   New-Item -ItemType Directory -Force builds | Out-Null
   & .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --export-debug 'Android APK' 'builds/organic-lab-debug.apk'
   & .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --export-debug 'Android AAB' 'builds/organic-lab-test.aab'
   ```

4. Pentru publicare, configurați cheia de încărcare release prin `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` și `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. Rulați același export AAB cu `--export-release` și păstrați cheia în afara repository-ului.

APK-ul de test este în `builds/organic-lab-debug.apk`, iar AAB-ul de test în `builds/organic-lab-test.aab`. APK-ul derivat din AAB a rulat în emulatorul Android 16 cu grafică gazdă. Înainte de distribuire, verificați pe un telefon fizic atingerile, derularea, butonul Înapoi, marginile sigure, reluarea din fundal și performanța.

## Resurse și conținut

Pictograma, diagramele și interfața sunt originale. Fontul implicit este furnizat de Godot. Formulele, regulile și reacția implementată sunt documentate în `docs/CHEMISTRY.md`. Efectele sonore originale sunt oferite sub CC0. [Licența efectelor sonore](assets/audio/LICENSE.md) · [Licența Godot](https://godotengine.org/license/)
