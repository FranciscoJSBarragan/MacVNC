import SwiftUI

struct HostManagerView: View {
    @Bindable var store: HostStore
    @State private var selection: Host.ID?
    @State private var editorMode: EditorMode?
    @State private var draft = Host.blank()

    private enum EditorMode: Identifiable {
        case add
        case edit(Host)

        var id: String {
            switch self {
            case .add: return "add"
            case .edit(let host): return host.id.uuidString
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Table(store.hosts, selection: $selection) {
                TableColumn("Nombre") { host in
                    Text(host.name)
                }
                .width(min: 100, ideal: 140)

                TableColumn("Dirección") { host in
                    Text(host.address)
                        .font(.system(.body, design: .monospaced))
                }
                .width(min: 140, ideal: 180)

                TableColumn("Usuario") { host in
                    Text(host.username.isEmpty ? "—" : host.username)
                        .foregroundStyle(host.username.isEmpty ? .secondary : .primary)
                }
                .width(min: 80, ideal: 100)

                TableColumn("Calidad") { host in
                    Text("\(host.quality)")
                }
                .width(60)

                TableColumn("Displays") { host in
                    Text("\(host.virtualDisplays)")
                }
                .width(70)
            }
            .contextMenu(forSelectionType: Host.ID.self) { ids in
                if let id = ids.first, let host = store.host(id: id) {
                    Button("Conectar") {
                        VNCLauncher.connect(to: host)
                    }
                    Button("Editar…") {
                        draft = host
                        editorMode = .edit(host)
                    }
                    Divider()
                    Button("Eliminar", role: .destructive) {
                        store.delete(id: id)
                        if selection == id { selection = nil }
                    }
                }
            } primaryAction: { ids in
                if let id = ids.first, let host = store.host(id: id) {
                    VNCLauncher.connect(to: host)
                }
            }

            Divider()

            HStack {
                Button {
                    draft = Host.blank()
                    editorMode = .add
                } label: {
                    Label("Añadir", systemImage: "plus")
                }

                Button {
                    guard let id = selection, let host = store.host(id: id) else { return }
                    draft = host
                    editorMode = .edit(host)
                } label: {
                    Label("Editar", systemImage: "pencil")
                }
                .disabled(selection == nil)

                Button(role: .destructive) {
                    guard let id = selection else { return }
                    store.delete(id: id)
                    selection = nil
                } label: {
                    Label("Eliminar", systemImage: "trash")
                }
                .disabled(selection == nil)

                Spacer()

                Button("Conectar") {
                    guard let id = selection, let host = store.host(id: id) else { return }
                    VNCLauncher.connect(to: host)
                }
                .disabled(selection == nil)
                .keyboardShortcut(.defaultAction)
            }
            .padding(12)
        }
        .navigationTitle("Equipos MacVNC")
        .sheet(item: $editorMode) { mode in
            HostEditorView(
                host: $draft,
                title: {
                    switch mode {
                    case .add: return "Nuevo equipo"
                    case .edit: return "Editar equipo"
                    }
                }(),
                onCancel: { editorMode = nil },
                onSave: {
                    switch mode {
                    case .add:
                        var newHost = draft
                        newHost.id = UUID()
                        store.add(newHost)
                        selection = newHost.id
                    case .edit:
                        store.update(draft)
                        selection = draft.id
                    }
                    editorMode = nil
                }
            )
        }
    }
}
