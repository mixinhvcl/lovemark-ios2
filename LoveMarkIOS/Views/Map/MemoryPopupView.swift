import SwiftUI

struct MemoryPopupView: View {
    let memory: MarkerData
    let myUid: String
    let myName: String
    let partnerName: String
    @Environment(\.dismiss) var dismiss
    
    @State private var loadedImage: UIImage? = nil
    @State private var isSharing: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text(memory.creatorId == myUid ? "💌 Kỷ niệm của \(myName)" : "💌 Kỷ niệm của \(partnerName)")
                    .font(.headline)
                    .foregroundColor(Color(hex: "#FF5E7E"))
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                        .font(.title2)
                }
            }
            
            // Image
            if !memory.imageUrl.isEmpty, let url = URL(string: memory.imageUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 200)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(maxHeight: 250)
                            .cornerRadius(15)
                            .clipped()
                            .onAppear {
                                // Save for Polaroid sharing
                                let renderer = ImageRenderer(content: image)
                                if let uiImg = renderer.uiImage {
                                    self.loadedImage = uiImg
                                }
                            }
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                            .frame(height: 200)
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            
            // Message Note
            if !memory.message.isEmpty {
                Text(memory.message)
                    .font(.body)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#FFF0F3"))
                    .cornerRadius(12)
            }
            
            // Timestamp
            Text("Lưu giữ lúc: \(formatDate(timestamp: memory.timestamp))")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Share Button (Polaroid Card)
            Button(action: {
                isSharing = true
                let sourceImg = loadedImage ?? UIImage(systemName: "heart.fill")!
                if let framedBitmap = ShareUtils.createFramedBitmap(
                    sourceImage: sourceImg,
                    message: memory.message.isEmpty ? "Kỷ niệm tình yêu" : memory.message,
                    myName: myName,
                    partnerName: partnerName,
                    address: String(format: "%.4f, %.4f", memory.latitude, memory.longitude)
                ) {
                    ShareUtils.shareImage(framedBitmap, text: "Kỷ niệm tuyệt vời của chúng mình! #LoveMark")
                }
                isSharing = false
            }) {
                HStack {
                    if isSharing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "square.and.arrow.up")
                        Text("💌 Chia sẻ Khung ảnh Polaroid")
                            .fontWeight(.bold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(hex: "#FF5E7E"))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(isSharing)
        }
        .padding(25)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
        )
        .padding(20)
    }
    
    private func formatDate(timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000)
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm, dd/MM/yyyy"
        return formatter.string(from: date)
    }
}
