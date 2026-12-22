import SwiftUI

@main
struct SturmbrecherApp: App {
    var body: some Scene {
        WindowGroup {
            WebView()
                .ignoresSafeArea()
                .background(Color("Hintergrund").ignoresSafeArea())
                .preferredColorScheme(.dark)
        }
    }
}
