import Foundation

struct SpotAggregate: Codable {
    let spotId: String
    var avgPrice: Double
    var avgTaste: Double
    var avgPresentation: Double
    var reviewCount: Int
    var trendingScore: Double
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case spotId = "spot_id"
        case avgPrice = "avg_price"
        case avgTaste = "avg_taste"
        case avgPresentation = "avg_presentation"
        case reviewCount = "review_count"
        case trendingScore = "trending_score"
        case updatedAt = "updated_at"
    }
}

struct SpotWithAggregate {
    let spot: Spot
    let aggregate: SpotAggregate?
    var recommendationScore: Double = 0
}
