import Foundation

struct Review: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let spotId: String
    var drinkName: String?
    var priceRating: Int?
    var tasteRating: Int?
    var presentationRating: Int?
    var tasteTags: [String]
    var notes: String?
    var photoUrls: [String]
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case spotId = "spot_id"
        case drinkName = "drink_name"
        case priceRating = "price_rating"
        case tasteRating = "taste_rating"
        case presentationRating = "presentation_rating"
        case tasteTags = "taste_tags"
        case notes
        case photoUrls = "photo_urls"
        case createdAt = "created_at"
    }
}

struct NewReview: Encodable {
    let userId: UUID
    let spotId: String
    let drinkName: String?
    let priceRating: Int?
    let tasteRating: Int?
    let presentationRating: Int?
    let tasteTags: [String]
    let notes: String?
    let photoUrls: [String]

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case spotId = "spot_id"
        case drinkName = "drink_name"
        case priceRating = "price_rating"
        case tasteRating = "taste_rating"
        case presentationRating = "presentation_rating"
        case tasteTags = "taste_tags"
        case notes
        case photoUrls = "photo_urls"
    }
}
