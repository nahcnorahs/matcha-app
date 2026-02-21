import SwiftUI

struct SearchView: View {
    @Binding var showLogSheet: Bool
    @Binding var prefilledSpot: Spot?
    @State private var vm = SearchViewModel()
    @State private var selectedSpot: Spot?

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(spacing: 16) {
                    Text("Search")
                        .font(.matchaTitle)
                        .foregroundStyle(Color.clayBrown)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 56)

                    HStack(spacing: 10) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(Color.stoneGrey)
                            TextField("Search a city...", text: $vm.cityQuery)
                                .font(.matchaBody)
                                .foregroundStyle(Color.clayBrown)
                                .submitLabel(.search)
                                .onSubmit { Task { await vm.search() } }
                                .autocorrectionDisabled()
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)

                if vm.isLoading {
                    Spacer()
                    ProgressView().tint(Color.matchaOlive)
                    Spacer()
                } else if vm.results.isEmpty && !vm.cityQuery.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "cup.and.saucer")
                            .font(.largeTitle)
                            .foregroundStyle(Color.stoneGrey)
                        Text("No spots found in \(vm.cityQuery)")
                            .font(.matchaBody)
                            .foregroundStyle(Color.stoneGrey)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(vm.results, id: \.spot.id) { item in
                                SpotCard(spot: item.spot, aggregate: item.aggregate) {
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
    }
}
