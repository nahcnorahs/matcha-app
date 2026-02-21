import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) var appState
    @State private var selected: Set<String> = []
    @State private var isLoading = false

    var body: some View {
        ZStack {
            Color.warmSand.ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()

                VStack(spacing: 8) {
                    Text("What's your matcha style?")
                        .font(.matchaTitle)
                        .foregroundStyle(Color.clayBrown)
                        .multilineTextAlignment(.center)
                    Text("Pick up to 4 taste profiles")
                        .font(.matchaBody)
                        .foregroundStyle(Color.stoneGrey)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(AppUser.tasteTags, id: \.self) { tag in
                        TasteTagToggle(tag: tag, isSelected: selected.contains(tag)) {
                            if selected.contains(tag) {
                                selected.remove(tag)
                            } else if selected.count < 4 {
                                selected.insert(tag)
                            }
                        }
                    }
                }

                Spacer()

                Button {
                    Task { await saveProfile() }
                } label: {
                    Group {
                        if isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text(selected.isEmpty ? "Skip for now" : "Let's go")
                                .font(.matchaHeadline)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.matchaOlive)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(isLoading)
            }
            .padding(24)
        }
    }

    func saveProfile() async {
        guard var user = appState.currentUser else { return }
        isLoading = true
        user.tasteProfile = Array(selected)
        try? await SupabaseService.shared.upsertUser(user)
        appState.currentUser = user
        isLoading = false
    }
}

struct TasteTagToggle: View {
    let tag: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(tag)
                .font(.matchaCaption)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(isSelected ? Color.matchaOlive : Color.white.opacity(0.6))
                .foregroundStyle(isSelected ? .white : Color.clayBrown)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
}
