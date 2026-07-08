import AppKit
import SwiftUI

struct MenuContentView: View {
    @Bindable var store: HostStore
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Group {
            if store.hosts.isEmpty {
                Text("Sin equipos")
                    .foregroundStyle(.secondary)
                Text("Añade uno en Gestionar equipos…")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            } else {
                ForEach(store.hosts) { host in
                    Button {
                        VNCLauncher.connect(to: host)
                    } label: {
                        HStack {
                            Text(host.name)
                            Spacer(minLength: 12)
                            Text(subtitle(for: host))
                                .foregroundStyle(.secondary)
                                .font(.caption)
                        }
                    }
                }
            }

            Divider()

            Button("Gestionar equipos…") {
                openWindow(id: "hosts-manager")
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("Salir de MacVNC") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }

    private func subtitle(for host: Host) -> String {
        let user = host.username.trimmingCharacters(in: .whitespacesAndNewlines)
        if user.isEmpty {
            return host.address
        }
        return "\(user)@\(host.address)"
    }
}
