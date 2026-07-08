import Foundation
import Observation

@Observable
final class HostStore {
    private(set) var hosts: [Host] = []

    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(fileURL: URL? = nil) {
        let defaultURL = Self.defaultFileURL()
        self.fileURL = fileURL ?? defaultURL
        self.encoder = JSONEncoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.decoder = JSONDecoder()
        load()
    }

    func load() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )

            guard FileManager.default.fileExists(atPath: fileURL.path) else {
                hosts = []
                save()
                return
            }

            let data = try Data(contentsOf: fileURL)
            hosts = try decoder.decode([Host].self, from: data)
        } catch {
            hosts = []
            NSLog("MacVNC: no se pudo cargar hosts.json — \(error.localizedDescription)")
        }
    }

    func save() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try encoder.encode(hosts)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            NSLog("MacVNC: no se pudo guardar hosts.json — \(error.localizedDescription)")
        }
    }

    func add(_ host: Host) {
        hosts.append(host)
        save()
    }

    func update(_ host: Host) {
        guard let index = hosts.firstIndex(where: { $0.id == host.id }) else { return }
        hosts[index] = host
        save()
    }

    func delete(id: UUID) {
        hosts.removeAll { $0.id == id }
        save()
    }

    func host(id: UUID) -> Host? {
        hosts.first { $0.id == id }
    }

    private static func defaultFileURL() -> URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return support
            .appendingPathComponent("MacVNC", isDirectory: true)
            .appendingPathComponent("hosts.json", isDirectory: false)
    }
}
