import Foundation

// MARK: - Spot Discovery Orchestrator
// Flow: Supabase cache first → Foursquare on miss → lazy Google enrichment for stale spots

class SpotDiscoveryService {
    private let supabase = SupabaseService.shared
    private let foursquare = FoursquareService()
    private let google = GooglePlacesService()

    // City-based discovery (used by Search tab)
    func discoverSpots(city: String) async throws -> [Spot] {
        // 1. Check Supabase cache
        let cached = try await supabase.fetchSpots(city: city)
        if !cached.isEmpty {
            Task { await refreshStaleSpots(cached) }
            return cached
        }

        // 2. Cache miss — call Foursquare
        let venues = try await foursquare.searchMatcha(city: city)
        let spots = venues.map { $0.toSpot() }

        // 3. Cache results in Supabase
        for spot in spots {
            try? await supabase.upsertSpot(spot)
        }

        return spots
    }

    // Proximity-based discovery (used by Discover tab)
    func discoverNearby(lat: Double, lng: Double) async throws -> [Spot] {
        // 1. Check Supabase cache
        let cached = try await supabase.fetchNearbySpots(lat: lat, lng: lng)
        if !cached.isEmpty {
            Task { await refreshStaleSpots(cached) }
            return cached
        }

        // 2. Cache miss — call Foursquare
        let venues = try await foursquare.searchMatcha(lat: lat, lng: lng)
        let spots = venues.map { $0.toSpot() }

        // 3. Cache results
        for spot in spots {
            try? await supabase.upsertSpot(spot)
        }

        return spots
    }

    // Background refresh of stale spots via Google Places (lazy enrichment)
    private func refreshStaleSpots(_ spots: [Spot]) async {
        for spot in spots where spot.needsRefresh {
            if let enriched = try? await google.enrichSpot(spot) {
                try? await supabase.upsertSpot(enriched)
            }
        }
    }
}
