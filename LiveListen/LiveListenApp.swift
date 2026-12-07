import SwiftUI

@main
struct LiveListenApp: App {
    @StateObject private var audioMonitor = AudioMonitor()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioMonitor)
                .preferredColorScheme(.dark)
        }
    }
}
