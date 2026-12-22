// Läuft in der iOS-App vor index.html. WebView.swift setzt vorher window.STURMBRECHER_NATIVE = { stand: <JSON-Text oder null> }.
(function () {
  var K = 'sturmhilfe.v1';
  function ruf(art, daten) { return webkit.messageHandlers.sturm.postMessage(Object.assign({ art: art }, daten)); }
  function ts(json) { try { return JSON.parse(json).ts || 0; } catch (e) { return -1; } }

  // Der neuere Stand gewinnt: die Datei der App oder der Browser-Speicher.
  var datei = STURMBRECHER_NATIVE.stand, web = localStorage.getItem(K);
  if (datei !== null && ts(datei) >= 0 && (web === null || ts(datei) > ts(web))) localStorage.setItem(K, datei);
  else if (web !== null && ts(web) > (datei === null ? -1 : ts(datei))) ruf('sichern', { text: web });

  // Jedes Speichern der Seite landet zusätzlich in der Datei.
  var setItem = Storage.prototype.setItem;
  Storage.prototype.setItem = function (k, v) {
    if (k === K) ruf('sichern', { text: String(v) }).catch(function (e) { console.error('Sichern fehlgeschlagen', e); });
    return setItem.apply(this, arguments);
  };

  // Diese Browser-Funktionen gibt es bei lokal geladenen Seiten nicht verlässlich.
  function ersetze(name, wert) { Object.defineProperty(navigator, name, { value: wert, configurable: true }); }
  ersetze('clipboard', { writeText: function (t) { return ruf('kopieren', { text: String(t) }); } });
  ersetze('share', function (d) { return ruf('teilen', { text: d.text || '' }); });
  ersetze('wakeLock', { request: function () {
    return ruf('wach', { an: true }).then(function () { return { release: function () { return ruf('wach', { an: false }); } }; });
  } });

  var style = document.createElement('style');
  style.textContent =
    "@font-face { font-family: 'Instrument Sans'; font-weight: 400 600; src: url(InstrumentSans.woff2) format('woff2'); }" +
    "@font-face { font-family: 'Newsreader'; font-weight: 400 500; src: url(Newsreader.woff2) format('woff2'); }" +
    "@font-face { font-family: 'Newsreader'; font-style: italic; font-weight: 400; src: url(Newsreader-Italic.woff2) format('woff2'); }" +
    // Kopfzeile unter Uhr und Kamera halten, auch beim Scrollen.
    '.top { position: sticky; top: 0; z-index: 4; background: var(--bg); padding-top: calc(14px + env(safe-area-inset-top, 0px)) !important; }' +
    'html { -webkit-text-size-adjust: 100%; } body { -webkit-touch-callout: none; }';
  document.documentElement.appendChild(style);
})();
