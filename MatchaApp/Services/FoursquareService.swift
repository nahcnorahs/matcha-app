import Foundation

// MARK: - Foursquare API Models

struct FoursquareLocation: Codable {
    let address: String?
    let locality: String?
}

struct FoursquareVenue: Codable {
    let fsqPlaceId: String
    let name: String
    let location: FoursquareLocation
    let latitude: Double
    let longitude: Double

    func toSpot() -> Spot {
        Spot(
            id: UUID().uuidString,
            name: name,
            address: location.address,
            city: location.locality ?? "",
            lat: latitude,
            lng: longitude,
            foursquareId: fsqPlaceId,
            verified: true,
            lastRefreshedAt: Date(),
            createdAt: Date()
        )
    }
}

struct FoursquareResponse: Codable {
    let results: [FoursquareVenue]
}

// MARK: - Foursquare Service

class FoursquareService {
    private let baseURL = "https://places-api.foursquare.com"
    private let apiKey = Secrets.foursquareAPIKey

    private let fields = "fsq_place_id,name,location,latitude,longitude"

    func searchMatcha(lat: Double, lng: Double, radius: Int = 5000) async throws -> [FoursquareVenue] {
        var components = URLComponents(string: "\(baseURL)/places/search")!
        components.queryItems = [
            .init(name: "query", value: "matcha"),
            .init(name: "ll", value: "\(lat),\(lng)"),
            .init(name: "radius", value: "\(radius)"),
            .init(name: "limit", value: "50"),
            .init(name: "fields", value: fields)
        ]
        return try await performRequest(url: components.url!)
    }

    func searchMatcha(city: String) async throws -> [FoursquareVenue] {
        var components = URLComponents(string: "\(baseURL)/places/search")!
        components.queryItems = [
            .init(name: "query", value: "matcha"),
            .init(name: "near", value: city),
            .init(name: "limit", value: "50"),
            .init(name: "fields", value: fields)
        ]
        return try await performRequest(url: components.url!)
    }

    private func performRequest(url: URL) async throws -> [FoursquareVenue] {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("2025-06-17", forHTTPHeaderField: "X-Places-Api-Version")

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(FoursquareResponse.self, from: data).results
    }
}
