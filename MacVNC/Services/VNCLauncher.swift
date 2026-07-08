import AppKit
import Foundation

enum VNCLauncher {
    @discardableResult
    static func connect(to host: Host) -> Bool {
        guard let url = makeURL(for: host) else {
            NSLog("MacVNC: URL VNC inválida para \(host.name)")
            return false
        }
        return NSWorkspace.shared.open(url)
    }

    static func makeURL(for host: Host) -> URL? {
        let address = host.address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else { return nil }

        var hostPart = address
        if let port = host.port, (1...65535).contains(port) {
            hostPart = "\(address):\(port)"
        }

        let user = host.username.trimmingCharacters(in: .whitespacesAndNewlines)
        let authority: String
        if user.isEmpty {
            authority = hostPart
        } else {
            let encodedUser = user.addingPercentEncoding(withAllowedCharacters: .urlUserAllowed) ?? user
            authority = "\(encodedUser)@\(hostPart)"
        }

        let quality = min(max(host.quality, 1), 5)
        var query = "quality=\(quality)"
        let displays = max(host.virtualDisplays, 0)
        if displays > 0 {
            query += "&numVirtualDisplays=\(displays)"
        }

        return URL(string: "vnc://\(authority)?\(query)")
    }
}
