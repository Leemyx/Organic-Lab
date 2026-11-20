# Module

Constructorul este implementat ca un control autonom care emite `back_requested`; graful și verificatorul sunt independente de UI. Celelalte directoare se creează când începe etapa respectivă:

| Director | Responsabilitate | Etapă |
|---|---|---|
| `molecule_builder/` | Atomi, legături, validare și provocări | 3–4 |
| `chemistry_lab/` | Simulări educaționale | 5 |
| `detective/` | Misiuni bazate pe indicii | 6 |
| `challenge/` | Provocări cu cronometru | 7 |

Fiecare modul are un control sau o scenă de intrare și scripturi proprii. Regulile chimice se separă de controalele UI. Catalogul conține descrieri, nu reguli chimice. Serviciile de progres și salvare persistentă se introduc în etapa 8. Reușitele constructorului sunt momentan păstrate doar în memoria aplicației.
