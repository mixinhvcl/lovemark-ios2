import SwiftUI
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var profileViewModel: ProfileViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var langManager: LanguageManager
    @EnvironmentObject var themeManager: ThemeManager
    
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var showEditName: Bool = false
    @State private var newNickname: String = ""
    @State private var showDeleteAccount: Bool = false
    @State private var deletePassword: String = ""
    @State private var showPastConnections: Bool = false
    @State private var showToast: Bool = false
    @State private var toastMessage: String = ""
    @State private var showGuide: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Profile Card
                        VStack(spacing: 15) {
                            ZStack(alignment: .bottomTrailing) {
                                AvatarView(url: profileViewModel.avatarUrl, placeholder: "person.circle.fill", color: Color(hex: "#FF5E7E"))
                                    .frame(width: 100, height: 100)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
                                    .shadow(radius: 5)
                                
                                PhotosPicker(selection: $selectedItem, matching: .images) {
                                    Image(systemName: "camera.circle.fill")
                                        .font(.title)
                                        .foregroundColor(Color(hex: "#FF5E7E"))
                                        .background(Circle().fill(Color.white))
                                }
                            }
                            .onChange(of: selectedItem) { newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data) {
                                        profileViewModel.updateAvatar(image: image)
                                    }
                                }
                            }
                            
                            VStack(spacing: 4) {
                                HStack {
                                    Text(profileViewModel.nickname)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    Button(action: {
                                        newNickname = profileViewModel.nickname
                                        showEditName = true
                                    }) {
                                        Image(systemName: "pencil.circle.fill")
                                            .foregroundColor(Color(hex: "#FF5E7E"))
                                    }
                                }
                                
                                Text(profileViewModel.email)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                Text("ID: \(profileViewModel.friendCode)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color(hex: "#FFF0F3"))
                                    .foregroundColor(Color(hex: "#FF5E7E"))
                                    .cornerRadius(10)
                                    .padding(.top, 4)
                            }
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(20)
                        
                        // Settings Section
                        VStack(spacing: 1) {
                            // Dark Mode Toggle
                            HStack {
                                Label("Giao diện tối (Dark Mode)", systemImage: "moon.fill")
                                    .foregroundColor(.primary)
                                Spacer()
                                Toggle("", isOn: $themeManager.isDarkMode)
                                    .labelsHidden()
                                    .tint(Color(hex: "#FF5E7E"))
                            }
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            
                            Divider().padding(.leading)
                            
                            // Language Selector
                            HStack {
                                Label("Ngôn ngữ (Language)", systemImage: "globe")
                                    .foregroundColor(.primary)
                                Spacer()
                                Picker("", selection: $langManager.currentLanguage) {
                                    Text("Tiếng Việt 🇻🇳").tag("vi")
                                    Text("English 🇺🇸").tag("en")
                                }
                                .pickerStyle(.menu)
                                .accentColor(Color(hex: "#FF5E7E"))
                            }
                            .padding()
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            
                            Divider().padding(.leading)
                            
                            // Past Connections & Archived Memories Link
                            NavigationLink(destination: PastConnectionsView(pastConnections: profileViewModel.pastConnections, archivedMemories: profileViewModel.archivedMemories)) {
                                HStack {
                                    Label("Kỷ niệm & Kết nối cũ", systemImage: "clock.arrow.circlepath")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text("\(profileViewModel.pastConnections.count)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                            }
                            
                            Divider().padding(.leading)
                            
                            // User Guide Button
                            Button(action: { showGuide = true }) {
                                HStack {
                                    Label("📖 Hướng dẫn sử dụng", systemImage: "book.fill")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                            }
                        }
                        .cornerRadius(15)
                        
                        // Action Buttons Section
                        VStack(spacing: 12) {
                            Button(action: {
                                authViewModel.logout()
                            }) {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                    Text(langManager.localizedString(for: "logout"))
                                        .fontWeight(.bold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                                .foregroundColor(.orange)
                                .cornerRadius(15)
                            }
                            
                            Button(role: .destructive, action: {
                                showDeleteAccount = true
                            }) {
                                HStack {
                                    Image(systemName: "trash.fill")
                                    Text(langManager.localizedString(for: "delete_account"))
                                        .fontWeight(.bold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                                .foregroundColor(.red)
                                .cornerRadius(15)
                            }
                        }
                    }
                    .padding(15)
                }
            }
            .navigationTitle(langManager.localizedString(for: "profile_tab"))
            .sheet(isPresented: $showGuide) {
                UserGuideView()
            }
            .sheet(isPresented: $showEditName) {
                NavigationStack {
                    Form {
                        Section(header: Text("Nhập tên hiển thị mới")) {
                            TextField("Nickname", text: $newNickname)
                        }
                    }
                    .navigationTitle("Đổi Tên Hiển Thị")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Lưu") {
                                profileViewModel.updateNickname(newName: newNickname)
                                showEditName = false
                            }
                            .fontWeight(.bold)
                        }
                    }
                }
                .presentationDetents([.height(200)])
            }
            .alert("Xóa Tài Khoản Vĩnh Viễn", isPresented: $showDeleteAccount) {
                SecureField("Nhập mật khẩu xác nhận", text: $deletePassword)
                Button("Xóa Vĩnh Viễn", role: .destructive) {
                    profileViewModel.deleteAccountPermanent(password: deletePassword) {
                        authViewModel.logout()
                    }
                }
                Button("Hủy", role: .cancel) {
                    deletePassword = ""
                }
            } message: {
                Text("CẢNH BÁO: Hành động này sẽ xóa vĩnh viễn dữ liệu hồ sơ và không thể khôi phục. Mọi kết nối sẽ bị hủy.")
            }
            .onChange(of: profileViewModel.profileState) { newState in
                if case .success(let msg) = newState {
                    toastMessage = msg
                    showToast = true
                } else if case .error(let msg) = newState {
                    toastMessage = msg
                    showToast = true
                }
            }
            .alert(isPresented: $showToast) {
                Alert(title: Text("Thông báo"), message: Text(toastMessage), dismissButton: .default(Text("Đóng")) {
                    profileViewModel.resetState()
                })
            }
        }
    }
}
