# Decizii arhitecturale

## Etapa 10 — 2026-11-21

- Desenul moleculei din meniu recalculează orbitele la redimensionare. Meniul și planșa reutilizează geometria de bază a sferelor și coordonatele lor UV.
- Presetul APK include doar ARM64. Presetul AAB include și x86_64 pentru dispozitive și emulatoare compatibile. Preseturile folosesc același identificator de pachet, iar artefactele de test folosesc semnarea Android de debug.
- Aplicația gestionează evenimentul Android Înapoi prin navigarea centralizată. Pregătirea șablonului Gradle adaugă callbackul predictiv pentru Android 16, iar aplicația ignoră notificările duplicate după revenirea la meniu. Meniul lasă gesturile verticale să treacă de la butoane la containerul de derulare.

## Etapa 8 — 2026-11-21

- Modulele semnalează finalizarea activităților. `PlayerProgress` salvează cel mai bun număr de stele prin identificatori stabili. XP-ul, nivelurile și realizările se recalculează din stele la încărcare.
- `user://progress.cfg` are o versiune de format și se înlocuiește după scrierea completă a fișierului temporar. Salvarea este independentă de preferințe și de starea exercițiului în curs.

## Etapa 7 — 2026-11-21

- Modelul rundei primește timpul monoton de la interfață și verifică termenul chiar la acceptarea răspunsului. Bugetul de 45 de secunde se consumă cât întrebarea așteaptă un răspuns și se păstrează la feedback, navigare sau suspendarea aplicației.
- Întrebările reutilizează datele chimice ale țintelor constructorului. Punctajul și runda curentă sunt păstrate în memorie până la închiderea aplicației.

## Etapa 5 — 2026-11-20

- Laboratorul folosește un model separat pentru compoziția moleculelor, bilanțul atomilor și ecuația arderii complete. Planșa reacției urmărește aceiași atomi între două structuri schematice.
- Reglajele și rezultatul se păstrează la navigare în sesiunea curentă. Resetarea revine la coeficienții inițiali. Animațiile reduse permit compararea directă a celor două stări.

## Teme și limbi

- Temele sunt resurse Godot construite din trei palete și aplicate la arborele existent. Accentele planșei și ilustrației se actualizează separat, fără reconstruirea grafului.
- Catalogul de text furnizează engleza și rusa prin TranslationServer, cu româna ca text sursă. Formulele și cheile de clasificare rămân stabile. Mesajele compuse traduc șablonul înainte de formatare.
- Scheletul misiunii declară ordinul fiecărei legături C–C inițiale. Motorul folosește aceeași creare de planșă pentru ținte cu unul, doi sau trei atomi C.

## Atelier liber și misiuni separate — 2026-11-20

- Graful păstrează pozițiile în spațiul planșei. Zoomul și poziția camerei schimbă doar proiecția ecranului și nu intră în istoricul editării moleculei.
- Atelierul și fiecare misiune au grafuri și istorice independente, păstrate în memorie. Repornirea unei misiuni restaurează un instantaneu al scheletului și poate fi anulată.

## Rafinare vizuală și constructor — 2026-11-20

- Molecula decorativă și atomii de pe planșă sunt redați în Godot cu texturi mici de gradient și primitive vectoriale. Aspectul poate fi adaptat la ecran fără imagini externe.
- Un atom adăugat direct la un vecin și legătura care rezultă formează o singură acțiune. Graful aplică regulile înainte de a scrie în istoric. Refacerea folosește aceleași instantanee ca anularea.

## Etapa 4 — 2026-11-20

- Verificator pur separat, cu verificarea conectivității, valențelor și ciclurilor înaintea clasificării. Domeniu restrâns explicit, fără a declara structuri nesuportate drept imposibile.
- Trei provocări independente; schimbarea țintei păstrează planșa. Recompense unice în memorie pentru fiecare țintă, fără XP fictiv sau persistență promisă.
- Orice editare ascunde rezultatul vechi al verificării. La verificare, ecranul derulează până la feedback.
- Runner PowerShell: eșec la orice eroare de script sau lipsa markerului PASS, deoarece Godot poate ieși cu cod 0 după o eroare GDScript. Testul emulării tactile folosește serverul OpenGL real, nu headless.

## Etapa 3 — 2026-11-20

- Graful molecular este independent de canvas și UI. Identificatori stabili; o singură muchie per pereche de atomi. Validarea locală a valenței precedă orice modificare.
- Snapshot-uri profunde pentru undo (maximum 50); mutarea se confirmă o singură dată la eliberare. Golirea este reversibilă, deci nu necesită dialog suplimentar.
- Coordonate normalizate și desen vectorial fără texturi externe; redraw doar la schimbări, nu în fiecare cadru. Maximum 24 atomi pentru acest prototip mobil.
- Atingerea folosește emularea mouse Godot; gesturile fizice Android necesită test separat. Construcția se păstrează în memorie; salvarea persistentă a progresului rămâne etapa 8.

## Etapa 2 — 2026-11-20

- Preferințe de accesibilitate într-un ConfigFile separat, fără autoload; aplicația este unicul proprietar. Valorile sunt validate după tip; erorile sunt afișate.
- Navigarea centralizată oprește tranziția precedentă și restabilește opacitatea. Modul cu animații reduse aplică schimbarea imediat.
- Aria sigură mobilă se transformă din pixeli fizici în coordonate logice. Referință: https://docs.godotengine.org/en/4.5/classes/class_displayserver.html#class-displayserver-method-get-display-safe-area . Testele desktop nu validează decupajele reale Android.
- Git inițializat la cererea utilizatorului; fără remote sau publicare. Limita unei etape pe zi este revocată.

## 2026-11-20 — Sesiunea 1

- Godot 4.5 stable standard + GDScript; versiune fixată pentru reproducerea testelor.
- Compatibility/OpenGL pentru o bază 2D potrivită și dispozitivelor mai modeste; performanța pe telefon rămâne de măsurat.
- Portret, referință 480 × 900, stretch `canvas_items`. Containere, text cu încadrare automată, conținut cu lățime limitată și derulare verticală. Butoane de minimum 56 unități logice.
- Scenă principală mică; UI construit în GDScript. Tema și catalogul sunt separate pentru a evita duplicarea stilului și amestecarea datelor cu navigarea.
- Nu introducem un router global sau autoload-uri fără consumatori. Sesiunea 2 poate extinde navigarea cu scene independente.
- Numele fișierelor și funcțiilor sunt `snake_case`, constantele `UPPER_SNAKE_CASE`; tipuri explicite când este util. UI și explicații în română.
- Modulele viitoare sunt descrise explicit ca indisponibile. Nu afișăm XP, recompense sau progres fictiv.
- Nu există reacții/formule în sesiunea 1. Validarea științifică și citarea surselor sunt obligatorii la implementarea conținutului educațional.
- Resurse originale, fără dependențe de rețea în joc, conturi sau telemetrie.
- Nu se generează acum un preset Android incomplet; configurația dispozitivului și pașii de export sunt documentați, iar presetul verificat se va crea în etapa de build.
- `.tools/` conține motorul portabil și rezultate locale de test și este exclus din Git. Nu a existat repository Git configurat la început.
