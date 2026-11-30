# Sturmhilfe

Web-App für den Akutmoment bei einem Urge. Ablauf in drei Phasen (Erkennen, Verbinden, Antworten), gebaut aus dem Cheat Sheet in Obsidian (`Memory/Innere Arbeit/Cheat Sheet.md`) und dem Aufbau der Urge-Surfing-App aus der Bildschirmaufnahme.

## Dateien
- `index.html`: die komplette App in einer Datei, ohne Build.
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

## Übersichtsseite für den Rechenschaftspartner
- `u/0b2fd134a6c639ab/index.html`: Momentaufnahme (noindex), erzeugt mit `tools/build_uebersicht.py` aus `tools/uebersicht_template.html` und zwei Notion-Abfragen (Ansichten „Verlauf“ und „Wie oft pro Gedanke“). Ablauf: `python3 tools/fetch_notion.py ORDNER` liest beide Datenbanken direkt per Notion-API (Zugangsschlüssel nur als Netzwerk-Secret der Umgebung, nicht im Repo), dann `python3 tools/build_uebersicht.py ORDNER/tage.json ORDNER/gedanken.json`, dann nach `main` pushen. Eine tägliche geplante Aufgabe macht das um 03:00 Uhr.
