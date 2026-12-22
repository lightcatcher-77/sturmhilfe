import SwiftUI
import WebKit

/// Zeigt `index.html` aus dem App-Bundle und stellt der Seite die Gerätefunktionen aus `Bridge.js` bereit.
struct WebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let coordinator = context.coordinator
        let config = WKWebViewConfiguration()
        config.userContentController.addScriptMessageHandler(coordinator, contentWorld: .page, name: "sturm")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = coordinator
        webView.isOpaque = false
        webView.backgroundColor = UIColor(named: "Hintergrund")
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        #if DEBUG
        webView.isInspectable = true
        #endif

        coordinator.webView = webView
        coordinator.starten()
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandlerWithReply {
        weak var webView: WKWebView?
        private let speicher = Speicher()

        /// Sperrt alle Web-Anfragen der Seite (sonst würde sie Google Fonts laden) und lädt sie danach.
        func starten() {
            let regel = #"[{"trigger":{"url-filter":"^https?://"},"action":{"type":"block"}}]"#
            WKContentRuleListStore.default().compileContentRuleList(forIdentifier: "offline", encodedContentRuleList: regel) { [weak self] liste, _ in
                guard let self else { return }
                if let liste { self.webView?.configuration.userContentController.add(liste) }
                self.laden()
            }
        }

        private func laden() {
            guard let webView,
                  let seite = Bundle.main.url(forResource: "index", withExtension: "html"),
                  let bridge = Bundle.main.url(forResource: "Bridge", withExtension: "js"),
                  let skript = try? String(contentsOf: bridge, encoding: .utf8)
            else { return }

            let stand = (try? JSONEncoder().encode(speicher.laden())).flatMap { String(data: $0, encoding: .utf8) } ?? "null"
            let controller = webView.configuration.userContentController
            controller.removeAllUserScripts()
            controller.addUserScript(WKUserScript(
                source: "window.STURMBRECHER_NATIVE = { stand: \(stand) };\n\(skript)",
                injectionTime: .atDocumentStart, forMainFrameOnly: true))
            webView.loadFileURL(seite, allowingReadAccessTo: seite.deletingLastPathComponent())
        }

        // MARK: Aufrufe aus Bridge.js

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage,
                                   replyHandler: @escaping @MainActor (Any?, String?) -> Void) {
            guard let body = message.body as? [String: Any], let art = body["art"] as? String else {
                return replyHandler(nil, "Ungültiger Aufruf")
            }
            let text = body["text"] as? String ?? ""
            switch art {
            case "sichern":
                do {
                    try speicher.sichern(text)
                    replyHandler(true, nil)
                } catch {
                    replyHandler(nil, error.localizedDescription)
                }
            case "kopieren":
                UIPasteboard.general.string = text
                replyHandler(true, nil)
            case "teilen":
                teilen(text)
                replyHandler(true, nil)
            case "wach":
                UIApplication.shared.isIdleTimerDisabled = body["an"] as? Bool ?? false
                replyHandler(true, nil)
            default:
                replyHandler(nil, "Unbekannter Aufruf: \(art)")
            }
        }

        private func teilen(_ text: String) {
            guard let webView, let root = webView.window?.rootViewController else { return }
            let blatt = UIActivityViewController(activityItems: [text], applicationActivities: nil)
            blatt.popoverPresentationController?.sourceView = webView
            root.present(blatt, animated: true)
        }

        // MARK: Navigation

        /// Links wie `sms:`, `https://wa.me/` und `shortcuts://` öffnet iOS, die Seite selbst bleibt stehen.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url, !url.isFileURL, url.scheme != "about" else {
                return decisionHandler(.allow)
            }
            if action.navigationType == .linkActivated { UIApplication.shared.open(url) }
            decisionHandler(.cancel)
        }

        /// iOS beendet den Web-Prozess bei Speichermangel. Dann mit dem zuletzt gesicherten Stand neu laden.
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            UIApplication.shared.isIdleTimerDisabled = false
            laden()
        }
    }
}
