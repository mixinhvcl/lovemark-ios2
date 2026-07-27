import SwiftUI
import FirebaseAuth
import FirebaseDatabase

enum ProfileState: Equatable {
    case idle
    case loading
    case success(String)
    case error(String)
}

class ProfileViewModel: ObservableObject {
    private var auth: Auth { Auth.auth() }
    private var db: DatabaseReference { Database.database().reference() }
    
    @Published var profileState: ProfileState = .idle
    @Published var nickname: String = ""
    @Published var email: String = ""
    @Published var friendCode: String = ""
    @Published var avatarUrl: String = ""
    @Published var archivedMemories: [MarkerData] = []
    @Published var pastConnections: [PastConnection] = []
    
    init() {
        loadProfile()
    }
    
    func loadProfile() {
        guard let user = auth.currentUser else { return }
        self.email = user.email ?? ""
        
        db.child("users").child(user.uid).observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            if !snapshot.exists() {
                let code = self.generateFriendCode()
                let userMap: [String: Any] = [
                    "uid": user.uid,
                    "email": user.email ?? "",
                    "nickname": "Người dùng mới",
                    "friendCode": code,
                    "partnerId": ""
                ]
                self.db.child("users").child(user.uid).setValue(userMap)
                DispatchQueue.main.async {
                    self.nickname = "Người dùng mới"
                    self.friendCode = code
                }
                return
            }
            
            let name = snapshot.childSnapshot(forPath: "nickname").value as? String ?? ""
            let avatar = snapshot.childSnapshot(forPath: "avatarUrl").value as? String ?? ""
            var code = snapshot.childSnapshot(forPath: "friendCode").value as? String
            if code == nil || code!.isEmpty {
                code = self.generateFriendCode()
                self.db.child("users").child(user.uid).child("friendCode").setValue(code)
            }
            
            var pastList: [PastConnection] = []
            if let pastDict = snapshot.childSnapshot(forPath: "pastConnections").value as? [String: [String: Any]] {
                for (_, val) in pastDict {
                    pastList.append(PastConnection(from: val))
                }
            }
            
            var archList: [MarkerData] = []
            if let memDict = snapshot.childSnapshot(forPath: "memories").value as? [String: [String: Any]] {
                for (_, val) in memDict {
                    let m = MarkerData(from: val)
                    // Nếu là kỷ niệm của các đối tác cũ thì tính là archived
                    archList.append(m)
                }
            }
            
            DispatchQueue.main.async {
                self.nickname = name
                self.avatarUrl = avatar
                self.friendCode = code ?? ""
                self.pastConnections = pastList.sorted(by: { $0.disconnectTime > $1.disconnectTime })
                self.archivedMemories = archList
            }
        }
    }
    
    private func generateFriendCode() -> String {
        let chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).compactMap { _ in chars.randomElement() })
    }
    
    func updateAvatar(image: UIImage) {
        guard let uid = auth.currentUser?.uid else { return }
        self.profileState = .loading
        
        ImgBBService.shared.uploadImage(image: image) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let urlString):
                self.db.child("users").child(uid).child("avatarUrl").setValue(urlString) { error, _ in
                    DispatchQueue.main.async {
                        if let error = error {
                            self.profileState = .error(error.localizedDescription)
                        } else {
                            self.profileState = .success("Cập nhật ảnh đại diện thành công")
                        }
                    }
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.profileState = .error("Lỗi tải ảnh: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func updateNickname(newName: String) {
        guard let uid = auth.currentUser?.uid else { return }
        if newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            self.profileState = .error("Tên hiển thị không được để trống")
            return
        }
        self.profileState = .loading
        db.child("users").child(uid).child("nickname").setValue(newName) { [weak self] error, _ in
            DispatchQueue.main.async {
                if let error = error {
                    self?.profileState = .error(error.localizedDescription)
                } else {
                    self?.profileState = .success("Cập nhật tên hiển thị thành công")
                }
            }
        }
    }
    
    func deleteAccountPermanent(password: String, completion: @escaping () -> Void) {
        guard let user = auth.currentUser, let email = user.email else { return }
        self.profileState = .loading
        
        let credential = EmailAuthProvider.credential(withEmail: email, password: password)
        user.reauthenticate(with: credential) { [weak self] _, error in
            guard let self = self else { return }
            if let error = error {
                DispatchQueue.main.async {
                    self.profileState = .error("Mật khẩu không chính xác: \(error.localizedDescription)")
                }
                return
            }
            
            let uid = user.uid
            self.db.child("users").child(uid).removeValue { _, _ in
                user.delete { error in
                    DispatchQueue.main.async {
                        if let error = error {
                            self.profileState = .error(error.localizedDescription)
                        } else {
                            self.profileState = .success("Đã xóa tài khoản vĩnh viễn")
                            completion()
                        }
                    }
                }
            }
        }
    }
    
    func resetState() {
        self.profileState = .idle
    }
}
