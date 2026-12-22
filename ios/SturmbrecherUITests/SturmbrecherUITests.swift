import XCTest

/// Läuft einmal durch die App und prüft, dass Einträge einen Neustart überstehen.
final class SturmbrecherUITests: XCTestCase {
    @MainActor
    func testEintragBleibtNachNeustart() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        foto("1-Einfuehrung")
        tippe(app, "Überspringen")
        XCTAssertTrue(app.buttons["Ich spüre einen Urge"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Recovery Zone eintragen"].exists)
        foto("2-Start")

        tippe(app, "Mein Plan")
        let feld = app.textFields.firstMatch
        XCTAssertTrue(feld.waitForExistence(timeout: 10))
        feld.tap()
        feld.typeText("Testpunkt")
        tippe(app, "Hinzufügen")
        XCTAssertTrue(app.buttons["Testpunkt"].waitForExistence(timeout: 10), app.debugDescription)
        foto("3-Plan")

        app.terminate()
        app.launch()
        tippe(app, "Mein Plan")
        XCTAssertTrue(app.buttons["Testpunkt"].waitForExistence(timeout: 10), app.debugDescription)
    }

    @MainActor
    private func tippe(_ app: XCUIApplication, _ name: String) {
        let knopf = app.buttons[name]
        XCTAssertTrue(knopf.waitForExistence(timeout: 20), "Knopf fehlt: \(name)")
        knopf.tap()
    }

    @MainActor
    private func foto(_ name: String) {
        let anhang = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        anhang.name = name
        anhang.lifetime = .keepAlways
        add(anhang)
    }
}
