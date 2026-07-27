import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var langManager: LanguageManager
    
    @State private var email: String = ""
    @State private var pass: String = ""
    @State private var showRegister: Bool = false
    @State private var showErrorAlert: Bool = false
    @State private var errorMessage: String = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#FFD1DC"), Color(hex: "#FFE6EE"), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Logo and Title
                    VStack(spacing: 12) {
                        Image(systemName: "heart.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 70, height: 70)
                            .foregroundColor(Color(hex: "#FF5E7E"))
                            .shadow(color: Color(hex: "#FF5E7E").opacity(0.4), radius: 10, x: 0, y: 5)
                        
                        Text(langManager.localizedString(for: "app_name"))
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#333333"))
                        
                        Text("Kết nối bản đồ tình yêu & lưu giữ kỷ niệm")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Glassmorphic Input Card
                    VStack(spacing: 20) {
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            TextField(langManager.localizedString(for: "email"), text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        .padding()
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(15)
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            SecureField(langManager.localizedString(for: "password"), text: $pass)
                        }
                        .padding()
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(15)
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        
                        // Login Button
                        Button(action: {
                            authViewModel.login(email: email, pass: pass)
                        }) {
                            HStack {
                                if case .loading = authViewModel.authState {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text(langManager.localizedString(for: "login"))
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
                    }
                    .padding(25)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.white.opacity(0.65))
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.white, lineWidth: 2)
                            )
                    )
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Register Switch
                    HStack {
                        Text("Chưa có tài khoản?")
                            .foregroundColor(.secondary)
                        Button(action: {
                            showRegister = true
                        }) {
                            Text(langManager.localizedString(for: "register"))
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: "#FF5E7E"))
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView()
            }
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
}
