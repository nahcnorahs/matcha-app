import SwiftUI

@Observable
class SearchViewModel {
    var cityQuery = ""
    var results: [SpotWithAggregate] = []
    var isLoading = false
    var errorMessage: String?

    private let discovery = SpotDiscoveryService()
    private let supabase = SupabaseService.shared

    func search() async {
        let query = cityQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let spots = try await discovery.discoverSpots(city: query)
            let ids = spots.map { $0.id }
            let aggregates = try await supabase.fetchAggregates(spotIds: ids)
            let aggMap = Dictionary(uniqueKeysWithValues: aggregates.map { ($0.spotId, $0) })
            results = spots.map { SpotWithAggregate(spot: $0, aggregate: aggMap[$0.id]) }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
