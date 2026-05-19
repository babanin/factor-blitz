import Foundation

struct PlayerProfile: Codable, Equatable {
    var name: String

    init(name: String = "") {
        self.name = name
    }

    var displayName: String {
        name
    }

    var isComplete: Bool {
        !name.isEmpty
    }

    static func normalized(name: String) -> PlayerProfile {
        PlayerProfile(name: name.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
