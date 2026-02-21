import Foundation

// MARK: - Foursquare API Models

struct FoursquareLocation: Codable {
    let address: String?
    let locality: String?
    let lat: Double
    let lng: Double
}

struct FoursquareVenue: Codable {
    let fsqId: String
    let name: String
    let location: FoursquareLocation

    func toSpot() -> Spot {
        Spot(
            id: UUID().uuidString,
            name: name,
            address: location.address,
            city: location.locality ?? "",
            lat: location.lat,
            lng: location.lng,
            foursquareId: fsqId,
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
    private let baseURL = "https://api.foursquare.com/v3"
    private let apiKey = Secrets.foursquareAPIKey

    func searchMatcha(lat: Double, lng: Double, radius: Int = 5000) async throws -> [FoursquareVenue] {
        var components = URLComponents(string: "\(baseURL)/places/search")!
        components.queryItems = [
            .init(name: "query", value: "matcha"),
            .init(name: "ll", value: "\(lat),\(lng)"),
            .init(name: "radius", value: "\(radius)"),
            .init(name: "limit", value: "50"),
            .init(name: "categories", value: "13035")
        ]
        return try await performRequest(url: components.url!)
    }

    func searchMatcha(city: String) async throws -> [FoursquareVenue] {
        var components = URLComponents(string: "\(baseURL)/places/search")!
        components.queryItems = [
            .init(name: "query", value: "matcha"),
            .init(name: "near", value: city),
            .init(name: "limit", value: "50")
        ]
        return try await performRequest(url: components.url!)
    }

    private func performRequest(url: URL) async throws -> [FoursquareVenue] {
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(FoursquareResponse.self, from: data).results
    }
}
