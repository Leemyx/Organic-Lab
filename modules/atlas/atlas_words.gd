extends RefCounted

const MESSAGES := {
	"Atlas molecular": ["Molecular atlas", "Молекулярный атлас"],
	"Explorează molecule și legăturile lor.": ["Explore molecules and their bonds.", "Изучай молекулы и связи между атомами."],
	"Filtrează moleculele": ["Filter molecules", "Фильтр молекул"],
	"Alege molecula": ["Choose a molecule", "Выбери молекулу"],
	"Compusul anterior": ["Previous compound", "Предыдущее соединение"],
	"Următorul compus": ["Next compound", "Следующее соединение"],
	"Toate moleculele": ["All molecules", "Все молекулы"],
	"Formula C₄H₈": ["Formula C₄H₈", "Формула C₄H₈"],
	"Alcani": ["Alkanes", "Алканы"],
	"Alchene": ["Alkenes", "Алкены"],
	"Alchine": ["Alkynes", "Алкины"],
	"Cicloalcani": ["Cycloalkanes", "Циклоалканы"],
	"Schemă · atinge o legătură": ["Diagram · tap a bond", "Схема · коснись связи"],
	"Legătură selectată · ordin %d": ["Selected bond · order %d", "Выбранная связь · порядок %d"],
	"Deschide în atelier": ["Open in workshop", "Открыть в мастерской"],
	"Metanul are patru legături C–H simple și geometrie tetraedrică. Unghiul H–C–H este de aproximativ 109,5°.":
		["Methane has four single C–H bonds and tetrahedral geometry. The H–C–H angle is about 109.5°.", "У метана четыре одинарные связи C–H и тетраэдрическая геометрия. Угол H–C–H составляет около 109,5°."],
	"Legătura dublă C=C unește doi atomi de carbon. Cei șase atomi ai etenei sunt coplanari.":
		["A C=C double bond joins the two carbon atoms. All six atoms in ethene lie in the same plane.", "Двойная связь C=C соединяет два атома углерода. Все шесть атомов этена лежат в одной плоскости."],
	"Etina este liniară. Legătura C≡C are ordinul trei.":
		["Ethyne is linear. The C≡C bond has order three.", "Этин — линейная молекула. Связь C≡C имеет третий порядок."],
	"Dubla leagă atomii C1 și C2. Compară poziția ei cu cea din but-2-enă.":
		["The double bond joins C1 and C2. Compare its position with that in but-2-ene.", "Двойная связь соединяет атомы C1 и C2. Сравни её положение с положением связи в бут-2-ене."],
	"Dubla leagă atomii C2 și C3. But-2-ena are două configurații geometrice, cis și trans.":
		["The double bond joins C2 and C3. But-2-ene has two geometric configurations, cis and trans.", "Двойная связь соединяет атомы C2 и C3. Бут-2-ен имеет две геометрические конфигурации — цис и транс."],
	"Carbonul central este legat dublu de CH₂ și prin două legături simple de grupările CH₃.":
		["The central carbon has a double bond to CH₂ and two single bonds to CH₃ groups.", "Центральный атом углерода соединён двойной связью с CH₂ и двумя одинарными связями с группами CH₃."],
	"Patru grupări CH₂ formează un ciclu cu legături simple. Ciclobutanul și butenele au aceeași formulă moleculară.":
		["Four CH₂ groups form a ring with single bonds. Cyclobutane and the butenes have the same molecular formula.", "Четыре группы CH₂ образуют кольцо с одинарными связями. У циклобутана и бутенов одна молекулярная формула."],
}
