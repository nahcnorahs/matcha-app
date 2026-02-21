import Foundation

// MARK: - Google Places API Models

struct GoogleLocalizedText: Codable {
    let text: String
}

struct GooglePlaceDetails: Codable {
    let id: String
    let displayName: GoogleLocalizedText?
    let formattedAddress: String?
    let websiteUri: String?
}

// MARK: - Google Places Service (lazy enrichment fallback)

class GooglePlacesService {
    private let apiKey = Secrets.googlePlacesAPIKey
    private let baseURL = "https://places.googleapis.com/v1"

    func enrichSpot(_ spot: Spot) async throws -> Spot {
        guard let googleId = spot.googlePlaceId else { return spot }

        var request = URLRequest(url: URL(string: "\(baseURL)/places/\(googleId)")!)
        request.setValue(apiKey, forHTTPHeaderField: "X-Goog-Api-Key")
        request.setValue(
            "places.displayName,places.formattedAddress,places.websiteUri",
            forHTTPHeaderField: "X-Goog-FieldMask"
        )

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let details = try decoder.decode(GooglePlaceDetails.self, from: data)

        var enriched = spot
        enriched.name = details.displayName?.text ?? spot.name
        enriched.address = details.formattedAddress ?? spot.address
        enriched.socialUrl = details.websiteUri ?? spot.socialUrl
        enriched.lastRefreshedAt = Date()
        return enriched
    }
}
