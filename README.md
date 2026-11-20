# Organic Lab

Joc educațional offline de chimie organică pentru Android, în limba română, destinat clasei a XI-a. Dezvoltarea se face în sesiuni mici și independente.

## Starea actuală

Etapele 1–3: meniu, tranziții, setări persistente și constructor interactiv C/H. Adaugă atomi, mută-i prin tragere, creează legături simple/duble/triple, șterge și anulează. Nu există încă punctaj sau salvarea progresului de joc. Dezvoltarea continuă în pași independenți, testați și salvați în Git.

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
- `modules/`: locul viitoarelor scene și reguli de joc, conform documentului din dosar.
- `assets/`: resurse originale; pictograma SVG este creată pentru proiect.
- `tests/`: verificări de pornire, navigare și încadrare; captură vizuală.
- `docs/`: progres, plan și decizii pentru reluarea lucrului.

## Verificare

```powershell
$env:APPDATA = Join-Path $PWD '.tools\appdata'
& .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --editor --quit
& .\.tools\godot\Godot_v4.5-stable_win64_console.exe --headless --path . --script tests/smoke_test.gd --quit-after 180
```

Testul trebuie să afișeze `PASS` fără `SCRIPT ERROR`; codul de ieșire singur nu este suficient pentru aserțiunile GDScript. Redirecționarea APPDATA este doar pentru mediul de verificare cu acces restrâns. În utilizarea normală, Godot folosește directoarele obișnuite ale utilizatorului.

## Export Android — pregătire pentru etapa 10

1. Instalați șabloanele de export pentru **aceeași versiune Godot**.
2. Instalați OpenJDK 17 și Android SDK. Configurați `Java SDK Path` și `Android SDK Path` în Editor Settings.
3. Consultați [documentația oficială Godot 4.5](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html) pentru versiunile componentelor SDK necesare.
4. În Project → Export adăugați Android. Alegeți un identificator unic de pachet înaintea distribuirii; nu există încă unul rezervat pentru acest proiect.
5. Exportați un APK debug și testați pe telefon: atingere, derulare, Înapoi, margini de ecran, reluare și performanță.
6. Pentru AAB, configurați build-ul Gradle și semnarea release. Păstrați cheile în afara repository-ului.

Rendererul Compatibility și orientarea portret sunt configurate. Exportul, șabloanele, semnarea și APK/AAB nu sunt validate în sesiunea 1. Nu se publică automat și nu se folosesc conturi externe.

## Resurse și conținut

Nu sunt incluse imagini, sunete sau fonturi externe. Fontul implicit este furnizat de Godot. Pictograma și interfața sunt originale. Nu sunt implementate formule sau reacții în această etapă; verificarea științifică precedă implementarea lor. Consultați licența Godot la redistribuirea motorului: https://godotengine.org/license/.
