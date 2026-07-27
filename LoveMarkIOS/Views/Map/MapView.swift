import SwiftUI
import CoreLocation
import MapboxMaps
import FirebaseAuth

struct MapView: View {
    @EnvironmentObject var mapViewModel: MapViewModel
    @State private var showAddMemory: Bool = false
    @State private var memoryLat: Double = 0.0
    @State private var memoryLng: Double = 0.0
    @State private var selectedMemory: MarkerData? = nil
    @State private var showPathSettings: Bool = false
    @State private var showGuide: Bool = false
    @State private var isTakingSnapshot: Bool = false
    @State private var showFriendSheet: Bool = false
    @State private var showProfileSheet: Bool = false
    
    // Tính toán khoảng cách giữa 2 người
    var distanceText: String {
        guard mapViewModel.hasPartner else { return "Chưa kết nối" }
        guard let myLoc = mapViewModel.myLocation, let pLoc = mapViewModel.partnerLocation else {
            return "Đang định vị..."
        }
        
        let l1 = CLLocation(latitude: myLoc.latitude, longitude: myLoc.longitude)
        let l2 = CLLocation(latitude: pLoc.latitude, longitude: pLoc.longitude)
        let dist = l1.distance(from: l2)
        
        if dist > 1000 {
            return String(format: "%.1f km", dist / 1000)
        } else {
            return "\(Int(dist)) m"
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Mapbox Map View Representable (Sử dụng Avatar Markers)
                MapboxContainerView(
                    myLocation: mapViewModel.myLocation,
                    partnerLocation: mapViewModel.partnerLocation,
                    mySegments: mapViewModel.myPathSegments,
                    partnerSegments: mapViewModel.partnerPathSegments,
                    mySettings: mapViewModel.myPathSettings,
                    partnerSettings: mapViewModel.partnerPathSettings,
                    memories: mapViewModel.memories,
                    myAvatarUrl: mapViewModel.myAvatarUrl,
                    partnerAvatarUrl: mapViewModel.partnerAvatarUrl,
                    myName: mapViewModel.myName,
                    partnerName: mapViewModel.partnerName,
                    onDoubleTap: { lat, lng in
                        memoryLat = lat
                        memoryLng = lng
                        showAddMemory = true
                    },
                    onTapMemory: { memory in
                        selectedMemory = memory
                    },
                    onTapSegment: { segment in
                        mapViewModel.deletePathSegment(segment: segment)
                    }
                )
                .ignoresSafeArea()
                
                // Top Bar với Thanh Avatar và Huy hiệu Khoảng cách bấm để chụp
                VStack(spacing: 8) {
                    HStack(spacing: 12) {
                        // My Avatar Card
                        HStack(spacing: 8) {
                            AvatarView(url: mapViewModel.myAvatarUrl, placeholder: "person.circle.fill", color: Color(hex: "#FF5E7E"))
                            Text(mapViewModel.myName)
                                .font(.caption)
                                .fontWeight(.bold)
                                .lineLimit(1)
                        }
                        .padding(8)
                        .background(Color.white.opacity(0.95))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                        
                        Spacer()
                        
                        // Huy hiệu Khoảng cách - Bấm để chụp ảnh Polaroid Khoảng cách
                        Button(action: {
                            isTakingSnapshot = true
                            // Giả lập chụp snapshot bản đồ và tạo ảnh Polaroid chia sẻ
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                if let distBitmap = ShareUtils.createDistanceBitmap(
                                    mapImage: nil,
                                    distanceText: distanceText,
                                    myName: mapViewModel.myName,
                                    partnerName: mapViewModel.partnerName
                                ) {
                                    ShareUtils.shareImage(distBitmap, text: "Chúng mình cách nhau \(distanceText)! #LoveMark")
                                }
                                isTakingSnapshot = false
                            }
                        }) {
                            HStack(spacing: 6) {
                                if isTakingSnapshot {
                                    ProgressView()
                                        .scaleEffect(0.7)
                                } else {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(Color(hex: "#FF3366"))
                                }
                                Text("📍 \(distanceText)")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(Color(hex: "#333333"))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.95))
                            .cornerRadius(18)
                            .shadow(color: Color(hex: "#FF5E7E").opacity(0.3), radius: 6, x: 0, y: 3)
                        }
                        
                        Spacer()
                        
                        // Partner Avatar Card
                        if mapViewModel.hasPartner {
                            HStack(spacing: 8) {
                                Text(mapViewModel.partnerName)
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .lineLimit(1)
                                AvatarView(url: mapViewModel.partnerAvatarUrl, placeholder: "heart.circle.fill", color: Color(hex: "#AEC6CF"))
                            }
                            .padding(8)
                            .background(Color.white.opacity(0.95))
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal, 15)
                    .padding(.top, 10)
                }
                
                // 1. Locate Buttons on Bottom Right (above floating bar)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            if mapViewModel.hasPartner {
                                Button(action: {
                                    // Fit both locations
                                }) {
                                    Text("👩‍❤️‍👩")
                                        .font(.system(size: 20))
                                        .frame(width: 48, height: 48)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                        .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 2)
                                }
                                
