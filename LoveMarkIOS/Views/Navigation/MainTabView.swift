import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var langManager: LanguageManager
    @State private var selectedTab: Int = 0
    
    var body: some View {
        MapView()
    }
}
