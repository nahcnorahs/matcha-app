import SwiftUI

struct DiscoverView: View {
    @Binding var showLogSheet: Bool
    @Binding var prefilledSpot: Spot?
    @State private var vm = DiscoverViewModel()
    @StateObject private var locationService = LocationService()
    @Environment(AppState.self) var appState
    @State private var selectedSpot: Spot?

    var body: some View {
        ZStack {
            Color.screenBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Nearby")
                        .font(.matchaTitle)
                        .foregroundStyle(Color.clayBrown)
                    Spacer()
                    Button {
                        vm.showMap.toggle()
                    } label: {
                        Image(systemName: vm.showMap ? "list.bullet" : "map")
                            .foregroundStyle(Color.matchaOlive)
                            .font(.title3)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 16)

                if vm.isLoading {
                    Spacer()
                    ProgressView().tint(Color.matchaOlive)
                    Spacer()
                } else if vm.showMap {
                    SpotMapView(spots: vm.spots.map(\.spot)) { spot in
                        selectedSpot = spot
                    }
                } else {
                    if vm.spots.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "location.slash")
                                .font(.largeTitle)
                                .foregroundStyle(Color.stoneGrey)
                            Text("No matcha spots found nearby")
                                .font(.matchaBody)
                                .foregroundStyle(Color.stoneGrey)
                            Text("Try searching a city instead")
                                .font(.matchaCaption)
                                .foregroundStyle(Color.stoneGrey)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(vm.spots, id: \.spot.id) { item in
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
            }

            FloatingPlusButton {
                prefilledSpot = nil
                showLogSheet = true
            }
        }
        .sheet(item: $selectedSpot) { spot in
            SpotDetailView(spot: spot, showLogSheet: $showLogSheet, prefilledSpot: $prefilledSpot)
        }
        .task {
            locationService.requestPermission()
            await vm.load(
                location: locationService.location,
                userProfile: appState.currentUser?.tasteProfile ?? []
            )
        }
    }
}