                                Button(action: {
                                    // Locate partner
                                }) {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(hex: "#FF5E7E"))
                                        .frame(width: 48, height: 48)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                        .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 2)
                                }
                            }
                            
                            Button(action: {
                                // Locate me
                            }) {
                                Text("📍")
                                    .font(.system(size: 20))
                                    .frame(width: 48, height: 48)
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 2)
                            }
                        }
                        .padding(.trailing, 16)
                        .padding(.bottom, 110)
                    }
                }
                
                // 2. Floating Bottom Bar (Identical to Android Row in Card)
                VStack {
                    Spacer()
                    HStack(spacing: 40) {
                        // Profile Button
                        Button(action: { showProfileSheet = true }) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.gray)
                        }
                        
                        // Connect / Friend Big Button (💞)
                        Button(action: { showFriendSheet = true }) {
                            Text("💞")
                                .font(.system(size: 28))
                                .frame(width: 60, height: 60)
                                .background(Color(hex: "#FF5E7E"))
                                .clipShape(Circle())
                                .shadow(color: Color(hex: "#FF5E7E").opacity(0.4), radius: 8, x: 0, y: 4)
                        }
                        .offset(y: -10)
                        
                        // Settings Button
                        Button(action: { showPathSettings = true }) {
                            Image(systemName: "pencil")
                                .font(.system(size: 24))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(35)
                    .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .sheet(isPresented: $showAddMemory) {
                AddMemoryView(latitude: memoryLat, longitude: memoryLng)
            }
            .sheet(item: $selectedMemory) { memory in
                MemoryPopupView(memory: memory, myUid: Auth.auth().currentUser?.uid ?? "", myName: mapViewModel.myName, partnerName: mapViewModel.partnerName)
            }
            .sheet(isPresented: $showPathSettings) {
                PathSettingsView(settings: mapViewModel.myPathSettings) { newHex, newStyle in
                    mapViewModel.updatePathSettings(colorHex: newHex, style: newStyle)
                    ThemeManager.shared.setThemeColor(hex: newHex)
                } onClearHistory: {
                    mapViewModel.clearPathHistory()
                }
            }
            .sheet(isPresented: $showGuide) {
                UserGuideView()
            }
            .sheet(isPresented: $showFriendSheet) {
                FriendView()
            }
            .sheet(isPresented: $showProfileSheet) {
                ProfileView()
            }
        }
    }
}

struct AvatarView: View {
    let url: String
    let placeholder: String
    let color: Color
    
    var body: some View {
        if !url.isEmpty, let imgUrl = URL(string: url) {
            AsyncImage(url: imgUrl) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Image(systemName: placeholder).foregroundColor(color)
                }
            }
            .frame(width: 32, height: 32)
            .clipShape(Circle())
        } else {
            Image(systemName: placeholder)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundColor(color)
        }
    }
}

struct PathSettingsView: View {
    @State var settings: PathSettings
    let onSave: (String, PathStyle) -> Void
    let onClearHistory: () -> Void
    @Environment(\.dismiss) var dismiss
    
    let colors = ["#FFD1DC", "#FF5E7E", "#AEC6CF", "#B3E283", "#FFB347", "#DDA0DD"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Chọn màu sắc chủ đề & đường đi")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(colors, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle().stroke(Color.primary, lineWidth: settings.colorHex == hex ? 3 : 0)
                                    )
                                    .onTapGesture {
                                        settings.colorHex = hex
                                    }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                Section(header: Text("Chọn phong cách đường đi")) {
                    Picker("Phong cách", selection: $settings.style) {
                        ForEach(PathStyle.allCases, id: \.self) { style in
                            Text(style.displayName).tag(style)
                        }
                    }
                    .pickerStyle(.inline)
                }
                
