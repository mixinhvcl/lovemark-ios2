import SwiftUI
import PhotosUI

struct AddMemoryView: View {
    @EnvironmentObject var mapViewModel: MapViewModel
    let latitude: Double
    let longitude: Double
    @Environment(\.dismiss) var dismiss
    
    @State private var message: String = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var isSaving: Bool = false
    @State private var showErrorAlert: Bool = false
    @State private var errorMessage: String = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Image Picker Section
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        if let selectedImage = selectedImage {
                            Image(uiImage: selectedImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 250)
                                .frame(maxWidth: .infinity)
                                .cornerRadius(15)
                                .clipped()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(Color(hex: "#FF5E7E"), lineWidth: 2)
                                )
                        } else {
                            VStack(spacing: 12) {
                                Image(systemName: "photo.badge.plus")
                                    .font(.system(size: 45))
                                    .foregroundColor(Color(hex: "#FF5E7E"))
                                Text("Bấm để chọn ảnh từ thư viện")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                            .background(Color(hex: "#FFF0F3"))
                            .cornerRadius(15)
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color(hex: "#FF5E7E").opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [8]))
                            )
                        }
                    }
                    .onChange(of: selectedItem) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                selectedImage = image
                            }
                        }
                    }
                    
                    // Love Message Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Lời nhắn yêu thương 💌")
                            .font(.headline)
                            .foregroundColor(Color(hex: "#333333"))
                        
                        TextEditor(text: $message)
                            .frame(height: 120)
                            .padding(8)
                            .background(Color(UIColor.secondarySystemBackground))
                            .cornerRadius(12)
                    }
                    
                    // Status
                    if !mapViewModel.uploadStatus.isEmpty {
                        HStack {
                            ProgressView()
                            Text(mapViewModel.uploadStatus)
                                .font(.subheadline)
                                .foregroundColor(Color(hex: "#FF5E7E"))
                        }
                        .padding()
                    }
                    
                    // Save Button
                    Button(action: saveMemory) {
                        HStack {
                            if isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "heart.text.square.fill")
                                Text("Lưu giữ kỷ niệm")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedImage == nil || isSaving ? Color.gray : Color(hex: "#FF5E7E"))
                        .foregroundColor(.white)
                        .cornerRadius(15)
                        .shadow(color: selectedImage == nil ? .clear : Color(hex: "#FF5E7E").opacity(0.4), radius: 8, x: 0, y: 4)
                    }
                    .disabled(selectedImage == nil || isSaving)
                    .padding(.top, 10)
                }
                .padding(20)
            }
            .navigationTitle("Ghim Kỷ Niệm 📍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
            .alert(isPresented: $showErrorAlert) {
                Alert(title: Text("Lỗi"), message: Text(errorMessage), dismissButton: .default(Text("Đóng")))
            }
        }
    }
    
    private func saveMemory() {
        guard let image = selectedImage else { return }
        isSaving = true
        
        mapViewModel.createMemory(image: image, message: message, lat: latitude, lng: longitude) { success in
            isSaving = false
            if success {
                dismiss()
            } else {
                errorMessage = "Không thể lưu kỷ niệm. Vui lòng thử lại sau."
                showErrorAlert = true
            }
        }
    }
}
