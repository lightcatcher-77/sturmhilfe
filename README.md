# Sturmbrecher

Web-App für den Akutmoment bei einem Urge. Ablauf in drei Phasen (Erkennen, Verbinden, Antworten), gebaut aus dem Cheat Sheet in Obsidian (`Memory/Innere Arbeit/Cheat Sheet.md`) und dem Aufbau der Urge-Surfing-App aus der Bildschirmaufnahme.

## Dateien
- `index.html`: die komplette App in einer Datei, ohne Build.
- `ios/`: Xcode-Projekt für die iPhone-App, Anleitung in `ios/README.md`.
- `docs/ios-vorbereitung.md`: was vor Xcode zu klären ist (WKWebView-Hülle, lokale Daten, iCloud).
- `apple-touch-icon.png` (180 px, Home-Bildschirm-Icon), `icon-1024.png` (Vorlage ohne Rundung, iOS rundet selbst) und `icon.svg` (Quelle).

## Benutzung
- Über GitHub Pages öffnen (`https://lightcatcher-77.github.io/sturmhilfe/`), im Safari "Zum Home-Bildschirm" wählen. Deine Einträge (Warum, Plan, Verlauf) liegen nur im Browser dieses Geräts.
- `index.html` lässt sich auch direkt am Mac im Browser öffnen. Auf dem iPhone aus der Dateien-App speichert der Browser bei lokalen Dateien oft nicht.

## Inhalte aus dem Cheat Sheet
- Dorsal oder Fight Mode prüfen, passende Schritte, die drei Sätze
- Biochemie-Erinnerung (Dopamin, Dynorphin, präfrontaler Kortex)
- Sehen, Wollen, Nehmen (Jakobus 1,15)
- Welle reiten (20 bis 30 Minuten)
- Zu einem geliebten Menschen, zum Kreuz (Franz von Sales)
- Wenn ich gefallen bin: Scham, Christus, Rechenschaft, Mitgefühl

## Persönliche Übersicht
- Wird täglich vom Workflow `.github/workflows/pages.yml` gebaut (`tools/fetch_notion.py` liest Notion, `tools/build_uebersicht.py` erzeugt die Seite aus `tools/uebersicht_template.html`) und direkt auf GitHub Pages veröffentlicht. Die Seite selbst liegt nicht im Repo, ihr Pfad wird nirgends im Repo genannt.
- Benötigte Secrets: `NOTION_TOKEN` (Notion-Integration mit Leserechten auf beide Datenbanken) und `UEBERSICHT_PFAD`. In den Pages-Einstellungen muss als Quelle „GitHub Actions“ gewählt sein.
