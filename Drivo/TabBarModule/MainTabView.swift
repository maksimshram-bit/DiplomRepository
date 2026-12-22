import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Group {
                switch selectedTab {
                case 0: FeedView().transition(.opacity)
                case 1: FavoritesView(selectedTab: $selectedTab).transition(.opacity)
                case 2: PostAdView(selectedTab: $selectedTab).transition(.opacity)
                case 3: ChatListView().transition(.opacity)
                case 4: ProfileView().transition(.opacity)
                default: FeedView().transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.25), value: selectedTab)
        }
        .safeAreaInset(edge: .bottom) {
            CustomTabBar(selectedTab: $selectedTab, onPlusTap: {} )
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("GoToPostAd"))) { _ in
            withAnimation(.easeInOut(duration: 0.25)) { selectedTab = 2 }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("GoToFeed"))) { _ in
            withAnimation(.easeInOut(duration: 0.25)) { selectedTab = 0 }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("GoToProfile"))) { _ in
            withAnimation(.easeInOut(duration: 0.25)) { selectedTab = 4 }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SwitchToSearchTab"))) { _ in
            withAnimation(.easeInOut(duration: 0.25)) { selectedTab = 0 }
        }
        .preferredColorScheme(.light)
    }
}
