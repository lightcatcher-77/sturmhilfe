# Sturmbrecher auf iOS: Vorbereitung vor Xcode

Stand 01.12.2026. Ziel: Die App läuft als echte iPhone-App, Daten liegen lokal auf dem Gerät, später optional in iCloud.

## Empfohlener Weg
Eine schlanke native Hülle (SwiftUI mit `WKWebView`), die `index.html` aus dem App-Bundle lädt. Der bestehende Code bleibt eine Datei und wird nicht neu geschrieben. Eine native Neuentwicklung lohnt sich erst, wenn die Hülle an Grenzen stößt.

## Was in der iOS-App wegfällt
Die App nutzt im Claude-Artefakt `window.claude.use(...)` für Konto-Speicher, Notion und Claude (Wahrheiten erzeugen). In einer eigenen iOS-App gibt es das nicht. Der Code prüft das schon (`if (window.claude && claude.use)`), die App läuft also ohne. Konkret fehlen dann:
- Konto-Sicherung (`db`/`user`): ersetzt durch lokale Daten, später iCloud.
- Notion: Recovery Zone, Verlauf aus Notion, Ereignisse, Lügen aus der Gedanken-Statistik. Die Lügen fallen auf `LIE_TRUTHS` zurück.
- Wahrheiten von Claude (`sample`): neue Lügen bekommen erst einmal keine automatische Wahrheit, man schreibt sie selbst. Wie Claude trotzdem eingebunden werden kann, steht unten unter „Claude trotzdem zwischenschalten“.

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

## Claude trotzdem zwischenschalten
Das geht auf zwei Wegen: kostenlos über die Claude-App und einen Kurzbefehl (Variante 0) oder über die offizielle Claude-API (`api.anthropic.com/v1/messages`, Varianten A und B) statt über `claude.use('sample')`. Die App braucht dafür nur eine einzige Stelle: Heute ruft `trGen(lie)` die Fähigkeit `sample` auf. Diese Stelle wird gegen einen Aufruf über die JS-Brücke getauscht, der Prompt aus `trGen` bleibt. `trBox`, `trSave`, `DB.genTruths` und `nSetTruth` (Wahrheit nach Notion) bleiben unverändert. Ohne Netz oder ohne Schlüssel fällt die App wie heute auf `LIE_TRUTHS` und eigene Eingabe zurück.

**Variante 0: kostenlos über die Claude-App und einen Kurzbefehl (wenig Fingertipps)**
Statt der API nutzt die App deine Claude-App auf dem iPhone, also dein bestehendes Konto. Es fallen keine API-Kosten an, die Anfragen zählen aber zu den Nutzungsgrenzen deines Abos.

So funktioniert es:
- Einmal einrichten: In der Kurzbefehle-App einen Kurzbefehl „Sturmbrecher Wahrheit“ anlegen. Er besteht aus einer Aktion: „Ask Claude“ mit der Kurzbefehl-Eingabe als Text. Die Claude-App bietet diese Aktion an (ab iOS 18).
- In Sturmbrecher: Ein Knopf „Wahrheit von Claude“ baut den fertigen Prompt (Lüge, Zustand, Auslöser, wie heute in `trGen`) und ruft den Kurzbefehl auf: `shortcuts://x-callback-url/run-shortcut?name=Sturmbrecher%20Wahrheit&input=text&text=<Prompt>&x-success=sturmbrecher://wahrheit`.
- Der Kurzbefehl fragt Claude und gibt die Antwort über `x-success` direkt an Sturmbrecher zurück. Die Hülle fängt `sturmbrecher://wahrheit?result=…` ab und füllt das Feld in `trBox`. Ab da läuft alles wie heute: Wahrheit lesen, bearbeiten, speichern, nach Notion.

Fingertipps:
- Mit der iOS-Hülle (eigenes URL-Schema): 1 Tipp auf „Wahrheit von Claude“, dann warten, die App springt mit der Wahrheit zurück. Danach wie heute „Speichern“. Beim ersten Lauf fragt iOS einmal, ob der Kurzbefehl Sturmbrecher öffnen darf.
- Ohne Hülle (Live-Artefakt oder Webseite im Safari): Ein Rücksprung mit Daten geht dort nicht. Der Kurzbefehl kopiert die Antwort in die Zwischenablage und öffnet die Seite wieder, dann 1 Tipp auf „Einfügen“. Insgesamt etwa 2 bis 3 Tipps, weil iOS beim Einfügen um Erlaubnis fragt.
- Zum Vergleich, ganz von Hand (Prompt kopieren, Claude-App öffnen, einfügen, senden, Antwort kopieren, zurück, einfügen): etwa 7 Tipps.

