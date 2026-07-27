import SwiftUI
import Combine

class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @AppStorage("selectedLanguage") var currentLanguage: String = "vi" {
        didSet {
            objectWillChange.send()
        }
    }
    
    func changeLanguage(to lang: String) {
        currentLanguage = lang
    }
    
    func localizedString(for key: String) -> String {
        // Hỗ trợ từ điển đa ngôn ngữ cơ bản giữa Tiếng Việt và Tiếng Anh
        let translations: [String: [String: String]] = [
            "app_name": ["vi": "LoveMark", "en": "LoveMark"],
            "map_tab": ["vi": "Bản Đồ", "en": "Map"],
            "friend_tab": ["vi": "Kết Nối", "en": "Connect"],
            "profile_tab": ["vi": "Hồ Sơ", "en": "Profile"],
            "login": ["vi": "Đăng nhập", "en": "Login"],
            "register": ["vi": "Đăng ký", "en": "Register"],
            "logout": ["vi": "Đăng xuất", "en": "Logout"],
            "disconnect": ["vi": "Hủy kết nối hiện tại", "en": "Disconnect partner"],
            "delete_account": ["vi": "Xóa tài khoản", "en": "Delete Account"]
        ]
        
        return translations[key]?[currentLanguage] ?? key
    }
}
