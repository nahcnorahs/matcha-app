import SwiftUI

struct ProfileView: View {
    @Environment(AppState.self) var appState
    @State private var vm = ProfileViewModel()
    @State private var editingTasteProfile = false

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // MARK: Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(appState.currentUser?.username ?? "")
                                .font(.matchaTitle)
                                .foregroundStyle(Color.clayBrown)
                            if let city = appState.currentUser?.city {
                                Text(city)
                                    .font(.matchaBody)
                                    .foregroundStyle(Color.stoneGrey)
                            }
                        }
                        Spacer()
                        Button {
                            editingTasteProfile = true
                        } label: {
                            Image(systemName: "slider.horizontal.3")
                                .foregroundStyle(Color.matchaOlive)
                                .font(.title3)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 56)

                    // MARK: Stats
                    HStack(spacing: 0) {
                        StatCell(label: "Logged", value: "\(vm.reviews.count)")
                        Divider().frame(height: 40)
                        StatCell(label: "Saved", value: "\(vm.savedSpots.count)")
                        Divider().frame(height: 40)
                        StatCell(label: "Unique spots", value: "\(vm.citiesCount)")
                    }
                    .padding(.vertical, 20)
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: Color.shadowColor, radius: 6, x: 0, y: 3)
                    .padding(.horizontal, 20)

                    // MARK: Taste Profile
                    if let profile = appState.currentUser?.tasteProfile, !profile.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Your matcha style")
                                .font(.matchaHeadline)
                                .foregroundStyle(Color.clayBrown)
                                .padding(.horizontal, 20)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(profile, id: \.self) { tag in
                                        Text(tag)
                                            .font(.matchaCaption)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(Color.matchaOlive.opacity(0.15))
                                            .foregroundStyle(Color.matchaOlive)
                                            .clipShape(Capsule())
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }

                    // MARK: Recent Logs
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent logs")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                            .padding(.horizontal, 20)

                        if vm.isLoading {
                            ProgressView().tint(Color.matchaOlive)
                                .padding(.horizontal, 20)
                        } else if vm.reviews.isEmpty {
                            Text("No logs yet — start exploring!")
                                .font(.matchaBody)
                                .foregroundStyle(Color.stoneGrey)
                                .padding(.horizontal, 20)
                        } else {
                            ForEach(vm.reviews.prefix(10)) { review in
                                ReviewRow(review: review)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }

                    // MARK: Saved Spots
                    if !vm.savedSpots.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Saved spots")
                                .font(.matchaHeadline)
                                .foregroundStyle(Color.clayBrown)
                                .padding(.horizontal, 20)

                            ForEach(vm.savedSpots) { spot in
                                SpotCard(spot: spot, aggregate: nil)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                .padding(.bottom, 120)
            }
        }
        .sheet(isPresented: $editingTasteProfile) {
            OnboardingView()
        }
        .task {
            if let userId = appState.currentUser?.id {
                await vm.load(userId: userId)
            }
        }
    }
}

struct StatCell: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.matchaStat)
                .foregroundStyle(Color.clayBrown)
            Text(label)
                .font(.matchaCaption)
                .foregroundStyle(Color.stoneGrey)
        }
        .frame(maxWidth: .infinity)
    }
}
