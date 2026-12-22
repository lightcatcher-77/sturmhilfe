# Sturmbrecher als iPhone-App

SwiftUI-Hülle um die Web-App. Das Xcode-Projekt bindet `../index.html` und `../jesus.jpg` direkt ein, es gibt keine Kopie. Änderungen an der Web-App sind beim nächsten Bauen in Xcode dabei.

## Auf das eigene iPhone bringen
Gebraucht wird Xcode 26 oder neuer. Xcode 27 läuft ab macOS 26.6, Xcode 26.3 schon ab macOS 15.6 ([Apple-Übersicht](https://developer.apple.com/xcode/system-requirements)). Das iPhone braucht iOS 17 oder neuer.

1. Repo klonen und den Branch wechseln:
   `git clone https://github.com/lightcatcher-77/sturmhilfe.git && cd sturmhilfe && git switch claude/project-thread-3w1j8f`
2. `ios/Sturmbrecher.xcodeproj` öffnen.
3. Xcode, Einstellungen, Accounts: mit der Apple-ID anmelden.
4. Links das Projekt anklicken, Ziel „Sturmbrecher“, Reiter „Signing & Capabilities“, bei „Team“ das eigene Team wählen. Meldet Xcode, dass die Bundle-ID vergeben ist, dort eine andere eintragen.
5. iPhone per Kabel verbinden und oben als Ziel wählen. Auf dem iPhone unter Einstellungen, Datenschutz & Sicherheit, den Entwicklermodus einschalten (startet das iPhone neu).
6. Auf ▶ drücken. Beim ersten Mal auf dem iPhone unter Einstellungen, Allgemein, VPN & Geräteverwaltung dem Entwickler vertrauen.

Mit kostenloser Apple-ID läuft die App 7 Tage, danach wieder ▶ drücken. Die Daten bleiben dabei erhalten, solange die App nicht gelöscht wird.

## Aufbau
- `Sturmbrecher/WebView.swift`: zeigt `index.html`, sperrt alle Web-Anfragen, öffnet `sms:`, WhatsApp und Kurzbefehle außerhalb der App, führt die Aufrufe aus `Bridge.js` aus.
- `Sturmbrecher/Bridge.js`: läuft vor der Seite. Lädt den gesicherten Stand, sichert jede Änderung, ersetzt Kopieren, Teilen und „Bildschirm anlassen“, bindet die Schriften aus `Fonts/` ein.
- `Sturmbrecher/Speicher.swift`: legt den Stand als `sturmbrecher.json` in Application Support ab (Teil des iPhone-Backups).
- `SturmbrecherUITests`: prüft im Simulator, dass ein Eintrag einen Neustart übersteht. Läuft bei jedem Push über `.github/workflows/ios.yml`.

In `index.html` schaltet `NATIVE` in der iPhone-App die Notion-Hinweise und „Recovery Zone eintragen“ ab. Neue Lügen bekommen dort ein leeres Feld für die eigene Wahrheit.

## Noch nicht enthalten
- Übernahme der bisherigen Einträge aus dem Live-Artefakt: Die App startet leer.
- iCloud, Notion und Claude. Wege dafür stehen in `../docs/ios-vorbereitung.md`.
- Endgültiger Name und Bundle-ID. Vorläufig `io.github.lightcatcher77.sturmbrecher`. Die Bundle-ID vor der ersten Veröffentlichung festlegen, danach ist sie nicht mehr änderbar.
