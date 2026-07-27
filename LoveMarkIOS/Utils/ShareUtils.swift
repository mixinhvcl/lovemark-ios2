import UIKit
import SwiftUI

class ShareUtils {
    
    // Chia sẻ mã kết nối ID
    static func shareFriendCode(_ code: String) {
        let text = "💌 Hãy kết nối với mình trên ứng dụng LoveMark bằng mã ID của mình nhé: \(code)"
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        presentActivityVC(activityVC)
    }
    
    // Chia sẻ hình ảnh với lời nhắn
    static func shareImage(_ image: UIImage, text: String) {
        let activityVC = UIActivityViewController(activityItems: [image, text], applicationActivities: nil)
        presentActivityVC(activityVC)
    }
    
    private static func presentActivityVC(_ activityVC: UIActivityViewController) {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            if let popover = activityVC.popoverPresentationController {
                popover.sourceView = rootVC.view
                popover.sourceRect = CGRect(x: rootVC.view.bounds.midX, y: rootVC.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            rootVC.present(activityVC, animated: true)
        }
    }
    
    // Tạo khung ảnh Polaroid cho Kỷ niệm (Đồng bộ chuẩn 1080x1600 từ Android)
    static func createFramedBitmap(sourceImage: UIImage, message: String, myName: String, partnerName: String, address: String) -> UIImage? {
        let width: CGFloat = 1080
        let height: CGFloat = 1600
        let size = CGSize(width: width, height: height)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        // 1. Nền Polaroid màu hồng pastel / theo theme
        let bgColor = UIColor(red: 1.0, green: 0.82, blue: 0.86, alpha: 1.0) // #FFD1DC
        context.setFillColor(bgColor.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        
        // 2. Vẽ ảnh nguồn (Hình vuông 960x960, mép nét thẳng)
        let imageLeft: CGFloat = 60
        let imageTop: CGFloat = 60
        let imageSize: CGFloat = 960
        let imageRect = CGRect(x: imageLeft, y: imageTop, width: imageSize, height: imageSize)
        
        // Crop Center to Square
        if let croppedImage = cropToSquare(image: sourceImage) {
            croppedImage.draw(in: imageRect)
        } else {
            sourceImage.draw(in: imageRect)
        }
        
        // Viền trong nhẹ nhàng cho ảnh
        context.setStrokeColor(UIColor(red: 0.87, green: 0.87, blue: 0.87, alpha: 1.0).cgColor)
        context.setLineWidth(2)
        context.stroke(imageRect)
        
        // 3. Vẽ địa chỉ (📍 Address)
        let addressTop = imageTop + imageSize + 60
        let addressFont = UIFont.systemFont(ofSize: 28, weight: .medium)
        let addressText = "📍 \(address)"
        let addressAttributes: [NSAttributedString.Key: Any] = [
            .font: addressFont,
            .foregroundColor: UIColor(red: 0.4, green: 0.4, blue: 0.4, alpha: 1.0)
        ]
        drawCenteredText(addressText, in: CGRect(x: 60, y: addressTop, width: width - 120, height: 40), attributes: addressAttributes)
        
        // 4. Vẽ Lời nhắn yêu thương (Message)
        let messageTop = addressTop + 60
        let messageFont = UIFont(name: "TimesNewRomanPS-ItalicMT", size: 52) ?? UIFont.systemFont(ofSize: 52, weight: .regular)
        let messageAttributes: [NSAttributedString.Key: Any] = [
            .font: messageFont,
            .foregroundColor: UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        ]
        drawCenteredText(message, in: CGRect(x: 60, y: messageTop, width: width - 120, height: 200), attributes: messageAttributes)
        
        // 5. Vẽ Tên 2 người kèm trái tim (Handwritten Style với góc xoay nhẹ -1.5 độ)
        context.saveGState()
        let namesTop = height - 160
        context.translateBy(x: width / 2, y: namesTop)
        context.rotate(by: -1.5 * .pi / 180)
        context.translateBy(x: -width / 2, y: -namesTop)
        
        let nameFont = UIFont(name: "ChalkboardSE-Bold", size: 75) ?? UIFont.systemFont(ofSize: 75, weight: .bold)
        let nameAttributes: [NSAttributedString.Key: Any] = [
            .font: nameFont,
            .foregroundColor: UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1.0)
        ]
        let fullNamesText = "\(myName) ❤️ \(partnerName)"
        drawCenteredText(fullNamesText, in: CGRect(x: 60, y: namesTop - 50, width: width - 120, height: 100), attributes: nameAttributes)
        context.restoreGState()
        
        let resultImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resultImage
    }
    
    // Tạo khung ảnh Polaroid cho Khoảng cách (Đồng bộ chuẩn 1080x1600 từ Android)
    static func createDistanceBitmap(mapImage: UIImage?, distanceText: String, myName: String, partnerName: String) -> UIImage? {
        let width: CGFloat = 1080
        let height: CGFloat = 1600
        let size = CGSize(width: width, height: height)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        // 1. Nền Polaroid
        let bgColor = UIColor(red: 1.0, green: 0.82, blue: 0.86, alpha: 1.0) // #FFD1DC
        context.setFillColor(bgColor.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        
        // 2. Vẽ ảnh bản đồ (Tỉ lệ 8:9 -> 960x1080)
        let imageLeft: CGFloat = 60
        let imageTop: CGFloat = 60
        let imageWidth: CGFloat = 960
        let imageHeight: CGFloat = 1080
        let imageRect = CGRect(x: imageLeft, y: imageTop, width: imageWidth, height: imageHeight)
        
        if let mapImg = mapImage {
            mapImg.draw(in: imageRect)
        } else {
            context.setFillColor(UIColor.white.cgColor)
            context.fill(imageRect)
            let emojiFont = UIFont.systemFont(ofSize: 130)
            drawCenteredText("🗺️❤️", in: CGRect(x: imageLeft, y: imageTop + imageHeight / 2 - 65, width: imageWidth, height: 150), attributes: [.font: emojiFont])
        }
        
        // Viền trong ảnh bản đồ
        context.setStrokeColor(UIColor(red: 0.87, green: 0.87, blue: 0.87, alpha: 1.0).cgColor)
        context.setLineWidth(4)
        context.stroke(imageRect)
        
        // 3. Vẽ Huy hiệu Khoảng cách (Badge 📍 Cách nhau: X km)
        let badgeTop = imageTop + imageHeight + 50
        let badgeHeight: CGFloat = 135
        let badgeRect = CGRect(x: 60, y: badgeTop, width: width - 120, height: badgeHeight)
        let badgePath = UIBezierPath(roundedRect: badgeRect, cornerRadius: 67.5)
        UIColor.white.setFill()
        badgePath.fill()
        
        let badgeFont = UIFont.systemFont(ofSize: 56, weight: .bold)
        let distStr = distanceText.contains("Cách nhau") ? distanceText : "Cách nhau: \(distanceText)"
        let badgeAttributes: [NSAttributedString.Key: Any] = [
            .font: badgeFont,
            .foregroundColor: UIColor(red: 1.0, green: 0.2, blue: 0.4, alpha: 1.0) // #FF3366
        ]
        drawCenteredText("📍 \(distStr)", in: CGRect(x: 60, y: badgeTop + badgeHeight / 2 - 35, width: width - 120, height: 70), attributes: badgeAttributes)
        
        // 4. Vẽ Tên 2 người ở dưới cùng
        let namesTop = height - 160
        let nameFont = UIFont(name: "ChalkboardSE-Bold", size: 75) ?? UIFont.systemFont(ofSize: 75, weight: .bold)
        let nameAttributes: [NSAttributedString.Key: Any] = [
            .font: nameFont,
            .foregroundColor: UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
        ]
        drawCenteredText("\(myName) ❤️ \(partnerName)", in: CGRect(x: 60, y: namesTop - 30, width: width - 120, height: 100), attributes: nameAttributes)
        
        let resultImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resultImage
    }
    
    private static func cropToSquare(image: UIImage) -> UIImage? {
        let originalWidth = image.size.width
        let originalHeight = image.size.height
        let edge = min(originalWidth, originalHeight)
        let posX = (originalWidth - edge) / 2.0
        let posY = (originalHeight - edge) / 2.0
        
        let cropSquare = CGRect(x: posX, y: posY, width: edge, height: edge)
        guard let imageRef = image.cgImage?.cropping(to: cropSquare) else { return nil }
        return UIImage(cgImage: imageRef, scale: image.scale, orientation: image.imageOrientation)
    }
    
    private static func drawCenteredText(_ text: String, in rect: CGRect, attributes: [NSAttributedString.Key: Any]) {
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textSize = attributedString.size()
        let textRect = CGRect(
            x: rect.origin.x + (rect.width - textSize.width) / 2.0,
            y: rect.origin.y + (rect.height - textSize.height) / 2.0,
            width: textSize.width,
            height: textSize.height
        )
        attributedString.draw(in: textRect)
    }
}
