import SwiftUI
import FirebaseCore
import MapboxMaps

@main
struct LoveMarkApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var friendViewModel = FriendViewModel()
    @StateObject private var mapViewModel = MapViewModel()
    @StateObject private var profileViewModel = ProfileViewModel()
    @StateObject private var themeManager = ThemeManager.shared
    @StateObject private var languageManager = LanguageManager.shared

    init() {
        // Cấu hình Firebase
        FirebaseApp.configure()
        
        // Thiết lập Mapbox Access Token toàn cục
        MapboxOptions.accessToken = "pk.eyJ1IjoibWl4aW5oIiwiYSI6ImNtcnZycnVmZzAyNmUyenB4cWNsem9kajcifQ.A4EaYDmPAttgPz6nuummJw"
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(friendViewModel)
                .environmentObject(mapViewModel)
                .environmentObject(profileViewModel)
                .environmentObject(themeManager)
                .environmentObject(languageManager)
                .preferredColorScheme(themeManager.colorScheme)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authViewModel.isLoggedIn)
    }
}
