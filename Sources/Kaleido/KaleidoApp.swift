import SwiftUI

@main
struct KaleidoApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            Tab("Gallery", systemImage: "square.grid.2x2.fill", value: 0) { GalleryScreen() }
            Tab("Controls", systemImage: "slider.horizontal.3", value: 1) { ControlsScreen() }
            Tab("Charts", systemImage: "chart.xyaxis.line", value: 2) { ChartsScreen() }
            Tab("Motion", systemImage: "sparkles", value: 3) { MotionScreen() }
            Tab("Lists", systemImage: "list.bullet.rectangle", value: 4) { ListsScreen() }
        }
    }
}
