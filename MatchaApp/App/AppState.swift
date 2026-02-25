import SwiftUI
import Supabase

@Observable
class AppState {
    var currentUser: AppUser?
    var isLoading = true

    var isAuthenticated: Bool { currentUser != nil }
    var needsOnboarding: Bool {
        guard let user = currentUser else { return false }
        return user.tasteProfile.isEmpty
    }

    func listenToAuthChanges() async {
        for await (event, session) in await SupabaseService.shared.client.auth.authStateChanges {
            switch event {
            case .signedIn:
                if let authUser = session?.user {
                    if let profile = try? await SupabaseService.shared.fetchUser(id: authUser.id) {
                        currentUser = profile
                    } else {
                        // No profile row yet — create a minimal one
                        let fallback = AppUser(
                            id: authUser.id,
                            username: authUser.email?.components(separatedBy: "@").first ?? "user",
                            tasteProfile: [],
                            createdAt: Date()
                        )
                        try? await SupabaseService.shared.upsertUser(fallback)
                        currentUser = fallback
                    }
                }
            case .signedOut:
                currentUser = nil
            default:
                break
            }
            isLoading = false
        }
    }
}
