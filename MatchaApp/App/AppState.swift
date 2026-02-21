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
                if let userId = session?.user.id {
                    currentUser = try? await SupabaseService.shared.fetchUser(id: userId)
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
