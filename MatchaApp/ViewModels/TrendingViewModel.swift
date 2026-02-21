import SwiftUI

@Observable
class TrendingViewModel {
    var spots: [SpotWithAggregate] = []
    var isLoading = false

    private let supabase = SupabaseService.shared

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let aggregates: [SpotAggregate] = try await supabase.client
                .from("spot_aggregates")
                .select()
                .order("trending_score", ascending: false)
                .limit(30)
                .execute()
                .value

            guard !aggregates.isEmpty else { return }

            let ids = aggregates.map { $0.spotId }
            let allSpots: [Spot] = try await supabase.client
                .from("spots")
                .select()
                .in("id", values: ids)
                .execute()
                .value

            let spotMap = Dictionary(uniqueKeysWithValues: allSpots.map { ($0.id, $0) })
            let aggMap = Dictionary(uniqueKeysWithValues: aggregates.map { ($0.spotId, $0) })

            spots = ids.compactMap { id -> SpotWithAggregate? in
                guard let spot = spotMap[id] else { return nil }
                return SpotWithAggregate(spot: spot, aggregate: aggMap[id])
            }
        } catch {
            spots = []
        }
    }
}
