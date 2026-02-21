import SwiftUI

@Observable
class ProfileViewModel {
    var reviews: [Review] = []
    var savedSpots: [Spot] = []
    var isLoading = false

    private let supabase = SupabaseService.shared

    func load(userId: UUID) async {
        isLoading = true
        defer { isLoading = false }
        async let reviewsTask = supabase.fetchUserReviews(userId: userId)
        async let savesTask = supabase.fetchSaves(userId: userId)
        reviews = (try? await reviewsTask) ?? []
        savedSpots = (try? await savesTask) ?? []
    }

    var citiesCount: Int {
        // Count unique spots logged (proxy for cities until we store city on review)
        Set(reviews.map { $0.spotId }).count
    }
}
