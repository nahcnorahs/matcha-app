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
}
