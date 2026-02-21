import SwiftUI
import PhotosUI

@Observable
class LogViewModel {
    var prefilledSpot: Spot?
    var spotSearchQuery = ""
    var searchResults: [Spot] = []

    var drinkName = ""
    var priceRating = 0
    var tasteRating = 0
    var presentationRating = 0
    var selectedTags: Set<String> = []
    var notes = ""
    var selectedPhotoItems: [PhotosPickerItem] = []
    var photoData: [Data] = []

    var isLoading = false
    var didSubmit = false
    var errorMessage: String?

    var isValid: Bool {
        priceRating > 0 || tasteRating > 0 || presentationRating > 0
    }

    private let supabase = SupabaseService.shared
    private let discovery = SpotDiscoveryService()

    func searchSpots(query: String) async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }
        let spots = try? await discovery.discoverSpots(city: query)
        searchResults = spots ?? []
    }

    func buildReview(userId: UUID) -> NewReview {
        NewReview(
            userId: userId,
            spotId: prefilledSpot?.id ?? "",
            drinkName: drinkName.isEmpty ? nil : drinkName,
            priceRating: priceRating > 0 ? priceRating : nil,
            tasteRating: tasteRating > 0 ? tasteRating : nil,
            presentationRating: presentationRating > 0 ? presentationRating : nil,
            tasteTags: Array(selectedTags),
            notes: notes.isEmpty ? nil : notes,
            photoUrls: []
        )
    }

    func submit(userId: UUID) async {
        guard isValid, prefilledSpot != nil else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let reviewId = UUID()
            var urls: [String] = []
            for data in photoData {
                if let url = try? await supabase.uploadPhoto(data, reviewId: reviewId) {
                    urls.append(url)
                }
            }
            let base = buildReview(userId: userId)
            let finalReview = NewReview(
                userId: base.userId,
                spotId: base.spotId,
                drinkName: base.drinkName,
                priceRating: base.priceRating,
                tasteRating: base.tasteRating,
                presentationRating: base.presentationRating,
                tasteTags: base.tasteTags,
                notes: base.notes,
                photoUrls: urls
            )
            try await supabase.submitReview(finalReview)
            didSubmit = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadPhotoData() async {
        var loaded: [Data] = []
        for item in selectedPhotoItems {
            if let data = try? await item.loadTransferable(type: Data.self) {
                loaded.append(data)
            }
        }
        photoData = loaded
    }
}
