import Foundation

struct Host: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var address: String
    var username: String
    var quality: Int
    var virtualDisplays: Int
    var port: Int?

    init(
        id: UUID = UUID(),
        name: String,
        address: String,
        username: String = "",
        quality: Int = 5,
        virtualDisplays: Int = 1,
        port: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.username = username
        self.quality = quality
        self.virtualDisplays = virtualDisplays
        self.port = port
    }

    static func blank() -> Host {
        Host(name: "", address: "", username: "", quality: 5, virtualDisplays: 1)
    }
}
