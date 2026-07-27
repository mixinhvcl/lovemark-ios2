import SwiftUI

struct PastConnectionsView: View {
    let pastConnections: [PastConnection]
    let archivedMemories: [MarkerData]
    
    var body: some View {
        List {
            Section(header: Text("Lịch sử kết nối trước đây (\(pastConnections.count))")) {
                if pastConnections.isEmpty {
                    Text("Chưa có lịch sử ngắt kết nối nào.")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                } else {
                    ForEach(pastConnections) { conn in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(conn.partnerName.isEmpty ? "Người ấy" : conn.partnerName)
                                    .font(.headline)
                                    .foregroundColor(Color(hex: "#FF5E7E"))
                                Spacer()
                                Text("ID: \(conn.partnerCode)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text("Đã ngắt kết nối lúc: \(formatDate(timestamp: conn.disconnectTime))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            
                            if !conn.memories.isEmpty {
                                Text("💌 Lưu giữ \(conn.memories.count) kỷ niệm chung")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            
            Section(header: Text("Kỷ niệm lưu trữ (\(archivedMemories.count))")) {
                if archivedMemories.isEmpty {
                    Text("Chưa có kỷ niệm cũ nào được lưu lại.")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                } else {
                    ForEach(archivedMemories) { memory in
                        HStack(spacing: 12) {
                            if !memory.imageUrl.isEmpty, let url = URL(string: memory.imageUrl) {
                                AsyncImage(url: url) { phase in
                                    if let image = phase.image {
                                        image.resizable().scaledToFill()
                                    } else {
                                        Image(systemName: "photo").foregroundColor(.secondary)
                                    }
                                }
                                .frame(width: 55, height: 55)
                                .cornerRadius(10)
                                .clipped()
                            } else {
                                Image(systemName: "heart.fill")
                                    .font(.title)
                                    .foregroundColor(Color(hex: "#FF5E7E"))
                                    .frame(width: 55, height: 55)
                                    .background(Color(hex: "#FFF0F3"))
                                    .cornerRadius(10)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(memory.message.isEmpty ? "Kỷ niệm không tên" : memory.message)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .lineLimit(2)
                                Text(formatDate(timestamp: memory.timestamp))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Kỷ Niệm & Kết Nối Cũ")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(timestamp: Int64) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000)
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm, dd/MM/yyyy"
        return formatter.string(from: date)
    }
}
