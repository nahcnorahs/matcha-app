import SwiftUI

@Observable
class SpotDetailViewModel {
    var reviews: [Review] = []
    var aggregate: SpotAggregate?
    var isSaved = false
    var isLoading = false

    private let supabase = SupabaseService.shared

    func load(spot: Spot) async {
        isLoading = true
        defer { isLoading = false }
        async let reviewsTask = supabase.fetchReviews(spotId: spot.id)
        async let aggTask = supabase.fetchAggregates(spotIds: [spot.id])
        reviews = (try? await reviewsTask) ?? []
        aggregate = (try? await aggTask)?.first
    }

    func toggleSave(spotId: String, userId: UUID) async {
        isSaved.toggle()
        try? await supabase.toggleSave(userId: userId, spotId: spotId)
    }
}
