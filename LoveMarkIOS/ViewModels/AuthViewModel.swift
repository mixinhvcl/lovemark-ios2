import SwiftUI
import FirebaseAuth
import FirebaseDatabase

enum AuthState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}

class AuthViewModel: ObservableObject {
    private var auth: Auth { Auth.auth() }
    private var db: DatabaseReference { Database.database().reference() }
    
    @Published var authState: AuthState = .idle
    @Published var isLoggedIn: Bool = false
    
    init() {
        checkCurrentUser()
    }
    
    func checkCurrentUser() {
        if let user = auth.currentUser {
            db.child("users").child(user.uid).observeSingleEvent(of: .value) { [weak self] snapshot in
                DispatchQueue.main.async {
                    if snapshot.exists() {
                        self?.authState = .success
                        self?.isLoggedIn = true
                    } else {
                        do {
                            try self?.auth.signOut()
                        } catch {}
                        self?.authState = .idle
                        self?.isLoggedIn = false
                    }
                }
            }
        } else {
            self.authState = .idle
            self.isLoggedIn = false
        }
    }
    
    func login(email: String, pass: String) {
        if email.isEmpty || pass.isEmpty {
            self.authState = .error("Vui lòng nhập đầy đủ thông tin")
            return
        }
        self.authState = .loading
        auth.signIn(withEmail: email, password: pass) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.authState = .error(error.localizedDescription)
                } else {
                    self?.authState = .success
                    self?.isLoggedIn = true
                }
            }
        }
    }
    
    func register(email: String, nickname: String, pass: String, confirmPass: String) {
        if email.isEmpty || nickname.isEmpty || pass.isEmpty || confirmPass.isEmpty {
            self.authState = .error("Vui lòng nhập đầy đủ thông tin")
            return
        }
        if pass.count < 8 {
            self.authState = .error("Mật khẩu phải có từ 8 ký tự trở lên")
            return
        }
        if pass != confirmPass {
            self.authState = .error("Mật khẩu xác nhận không khớp")
            return
        }
        self.authState = .loading
        auth.createUser(withEmail: email, password: pass) { [weak self] result, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let error = error {
                    self.authState = .error(error.localizedDescription)
                    return
                }
                
                guard let userId = result?.user.uid else { return }
                let friendCode = self.generateFriendCode()
                
                let userMap: [String: Any] = [
                    "uid": userId,
                    "email": email,
                    "nickname": nickname,
                    "friendCode": friendCode,
                    "partnerId": ""
                ]
                
                self.db.child("users").child(userId).setValue(userMap) { dbError, _ in
                    DispatchQueue.main.async {
                        if let dbError = dbError {
                            self.authState = .error(dbError.localizedDescription)
                        } else {
                            self.authState = .success
                            self.isLoggedIn = true
                        }
                    }
                }
            }
        }
    }
    
    private func generateFriendCode() -> String {
        let chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).compactMap { _ in chars.randomElement() })
    }
    
    func resetState() {
        self.authState = .idle
    }
    
    func logout() {
        do {
            try auth.signOut()
            DispatchQueue.main.async {
                self.isLoggedIn = false
                self.authState = .idle
            }
        } catch {
            print("Lỗi đăng xuất: \(error.localizedDescription)")
        }
    }
}
