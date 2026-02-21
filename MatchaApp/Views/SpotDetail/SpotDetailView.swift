import SwiftUI

struct SpotDetailView: View {
    let spot: Spot
    @Binding var showLogSheet: Bool
    @Binding var prefilledSpot: Spot?
    @State private var vm = SpotDetailViewModel()
    @Environment(AppState.self) var appState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(spot.name)
                                    .font(.matchaTitle)
                                    .foregroundStyle(Color.clayBrown)
                                Text(spot.address ?? spot.city)
                                    .font(.matchaBody)
                                    .foregroundStyle(Color.stoneGrey)
                            }
                            Spacer()
                            if spot.isPendingReview {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Community submitted")
                                        .font(.matchaCaption)
                                    Text("Pending review")
                                        .font(.matchaCaption)
                                }
                                .foregroundStyle(Color.stoneGrey)
                            }
                        }

                        if let agg = vm.aggregate {
                            HStack(spacing: 8) {
                                RatingChip(label: "Taste", value: agg.avgTaste, color: .tasteChip)
                                RatingChip(label: "Price", value: agg.avgPrice, color: .priceChip)
                                RatingChip(label: "Vibe", value: agg.avgPresentation, color: .presentationChip)
                                Spacer()
                                Text("\(agg.reviewCount) review\(agg.reviewCount == 1 ? "" : "s")")
                                    .font(.matchaCaption)
                                    .foregroundStyle(Color.stoneGrey)
                            }
                        }

                        if let socialUrl = spot.socialUrl, let url = URL(string: socialUrl) {
                            Link(destination: url) {
                                Label("View on social", systemImage: "link")
                                    .font(.matchaCaption)
                                    .foregroundStyle(Color.matchaOlive)
                            }
                        }
                    }
                    .padding(20)

                    Divider()
                        .padding(.horizontal, 20)

                    // Reviews
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reviews")
                            .font(.matchaHeadline)
                            .foregroundStyle(Color.clayBrown)
                            .padding(.horizontal, 20)
                            .padding(.top, 20)

                        if vm.isLoading {
                            ProgressView().tint(Color.matchaOlive)
                                .padding(20)
                        } else if vm.reviews.isEmpty {
                            Text("No reviews yet — be the first!")
                                .font(.matchaBody)
                                .foregroundStyle(Color.stoneGrey)
                                .padding(.horizontal, 20)
                        } else {
                            ForEach(vm.reviews) { review in
                                ReviewRow(review: review)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            .background(Color.screenBackground)

            // Pre-filled + button
            Button {
                prefilledSpot = spot
                showLogSheet = true
                dismiss()
            } label: {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.matchaOlive)
                    .clipShape(Circle())
                    .shadow(color: Color.shadowColor, radius: 8, x: 0, y: 4)
            }
            .padding(24)
        }
        .task { await vm.load(spot: spot) }
    }
}

struct ReviewRow: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                if let taste = review.tasteRating {
                    RatingChip(label: "Taste", value: Double(taste), color: .tasteChip)
                }
                if let price = review.priceRating {
                    RatingChip(label: "Price", value: Double(price), color: .priceChip)
                }
                if let pres = review.presentationRating {
                    RatingChip(label: "Vibe", value: Double(pres), color: .presentationChip)
                }
            }
            if let drink = review.drinkName, !drink.isEmpty {
                Text(drink)
                    .font(.matchaHeadline)
                    .foregroundStyle(Color.clayBrown)
            }
            if let notes = review.notes, !notes.isEmpty {
                Text(notes)
                    .font(.matchaBody)
                    .foregroundStyle(Color.clayBrown)
            }
            if !review.tasteTags.isEmpty {
                Text(review.tasteTags.joined(separator: " · "))
                    .font(.matchaCaption)
                    .foregroundStyle(Color.stoneGrey)
            }
        }
        .padding(16)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.shadowColor, radius: 4, x: 0, y: 2)
    }
}