Was ich geprüft habe und was offen ist:
- Die Aktion „Ask Claude“ und das Verketten in Kurzbefehlen beschreibt Anthropic in der Hilfe („Using Claude App Intents, Shortcuts, and Widgets on iOS“). Dort steht, dass man Antworten weiterverarbeiten kann. Ausdrücklich steht nicht da, dass die Antwort als Text-Ausgabe kommt. Das muss einmal auf dem iPhone ausprobiert werden, bevor man baut (5 Minuten, ohne Code).
- „Ask Claude“ nutzt das Standard-Modell der Claude-App, ein Modell kann man nicht wählen. Nutzungsgrenzen gelten wie im Chat.
- Ein Link, der die Claude-App mit vorausgefülltem Prompt öffnet, ist nur für Claude Code dokumentiert (`claude://code/new?q=…`, braucht Claude-Code-Zugang, füllt nur vor, sendet nicht, kein Rücksprung). Für normale Chats ist kein Link mit vorausgefülltem Prompt dokumentiert. Darauf würde ich nicht bauen, der Kurzbefehl ist der bessere Weg.
- Das x-callback-url-Verfahren der Kurzbefehle-App ist von Apple dokumentiert. `shortcuts://` nutzt die App heute schon, in der Hülle müssen diese Links nur nach außen geöffnet werden (siehe unten).
- Datenschutz: Die Lüge geht an Claude wie bei einem normalen Chat in deinem Konto. Es landet ein neuer Chat in deinem Claude-Verlauf, sofern die Aktion Chats speichert (ebenfalls beim Test prüfen).
- Für andere Nutzer geht das genauso, jeder mit eigener Claude-App und eigenem Kurzbefehl. Die App kann den Kurzbefehl als iCloud-Link zum Hinzufügen anbieten. Ohne Claude-App fällt der Knopf weg.
- Aufwand: klein, etwa ein halber Arbeitstag in der Hülle (Knopf, URL-Schema, Rücksprung). Kein Server, kein Schlüssel.

**Variante A: nur für dich (eigener API-Schlüssel)**
- In der Claude Console (console.anthropic.com) ein Konto anlegen, Guthaben aufladen und einen API-Schlüssel erzeugen. Das ist getrennt vom Claude-Abo, die API wird nach Verbrauch abgerechnet.
- Den Schlüssel einmal in der App eintragen. Er liegt im iOS-Schlüsselbund (Keychain), nie in `localStorage`, nie im Code und nie im Repo.
- Der Aufruf läuft im nativen Teil (`URLSession`), nicht per `fetch` aus der `WKWebView`. So kommt der Schlüssel nie in den JavaScript-Teil.
- In der Console ein monatliches Ausgabenlimit setzen, dann kann ein Fehler nie teuer werden.
- Aufwand: klein, etwa ein halber bis ganzer Arbeitstag. Teilt sich die Brücke und die Schlüsselbund-Logik mit Notion Variante A, beides zusammen ist günstiger als einzeln.

**Kosten (Preisliste Stand November 2026, vor dem Bau nochmal prüfen)**
- Eine Wahrheit braucht grob 300 bis 500 Eingabe-Tokens (Prompt plus Lüge) und 100 bis 200 Ausgabe-Tokens.
- Claude Haiku 5.5 (0,10 $ je Million Eingabe-Tokens, 0,50 $ je Million Ausgabe-Tokens): etwa 0,01 Cent pro Wahrheit, also rund 1 $ für 10.000 Wahrheiten. Für kurze, warme Sätze reicht das meist.
- Claude Sonnet 5.5 (2 $ / 10 $): etwa 0,2 bis 0,3 Cent pro Wahrheit, also rund 25 Cent für 100 Wahrheiten. Sinnvoll, wenn die Haiku-Texte zu flach wirken.
- Bei einer Person, die ab und zu eine neue Lüge anlegt, liegen die Kosten praktisch bei null. Vorschlag: mit Haiku starten, ein paar echte Lügen testen und nur wechseln, wenn die Qualität nicht passt.

**Variante B: für andere Nutzer (eigener kleiner Server)**
- Ein API-Schlüssel darf nie in eine App, die man weitergibt. Aus einer App-Datei lässt er sich auslesen, und dann zahlt man für fremde Nutzung.
- Stattdessen ein kleiner Server (z. B. eine Serverless-Funktion), der den Schlüssel hält. Die App schickt nur die Lüge, der Server ruft Claude auf und gibt die Wahrheit zurück. Der Server legt Prompt und Modell fest, damit er nicht als freier Chat missbraucht werden kann.
- Schutz: Begrenzung pro Gerät (z. B. 20 Wahrheiten am Tag), Apple App Attest, damit nur die echte App den Server erreicht, und ein hartes Monatslimit in der Console.
- Wenn Notion Variante B kommt, kann derselbe Server beides übernehmen (Notion-Login und Claude). Dann gibt es nur einen Server zu betreiben.
- Aufwand: etwa zwei bis vier Arbeitstage samt Server, Limits und App Attest, dazu laufender Betrieb. Die Claude-Kosten trägst dann du, oder es braucht ein Abo-Modell in der App.

**Datenschutz**
- Die Texte der Lügen gehen an Anthropic. Das ist persönlich (Gedanken in schwachen Momenten). Für dich allein ist das eine bewusste Entscheidung, bei Weitergabe braucht es einen klaren Hinweis vor dem ersten Aufruf, eine Einwilligung, eine Datenschutzerklärung und ehrliche App-Store-Angaben („Nutzerinhalte werden zur Verarbeitung übermittelt“).
- Die Funktion bleibt freiwillig und abschaltbar. Die App funktioniert ohne sie vollständig.

**Empfehlung:** Zuerst Variante 0 (kostenlos, ein Tipp mit der Hülle). Vorher einmal auf dem iPhone testen, ob „Ask Claude“ die Antwort an den nächsten Schritt weitergibt. Variante A (eigener API-Schlüssel, Haiku 5.5, Monatslimit z. B. 5 $) nur, wenn dir der Weg über die Claude-App zu langsam ist oder ein festes Modell wichtig wird, dann zusammen mit Notion Variante A. Variante B erst, wenn die App an andere geht und Variante 0 dort nicht reicht, dann ein gemeinsamer Server für Claude und Notion.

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
