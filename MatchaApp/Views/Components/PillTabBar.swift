import SwiftUI

enum AppTab: CaseIterable {
    case discover, search, trending, profile

    var icon: String {
        switch self {
        case .discover:  return "map"
        case .search:    return "magnifyingglass"
        case .trending:  return "flame"
        case .profile:   return "person"
        }
    }

    var label: String {
        switch self {
        case .discover:  return "Discover"
        case .search:    return "Search"
        case .trending:  return "Trending"
        case .profile:   return "Profile"
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab: AppTab = .discover
    @State private var showLogSheet = false
    @State private var prefilledSpot: Spot?

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .discover:
                    DiscoverView(showLogSheet: $showLogSheet, prefilledSpot: $prefilledSpot)
                case .search:
                    SearchView(showLogSheet: $showLogSheet, prefilledSpot: $prefilledSpot)
                case .trending:
                    TrendingView(showLogSheet: $showLogSheet, prefilledSpot: $prefilledSpot)
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            PillTabBarView(selected: $selectedTab)
        }
        .sheet(isPresented: $showLogSheet, onDismiss: { prefilledSpot = nil }) {
            LogSheetView(prefilledSpot: prefilledSpot)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct PillTabBarView: View {
    @Binding var selected: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button {
                    selected = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18))
                        Text(tab.label)
                            .font(.matchaCaption)
                    }
                    .foregroundStyle(selected == tab ? Color.matchaOlive : Color.stoneGrey)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.warmSand)
                .shadow(color: Color.shadowColor, radius: 12, x: 0, y: -4)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}
