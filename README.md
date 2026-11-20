# Organic Lab

Joc educațional offline de chimie organică pentru Android, în limba română, destinat clasei a XI-a. Dezvoltarea se face în sesiuni mici și independente.

## Starea actuală

Etapele 1–4: meniu, tranziții, setări persistente, constructor interactiv C/H, verificarea structurilor și trei provocări: metan, etenă și etină. Adaugă atomi, mută-i prin tragere, creează legături simple/duble/triple, șterge și anulează. Provocările rezolvate sunt marcate în sesiunea curentă; XP și salvarea progresului după închidere rămân pentru etapa 8.

## Pornire

- Godot **4.5 stable**, ediția standard, cu GDScript (fără .NET).
- Importați `project.godot` în Godot și apăsați **F6** pentru scena principală sau **F5** pentru proiect.
- Copia portabilă descărcată pentru această sesiune se află în `.tools/godot/`. Nu face parte din sursele distribuite.
- Din PowerShell, din dosarul proiectului: `& .\.tools\godot\Godot_v4.5-stable_win64.exe --path .`
- Apăsați Constructor de molecule pentru editor; celelalte module deschid descrieri. „Înapoi la meniu”, Escape și butonul Android Înapoi revin la meniu. Ecranele pot fi derulate vertical.

## Structură

- `scenes/main.tscn`: punctul de intrare.
- `scripts/ui/`: meniu și temă comună.
- `scripts/data/module_catalog.gd`: metadatele modulelor viitoare.
- `modules/molecule_builder/`: editor, canvas, model de graf și verificator structural; celelalte module sunt planificate.
- `assets/`: resurse originale; pictograma SVG este creată pentru proiect.
- `tests/`: verificări de pornire, navigare și încadrare; captură vizuală.
- `docs/`: progres, plan și decizii pentru reluarea lucrului.

## Verificare

```powershell
$env:APPDATA = Join-Path $PWD '.tools\appdata'
& .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --editor --quit
powershell -ExecutionPolicy Bypass -File tests/run_tests.ps1
```

Runnerul verifică cinci suite și cere mesajul `PASS`, fără erori, de la fiecare. Testul de interacțiune deschide pentru scurt timp o fereastră reală: emularea atingere → mouse nu funcționează în serverul headless. Rezultatul final așteptat este `ALL TESTS PASSED`. Redirecționarea APPDATA este doar pentru mediul de verificare cu acces restrâns. În utilizarea normală, Godot folosește directoarele obișnuite ale utilizatorului.

## Constructor și provocări

1. Apăsați **Deschide constructorul**. Alegeți explorare liberă sau una dintre cele trei provocări.
2. Selectați `+ C` sau `+ H` și apăsați pe un spațiu liber. Dacă selectați întâi un atom de pe planșă, atomul nou se leagă direct de el. Atingeți din nou atomul selectat pentru a-l deselecta.
3. Alegeți Simplă, Dublă sau Triplă și apăsați pe doi atomi. Puteți schimba ordinul și atingând mijlocul legăturii existente.
4. Trageți atomii cât timp folosiți `+ C`, `+ H` sau **Mută**. Folosiți **Șterge** pentru un atom sau o legătură și **Anulează** sau **Refă** pentru a naviga istoricul. Și golirea planșei este reversibilă.
5. Apăsați Verifică structura. Veți primi explicații despre fragmente separate, valențe incomplete sau rezultatul corect. O provocare oferă un singur marcaj de reușită în sesiunea curentă.
6. Deschideți **Indiciu și comenzi** pentru un indiciu al provocării și legenda punctelor de valență.

Modelul acoperă hidrocarburi aciclice neutre, cu nicio legătură multiplă, o dublă sau o triplă. Structurile ciclice și cele cu mai multe legături multiple sunt explicit în afara verificatorului actual. Desenul 2D nu reproduce geometria moleculară reală. Maximum 24 atomi și 50 de acțiuni de anulare; planșa și reușitele se pierd la închiderea jocului.

## Export Android — pregătire pentru etapa 10

1. Instalați șabloanele de export pentru **aceeași versiune Godot**.
2. Instalați OpenJDK 17 și Android SDK. Configurați `Java SDK Path` și `Android SDK Path` în Editor Settings.
3. Consultați [documentația oficială Godot 4.5](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html) pentru versiunile componentelor SDK necesare.
4. În Project → Export adăugați Android. Alegeți un identificator unic de pachet înaintea distribuirii; nu există încă unul rezervat pentru acest proiect.
5. Exportați un APK debug și testați pe telefon: atingere, derulare, Înapoi, margini de ecran, reluare și performanță.
6. Pentru AAB, configurați build-ul Gradle și semnarea release. Păstrați cheile în afara repository-ului.

Rendererul Compatibility, orientarea portret și calculul ariei sigure sunt configurate. Exportul, șabloanele, semnarea și APK/AAB nu sunt încă validate. Nu se publică automat și nu se folosesc conturi externe.

## Resurse și conținut

Nu sunt incluse imagini, sunete sau fonturi externe. Fontul implicit este furnizat de Godot. Pictograma și interfața sunt originale. Formulele și regulile implementate sunt documentate în `docs/CHEMISTRY.md`; nu sunt încă implementate reacții. Consultați [licența Godot](https://godotengine.org/license/) la redistribuirea motorului.
