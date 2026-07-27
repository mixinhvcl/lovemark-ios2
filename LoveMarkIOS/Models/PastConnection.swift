import Foundation

struct PastConnection: Codable, Identifiable, Equatable {
    var id: String = ""
    var partnerId: String = ""
    var partnerName: String = ""
    var partnerCode: String = ""
    var disconnectTime: Int64 = 0
    var memories: [String: MarkerData] = [:]
    
    init(from dictionary: [String: Any]) {
        self.id = dictionary["id"] as? String ?? ""
        self.partnerId = dictionary["partnerId"] as? String ?? ""
        self.partnerName = dictionary["partnerName"] as? String ?? ""
        self.partnerCode = dictionary["partnerCode"] as? String ?? ""
        self.disconnectTime = dictionary["disconnectTime"] as? Int64 ?? (dictionary["disconnectTime"] as? Int)?.int64Value ?? 0
        
        if let memoriesDict = dictionary["memories"] as? [String: [String: Any]] {
            var parsedMemories: [String: MarkerData] = [:]
            for (key, val) in memoriesDict {
                parsedMemories[key] = MarkerData(from: val)
            }
            self.memories = parsedMemories
        }
    }
    
    init(id: String = "", partnerId: String = "", partnerName: String = "", partnerCode: String = "", disconnectTime: Int64 = 0, memories: [String: MarkerData] = [:]) {
        self.id = id
        self.partnerId = partnerId
        self.partnerName = partnerName
        self.partnerCode = partnerCode
        self.disconnectTime = disconnectTime
        self.memories = memories
    }
    
    func toDictionary() -> [String: Any] {
        var memoriesDict: [String: Any] = [:]
        for (key, val) in memories {
            memoriesDict[key] = val.toDictionary()
        }
        return [
            "id": id,
            "partnerId": partnerId,
            "partnerName": partnerName,
            "partnerCode": partnerCode,
            "disconnectTime": disconnectTime,
            "memories": memoriesDict
        ]
    }
}
