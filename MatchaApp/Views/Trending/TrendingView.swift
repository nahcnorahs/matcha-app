import SwiftUI

struct TrendingView: View {
    @Binding var showLogSheet: Bool
    @Binding var prefilledSpot: Spot?
    @State private var vm = TrendingViewModel()
    @State private var selectedSpot: Spot?

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Trending")
                    .font(.matchaTitle)
                    .foregroundStyle(Color.clayBrown)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 56)
                    .padding(.bottom, 16)

                if vm.isLoading {
                    Spacer()
                    ProgressView().tint(Color.matchaOlive)
                    Spacer()
                } else if vm.spots.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "flame")
                            .font(.largeTitle)
                            .foregroundStyle(Color.stoneGrey)
                        Text("No trending spots yet")
                            .font(.matchaBody)
                            .foregroundStyle(Color.stoneGrey)
                        Text("Start logging drinks to see what's hot")
                            .font(.matchaCaption)
                            .foregroundStyle(Color.stoneGrey)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(vm.spots.enumerated()), id: \.element.spot.id) { index, item in
                                TrendingSpotCard(rank: index + 1, item: item) {
                                    selectedSpot = item.spot
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 120)
                    }
                }
            }

            FloatingPlusButton {
                prefilledSpot = nil
                showLogSheet = true
            }
        }
        .sheet(item: $selectedSpot) { spot in
            SpotDetailView(spot: spot, showLogSheet: $showLogSheet, prefilledSpot: $prefilledSpot)
        }
        .task { await vm.load() }
    }
}

struct TrendingSpotCard: View {
    let rank: Int
    let item: SpotWithAggregate
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Text("#\(rank)")
                    .font(.matchaStat)
                    .foregroundStyle(rank <= 3 ? Color.matchaOlive : Color.stoneGrey)
                    .frame(width: 44, alignment: .leading)

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.spot.name)
                        .font(.matchaHeadline)
                        .foregroundStyle(Color.clayBrown)
                        .lineLimit(1)
                    Text(item.spot.city)
                        .font(.matchaCaption)
                        .foregroundStyle(Color.stoneGrey)

                    if let agg = item.aggregate {
                        HStack(spacing: 6) {
                            RatingChip(label: "Taste", value: agg.avgTaste, color: .tasteChip)
                            RatingChip(label: "Price", value: agg.avgPrice, color: .priceChip)
                        }
                    }
                }

                Spacer()

                if item.spot.socialUrl != nil {
                    Image(systemName: "link")
                        .foregroundStyle(Color.stoneGrey)
                        .font(.caption)
                }
            }
            .padding(20)
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color.shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
