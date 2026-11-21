# Module

Constructorul, laboratorul și detectivul sunt controale autonome care emit `back_requested`. Graful, verificatorul structural, bilanțul reacției și regula de verificare a cazului sunt independente de interfață.

| Director | Responsabilitate | Etapă |
|---|---|---|
| `molecule_builder/` | Atomi, legături, validare și provocări | 3–4 |
| `chemistry_lab/` | Echilibrarea și simularea arderii complete a metanului | 5 |
| `detective/` | Identificarea unui izomer C₄H₁₀ pe baza indiciilor | 6 |
| `challenge/` | Provocări cu cronometru | 7 |

Fiecare modul are un control sau o scenă de intrare și scripturi proprii. Regulile chimice se separă de controalele UI. Catalogul conține descrieri, nu reguli chimice. Serviciile de progres și salvare persistentă se introduc în etapa 8. Reușitele constructorului și starea cazului sunt păstrate în memoria aplicației.
