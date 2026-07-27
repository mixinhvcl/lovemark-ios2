import SwiftUI
import CoreLocation
import FirebaseAuth
import FirebaseDatabase
import Combine

class MapViewModel: ObservableObject {
    private var auth: Auth { Auth.auth() }
    private var db: DatabaseReference { Database.database().reference() }
    
    @Published var myLocation: LocationData?
    @Published var myPathSegments: [PathSegment] = []
    @Published var myName: String = "Người dùng"
    @Published var myAvatarUrl: String = ""
    @Published var myPathSettings: PathSettings = PathSettings()
    
    @Published var partnerLocation: LocationData?
    @Published var partnerPathSegments: [PathSegment] = []
    @Published var partnerName: String = "Người ấy"
    @Published var partnerAvatarUrl: String = ""
    @Published var partnerPathSettings: PathSettings = PathSettings(colorHex: "#AEC6CF")
    @Published var hasPartner: Bool = false
    
    @Published var memories: [MarkerData] = []
    @Published var archivedMemories: [MarkerData] = []
    @Published var uploadStatus: String = ""
    
    private var currentPartnerId: String? = nil
    private var lastPartnerId: String? = nil
    private var partnerHandles: [DatabaseHandle] = []
    private var allRawMemories: [MarkerData] = []
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        if let uid = auth.currentUser?.uid {
            startListeningToLocations(uid: uid)
            loadPathSettings(uid: uid, isMe: true)
            loadMemories(myUid: uid)
            setupLocationServiceTracking(uid: uid)
        }
    }
    
    private func setupLocationServiceTracking(uid: String) {
        LocationTrackingService.shared.$currentLocation
            .compactMap { $0 }
            .sink { [weak self] clLocation in
                guard let self = self else { return }
                let now = Int64(Date().timeIntervalSince1970 * 1000)
                let locData = LocationData(latitude: clLocation.coordinate.latitude, longitude: clLocation.coordinate.longitude, timestamp: now)
                self.myLocation = locData
                
                // Gửi lên DB
                self.db.child("users").child(uid).child("location").setValue(locData.toDictionary())
                self.db.child("users").child(uid).child("path").childByAutoId().setValue(locData.toDictionary())
            }
            .store(in: &cancellables)
    }
    
    private func startListeningToLocations(uid: String) {
        db.child("users").child(uid).child("location").observe(.value) { [weak self] snapshot in
            if let dict = snapshot.value as? [String: Any] {
                self?.myLocation = LocationData(from: dict)
            }
        }
        
        db.child("users").child(uid).child("nickname").observe(.value) { [weak self] snapshot in
            if let name = snapshot.value as? String, !name.isEmpty {
                self?.myName = name
            }
        }
        
        db.child("users").child(uid).child("avatarUrl").observe(.value) { [weak self] snapshot in
            if let url = snapshot.value as? String {
                self?.myAvatarUrl = url
            }
        }
        
        db.child("users").child(uid).child("path").observe(.value) { [weak self] snapshot in
            var segments: [PathSegment] = []
            var currentPoints: [LocationPoint] = []
            var lastTime: Int64 = 0
            var segmentId = 0
            
            for child in snapshot.children {
                if let childSnap = child as? DataSnapshot, let dict = childSnap.value as? [String: Any] {
                    let loc = LocationData(from: dict)
                    let key = childSnap.key
                    
                    if lastTime > 0 && loc.timestamp - lastTime > 5 * 60 * 1000 {
                        if !currentPoints.isEmpty {
                            segments.append(PathSegment(id: "my_\(segmentId)", points: currentPoints))
                            segmentId += 1
                            currentPoints = []
                        }
                    }
                    currentPoints.append(LocationPoint(key: key, data: loc))
                    lastTime = loc.timestamp
                }
            }
            if !currentPoints.isEmpty {
                segments.append(PathSegment(id: "my_\(segmentId)", points: currentPoints))
            }
            DispatchQueue.main.async {
                self?.myPathSegments = segments
            }
        }
        
        db.child("users").child(uid).child("partnerId").observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            let partnerId = snapshot.value as? String
            self.currentPartnerId = partnerId
            self.hasPartner = (partnerId != nil && !partnerId!.isEmpty)
            
            self.removePartnerListeners()
            
            if let pid = partnerId, !pid.isEmpty {
                self.listenToPartnerLocation(partnerId: pid)
                self.loadPathSettings(uid: pid, isMe: false)
            } else {
                DispatchQueue.main.async {
                    self.partnerLocation = nil
                    self.partnerPathSegments = []
                    self.partnerName = "Người ấy"
                    self.partnerAvatarUrl = ""
                }
            }
            self.filterMemories()
        }
    }
    
    private func listenToPartnerLocation(partnerId: String) {
        self.lastPartnerId = partnerId
        
        let h1 = db.child("users").child(partnerId).child("location").observe(.value) { [weak self] snapshot in
            if let dict = snapshot.value as? [String: Any] {
                self?.partnerLocation = LocationData(from: dict)
            }
        }
        
        let h2 = db.child("users").child(partnerId).child("nickname").observe(.value) { [weak self] snapshot in
            if let name = snapshot.value as? String, !name.isEmpty {
                self?.partnerName = name
            }
        }
        
        let h3 = db.child("users").child(partnerId).child("avatarUrl").observe(.value) { [weak self] snapshot in
            if let url = snapshot.value as? String {
                self?.partnerAvatarUrl = url
            }
        }
        
        let h4 = db.child("users").child(partnerId).child("path").observe(.value) { [weak self] snapshot in
            var segments: [PathSegment] = []
            var currentPoints: [LocationPoint] = []
            var lastTime: Int64 = 0
            var segmentId = 0
            
            for child in snapshot.children {
                if let childSnap = child as? DataSnapshot, let dict = childSnap.value as? [String: Any] {
                    let loc = LocationData(from: dict)
                    let key = childSnap.key
                    
                    if lastTime > 0 && loc.timestamp - lastTime > 5 * 60 * 1000 {
                        if !currentPoints.isEmpty {
                            segments.append(PathSegment(id: "partner_\(segmentId)", points: currentPoints))
                            segmentId += 1
                            currentPoints = []
                        }
                    }
                    currentPoints.append(LocationPoint(key: key, data: loc))
                    lastTime = loc.timestamp
                }
            }
            if !currentPoints.isEmpty {
                segments.append(PathSegment(id: "partner_\(segmentId)", points: currentPoints))
            }
            DispatchQueue.main.async {
                self?.partnerPathSegments = segments
            }
        }
        
        partnerHandles = [h1, h2, h3, h4]
    }
    
    private func removePartnerListeners() {
        if let pid = lastPartnerId {
            for handle in partnerHandles {
                db.child("users").child(pid).removeObserver(withHandle: handle)
            }
        }
        partnerHandles = []
        lastPartnerId = nil
    }
    
    private func loadPathSettings(uid: String, isMe: Bool) {
        db.child("users").child(uid).child("pathSettings").observe(.value) { [weak self] snapshot in
            if let dict = snapshot.value as? [String: Any] {
                let colorHex = dict["colorHex"] as? String ?? (isMe ? "#FFD1DC" : "#AEC6CF")
                let styleStr = dict["style"] as? String ?? "SOLID"
                let style = PathStyle(rawValue: styleStr) ?? .solid
                let settings = PathSettings(colorHex: colorHex, style: style)
                DispatchQueue.main.async {
                    if isMe {
                        self?.myPathSettings = settings
                    } else {
                        self?.partnerPathSettings = settings
                    }
                }
            }
        }
    }
    
    func updatePathSettings(colorHex: String, style: PathStyle) {
        guard let uid = auth.currentUser?.uid else { return }
        let dict: [String: Any] = ["colorHex": colorHex, "style": style.rawValue]
        db.child("users").child(uid).child("pathSettings").setValue(dict)
    }
    
    func clearPathHistory() {
        guard let uid = auth.currentUser?.uid else { return }
        db.child("users").child(uid).child("path").removeValue()
    }
    
    func deletePathSegment(segment: PathSegment) {
        guard let uid = auth.currentUser?.uid else { return }
        var updates: [String: Any?] = [:]
        for point in segment.points {
            updates["/users/\(uid)/path/\(point.key)"] = nil
        }
        db.updateChildValues(updates as [AnyHashable: Any])
    }
    
    private func loadMemories(myUid: String) {
        db.child("users").child(myUid).child("memories").observe(.value) { [weak self] snapshot in
            var rawList: [MarkerData] = []
            for child in snapshot.children {
                if let childSnap = child as? DataSnapshot, let dict = childSnap.value as? [String: Any] {
                    rawList.append(MarkerData(from: dict))
                }
            }
            self?.allRawMemories = rawList
            self?.filterMemories()
        }
    }
    
    private func filterMemories() {
        guard let myUid = auth.currentUser?.uid else { return }
        var active: [MarkerData] = []
        var archived: [MarkerData] = []
        
        for memory in allRawMemories {
            if memory.creatorId == myUid || memory.creatorId == currentPartnerId {
                active.append(memory)
            } else {
                archived.append(memory)
            }
        }
        DispatchQueue.main.async {
            self.memories = active
            self.archivedMemories = archived
        }
    }
    
    func createMemory(image: UIImage, message: String, lat: Double, lng: Double, completion: @escaping (Bool) -> Void) {
        guard let uid = auth.currentUser?.uid else {
            completion(false)
            return
        }
        self.uploadStatus = "Đang tải ảnh lên ImgBB..."
        
        ImgBBService.shared.uploadImage(image: image) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let imageUrl):
                self.uploadStatus = "Đang lưu kỷ niệm vào Firebase..."
                let memoryId = UUID().uuidString
                let now = Int64(Date().timeIntervalSince1970 * 1000)
                let memory = MarkerData(id: memoryId, latitude: lat, longitude: lng, imageUrl: imageUrl, message: message, creatorId: uid, timestamp: now)
                
                var updates: [String: Any] = [
                    "/users/\(uid)/memories/\(memoryId)": memory.toDictionary()
                ]
                if let pid = self.currentPartnerId, !pid.isEmpty {
                    updates["/users/\(pid)/memories/\(memoryId)"] = memory.toDictionary()
                }
                
                self.db.updateChildValues(updates) { error, _ in
                    DispatchQueue.main.async {
                        if let error = error {
                            self.uploadStatus = "Lỗi: \(error.localizedDescription)"
                            completion(false)
                        } else {
                            self.uploadStatus = ""
                            completion(true)
                        }
                    }
                }
            case .failure(let error):
                self.uploadStatus = "Lỗi tải ảnh: \(error.localizedDescription)"
                completion(false)
            }
        }
    }
}
