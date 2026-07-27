import Foundation
import UIKit

class ImgBBService {
    static let shared = ImgBBService()
    private let apiKey = "82e186d60ed7eaaec515196c1c4e8416" // Tích hợp API Key từ Android
    private let uploadUrl = "https://api.imgbb.com/1/upload"
    
    func uploadImage(image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {
        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            completion(.failure(NSError(domain: "ImgBBService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Không thể xử lý dữ liệu ảnh."])))
            return
        }
        
        let base64String = imageData.base64EncodedString()
        
        guard let url = URL(string: uploadUrl) else {
            completion(.failure(NSError(domain: "ImgBBService", code: -2, userInfo: [NSLocalizedDescriptionKey: "URL không hợp lệ."])))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Thêm API key
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"key\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(apiKey)\r\n".data(using: .utf8)!)
        
        // Thêm Base64 Image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(base64String)\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "ImgBBService", code: -3, userInfo: [NSLocalizedDescriptionKey: "Không có phản hồi từ máy chủ."])))
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let dataObj = json["data"] as? [String: Any],
                   let urlString = dataObj["url"] as? String {
                    DispatchQueue.main.async {
                        completion(.success(urlString))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: "ImgBBService", code: -4, userInfo: [NSLocalizedDescriptionKey: "Phản hồi JSON không đúng định dạng."])))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}
