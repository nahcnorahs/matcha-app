import Foundation
import Supabase

@MainActor
class SupabaseService {
    static let shared = SupabaseService()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: Secrets.supabaseURL)!,
            supabaseKey: Secrets.supabaseAnonKey
        )
    }

    // MARK: - Spots

    func fetchNearbySpots(lat: Double, lng: Double, radiusKm: Double = 5) async throws -> [Spot] {
        try await client
            .rpc("spots_within_radius", params: ["lat": lat, "lng": lng, "radius_m": radiusKm * 1000])
            .execute()
            .value
    }

    func fetchSpots(city: String) async throws -> [Spot] {
        try await client
            .from("spots")
            .select()
            .eq("city", value: city)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func upsertSpot(_ spot: Spot) async throws {
        try await client
            .from("spots")
            .upsert(spot)
            .execute()
    }

    func fetchAggregates(spotIds: [String]) async throws -> [SpotAggregate] {
        guard !spotIds.isEmpty else { return [] }
        return try await client
            .from("spot_aggregates")
            .select()
            .in("spot_id", values: spotIds)
            .execute()
            .value
    }

    // MARK: - Reviews

    func fetchReviews(spotId: String) async throws -> [Review] {
        try await client
            .from("reviews")
            .select()
            .eq("spot_id", value: spotId)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func fetchUserReviews(userId: UUID) async throws -> [Review] {
        try await client
            .from("reviews")
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func submitReview(_ review: NewReview) async throws {
        try await client
            .from("reviews")
            .insert(review)
            .execute()
    }

    // MARK: - Saves

    func fetchSaves(userId: UUID) async throws -> [Spot] {
        let saves: [[String: String]] = try await client
            .from("saves")
            .select("spot_id")
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value

        let spotIds = saves.compactMap { $0["spot_id"] }
        guard !spotIds.isEmpty else { return [] }

        return try await client
            .from("spots")
            .select()
            .in("id", values: spotIds)
            .execute()
            .value
    }

    func toggleSave(userId: UUID, spotId: String) async throws {
        let existing: [[String: String]] = try await client
            .from("saves")
            .select()
            .eq("user_id", value: userId.uuidString)
            .eq("spot_id", value: spotId)
            .execute()
            .value

        if existing.isEmpty {
            try await client
                .from("saves")
                .insert(["user_id": userId.uuidString, "spot_id": spotId])
                .execute()
        } else {
            try await client
                .from("saves")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .eq("spot_id", value: spotId)
                .execute()
        }
    }

    // MARK: - Photo Upload

    func uploadPhoto(_ data: Data, reviewId: UUID) async throws -> String {
        let path = "reviews/\(reviewId.uuidString)/\(UUID().uuidString).jpg"
        try await client.storage
            .from("review-photos")
            .upload(path: path, file: data, options: FileOptions(contentType: "image/jpeg"))
        let url = try client.storage.from("review-photos").getPublicURL(path: path)
        return url.absoluteString
    }

    // MARK: - User Profile

    func fetchUser(id: UUID) async throws -> AppUser {
        try await client
            .from("users")
            .select()
            .eq("id", value: id.uuidString)
            .single()
            .execute()
            .value
    }

    func upsertUser(_ user: AppUser) async throws {
        try await client
            .from("users")
            .upsert(user)
            .execute()
    }
}
