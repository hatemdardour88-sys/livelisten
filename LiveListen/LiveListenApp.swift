import SwiftUI

@main
struct LiveListenApp: App {
    @StateObject private var audioMonitor = AudioMonitor()
    @AppStorage("liveListenAppearance") private var appearance = "dark"

    private var preferredScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "system": return nil
        default: return .dark
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioMonitor)
                .preferredColorScheme(preferredScheme)
        }
    }
}
