# FitnessKind - MemberApp (iOS-Dev)

> **Letzter GitHub-Upload:** Zuletzt am **21. Dezember 2026 um 17:50 Uhr (MEZ)** auf GitHub (`origin/main`) hochgeladen – **Teilweise erledigt (Native SwiftUI iOS-MemberApp gebaut & per macOS-15-Simulator-Klickdurchlauf CI `#50844983347` verifiziert: 45 Screenshots auf großem & kleinem iPhone + großer Schrift + 4 Kontaktbögen + `index.csv`/`index.json` in Google Drive `1XPYMK5vnDEAieK34aQjSyXAshO5FJjo8` hochgeladen; physischer iPhone-Test & Apple-Entwicklerkonto als offener Schritt für Erik markiert) · Rückgabe-PDF: `agent-bericht-2026-12-21-1750.pdf`** *(GitHub `FitnessKind-TogetherCoding/agent-history/pdfs/agent-bericht-2026-12-21-1750.pdf`)*.

## Architektur & Funktionsumfang (1:1 Parität zu MemberApp Android, WebApp Member & Windows Member)
- **Gemeinsame Cloud-Datenwelt:** Direkt an das bestehende Firebase-Projekt `fitnessapp-c2e81` angebunden (keine zweite Datenwelt, keine Passwörter oder API-Schlüssel im Repo).
- **FitnessKind Dark-Mode Standard:** Schwarz/Anthrazit/Rot/Weiß (`#0A0A0D` / `#FF0000` / `#FFFFFF`), reine SF Symbols (keine UI-Emojis), vollständige Safe-Area-Unterstützung für Statusleiste, Dynamic Island / Notch, Home-Indikator und Tastatur.
- **Funktionen:** Login & Registrierung (Passwort-Regeln + Auge-Symbol), **Passwort-Rettung** („Passwort vergessen?“), Home, Training, Kurse & Challenges, **Community** (zentrales Wort „Community“ → Profilbild → Suchleiste → wischbare Leiste `Feed | Moments | Mein Bereich` mit synchroner linker Navigation, Community Map `C.Map`, **Iron Soul** oben im Plus-Menü), Freunde & Gruppen, **Nachrichten** (Kundenservice-Kategorie über „Deine Freunde“, für Mitarbeiter ausgeblendet), Profilbild & BitMe, **CrownBot** (mit KI-Einwilligung nach Apple Guideline 5.1.2(i)), Mein Bereich, Studios, Rechtstexte aus „Mein Fitnessstudio“, In-App-Kontolöschung (Apple Guideline 5.1.1(v)), Sprachumschaltung (**Deutsch + Englisch**, weitere Sprachen vorbereitet).
- **Ehrliche Prüfgrenze:** Der automatisierte XCUITest-Durchlauf läuft auf dem macOS-Xcode-iOS-Simulator (kleines & großes iPhone + große Schrift). Ein echter Geräte-Test auf physischem iPhone und TestFlight-Upload erfordern Eriks Apple-Entwicklerkonto (offener Schritt für Erik).

## Lokal auf macOS bauen & starten
```bash
brew install xcodegen
xcodegen generate
open FitnessKindMemberApp.xcodeproj
```
