# Module

Cele patru module sunt controale autonome care emit `back_requested`. Graful, verificatorul structural, bilanțul reacției, regula de verificare a cazului și modelul rundei cronometrate sunt independente de interfață.

| Director | Responsabilitate | Etapă |
|---|---|---|
| `molecule_builder/` | Atomi, legături, validare și provocări | 3–4 |
| `chemistry_lab/` | Echilibrarea și simularea arderii complete a metanului | 5 |
| `detective/` | Identificarea unui izomer C₄H₁₀ pe baza indiciilor | 6 |
| `challenge/` | Rundă de întrebări cu cronometru, feedback și punctaj | 7 |

Fiecare modul are un control sau o scenă de intrare și scripturi proprii. Regulile chimice se separă de controalele UI. Catalogul conține descrieri, nu reguli chimice. Serviciile de progres și salvare persistentă se introduc în etapa 8. Reușitele constructorului, starea cazului și runda cronometrată sunt păstrate în memoria aplicației.
