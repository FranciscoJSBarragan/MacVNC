import SwiftUI

struct HostEditorView: View {
    @Binding var host: Host
    let title: String
    let onCancel: () -> Void
    let onSave: () -> Void

    @State private var portText: String = ""

    private var canSave: Bool {
        !host.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !host.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)

            Form {
                TextField("Nombre", text: $host.name)
                TextField("Dirección (IP o hostname)", text: $host.address)
                    .font(.system(.body, design: .monospaced))
                TextField("Usuario VNC (opcional)", text: $host.username)
                TextField("Puerto (opcional)", text: $portText)
                    .font(.system(.body, design: .monospaced))

                Stepper(value: $host.quality, in: 1...5) {
                    Text("Calidad: \(host.quality)")
                }

                Stepper(value: $host.virtualDisplays, in: 0...4) {
                    Text("Displays virtuales: \(host.virtualDisplays)")
                }
            }

            Text("La contraseña no se guarda aquí. Screen Sharing la pedirá la primera vez; márcala para el Llavero.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Spacer()
                Button("Cancelar", action: onCancel)
                    .keyboardShortcut(.cancelAction)
                Button("Guardar") {
                    applyPort()
                    onSave()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!canSave)
            }
        }
        .padding(20)
        .frame(width: 420)
        .onAppear {
            if let port = host.port {
                portText = String(port)
            } else {
                portText = ""
            }
        }
    }

    private func applyPort() {
        let trimmed = portText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            host.port = nil
        } else if let value = Int(trimmed), (1...65535).contains(value) {
            host.port = value
        } else {
            host.port = nil
        }
    }
}
