# Contract pentru modulele viitoare

Se creează directoarele de implementare doar când începe etapa respectivă:

| Director | Responsabilitate | Etapă |
|---|---|---|
| `molecule_builder/` | Atomi, legături, validare și provocări | 3–4 |
| `chemistry_lab/` | Simulări educaționale | 5 |
| `detective/` | Misiuni bazate pe indicii | 6 |
| `challenge/` | Provocări cu cronometru | 7 |

Fiecare modul va avea o scenă de intrare și scripturi proprii. Regulile chimice se separă de controalele UI. Meniul va folosi un semnal de revenire, fără dependențe de noduri interne. Catalogul actual conține doar descrieri, nu reguli chimice. Serviciile de progres și salvare se introduc în etapa 8, când au consumatori reali.
