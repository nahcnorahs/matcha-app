import Foundation

struct SpotAggregate: Codable {
    let spotId: String
    var avgPrice: Double
    var avgTaste: Double
    var avgPresentation: Double
    var reviewCount: Int
    var trendingScore: Double
    var updatedAt: Date
}

struct SpotWithAggregate {
    let spot: Spot
    let aggregate: SpotAggregate?
    var recommendationScore: Double = 0
}
