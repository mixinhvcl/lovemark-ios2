import SwiftUI
import FirebaseAuth
import FirebaseDatabase
import Combine

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @AppStorage("isDarkMode") var isDarkMode: Bool = false {
        didSet {
            objectWillChange.send()
        }
    }
    
    @AppStorage("themeColorHex") var themeColorHex: String = "#FFD1DC" {
        didSet {
            objectWillChange.send()
        }
    }
    
    var colorScheme: ColorScheme? {
        isDarkMode ? .dark : .light
    }
    
    var themeColor: Color {
        Color(hex: themeColorHex)
    }
    
    func toggleTheme() {
        isDarkMode.toggle()
    }
    
    func setThemeColor(hex: String) {
        self.themeColorHex = hex
        if let uid = Auth.auth().currentUser?.uid {
            Database.database().reference().child("users").child(uid).child("themeColor").setValue(hex)
        }
    }
}
