import SwiftUI
import VolumeDialCore

@main
struct VolumeDialApp: App {
    @StateObject private var controller = VolumeController()

    var body: some Scene {
        MenuBarExtra {
            ContentView(controller: controller)
        } label: {
            Label("\(controller.currentVolume)%", systemImage: "speaker.wave.2.fill")
        }
        .menuBarExtraStyle(.window)
    }
}
