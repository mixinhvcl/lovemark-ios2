import Foundation
import CoreLocation

struct MarkerData: Codable, Identifiable, Equatable {
    var id: String = ""
    var latitude: Double = 0.0
    var longitude: Double = 0.0
    var imageUrl: String = ""
    var message: String = ""
    var creatorId: String = ""
    var timestamp: Int64 = 0
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    init(from dictionary: [String: Any]) {
        self.id = dictionary["id"] as? String ?? ""
        self.latitude = dictionary["latitude"] as? Double ?? 0.0
        self.longitude = dictionary["longitude"] as? Double ?? 0.0
        self.imageUrl = dictionary["imageUrl"] as? String ?? ""
        self.message = dictionary["message"] as? String ?? ""
        self.creatorId = dictionary["creatorId"] as? String ?? ""
        self.timestamp = dictionary["timestamp"] as? Int64 ?? (dictionary["timestamp"] as? Int)?.int64Value ?? 0
    }
    
    init(id: String = "", latitude: Double = 0.0, longitude: Double = 0.0, imageUrl: String = "", message: String = "", creatorId: String = "", timestamp: Int64 = 0) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.imageUrl = imageUrl
        self.message = message
        self.creatorId = creatorId
        self.timestamp = timestamp
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "latitude": latitude,
            "longitude": longitude,
            "imageUrl": imageUrl,
            "message": message,
            "creatorId": creatorId,
            "timestamp": timestamp
        ]
    }
}
