import SwiftUI
import FirebaseAuth
import FirebaseDatabase

enum FriendState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}

class FriendViewModel: ObservableObject {
    private var auth: Auth { Auth.auth() }
    private var db: DatabaseReference { Database.database().reference() }
    
    @Published var friendState: FriendState = .idle
    @Published var myFriendCode: String = ""
    @Published var hasPartner: Bool = false
    @Published var partnerName: String = ""
    @Published var partnerCode: String = ""
    
    private var currentPartnerId: String? = nil
    private var currentMyName: String = ""
    private var partnerInfoHandle: DatabaseHandle? = nil
    private var listenedPartnerId: String? = nil
    
    init() {
        loadMyProfile()
    }
    
    func loadMyProfile() {
        guard let uid = auth.currentUser?.uid else { return }
        
        db.child("users").child(uid).child("friendCode").observe(.value) { [weak self] snapshot in
            var code = snapshot.value as? String ?? ""
            if code.isEmpty {
                code = self?.generateFriendCode() ?? ""
                self?.db.child("users").child(uid).child("friendCode").setValue(code)
            }
            DispatchQueue.main.async {
                self?.myFriendCode = code
            }
        }
        
        db.child("users").child(uid).child("nickname").observe(.value) { [weak self] snapshot in
            if let name = snapshot.value as? String {
                self?.currentMyName = name
            }
        }
        
        db.child("users").child(uid).child("partnerId").observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            let partnerId = snapshot.value as? String
            self.currentPartnerId = partnerId
            
            if let oldPid = self.listenedPartnerId, let handle = self.partnerInfoHandle {
                self.db.child("users").child(oldPid).removeObserver(withHandle: handle)
            }
            self.partnerInfoHandle = nil
            self.listenedPartnerId = nil
            
            DispatchQueue.main.async {
                if let pid = partnerId, !pid.isEmpty {
                    self.hasPartner = true
                    self.listenedPartnerId = pid
                    self.partnerInfoHandle = self.db.child("users").child(pid).observe(.value) { [weak self] pSnap in
                        let name = pSnap.childSnapshot(forPath: "nickname").value as? String ?? "Người ấy"
                        let code = pSnap.childSnapshot(forPath: "friendCode").value as? String ?? ""
                        DispatchQueue.main.async {
                            self?.partnerName = name.isEmpty ? "Người ấy" : name
                            self?.partnerCode = code
                        }
                    }
                } else {
                    self.hasPartner = false
                    self.partnerName = ""
                    self.partnerCode = ""
                }
            }
        }
    }
    
    func connectWithPartner(code: String) {
        guard let uid = auth.currentUser?.uid else { return }
        let cleanCode = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if cleanCode == myFriendCode {
            self.friendState = .error("Không thể kết nối với chính ID của bạn!")
            return
        }
        
        self.friendState = .loading
        db.child("users").queryOrdered(byChild: "friendCode").queryEqual(toValue: cleanCode).observeSingleEvent(of: .value) { [weak self] snapshot in
            guard let self = self else { return }
            
            if !snapshot.exists() {
                DispatchQueue.main.async {
                    self.friendState = .error("Mã ID không tồn tại!")
                }
                return
            }
            
            var targetPid: String? = nil
            for child in snapshot.children {
                if let childSnap = child as? DataSnapshot {
                    targetPid = childSnap.key
                    break
                }
            }
            
            guard let partnerId = targetPid else {
                DispatchQueue.main.async {
                    self.friendState = .error("Không tìm thấy người dùng phù hợp.")
                }
                return
            }
            
            // Cập nhật kết nối 2 chiều
            let updates: [String: Any] = [
                "users/\(uid)/partnerId": partnerId,
                "users/\(partnerId)/partnerId": uid
            ]
            
            self.db.updateChildValues(updates) { error, _ in
                DispatchQueue.main.async {
                    if let error = error {
                        self.friendState = .error(error.localizedDescription)
                    } else {
                        self.friendState = .success
                    }
                }
            }
        }
    }
    
    func disconnect() {
        guard let uid = auth.currentUser?.uid, let pid = currentPartnerId, !pid.isEmpty else { return }
        self.friendState = .loading
        
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let archiveId = UUID().uuidString
        let pastConn = PastConnection(id: archiveId, partnerId: pid, partnerName: partnerName, partnerCode: partnerCode, disconnectTime: now, memories: [:])
        
        let updates: [String: Any] = [
            "users/\(uid)/partnerId": "",
            "users/\(pid)/partnerId": "",
            "users/\(uid)/pastConnections/\(archiveId)": pastConn.toDictionary()
        ]
        
        db.updateChildValues(updates) { [weak self] error, _ in
            DispatchQueue.main.async {
                if let error = error {
                    self?.friendState = .error(error.localizedDescription)
                } else {
                    self?.friendState = .success
                }
            }
        }
    }
    
    private func generateFriendCode() -> String {
        let chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).compactMap { _ in chars.randomElement() })
    }
    
    func resetState() {
        self.friendState = .idle
    }
}
