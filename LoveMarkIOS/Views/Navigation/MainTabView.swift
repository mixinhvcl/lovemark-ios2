import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var langManager: LanguageManager
    @State private var selectedTab: Int = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MapView()
                .tabItem {
                    Label(langManager.localizedString(for: "map_tab"), systemImage: "map.fill")
                }
                .tag(0)
            
            FriendView()
                .tabItem {
                    Label(langManager.localizedString(for: "friend_tab"), systemImage: "heart.text.square.fill")
                }
                .tag(1)
            
            ProfileView()
                .tabItem {
                    Label(langManager.localizedString(for: "profile_tab"), systemImage: "person.circle.fill")
                }
                .tag(2)
        }
        .accentColor(Color(hex: "#FF5E7E"))
    }
}
