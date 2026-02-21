import Foundation
import CoreLocation

struct Spot: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var address: String?
    var city: String
    var lat: Double
    var lng: Double
    var googlePlaceId: String?
    var foursquareId: String?
    var submittedBy: UUID?
    var verified: Bool
    var socialUrl: String?
    var lastRefreshedAt: Date?
    let createdAt: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }

    var isPendingReview: Bool { !verified }

    var needsRefresh: Bool {
        guard let lastRefreshed = lastRefreshedAt else { return true }
        return Date().timeIntervalSince(lastRefreshed) > 30 * 24 * 3600
    }

    static func == (lhs: Spot, rhs: Spot) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
