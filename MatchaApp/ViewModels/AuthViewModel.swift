import SwiftUI

@Observable
class AuthViewModel {
    var email = ""
    var password = ""
    var username = ""
    var errorMessage: String?
    var isLoading = false

    func signIn() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await SupabaseService.shared.client.auth.signIn(
                email: email,
                password: password
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await SupabaseService.shared.client.auth.signUp(
                email: email,
                password: password
            )
            if let userId = response.user?.id {
                let user = AppUser(
                    id: userId,
                    username: username,
                    tasteProfile: [],
                    createdAt: Date()
                )
                try await SupabaseService.shared.upsertUser(user)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