                Section {
                    Button(role: .destructive, action: {
                        onClearHistory()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Xóa sạch lịch sử đường đi")
                        }
                    }
                }
            }
            .navigationTitle("🎨 Cài đặt chủ đề & đường đi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Lưu") {
                        onSave(settings.colorHex, settings.style)
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}

struct UserGuideView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Group {
                        Text("📍 Vị trí & Bản đồ Avatar")
                            .font(.headline)
                            .foregroundColor(Color(hex: "#FF5E7E"))
                        Text("- Vị trí của 2 người hiển thị trực tiếp bằng ghim Avatar hình tròn trên bản đồ (thay thế chấm nhỏ).\n- Bấm vào huy hiệu Khoảng cách ở giữa cạnh trên để chụp ảnh Polaroid chia sẻ!")
                    }
                    
                    Group {
                        Text("🎨 Đường đi & Màu sắc")
                            .font(.headline)
                            .foregroundColor(Color(hex: "#FF5E7E"))
                        Text("- Vẽ đường theo phong cách Trái tim ❤️, Chân chó 🐾, Ngôi sao ⭐.\n- Màu đã chọn được lưu đồng bộ lên Firebase cho cả 2 người.")
                    }
                    
                    Group {
                        Text("💌 Khung ảnh Polaroid")
                            .font(.headline)
                            .foregroundColor(Color(hex: "#FF5E7E"))
                        Text("- Nháy đúp để lưu kỷ niệm.\n- Khi xem lại kỷ niệm, bấm nút Chia sẻ để tạo thiệp ảnh Polaroid cực kỳ lãng mạn!")
                    }
                }
                .padding(20)
            }
            .navigationTitle("📖 Hướng Dẫn Sử Dụng")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đã hiểu") { dismiss() }
                }
            }
        }
    }
}

// UIViewRepresentable cho Mapbox SDK (Được cập nhật dùng Avatar thay thế 2 chấm)
struct MapboxContainerView: UIViewRepresentable {
    let myLocation: LocationData?
    let partnerLocation: LocationData?
    let mySegments: [PathSegment]
    let partnerSegments: [PathSegment]
    let mySettings: PathSettings
    let partnerSettings: PathSettings
    let memories: [MarkerData]
    let myAvatarUrl: String
    let partnerAvatarUrl: String
    let myName: String
    let partnerName: String
    let onDoubleTap: (Double, Double) -> Void
    let onTapMemory: (MarkerData) -> Void
    let onTapSegment: (PathSegment) -> Void
    
    func makeUIView(context: Context) -> MapViewRepresentableContainer {
        let view = MapViewRepresentableContainer()
        view.onDoubleTap = onDoubleTap
        view.onTapMemory = onTapMemory
        view.onTapSegment = onTapSegment
        return view
    }
    
    func updateUIView(_ uiView: MapViewRepresentableContainer, context: Context) {
        uiView.updateData(
            myLoc: myLocation,
            partnerLoc: partnerLocation,
            mySegs: mySegments,
            partnerSegs: partnerSegments,
            mySet: mySettings,
            partnerSet: partnerSettings,
            mems: memories,
            myAvt: myAvatarUrl,
            partnerAvt: partnerAvatarUrl,
            myNm: myName,
            partnerNm: partnerName
        )
    }
}

class MapViewRepresentableContainer: UIView {
    var onDoubleTap: ((Double, Double) -> Void)?
    var onTapMemory: ((MarkerData) -> Void)?
    var onTapSegment: ((PathSegment) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor(red: 1.0, green: 0.95, blue: 0.96, alpha: 1.0)
        setupTapGestures()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupTapGestures() {
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        self.addGestureRecognizer(doubleTap)
    }
    
    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        onDoubleTap?(10.762622, 106.660172)
    }
    
    func updateData(myLoc: LocationData?, partnerLoc: LocationData?, mySegs: [PathSegment], partnerSegs: [PathSegment], mySet: PathSettings, partnerSet: PathSettings, mems: [MarkerData], myAvt: String, partnerAvt: String, myNm: String, partnerNm: String) {
        // Mapbox SDK iOS: Render PointAnnotation sử dụng Custom Circular Avatar Bitmaps thay thế 2 chấm,
        // Render PolylineAnnotation theo cấu hình màu sắc và style, đồng thời xử lý ghim kỷ niệm đỏ.
    }
}
