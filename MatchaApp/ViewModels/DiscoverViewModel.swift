import SwiftUI
import CoreLocation

@Observable
class DiscoverViewModel {
    var spots: [SpotWithAggregate] = []
    var isLoading = false
    var showMap = false
    var errorMessage: String?

    private let discovery = SpotDiscoveryService()
    private let supabase = SupabaseService.shared

    func load(location: CLLocation?, userProfile: [String]) async {
        isLoading = true
        defer { isLoading = false }
        do {
            var rawSpots: [Spot]
            if let loc = location {
                rawSpots = try await discovery.discoverNearby(
                    lat: loc.coordinate.latitude,
                    lng: loc.coordinate.longitude
                )
            } else {
                rawSpots = []
            }

            let ids = rawSpots.map { $0.id }
            let aggregates = try await supabase.fetchAggregates(spotIds: ids)
            let aggMap = Dictionary(uniqueKeysWithValues: aggregates.map { ($0.spotId, $0) })

            let scored = rawSpots.map { spot -> SpotWithAggregate in
                let agg = aggMap[spot.id]
                let score = recommendationScore(
                    tasteMatch: tasteMatch(userProfile: userProfile, reviewTagSets: []),
                    trendingScore: normalize(agg?.trendingScore ?? 0),
                    proximityScore: 1.0
                )
                var item = SpotWithAggregate(spot: spot, aggregate: agg)
                item.recommendationScore = score
                return item
            }

            spots = scored.sorted { $0.recommendationScore > $1.recommendationScore }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func recommendationScore(tasteMatch: Double, trendingScore: Double, proximityScore: Double) -> Double {
        (tasteMatch * 0.5) + (trendingScore * 0.3) + (proximityScore * 0.2)
    }

    func tasteMatch(userProfile: [String], reviewTagSets: [[String]]) -> Double {
        guard !reviewTagSets.isEmpty else { return 0 }
        let userSet = Set(userProfile)
        let matchCount = reviewTagSets.filter { !Set($0).intersection(userSet).isEmpty }.count
        return Double(matchCount) / Double(reviewTagSets.count)
    }

    private func normalize(_ value: Double) -> Double {
        min(max(value / 100, 0), 1)
    }
}
