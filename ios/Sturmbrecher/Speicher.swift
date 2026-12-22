import Foundation

/// Sichert den Datenstand der App (das JSON aus `localStorage`) als Datei in Application Support.
/// Die Datei ist Teil des iPhone-Backups und später die Grundlage für iCloud.
struct Speicher {
    private let datei: URL

    init() {
        let ordner = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        datei = ordner.appending(path: "sturmbrecher.json")
    }

    func laden() -> String? {
        try? String(contentsOf: datei, encoding: .utf8)
    }

    func sichern(_ json: String) throws {
        try Data(json.utf8).write(to: datei, options: .atomic)
    }
}
