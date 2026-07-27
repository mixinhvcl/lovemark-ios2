import SwiftUI

struct FriendView: View {
    @EnvironmentObject var friendViewModel: FriendViewModel
    @EnvironmentObject var langManager: LanguageManager
    @State private var inputCode: String = ""
    @State private var showCopyToast: Bool = false
    @State private var showDisconnectConfirm: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#FFF0F3"), Color.white]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // My ID Card
                        VStack(spacing: 16) {
                            Text("MÃ ID TRÁI TIM CỦA BẠN 💌")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(Color(hex: "#FF5E7E"))
                            
                            HStack {
                                Text(friendViewModel.myFriendCode.isEmpty ? "Đang tạo..." : friendViewModel.myFriendCode)
                                    .font(.system(size: 34, weight: .heavy, design: .monospaced))
                                    .foregroundColor(Color(hex: "#333333"))
                                
                                Button(action: {
                                    UIPasteboard.general.string = friendViewModel.myFriendCode
                                    withAnimation { showCopyToast = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                        withAnimation { showCopyToast = false }
                                    }
                                }) {
                                    Image(systemName: "doc.on.doc.fill")
                                        .font(.title2)
                                        .foregroundColor(Color(hex: "#FF5E7E"))
                                }
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(hex: "#FFF7F9"))
                            .cornerRadius(15)
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color(hex: "#FF5E7E").opacity(0.3), lineWidth: 1.5)
                            )
                            
                            // Share Button
                            Button(action: {
                                ShareUtils.shareFriendCode(friendViewModel.myFriendCode)
                            }) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up.fill")
                                    Text("Chia sẻ ID cho người ấy")
                                        .fontWeight(.bold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "#FF5E7E"))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 5)
                        )
                        
                        // Connection Section
                        if friendViewModel.hasPartner {
                            // Connected Partner Card
                            VStack(spacing: 16) {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color(hex: "#FF5E7E"))
                                
                                Text("ĐANG KẾT NỐI VỚI")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.secondary)
                                
                                Text(friendViewModel.partnerName)
                                    .font(.system(size: 26, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "#333333"))
                                
                                Text("Mã ID: \(friendViewModel.partnerCode)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                Button(role: .destructive, action: {
                                    showDisconnectConfirm = true
                                }) {
                                    HStack {
                                        Image(systemName: "heart.slash.fill")
                                        Text(langManager.localizedString(for: "disconnect"))
                                            .fontWeight(.semibold)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.red.opacity(0.1))
                                    .foregroundColor(.red)
                                    .cornerRadius(12)
                                }
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 5)
                            )
                        } else {
                            // Connect Form Card
                            VStack(alignment: .leading, spacing: 16) {
                                Text("KẾT NỐI VỚI NGƯỜI ẤY 💞")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color(hex: "#FF5E7E"))
                                
                                Text("Nhập mã ID của người yêu hoặc bạn bè để hiển thị vị trí của nhau trên bản đồ.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    TextField("Nhập mã ID 6 ký tự...", text: $inputCode)
                                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                                        .autocapitalization(.allCharacters)
                                        .padding()
                                        .background(Color(UIColor.secondarySystemBackground))
                                        .cornerRadius(12)
                                }
                                
                                if case .error(let msg) = friendViewModel.friendState {
                                    Text(msg)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                }
                                
                                Button(action: {
                                    friendViewModel.connectWithPartner(code: inputCode)
                                }) {
                                    HStack {
                                        if case .loading = friendViewModel.friendState {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Image(systemName: "heart.circle.fill")
                                            Text("Kết Nối Ngay")
                                                .fontWeight(.bold)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(inputCode.count < 3 ? Color.gray : Color(hex: "#FF5E7E"))
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                                }
                                .disabled(inputCode.count < 3 || friendViewModel.friendState == .loading)
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 5)
                            )
                        }
                    }
                    .padding(20)
                }
                
                // Copy Toast
                if showCopyToast {
                    VStack {
                        Spacer()
                        Text("Đã sao chép mã ID! 📋")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.8))
                            .cornerRadius(25)
                            .padding(.bottom, 30)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Kết Nối Trái Tim ❤️")
            .alert(isPresented: $showDisconnectConfirm) {
                Alert(
                    title: Text("Xác nhận hủy kết nối"),
                    message: Text("Khi hủy kết nối, vị trí của 2 bạn sẽ không hiển thị trên bản đồ nữa. Toàn bộ kỷ niệm chung sẽ được chuyển vào 'Kỷ niệm cũ' trong Hồ sơ."),
                    primaryButton: .destructive(Text("Hủy kết nối")) {
                        friendViewModel.disconnect()
                    },
                    secondaryButton: .cancel(Text("Không"))
                )
            }
        }
    }
}
