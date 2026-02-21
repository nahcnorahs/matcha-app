import Foundation

struct AppUser: Codable, Identifiable {
    let id: UUID
    var username: String
    var avatarUrl: String?
    var city: String?
    var tasteProfile: [String]
    let createdAt: Date

    static let tasteTags = [
        "umami-forward", "sweet", "milky", "strong ceremonial",
        "light & grassy", "earthy", "creamy", "lightly sweetened"
    ]
}
