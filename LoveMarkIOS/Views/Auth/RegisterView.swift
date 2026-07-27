import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var langManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    @State private var email: String = ""
    @State private var nickname: String = ""
    @State private var pass: String = ""
    @State private var confirmPass: String = ""
    @State private var showErrorAlert: Bool = false
    @State private var errorMessage: String = ""
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#FFE6EE"), Color(hex: "#FFD1DC"), Color.white]),
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#FF5E7E"))
                            .padding(.top, 20)
                        
                        Text("Tạo Tài Khoản Mới")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#333333"))
                        
                        Text("Bắt đầu hành trình kết nối với người yêu thương")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Input Fields Card
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            TextField(langManager.localizedString(for: "email"), text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        .padding()
                        .background(Color.white.opacity(0.85))
                        .cornerRadius(12)
                        
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            TextField("Tên hiển thị (Nickname)", text: $nickname)
                        }
                        .padding()
                        .background(Color.white.opacity(0.85))
                        .cornerRadius(12)
                        
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            SecureField(langManager.localizedString(for: "password"), text: $pass)
                        }
                        .padding()
                        .background(Color.white.opacity(0.85))
                        .cornerRadius(12)
                        
                        HStack {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            SecureField("Xác nhận mật khẩu", text: $confirmPass)
                        }
                        .padding()
                        .background(Color.white.opacity(0.85))
                        .cornerRadius(12)
                        
                        // Register Button
                        Button(action: {
                            authViewModel.register(email: email, nickname: nickname, pass: pass, confirmPass: confirmPass)
                        }) {
                            HStack {
                                if case .loading = authViewModel.authState {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text(langManager.localizedString(for: "register"))
                                        .font(.headline)
                                        .fontWeight(.bold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(gradient: Gradient(colors: [Color(hex: "#FF5E7E"), Color(hex: "#FF88A5")]), startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundColor(.white)
                            .cornerRadius(15)
                            .shadow(color: Color(hex: "#FF5E7E").opacity(0.4), radius: 8, x: 0, y: 4)
                        }
                        .disabled(authViewModel.authState == .loading)
                        .padding(.top, 10)
                    }
                    .padding(25)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.white.opacity(0.7))
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    )
                    .padding(.horizontal, 20)
                    
                    HStack {
                        Text("Đã có tài khoản?")
                            .foregroundColor(.secondary)
                        Button(action: {
                            dismiss()
                        }) {
                            Text(langManager.localizedString(for: "login"))
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: "#FF5E7E"))
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: authViewModel.authState) { newState in
            if case .error(let msg) = newState {
                errorMessage = msg
                showErrorAlert = true
            }
        }
        .alert(isPresented: $showErrorAlert) {
            Alert(title: Text("Thông báo"), message: Text(errorMessage), dismissButton: .default(Text("Đóng")) {
                authViewModel.resetState()
            })
        }
    }
}
