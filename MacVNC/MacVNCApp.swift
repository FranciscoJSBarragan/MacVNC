import SwiftUI

@main
struct MacVNCApp: App {
    @State private var store = HostStore()

    var body: some Scene {
        MenuBarExtra("MacVNC", systemImage: "display") {
            MenuContentView(store: store)
        }

        Window("Equipos", id: "hosts-manager") {
            HostManagerView(store: store)
                .frame(minWidth: 520, minHeight: 360)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 560, height: 400)
    }
}
