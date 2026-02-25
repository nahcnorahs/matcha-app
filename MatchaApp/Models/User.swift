import Foundation

struct AppUser: Codable, Identifiable {
    let id: UUID
    var username: String
    var avatarUrl: String?
    var city: String?
    var tasteProfile: [String]
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case avatarUrl = "avatar_url"
        case city
        case tasteProfile = "taste_profile"
        case createdAt = "created_at"
    }

    static let tasteTags = [
        "umami-forward", "sweet", "milky", "strong ceremonial",
        "light & grassy", "earthy", "creamy", "lightly sweetened"
    ]
}
