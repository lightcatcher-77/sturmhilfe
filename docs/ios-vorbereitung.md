# Sturmbrecher auf iOS: Vorbereitung vor Xcode

Stand 01.12.2026. Ziel: Die App läuft als echte iPhone-App, Daten liegen lokal auf dem Gerät, später optional in iCloud.

## Empfohlener Weg
Eine schlanke native Hülle (SwiftUI mit `WKWebView`), die `index.html` aus dem App-Bundle lädt. Der bestehende Code bleibt eine Datei und wird nicht neu geschrieben. Eine native Neuentwicklung lohnt sich erst, wenn die Hülle an Grenzen stößt.

## Was in der iOS-App wegfällt
Die App nutzt im Claude-Artefakt `window.claude.use(...)` für Konto-Speicher, Notion und Claude (Wahrheiten erzeugen). In einer eigenen iOS-App gibt es das nicht. Der Code prüft das schon (`if (window.claude && claude.use)`), die App läuft also ohne. Konkret fehlen dann:
- Konto-Sicherung (`db`/`user`): ersetzt durch lokale Daten, später iCloud.
- Notion: Recovery Zone, Verlauf aus Notion, Ereignisse, Lügen aus der Gedanken-Statistik. Die Lügen fallen auf `LIE_TRUTHS` zurück.
- Wahrheiten von Claude (`sample`): neue Lügen bekommen keine automatische Wahrheit, man schreibt sie selbst.

Offene Entscheidung: Notion-Knöpfe (z. B. „Recovery Zone eintragen“) in der iOS-App ausblenden oder vorerst lassen.

## Notion trotzdem verbinden
Das geht, über die offizielle Notion-API (`api.notion.com`) statt über Claude.

**Variante A: nur für dich (internes Notion-Integration-Token)**
- In Notion unter „Integrationen“ eine interne Integration anlegen, die betroffenen Datenbanken und Seiten (Recovery Zone, Ereignisse, Gedanken-Statistik, Warum und Plan) mit ihr teilen und das Token einmal in der App eintragen.
- Das Token liegt im iOS-Schlüsselbund (Keychain), nie in `localStorage` und nie im Code oder im Repo.
- Die Aufrufe macht der native Teil (`URLSession`) über eine JS-Brücke. Aus der `WKWebView` direkt mit `fetch` geht es nicht, weil die Notion-API keine Browser-Aufrufe erlaubt (CORS).
- Aufwand: mittel, grob zwei bis drei Arbeitstage. Die App spricht heute die Claude-Notion-Werkzeuge an (`notion-query-data-sources` mit gespeicherten Ansichten, `notion-update-page` mit `update_properties`, `notion-update-data-source` mit SQL-artigen Befehlen). Die REST-API hat andere Formate: Abfragen laufen über Filter und Sortierung statt über gespeicherte Ansichten, Eigenschaften werden als typisierte Objekte geschrieben, neue Auswahl-Optionen legt die API beim Schreiben selbst an. Die Notion-Funktionen in `index.html` (`nView`, `nToday`, `nLog`, `flushEv`, `flushLies`, `wpLoad`/`wpPush`, `zSave`, `nMarkFall`) brauchen deshalb eine Übersetzungsschicht. Der Rest der App bleibt.
- Vorteil: Die Offline-Warteschlangen (`DB.pend`, `DB.pendLies`) gibt es schon, Einträge ohne Netz werden später nachgeschickt.

**Variante B: für andere Nutzer (öffentliche Integration mit OAuth)**
- Jede Person meldet sich mit ihrem eigenen Notion an. Für den Code-Tausch braucht Notion ein Client-Secret, das nicht in die App gehört. Also ist ein kleiner eigener Server nötig (z. B. eine Serverless-Funktion), der dauerhaft betrieben werden muss.
- Die Datenbank-IDs sind heute fest auf deine Notion-Datenbanken eingestellt. Andere bräuchten eine Notion-Vorlage zum Duplizieren und eine Auswahl der eigenen Datenbanken in der App.
- Aufwand: deutlich größer, eher ein bis zwei Wochen samt Server, Vorlage und Einrichtungs-Screens. Dazu kommen die Notion-Prüfung der öffentlichen Integration und laufende Wartung.

