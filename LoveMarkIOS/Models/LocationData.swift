import Foundation
import CoreLocation

struct LocationData: Codable, Equatable {
    var latitude: Double = 0.0
    var longitude: Double = 0.0
    var timestamp: Int64 = 0
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    // Khởi tạo từ dictionary của Firebase
    init(from dictionary: [String: Any]) {
        self.latitude = dictionary["latitude"] as? Double ?? 0.0
        self.longitude = dictionary["longitude"] as? Double ?? 0.0
        self.timestamp = dictionary["timestamp"] as? Int64 ?? (dictionary["timestamp"] as? Int)?.int64Value ?? 0
    }
    
    init(latitude: Double = 0.0, longitude: Double = 0.0, timestamp: Int64 = 0) {
        self.latitude = latitude
        self.longitude = longitude
        self.timestamp = timestamp
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "latitude": latitude,
            "longitude": longitude,
            "timestamp": timestamp
        ]
    }
}

extension Int {
    var int64Value: Int64 {
        return Int64(self)
    }
}
