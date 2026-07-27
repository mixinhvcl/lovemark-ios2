import SwiftUI

enum PathStyle: String, Codable, CaseIterable {
    case solid = "SOLID"
    case heart = "HEART"
    case paw = "PAW"
    case star = "STAR"
    
    var displayName: String {
        switch self {
        case .solid: return "Nét liền"
        case .heart: return "Trái tim ❤️"
        case .paw: return "Chân chó 🐾"
        case .star: return "Ngôi sao ⭐"
        }
    }
}

struct PathSettings: Codable, Equatable {
    var colorHex: String = "#FFD1DC"
    var style: PathStyle = .solid
    
    var color: Color {
        Color(hex: colorHex)
    }
    
    init(colorHex: String = "#FFD1DC", style: PathStyle = .solid) {
        self.colorHex = colorHex
        self.style = style
    }
}

struct LocationPoint: Identifiable, Equatable {
    var id: String { key }
    let key: String
    let data: LocationData
}

struct PathSegment: Identifiable, Equatable {
    let id: String
    let points: [LocationPoint]
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 255, 209, 220) // Default Pink #FFD1DC
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