**Risiken und Datenschutz**
- Die Daten sind sehr persönlich (Rückfälle, Auslöser, Gedanken). Wer das Token hat, kann alle geteilten Seiten lesen und ändern. Deshalb gehört es in den Schlüsselbund und die Integration bekommt nur Zugriff auf die nötigen Seiten.
- Bei Weitergabe an andere: Die Daten landen bei Notion (USA). Im App Store braucht es dann eine Datenschutzerklärung und ehrliche Angaben zur Datennutzung, und bei Variante B läuft der Login über deinen Server. Notion muss optional bleiben, damit die App auch ohne Konto voll funktioniert.
- Änderungen an der Notion-API oder an deinen Datenbank-Spalten können die Verbindung brechen. Die App sollte Fehler zeigen und lokal weiterarbeiten, so wie heute schon.

**Empfehlung:** Zuerst die App ohne Notion auf das iPhone bringen, dann Variante A für dich nachrüsten. Variante B erst angehen, wenn die App wirklich an andere gehen soll.

## Daten lokal
- Heute: `localStorage` unter dem Schlüssel `sturmhilfe.v1` (nicht ändern). In einer `WKWebView` mit `WKWebsiteDataStore.default()` bleibt das erhalten.
- Robuster: Eine kleine Brücke (`WKScriptMessageHandler`), die das JSON zusätzlich als Datei in `Application Support` schreibt. Dann ist es Teil des iPhone-Backups und die Grundlage für iCloud.

## iCloud (später)
- Einfachste Variante: `NSUbiquitousKeyValueStore` (bis 1 MB). Das Datenobjekt ist klein (ein Eintrag im Verlauf sind etwa 200 Byte), das reicht für Jahre.
- Zusammenführen: Die Logik gibt es schon (`cloudMerge` in `index.html`), sie lässt sich für iCloud wiederverwenden.
- Braucht das bezahlte Apple Developer Program und die iCloud-Capability in Xcode.

## Was in der Datei angepasst werden muss
- Schriften: Google Fonts werden aus dem Netz geladen. Für Offline die beiden Schriften (Instrument Sans, Newsreader) ins Bundle legen und lokal einbinden.
- `jesus.jpg` und `apple-touch-icon.png` ins Bundle.
- Links `sms:`, `https://wa.me/` und `shortcuts://` müssen in der Hülle per `UIApplication.shared.open` geöffnet werden, sonst passiert in der `WKWebView` nichts.
- Teilen (`navigator.share`) funktioniert in neueren iOS-Versionen auch in der `WKWebView`, sonst greift „Nachricht kopieren“.

## Vor dem Xcode-Download erledigen
1. Apple-ID bereit. Für das eigene iPhone reicht der kostenlose Account (App läuft dann 7 Tage, danach neu installieren). Für TestFlight, App Store und iCloud braucht es das Developer Program (99 € im Jahr).
2. Bundle-ID festlegen, neutral und dauerhaft, z. B. `de.<dein-name>.sturmbrecher`. Der angezeigte Name kann sich später ändern, die Bundle-ID nicht.
3. Speicherplatz am Mac: Xcode mit iOS-Simulator braucht grob 30 bis 40 GB.
4. App-Icon: `icon-1024.png` liegt schon im Repo (ohne Rundung, iOS rundet selbst).
5. Datenschutz: Für die App-Store-Angaben gilt „keine Daten gesammelt“, solange alles lokal oder in deinem iCloud bleibt.

## Erster Schritt in Xcode (Vorschlag)
Neues iOS-Projekt (SwiftUI), `index.html` und Bilder ins Bundle, eine `WKWebView` als einzige Ansicht, Navigation-Delegate für externe Links. Danach auf dem eigenen iPhone testen, dann Speicher-Brücke und iCloud.
