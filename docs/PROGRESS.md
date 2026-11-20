# Progres — Organic Lab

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
